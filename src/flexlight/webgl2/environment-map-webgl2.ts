"use strict";

import { Scene } from "../common/scene/scene";
import { EnvironmentMap, environmentTexels, luminanceCDF } from "../common/scene/environment-map";

export class EnvironmentMapWebGL2 {
    private _texture: WebGLTexture;
    get gpuResource() { return this._texture; }
    // Luminance distribution for next event estimation toward the environment map
    readonly cdf: WebGLTexture;

    private _mipLevelCount: number;
    get mipLevelCount() { return this._mipLevelCount; }
    // Environment map the texture was created from
    readonly source: EnvironmentMap;
    private gl: WebGL2RenderingContext;

    constructor(gl: WebGL2RenderingContext, scene: Scene) {
        this.gl = gl;
        const source = scene.environmentMap;
        this.source = source;
        const width = source.imageSize.x;
        const height = source.imageSize.y;
        // Expand RGB to RGBA, as only RGBA16F is color renderable for mipmap generation
        const rgba = environmentTexels(source);
        // Mip levels below base level, matching the WebGPU implementation
        this._mipLevelCount = Math.floor(Math.log2(Math.max(width, height)));

        this._texture = gl.createTexture();
        gl.bindTexture(gl.TEXTURE_2D, this._texture);
        // WebGL2 expects half floats as their Uint16Array bit pattern
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, width, height, 0, gl.RGBA, gl.HALF_FLOAT, new Uint16Array(rgba.buffer));
        gl.generateMipmap(gl.TEXTURE_2D);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);

        const cdf = luminanceCDF(source);
        this.cdf = gl.createTexture();
        gl.bindTexture(gl.TEXTURE_2D, this.cdf);
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RG32F, cdf.width, cdf.height, 0, gl.RG, gl.FLOAT, cdf.data);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    }

    destroy = () => {
        this.gl.deleteTexture(this._texture);
        this.gl.deleteTexture(this.cdf);
    }
}
