'use strict';

import { Vector } from '../../common/lib/math';
import { FRAMES, nextJitter, RANDOM_VECS } from '../../common/lib/jitter';
import { AntialiasingModule } from './antialiasing-module';
import { WebGPUAntialiasingType } from '../../../flexlight';
// @ts-ignore
import TAAShader from '../shaders/taa.wgsl';

// const GOLDEN_RATIO: number = 2.236067977499790; // sqrt(5)

export class TAA extends AntialiasingModule {
    readonly type: WebGPUAntialiasingType = "taa";

    constructor(device: GPUDevice, canvas: HTMLCanvasElement) {
        super(device, canvas, "taa pipeline", TAAShader, FRAMES);
    }

    override renderFrame(commandEncoder: GPUCommandEncoder): void {
        // frame_index, frames, random_vec.xy
        const taaParams = new Float32Array([
            this.frameIndex,
            FRAMES,
            RANDOM_VECS[this.frameIndex]!.x,
            RANDOM_VECS[this.frameIndex]!.y
        ]);

        this.device.queue.writeBuffer(this.uniformBuffer, 0, taaParams);
        super.renderFrame(commandEncoder);
        this.frameIndex = (this.frameIndex + 1) % FRAMES;
    }

    jitter = (): Vector<2> => nextJitter(this.frameIndex, this.canvas);
}
