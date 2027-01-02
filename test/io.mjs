// A key held while the pointer's lock ends, whose release the blurred canvas never hears, moves the camera no more, neither
// then nor after the next lock, on stand-ins for the browser after `bash ./build-script`.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
let frame;
Object.assign(globalThis, { document: {}, requestAnimationFrame: (next) => { frame = next; }, WebGL2RenderingContext: {} });
const { Camera, WebIO } = await import(BUNDLE);
const canvas = { width: 16, height: 16, blur() {}, requestPointerLock() {} }, camera = new Camera();
new WebIO(canvas, camera);
const lockChange = () => document.onpointerlockchange({ timeStamp: performance.now() });
// How far the camera gets in a fiftieth of a second
const moved = async () => {
  frame();
  const { x, y, z } = camera.position;
  await new Promise((resolve) => setTimeout(resolve, 20));
  frame();
  return Math.hypot(camera.position.x - x, camera.position.y - y, camera.position.z - z);
};
lockChange();
canvas.onkeydown({ code: "KeyW" });
const held = await moved();
lockChange();
const unlocked = await moved();
lockChange();
const relocked = await moved();
canvas.onkeydown({ code: "KeyW" });
const again = await moved();
canvas.onkeyup({ code: "KeyW" });
const released = await moved();
const right = held > 0 && unlocked === 0 && relocked === 0 && again > 0 && released === 0;
console.log(`moved ${held.toFixed(3)} with W held, ${unlocked.toFixed(3)} unlocked, ${relocked.toFixed(3)} locked again, ${again.toFixed(3)} with W held again, ${released.toFixed(3)} released${right ? "" : ", WRONG"}`);
process.exit(right ? 0 : 1);
