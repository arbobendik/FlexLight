"use strict";

import { BufferToGPU } from "../buffer/buffer-to-gpu";
import { Vector } from "../lib/math";
import { decodeRGBE } from "./hdri";


export interface EnvironmentMap {
    // imageData: ImageData;
    imageArray: Float16Array | Float32Array;
    imageSize: Vector<2>;
    gamma: number;
    exposure: number;
}

export class EnvironmentMap implements EnvironmentMap {
    constructor(dataView: DataView, exposure: number = 1, gamma: number = 1, whitePoint: number = Infinity) {

        // console.log(DataView.prototype.buffer);
        
        const hdriData = decodeRGBE(dataView);
        this.exposure = exposure * hdriData.exposure;
        this.gamma = gamma * hdriData.gamma;
        this.imageArray = hdriData.data;

        for (let i = 0, j = 0; i < hdriData.data.length; i += 3, j += 3) {
            this.imageArray[j] = Math.pow(hdriData.data[i]! * this.exposure, 1 / this.gamma);
            this.imageArray[j + 1] = Math.pow(hdriData.data[i + 1]! * this.exposure, 1 / this.gamma);
            this.imageArray[j + 2] = Math.pow(hdriData.data[i + 2]! * this.exposure, 1 / this.gamma);
        }

        // Cut only where the scene asks for a white point
        if (whitePoint < Infinity) for (let i = 0; i < this.imageArray.length; i ++) this.imageArray[i] = Math.min(this.imageArray[i]!, whitePoint);

        // this.imageData = new ImageData(imageArray, hdriData.width, hdriData.height);
        this.imageSize = new Vector(hdriData.width, hdriData.height);
        /*
        var canvas = document.createElement('canvas');
        var ctx = canvas.getContext('2d')!;
        canvas.width = this.imageData.width;
        canvas.height = this.imageData.height;
        ctx.putImageData(this.imageData, 0, 0);

        var image = new Image();
        image.src = canvas.toDataURL();
        
        console.log("Environment map image: ", image);
        */
    }
}

// Texels as RGBA half floats, divided by the scale in their last channel, the power of two that brings the brightest into half floats' range
export const environmentTexels = (source: EnvironmentMap): Float16Array<ArrayBuffer> => {
    const { imageArray } = source, texels = new Float16Array(source.imageSize.x * source.imageSize.y * 4);
    let scale = 1;
    for (const value of imageArray) while (value > 65504 * scale) scale *= 2;
    for (let i = 0, j = 0; i < imageArray.length; i += 3, j += 4) {
        texels[j] = imageArray[i]! / scale;
        texels[j + 1] = imageArray[i + 1]! / scale;
        texels[j + 2] = imageArray[i + 2]! / scale;
        texels[j + 3] = scale;
    }
    return texels;
};

// Maximal width of the luminance distribution used to importance sample the environment map
const CDF_WIDTH = 1024;

// Per row CDFs of texel luminance times solid angle, the last column holds the marginal CDF of the rows.
// The second channel holds the probability of each cell, respectively each row.
export const luminanceCDF = (source: EnvironmentMap): { data: Float32Array<ArrayBuffer>, width: number, height: number } => {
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
    return { data, width: w + 1, height: h };
};

export class EnvironmentMapManager {
    private _environmentMap: EnvironmentMap; 
    private _gpuBuffer: BufferToGPU | undefined = undefined;

    get environmentMap () { return this._environmentMap; }
    set environmentMap (environmentMap: EnvironmentMap) { 
        this._environmentMap = environmentMap;
    }

    constructor(environmentMap: EnvironmentMap | undefined = undefined) {
        this._environmentMap = environmentMap ?? { imageArray: new Float16Array([1, 1, 1]), imageSize: new Vector(1, 1), gamma: 1, exposure: 1 };
    }

    bindGPUBuffer(gpuBuffer: BufferToGPU) {
        if (this._gpuBuffer) throw new Error("EnvironmentMapManager.bindGPUBuffer(): GPUBuffer already bound");
        this._gpuBuffer = gpuBuffer;
    }

    releaseGPUBuffer() {
        this._gpuBuffer = undefined;
    }
}