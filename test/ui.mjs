// UI.runSelector ray direction, on the CPU alone, after `bash ./build-script`: selector ray must match Camera.viewMatrix
// center look direction (-sin(yaw)*cos(pitch), -sin(pitch), -cos(yaw)*cos(pitch)) and pick objects in front of the camera.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
let tick = null;
globalThis.setInterval = (cb) => { tick = cb; return 1; };
const F = await import("../public/build/flexlight/flexlight.js");
console.log = LOG;

const triXY = (n) => [-2, -2, 0, 3, -2, 0, 0, 3, 0, ...n, ...n, ...n, 0, 0, 0, 0, 0, 0];
const triYZ = (n) => [0, -2, -2, 0, 3, -2, 0, 0, 3, ...n, ...n, ...n, 0, 0, 0, 0, 0, 0];

const scene = new F.Scene();
const make = async (label, tris, pos) => {
  const inst = scene.instance(await F.Prototype.fromTriangleArray({ triangles: tris, material: new F.Material(), label }));
  inst.transform.move(...pos);
  return inst;
};
const front = await make("front", triXY([0, 0, 1]), [0, 0, -5]);
const back = await make("back", triXY([0, 0, -1]), [0, 0, 5]);
const left = await make("left", triYZ([1, 0, 0]), [-5, 0, 0]);
const downFront = await make("downFront", triXY([0, 0, 1]), [0, -5, -5]);
const downBack = await make("downBack", triXY([0, 0, -1]), [0, -5, 5]);
scene.updateBuffers();

const camera = new F.Camera();
camera.position = new F.Vector(0, 0, 0);
const ui = new F.UI(scene, camera);
let bad = 0;
const check = (name, yaw, pitch, want) => {
  camera.direction = new F.Vector(yaw, pitch);
  tick();
  const got = ui.selected?.prototype.label ?? null;
  const ok = ui.selected === want;
  console.log(`${name}: ${ok ? "ok" : "WRONG"} (got=${got} want=${want?.prototype.label ?? null})`);
  if (!ok) bad++;
};

check("defaultForward(-Z)", 0, 0, front);
check("turnedBack(+Z)", Math.PI, 0, back);
check("turnedLeft(-X)", Math.PI / 2, 0, left);
check("pitchedDownFront", 0, Math.PI / 4, downFront);
check("pitchedDownBack", Math.PI, Math.PI / 4, downBack);
process.exit(bad ? 1 : 0);
