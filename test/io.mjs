// A key held while the pointer's lock ends, whose release the blurred canvas never hears, moves the camera no more, neither
// then nor after the next lock, on stand-ins for the browser after `bash ./build-script`. Nor does one pressed while the lock
// was refused, after which a click asks for it again, nor one held as the page puts another canvas in this one's place. A
// canvas in a shadow root, where the page names only the host as locked or focused, drives it alike. The mouse turns the camera
// as far at any render resolution, and not at all while the canvas is hidden.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
let frame;
Object.assign(globalThis, { document: {}, requestAnimationFrame: (next) => { frame = next; }, WebGL2RenderingContext: {} });
const { Camera, WebIO } = await import(BUNDLE);
let asked = 0;
// The element locked or focused, as its root has it, and as the page does, which names a shadow root's host instead
const set = (root, name, target) => { root[name] = target; document[name] = target && (root.host ?? target); };
const makeCanvas = (root = document) => ({ width: 16, height: 16, clientWidth: 16, clientHeight: 8, getRootNode: () => root, blur() { set(root, "activeElement", null); }, requestPointerLock() { asked++; } });
const canvas = makeCanvas(), camera = new Camera();
new WebIO(canvas, camera);
// The pointer locked to the canvas, or let go of by the one it was locked to
const lockChange = (target = canvas) => { set(target.getRootNode(), "pointerLockElement", document.pointerLockElement ? null : target); document.onpointerlockchange({ timeStamp: performance.now() }); };
// As the browser does it, the focus coming after the pointer's press and only where it wasn't yet
const click = (target) => { asked = 0; target.onpointerdown?.(); if (target.getRootNode().activeElement !== target) set(target.getRootNode(), "activeElement", target), target.onfocus(); return asked; };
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
lockChange();
// Each click asks once, until the lock is there
const clicks = [click(canvas), click(canvas), click(canvas)];
canvas.onkeydown({ code: "KeyW" });
lockChange();
clicks.push(click(canvas));
const refused = await moved();
const clicked = String(clicks) === "1,1,1,0" && refused === 0;
console.log(`asked for the lock ${clicks} times by three refused clicks and one while locked, moved ${refused.toFixed(3)} with W pressed before the lock${clicked ? "" : ", WRONG"}`);
// Another canvas in place of this one, whose lock the browser ends
canvas.onkeydown({ code: "KeyW" });
const frames = [frame], other = makeCanvas();
new WebIO(other, camera);
frames.push(frame);
lockChange();
const z = camera.position.z;
await new Promise((resolve) => setTimeout(resolve, 20));
frames.forEach((next) => next());
const replaced = Math.abs(camera.position.z - z);
lockChange(other);
other.onkeydown({ code: "KeyW" });
const taken = await moved(), swapped = replaced === 0 && taken > 0;
console.log(`moved ${replaced.toFixed(3)} with W held as the canvas was replaced, ${taken.toFixed(3)} by the new one${swapped ? "" : ", WRONG"}`);
lockChange(other);
// A canvas in a shadow root
const shaded = makeCanvas({ host: {} });
new WebIO(shaded, camera);
const asks = [click(shaded), click(shaded)];
lockChange(shaded);
asks.push(click(shaded));
shaded.onkeydown({ code: "KeyW" });
const driven = await moved(), { x } = camera.direction;
shaded.onmousemove({ movementX: 4, movementY: 0 });
const turned = Math.abs(camera.direction.x - x), shadowed = String(asks) === "1,1,0" && driven > 0 && turned > 0;
console.log(`in a shadow root asked for the lock ${asks} times, moved ${driven.toFixed(3)} with W held, turned ${turned.toFixed(3)} by the mouse${shadowed ? "" : ", WRONG"}`);
// The same movement with a tenth, all and twice the pixels of the page
const turns = [0.1, 1, 2].map((resolution) => {
  Object.assign(shaded, { width: shaded.clientWidth * resolution, height: shaded.clientHeight * resolution });
  const { x, y } = camera.direction;
  shaded.onmousemove({ movementX: 1, movementY: 1 });
  return [x - camera.direction.x, camera.direction.y - y].map((angle) => angle.toFixed(3)).join(" and ");
});
const steady = turns.every((turn) => turn === "0.250 and 0.250");
console.log(`turned ${turns.join(", ")} by the same movement at render resolution 0.1, 1 and 2${steady ? "" : ", WRONG"}`);
// Hidden while locked, and shown again
const { x: kept } = camera.direction, angles = [0, 16].map((clientWidth) => {
  Object.assign(shaded, { clientWidth, clientHeight: clientWidth / 2 });
  shaded.onmousemove({ movementX: 1, movementY: 1 });
  return (kept - camera.direction.x).toFixed(3);
});
const hidden = String(angles) === "0.000,0.250";
console.log(`turned ${angles.join(" hidden, ")} shown again${hidden ? "" : ", WRONG"}`);
process.exit(right && clicked && swapped && shadowed && steady && hidden ? 0 : 1);
