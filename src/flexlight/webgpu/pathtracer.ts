import { RendererType } from "../common/renderer.js";
import { WebGPUReferences } from "./renderer-webgpu.js";
import { createGroup, createLayout, Engine, FLOAT_LAYERS, FLOAT_TEXTURE, GeometryRendererWGPU, READ_STORAGE, ShadingGroups, UINT_LAYERS, UNIFORM, WRITE_STORAGE, written } from "./geometry-renderer.js";
import { Scene } from "../common/scene/scene.js";
import { Camera } from "../common/scene/camera.js";
import { Config } from "../common/config.js";
import { EnvironmentMap } from "../common/scene/environment-map.js";
import { BufferToRGBA } from "./buffer-to-gpu/buffer-to-rgba.js";
import { POW32M1, Vector } from "../common/lib/math.js";
import { ReSTIR, ReSTIRResources } from "./restir.js";
import { TriangleEmission } from "./triangle-emission.js";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import UniformsSource from './shaders/uniforms.wgsl';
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
// WGSL has no includes, the shared kernels, the material and the scene precede the shader of the path tracer and of ReSTIR
// SKY compiles the sampling of the sky out where FlexKernels reads the environment map's size
const PATHTRACER_COMPUTE_SHADER = FlexKernelsShader.replaceAll("uniforms_uint.environment_map_size", "select(vec2<u32>(0u), uniforms_uint.environment_map_size, SKY)") + SceneSource + PathtracerComputeSource;
// Milliseconds a scene without an environment map draws on before the path tracer without a sky compiles, which one loading late would make useless
const SKY_WAIT = 10000;


interface PathTracerEngine extends Engine {
  layouts: Engine["layouts"] & {
    // Undefined without the temporal passes
    shiftGroupLayout: GPUBindGroupLayout | undefined;
    selectiveAverageGroupLayout: GPUBindGroupLayout | undefined;
    // reprojectGroupLayout: GPUBindGroupLayout | undefined;
    temporalDynamicGroupLayout: GPUBindGroupLayout | undefined;
  };
  pipelines: Engine["pipelines"] & {
    shiftPipeline: GPUComputePipeline | undefined;
    selectiveAveragePipeline: GPUComputePipeline | undefined;
    // reprojectPipeline: GPUComputePipeline | undefined;
    triangleEmission: TriangleEmission;
  };
  gpuManagers: Engine["gpuManagers"] & { lightTreeGPUManager: BufferToRGBA<Uint32Array<ArrayBuffer>> };
}

// Textures and buffers of the canvas' size that the temporal passes keep a frame's light in
interface TemporalResources {
  temporalIn: GPUTexture;
  shiftTargetFloat: GPUTexture;
  shiftTargetUint: GPUTexture;
  accumulatedTargetFloat: GPUTexture;
  accumulatedTargetUint: GPUTexture;
  shiftLock: GPUBuffer;
}

interface EngineState {
  temporal: boolean;
  restir: boolean;
  translucent: boolean;
  sheen: boolean;
  anisotropic: boolean;
  coat: boolean;
  dispersion: boolean;
  straightThrough: boolean;
  sky: boolean;
  environmentMap: EnvironmentMap | undefined;
  renderResolution: number;
}

const TEMPORAL_MAX = 2 ** 23 - 1;

export class PathTracerWGPU extends GeometryRendererWGPU<PathTracerEngine> {
  readonly type: RendererType = "pathtracer";

  private temporalResources: TemporalResources | undefined;
  private restirResources: ReSTIRResources | undefined;
  private restir: ReSTIR | undefined;
  // Mean emission of emissive textures being computed, the frames held back until it is read back
  private triangleEmissionPass: Promise<void> | undefined;
  // View matrix and camera position of the previous frame for reprojection
  private previousView: Array<number> = new Array(16).fill(0);
  // Samples per pixel drawn so far
  private samplesDrawn: number = 0;
  private engineState: EngineState = {
    temporal: false, restir: false, translucent: false, sheen: false, anisotropic: false, coat: false, dispersion: false, straightThrough: false, sky: true,
    environmentMap: undefined, renderResolution: 0
  };

  // The two compute pipelines last asked for by entry point and constants, once they are ready too, and the device they are of
  private compiled: Map<string, { device: GPUDevice, pipeline: Promise<GPUComputePipeline>, ready?: GPUComputePipeline }> = new Map();

  // Create new PathTracer from canvas and setup movement
  constructor (canvas: HTMLCanvasElement, scene: Scene, camera: Camera, config: Config) {
    super(canvas, scene, camera, config);
    this.references = this.compileEarly();
  }

  // Compile for a scene of no special lobes while the scene still loads, by the settings of the turn that made this renderer,
  // unless that turn replaced it, as a page set to another backend does
  private async compileEarly(): Promise<WebGPUReferences | undefined> {
    await undefined;
    if (!this.references) return;
    const references = await this.requestWebGPUReferences();
    if (this.references !== undefined && !this.config.restir) this.compileCompute(references.device, this.createBindGroupLayouts(references.device));
    return references;
  }

  protected override resize(device: GPUDevice): void {
    super.resize(device);
    const { width, height } = this.canvas;
    this.destroyAll(this.temporalResources);
    const texture = (format: GPUTextureFormat, layers: number) => device.createTexture({ size: [width, height, layers], format, usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    this.temporalResources = this.engineState.temporal ? {
      // Init canvas render texture
      temporalIn: texture("rgba32float", 2),
      // Init temporal screen space correction render target
      shiftTargetFloat: texture("rgba32float", 1),
      shiftTargetUint: texture("rgba32uint", 3),
      // Init temporal screen space correction render target
      accumulatedTargetFloat: texture("rgba32float", 1),
      accumulatedTargetUint: texture("rgba32uint", 3),
      // Init shift lock buffer
      shiftLock: device.createBuffer({ size: width * height * 4, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST})
    } : undefined;
    if (this.temporalResources) device.queue.writeBuffer(this.temporalResources.shiftLock, 0, new Uint32Array(new Array(width * height).fill(POW32M1)));
    this.restirResources = this.restir?.createResources(width, height);
  }

  protected createBindGroupLayouts(device: GPUDevice): PathTracerEngine["layouts"] {
    const { COMPUTE } = GPUShaderStage, { temporal } = this.engineState;
    // let reprojectGroupLayout: GPUBindGroupLayout | undefined = undefined;
    return {
      ...this.createSharedBindGroupLayouts(device,
        [UINT_LAYERS],    // light bvh, restir_temporal then samples 13 of 16 textures
        [FLOAT_TEXTURE]   // environment map luminance cdf
      ),
      shiftGroupLayout: temporal ? createLayout(device, COMPUTE,
        FLOAT_LAYERS, UINT_LAYERS, written("rgba32float", "2d-array"), written("rgba32uint", "2d-array"),
        // { binding: 4, visibility: GPUShaderStage.COMPUTE, buffer: { type: "read-only-storage" } },
        FLOAT_TEXTURE, READ_STORAGE, WRITE_STORAGE
      ) : undefined,
      selectiveAverageGroupLayout: temporal ? createLayout(device, COMPUTE,
        FLOAT_LAYERS, FLOAT_LAYERS, UINT_LAYERS, written("rgba32float", "2d-array"), written("rgba32uint", "2d-array"), written("rgba32float")
      ) : undefined,
      /*
      reprojectGroupLayout = device.createBindGroupLayout({
        entries: [
          { binding: 0, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "unfilterable-float", viewDimension: "2d-array" } },
          { binding: 1, visibility: GPUShaderStage.COMPUTE, texture: { sampleType: "uint", viewDimension: "2d-array" } },
          { binding: 2, visibility: GPUShaderStage.COMPUTE, storageTexture: { access: "write-only", format: "rgba32float", viewDimension: "2d" } }
        ]
      });
      */
      /*reprojectGroupLayout,*/
      temporalDynamicGroupLayout: temporal ? createLayout(device, COMPUTE,
        UNIFORM,      // uniforms
        UNIFORM,      // uniforms
        READ_STORAGE  // instance transforms
      ) : undefined
    };
  }

  private compileCompute(device: GPUDevice, bindGroupLayouts: PathTracerEngine["layouts"], sky: boolean = this.engineState.sky) {
    const compute = { entryPoint: "compute", constants: { RESTIR_USED: 0, TRANSLUCENT: Number(this.engineState.translucent), SHEEN: Number(this.engineState.sheen), ANISOTROPY: Number(this.engineState.anisotropic), COAT: Number(this.engineState.coat), DISPERSION: Number(this.engineState.dispersion), STRAIGHT_THROUGH: Number(this.engineState.straightThrough), SKY: Number(sky) } };
    const key = JSON.stringify(compute);
    let compiled = this.compiled.get(key);
    if (compiled?.device !== device) {
      const asked: typeof compiled = compiled = { device, pipeline: device.createComputePipelineAsync({ label: "compute pipeline",
        layout: device.createPipelineLayout({ bindGroupLayouts: [bindGroupLayouts.computeRenderGroupLayout, bindGroupLayouts.computeTextureGroupLayout, bindGroupLayouts.computeGeometryGroupLayout, bindGroupLayouts.computeDynamicGroupLayout] }),
        compute: { module: device.createShaderModule({ code: PATHTRACER_COMPUTE_SHADER }), ...compute } }) };
      asked.pipeline.then((pipeline) => { asked.ready = pipeline; }, (error) => console.error("The path tracer failed to compile:", error.message));
    }
    // The one asked for last goes to the end, the first of three is dropped
    this.compiled.delete(key);
    this.compiled.set(key, compiled);
    if (this.compiled.size > 2) this.compiled.delete(this.compiled.keys().next().value!);
    return compiled;
  }

  protected async createPipelines(device: GPUDevice, bindGroupLayouts: PathTracerEngine["layouts"]): Promise<PathTracerEngine["pipelines"]> {
    // Init pipelines
    this.restir = this.engineState.restir ? new ReSTIR(device, PATHTRACER_COMPUTE_SHADER, [bindGroupLayouts.computeTextureGroupLayout, bindGroupLayouts.computeGeometryGroupLayout, bindGroupLayouts.computeDynamicGroupLayout], { TRANSLUCENT: Number(this.engineState.translucent), SHEEN: Number(this.engineState.sheen), ANISOTROPY: Number(this.engineState.anisotropic), COAT: Number(this.engineState.coat), DISPERSION: Number(this.engineState.dispersion), STRAIGHT_THROUGH: Number(this.engineState.straightThrough) }) : undefined;
    const shared = this.createSharedPipelines(device, bindGroupLayouts);
    const computePipeline = this.engineState.restir ? undefined : this.compileCompute(device, bindGroupLayouts).pipeline;

    let shiftPipeline: GPUComputePipeline | undefined = undefined;
    let selectiveAveragePipeline: GPUComputePipeline | undefined = undefined;
    // let reprojectPipeline: GPUComputePipeline | undefined = undefined;

    if (this.engineState.temporal) {
      // Pipeline for screen space correction of motion before accumulation
      shiftPipeline = this.createComputePipeline(device, UniformsSource + PathtracerShiftShader, "shift pipeline", bindGroupLayouts.shiftGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
      // Pipeline for temporal accumulation
      selectiveAveragePipeline = this.createComputePipeline(device, UniformsSource + PathtracerSelectiveAverageShader, "selective average pipeline", bindGroupLayouts.selectiveAverageGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
      // Pipeline for temporal reprojection
      // reprojectPipeline = this.createComputePipeline(device, PathtracerReprojectShader, "reproject pipeline", bindGroupLayouts.reprojectGroupLayout!, bindGroupLayouts.temporalDynamicGroupLayout!);
    }

    const triangleEmission = new TriangleEmission(device, PATHTRACER_COMPUTE_SHADER);
    return { ...shared, computePipeline: await computePipeline, shiftPipeline, selectiveAveragePipeline, /*reprojectPipeline,*/ triangleEmission };
  }
  
  protected updateEngineState(): void {
    this.engineState.temporal = this.config.temporal;
    this.engineState.restir = this.config.restir;
    this.engineState.translucent = this.scene.translucent;
    this.engineState.sheen = this.scene.sheen;
    this.engineState.anisotropic = this.scene.anisotropic;
    this.engineState.coat = this.scene.coat;
    this.engineState.dispersion = this.scene.dispersion;
    this.engineState.straightThrough = this.scene.straightThrough;
    // The path tracer with the sky draws every scene first, so an environment loaded later finds it compiled
    this.engineState.sky = true;
    // An environment loaded after the start is uploaded by preparing the engine again
    this.engineState.environmentMap = this.scene.environmentMap;
    this.engineState.renderResolution = this.config.renderResolution;
  }

  protected isOutdated(): boolean {
    return this.engineState.temporal !== this.config.temporal || this.engineState.restir !== this.config.restir || this.engineState.renderResolution !== this.config.renderResolution || this.engineState.translucent !== this.scene.translucent || this.engineState.sheen !== this.scene.sheen || this.engineState.anisotropic !== this.scene.anisotropic || this.engineState.coat !== this.scene.coat || this.engineState.dispersion !== this.scene.dispersion || this.engineState.straightThrough !== this.scene.straightThrough || this.engineState.environmentMap !== this.scene.environmentMap;
  }

  protected createGPUManagers(device: GPUDevice): PathTracerEngine["gpuManagers"] {
    return { ...this.createSharedGPUManagers(device, false), lightTreeGPUManager: new BufferToRGBA<Uint32Array<ArrayBuffer>>(this.scene.lightTreeManager, device, "uint", "light tree buffer") };
  }

  protected override isReady({ device, layouts: bindGroupLayouts, pipelines, gpuManagers }: PathTracerEngine, totalTriangleCount: number): boolean {
    // A scene without an environment map goes on by the path tracer without the sky, once the wait for a late map is over and it has compiled
    const { x, y } = this.scene.environmentMap.imageSize;
    if (this.engineState.sky && !this.engineState.restir && (x <= 1 || y <= 1) && performance.now() - this.preparedAt >= SKY_WAIT) {
      const { ready } = this.compileCompute(device, bindGroupLayouts, false);
      if (ready) {
        pipelines.computePipeline = ready;
        this.engineState.sky = false;
      }
    }
    // The light BVH waits for the mean emission of emissive textures, frames hold back until it is computed anew
    if (this.scene.triangleEmissionStale) {
      this.triangleEmissionPass ??= pipelines.triangleEmission.compute(this.scene, gpuManagers.textureDataGPUManager.gpuResource, gpuManagers.textureInstanceGPUManager.gpuResource,
        gpuManagers.triangleGPUManager.gpuResource, gpuManagers.instanceUintGPUManager.gpuResource, totalTriangleCount).then(() => { this.triangleEmissionPass = undefined; });
      return false;
    }
    return true;
  }

  protected override geometryResources({ gpuManagers }: PathTracerEngine) { return [gpuManagers.lightTreeGPUManager.gpuResource]; }
  protected override textureResources({ gpuManagers }: PathTracerEngine) { return [gpuManagers.environmentMapGPUManager.cdf.createView()]; }

  protected createShadingTarget(): GPUTextureView | undefined {
    return this.temporalResources ? this.temporalResources.temporalIn.createView({ dimension: "2d-array", arrayLayerCount: 2 }) :
      !this.antialiasingModule ? this.sizedResources!.canvasIn.createView({ dimension: "2d-array", arrayLayerCount: 1 }) :
      this.antialiasingModule.textureInView2dArray;
  }

  protected writeUniforms({ device, uniformFloatBuffer, uniformUintBuffer }: PathTracerEngine, view: Array<number>, inverseView: Array<number>): void {
    const temporalCount = this.engineState.temporal ? this.frameCounter : 0;
    const camera: Array<number> = [this.camera.position.x, this.camera.position.y, this.camera.position.z, 0];
    // Update uniform values on GPU
    if (uniformFloatBuffer) device.queue.writeBuffer(uniformFloatBuffer, 0, new Float32Array([
      // View matrix
      ...view,
      // View matrix inverse
      ...inverseView,
      // Camera
      ...camera,
      // Ambient light
      this.scene.ambientLight.x, this.scene.ambientLight.y, this.scene.ambientLight.z,
      // max temporal reproject
      this.config.maxReprojections,
      // Previous view matrix and camera
      ...this.previousView
    ]));
    this.previousView = [...view, ...camera];

    //let firstEnvMapSide: HTMLImageElement | undefined = this.scene.environmentMap.cubeSideImages[0];
    let envMapSize: Vector<2> = this.scene.environmentMap.imageSize;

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
      this.scene.lightCount, sampleFrame, (this.config.restirDecorrelation ? 1 : 0), this.config.restirNeighbours
      // Environment map mip level count
      // gpuBufferManagers.environmentMapGPUManager.mipLevelCount
    ]));
  }

  protected shade({ device, layouts, pipelines, uniformFloatBuffer, uniformUintBuffer, gpuManagers }: PathTracerEngine, encoder: GPUCommandEncoder, target: GPUTextureView, { render, texture, geometry, dynamic }: ShadingGroups): void {
    const { offsetBuffer, absolutePositionTexture, uvTexture, canvasIn } = this.sizedResources!;
    const layers = (texture: GPUTexture, arrayLayerCount: number) => texture.createView({ dimension: "2d-array", arrayLayerCount });
    // let reprojectGroup: GPUBindGroup | undefined;
    const temporalDynamicGroup = this.temporalResources && createGroup(device, "dynamic binding group for temporal pass", layouts.temporalDynamicGroupLayout!,
      { buffer: uniformFloatBuffer }, { buffer: uniformUintBuffer }, { buffer: gpuManagers.instanceTransformGPUManager.gpuResource });
    if (this.temporalResources) {
      const { accumulatedTargetFloat, accumulatedTargetUint, shiftTargetFloat, shiftTargetUint, shiftLock } = this.temporalResources;
      // Create shift group with array views
      this.runComputePipeline(encoder, pipelines.shiftPipeline!, createGroup(device, "bind group for motion correction pass", layouts.shiftGroupLayout!,
        layers(accumulatedTargetFloat, 1), layers(accumulatedTargetUint, 3), layers(shiftTargetFloat, 1), layers(shiftTargetUint, 3),
        // { binding: 4, resource: { buffer: this.canvasSizeDependentResources!.depthBuffer } },
        absolutePositionTexture.createView(), { buffer: offsetBuffer }, { buffer: shiftLock }), temporalDynamicGroup!);
      // End motion correction pass
    }

    if (this.restir) {
      this.restir.encode(encoder, target, offsetBuffer, absolutePositionTexture, uvTexture, this.restirResources!, [texture, geometry, dynamic], this.canvas.width, this.canvas.height, this.sceneChanged());
    } else {
      this.runComputePipeline(encoder, pipelines.computePipeline!, render, texture, geometry, dynamic);
    }

    // Execute temporal pass if activated
    if (this.temporalResources) {
      const { temporalIn, accumulatedTargetFloat, accumulatedTargetUint, shiftTargetFloat, shiftTargetUint } = this.temporalResources;
      const temporalTargetView = this.antialiasingModule ? this.antialiasingModule.textureInView : canvasIn.createView({ dimension: "2d" });
      // console.log(temporalTargetView);
      if (!temporalTargetView) throw new Error("Could not create temporal target view.");
      // Create selective average group with array views
      this.runComputePipeline(encoder, pipelines.selectiveAveragePipeline!, createGroup(device, "bind group accumulation pass", layouts.selectiveAverageGroupLayout!,
        layers(temporalIn, 2), layers(shiftTargetFloat, 1), layers(shiftTargetUint, 3), layers(accumulatedTargetFloat, 1), layers(accumulatedTargetUint, 3), temporalTargetView), temporalDynamicGroup!);
    }
  }
}
