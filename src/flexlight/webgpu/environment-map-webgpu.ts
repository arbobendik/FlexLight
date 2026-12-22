"use strict";

import { Vector } from "../common/lib/math";
import { Scene } from "../common/scene/scene";
import { EnvironmentMap } from "../flexlight";

// Maximal width of the luminance distribution used to importance sample the environment map
const CDF_WIDTH = 1024;

// Per row CDFs of texel luminance times solid angle, the last column holds the marginal CDF of the rows.
// The second channel holds the probability of each cell, respectively each row.
const luminanceCDF = (device: GPUDevice, source: EnvironmentMap): GPUTexture => {
    const { x: width, y: height } = source.imageSize;
    const scale = Math.ceil(width / CDF_WIDTH);
    const [w, h] = [Math.ceil(width / scale), Math.ceil(height / scale)];
    const cells = new Float64Array(w * h);
    for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
        const i = (y * width + x) * 3, a = source.imageArray;
        const light = (0.299 * a[i]! + 0.587 * a[i + 1]! + 0.114 * a[i + 2]!) * Math.sin(Math.PI * (y + 0.5) / height);
        // The texel as the linear filter spreads it: 1 / 8 over the texel on either side, each way, clamped at the edges
        for (let dy = -1; dy < 2; dy++) for (let dx = -1; dx < 2; dx++) {
            const cell = Math.floor(Math.min(Math.max(y + dy, 0), height - 1) / scale) * w + Math.floor(Math.min(Math.max(x + dx, 0), width - 1) / scale);
            cells[cell] = cells[cell]! + light * (dy ? 0.125 : 0.75) * (dx ? 0.125 : 0.75);
        }
    }
    const rows = Array.from({ length: h }, (_, y) => cells.subarray(y * w, (y + 1) * w).reduce((sum, cell) => sum + cell, 0));
    const total = rows.reduce((sum, row) => sum + row, 0) || 1;
    const data = new Float32Array((w + 1) * h * 2);
    for (let y = 0, row = 0; y < h; y++) {
        const rowMass = rows[y]! || 1;
        for (let x = 0, cell = 0; x < w; x++) {
            cell += cells[y * w + x]!;
            data.set([cell / rowMass, cells[y * w + x]! / rowMass], (y * (w + 1) + x) * 2);
        }
        row += rows[y]!;
        data.set([row / total, rows[y]! / total], (y * (w + 1) + w) * 2);
    }
    const texture = device.createTexture({ size: [w + 1, h], format: "rg32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.COPY_DST });
    device.queue.writeTexture({ texture }, data, { bytesPerRow: (w + 1) * 8 }, [w + 1, h]);
    return texture;
};

export class EnvironmentMapWebGPU {
    private gpuTextureSize: Vector<2>;
    private _gpuTexture: GPUTexture;
    get gpuResource() { return this._gpuTexture.createView({ dimension: "2d" }); }

    private _gpuSampler: GPUSampler;
    get gpuSampler() { return this._gpuSampler; }
    // Luminance distribution for next event estimation toward the environment map
    readonly cdf: GPUTexture;
    
    private device: GPUDevice;
    // private environmentMapTexture: GPUTexture;
    private scene: Scene;
    readonly label: string;

    private _mipLevelCount: number = 0;
    get mipLevelCount() { return this._mipLevelCount; }

    // Mip levels blur the environment for the rasterizer's rough reflections, the path tracer reads the base level alone
    constructor(device: GPUDevice, scene: Scene, label: string = "", mipmapped: boolean = true) {
        // Save device for future use
        this.device = device;
        this.scene = scene;
        // Keep label for reference
        this.label = label;
        // Get size of first cube side image
        const source = this.scene.environmentMap;
        // this.gpuTextureSize = this.scene.environmentMap.imageSize;
        this.gpuTextureSize = new Vector(source ? source.imageSize.x : 1, source ? source.imageSize.y : 1);
        const [w, h] = [this.gpuTextureSize.x, this.gpuTextureSize.y];
        const maxMips = Math.max(1, Math.floor(Math.log2(Math.min(w, h))) + 1);
        // Initialize GPUTexture
        this._gpuTexture = device.createTexture({
          format: 'rgba16float',
          size: [...this.gpuTextureSize],
          usage: GPUTextureUsage.TEXTURE_BINDING |
                 GPUTextureUsage.COPY_DST |
                 GPUTextureUsage.RENDER_ATTACHMENT,
          mipLevelCount: Math.min(8, maxMips)
        });
        // Create sampler with mipmap filtering
        this._gpuSampler = device.createSampler({ 
            magFilter: "linear", 
            minFilter: "linear", 
            mipmapFilter: "linear" 
        });

        if (source) {
            console.log("EnvironmentMapWebGPU.constructor(): source is not null", source);
            // Copy image data to GPUTexture
            this.loadHDRImage(source, mipmapped);  
            // this.copySourcesToCubeMap(device, this.scene.environmentMap.cubeSideImages);
        }
        this.cdf = luminanceCDF(device, source);
    }

    loadHDRImage(source: EnvironmentMap, mipmapped: boolean) {
        const f16Array = new Float16Array(source.imageSize.x * source.imageSize.y * 4);
    
        for (let i = 0, j = 0; i < source.imageArray.length; i += 3, j += 4) {
            f16Array[j] = source.imageArray[i]!;
            f16Array[j + 1] = source.imageArray[i + 1]!;
            f16Array[j + 2] = source.imageArray[i + 2]!;
            f16Array[j + 3] = 1;
        }

        // Helper functions for bilinear filtering
        const lerp = (a: number, b: number, t: number): number => a + (b - a) * t;
        const mix = (a: Float16Array, b: Float16Array, t: number): Float16Array => {
            const result = new Float16Array(a.length);
            for (let i = 0; i < a.length; i++) {
                result[i] = lerp(a[i] as number, b[i] as number, t);
            }
            return result;
        };
        const bilinearFilter = (tl: Float16Array, tr: Float16Array, bl: Float16Array, br: Float16Array, t1: number, t2: number): Float16Array => {
            const t = mix(tl, tr, t1);
            const b = mix(bl, br, t1);
            return mix(t, b, t2);
        };

        // Generate mipmaps
        const generateMips = (src: Float16Array, width: number, height: number): Array<{data: Float16Array, width: number, height: number}> => {
            const mips: Array<{data: Float16Array, width: number, height: number}> = [];
            let currentWidth = width;
            let currentHeight = height;
            let currentData = src;

            while (currentWidth > 1 || currentHeight > 1) {
                const nextWidth = Math.max(1, currentWidth / 2 | 0);
                const nextHeight = Math.max(1, currentHeight / 2 | 0);
                const nextData = new Float16Array(nextWidth * nextHeight * 4);

                const getSrcPixel = (x: number, y: number): Float16Array => {
                    const offset = (y * currentWidth + x) * 4;
                    return currentData.slice(offset, offset + 4);
                };

                for (let y = 0; y < nextHeight; ++y) {
                    for (let x = 0; x < nextWidth; ++x) {
                        // Compute texcoord of the center of the destination texel
                        const u = (x + 0.5) / nextWidth;
                        const v = (y + 0.5) / nextHeight;

                        // Compute the same texcoord in the source - 0.5 a pixel
                        const au = (u * currentWidth - 0.5);
                        const av = (v * currentHeight - 0.5);

                        // Compute the src top left texel coord
                        const tx = au | 0;
                        const ty = av | 0;

                        // Compute the mix amounts between pixels
                        const t1 = au % 1;
                        const t2 = av % 1;

                        // Get the 4 pixels
                        const tl = getSrcPixel(tx, ty);
                        const tr = getSrcPixel(tx + 1, ty);
                        const bl = getSrcPixel(tx, ty + 1);
                        const br = getSrcPixel(tx + 1, ty + 1);

                        // Copy the "sampled" result into the dest
                        const dstOffset = (y * nextWidth + x) * 4;
                        const filtered = bilinearFilter(tl, tr, bl, br, t1, t2);
                        nextData.set(filtered, dstOffset);
                    }
                }

                mips.push({ data: nextData, width: nextWidth, height: nextHeight });
                currentWidth = nextWidth;
                currentHeight = nextHeight;
                currentData = nextData;
            }

            return mips;
        };
        
        // Generate all mip levels
        const mips = mipmapped ? generateMips(f16Array, source.imageSize.x, source.imageSize.y) : [];
        this._mipLevelCount = mips.length;

        // Create texture with all mip levels
        this._gpuTexture = this.device.createTexture({
            size: [source.imageSize.x, source.imageSize.y],
            format: 'rgba16float',
            usage: GPUTextureUsage.TEXTURE_BINDING | 
            GPUTextureUsage.COPY_DST | 
            GPUTextureUsage.RENDER_ATTACHMENT,
            mipLevelCount: mips.length + 1 // +1 for base level
        });

        // Write base level
        this.device.queue.writeTexture(
            { texture: this._gpuTexture },
            f16Array.buffer,
            { bytesPerRow: source.imageSize.x * 8 },
            { width: source.imageSize.x, height: source.imageSize.y }
        );

        // Write mip levels
        mips.forEach((mip, level) => {
            this.device.queue.writeTexture(
                { texture: this._gpuTexture, mipLevel: level + 1 },
                mip.data.buffer,
                { bytesPerRow: mip.width * 8 },
                { width: mip.width, height: mip.height }
            );
        });
    }

   destroy = () => {
       // Destroy GPUTexture
       this._gpuTexture.destroy();
   }
}

