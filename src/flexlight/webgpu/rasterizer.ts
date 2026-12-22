"use strict";

import { RendererType } from "../common/renderer.js";
import { Engine, GeometryRendererWGPU, ShadingGroups } from "./geometry-renderer.js";
import { Vector } from "../common/lib/math.js";

// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import FlexKernelsShader from './shaders/flexkernels/pathtracer.wgsl';
// @ts-ignore
import SceneSource from './shaders/scene.wgsl';
// @ts-ignore
import RasterizerComputeSource from './shaders/rasterizer-compute.wgsl';
// WGSL has no includes, the shared kernels, the material and the scene precede the rasterizer's shader
const RASTERIZER_COMPUTE_SHADER = FlexKernelsShader + SceneSource + RasterizerComputeSource;

const TEMPORAL_MAX = 2 ** 23 - 1;

export class RasterizerWGPU extends GeometryRendererWGPU {
  readonly type: RendererType = "rasterizer";
  private engineState = { temporal: false, renderResolution: 0 };

  protected isOutdated(): boolean {
    return this.engineState.temporal !== this.config.temporal || this.engineState.renderResolution !== this.config.renderResolution;
  }

  protected updateEngineState(): void {
    this.engineState = { temporal: this.config.temporal, renderResolution: this.config.renderResolution };
  }

  protected createBindGroupLayouts(device: GPUDevice) { return this.createSharedBindGroupLayouts(device); }

  protected createPipelines(device: GPUDevice, layouts: Engine["layouts"]): Engine["pipelines"] {
    return { ...this.createSharedPipelines(device, layouts), computePipeline: this.createComputePipeline(device, RASTERIZER_COMPUTE_SHADER, "compute pipeline",
      layouts.computeRenderGroupLayout, layouts.computeTextureGroupLayout, layouts.computeGeometryGroupLayout, layouts.computeDynamicGroupLayout) };
  }

  protected createGPUManagers(device: GPUDevice) { return this.createSharedGPUManagers(device, true); }

  protected createShadingTarget(): GPUTextureView | undefined {
    return this.antialiasingModule ? this.antialiasingModule.textureInView2dArray : this.sizedResources!.canvasIn.createView({ dimension: "2d-array", arrayLayerCount: 1 });
  }

  protected writeUniforms({ device, uniformFloatBuffer, uniformUintBuffer, gpuManagers }: Engine, view: Array<number>, inverseView: Array<number>): void {
    const temporalCount = this.config.temporal ? this.frameCounter : 0;
    device.queue.writeBuffer(uniformFloatBuffer, 0, new Float32Array([
      // View matrix
      ...view,
      // View matrix inverse
      ...inverseView,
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

    device.queue.writeBuffer(uniformUintBuffer, 0, new Uint32Array([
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
      gpuManagers.environmentMapGPUManager.mipLevelCount,
      // Frame
      this.frameCounter
    ]));
  }

  protected shade({ pipelines }: Engine, encoder: GPUCommandEncoder, _target: GPUTextureView, { render, texture, geometry, dynamic }: ShadingGroups): void {
    this.runComputePipeline(encoder, pipelines.computePipeline!, render, texture, geometry, dynamic);
  }
}
