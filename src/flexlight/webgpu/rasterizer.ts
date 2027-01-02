

import { RendererType } from "../common/renderer.js";
import { columns, encodeCompute, RendererWGPU, SharedBindGroupLayouts, SharedGPUBufferManagers, SharedPipelines, SharedSizedResources, WebGPUReferences } from "./renderer-webgpu.js";
import { Scene } from "../common/scene/scene.js";
import { EnvironmentMap } from "../common/scene/environment-map.js";
import { Camera } from "../common/scene/camera.js";
import { Config } from "../common/config.js";
// import { Float16Array } from "../common/buffer/float-16-array.js";
// import { AlbedoTexture, EmissiveTexture, MetallicTexture, NormalTexture, RoughnessTexture, Texture } from "../common/scene/texture.js";
import { given } from "../common/lib/fold";
import { Matrix, moore_penrose, Vector } from "../common/lib/math.js";

import { TAA } from "./antialiasing/taa.js";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import FlexKernelsShader from './shaders/flexkernels/pathtracer.wgsl';
// @ts-ignore
import SceneSource from './shaders/scene.wgsl';
// @ts-ignore
import RasterizerComputeSource from './shaders/rasterizer-compute.wgsl';
// WGSL has no includes, the shared kernels, the material and the scene precede the rasterizer's shader
const RASTERIZER_COMPUTE_SHADER = FlexKernelsShader + SceneSource + RasterizerComputeSource;


interface RasterizerPipelines extends SharedPipelines {
  computePipeline: GPUComputePipeline;
}


interface EngineState {
  temporal: boolean;
  roughGlass: boolean;
  clearTexels: boolean;
  environmentMap: EnvironmentMap | undefined;
  renderResolution: number;
}

// let rasterRenderFormats = ["rgba32float", "rg32float"];

const TEMPORAL_MAX = 2 ** 23 - 1;

export class RasterizerWGPU extends RendererWGPU {
  readonly type: RendererType = "rasterizer";

  private canvasSizeDependentResources: SharedSizedResources | undefined;
  private engineState: EngineState = {
    temporal: false, roughGlass: false, clearTexels: false,
    environmentMap: undefined, renderResolution: 0
  };

  // Create new PathTracer from canvas and setup movement
  constructor (canvas: HTMLCanvasElement, scene: Scene, camera: Camera, config: Config) {
    super(scene, canvas, camera, config);
  }

  protected override releaseGPUBuffers(): void {
    super.releaseGPUBuffers();
    this.destroySizedResources(this.canvasSizeDependentResources);
    this.canvasSizeDependentResources = undefined;
  }

  private resize (device: GPUDevice): void {
    this.canvasSizeDependentResources = this.createSharedSizedResources(device, this.canvasSizeDependentResources);
    // Init antialiasing module texture if antialiasing module exists
    if (this.antialiasingModule) this.antialiasingModule.createTexture();
  }
  
  async render() {
    // Check if renderer is already running
    if (this.isRunning) throw new Error("Renderer already up and running!");
    // Before the device has come, so that one put in this renderer's place while it is pending starts in its stead
    this.isRunning = true;
    const startId = ++this.runId;

    // Request webgpu references
    const { device, context }: WebGPUReferences = await this.requestWebGPUReferences();
    if (this.runId !== startId) return;
    // Get prefered canvas format
    const preferedCanvasFormat = "rgba8unorm"; // await navigator.gpu.getPreferredCanvasFormat();

    context.configure({ device: device, format: preferedCanvasFormat, usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.STORAGE_BINDING });
    this.prepareEngine(device, context);
  }
  

  private createPipelines(device: GPUDevice, bindGroupLayouts: SharedBindGroupLayouts): RasterizerPipelines {
    // Init pipelines
    // Light's bounces between facets compiled in for a scene with such a material alone
    const computePipeline = this.createComputePipeline(device, `const ROUGH_GLASS: bool = ${this.engineState.roughGlass};\n` + given(RASTERIZER_COMPUTE_SHADER, { CLEAR_TEXELS: this.engineState.clearTexels }), "compute pipeline",
      bindGroupLayouts.computeRenderGroupLayout, bindGroupLayouts.computeTextureGroupLayout, bindGroupLayouts.computeGeometryGroupLayout, bindGroupLayouts.computeDynamicGroupLayout);
    
    return { ...this.createSharedPipelines(device, bindGroupLayouts), computePipeline };
  }
  
  private prepareEngine(device: GPUDevice, context: GPUCanvasContext) {
    // Halt renderer if still running
    this.halt();
    // Allow frame rendering
    this.isRunning = true;
    const runId = this.runId;
    // Set engine state to config
    this.engineState.roughGlass = this.scene.roughGlass;
    this.engineState.clearTexels = this.scene.clearTexels;
    this.engineState.environmentMap = this.scene.environmentMap;

    const bindGroupLayouts = this.createSharedBindGroupLayouts(device);
    const pipelines = this.createPipelines(device, bindGroupLayouts);
    // Render passes are given attachments to write into.
    const renderPassColorAttachment: GPURenderPassColorAttachment = { view: context.getCurrentTexture().createView(), clearValue: [0, 0, 0, 0], loadOp: "clear", storeOp: "store" };
    const renderPassDescriptor = { colorAttachments: [renderPassColorAttachment] };
    // Create uniform buffer for shader uniforms, calculate uniform buffer size
    const uniformFloatBuffer: GPUBuffer = device.createBuffer({ size: 9 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const uniformUintBuffer: GPUBuffer = device.createBuffer({ size: 4 * 4 * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const gpuManagers = this.createSharedGPUManagers(device, true);
    this.gpuManagers = { ...gpuManagers, uniformFloatBuffer, uniformUintBuffer };
    // Init canvas parameters and textures with resize
    this.resize(device);
    // this.#renderFrame();
    this.resizeHook = () => this.resize(device);
    window.addEventListener("resize", this.resizeHook);
    // Begin frame cycle
    this.scheduleFrame(runId, () => this.frameCycle(device, context, bindGroupLayouts, pipelines, renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer, gpuManagers, runId));
  }

  // Internal render engine Functions
  private frameCycle (
    device: GPUDevice, context: GPUCanvasContext,
    bindGroupLayouts: SharedBindGroupLayouts, pipelines: RasterizerPipelines,
    renderPassDescriptor: GPURenderPassDescriptor, uniformFloatBuffer: GPUBuffer, uniformUintBuffer: GPUBuffer,
    gpuManagers: SharedGPUBufferManagers, runId: number
  ) {
    if (!this.isRunning || runId !== this.runId) return;
    // Check if recompile is required
    if (this.engineState.temporal !== this.config.temporal || this.engineState.renderResolution !== this.config.renderResolution || this.engineState.roughGlass !== this.scene.roughGlass || this.engineState.clearTexels !== this.scene.clearTexels || this.engineState.environmentMap !== this.scene.environmentMap) {
      this.engineState.temporal = this.config.temporal;
      this.engineState.renderResolution = this.config.renderResolution;
      // Unbind GPUBuffers
      this.releaseGPUBuffers();

      console.log("RECOMPILE");
      // Update Textures
      this.scheduleFrame(runId, () => this.prepareEngine(device, context));
      return;
    }
    // Request browser to render frame with hardware acceleration
    this.scheduleFrame(runId, () => this.frameCycle(device, context, bindGroupLayouts, pipelines, renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer, gpuManagers, runId), true);
    
    this.swapAntialiasing(device);
    // Render new Image, work through queue
    this.renderFrame(
      device, context,
      bindGroupLayouts, pipelines,
      renderPassDescriptor, uniformFloatBuffer, uniformUintBuffer,
      gpuManagers
    );
    // Update frame counter
    this.updatePerformanceMetrics();
  }

  async renderFrame (
    device: GPUDevice, context: GPUCanvasContext,
    bindGroupLayouts: SharedBindGroupLayouts, pipelines: RasterizerPipelines,
    renderPassDescriptor: GPURenderPassDescriptor, uniformFloatBuffer: GPUBuffer, uniformUintBuffer: GPUBuffer,
    gpuBufferManagers: SharedGPUBufferManagers
  ) {
    // Immediately return if no canvas size dependent resources aren't available
    if (!this.canvasSizeDependentResources) return;
    // Calculate jitter for temporal antialiasing
    let jitter = { x: 0, y: 0 };
    if (this.antialiasingModule instanceof TAA) jitter = this.antialiasingModule.jitter();
    let canvasTarget = context.getCurrentTexture();
    // Assemble lists to fill bind groups
    let computeTargetView =
      !this.antialiasingModule ? this.canvasSizeDependentResources!.canvasIn!.createView({ dimension: "2d-array", arrayLayerCount: 1 }) :
      this.antialiasingModule.textureInView2dArray;

    if (!computeTargetView) throw new Error("Could not create compute target view.");

    if (this.antialiasingModule) this.antialiasingModule.createBindGroup(this.canvasSizeDependentResources!.canvasIn);

    // Update scene buffers on CPU and sync to GPU
    const totalTriangleCount: number = this.scene.updateBuffers();

    // Set render target for canvas
    const colorAttachments = renderPassDescriptor.colorAttachments;
    for (const attachment of colorAttachments) if (attachment) attachment.view = canvasTarget.createView();

    // Calculate camera offset and projection matrix
    const aspect: number = this.canvas.width / this.canvas.height;
    const viewMatrix: Matrix<3, 3> = this.camera.viewMatrix(aspect, jitter);

    let invViewMatrix = moore_penrose(viewMatrix);
    
    // if (!this.config.temporal) viewMatrix = viewMatrixJitter;
    const temporalCount = this.config.temporal ? this.frameCounter : 0;
    // Update uniform values on GPU
    if (uniformFloatBuffer) device.queue.writeBuffer(uniformFloatBuffer, 0, new Float32Array([
      // View matrix
      ...columns(viewMatrix),
      // View matrix inverse
      ...columns(invViewMatrix),
      // Camera
      this.camera.position.x, this.camera.position.y, this.camera.position.z, 0,
      // Ambient light
      this.scene.ambientLight.x, this.scene.ambientLight.y, this.scene.ambientLight.z, 0,
      // max temporal reproject
      this.config.maxReprojections,
      
      // Instance count
      // sceneNumbers.instanceCount,
      // Triangle count
      // sceneNumbers.triangleCount,
    ]));

    //let firstEnvMapSide: HTMLImageElement | undefined = this.scene.environmentMap.cubeSideImages[0];
    let envMapSize: Vector<2> = this.scene.environmentMap.imageSize;

    if (uniformUintBuffer) device.queue.writeBuffer(uniformUintBuffer, 0, new Uint32Array([
      // Render size
      this.canvas.width, this.canvas.height,
      // Temporal target
      temporalCount,
      // Temporal max
      TEMPORAL_MAX,
      // render for temporal or not
      (this.config.temporal ? 1 : 0),
      // amount of samples per ray
      this.config.samplesPerPixel,
      // max reflections of ray
      this.config.maxBounces,
      // Tonemapping operator
      (this.config.tonemapping ? 1 : 0),
      // Environment map size
      envMapSize.x, envMapSize.y,
      // Point light count
      this.scene.lightCount,
      // Environment map mip level count
      gpuBufferManagers.environmentMapGPUManager.mipLevelCount,
      // Frame
      this.frameCounter
    ]));

    const groups = this.createSharedBindGroups(device, bindGroupLayouts, this.canvasSizeDependentResources, gpuBufferManagers, [uniformFloatBuffer, uniformUintBuffer], computeTargetView, canvasTarget);

    const clusterDims: Vector<2> = new Vector(Math.ceil(this.canvas.width / 8), Math.ceil(this.canvas.height / 8));

    // Command encoders record commands for the GPU to execute.
    let commandEncoder = device.createCommandEncoder();

    this.encodeRaster(commandEncoder, renderPassDescriptor, this.canvasSizeDependentResources, pipelines, groups, totalTriangleCount);

    // Run compute shader
    encodeCompute(commandEncoder, pipelines.computePipeline, clusterDims, groups.computeRenderGroup, groups.computeTextureGroup, groups.computeGeometryGroup, groups.computeDynamicGroup);

    if (this.antialiasingModule) {
      this.antialiasingModule.renderFrame(commandEncoder);
    }

    encodeCompute(commandEncoder, pipelines.canvasPipeline, clusterDims, groups.canvasGroup, groups.postDynamicGroup);

    // Finish recording commands, which creates a command buffer.
    let commandBuffer = commandEncoder.finish();
    device.queue.submit([commandBuffer]);

  }
}
