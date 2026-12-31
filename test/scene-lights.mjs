// Scene.pointLightCount Set-membership invariant, on the CPU alone, after `bash ./build-script`: duplicate
// addPointLight and unmatched removePointLight must keep pointLightCount and lightCount equal to the live lights.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
console.log = LOG;

const makeLight = (x) => new F.PointLight(new F.Vector(x, 0, 0), new F.Vector(1, 1, 1), 1, 0.1);
const scene = new F.Scene();
const lightA = makeLight(1), lightB = makeLight(2);
let bad = 0;
const check = (name, want) => {
  scene.updateBuffers();
  const slots = scene.lightManager.bufferView.length / 12;
  const u32 = new Uint32Array([scene.lightCount])[0];
  const ok = scene.pointLightCount === want && scene.lightCount === want && slots === want + 1 && u32 === want;
  console.log(`${name}: ${ok ? "ok" : "WRONG"} (pointLightCount=${scene.pointLightCount} lightCount=${scene.lightCount} u32=${u32} slots=${slots} want=${want})`);
  if (!ok) bad++;
};

check("empty", 0);
scene.addPointLight(lightA);
check("addA", 1);
scene.addPointLight(lightA);
check("duplicateAddA", 1);
scene.removePointLight(lightB);
check("unmatchedRemoveB", 1);
scene.removePointLight(lightA);
check("removeA", 0);
scene.removePointLight(lightA);
check("doubleRemoveA", 0);

const emptyScene = new F.Scene();
emptyScene.removePointLight(lightB);
emptyScene.updateBuffers();
const u32Empty = new Uint32Array([emptyScene.lightCount])[0];
const okEmpty = emptyScene.pointLightCount === 0 && emptyScene.lightCount === 0 && u32Empty === 0;
console.log(`emptyRemove: ${okEmpty ? "ok" : "WRONG"} (pointLightCount=${emptyScene.pointLightCount} lightCount=${emptyScene.lightCount} u32=${u32Empty})`);
if (!okEmpty) bad++;

const liveScene = new F.Scene();
liveScene.addPointLight(lightA);
liveScene.removePointLight(lightB);
liveScene.updateBuffers();
const okLive = liveScene.pointLightCount === 1 && liveScene.lightCount === 1 && liveScene.lightManager.bufferView.length / 12 === 2;
console.log(`unmatchedRemoveLive: ${okLive ? "ok" : "WRONG"} (pointLightCount=${liveScene.pointLightCount} lightCount=${liveScene.lightCount} slots=${liveScene.lightManager.bufferView.length / 12} want=1)`);
if (!okLive) bad++;
process.exit(bad ? 1 : 0);
