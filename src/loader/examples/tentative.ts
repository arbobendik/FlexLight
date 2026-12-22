"use strict";


import { Vector, Camera, Scene } from "../../flexlight/flexlight.js";
import { createEngine, loadObj, showFps } from '../example.js';

const engine = createEngine();


let camera: Camera = engine.camera;
let scene: Scene = engine.scene;

// Set camera perspective and position.
[camera.position.x, camera.position.y, camera.position.z] = [-10, 10, 10];
[camera.direction.x, camera.direction.y] = [-2.38, 0.4];
/*
let light1 = new PointLight(new Vector(0, -2, 0), new Vector(1, 0, 0), 5000, 10);
let light2 = new PointLight(new Vector(0, -2, 50), new Vector(0, 0, 1), 5000, 10);
let light3 = new PointLight(new Vector(0, 20, 100), new Vector(1, 1, 1), 10000, 20);
let light4 = new PointLight(new Vector(0, 20, -70), new Vector(1, 1, 1), 10000, 20);

scene.addPointLight(light1);
scene.addPointLight(light2);
scene.addPointLight(light3);
scene.addPointLight(light4);
*/

scene.ambientLight = new Vector(0.1, 0.1, 0.1);

// Start render engine.
engine.renderer.render();


let tentative = await loadObj('local/tentative_blend');
let monkey = await loadObj('monke');

const tentativeInstance = scene.instance(tentative);
tentativeInstance.transform.position = new Vector(0, -32, 0);
tentativeInstance.transform.scale(30);
tentativeInstance.material.color = new Vector(0.7, 0.7, 0.7);
tentativeInstance.material.roughness = 1;
tentativeInstance.material.metallic = 0;

const monkeyInstanceRed = scene.instance(monkey);
monkeyInstanceRed.transform.position = new Vector(0, -2, 0);
monkeyInstanceRed.transform.scale(5);
monkeyInstanceRed.material.roughness = 1;
monkeyInstanceRed.material.metallic = 0;
monkeyInstanceRed.material.emissive = new Vector(100, 0, 0);

const monkeyInstanceBlue = scene.instance(monkey);
monkeyInstanceBlue.transform.position = new Vector(0, -2, -50);
monkeyInstanceBlue.transform.scale(5);
monkeyInstanceBlue.material.roughness = 1;
monkeyInstanceBlue.material.metallic = 0;
monkeyInstanceBlue.material.emissive = new Vector(0, 0, 100);


showFps(engine);
