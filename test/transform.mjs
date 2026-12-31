// Transform.rotateDirection(), on the CPU alone, after `bash ./build-script`: GPU column 1 (transformArray[4..6],
// the transformed +Y axis) must match the normalized target direction across all 6 cardinal axes and all 8 octants.
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
const scene = new F.Scene();
const proto = await F.Prototype.fromTriangleArray({ triangles: [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], material: new F.Material(), label: "t" });
const inst = scene.instance(proto);
const DIRECTIONS = [
  [1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1],
  [1, 0, 1], [1, 0, -1], [-1, 0, 1], [-1, 0, -1],
  [1, 1, 1], [1, 1, -1], [-1, 1, 1], [-1, 1, -1],
  [1, -1, 1], [1, -1, -1], [-1, -1, 1], [-1, -1, -1],
];
const near = (a, b, tol = 1e-5) => Number.isFinite(a) && Math.abs(a - b) <= tol;
let bad = 0;
for (const d of DIRECTIONS) {
  const len = Math.hypot(...d), want = d.map((x) => x / len);
  inst.transform.rotateDirection(new F.Vector(...d));
  const got = Array.from(inst.transform.transformArray.slice(4, 7));
  const ok = want.every((v, i) => near(got[i], v));
  console.log(`dir (${d.join(",")}): ${ok ? "ok" : "WRONG"} got=[${got.map((x) => x.toFixed(4)).join(",")}] want=[${want.map((x) => x.toFixed(4)).join(",")}]`);
  if (!ok) bad++;
}
process.exit(bad ? 1 : 0);
