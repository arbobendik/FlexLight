"use strict";

import { AntialiasingModule } from './antialiasing-module';
import { WebGPUAntialiasingType } from '../../../flexlight';
// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import FXAAShader from '../shaders/fxaa.wgsl';

export class FXAA extends AntialiasingModule {
    readonly type: WebGPUAntialiasingType = "fxaa";

    constructor(device: GPUDevice, canvas: HTMLCanvasElement) {
        // Create texture for FXAA input
        super(device, canvas, "fxaa pipeline", FXAAShader, 1);

        const fxaaParams = new Float32Array([
            1.0 / 16.0,
            1.0 / 4.0,
            1.0 / 4.0
        ]);

        device.queue.writeBuffer(this.uniformBuffer, 0, fxaaParams);
    }
}
