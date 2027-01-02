"use strict";

import { Scene } from "../common/scene/scene.js";
import { Config } from "../common/config.js";
import { Camera } from "../common/scene/camera.js";
import { Prototype } from "../common/scene/prototype.js";
import { Texture } from "../common/scene/texture.js";
import { POW32M1 } from "./lib/math.js";

export type ApiType = "webgl2" | "webgpu";
export type RendererType = "rasterizer" | "pathtracer";

export abstract class Renderer {
    abstract readonly type: RendererType;
    abstract readonly api: ApiType;
    // Runtime properties of the renderer (private attributes)
    protected scene: Scene;
    protected canvas: HTMLCanvasElement;
    // Configurable runtime properties of the pathtracer (public attributes)
    camera: Camera;
    config: Config;
    // Frame counter modulo at 2^32 - 1
    protected _frameCounter: number = 0;
    get frameCounter () { return this._frameCounter; }
    // This renderer's copies of the scene's buffers on the graphics card, each with a destroy of its own
    protected gpuManagers: object = {};
    // The bits of what the previous frame's light depended on, but for the camera
    private drawnScene: Array<Uint32Array> = [];
    // Performance metrics
    protected lastTimeStamp: number = performance.now();

    private _fps: number = 0;
    get fps () { return this._fps; }

    private _frameTimeHistory: number[] = [];
    get frameTimeHistory () { return this._frameTimeHistory; }

    fpsLimit: number = Infinity;
    // Set by FlexLight to put a new renderer in this one's place, called when a WebGPU device was lost
    onDeviceLost: () => void = () => {};
    // Monotonic generation token and pending loop handles, cleared on halt()
    protected runId: number = 0;
    private frameRequest: number | undefined;
    private frameTimer: ReturnType<typeof setTimeout> | undefined;
    // Size on the page the canvas was last given its pixels for
    private fittedWidth: number = 0;
    private fittedHeight: number = 0;
    // Whether the canvas has fewer pixels than the settings ask for, said once each time it comes to that
    private isLowered: boolean = false;

    constructor(scene: Scene, canvas: HTMLCanvasElement, camera: Camera, config: Config) {
        this.scene = scene;
        this.canvas = canvas;
        this.camera = camera;
        this.config = config;
    }

    abstract render(): void;
    abstract halt(): boolean;
    // A canvas with the picture last shown, to be read in the same task. The browser keeps that of a WebGPU canvas itself
    picture(): HTMLCanvasElement { return this.canvas; }

    // Whether the canvas takes room on the page, as in a closed tab or dialog it doesn't
    protected isLaidOut(): boolean { return this.canvas.clientWidth > 0 && this.canvas.clientHeight > 0; }

    // Asked in every frame, as the page's layout changes without its window and tells nobody
    protected isFitted(): boolean { return this.canvas.clientWidth === this.fittedWidth && this.canvas.clientHeight === this.fittedHeight; }

    // Give the canvas the pixels for its size on the page, at a lower render resolution where they would be more than the most given
    protected fitCanvas(maxPixels: number = Infinity): [number, number] {
        const { clientWidth, clientHeight } = this.canvas, { renderResolution } = this.config;
        // At least one each way, as a thin canvas at a low render resolution would round to none
        const sized = (resolution: number, round: (side: number) => number): [number, number] => [Math.max(1, round(clientWidth * resolution)), Math.max(1, round(clientHeight * resolution))];
        let [width, height] = sized(renderResolution, Math.round);
        const isLowered = width * height > maxPixels;
        if (isLowered) {
            const lowered = Math.sqrt(maxPixels / (clientWidth * clientHeight));
            [width, height] = sized(lowered, Math.floor);
            if (!this.isLowered) console.warn(`The graphics card has no buffers for more than ${Math.floor(maxPixels)} pixels, the canvas is drawn at render resolution ${lowered.toFixed(2)} instead of ${renderResolution}`);
        }
        this.isLowered = isLowered;
        this.canvas.width = width;
        this.canvas.height = height;
        // Read anew, as a canvas that no style sizes is as large as its pixels, and would grow by the render resolution in each frame
        this.fittedWidth = this.canvas.clientWidth;
        this.fittedHeight = this.canvas.clientHeight;
        return [width, height];
    }

    protected cancelFrame(): void {
        this.runId++;
        if (this.frameRequest !== undefined) {
            if (typeof cancelAnimationFrame === "function") cancelAnimationFrame(this.frameRequest);
            this.frameRequest = undefined;
        }
        if (this.frameTimer !== undefined) {
            clearTimeout(this.frameTimer);
            this.frameTimer = undefined;
        }
    }

    protected scheduleFrame(runId: number, callback: () => void, delayed: boolean = false): void {
        // Counted from here, where a frame starts, as part of its time passes until the browser's next one
        const due = performance.now() + 1000 / this.fpsLimit;
        this.frameRequest = requestAnimationFrame(() => {
            this.frameRequest = undefined;
            if (this.runId !== runId) return;
            if (!delayed) { callback(); return; }
            this.frameTimer = setTimeout(() => {
                this.frameTimer = undefined;
                if (this.runId === runId) callback();
            }, Math.max(0, due - performance.now()));
        });
    }

    protected releaseGPUBuffers(): void {
        for (const manager of Object.values(this.gpuManagers)) manager.destroy();
        this.gpuManagers = {};
        const { instanceUintManager, instanceTransformManager, instanceMaterialManager, instanceBVHManager, instanceBoundingVertexManager, lightManager } = this.scene;
        for (const manager of [
            Prototype.triangleManager, Prototype.BVHManager, Prototype.boundingVertexManager, Texture.textureInstanceBufferManager, Texture.textureDataBufferManager,
            instanceUintManager, instanceTransformManager, instanceMaterialManager, instanceBVHManager, instanceBoundingVertexManager, lightManager
        ]) manager.releaseGPUBuffer();
    }

    // Whether objects, materials, textures, lights or bounces changed since the last call. The scene's buffers are uploaded in
    // every frame, so their content tells. Not of a new environment map, which the renderers load anew themselves
    protected sceneChanged(): boolean {
        const { instanceUintManager, instanceTransformManager, instanceMaterialManager, lightManager, ambientLight } = this.scene;
        const scene = [instanceUintManager, instanceTransformManager, instanceMaterialManager, lightManager].map(({ buffer, length }) => new Uint32Array(buffer, 0, length));
        scene.push(new Uint32Array(new Float32Array([
            ...ambientLight, this.config.maxBounces, Prototype.triangleManager.allocations, Texture.textureInstanceBufferManager.allocations
        ]).buffer));
        const changed = scene.some((part, i) => {
            const drawn = this.drawnScene[i];
            if (part.length !== drawn?.length) return true;
            // A loop, ten times as fast as an array method with a call for each number
            for (let k = 0; k < part.length; k++) if (part[k] !== drawn[k]) return true;
            return false;
        });
        if (changed) this.drawnScene = scene.map(part => part.slice());
        return changed;
    }

    protected updatePerformanceMetrics(): void {
        // Update frame counter
        this._frameCounter = (this._frameCounter + 1) % POW32M1;
        // Calculate delta time
        const currentTime: number = performance.now();
        const deltaTime: number = currentTime - this.lastTimeStamp;
        this.lastTimeStamp = currentTime;
        // Update frame rate
        this._frameTimeHistory.push(deltaTime);
        // Limit history to 100 frames
        if (this._frameTimeHistory.length > 100) this._frameTimeHistory.shift();
        // Calculate frame rate
        const averageFrameTimeMs = this._frameTimeHistory.reduce((a, b) => a + b, 0) / this._frameTimeHistory.length;
        this._fps = 1000 / averageFrameTimeMs;
    }
}
