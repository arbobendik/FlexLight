"use strict";

import { TypedArray } from "../../common/buffer/typed-array-view";
import { BufferToGPU } from "../../common/buffer/buffer-to-gpu";
import { BufferManager } from "../../common/buffer/buffer-manager";
import { Vector } from "../../common/lib/math";

const TEXTURE_SIZE_2D: Vector<2> = new Vector(2048, 2048);

// Mirrors a BufferManager into an RGBA texture array, its channels as wide as the manager's elements
export class BufferToRGBA<T extends TypedArray> extends BufferToGPU {
    protected bufferManager: BufferManager<T>;

    readonly BYTES_PER_ELEMENT: number;
    private gpuTextureSize: Vector<3>;
    private _gpuTexture: GPUTexture;
    get gpuResource() { return this._gpuTexture.createView({ dimension: "2d-array", arrayLayerCount: this.gpuTextureSize.z }); }
    // Elements the texture holds, behind which it is zero
    private uploadedLength: number = 0;

    private device: GPUDevice;
    private type: "float" | "uint";
    private label: string;

    constructor(bufferManager: BufferManager<T>, device: GPUDevice, type: "float" | "uint", label: string) {
        super();
        // Save device for future use
        this.device = device;
        // Save buffer manager for future use
        this.bufferManager = bufferManager;
        this.BYTES_PER_ELEMENT = bufferManager.viewConstructor.prototype.BYTES_PER_ELEMENT;
        // Save type
        this.type = type;
        // Save label for reference
        this.label = label;
        // Bind GPUBuffer to BufferManager
        bufferManager.bindGPUBuffer(this);

        // Update gpuTextureSize
        this.gpuTextureSize = this.neededSize();
        // Create GPUBuffer
        // console.log(label, "r32" + type);
        this._gpuTexture = this.createTexture();
        this.reconstruct();
    }

    private neededSize(): Vector<3> {
        return new Vector(TEXTURE_SIZE_2D.x, TEXTURE_SIZE_2D.y, Math.max(1, Math.ceil(this.bufferManager.length / (4 * TEXTURE_SIZE_2D.x * TEXTURE_SIZE_2D.y))));
    }

    private createTexture(): GPUTexture {
        return this.device.createTexture({
            // dimension: "3d",
            size: [...this.gpuTextureSize],
            format: ("rgba" + 8 * this.BYTES_PER_ELEMENT + this.type) as GPUTextureFormat,
            usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING | GPUTextureUsage.COPY_DST,
            label: this.label
        });
    }

    // Upload all texture rows touched by the elements from first to end, zero where the BufferManager has none
    private upload(first: number, end: number): void {
        const rowLength = 4 * TEXTURE_SIZE_2D.x;
        const bytesPerRow = rowLength * this.BYTES_PER_ELEMENT;
        const firstRow = Math.floor(first / rowLength);
        const endRow = Math.ceil(end / rowLength);
        const source = new this.bufferManager.viewConstructor(new ArrayBuffer((endRow - firstRow) * bytesPerRow));
        source.set(this.bufferManager.bufferView.subarray(firstRow * rowLength, endRow * rowLength));
        // A write may not go past the last row of a layer
        for (let row = firstRow; row < endRow;) {
            const y = row % TEXTURE_SIZE_2D.y;
            const height = Math.min(endRow - row, TEXTURE_SIZE_2D.y - y);
            this.device.queue.writeTexture(
                { texture: this._gpuTexture, origin: { x: 0, y, z: Math.floor(row / TEXTURE_SIZE_2D.y) } },
                source, { offset: (row - firstRow) * bytesPerRow, bytesPerRow },
                { width: TEXTURE_SIZE_2D.x, height }
            );
            row += height;
        }
    }

    // Reconstruct GPUBuffer from BufferManager, necessary if BufferManager is resized, whose data changed from byteOffset on
    reconstruct = (byteOffset: number = 0) => {
        // Only reconstruct if gpuTexture needs to be recreated
        if (4 * this.gpuTextureSize.x * this.gpuTextureSize.y * this.gpuTextureSize.z < this.bufferManager.length) {
            // Destroy old GPUTexture
            this._gpuTexture.destroy();
            // Update gpuTextureSize
            this.gpuTextureSize = this.neededSize();
            // Rereate GPUTexture
            this._gpuTexture = this.createTexture();
            // The new one is zero
            this.uploadedLength = byteOffset = 0;
        }
        this.upload(byteOffset / this.BYTES_PER_ELEMENT, Math.max(this.uploadedLength, this.bufferManager.length));
        this.uploadedLength = this.bufferManager.length;
    }

    // Update GPUBuffer partially or fully from BufferManager if data has changed
    update = (byteOffset: number = 0, length: number = this.bufferManager.length) => {
        const elementOffset = byteOffset / this.BYTES_PER_ELEMENT;
        this.upload(elementOffset, elementOffset + length);
    }

    destroy = () => {
        // Destroy GPUBuffer
        this._gpuTexture.destroy();
        // Release GPUBuffer from BufferManager
        this.bufferManager.releaseGPUBuffer();
    }
}