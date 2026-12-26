import { RendererType } from "../common/renderer.js";
import { RendererWGPU, WebGPUReferences } from "./renderer-webgpu.js";
import { Scene } from "../common/scene/scene.js";
import { Camera } from "../common/scene/camera.js";
import { Config } from "../common/config.js";
import { Prototype } from "../common/scene/prototype.js";
import { EnvironmentMap } from "../common/scene/environment-map.js";
// import { Float16Array } from "../common/buffer/float-16-array.js";
import { BufferToGPUBuffer } from "./buffer-to-gpu/buffer-to-gpubuffer.js";
import { BufferToRGBA } from "./buffer-to-gpu/buffer-to-rgba.js";
import { EnvironmentMapWebGPU } from "./environment-map-webgpu.js";
import { Texture } from "../common/scene/texture.js";
// import { AlbedoTexture, EmissiveTexture, MetallicTexture, NormalTexture, RoughnessTexture, Texture } from "../common/scene/texture.js";
import { Matrix, moore_penrose, POW32M1, Vector, vector_scale } from "../common/lib/math.js";
import { AntialiasingModule } from "./antialiasing/antialiasing-module.js";
import { WebGPUAntialiasingType } from "./antialiasing/antialiasing-module.js";

import { FXAA } from "./antialiasing/fxaa.js";
import { TAA } from "./antialiasing/taa.js";
import { ReSTIR, ReSTIRResources } from "./restir.js";
import { TriangleEmission } from "./triangle-emission.js";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import PathtracerDepthShader from './shaders/pathtracer-depth.wgsl';
// @ts-ignore
import UniformsSource from './shaders/uniforms.wgsl';
// @ts-ignore
import PathtracerRasterShader from './shaders/pathtracer-raster.wgsl';
import { foldProgram, PathTracerShader } from "../common/lib/fold";
// @ts-ignore
import PathtracerShiftShader from './shaders/pathtracer-shift.wgsl';
// @ts-ignore
import FlexKernelsShader from './shaders/flexkernels-restir/pathtracer.wgsl';
// @ts-ignore
import SceneSource from './shaders/scene.wgsl';
// @ts-ignore
import PathtracerComputeSource from './shaders/pathtracer-compute.wgsl';
// @ts-ignore
import PathtracerSelectiveAverageShader from './shaders/pathtracer-selective-average.wgsl';
// @ts-ignore
import PathtracerCanvasShader from './shaders/canvas.wgsl';
// @ts-ignore
import TonemapSource from './shaders/tonemap.wgsl';
// WGSL has no includes, the shared kernels, the material and the scene precede the shader of the path tracer and of ReSTIR
// SKY compiles the sampling of the sky out where FlexKernels reads the environment map's size
const KERNELS = FlexKernelsShader.replaceAll("uniforms_uint.environment_map_size", "select(vec2<u32>(0u), uniforms_uint.environment_map_size, SKY)");
// The average draws on the canvas itself, but for an antialiasing, which reads it untoned
const averageShader = (draws: boolean): string => UniformsSource + TonemapSource + `@group(0) @binding(5) var canvas_in: texture_storage_2d<${draws ? "rgba8unorm" : "rgba32float"}, write>;\nconst DRAWS: bool = ${draws};\n` + PathtracerSelectiveAverageShader;
const pathTracerShader: PathTracerShader = (constants, entries) => foldProgram("", constants["SKY"] === 0 ? KERNELS.replace(/^(fn environmentMapped_\d+\(\) -> bool\n\{)[\s\S]*?^\}/m, "$1\n    return false;\n}") : KERNELS, SceneSource + PathtracerComputeSource, { FLAT_LAMPS: 0, ...constants }, entries);


interface PathTracerPipelines {
  depthPipeline: GPURenderPipeline;
  rasterPipeline: GPURenderPipeline;

  computePipeline: GPUComputePipeline | undefined;
  shiftPipeline: GPUComputePipeline | undefined;
  // Compiled once an antialiasing first reads the average
  selectiveAveragePipeline: GPUComputePipeline | undefined;
  drawnAveragePipeline: GPUComputePipeline | undefined;
  // reprojectPipeline: GPUComputePipeline | undefined;
  canvasPipeline: GPUComputePipeline;
  triangleEmission: TriangleEmission;
}


interface CanvasSizeDependentResources {
  depthBuffer: GPUBuffer;
  offsetBuffer: GPUBuffer;
  absolutePositionTexture: GPUTexture;
  uvTexture: GPUTexture;

  canvasIn: GPUTexture;
  shiftTargetFloat: GPUTexture | undefined;
  shiftTargetUint: GPUTexture | undefined;
  accumulatedTargetFloat: GPUTexture | undefined;
  accumulatedTargetUint: GPUTexture | undefined;
  shiftTargetState: GPUTexture | undefined;
  accumulatedTargetState: GPUTexture | undefined;
  shiftLock: GPUBuffer | undefined;
  temporalIn: GPUTexture | undefined;
  restirResources: ReSTIRResources | undefined;
}


interface PathTracerBindGroupLayouts {
  depthGroupLayout: GPUBindGroupLayout;
  rasterRenderGroupLayout: GPUBindGroupLayout;
  rasterGeometryGroupLayout: GPUBindGroupLayout;
  rasterDynamicGroupLayout: GPUBindGroupLayout;
  computeGeometryGroupLayout: GPUBindGroupLayout;
  computeTextureGroupLayout: GPUBindGroupLayout;
  computeDynamicGroupLayout: GPUBindGroupLayout;
  computeRenderGroupLayout: GPUBindGroupLayout;
  shiftGroupLayout: GPUBindGroupLayout | undefined;
  selectiveAverageGroupLayout: GPUBindGroupLayout | undefined;
  drawnAverageGroupLayout: GPUBindGroupLayout | undefined;
  // reprojectGroupLayout: GPUBindGroupLayout | undefined;
  temporalDynamicGroupLayout: GPUBindGroupLayout | undefined;
  postDynamicGroupLayout: GPUBindGroupLayout;
  canvasGroupLayout: GPUBindGroupLayout;
}


interface PathTracerGPUBufferManagers {
  // Pototype GPU Buffer Managers
  triangleGPUManager: BufferToRGBA<Float16Array<ArrayBuffer>>;
  BVHGPUManager: BufferToRGBA<Uint32Array<ArrayBuffer>>;
  boundingVertexGPUManager: BufferToRGBA<Float16Array<ArrayBuffer>>;
  // Light GPU Managers
  lightGPUManager: BufferToGPUBuffer<Float32Array<ArrayBuffer>>;
  lightTreeGPUManager: BufferToRGBA<Uint32Array<ArrayBuffer>>;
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

interface EngineState {
  temporal: boolean;
  restir: boolean;
  translucent: boolean;
  sheen: boolean;
  anisotropic: boolean;
  coat: boolean;
  dispersion: boolean;
  transmission: boolean;
  metallic: boolean;
  roughGlass: boolean;
  relief: boolean;
  areaLights: boolean;
  emissiveTexture: boolean;
  roughnessTexture: boolean;
  metallicTexture: boolean;
  lamps: boolean;
  absorption: boolean;
  straightThrough: boolean;
  clearTexels: boolean;
  sky: boolean;
  environmentMap: EnvironmentMap | undefined;
  renderResolution: number;
  antialiasing: WebGPUAntialiasingType;
}

// let rasterRenderFormats = ["rgba32float", "rg32float"];

const TEMPORAL_MAX = 2 ** 23 - 1;
// Frames after the scene or the camera last moved in which the averaging still looks for light that changed
const UNREST_FRAMES = 32;

export class PathTracerWGPU extends RendererWGPU {
  readonly type: RendererType = "pathtracer";

  private resizeHook: (() => void) | undefined;
  // Whether the canvas has the size of the page and the settings
  private isSized: boolean = false;
  
  private canvasSizeDependentResources: CanvasSizeDependentResources | undefined;
  private antialiasingModule: AntialiasingModule | undefined;
  private restir: ReSTIR | undefined;
  // Mean emission of emissive textures being computed, the frames held back until it is read back
  private triangleEmissionPass: Promise<void> | undefined;
  // View matrix and camera position of the previous frame for reprojection
  private previousView: Array<number> = new Array(16).fill(0);
  // Samples per pixel drawn so far
  private samplesDrawn: number = 0;
  // Camera of the previous frame before antialiasing's jitter, and the frames drawn since it or the scene last moved
  private previousCamera: Array<number> = [];
  private framesAtRest: number = 0;
  private engineState: EngineState = {
    temporal: false, restir: false, translucent: false, sheen: false, anisotropic: false, coat: false, dispersion: false, transmission: false, metallic: false, roughGlass: false, relief: false, areaLights: false, emissiveTexture: false, roughnessTexture: false, metallicTexture: false, lamps: true, absorption: false, straightThrough: false, clearTexels: false, sky: true,
    environmentMap: undefined, renderResolution: 0, antialiasing: undefined
  };

  // Requested at once for the first start, released as the renderer halts
  private references: Promise<WebGPUReferences | undefined> | undefined;
  // The two compute pipelines last asked for by entry point and constants, once they are ready too, and the device they are of
  private compiled: Map<string, { device: GPUDevice, pipeline: Promise<GPUComputePipeline>, ready?: GPUComputePipeline }> = new Map();

  // Create new PathTracer from canvas and setup movement
  constructor (canvas: HTMLCanvasElement, scene: Scene, camera: Camera, config: Config) {
    super(scene, canvas, camera, config);
    this.references = this.compileEarly();
  }

  // Compile for a scene of no special lobes while the scene still loads, by the settings of the turn that made this renderer,
  // unless that turn replaced it, as a page set to another backend does
  private async compileEarly(): Promise<WebGPUReferences | undefined> {
    await undefined;
    if (!this.references) return;
    const references = await this.requestWebGPUReferences();
    if (this.references !== undefined && !this.config.restir) this.compileCompute(references.device, this.createBindGroupLayouts(references.device), this.scene.sky, this.scene.lamps);
    return references;
  }

  halt = (): boolean => {
    // Unbind GPUBuffers
    Prototype.triangleManager.releaseGPUBuffer();
    Prototype.BVHManager.releaseGPUBuffer();
    Prototype.boundingVertexManager.releaseGPUBuffer();
    Texture.textureInstanceBufferManager.releaseGPUBuffer();
    Texture.textureDataBufferManager.releaseGPUBuffer();
    this.scene.instanceUintManager.releaseGPUBuffer();
    this.scene.instanceTransformManager.releaseGPUBuffer();
    this.scene.instanceMaterialManager.releaseGPUBuffer();
    this.scene.instanceBVHManager.releaseGPUBuffer();
    this.scene.instanceBoundingVertexManager.releaseGPUBuffer();
    this.scene.lightManager.releaseGPUBuffer();
    this.scene.lightTreeManager.releaseGPUBuffer();
    // Also release environment map
    this.scene.environmentMapManager.releaseGPUBuffer();

    let wasRunning = this.isRunning;
    this.isRunning = false;
    this.references = undefined;
    if (this.resizeHook) window.removeEventListener("resize", this.resizeHook);
    return wasRunning;
  }

  
  private resize (device: GPUDevice): void {
    this.isSized = true;
    let width = Math.round(this.canvas.clientWidth * this.config.renderResolution);
    let height = Math.round(this.canvas.clientHeight * this.config.renderResolution);

    this.canvas.width = width;
    this.canvas.height = height;

    // Free old textures and buffers if they exist
    if (this.canvasSizeDependentResources) for (let [_key, resource] of Object.entries(this.canvasSizeDependentResources)) try { resource.destroy(); } catch {}

    // Create new textures and buffers
    const depthBuffer = device.createBuffer({ size: height * width * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST });
    const offsetBuffer = device.createBuffer({ size: width * height * 2 * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST });

    const absolutePositionTexture = device.createTexture({ size: [width, height], format: "rgba32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    const uvTexture = device.createTexture({ size: [width, height], format: "rg32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    // Init temporal render texture
    const canvasIn = device.createTexture({ size: [width, height], format: "rgba32float", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });

    let temporalIn: GPUTexture | undefined = undefined;
    let shiftTargetFloat: GPUTexture | undefined = undefined;
    let shiftTargetUint: GPUTexture | undefined = undefined;
    let accumulatedTargetFloat: GPUTexture | undefined = undefined;
    let accumulatedTargetUint: GPUTexture | undefined = undefined;
    let shiftTargetState: GPUTexture | undefined = undefined;
    let accumulatedTargetState: GPUTexture | undefined = undefined;
    let shiftLock: GPUBuffer | undefined = undefined;

    if (this.engineState.temporal) {
      // Init canvas render texture
      temporalIn = device.createTexture({ size: [width, height, this.engineState.temporal ? 2 : 1], format: "rgba32float", usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      // Init temporal screen space correction render target
      shiftTargetFloat = device.createTexture({ size: [width, height, 1], format: "rgba32float", usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      shiftTargetUint = device.createTexture({ size: [width, height, 2], format: "rgba32uint", usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      // Init temporal screen space correction render target
      accumulatedTargetFloat = device.createTexture({ size: [width, height, 1], format: "rgba32float", usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      accumulatedTargetUint = device.createTexture({ size: [width, height, 2], format: "rgba32uint", usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      // The frame a pixel's history is for and whether it is unstable
      shiftTargetState = device.createTexture({ size: [width, height], format: "r32uint", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      accumulatedTargetState = device.createTexture({ size: [width, height], format: "r32uint", usage: GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
      // Init shift lock buffer
      shiftLock = device.createBuffer({ size: width * height * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST});
      device.queue.writeBuffer(shiftLock, 0, new Uint32Array(new Array(width * height).fill(POW32M1)));
    }

    // Init antialiasing module texture if antialiasing module exists
    if (this.antialiasingModule) this.antialiasingModule.createTexture();
    const restirResources = this.restir?.createResources(width, height);

    // Create new canvas size dependent resources
    this.canvasSizeDependentResources = {
      depthBuffer, offsetBuffer, absolutePositionTexture, uvTexture, canvasIn,
      temporalIn, shiftTargetFloat, shiftTargetUint, accumulatedTargetFloat, accumulatedTargetUint, shiftTargetState, accumulatedTargetState, shiftLock, restirResources
    }
  }
  
  async render() {
    // Check if renderer is already running
    if (this.isRunning) throw new Error("Renderer already up and running!");

    // Request webgpu references
    const { device, context }: WebGPUReferences = await this.references ?? await this.requestWebGPUReferences();
    // Get prefered canvas format
    const preferedCanvasFormat = "rgba8unorm"; // await navigator.gpu.getPreferredCanvasFormat();
    
    context.configure({ device: device, format: preferedCanvasFormat, usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    this.engineState.sky = this.scene.sky;
    // Prepare engine
    this.prepareEngine(device, context);
  }
  

  private createBindGroupLayouts(device: GPUDevice): PathTracerBindGroupLayouts {
    const depthGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.FRAGMENT, buffer: { type: "storage" } }  // depth
      ]
    });

    const rasterRenderGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.FRAGMENT, buffer: { type: "read-only-storage" } },                                                 // depth
        { binding: 1, visibility: GPUShaderStage.FRAGMENT, buffer: { type: "storage" } },                                                           // offset texture
        { binding: 2, visibility: GPUShaderStage.FRAGMENT, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d" } },  // 3d positions
        { binding: 3, visibility: GPUShaderStage.FRAGMENT, storageTexture: { access: "write-only", format: "rg32float", viewDimension: "2d" } }     // uvs
      ]
    });

    const rasterGeometryGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.VERTEX, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } }  // prototype triangles
      ]
    });
    
    const rasterDynamicGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT, buffer: { type: "uniform" } }, // uniforms
        { binding: 1, visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT, buffer: { type: "uniform" } }, // uniforms
        { binding: 2, visibility: GPUShaderStage.VERTEX, buffer: { type: "read-only-storage" } },                 // instances uint
        { binding: 3, visibility: GPUShaderStage.VERTEX, buffer: { type: "read-only-storage" } },                 // instances transform
      ]
    });

    const computeGeometryGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } }, // prototype triangles
        { binding: 1, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },               // prototype bvh
        { binding: 2, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } }, // prototype bounding vertices
        { binding: 3, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },               // light bvh, restir_temporal then samples 13 of 16 textures
      ]
    });

    const computeTextureGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },               // texture data buffer
        { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },                                    // texture instance buffer
        { binding: 2, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "float", viewDimension: "2d" } },                    // environment map
        { binding: 3, visibility: GPUShaderStage.COMPUTE, sampler: { type: "filtering" } },                                           // environment map sampler
        { binding: 4, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d" } },       // environment map luminance cdf
      ]
    });

    const computeDynamicGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } },            // uniforms
        { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } },            // uniforms
        { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // light sources

        { binding: 3, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // instances uint
        { binding: 4, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // instances transform
        { binding: 5, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // instances material
        { binding: 6, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // instances bvh
        { binding: 7, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },  // instances bounding vertices
      ]
    });

    const computeRenderGroupLayout: GPUBindGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d-array" } }, // output
        { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },                                                      // offset texture
        { binding: 2, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float" } },                                              // 3d positions
        { binding: 3, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float" } },                                              // uvs
      ]
    });

    let shiftGroupLayout: GPUBindGroupLayout | undefined = undefined;
    let selectiveAverageGroupLayout: GPUBindGroupLayout | undefined = undefined;
    let drawnAverageGroupLayout: GPUBindGroupLayout | undefined = undefined;
    // let reprojectGroupLayout: GPUBindGroupLayout | undefined = undefined;
    let temporalDynamicGroupLayout: GPUBindGroupLayout | undefined = undefined;
    if (this.engineState.temporal) {
      shiftGroupLayout = device.createBindGroupLayout({
        entries: [
          { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } },
          { binding: 1, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },
          { binding: 2, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d-array" } },
          { binding: 3, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32uint", viewDimension: "2d-array" } },
          // { binding: 4, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },
          { binding: 4, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d" } }, 
          { binding: 5, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },
          { binding: 6, visibility: GPUShaderStage.COMPUTE, buffer: { type: "storage" } },
          { binding: 7, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d" } },
          { binding: 8, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "r32uint", viewDimension: "2d" } }
        ]
      });

      const averageGroupLayout = (format: GPUTextureFormat): GPUBindGroupLayout => device.createBindGroupLayout({
        entries: [
          { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } },
          { binding: 1, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } },
          { binding: 2, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },
          { binding: 3, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d-array" } },
          { binding: 4, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32uint", viewDimension: "2d-array" } },
          { binding: 5, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format, viewDimension: "2d" } },
          { binding: 6, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d" } },
          { binding: 7, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "r32uint", viewDimension: "2d" } }
        ]
      });
      selectiveAverageGroupLayout = averageGroupLayout("rgba32float");
      drawnAverageGroupLayout = averageGroupLayout("rgba8unorm");
      /*
      reprojectGroupLayout = device.createBindGroupLayout({
        entries: [
          { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } },
          { binding: 1, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },
          { binding: 2, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d" } }
        ]
      });
      */

      temporalDynamicGroupLayout = device.createBindGroupLayout({
        entries: [
          { binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } },          // uniforms
          { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } },          // uniforms
          { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } } // instance transforms
        ]
      });
    }

    const postDynamicGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } },   // uniforms
        { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: "uniform" } }    // uniforms
      ]
    });

    const canvasGroupLayout = device.createBindGroupLayout({
      entries: [
        { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float" } },                                        // compute output
        { binding: 1, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba8unorm", viewDimension: "2d" } }   // canvas target
      ]
    });

    return {
      depthGroupLayout, rasterRenderGroupLayout, rasterGeometryGroupLayout, rasterDynamicGroupLayout,
      computeGeometryGroupLayout, computeTextureGroupLayout, computeDynamicGroupLayout, computeRenderGroupLayout,
      shiftGroupLayout, selectiveAverageGroupLayout, drawnAverageGroupLayout, /*reprojectGroupLayout,*/ temporalDynamicGroupLayout,
      postDynamicGroupLayout, canvasGroupLayout
    }
  }

  private compileCompute(device: GPUDevice, bindGroupLayouts: PathTracerBindGroupLayouts, sky: boolean = this.engineState.sky, lamps: boolean = this.engineState.lamps) {
    const compute = { entryPoint: "compute", constants: { RESTIR_USED: 0, TRANSLUCENT: Number(this.engineState.translucent), SHEEN: Number(this.engineState.sheen), ANISOTROPY: Number(this.engineState.anisotropic), COAT: Number(this.engineState.coat), DISPERSION: Number(this.engineState.dispersion), TRANSMISSION: Number(this.engineState.transmission), METALLIC: Number(this.engineState.metallic), ROUGH_GLASS: Number(this.engineState.roughGlass), RELIEF: Number(this.engineState.relief), AREA_LIGHTS: Number(this.engineState.areaLights), EMISSIVE_TEX: Number(this.engineState.emissiveTexture), ROUGHNESS_TEX: Number(this.engineState.roughnessTexture), METALLIC_TEX: Number(this.engineState.metallicTexture), LAMPS: Number(lamps), ABSORPTION: Number(this.engineState.absorption), STRAIGHT_THROUGH: Number(this.engineState.straightThrough), ...(this.engineState.clearTexels && { CLEAR_TEXELS: 1 }), SKY: Number(sky) } };
    const key = JSON.stringify(compute);
    let compiled = this.compiled.get(key);
    if (compiled?.device !== device) {
      const asked: typeof compiled = compiled = { device, pipeline: device.createComputePipelineAsync({ label: "compute pipeline",
        layout: device.createPipelineLayout({ bindGroupLayouts: [bindGroupLayouts.computeRenderGroupLayout, bindGroupLayouts.computeTextureGroupLayout, bindGroupLayouts.computeGeometryGroupLayout, bindGroupLayouts.computeDynamicGroupLayout] }),
        compute: { module: device.createShaderModule({ code: pathTracerShader(compute.constants, ["compute"]) }), ...compute } }) };
      asked.pipeline.then((pipeline) => { asked.ready = pipeline; }, (error) => console.error("The path tracer failed to compile:", error.message));
    }
    // The one asked for last goes to the end, the first of three is dropped
    this.compiled.delete(key);
    this.compiled.set(key, compiled);
    if (this.compiled.size > 2) this.compiled.delete(this.compiled.keys().next().value!);
    return compiled;
  }

  private async createPipelines(device: GPUDevice, bindGroupLayouts: PathTracerBindGroupLayouts): Promise<PathTracerPipelines> {
    // Init pipelines
    const depthPipeline = this.createRenderPipeline(device, UniformsSource + PathtracerDepthShader, "depth pipeline", bindGroupLayouts.depthGroupLayout, bindGroupLayouts.rasterGeometryGroupLayout, bindGroupLayouts.rasterDynamicGroupLayout);
    const rasterPipeline = this.createRenderPipeline(device, UniformsSource + PathtracerRasterShader, "raster pipeline", bindGroupLayouts.rasterRenderGroupLayout, bindGroupLayouts.rasterGeometryGroupLayout, bindGroupLayouts.rasterDynamicGroupLayout);
    const computePipeline = this.engineState.restir ? undefined : this.compileCompute(device, bindGroupLayouts).pipeline;

    let shiftPipeline: GPUComputePipeline | undefined = undefined;
    let drawnAveragePipeline: GPUComputePipeline | undefined = undefined;
    // let reprojectPipeline: GPUComputePipeline | undefined = undefined;

    if (this.engineState.temporal) {
      // Pipeline for screen space correction of motion before accumulation
      shiftPipeline = this.createComputePipeline(device, UniformsSource + PathtracerShiftShader, "shift pipeline", bindGroupLayouts.shiftGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
      // Pipeline for temporal accumulation
      drawnAveragePipeline = this.createComputePipeline(device, averageShader(true), "drawn average pipeline", bindGroupLayouts.drawnAverageGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
      // Pipeline for temporal reprojection
      // reprojectPipeline = this.createComputePipeline(device, PathtracerReprojectShader, "reproject pipeline", bindGroupLayouts.reprojectGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
    }

    // Pipeline for rendering to canvas
    const canvasPipeline = this.createComputePipeline(device, TonemapSource + PathtracerCanvasShader, "canvas pipeline", bindGroupLayouts.canvasGroupLayout, bindGroupLayouts.postDynamicGroupLayout);
    
    const triangleEmission = new TriangleEmission(device, pathTracerShader({}, ["triangle_emissions"]));
    return { depthPipeline, rasterPipeline, computePipeline: await computePipeline, shiftPipeline, selectiveAveragePipeline: undefined, drawnAveragePipeline, /*reprojectPipeline,*/ canvasPipeline, triangleEmission };
  }
  
  private async prepareEngine(device: GPUDevice, context: GPUCanvasContext) {
    // Halt renderer if still running
    this.halt();
    // Allow frame rendering
    this.isRunning = true;
    // Set engine state to config
    this.engineState.temporal = this.config.temporal;
    this.engineState.restir = this.config.restir;
    this.engineState.translucent = this.scene.translucent;
    this.engineState.sheen = this.scene.sheen;
    this.engineState.anisotropic = this.scene.anisotropic;
    this.engineState.coat = this.scene.coat;
    this.engineState.dispersion = this.scene.dispersion;
    this.engineState.transmission = this.scene.transmission;
    this.engineState.metallic = this.scene.metallic;
    this.engineState.roughGlass = this.scene.roughGlass;
    this.engineState.relief = this.scene.relief;
    this.engineState.areaLights = this.scene.areaLights;
    this.engineState.emissiveTexture = this.scene.emissiveTexture;
    this.engineState.roughnessTexture = this.scene.roughnessTexture;
    this.engineState.metallicTexture = this.scene.metallicTexture;
    // One path tracer alone compiles for the start, with point lights in only where one shines by now, as a second doubles the wait
    this.engineState.lamps = this.scene.lamps;
    this.engineState.absorption = this.scene.absorption;
    this.engineState.straightThrough = this.scene.straightThrough;
    this.engineState.clearTexels = this.scene.clearTexels;
    // An environment loaded after the start is uploaded by preparing the engine again
    this.engineState.environmentMap = this.scene.environmentMap;
    this.engineState.renderResolution = this.config.renderResolution;

    const bindGroupLayouts = this.createBindGroupLayouts(device);
    const pipelines = this.createPipelines(device, bindGroupLayouts);
    this.restir = this.engineState.restir ? new ReSTIR(device, pathTracerShader, [bindGroupLayouts.computeTextureGroupLayout, bindGroupLayouts.computeGeometryGroupLayout, bindGroupLayouts.computeDynamicGroupLayout], { TRANSLUCENT: Number(this.engineState.translucent), SHEEN: Number(this.engineState.sheen), ANISOTROPY: Number(this.engineState.anisotropic), COAT: Number(this.engineState.coat), DISPERSION: Number(this.engineState.dispersion), TRANSMISSION: Number(this.engineState.transmission), METALLIC: Number(this.engineState.metallic), ROUGH_GLASS: Number(this.engineState.roughGlass), RELIEF: Number(this.engineState.relief), AREA_LIGHTS: Number(this.engineState.areaLights), EMISSIVE_TEX: Number(this.engineState.emissiveTexture), ROUGHNESS_TEX: Number(this.engineState.roughnessTexture), METALLIC_TEX: Number(this.engineState.metallicTexture), LAMPS: Number(this.engineState.lamps), ABSORPTION: Number(this.engineState.absorption), STRAIGHT_THROUGH: Number(this.engineState.straightThrough), ...(this.engineState.clearTexels && { CLEAR_TEXELS: 1 }) }) : undefined;
    // Each frame gives the render passes its attachment to write into
    const renderPassDescriptor: GPURenderPassDescriptor = { colorAttachments: [] };
    // Create uniform buffer for shader uniforms, calculate uniform buffer size
    const uniformFloatBuffer: GPUBuffer = device.createBuffer({ size: 12 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const uniformUintBuffer: GPUBuffer = device.createBuffer({ size: 4 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    // Link GPUBufferManagers to BufferManagers
    const gpuManagers: PathTracerGPUBufferManagers = {
      // Prototype GPU Managers
      triangleGPUManager: new BufferToRGBA<Float16Array<ArrayBuffer>>(Prototype.triangleManager, device, "float", "triangle buffer"),
      BVHGPUManager: new BufferToRGBA<Uint32Array<ArrayBuffer>>(Prototype.BVHManager, device, "uint", "bvh buffer"),
      boundingVertexGPUManager: new BufferToRGBA<Float16Array<ArrayBuffer>>(Prototype.boundingVertexManager, device, "float", "bounding vertex buffer"),
      // Texture GPU Managers
      textureInstanceGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(Texture.textureInstanceBufferManager, device, "texture instance buffer"),
      textureDataGPUManager: new BufferToRGBA<Uint8Array<ArrayBuffer>>(Texture.textureDataBufferManager, device, "uint", "texture data buffer"),
      // Environment Map GPU Manager
      environmentMapGPUManager: new EnvironmentMapWebGPU(device, this.scene, "environment map", false),
      // Scene GPU Managers
      instanceUintGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceUintManager, device, "instance uint buffer"),
      instanceTransformGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceTransformManager, device, "instance transform buffer"),
      instanceMaterialGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceMaterialManager, device, "instance material buffer"),

      instanceBVHGPUManager: new BufferToGPUBuffer<Uint32Array<ArrayBuffer>>(this.scene.instanceBVHManager, device, "instance bvh buffer"),
      instanceBoundingVertexGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.instanceBoundingVertexManager, device, "instance bounding vertex buffer"),
      lightGPUManager: new BufferToGPUBuffer<Float32Array<ArrayBuffer>>(this.scene.lightManager, device, "light buffer"),
      lightTreeGPUManager: new BufferToRGBA<Uint32Array<ArrayBuffer>>(this.scene.lightTreeManager, device, "uint", "light tree buffer"),
    }
    // Canvas parameters and textures are set by the next frame, as a new size clears the canvas, which shows the last picture until then
    this.isSized = false;
    // this.#renderFrame();
    const resizeHook = this.resizeHook = () => { this.isSized = false; };
    window.addEventListener("resize", this.resizeHook);
    const [compiledPipelines] = await Promise.all([pipelines, this.restir?.compiled]);
    // Halted or prepared anew while the pipelines compiled
    if (!this.isRunning || this.resizeHook !== resizeHook) return;
    // Begin frame cycle
    requestAnimationFrame(() => this.frameCycle(device, context, bindGroupLayouts, compiledPipelines, renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer, gpuManagers));
  }

  // Internal render engine Functions
  private frameCycle (
    device: GPUDevice, context: GPUCanvasContext,
    bindGroupLayouts: PathTracerBindGroupLayouts, pipelines: PathTracerPipelines,
    renderPassDescriptor: GPURenderPassDescriptor, uniformFloatBuffer: GPUBuffer, uniformUintBuffer: GPUBuffer,
    gpuManagers: PathTracerGPUBufferManagers
  ) {
    if (!this.isRunning) return;
    // Once the scene gains or loses its sky, it is drawn on by the path tracer it has until the other one has compiled, a new
    // environment map then uploaded by preparing the engine again. ReSTIR's passes hold the sky in either case
    const { sky, lamps } = this.scene, skyChanged = this.engineState.sky !== sky;
    // So it is with its first point light and its last one, for which ReSTIR's passes compile anew
    if (skyChanged || !this.engineState.restir && this.engineState.lamps !== lamps) {
      const ready = this.engineState.restir ? undefined : this.compileCompute(device, bindGroupLayouts, sky, lamps).ready;
      if (ready || this.engineState.restir) {
        pipelines.computePipeline = ready;
        this.engineState.sky = sky;
        if (ready) this.engineState.lamps = lamps;
        if (skyChanged && sky) this.engineState.environmentMap = undefined;
      }
    }
    // Check if recompile is required
    if (this.engineState.temporal !== this.config.temporal || this.engineState.restir !== this.config.restir || this.engineState.renderResolution !== this.config.renderResolution || this.engineState.translucent !== this.scene.translucent || this.engineState.sheen !== this.scene.sheen || this.engineState.anisotropic !== this.scene.anisotropic || this.engineState.coat !== this.scene.coat || this.engineState.dispersion !== this.scene.dispersion || this.engineState.transmission !== this.scene.transmission || this.engineState.metallic !== this.scene.metallic || this.engineState.roughGlass !== this.scene.roughGlass || this.engineState.relief !== this.scene.relief || this.engineState.areaLights !== this.scene.areaLights || this.engineState.emissiveTexture !== this.scene.emissiveTexture || this.engineState.roughnessTexture !== this.scene.roughnessTexture || this.engineState.metallicTexture !== this.scene.metallicTexture || this.engineState.restir && this.engineState.lamps !== lamps || this.engineState.absorption !== this.scene.absorption || this.engineState.straightThrough !== this.scene.straightThrough || this.engineState.clearTexels !== this.scene.clearTexels || (this.engineState.environmentMap !== this.scene.environmentMap && (this.engineState.sky || !sky))) {
      // Unbind GPUBuffers
      Prototype.triangleManager.releaseGPUBuffer();
      Prototype.BVHManager.releaseGPUBuffer();
      Prototype.boundingVertexManager.releaseGPUBuffer();
      Texture.textureInstanceBufferManager.releaseGPUBuffer();
      Texture.textureDataBufferManager.releaseGPUBuffer();
      this.scene.instanceUintManager.releaseGPUBuffer();
      this.scene.instanceTransformManager.releaseGPUBuffer();
      this.scene.instanceMaterialManager.releaseGPUBuffer();
      this.scene.instanceBVHManager.releaseGPUBuffer();
      this.scene.instanceBoundingVertexManager.releaseGPUBuffer();
      this.scene.lightManager.releaseGPUBuffer();
      this.scene.lightTreeManager.releaseGPUBuffer();

      console.log("RECOMPILE");
      console.log(this.engineState.temporal, this.config.temporal);
      // Update Textures
      requestAnimationFrame(() => this.prepareEngine(device, context));
      return;
    }
    // Request browser to render frame with hardware acceleration
    requestAnimationFrame(() => {
      setTimeout(() => {
        this.frameCycle(device, context, bindGroupLayouts, pipelines, renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer, gpuManagers);
      }, 1000 / this.fpsLimit);
    });
    
    // Swap antialiasing program if needed
    // console.log (this.engineState.antialiasing, this.config.antialiasing);
    if (this.engineState.antialiasing !== this.config.antialiasing) {
      // Use internal antialiasing variable for actual state of antialiasing.
      this.engineState.antialiasing = this.config.antialiasing;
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
    const totalTriangleCount: number = this.scene.updateBuffers();
    // The light BVH waits for the mean emission of emissive textures, frames hold back until it is computed anew
    if (this.scene.triangleEmissionStale) {
      this.triangleEmissionPass ??= pipelines.triangleEmission.compute(this.scene, gpuManagers.textureDataGPUManager.gpuResource, gpuManagers.textureInstanceGPUManager.gpuResource,
        gpuManagers.triangleGPUManager.gpuResource, gpuManagers.instanceUintGPUManager.gpuResource, totalTriangleCount).then(() => { this.triangleEmissionPass = undefined; });
      return;
    }
    if (!this.isSized) this.resize(device);
    // Render new Image, work through queue
    this.renderFrame(
      device, context,
      bindGroupLayouts, pipelines,
      renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer,
      gpuManagers, totalTriangleCount
    );
    // Update frame counter
    this.updatePerformanceMetrics();
  }

  async renderFrame (
    device: GPUDevice, context: GPUCanvasContext,
    bindGroupLayouts: PathTracerBindGroupLayouts, pipelines: PathTracerPipelines,
    renderPassDescriptor: GPURenderPassDescriptor, uniformFloatBuffer: GPUBuffer, uniformUintBuffer: GPUBuffer,
    gpuBufferManagers: PathTracerGPUBufferManagers, totalTriangleCount: number
  ) {
    // Immediately return if no canvas size dependent resources aren't available
    if (!this.canvasSizeDependentResources) return;
    // Calculate jitter for temporal antialiasing
    let jitter = { x: 0, y: 0 };
    if (this.antialiasingModule instanceof TAA) jitter = this.antialiasingModule.jitter();
    // Calculate projection matrix
    // let dir = { x: this.camera.direction.x, y: this.camera.direction.y };
    let dirJitter = { x: this.camera.direction.x + jitter.x, y: this.camera.direction.y + jitter.y };
    let canvasTarget = context.getCurrentTexture();
    // Assemble lists to fill bind groups
    let computeTargetView =
      this.engineState.temporal ? this.canvasSizeDependentResources!.temporalIn!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) :
      !this.antialiasingModule ? this.canvasSizeDependentResources!.canvasIn!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) :
      this.antialiasingModule.textureInView2dArray;

    if (!computeTargetView) throw new Error("Could not create compute target view.");

    // Fill render binding groups
    const depthGroup = device.createBindGroup({
      label: "depth buffer for depth testing raster pass",
      layout: bindGroupLayouts.depthGroupLayout,
      entries: [ { binding: 0, resource: { buffer: this.canvasSizeDependentResources!.depthBuffer }} ]
    });

    const rasterRenderGroup = device.createBindGroup({
      label: "render output group for raster pass",
      layout: bindGroupLayouts.rasterRenderGroupLayout,
      entries: [
        { binding: 0, resource: { buffer: this.canvasSizeDependentResources!.depthBuffer }},
        { binding: 1, resource: { buffer: this.canvasSizeDependentResources!.offsetBuffer } },
        { binding: 2, resource: this.canvasSizeDependentResources!.absolutePositionTexture.createView() },
        { binding: 3, resource: this.canvasSizeDependentResources!.uvTexture.createView() }
      ]
    });



    
    const computeRenderGroup = device.createBindGroup({
      label: "render input group for compute pass",
      layout: bindGroupLayouts.computeRenderGroupLayout,
      entries: [
        { binding: 0, resource: computeTargetView },
        { binding: 1, resource: { buffer: this.canvasSizeDependentResources!.offsetBuffer } },
        { binding: 2, resource: this.canvasSizeDependentResources!.absolutePositionTexture.createView() },
        { binding: 3, resource: this.canvasSizeDependentResources!.uvTexture.createView() },
      ]
    });
    

    let shiftGroup: GPUBindGroup | undefined;
    let selectiveAverageGroup: GPUBindGroup | undefined;
    // let reprojectGroup: GPUBindGroup | undefined;
    let temporalDynamicGroup: GPUBindGroup | undefined;
    
    if (this.engineState.temporal) {
      let temporalTargetView = this.antialiasingModule ? this.antialiasingModule.textureInView : canvasTarget.createView();
      // console.log(temporalTargetView);
      if (!temporalTargetView) throw new Error("Could not create temporal target view.");
      // Create shift group with array views
      shiftGroup = device.createBindGroup({ 
        label: "bind group for motion correction pass", layout: bindGroupLayouts.shiftGroupLayout!, 
        entries: [
          { binding: 0, resource: this.canvasSizeDependentResources!.accumulatedTargetFloat!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) },
          { binding: 1, resource: this.canvasSizeDependentResources!.accumulatedTargetUint!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) },
          { binding: 2, resource: this.canvasSizeDependentResources!.shiftTargetFloat!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) },
          { binding: 3, resource: this.canvasSizeDependentResources!.shiftTargetUint!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) },
          // { binding: 4, resource: { buffer: this.canvasSizeDependentResources!.depthBuffer } },
          { binding: 4, resource: this.canvasSizeDependentResources!.absolutePositionTexture.createView() },
          { binding: 5, resource: { buffer: this.canvasSizeDependentResources!.offsetBuffer } },
          { binding: 6, resource: { buffer: this.canvasSizeDependentResources!.shiftLock! } },
          { binding: 7, resource: this.canvasSizeDependentResources!.accumulatedTargetState!.createView() },
          { binding: 8, resource: this.canvasSizeDependentResources!.shiftTargetState!.createView() }
        ]
      });
      // Create selective average group with array views
      selectiveAverageGroup = device.createBindGroup({ 
        label: "bind group accumulation pass", layout: this.antialiasingModule ? bindGroupLayouts.selectiveAverageGroupLayout! : bindGroupLayouts.drawnAverageGroupLayout!, 
        entries: [
          { binding: 0, resource: this.canvasSizeDependentResources!.temporalIn!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) },
          { binding: 1, resource: this.canvasSizeDependentResources!.shiftTargetFloat!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) },
          { binding: 2, resource: this.canvasSizeDependentResources!.shiftTargetUint!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) },
          { binding: 3, resource: this.canvasSizeDependentResources!.accumulatedTargetFloat!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) },
          { binding: 4, resource: this.canvasSizeDependentResources!.accumulatedTargetUint!.createView({ dimension: "2d-array", arrayLayerCount: 2 }) },
          { binding: 5, resource: temporalTargetView },
          { binding: 6, resource: this.canvasSizeDependentResources!.shiftTargetState!.createView() },
          { binding: 7, resource: this.canvasSizeDependentResources!.accumulatedTargetState!.createView() }
        ] 
      });

      temporalDynamicGroup = device.createBindGroup({
        label: "dynamic binding group for temporal pass", layout: bindGroupLayouts.temporalDynamicGroupLayout!,
        entries: [
          { binding: 0, resource: { buffer: uniformFloatBuffer } },
          { binding: 1, resource: { buffer: uniformUintBuffer } },
          { binding: 2, resource: { buffer: gpuBufferManagers.instanceTransformGPUManager.gpuResource } }
        ]
      });
    }

    if (this.antialiasingModule) this.antialiasingModule.createBindGroup(this.canvasSizeDependentResources!.canvasIn);
    
    const canvasGroup = device.createBindGroup({
      label: "render input group for canvas pass", layout: bindGroupLayouts.canvasGroupLayout!,
      entries: [
        { binding: 0, resource: this.canvasSizeDependentResources!.canvasIn.createView({ dimension: "2d" }) },
        { binding: 1, resource: canvasTarget.createView() }
      ]
    });

    // Create buffer groups with static buffers
    const rasterGeometryGroup = device.createBindGroup({
      label: "bind group for raster geometry pass",
      layout: bindGroupLayouts.rasterGeometryGroupLayout,
      entries: [
        { binding: 0, resource: gpuBufferManagers.triangleGPUManager.gpuResource }
      ]
    });

    
    const computeGeometryGroup = device.createBindGroup({
      label: "bind group for compute geometry pass",
      layout: bindGroupLayouts.computeGeometryGroupLayout,
      entries: [
        { binding: 0, resource: gpuBufferManagers.triangleGPUManager.gpuResource },
        { binding: 1, resource: gpuBufferManagers.BVHGPUManager.gpuResource },
        { binding: 2, resource: gpuBufferManagers.boundingVertexGPUManager.gpuResource },
        { binding: 3, resource: gpuBufferManagers.lightTreeGPUManager.gpuResource }
      ]
    });

    const computeTextureGroup = device.createBindGroup({
      label: "bind group for compute texture pass",
      layout: bindGroupLayouts.computeTextureGroupLayout,
      entries: [
        { binding: 0, resource: gpuBufferManagers.textureDataGPUManager.gpuResource },
        { binding: 1, resource: { buffer: gpuBufferManagers.textureInstanceGPUManager.gpuResource } },
        { binding: 2, resource: gpuBufferManagers.environmentMapGPUManager.gpuResource },
        { binding: 3, resource: gpuBufferManagers.environmentMapGPUManager.gpuSampler },
        { binding: 4, resource: gpuBufferManagers.environmentMapGPUManager.cdf.createView() }
      ]
    });

    
    // Set render target for canvas
    renderPassDescriptor.colorAttachments = [{ view: canvasTarget.createView(), clearValue: [0, 0, 0, 0], loadOp: "clear", storeOp: "store" }];

    // Calculate camera offset and projection matrix
    const aspect: number = this.canvas.width / this.canvas.height;
    const fov_x_rad: number = this.camera.fov * Math.PI / 180.0;
    const focal_x: number = 1.0 / Math.tan(fov_x_rad / 2.0);
    const focal_y: number = focal_x * aspect;
    // 2. View matrix (camera orientation)
    const cos_x: number = Math.cos(dirJitter.x);
    const sin_x: number = Math.sin(dirJitter.x);
    const cos_y: number = Math.cos(dirJitter.y);
    const sin_y: number = Math.sin(dirJitter.y);
    // Camera basis vectors in world space.
    const right_vec: Vector<3> = new Vector<3>(cos_x, 0, -sin_x);
    const up_vec: Vector<3> = new Vector<3>(-sin_x * sin_y, cos_y, -cos_x * sin_y);
    const forward_vec: Vector<3> = new Vector<3>(sin_x * cos_y, sin_y, cos_x * cos_y);

    // World-to-camera rotation matrix has camera basis vectors as rows.
    const worldToCamera: Matrix<3, 3> = new Matrix<3, 3>(
      right_vec,
      up_vec,
      vector_scale(forward_vec, -1)
    );
    
    const viewMatrix: Matrix<3, 3> = new Matrix<3, 3>(
      vector_scale(worldToCamera[0]!, focal_x),
      vector_scale(worldToCamera[1]!, focal_y),
      worldToCamera[2]!
    );

    const invViewMatrix: Matrix<3, 3> = moore_penrose(viewMatrix);
    const temporalCount = this.engineState.temporal ? this.frameCounter : 0;
    const view: Array<number> = [
      viewMatrix[0]![0]!, viewMatrix[1]![0]!, viewMatrix[2]![0]!, 0,
      viewMatrix[0]![1]!, viewMatrix[1]![1]!, viewMatrix[2]![1]!, 0,
      viewMatrix[0]![2]!, viewMatrix[1]![2]!, viewMatrix[2]![2]!, 0,
      this.camera.position.x, this.camera.position.y, this.camera.position.z, 0
    ];
    const sceneChanged: boolean = this.sceneChanged();
    const { position, direction, fov } = this.camera, camera: Array<number> = [position.x, position.y, position.z, direction.x, direction.y, fov];
    this.framesAtRest = sceneChanged || camera.some((value, i) => value !== this.previousCamera[i]) ? 0 : this.framesAtRest + 1;
    this.previousCamera = camera;
    // Update uniform values on GPU
    if (uniformFloatBuffer) device.queue.writeBuffer(uniformFloatBuffer, 0, new Float32Array([
      // View matrix
      ...view.slice(0, 12),
      // View matrix inverse
      invViewMatrix[0]![0]!, invViewMatrix[1]![0]!, invViewMatrix[2]![0]!, 0,
      invViewMatrix[0]![1]!, invViewMatrix[1]![1]!, invViewMatrix[2]![1]!, 0,
      invViewMatrix[0]![2]!, invViewMatrix[1]![2]!, invViewMatrix[2]![2]!, 0,
      // Camera
      ...view.slice(12),
      // Ambient light
      this.scene.ambientLight.x, this.scene.ambientLight.y, this.scene.ambientLight.z,
      // max temporal reproject
      this.config.maxReprojections,
      // Previous view matrix and camera
      ...this.previousView
    ]));
    this.previousView = view;

    //let firstEnvMapSide: HTMLImageElement | undefined = this.scene.environmentMap.cubeSideImages[0];
    // A map whose light the path tracer without the sky doesn't sample isn't shown either
    let envMapSize: Vector<2> = this.engineState.sky ? this.scene.environmentMap.imageSize : new Vector(1, 1);

    // A frame's n samples are numbered from the frame's number times n on, which goes on past those drawn already where n fell
    const sampleFrame: number = Math.max(this.frameCounter, Math.ceil(this.samplesDrawn / this.config.samplesPerPixel));
    this.samplesDrawn = (sampleFrame + 1) * this.config.samplesPerPixel;

    if (uniformUintBuffer) device.queue.writeBuffer(uniformUintBuffer, 0, new Uint32Array([
      // Render size
      this.canvas.width, this.canvas.height,
      // Temporal target
      temporalCount,
      // Temporal max
      TEMPORAL_MAX,

      // render for temporal or not
      (this.engineState.temporal ? 1 : 0),
      // amount of samples per ray
      this.config.samplesPerPixel,
      // max reflections of ray
      this.config.maxBounces,
      // Tonemapping operator
      (this.config.tonemapping ? 1 : 0),

      // Environment map size
      envMapSize.x, envMapSize.y,
      // Point light count, frame index, ReSTIR decorrelation and spatial neighbours
      this.scene.lightCount, sampleFrame, (this.config.restirDecorrelation ? 1 : 0), this.config.restirNeighbours,
      // Whether the scene or the camera moved shortly before
      (this.framesAtRest < UNREST_FRAMES ? 1 : 0)
      // Environment map mip level count
      // gpuBufferManagers.environmentMapGPUManager.mipLevelCount
    ]));

    // Create buffer groups with dynamic buffers
    const rasterDynamicGroup = device.createBindGroup({
      label: "dynamic binding group for raster pass",
      layout: bindGroupLayouts.rasterDynamicGroupLayout,
      entries: [
        { binding: 0, resource: { buffer: uniformFloatBuffer } },
        { binding: 1, resource: { buffer: uniformUintBuffer } },
        { binding: 2, resource: { buffer: gpuBufferManagers.instanceUintGPUManager.gpuResource } },
        { binding: 3, resource: { buffer: gpuBufferManagers.instanceTransformGPUManager.gpuResource } }
      ],
    });

    const computeDynamicGroup = device.createBindGroup({
      label: "dynamic binding group for compute pass",
      layout: bindGroupLayouts.computeDynamicGroupLayout,
      entries: [
        { binding: 0, resource: { buffer: uniformFloatBuffer } },
        { binding: 1, resource: { buffer: uniformUintBuffer } },
        { binding: 2, resource: { buffer: gpuBufferManagers.lightGPUManager.gpuResource } },

        { binding: 3, resource: { buffer: gpuBufferManagers.instanceUintGPUManager.gpuResource } },
        { binding: 4, resource: { buffer: gpuBufferManagers.instanceTransformGPUManager.gpuResource } },
        { binding: 5, resource: { buffer: gpuBufferManagers.instanceMaterialGPUManager.gpuResource } },

        { binding: 6, resource: { buffer: gpuBufferManagers.instanceBVHGPUManager.gpuResource } },
        { binding: 7, resource: { buffer: gpuBufferManagers.instanceBoundingVertexGPUManager.gpuResource } },
      ],
    });

    const postDynamicGroup = device.createBindGroup({
      label: "dynamic binding group for post processing passes",
      layout: bindGroupLayouts.postDynamicGroupLayout,
      entries: [
        { binding: 0, resource: { buffer: uniformFloatBuffer } },
        { binding: 1, resource: { buffer: uniformUintBuffer } }
      ]
    });

    const clusterDims: Vector<2> = new Vector(Math.ceil(this.canvas.width / 8), Math.ceil(this.canvas.height / 8));

    // Command encoders record commands for the GPU to execute.
    let commandEncoder = device.createCommandEncoder();

    commandEncoder.clearBuffer(this.canvasSizeDependentResources.depthBuffer);
    commandEncoder.clearBuffer(this.canvasSizeDependentResources.offsetBuffer);
    // if (this.canvasSizeDependentResources.shiftLock) commandEncoder.clearBuffer(this.canvasSizeDependentResources.shiftLock);

    // All rendering commands happen in a render pass
    let depthEncoder = commandEncoder.beginRenderPass(renderPassDescriptor);
    // Set the pipeline to use when drawing
    depthEncoder.setPipeline(pipelines.depthPipeline);
    // Set storage buffers for rester pass
    depthEncoder.setBindGroup(0, depthGroup);
    depthEncoder.setBindGroup(1, rasterGeometryGroup);
    depthEncoder.setBindGroup(2, rasterDynamicGroup);
    // Draw vertices using the previously set pipeline
    depthEncoder.draw(3, totalTriangleCount);
    /*
    if (this.frameCounter % 100 === 0) {
      // console.log("totalTriangleCount", totalTriangleCount);
      // console.log(this.scene.instanceUintManager.bufferView);
      // console.log(this.scene.instanceBVHManager.bufferView);
      // console.log(this.scene.instanceBoundingVertexManager.bufferView);
      // console.log(Prototype.triangleManager.bufferView);
    }
    */
    // End the render pass
    depthEncoder.end();

    

    
    // All rendering commands happen in a render pass
    let renderEncoder = commandEncoder.beginRenderPass(renderPassDescriptor);
    // Set the pipeline to use when drawing
    renderEncoder.setPipeline(pipelines.rasterPipeline);
    // Set storage buffers for rester pass
    renderEncoder.setBindGroup(0, rasterRenderGroup);
    renderEncoder.setBindGroup(1, rasterGeometryGroup);
    renderEncoder.setBindGroup(2, rasterDynamicGroup);
    // Draw vertices using the previously set pipeline
    renderEncoder.draw(3, totalTriangleCount);
    // End the render pass
    renderEncoder.end();


    if (this.engineState.temporal) {
      let shiftEncoder = commandEncoder.beginComputePass();
      // Set the storage buffers and textures for compute pass
      shiftEncoder.setPipeline(pipelines.shiftPipeline!);
      shiftEncoder.setBindGroup(0, shiftGroup);
      shiftEncoder.setBindGroup(1, temporalDynamicGroup);
      shiftEncoder.dispatchWorkgroups(clusterDims.x, clusterDims.y);
      // End motion correction pass
      shiftEncoder.end();
    }
    

    let computeClusterDims: Vector<2> = new Vector(Math.ceil(this.canvas.width / 8), Math.ceil(this.canvas.height / 8));
    
    if (this.restir) {
      const { offsetBuffer, absolutePositionTexture, uvTexture, restirResources } = this.canvasSizeDependentResources;
      this.restir.encode(commandEncoder, computeTargetView, offsetBuffer, absolutePositionTexture, uvTexture, restirResources!, [computeTextureGroup, computeGeometryGroup, computeDynamicGroup], this.canvas.width, this.canvas.height, sceneChanged);
    } else {
      // Run compute shader
      let computeEncoder = commandEncoder.beginComputePass();
      // Set the storage buffers and textures for compute pass
      computeEncoder.setPipeline(pipelines.computePipeline!);
      computeEncoder.setBindGroup(0, computeRenderGroup);
      computeEncoder.setBindGroup(1, computeTextureGroup);
      computeEncoder.setBindGroup(2, computeGeometryGroup);
      computeEncoder.setBindGroup(3, computeDynamicGroup);
      computeEncoder.dispatchWorkgroups(computeClusterDims.x, computeClusterDims.y);
      // End compute pass
      computeEncoder.end();
    }

    // Execute temporal pass if activated
    if (this.engineState.temporal) {
      let selectiveAverageEncoder = commandEncoder.beginComputePass();
      // Set the storage buffers and textures for compute pass
      if (this.antialiasingModule) pipelines.selectiveAveragePipeline ??= this.createComputePipeline(device, averageShader(false), "selective average pipeline", bindGroupLayouts.selectiveAverageGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
      selectiveAverageEncoder.setPipeline(this.antialiasingModule ? pipelines.selectiveAveragePipeline! : pipelines.drawnAveragePipeline!);
      selectiveAverageEncoder.setBindGroup(0, selectiveAverageGroup);
      selectiveAverageEncoder.setBindGroup(1, temporalDynamicGroup);
      selectiveAverageEncoder.dispatchWorkgroups(clusterDims.x, clusterDims.y);

      selectiveAverageEncoder.end();
    }
    
    if (this.antialiasingModule) {
      this.antialiasingModule.renderFrame(commandEncoder);
    }

    
    // The average has drawn on the canvas already where nothing reads it
    if (!this.engineState.temporal || this.antialiasingModule) {
      let canvasEncoder = commandEncoder.beginComputePass();
      // Set the storage buffers and textures for compute pass
      canvasEncoder.setPipeline(pipelines.canvasPipeline);
      canvasEncoder.setBindGroup(0, canvasGroup);
      canvasEncoder.setBindGroup(1, postDynamicGroup);
      canvasEncoder.dispatchWorkgroups(clusterDims.x, clusterDims.y);
      // End compute pass
      canvasEncoder.end();
    }
    
    
    
    // Finish recording commands, which creates a command buffer.
    let commandBuffer = commandEncoder.finish();
    device.queue.submit([commandBuffer]);
    

  }
}
