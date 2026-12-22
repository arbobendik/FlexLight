"use strict";

import { AlbedoTexture, EmissiveTexture, FlexLight, MetallicTexture, NormalTexture, Prototype, RoughnessTexture, Texture } from '../flexlight/flexlight.js';
import { createConfigUI } from '../config-ui/config-ui.js';

export const staticPath = './static/';

// An engine on a canvas of its own, with its settings in the page's control panel
export const createEngine = (): FlexLight => {
	// Create new canvas
	const canvas = document.createElement("canvas");
	// Append it to body
	document.body.appendChild(canvas);
	// Create new engine object for canvas
	const engine = new FlexLight(canvas);
	engine.io = 'web';

	const controlPanel = document.getElementById("controlPanel");
	if (!controlPanel) throw new Error("Control panel not found");

	const configUI = createConfigUI(engine);
	controlPanel.appendChild(configUI);
	return engine;
}

// Load texture function
export const loadTexture = async (textureUrl: string, textureType: "normal" | "albedo" |  "emissive" | "roughness" | "metallic"): Promise<Texture> => {
	let promise = new Promise<HTMLImageElement>((resolve) => {
		let img = new Image();
		img.onload = () => resolve(img);
		img.src = textureUrl;
	});

	let img = await promise;
	switch (textureType) {
		case "normal":
			return new NormalTexture(img);
		case "albedo":
			return new AlbedoTexture(img);
		case "emissive":
			return new EmissiveTexture(img);
		case "roughness":
			return new RoughnessTexture(img);
		case "metallic":
			return new MetallicTexture(img);
	}
}

export const loadObj = async (model: string, vDown: boolean = false): Promise<Prototype> => {
	console.log('loading ' + model);
	const objPath = staticPath + 'objects/' + model + '.obj';
	// const mtlPath = staticPath + 'objects/' + model + '.mtl';
	const prototype = await Prototype.fromObjStatic(objPath, undefined, vDown);
	console.log("Loaded prototype", prototype);
	return prototype;
}

// The parts of a model, each with its material of the .mtl file
export const loadParts = async function* (model: string): AsyncGenerator<Prototype> {
	console.log('Loading ' + model);
	const objPath = staticPath + 'objects/' + model + '.obj';
	const mtlPath = staticPath + 'objects/' + model + '.mtl';
	let prototypeGenerator = Prototype.fromObj(objPath, mtlPath);
	// yield prototypeGenerator;
	for await (let prototype of prototypeGenerator) yield prototype;
}

export const showFps = (engine: FlexLight): void => {
	// Add FPS counter to top-right corner
	const fpsCounter = document.createElement("div");
	// Append it to body.
	document.body.appendChild(fpsCounter);
	// Update Counter periodically.
	setInterval(() => {
		fpsCounter.textContent = String(Math.round(engine.renderer.fps)) + "\n" + String(engine.scene.triangleCount);
	}, 1000);
}
