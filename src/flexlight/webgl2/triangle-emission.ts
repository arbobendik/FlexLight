"use strict";

import { Scene } from "../common/scene/scene";
import { POW32M1 } from "../common/lib/math";
import { bindTextures, TextureBinding } from "./program";

const INSTANCE_UINT_SIZE = 9;
// Triangles per row of the draw, as the path tracer counts them
const WIDTH = 2048;

// Mean emission per triangle over emissive textures, by the path tracer's shading program drawn over the triangles of
// each instance with an emissive texture, read back into the scene whose light BVH waits for it
export const computeTriangleEmission = (gl: WebGL2RenderingContext, program: WebGLProgram, scene: Scene, triangleCount: number, ...textures: Array<TextureBinding>): void => {
  const instances: Uint32Array = scene.instanceUintManager.bufferView, count = instances.length / INSTANCE_UINT_SIZE;
  const first = (i: number): number => i < count ? instances[i * INSTANCE_UINT_SIZE + 8]! : triangleCount;
  const emission = new Float32Array(triangleCount);
  const target = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, target);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA32F, WIDTH, Math.ceil(triangleCount / WIDTH), 0, gl.RGBA, gl.FLOAT, null);
  const framebuffer = gl.createFramebuffer();
  gl.bindFramebuffer(gl.FRAMEBUFFER, framebuffer);
  gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, target, 0);
  gl.useProgram(program);
  bindTextures(gl, program, ...textures);
  for (let i = 0; i < count; i++) if (instances[i * INSTANCE_UINT_SIZE + 5] !== POW32M1) {
    const triangles = first(i + 1) - first(i), rows = Math.ceil(triangles / WIDTH);
    const means = new Float32Array(4 * WIDTH * rows);
    gl.viewport(0, 0, WIDTH, rows);
    gl.uniform1ui(gl.getUniformLocation(program, "emitting_instance"), i + 1);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    gl.readPixels(0, 0, WIDTH, rows, gl.RGBA, gl.FLOAT, means);
    for (let t = 0; t < triangles; t++) emission[first(i) + t] = means[4 * t]!;
  }
  gl.uniform1ui(gl.getUniformLocation(program, "emitting_instance"), 0);
  gl.deleteFramebuffer(framebuffer);
  gl.deleteTexture(target);
  scene.triangleEmission = emission;
  scene.triangleEmissionKey = scene.emissiveTextureKey;
};
