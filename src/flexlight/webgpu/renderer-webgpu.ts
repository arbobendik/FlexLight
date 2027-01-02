"use strict";

import { ApiType, Renderer } from "../common/renderer";
import { Scene } from "../common/scene/scene";
import { Camera } from "../common/scene/camera";
import { Config } from "../common/config";
import { Prototype } from "../common/scene/prototype";
import { Texture } from "../common/scene/texture";
import { Matrix, Vector } from "../common/lib/math";
import { BufferToGPUBuffer } from "./buffer-to-gpu/buffer-to-gpubuffer";
import { BufferToRGBA } from "./buffer-to-gpu/buffer-to-rgba";
import { EnvironmentMapWebGPU } from "./environment-map-webgpu";
import { AntialiasingModule, WebGPUAntialiasingType } from "./antialiasing/antialiasing-module";
import { FXAA } from "./antialiasing/fxaa";
import { TAA } from "./antialiasing/taa";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import PathtracerDepthShader from './shaders/pathtracer-depth.wgsl';
// @ts-ignore
import UniformsSource from './shaders/uniforms.wgsl';
// @ts-ignore
import PathtracerRasterShader from './shaders/pathtracer-raster.wgsl';
// @ts-ignore
import PathtracerCanvasShader from './shaders/canvas.wgsl';
// @ts-ignore
import TonemapSource from './shaders/tonemap.wgsl';


export interface WebGPUReferences {
    context: GPUCanvasContext;
    device: GPUDevice;
}

type LayoutEntry = Omit<GPUBindGroupLayoutEntry, "binding" | "visibility"> & { visibility?: number };

export const UNIFORM: LayoutEntry = { buffer: { type: "uniform" } };
export const READ_STORAGE: LayoutEntry = { buffer: { type: "read-only-storage" } };
export const WRITE_STORAGE: LayoutEntry = { buffer: { type: "storage" } };
export const FLOAT_TEXTURE: LayoutEntry = { texture: { sampleType: "unfilterable-float", viewDimension: "2d" } };
export const FLOAT_LAYERS: LayoutEntry = { texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } };
export const UINT_LAYERS: LayoutEntry = { texture: { sampleType: "uint", viewDimension: "2d-array" } };
export const UINT_TEXTURE: LayoutEntry = { texture: { sampleType: "uint", viewDimension: "2d" } };
export const written = (format: GPUTextureFormat, viewDimension: "2d" | "2d-array" = "2d"): LayoutEntry => ({ storageTexture: { access: "write-only", format, viewDimension } });

// A layout of entries bound in their order, for the given stages unless an entry names its own
export const createLayout = (device: GPUDevice, visibility: number, ...entries: Array<LayoutEntry>): GPUBindGroupLayout =>
    device.createBindGroupLayout({ entries: entries.map((entry, binding) => ({ binding, visibility, ...entry })) });

// A group of resources bound in their order
export const createGroup = (device: GPUDevice, label: string, layout: GPUBindGroupLayout, ...resources: Array<GPUBindingResource>): GPUBindGroup =>
    device.createBindGroup({ label, layout, entries: resources.map((resource, binding) => ({ binding, resource })) });
export const whole = (...buffers: Array<GPUBuffer>): Array<GPUBindingResource> => buffers.map(buffer => ({ buffer }));

// A compute pass of one pipeline
export const encodeCompute = (commandEncoder: GPUCommandEncoder, pipeline: GPUComputePipeline, clusterDims: Vector<2>, ...groups: Array<GPUBindGroup | undefined>): void => {
    const encoder = commandEncoder.beginComputePass();
    // Set the storage buffers and textures for compute pass
    encoder.setPipeline(pipeline);
    groups.forEach((group, i) => encoder.setBindGroup(i, group));
    encoder.dispatchWorkgroups(clusterDims.x, clusterDims.y);
    // End compute pass
    encoder.end();
};

// A matrix as the uniforms hold it, by columns of four numbers
export const columns = (matrix: Matrix<3, 3>): Array<number> => [0, 1, 2].flatMap(i => [matrix[0]![i]!, matrix[1]![i]!, matrix[2]![i]!, 0]);

// Recursively destroy GPUBuffer/GPUTexture handles, including those nested inside plain-object wrappers
const destroyResources = (value: unknown): void => {
    if (!value || typeof value !== "object") return;
    if ("destroy" in value && typeof (value as { destroy?: unknown }).destroy === "function") {
        (value as { destroy: () => void }).destroy();
        return;
    }
    for (const child of Object.values(value)) destroyResources(child);
};

export interface SharedBindGroupLayouts {
    depthGroupLayout: GPUBindGroupLayout;
    rasterRenderGroupLayout: GPUBindGroupLayout;
    rasterGeometryGroupLayout: GPUBindGroupLayout;
    rasterDynamicGroupLayout: GPUBindGroupLayout;
    computeGeometryGroupLayout: GPUBindGroupLayout;
    computeTextureGroupLayout: GPUBindGroupLayout;
    computeDynamicGroupLayout: GPUBindGroupLayout;
    computeRenderGroupLayout: GPUBindGroupLayout;
    postDynamicGroupLayout: GPUBindGroupLayout;
    canvasGroupLayout: GPUBindGroupLayout;
}

export interface SharedBindGroups {
    depthGroup: GPUBindGroup;
    rasterRenderGroup: GPUBindGroup;
    rasterGeometryGroup: GPUBindGroup;
    rasterDynamicGroup: GPUBindGroup;
    computeRenderGroup: GPUBindGroup;
    computeTextureGroup: GPUBindGroup;
    computeGeometryGroup: GPUBindGroup;
    computeDynamicGroup: GPUBindGroup;
    canvasGroup: GPUBindGroup;
    postDynamicGroup: GPUBindGroup;
}

export interface SharedPipelines {
    depthPipeline: GPURenderPipeline;
    rasterPipeline: GPURenderPipeline;
    canvasPipeline: GPUComputePipeline;
}

export interface SharedSizedResources {
    depthBuffer: GPUBuffer;
    offsetBuffer: GPUBuffer;
    absolutePositionTexture: GPUTexture;
    uvTexture: GPUTexture;
    canvasIn: GPUTexture;
}

export interface SharedGPUBufferManagers {
    // Pototype GPU Buffer Managers
    triangleGPUManager: BufferToRGBA<Float16Array<ArrayBuffer>>;
    BVHGPUManager: BufferToRGBA<Uint32Array<ArrayBuffer>>;
    boundingVertexGPUManager: BufferToRGBA<Float16Array<ArrayBuffer>>;
    // Light GPU Managers
    lightGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
    // Texture GPU Managers
    textureInstanceGPUManager: BufferToGPUBuffer<Uint32Array<ArrayBuffer>>;
    textureDataGPUManager: BufferToRGBA<Uint8Array<ArrayBuffer>>;
    environmentMapGPUManager: EnvironmentMapWebGPU;
    // Scene GPU Managers
    instanceUintGPUManager: BufferToGPUBuffer<Uint32Array<ArrayBuffer>>;
    instanceTransformGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
    instanceMaterialGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
    instanceBVHGPUManager: BufferToGPUBuffer<Uint32Array<ArrayBuffer>>;
    instanceBoundingVertexGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
}

// Milliseconds without an answer from the graphics card after which the page says so, which on a cold start came in under half a second
const SILENCE = 10000;
// Of the offset buffer for each pixel
const OFFSET_BYTES = 2 * 4;

export abstract class RendererWGPU extends Renderer {
    readonly api: ApiType = "webgpu";

    // Track if engine is running
    protected isRunning: boolean = false;
    protected antialiasingModule: AntialiasingModule | undefined;
    private antialiasing: WebGPUAntialiasingType;
    protected environmentMapGPUManager: EnvironmentMapWebGPU | undefined;
    // Requested at once for the path tracer's first start, released as the renderer halts
    protected references: Promise<WebGPUReferences | undefined> | undefined;

    constructor(scene: Scene, canvas: HTMLCanvasElement, camera: Camera, config: Config) {
        super(scene, canvas, camera, config);
        // Check for WebGPU support first by seeing if navigator.gpu even exists
        if (!navigator.gpu) throw new Error("WebGPU not supported");
    }

    halt = (): boolean => {
        // Unbind GPUBuffers
        this.releaseGPUBuffers();
        // Also release environment map
        this.environmentMapGPUManager?.destroy();
        this.environmentMapGPUManager = undefined;
        this.scene.environmentMapManager.releaseGPUBuffer();

        let wasRunning = this.isRunning;
        this.isRunning = false;
        this.cancelFrame();
        this.references = undefined;
        this.antialiasingModule?.destroy();
        this.antialiasingModule = undefined;
        this.antialiasing = undefined;
        return wasRunning;
    }

    protected async requestWebGPUReferences(): Promise<WebGPUReferences> {
        let context = this.canvas.getContext("webgpu");
        if (!context) throw new Error("Failed to get webgpu context");
        // Asked for while the driver recovers, neither the adapter nor its device may ever come, nor an error
        const silence = setTimeout(() => console.error("The graphics card doesn't answer, the picture comes once it does, else end the browser and start it again"), SILENCE);
        const adapter = await navigator.gpu.requestAdapter();
        if (!adapter) clearTimeout(silence);
        if (!adapter) throw new Error("Failed to request adapter");
        // A device keeps to WebGPU's default limits unless asked for more, and a large canvas needs larger buffers
        const { maxStorageBufferBindingSize, maxBufferSize } = adapter.limits;
        const device = await adapter.requestDevice({ /*requiredFeatures: ["float16"],*/ requiredLimits: { maxStorageBufferBindingSize, maxBufferSize } }).finally(() => clearTimeout(silence));
        // Shaders that don't compile and every other error of the device
        device.addEventListener("uncapturederror", ({ error }) => console.error("WebGPU failed, the picture may stay black:", error.message));
        device.lost.then(({ message, reason }) => {
            if (reason === "destroyed") return;
            console.error("The graphics device was lost, the picture comes back once the browser gives it back, else reload the page:", message);
            this.onDeviceLost();
        });
        return { context, device };
    }

    // Those of the prototypes and the textures with the renderer's own entries behind
    protected createSharedBindGroupLayouts(device: GPUDevice, geometryEntries: Array<LayoutEntry> = [], textureEntries: Array<LayoutEntry> = []): SharedBindGroupLayouts {
        const { VERTEX, FRAGMENT, COMPUTE } = GPUShaderStage;
        return {
            depthGroupLayout: createLayout(device, FRAGMENT, WRITE_STORAGE),  // depth
            rasterRenderGroupLayout: createLayout(device, FRAGMENT,
                READ_STORAGE,           // depth
                WRITE_STORAGE,          // offset texture
                written("rgba32float"), // 3d positions
                written("rg32float")    // uvs
            ),
            rasterGeometryGroupLayout: createLayout(device, VERTEX, FLOAT_LAYERS),  // prototype triangles
            rasterDynamicGroupLayout: createLayout(device, VERTEX,
                { ...UNIFORM, visibility: VERTEX | FRAGMENT },  // uniforms
                { ...UNIFORM, visibility: VERTEX | FRAGMENT },  // uniforms
                READ_STORAGE,                                   // instances uint
                READ_STORAGE                                    // instances transform
            ),
            computeGeometryGroupLayout: createLayout(device, COMPUTE,
                FLOAT_LAYERS,   // prototype triangles
                UINT_LAYERS,    // prototype bvh
                FLOAT_LAYERS,   // prototype bounding vertices
                ...geometryEntries
            ),
            computeTextureGroupLayout: createLayout(device, COMPUTE,
                UINT_LAYERS,                                                // texture data buffer
                READ_STORAGE,                                               // texture instance buffer
                { texture: { sampleType: "float", viewDimension: "2d" } },  // environment map
                { sampler: { type: "filtering" } },                         // environment map sampler
                ...textureEntries
            ),
            computeDynamicGroupLayout: createLayout(device, COMPUTE,
                UNIFORM,        // uniforms
                UNIFORM,        // uniforms
                READ_STORAGE,   // light sources

                READ_STORAGE,   // instances uint
                READ_STORAGE,   // instances transform
                READ_STORAGE,   // instances material
                READ_STORAGE,   // instances bvh
                READ_STORAGE    // instances bounding vertices
            ),
            computeRenderGroupLayout: createLayout(device, COMPUTE,
                written("rgba32float", "2d-array"), // output
                READ_STORAGE,                       // offset texture
                FLOAT_TEXTURE,                      // 3d positions
                FLOAT_TEXTURE                       // uvs
            ),
            postDynamicGroupLayout: createLayout(device, COMPUTE, UNIFORM, UNIFORM),  // uniforms
            canvasGroupLayout: createLayout(device, COMPUTE,
                FLOAT_TEXTURE,          // compute output
                written("rgba8unorm")   // canvas target
            )
        };
    }

    protected swapAntialiasing(device: GPUDevice): void {
        // Swap antialiasing program if needed
        // console.log (this.antialiasing, this.config.antialiasing);
        if (this.antialiasing === this.config.antialiasing) return;
        this.antialiasingModule?.destroy();
        // Use internal antialiasing variable for actual state of antialiasing.
        this.antialiasing = this.config.antialiasing;
        switch (this.config.antialiasing) {
            case "fxaa":
                this.antialiasingModule = new FXAA(device, this.canvas);
                break;
            case "taa":
                this.antialiasingModule = new TAA(device, this.canvas);
                break;
            default:
                this.antialiasingModule = undefined;
        }
    }

    protected destroySizedResources(resources: SharedSizedResources | undefined): void {
        destroyResources(resources);
    }

    // Pixels for which a storage buffer of the given bytes suffices, the largest being the offset buffer
    protected maxPixels(bytes: number): number { return bytes / OFFSET_BYTES; }

    // Gives the canvas the size of the page and the settings, as far as the device allows buffers for it
    protected createSharedSizedResources(device: GPUDevice, previous: SharedSizedResources | undefined): SharedSizedResources {
        const { maxStorageBufferBindingSize, maxBufferSize } = device.limits;
        const [width, height] = this.fitCanvas(this.maxPixels(Math.min(maxStorageBufferBindingSize, maxBufferSize)));

        // Free old textures and buffers if they exist (including nested handles such as restirResources)
        this.destroySizedResources(previous);

        // Create new textures and buffers
        const depthBuffer = device.createBuffer({ size: height * width * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST });
        const offsetBuffer = device.createBuffer({ size: width * height * OFFSET_BYTES, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST });

        const absolutePositionTexture = device.createTexture({ size: [width, height], format: "rgba32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
        const uvTexture = device.createTexture({ size: [width, height], format: "rg32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
        // Init temporal render texture
        const canvasIn = device.createTexture({ size: [width, height], format: "rgba32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });

        // Create new canvas size dependent resources
        return { depthBuffer, offsetBuffer, absolutePositionTexture, uvTexture, canvasIn };
    }

    // Link GPUBufferManagers to BufferManagers
    protected createSharedGPUManagers(device: GPUDevice, mipmapped: boolean): SharedGPUBufferManagers {
        this.environmentMapGPUManager?.destroy();
        this.environmentMapGPUManager = new EnvironmentMapWebGPU(device, this.scene, "environment map", mipmapped);
        return {
            // Prototype GPU Managers
            triangleGPUManager: new BufferToRGBA<Float16Array<ArrayBuffer>>(Prototype.triangleManager, device, "float", "triangle buffer"),
            BVHGPUManager: new BufferToRGBA<Uint32Array<ArrayBuffer>>(Prototype.BVHManager, device, "uint", "bvh buffer"),
            boundingVertexGPUManager: new BufferToRGBA<Float16Array<ArrayBuffer>>(Prototype.boundingVertexManager, device, "float", "bounding vertex buffer"),
            // Texture GPU Managers
            textureInstanceGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(Texture.textureInstanceBufferManager, device, "texture instance buffer"),
            textureDataGPUManager: new BufferToRGBA<Uint8Array<ArrayBuffer>>(Texture.textureDataBufferManager, device, "uint", "texture data buffer"),
            // Environment Map GPU Manager
            environmentMapGPUManager: this.environmentMapGPUManager,
            // Scene GPU Managers
            instanceUintGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceUintManager, device, "instance uint buffer"),
            instanceTransformGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceTransformManager, device, "instance transform buffer"),
            instanceMaterialGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceMaterialManager, device, "instance material buffer"),

            instanceBVHGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceBVHManager, device, "instance bvh buffer"),
            instanceBoundingVertexGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceBoundingVertexManager, device, "instance bounding vertex buffer"),
            lightGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.lightManager, device, "light buffer")
        };
    }

    // Fill render binding groups, those of the prototypes and the textures with the renderer's own resources behind
    protected createSharedBindGroups(
        device: GPUDevice, layouts: SharedBindGroupLayouts, sized: SharedSizedResources, managers: SharedGPUBufferManagers, uniforms: Array<GPUBuffer>,
        computeTarget: GPUTextureView, canvasTarget: GPUTexture, geometryResources: Array<GPUBindingResource> = [], textureResources: Array<GPUBindingResource> = []
    ): SharedBindGroups {
        const { depthBuffer, offsetBuffer, absolutePositionTexture, uvTexture, canvasIn } = sized;
        const triangles = managers.triangleGPUManager.gpuResource, instances = whole(managers.instanceUintGPUManager.gpuResource, managers.instanceTransformGPUManager.gpuResource);
        return {
            depthGroup: createGroup(device, "depth buffer for depth testing raster pass", layouts.depthGroupLayout, ...whole(depthBuffer)),
            rasterRenderGroup: createGroup(device, "render output group for raster pass", layouts.rasterRenderGroupLayout,
                ...whole(depthBuffer, offsetBuffer), absolutePositionTexture.createView(), uvTexture.createView()),
            computeRenderGroup: createGroup(device, "render input group for compute pass", layouts.computeRenderGroupLayout,
                computeTarget, ...whole(offsetBuffer), absolutePositionTexture.createView(), uvTexture.createView()),
            canvasGroup: createGroup(device, "render input group for canvas pass", layouts.canvasGroupLayout, canvasIn.createView({ dimension: "2d" }), canvasTarget.createView()),
            // Create buffer groups with static buffers
            rasterGeometryGroup: createGroup(device, "bind group for raster geometry pass", layouts.rasterGeometryGroupLayout, triangles),
            computeGeometryGroup: createGroup(device, "bind group for compute geometry pass", layouts.computeGeometryGroupLayout,
                triangles, managers.BVHGPUManager.gpuResource, managers.boundingVertexGPUManager.gpuResource, ...geometryResources),
            computeTextureGroup: createGroup(device, "bind group for compute texture pass", layouts.computeTextureGroupLayout,
                managers.textureDataGPUManager.gpuResource, ...whole(managers.textureInstanceGPUManager.gpuResource),
                managers.environmentMapGPUManager.gpuResource, managers.environmentMapGPUManager.gpuSampler, ...textureResources),
            // Create buffer groups with dynamic buffers
            rasterDynamicGroup: createGroup(device, "dynamic binding group for raster pass", layouts.rasterDynamicGroupLayout, ...whole(...uniforms), ...instances),
            computeDynamicGroup: createGroup(device, "dynamic binding group for compute pass", layouts.computeDynamicGroupLayout,
                ...whole(...uniforms, managers.lightGPUManager.gpuResource), ...instances,
                ...whole(managers.instanceMaterialGPUManager.gpuResource, managers.instanceBVHGPUManager.gpuResource, managers.instanceBoundingVertexGPUManager.gpuResource)),
            postDynamicGroup: createGroup(device, "dynamic binding group for post processing passes", layouts.postDynamicGroupLayout, ...whole(...uniforms))
        };
    }

    protected encodeRaster(
        commandEncoder: GPUCommandEncoder, renderPassDescriptor: GPURenderPassDescriptor, sized: SharedSizedResources,
        pipelines: SharedPipelines, groups: SharedBindGroups, totalTriangleCount: number
    ): void {
        commandEncoder.clearBuffer(sized.depthBuffer);
        commandEncoder.clearBuffer(sized.offsetBuffer);
        // if (sized.shiftLock) commandEncoder.clearBuffer(sized.shiftLock);

        // All rendering commands happen in a render pass
        let depthEncoder = commandEncoder.beginRenderPass(renderPassDescriptor);
        // Set the pipeline to use when drawing
        depthEncoder.setPipeline(pipelines.depthPipeline);
        // Set storage buffers for rester pass
        depthEncoder.setBindGroup(0, groups.depthGroup);
        depthEncoder.setBindGroup(1, groups.rasterGeometryGroup);
        depthEncoder.setBindGroup(2, groups.rasterDynamicGroup);
        // Draw vertices using the previously set pipeline
        depthEncoder.draw(3, totalTriangleCount);
        // End the render pass
        depthEncoder.end();

        // All rendering commands happen in a render pass
        let renderEncoder = commandEncoder.beginRenderPass(renderPassDescriptor);
        // Set the pipeline to use when drawing
        renderEncoder.setPipeline(pipelines.rasterPipeline);
        // Set storage buffers for rester pass
        renderEncoder.setBindGroup(0, groups.rasterRenderGroup);
        renderEncoder.setBindGroup(1, groups.rasterGeometryGroup);
        renderEncoder.setBindGroup(2, groups.rasterDynamicGroup);
        // Draw vertices using the previously set pipeline
        renderEncoder.draw(3, totalTriangleCount);
        // End the render pass
        renderEncoder.end();
    }

    protected createSharedPipelines(device: GPUDevice, layouts: SharedBindGroupLayouts): SharedPipelines {
        const { rasterGeometryGroupLayout, rasterDynamicGroupLayout } = layouts;
        return {
            depthPipeline: this.createRenderPipeline(device, UniformsSource + PathtracerDepthShader, "depth pipeline", layouts.depthGroupLayout, rasterGeometryGroupLayout, rasterDynamicGroupLayout),
            rasterPipeline: this.createRenderPipeline(device, UniformsSource + PathtracerRasterShader, "raster pipeline", layouts.rasterRenderGroupLayout, rasterGeometryGroupLayout, rasterDynamicGroupLayout),
            // Pipeline for rendering to canvas
            canvasPipeline: this.createComputePipeline(device, TonemapSource + PathtracerCanvasShader, "canvas pipeline", layouts.canvasGroupLayout, layouts.postDynamicGroupLayout)
        };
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
}
