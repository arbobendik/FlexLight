"use strict";

import { RendererWGPU, WebGPUReferences } from "./renderer-webgpu.js";
import { Prototype } from "../common/scene/prototype.js";
import { Texture } from "../common/scene/texture.js";
import { Scene } from "../common/scene/scene.js";
import { Camera } from "../common/scene/camera.js";
import { Config } from "../common/config.js";
// import { AlbedoTexture, EmissiveTexture, MetallicTexture, NormalTexture, RoughnessTexture, Texture } from "../common/scene/texture.js";
// import { Float16Array } from "../common/buffer/float-16-array.js";
import { BufferToGPUBuffer } from "./buffer-to-gpu/buffer-to-gpubuffer.js";
import { BufferToRGBA } from "./buffer-to-gpu/buffer-to-rgba.js";
import { EnvironmentMapWebGPU } from "./environment-map-webgpu.js";
import { Matrix, moore_penrose, Vector } from "../common/lib/math.js";
import { AntialiasingModule, WebGPUAntialiasingType } from "./antialiasing/antialiasing-module.js";
import { FXAA } from "./antialiasing/fxaa.js";
import { TAA } from "./antialiasing/taa.js";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import PathtracerDepthShader from './shaders/pathtracer-depth.wgsl';
// @ts-ignore
import UniformsSource from './shaders/uniforms.wgsl';
// @ts-ignore
import PathtracerRasterShader from './shaders/pathtracer-raster.wgsl';
// @ts-ignore
import PathtracerCanvasShader from './shaders/canvas.wgsl';

// let rasterRenderFormats = ["rgba32float", "rg32float"];

type LayoutEntry = Omit<GPUBindGroupLayoutEntry, "binding" | "visibility"> & { visibility?: number };

export const UNIFORM: LayoutEntry = { buffer: { type: "uniform" } };
export const READ_STORAGE: LayoutEntry = { buffer: { type: "read-only-storage" } };
export const WRITE_STORAGE: LayoutEntry = { buffer: { type: "storage" } };
export const FLOAT_TEXTURE: LayoutEntry = { texture: { sampleType: "unfilterable-float", viewDimension: "2d" } };
export const FLOAT_LAYERS: LayoutEntry = { texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } };
export const UINT_LAYERS: LayoutEntry = { texture: { sampleType: "uint", viewDimension: "2d-array" } };
export const written = (format: GPUTextureFormat, viewDimension: "2d" | "2d-array" = "2d"): LayoutEntry => ({ storageTexture: { access: "write-only", format, viewDimension } });

// A layout of entries bound in their order, for the given stages unless an entry names its own
export const createLayout = (device: GPUDevice, visibility: number, ...entries: Array<LayoutEntry>): GPUBindGroupLayout =>
  device.createBindGroupLayout({ entries: entries.map((entry, binding) => ({ binding, visibility, ...entry })) });
// A group of resources bound in their order
export const createGroup = (device: GPUDevice, label: string, layout: GPUBindGroupLayout, ...resources: Array<GPUBindingResource>): GPUBindGroup =>
  device.createBindGroup({ label, layout, entries: resources.map((resource, binding) => ({ binding, resource })) });

export interface Layouts {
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

export interface Pipelines {
  depthPipeline: GPURenderPipeline;
  rasterPipeline: GPURenderPipeline;
  // Undefined where ReSTIR shades
  computePipeline: GPUComputePipeline | undefined;
  canvasPipeline: GPUComputePipeline;
}

export interface GPUManagers {
  // Pototype GPU Buffer Managers
  triangleGPUManager: BufferToRGBA<Float16Array>;
  BVHGPUManager: BufferToRGBA<Uint32Array<ArrayBuffer>>;
  boundingVertexGPUManager: BufferToRGBA<Float16Array>;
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
  lightGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
}

// All that a preparation of the engine makes and its frames use
export interface Engine {
  device: GPUDevice;
  context: GPUCanvasContext;
  layouts: Layouts;
  pipelines: Pipelines;
  uniformFloatBuffer: GPUBuffer;
  uniformUintBuffer: GPUBuffer;
  gpuManagers: GPUManagers;
}

// Buffers and textures of the canvas' size: the geometry buffer and the picture before the canvas pass
interface SizedResources {
  depthBuffer: GPUBuffer;
  offsetBuffer: GPUBuffer;
  absolutePositionTexture: GPUTexture;
  uvTexture: GPUTexture;
  canvasIn: GPUTexture;
}

// Bind groups of the shading passes
export interface ShadingGroups {
  render: GPUBindGroup;
  texture: GPUBindGroup;
  geometry: GPUBindGroup;
  dynamic: GPUBindGroup;
}

// Rasterizes a geometry buffer, which the path tracer and the rasterizer shade each in their own way, and draws the
// shaded picture to the canvas
export abstract class GeometryRendererWGPU<E extends Engine = Engine> extends RendererWGPU {
  // Requested at once for the first start, released as the renderer halts
  protected references: Promise<WebGPUReferences | undefined> | undefined;
  private resizeHook: (() => void) | undefined;
  // Whether the canvas has the size of the page and the settings
  private isSized: boolean = false;
  protected sizedResources: SizedResources | undefined;
  protected antialiasingModule: AntialiasingModule | undefined;
  private antialiasing: WebGPUAntialiasingType;
  // When the frames last began after a preparation
  protected preparedAt: number = 0;

  // Create new renderer from canvas and setup movement
  constructor (canvas: HTMLCanvasElement, scene: Scene, camera: Camera, config: Config) {
    super(scene, canvas, camera, config);
  }

  // Whether the settings or the scene ask for a new preparation, and taking them over for it
  protected abstract isOutdated(): boolean;
  protected abstract updateEngineState(): void;
  protected abstract createBindGroupLayouts(device: GPUDevice): E["layouts"];
  protected abstract createPipelines(device: GPUDevice, layouts: E["layouts"]): Promise<E["pipelines"]> | E["pipelines"];
  protected abstract createGPUManagers(device: GPUDevice): E["gpuManagers"];
  protected abstract createShadingTarget(): GPUTextureView | undefined;
  // View matrix and inverse in columns, each filled up to four
  protected abstract writeUniforms(engine: E, view: Array<number>, inverseView: Array<number>): void;
  protected abstract shade(engine: E, encoder: GPUCommandEncoder, target: GPUTextureView, groups: ShadingGroups): void;
  // The renderer's own resources behind the shared ones of the prototypes' and the textures' group
  protected geometryResources(_engine: E): Array<GPUBindingResource> { return []; }
  protected textureResources(_engine: E): Array<GPUBindingResource> { return []; }
  // Whether a frame can be drawn, asked once the scene's buffers are uploaded
  protected isReady(_engine: E, _triangleCount: number): boolean { return true; }

  private releaseBuffers(): void {
    for (const manager of [
      Prototype.triangleManager, Prototype.BVHManager, Prototype.boundingVertexManager, Texture.textureInstanceBufferManager, Texture.textureDataBufferManager,
      this.scene.instanceUintManager, this.scene.instanceTransformManager, this.scene.instanceMaterialManager, this.scene.instanceBVHManager,
      this.scene.instanceBoundingVertexManager, this.scene.lightManager, this.scene.lightTreeManager
    ]) manager.releaseGPUBuffer();
  }

  halt(): boolean {
    // Unbind GPUBuffers
    this.releaseBuffers();
    // Also release environment map
    this.scene.environmentMapManager.releaseGPUBuffer();

    let wasRunning = this.isRunning;
    this.isRunning = false;
    this.references = undefined;
    if (this.resizeHook) window.removeEventListener("resize", this.resizeHook);
    return wasRunning;
  }

  // Free old textures and buffers if they exist
  protected destroyAll(resources: object | undefined): void {
    if (resources) for (let [_key, resource] of Object.entries(resources)) try { resource.destroy(); } catch {}
  }

  protected resize(device: GPUDevice): void {
    this.isSized = true;
    let width = Math.round(this.canvas.clientWidth * this.config.renderResolution);
    let height = Math.round(this.canvas.clientHeight * this.config.renderResolution);

    this.canvas.width = width;
    this.canvas.height = height;

    this.destroyAll(this.sizedResources);

    // Create new textures and buffers
    const texture = (format: GPUTextureFormat) => device.createTexture({ size: [width, height], format, usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    // Create new canvas size dependent resources
    this.sizedResources = {
      depthBuffer: device.createBuffer({ size: height * width * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST }),
      offsetBuffer: device.createBuffer({ size: width * height * 2 * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST }),
      absolutePositionTexture: texture("rgba32float"),
      uvTexture: texture("rg32float"),
      // Init temporal render texture
      canvasIn: texture("rgba32float")
    };
    // Init antialiasing module texture if antialiasing module exists
    if (this.antialiasingModule) this.antialiasingModule.createTexture();
  }

  async render() {
    // Check if renderer is already running
    if (this.isRunning) throw new Error("Renderer already up and running!");

    // Request webgpu references
    const { device, context }: WebGPUReferences = await this.references ?? await this.requestWebGPUReferences();
    // Get prefered canvas format
    const preferedCanvasFormat = "rgba8unorm"; // await navigator.gpu.getPreferredCanvasFormat();
    
    context.configure({ device: device, format: preferedCanvasFormat, usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    // Prepare engine
    this.prepareEngine(device, context);
  }

  // The layouts both renderers have, those of the prototypes and the textures with the renderer's own entries behind
  protected createSharedBindGroupLayouts(device: GPUDevice, geometryEntries: Array<LayoutEntry> = [], textureEntries: Array<LayoutEntry> = []): Layouts {
    const { FRAGMENT, VERTEX, COMPUTE } = GPUShaderStage;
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
        { ...UNIFORM, visibility: VERTEX | FRAGMENT }, // uniforms
        { ...UNIFORM, visibility: VERTEX | FRAGMENT }, // uniforms
        READ_STORAGE,                                  // instances uint
        READ_STORAGE                                   // instances transform
      ),
      computeGeometryGroupLayout: createLayout(device, COMPUTE,
        FLOAT_LAYERS, // prototype triangles
        UINT_LAYERS,  // prototype bvh
        FLOAT_LAYERS, // prototype bounding vertices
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
        UNIFORM,      // uniforms
        UNIFORM,      // uniforms
        READ_STORAGE, // light sources

        READ_STORAGE, // instances uint
        READ_STORAGE, // instances transform
        READ_STORAGE, // instances material
        READ_STORAGE, // instances bvh
        READ_STORAGE  // instances bounding vertices
      ),
      computeRenderGroupLayout: createLayout(device, COMPUTE,
        written("rgba32float", "2d-array"), // output
        READ_STORAGE,                       // offset texture
        FLOAT_TEXTURE,                      // 3d positions
        FLOAT_TEXTURE                       // uvs
      ),
      postDynamicGroupLayout: createLayout(device, COMPUTE,
        UNIFORM,  // uniforms
        UNIFORM   // uniforms
      ),
      canvasGroupLayout: createLayout(device, COMPUTE,
        FLOAT_TEXTURE,        // compute output
        written("rgba8unorm") // canvas target
      )
    };
  }

  protected createSharedPipelines(device: GPUDevice, layouts: Layouts): Omit<Pipelines, "computePipeline"> {
    return {
      depthPipeline: this.createRenderPipeline(device, UniformsSource + PathtracerDepthShader, "depth pipeline", layouts.depthGroupLayout, layouts.rasterGeometryGroupLayout, layouts.rasterDynamicGroupLayout),
      rasterPipeline: this.createRenderPipeline(device, UniformsSource + PathtracerRasterShader, "raster pipeline", layouts.rasterRenderGroupLayout, layouts.rasterGeometryGroupLayout, layouts.rasterDynamicGroupLayout),
      // Pipeline for rendering to canvas
      canvasPipeline: this.createComputePipeline(device, PathtracerCanvasShader, "canvas pipeline", layouts.canvasGroupLayout, layouts.postDynamicGroupLayout)
    };
  }

  // Link GPUBufferManagers to BufferManagers
  protected createSharedGPUManagers(device: GPUDevice, mipmapped: boolean): GPUManagers {
    return {
      triangleGPUManager: new BufferToRGBA<Float16Array>(Prototype.triangleManager, device, "float", "triangle buffer"),
      BVHGPUManager: new BufferToRGBA<Uint32Array<ArrayBuffer>>(Prototype.BVHManager, device, "uint", "bvh buffer"),
      boundingVertexGPUManager: new BufferToRGBA<Float16Array>(Prototype.boundingVertexManager, device, "float", "bounding vertex buffer"),
      textureInstanceGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(Texture.textureInstanceBufferManager, device, "texture instance buffer"),
      textureDataGPUManager: new BufferToRGBA<Uint8Array<ArrayBuffer>>(Texture.textureDataBufferManager, device, "uint", "texture data buffer"),
      environmentMapGPUManager: new EnvironmentMapWebGPU(device, this.scene, "environment map", mipmapped),
      instanceUintGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceUintManager, device, "instance uint buffer"),
      instanceTransformGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceTransformManager, device, "instance transform buffer"),
      instanceMaterialGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceMaterialManager, device, "instance material buffer"),
      instanceBVHGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceBVHManager, device, "instance bvh buffer"),
      instanceBoundingVertexGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceBoundingVertexManager, device, "instance bounding vertex buffer"),
      lightGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.lightManager, device, "light buffer")
    };
  }

  private async prepareEngine(device: GPUDevice, context: GPUCanvasContext) {
    // Halt renderer if still running
    this.halt();
    // Allow frame rendering
    this.isRunning = true;
    // Set engine state to config
    this.updateEngineState();

    const layouts = this.createBindGroupLayouts(device);
    const pipelines = this.createPipelines(device, layouts);
    // Create uniform buffer for shader uniforms, calculate uniform buffer size
    const uniformFloatBuffer: GPUBuffer = device.createBuffer({ size: 12 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const uniformUintBuffer: GPUBuffer = device.createBuffer({ size: 4 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const gpuManagers = this.createGPUManagers(device);
    // Canvas parameters and textures are set by the next frame, as a new size clears the canvas, which shows the last picture until then
    // Init canvas parameters and textures with resize
    this.isSized = false;
    // this.#renderFrame();
    const resizeHook = this.resizeHook = () => { this.isSized = false; };
    window.addEventListener("resize", this.resizeHook);
    const compiledPipelines = await pipelines;
    // Halted or prepared anew while the pipelines compiled
    if (!this.isRunning || this.resizeHook !== resizeHook) return;
    this.preparedAt = performance.now();
    // Begin frame cycle
    requestAnimationFrame(() => this.frameCycle({ device, context, layouts, pipelines: compiledPipelines, uniformFloatBuffer, uniformUintBuffer, gpuManagers } as Engine as E));
  }

  // Internal render engine Functions
  private frameCycle(engine: E) {
    if (!this.isRunning) return;
    const { device, context } = engine;
    // Check if recompile is required
    if (this.isOutdated()) {
      // Unbind GPUBuffers
      this.releaseBuffers();
      console.log("RECOMPILE");
      // Update Textures
      requestAnimationFrame(() => this.prepareEngine(device, context));
      return;
    }
    // Request browser to render frame with hardware acceleration
    requestAnimationFrame(() => {
      setTimeout(() => this.frameCycle(engine), 1000 / this.fpsLimit);
    });

    // Swap antialiasing program if needed
    // console.log (this.engineState.antialiasing, this.config.antialiasing);
    if (this.antialiasing !== this.config.antialiasing) {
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
    // Update scene buffers on CPU and sync to GPU
    const triangleCount: number = this.scene.updateBuffers();
    if (!this.isReady(engine, triangleCount)) return;
    if (!this.isSized) this.resize(device);
    // Render new Image, work through queue
    this.renderFrame(engine, triangleCount);
    // Update frame counter
    this.updatePerformanceMetrics();
  }

  async renderFrame(engine: E, triangleCount: number) {
    // Immediately return if no canvas size dependent resources aren't available
    if (!this.sizedResources) return;
    const { device, context, layouts, pipelines, gpuManagers } = engine;
    const { depthBuffer, offsetBuffer, absolutePositionTexture, uvTexture, canvasIn } = this.sizedResources;
    // Calculate jitter for temporal antialiasing
    const jitter = this.antialiasingModule instanceof TAA ? this.antialiasingModule.jitter() : { x: 0, y: 0 };
    // Calculate projection matrix
    // let dir = { x: this.camera.direction.x, y: this.camera.direction.y };
    const viewMatrix = this.camera.viewMatrix(this.canvas.width / this.canvas.height, jitter);
    // if (!this.config.temporal) viewMatrix = viewMatrixJitter;
    const canvasTarget = context.getCurrentTexture();
    // Assemble lists to fill bind groups
    const shadingTarget = this.createShadingTarget();
    if (!shadingTarget) throw new Error("Could not create compute target view.");

    const columns = (m: Matrix<3, 3>): Array<number> => [0, 1, 2].flatMap((column) => [m[0]![column]!, m[1]![column]!, m[2]![column]!, 0]);
    // Update uniform values on GPU
    this.writeUniforms(engine, columns(viewMatrix), columns(moore_penrose(viewMatrix)));

    // Fill render binding groups
    const uniforms = [{ buffer: engine.uniformFloatBuffer }, { buffer: engine.uniformUintBuffer }];
    const instanceUint = { buffer: gpuManagers.instanceUintGPUManager.gpuResource }, instanceTransform = { buffer: gpuManagers.instanceTransformGPUManager.gpuResource };
    const depthGroup = createGroup(device, "depth buffer for depth testing raster pass", layouts.depthGroupLayout, { buffer: depthBuffer });
    const rasterRenderGroup = createGroup(device, "render output group for raster pass", layouts.rasterRenderGroupLayout,
      { buffer: depthBuffer }, { buffer: offsetBuffer }, absolutePositionTexture.createView(), uvTexture.createView());
    // Create buffer groups with static buffers
    const rasterGeometryGroup = createGroup(device, "bind group for raster geometry pass", layouts.rasterGeometryGroupLayout, gpuManagers.triangleGPUManager.gpuResource);
    // Create buffer groups with dynamic buffers
    const rasterDynamicGroup = createGroup(device, "dynamic binding group for raster pass", layouts.rasterDynamicGroupLayout, ...uniforms, instanceUint, instanceTransform);
    const shadingGroups: ShadingGroups = {
      render: createGroup(device, "render input group for compute pass", layouts.computeRenderGroupLayout,
        shadingTarget, { buffer: offsetBuffer }, absolutePositionTexture.createView(), uvTexture.createView()),
      texture: createGroup(device, "bind group for compute texture pass", layouts.computeTextureGroupLayout, gpuManagers.textureDataGPUManager.gpuResource, { buffer: gpuManagers.textureInstanceGPUManager.gpuResource },
        gpuManagers.environmentMapGPUManager.gpuResource, gpuManagers.environmentMapGPUManager.gpuSampler, ...this.textureResources(engine)),
      geometry: createGroup(device, "bind group for compute geometry pass", layouts.computeGeometryGroupLayout, gpuManagers.triangleGPUManager.gpuResource, gpuManagers.BVHGPUManager.gpuResource,
        gpuManagers.boundingVertexGPUManager.gpuResource, ...this.geometryResources(engine)),
      dynamic: createGroup(device, "dynamic binding group for compute pass", layouts.computeDynamicGroupLayout, ...uniforms, { buffer: gpuManagers.lightGPUManager.gpuResource }, instanceUint, instanceTransform,
        { buffer: gpuManagers.instanceMaterialGPUManager.gpuResource }, { buffer: gpuManagers.instanceBVHGPUManager.gpuResource }, { buffer: gpuManagers.instanceBoundingVertexGPUManager.gpuResource })
    };
    if (this.antialiasingModule) this.antialiasingModule.createBindGroup(canvasIn);
    const canvasGroup = createGroup(device, "render input group for canvas pass", layouts.canvasGroupLayout, canvasIn.createView({ dimension: "2d" }), canvasTarget.createView());
    const postDynamicGroup = createGroup(device, "dynamic binding group for post processing passes", layouts.postDynamicGroupLayout, ...uniforms);

    // Command encoders record commands for the GPU to execute.
    const commandEncoder = device.createCommandEncoder();
    commandEncoder.clearBuffer(depthBuffer);
    commandEncoder.clearBuffer(offsetBuffer);
    // if (this.canvasSizeDependentResources.shiftLock) commandEncoder.clearBuffer(this.canvasSizeDependentResources.shiftLock);
    // Set render target for canvas
    // Render passes are given attachments to write into.
    // Each frame gives the render passes its attachment to write into
    const renderPassDescriptor: GPURenderPassDescriptor = { colorAttachments: [{ view: canvasTarget.createView(), clearValue: [0, 0, 0, 0], loadOp: "clear", storeOp: "store" }] };
    this.runRasterPipeline(commandEncoder, pipelines.depthPipeline, renderPassDescriptor, triangleCount, depthGroup, rasterGeometryGroup, rasterDynamicGroup);
    /*
    if (this.frameCounter % 100 === 0) {
      // console.log("totalTriangleCount", totalTriangleCount);
      // console.log(this.scene.instanceUintManager.bufferView);
      // console.log(this.scene.instanceBVHManager.bufferView);
      // console.log(this.scene.instanceBoundingVertexManager.bufferView);
      // console.log(Prototype.triangleManager.bufferView);
    }
    */
    this.runRasterPipeline(commandEncoder, pipelines.rasterPipeline, renderPassDescriptor, triangleCount, rasterRenderGroup, rasterGeometryGroup, rasterDynamicGroup);
    this.shade(engine, commandEncoder, shadingTarget, shadingGroups);
    if (this.antialiasingModule) this.antialiasingModule.renderFrame(commandEncoder);
    this.runComputePipeline(commandEncoder, pipelines.canvasPipeline, canvasGroup, postDynamicGroup);
    // Finish recording commands, which creates a command buffer.
    device.queue.submit([commandEncoder.finish()]);
  }
}
