"use strict";
// @ts-ignore
import { createConfigUI } from "../../config-ui/config-ui.js";
// import { vector_difference, vector_length } from "../../flexlight/common/lib/math.js";
import { AlbedoTexture, EmissiveTexture, FlexLight, MetallicTexture, NormalTexture, PointLight, Prototype, RoughnessTexture, Vector, vector_difference, vector_length } from "../../flexlight/flexlight.js";

export const staticPath = './static/';
// Create new canvas
const canvas = document.createElement("canvas");
// Append it to body
document.body.appendChild(canvas);
// Create new engine object for canvas
const engine = new FlexLight(canvas);
engine.io = 'web';

const controlPanel = document.getElementById("controlPanel");
if (!controlPanel)
    throw new Error("Control panel not found");
const configUI = createConfigUI(engine);
controlPanel.appendChild(configUI);

let camera = engine.camera;
let scene = engine.scene;

const loadTexture = async (textureUrl: string, textureType: "normal" | "albedo" |  "emissive" | "roughness" | "metallic"): Promise<Texture> => {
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

const loadObj = async (model: string) => {
    console.log('loading ' + model);
    const objPath = staticPath + 'objects/' + model + '.obj';
    // const mtlPath = staticPath + 'objects/' + model + '.mtl';
    const prototype = await Prototype.fromObjStatic(objPath, undefined, true);
    console.log("Loaded prototype", prototype);
    return prototype;
};

// Set camera perspective and position.
[camera.position.x, camera.position.y, camera.position.z] = [0, 14, 20];
[camera.direction.x, camera.direction.y] = [-.4, .45];

let light1 = new PointLight(new Vector(50, 70, -50), new Vector(1, 1, 1), 5000, 5);

scene.addPointLight(light1);

scene.ambientLight = new Vector(0.025, 0.025, 0.025);

const plane = await loadObj('plane');
const dragon = await loadObj('dragon_lp_flipped');
const monke = await loadObj('monke_smooth');
const sphere = await loadObj('sphere');
const cube = await loadObj('cube');

let planeInstance = scene.instance(plane);
planeInstance.transform.move(0, -1, 0);
planeInstance.transform.scale(500);
planeInstance.material.roughness = 1.0;
planeInstance.material.metallic = 0;

let dragonInstance = scene.instance(dragon);
dragonInstance.transform.move(15, 0, -15);
dragonInstance.transform.scale(0.5);
// dragonInstance.transform.rotateAxis(new Vector(0, 1, 0), 0.2);
dragonInstance.material.absorption = new Vector(1.0, 0.1, 0.1);
dragonInstance.material.roughness = 0;
dragonInstance.material.metallic = 0;
dragonInstance.material.transmission = 1;
dragonInstance.material.ior = 1.5;

let monkeInstance = scene.instance(monke);
monkeInstance.transform.move(5, 1, -12);
monkeInstance.transform.scale(2);
monkeInstance.material.color = new Vector(1.0, 0.784, 0.392);
monkeInstance.material.roughness = 0.1;
monkeInstance.material.metallic = 1;

let sphereInstance = scene.instance(sphere);
sphereInstance.transform.move(15, 3.1, 0);
sphereInstance.transform.scale(4);
sphereInstance.material.roughness = 0;
sphereInstance.material.metallic = 0;
sphereInstance.material.transmission = 1;
sphereInstance.material.ior = 1.5;

let waterBlockInstance = scene.instance(cube);
waterBlockInstance.transform.move(5, 2.5, -2.5);
waterBlockInstance.transform.scale(2);
waterBlockInstance.material.absorption = new Vector(0.95, 0.98, 1.0);
waterBlockInstance.normal = await loadTexture(staticPath + 'textures/water_flat.jpg', 'normal');
waterBlockInstance.material.roughness = 0;
waterBlockInstance.material.metallic = 0;
waterBlockInstance.material.transmission = 1;
waterBlockInstance.material.ior = 1.33;

// Start render engine.
engine.renderer.render();

/*
let slider = document.createElement("input");
slider.type = "range";
slider.min = "0";
slider.max = "10";
slider.step = "0.01";
slider.value = "0";
slider.oninput = () => {
	let pos = sphereInstance.transform.position;
    sphereInstance.transform.position = new Vector(pos.x, Number(slider.value), pos.z);
};
slider.style.position = "absolute";
slider.style.top = "5rem";
slider.style.right = "1rem";
document.body.appendChild(slider);


let rotationAngle = 0;
setInterval(() => {
    // dragonTransform.rotate([0, 0, 1], 0.0025);
    ///let pos = dragonTransform.position;
    rotationAngle += 0.001;
    // dragonTransform.move(Math.sin(rotationAngle) * 20, 0, Math.cos(rotationAngle) * 20);
    // monkeTransform.move(Math.sin(rotationAngle) * 20, 1, Math.cos(rotationAngle) * 20);
    // dragonTransform.rotateSpherical(rotationAngle, 0);
    
    let diff = vector_difference(camera.position, monkeInstance.transform.position);
    let r = vector_length(diff);
    let theta = Math.sign(diff.z) * Math.acos(diff.x / Math.sqrt(diff.x * diff.x + diff.z * diff.z)) - Math.PI * 0.5;
    let psi = Math.acos(diff.y / r) - Math.PI * 0.5;
    monkeInstance.transform.rotateSpherical(theta, psi);
    
   
}, 1000 / 330);
*/

// Add FPS counter to top-right corner
const fpsCounter = document.createElement("div");
// Append it to body.
document.body.appendChild(fpsCounter);
// Update Counter periodically.
setInterval(() => {
    fpsCounter.textContent = String(Math.round(engine.renderer.fps)) + "\n" + String(scene.triangleCount);
}, 1000);