"use strict";

/*
@misc{ZeroDay,
   title = {Zero-Day, Open Research Content Archive (ORCA)},
   author = {Mike Winkelmann},
   year = {2019},
   month = {November},
   note = {\small \texttt{https://developer.nvidia.com/orca/beeple-zero-day}},
   url = {https://developer.nvidia.com/orca/beeple-zero-day}
}
*/


import { Instance, Vector, Camera, Scene } from "../../flexlight/flexlight.js";
import { createEngine, loadParts, showFps } from '../example.js';

const engine = createEngine();


let camera: Camera = engine.camera;
let scene: Scene = engine.scene;

// Set camera perspective and position.
[camera.position.x, camera.position.y, camera.position.z] = [-10, 10, 10];
[camera.direction.x, camera.direction.y] = [5 * Math.PI / 4, 0.4];


let mesh = loadParts('local/zero_day');

let meshInstances: Array<Instance> = [];
for await (let prototype of mesh) {
	const mesh_instance = scene.instance(prototype);
	// mesh_instance.transform.scale(0.01);
	mesh_instance.transform.position = new Vector(20, 0, 20);
	mesh_instance.material.roughness = 1.0;
	mesh_instance.material.metallic = 0.0;
	meshInstances.push(mesh_instance);
}

// Add ambient light
scene.ambientLight = new Vector(0.1, 0.1, 0.1);

// Start rendering
engine.renderer.render();

console.log("Kitchen instances:", meshInstances);

showFps(engine);
