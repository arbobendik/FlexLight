"use strict";

export type WebGPUAntialiasingType = "fxaa" | "taa" | undefined;

// A compute pass from the module's own texture, of as many layers as it keeps frames, to the picture
export abstract class AntialiasingModule {
    abstract type: WebGPUAntialiasingType;

    protected device: GPUDevice;
    protected canvas: HTMLCanvasElement;
    protected uniformBuffer: GPUBuffer;
    // Layer the next frame is drawn into
    protected frameIndex: number = 0;
    private layers: number;
    private pipeline: GPUComputePipeline;
    private texture: GPUTexture | undefined;
    private bindGroupLayout: GPUBindGroupLayout;
    private bindGroup: GPUBindGroup | undefined;

    constructor(device: GPUDevice, canvas: HTMLCanvasElement, label: string, shader: string, layers: number) {
        this.device = device;
        this.canvas = canvas;
        this.layers = layers;

        this.bindGroupLayout = device.createBindGroupLayout({
            entries: [
                { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: this.dimension } },
                { binding: 1, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d" } },
                { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } }
            ]
        });

        // Create pipeline
        this.pipeline = device.createComputePipeline({
            label,
            layout: device.createPipelineLayout({ bindGroupLayouts: [this.bindGroupLayout] }),
            compute: {
                module: device.createShaderModule({ code: shader }),
                entryPoint: "compute"
            }
        });

        this.uniformBuffer = device.createBuffer({
            size: 16,
            usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST
        });

        // Create initial texture
        this.createTexture();
    }

    private get dimension(): "2d" | "2d-array" { return this.layers > 1 ? "2d-array" : "2d"; }

    get textureInView(): GPUTextureView | undefined {
        return this.texture?.createView({ dimension: "2d", baseArrayLayer: this.frameIndex, arrayLayerCount: 1 });
    }

    get textureInView2dArray(): GPUTextureView | undefined {
        return this.texture?.createView({ dimension: "2d-array", baseArrayLayer: this.frameIndex, arrayLayerCount: 1 });
    }

    createTexture(): void {
        // Free old texture buffers
        this.texture?.destroy();
        this.texture = this.device.createTexture({
            size: [this.canvas.width, this.canvas.height, this.layers],
            format: "rgba32float",
            usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING |
                GPUTextureUsage.COPY_DST | GPUTextureUsage.COPY_SRC
        });
    }

    destroy(): void {
        this.texture?.destroy();
        this.texture = undefined;
        this.uniformBuffer.destroy();
    }

    createBindGroup(textureOut: GPUTexture): void {
        if (!this.texture) throw new Error("Texture not created. Attempting to create bind group.");

        this.bindGroup = this.device.createBindGroup({
            layout: this.bindGroupLayout,
            entries: [
                { binding: 0, resource: this.texture.createView({ dimension: this.dimension, arrayLayerCount: this.layers }) },
                { binding: 1, resource: textureOut.createView() },
                { binding: 2, resource: { buffer: this.uniformBuffer } }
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
