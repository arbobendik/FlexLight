"use strict";

import { AntialiasingModule } from './antialiasing-module';
import { WebGPUAntialiasingType } from '../../../flexlight';
// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import FXAAShader from '../shaders/fxaa.wgsl';

export class FXAA extends AntialiasingModule {
    readonly type: WebGPUAntialiasingType = "fxaa";
    private pipeline: GPUComputePipeline;
    private bindGroupLayout: GPUBindGroupLayout;
    private bindGroup: GPUBindGroup | undefined;

    constructor(device: GPUDevice, canvas: HTMLCanvasElement) {
        // Create texture for FXAA input
        super(device, canvas, 1);
        
        this.bindGroupLayout = device.createBindGroupLayout({
            entries: [
                { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float" } },
                { binding: 1, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d" } },
                { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } }
            ]
        });

        // Create pipeline
        this.pipeline = device.createComputePipeline({
            label: "fxaa pipeline",
            layout: device.createPipelineLayout({ bindGroupLayouts: [ this.bindGroupLayout ] }),
            compute: {
                module: device.createShaderModule({ code: FXAAShader }),
                entryPoint: "compute"
            }
        });


        const fxaaParams = new Float32Array([
            1.0 / 16.0,
            1.0 / 4.0,
            1.0 / 4.0
        ]);

        device.queue.writeBuffer(this.uniformBuffer, 0, fxaaParams);
    }

    createBindGroup(textureOut: GPUTexture): void {
        if (!this.texture) throw new Error("Texture not created. Attempting to create bind group.");

        this.bindGroup = this.device.createBindGroup({
            layout: this.bindGroupLayout,
            entries: [
                { binding: 0, resource: this.texture.createView() },
                { binding: 1, resource: textureOut.createView() },
                { binding: 2, resource: { buffer: this.uniformBuffer }}
            ]
        });
    }

    renderFrame(commandEncoder: GPUCommandEncoder): void {
        if (!this.bindGroup) throw new Error("Bind group not created. Attempting to render frame.");

        const computePass = commandEncoder.beginComputePass();
        computePass.setPipeline(this.pipeline);
        computePass.setBindGroup(0, this.bindGroup);

        // Dispatch workgroups (32x32 threads per workgroup)
        const workgroupsX = Math.ceil(this.canvas.width / 8);
        const workgroupsY = Math.ceil(this.canvas.height / 8);
        computePass.dispatchWorkgroups(workgroupsX, workgroupsY);
        computePass.end();
    }
}
