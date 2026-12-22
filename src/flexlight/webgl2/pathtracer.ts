"use strict";

import { RendererType } from "../common/renderer.js";
import { RendererWGL2 } from "./renderer-webgl2.js";
import { Scene } from "../common/scene/scene.js";
import { Camera } from "../common/scene/camera.js";
import { Config } from "../common/config.js";
// Ignore all shader imports, the bundler will handle them as intended.
// @ts-ignore
import FlexKernelsTypes from './shaders/flexkernels-restir/types.glsl';
// @ts-ignore
import FlexKernelsShader from './shaders/flexkernels-restir/pathtracer.glsl';
// @ts-ignore
import CommonShader from "./shaders/common.glsl";
// @ts-ignore
import MaterialShader from "./shaders/material.glsl";
// @ts-ignore
import SceneShader from "./shaders/pathtracer-scene.glsl";
// @ts-ignore
import PathtracerShader from "./shaders/pathtracer-fragment.glsl";

export class PathTracerWGL2 extends RendererWGL2 {
  readonly type: RendererType = "pathtracer";
  // FlexKernels' walk, its structs ahead of the material and the hooks of the scene taking them, its functions ahead of
  // the hooks taking those
  protected readonly shadingShader: string = CommonShader + FlexKernelsTypes + MaterialShader + SceneShader + FlexKernelsShader + PathtracerShader;
  protected readonly accumulate: boolean = true;

  // Create new PathTracer from canvas
  constructor (canvas: HTMLCanvasElement, scene: Scene, camera: Camera, config: Config) {
    super(scene, canvas, camera, config);
  }
}
