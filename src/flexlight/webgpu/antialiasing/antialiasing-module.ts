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
    protected texture: GPUTexture | undefined;

    constructor(device: GPUDevice, canvas: HTMLCanvasElement, layers: number) {
        this.device = device;
        this.canvas = canvas;
        this.layers = layers;

        this.uniformBuffer = device.createBuffer({
            size: 16,
            usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST
        });

        // Create initial texture
        this.createTexture();
    }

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

    abstract createBindGroup(textureOut: GPUTexture): void;
    abstract renderFrame(commandEncoder: GPUCommandEncoder): void;
}
