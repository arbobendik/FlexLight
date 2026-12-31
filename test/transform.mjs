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
// Non-uniform scale must apply in local space before rotation under the GPU transposed upload convention (M_gpu = R^T * S).
const applyGpu = (arr, off, v) => [
  arr[off] * v[0] + arr[off + 4] * v[1] + arr[off + 8] * v[2],
  arr[off + 1] * v[0] + arr[off + 5] * v[1] + arr[off + 9] * v[2],
  arr[off + 2] * v[0] + arr[off + 6] * v[1] + arr[off + 10] * v[2],
];
const sInst = scene.instance(proto);
sInst.transform.rotateAxis(new F.Vector(0, 0, 1), Math.PI / 2);
const rCol0 = Array.from(sInst.transform.transformArray.slice(0, 3));
const rCol1 = Array.from(sInst.transform.transformArray.slice(4, 7));
const rCol2 = Array.from(sInst.transform.transformArray.slice(8, 11));
sInst.transform.scale(new F.Vector(4, 1, 2));
const tArr = sInst.transform.transformArray;
const gotX = applyGpu(tArr, 0, [1, 0, 0]), wantX = rCol0.map((c) => c * 4);
const gotY = applyGpu(tArr, 0, [0, 1, 0]), wantY = rCol1.map((c) => c * 1);
const gotZ = applyGpu(tArr, 0, [0, 0, 1]), wantZ = rCol2.map((c) => c * 2);
const invRoundTrip = applyGpu(tArr, 16, applyGpu(tArr, 0, [1, 2, 3]));
const scaleOk = wantX.every((v, i) => near(gotX[i], v)) && wantY.every((v, i) => near(gotY[i], v)) && wantZ.every((v, i) => near(gotZ[i], v))
  && [1, 2, 3].every((v, i) => near(invRoundTrip[i], v, 1e-4));
console.log(`scaleBeforeRotate(90Z, 4,1,2): ${scaleOk ? "ok" : "WRONG"} gotX=[${gotX.map((x) => x.toFixed(3)).join(",")}] wantX=[${wantX.map((x) => x.toFixed(3)).join(",")}] gotY=[${gotY.map((x) => x.toFixed(3)).join(",")}] wantY=[${wantY.map((x) => x.toFixed(3)).join(",")}]`);
if (!scaleOk) bad++;
// Combined non-uniform scale + arbitrary oblique axis rotation: lengths of transformed local basis vectors equal (sx, sy, sz)
sInst.transform.rotateAxis(F.normalize(new F.Vector(1, 2, 3)), 1.1);
sInst.transform.scale(new F.Vector(5, 0.5, 3));
const lens = [[1, 0, 0], [0, 1, 0], [0, 0, 1]].map((e) => Math.hypot(...applyGpu(sInst.transform.transformArray, 0, e)));
const wantLens = [5, 0.5, 3];
const lenOk = wantLens.every((v, i) => near(lens[i], v, 1e-4));
console.log(`obliqueBasisLengths: ${lenOk ? "ok" : "WRONG"} got=[${lens.map((x) => x.toFixed(4)).join(",")}] want=[${wantLens.join(",")}]`);
if (!lenOk) bad++;
process.exit(bad ? 1 : 0);
