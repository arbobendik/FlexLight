"use strict";

import { ApiType, Renderer } from "../common/renderer";
import { Scene } from "../common/scene/scene";
import { Camera } from "../common/scene/camera";
import { Config } from "../common/config";
import { Vector } from "../common/lib/math";
import { WebIO } from "../common/io";


export interface WebGPUReferences {
    context: GPUCanvasContext;
    device: GPUDevice;
}

// Milliseconds without an answer from the graphics card after which the page says so, which on a cold start came in under half a second
const SILENCE = 10000;

export abstract class RendererWGPU extends Renderer {
    readonly api: ApiType = "webgpu";

    // Track if engine is running
    protected isRunning: boolean = false;

    constructor(scene: Scene, canvas: HTMLCanvasElement, camera: Camera, config: Config) {
        super(scene, canvas, camera, config);
        // Check for WebGPU support first by seeing if navigator.gpu even exists
        if (!navigator.gpu) throw new Error("WebGPU not supported");
    }

    protected async requestWebGPUReferences(): Promise<WebGPUReferences> {
        let context = this.canvas.getContext("webgpu");
        if (!context) throw new Error("Failed to get webgpu context");
        // Asked for while the driver recovers, neither the adapter nor its device may ever come, nor an error
        const silence = setTimeout(() => console.error("The graphics card doesn't answer, the picture comes once it does, else end the browser and start it again"), SILENCE);
        const adapter = await navigator.gpu.requestAdapter();
        if (!adapter) clearTimeout(silence);
        /*
        for (let feature of adapter!.features) {
            console.log(feature);
        }
        */
        if (!adapter) throw new Error("Failed to request adapter");
        const device = await adapter.requestDevice(/*{requiredFeatures: ["float16"]}*//*{ requiredLimits: { maxBufferSize: 1024 * 1024 * 1024 * 4 }}*/).finally(() => clearTimeout(silence));
        // Shaders that don't compile and every other error of the device
        device.addEventListener("uncapturederror", ({ error }) => console.error("WebGPU failed, the picture may stay black:", error.message));
        device.lost.then(({ message, reason }) => {
            if (reason === "destroyed") return;
            console.error("The graphics device was lost, the picture comes back once the browser gives it back, else reload the page:", message);
            this.onDeviceLost();
        });
        return { context, device };
    }

    protected createRenderPipeline (device: GPUDevice, code: string, label: string, ...bindGroupLayouts: Array<GPUBindGroupLayout>) {
        const module = device.createShaderModule({ code });
        return device.createRenderPipeline({
            label: label,
            layout: device.createPipelineLayout({ bindGroupLayouts: bindGroupLayouts }),
            // Vertex shader
            vertex: { module: module, entryPoint: "vertex" },
            // Fragment shader
            fragment: { module: module, entryPoint: "fragment", targets: [{ format: "rgba8unorm" }] },
            // Culling config
            primitive: { topology: "triangle-list", cullMode: "back" }
        });
    }

    protected createComputePipeline (device: GPUDevice, code: string, label: string, ...bindGroupLayouts: Array<GPUBindGroupLayout>) {
        const module = device.createShaderModule({ code });
        return device.createComputePipeline({
            label: label,
            layout: device.createPipelineLayout({ bindGroupLayouts: bindGroupLayouts }),
            compute: { module: module, entryPoint: "compute" }
        });
    }

    protected runRasterPipeline(
        commandEncoder: GPUCommandEncoder,
        pipeline: GPURenderPipeline,
        renderPassDescriptor: GPURenderPassDescriptor,
        triangleCount: number, ...renderGroups: Array<GPUBindGroup>
    ) {
        // All rendering commands happen in a render pass
        const encoder = commandEncoder.beginRenderPass(renderPassDescriptor);
        // Set the pipeline to use when drawing
        encoder.setPipeline(pipeline);
        // Set storage buffers for rester pass
        renderGroups.forEach((group, index) => {
            encoder.setBindGroup(index, group);
        });
        // Draw vertices using the previously set pipeline
        encoder.draw(3, triangleCount);
        // End the render pass
        encoder.end();
    }

    protected runComputePipeline(
        commandEncoder: GPUCommandEncoder,
        pipeline: GPUComputePipeline,
        ...renderGroups: Array<GPUBindGroup>
    ) {
        const clusterDims: Vector<2> = new Vector(Math.ceil(this.canvas.width / 8), Math.ceil(this.canvas.height / 8));
         // Run compute shader
        const encoder = commandEncoder.beginComputePass();
        // Set the storage buffers and textures for compute pass
        encoder.setPipeline(pipeline);
        renderGroups.forEach((group, index) => {
            encoder.setBindGroup(index, group);
        });
        encoder.dispatchWorkgroups(clusterDims.x, clusterDims.y);
        // End compute pass
        encoder.end();
    }
}
