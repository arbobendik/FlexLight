'use strict';

import { Matrix, Vector, vector_scale } from '../../common/lib/math';
import { AntialiasingModule } from './antialiasing-module';
import { WebGPUAntialiasingType } from '../../../flexlight';
// @ts-ignore
import TAAShader from '../shaders/taa.wgsl';

const FRAMES: number = 8;
// const GOLDEN_RATIO: number = 2.236067977499790; // sqrt(5)

export class TAA extends AntialiasingModule {
    readonly type: WebGPUAntialiasingType = "taa";
    private randomVecs: Matrix<typeof FRAMES, 2>;

    constructor(device: GPUDevice, canvas: HTMLCanvasElement) {
        super(device, canvas, "taa pipeline", TAAShader, FRAMES);
        this.randomVecs = this.generateHaltonSequence(FRAMES);
    }

    override renderFrame(commandEncoder: GPUCommandEncoder): void {
        this.frameIndex = (this.frameIndex + 1) % FRAMES;
        // frame_index, frames, random_vec.xy
        const taaParams = new Float32Array([
            this.frameIndex,
            FRAMES,
            this.randomVecs[this.frameIndex]!.x,
            this.randomVecs[this.frameIndex]!.y
        ]);

        this.device.queue.writeBuffer(this.uniformBuffer, 0, taaParams);
        super.renderFrame(commandEncoder);
    }

    jitter = (): Vector<2> => {
        let frameIndex = (this.frameIndex + 1) % FRAMES;
        let scale = 0.4 / Math.min(this.canvas.width, this.canvas.height);
        return vector_scale(this.randomVecs[frameIndex]!, scale);
    }

    private generateHaltonSequence(n: number): Matrix<typeof FRAMES, 2> {
        const vecs = new Matrix<typeof FRAMES, 2>({ matrix_height: n, matrix_width: 2 });
        
        for (let i = 0; i < n; i++) {
            vecs[i] = new Vector(
                this.halton(i, 2) - 0.5,  // Base 2 for x coordinate
                this.halton(i, 3) - 0.5   // Base 3 for y coordinate
            );
        }
        
        return vecs;
    }

    private halton(index: number, base: number): number {
        let result: number = 0;
        let f: number = 1;
        
        while (index > 0) {
            f = f / base;
            result = result + f * (index % base);
            index = Math.floor(index / base);
        }
        
        return result;
    }
}