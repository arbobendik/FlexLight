// The OBJ/MTL parser, on the CPU alone, after `bash ./build-script`: usemtl flushes preceding faces with the previous
// active material before switching, the active material persists across o/g boundaries per Wavefront OBJ, an unknown
// usemtl falls back to the default material without shifting prior faces, and Ns outside [0, 1000] clamps roughness.
const LOG = console.log, WARN = console.warn;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const F = await import(BUNDLE);
const MTL = [
  "newmtl Red", "Kd 1 0 0",
  "newmtl Blue", "Kd 0 0 1",
  "newmtl Green", "Kd 0 1 0",
  "newmtl Shiny", "Kd 0.5 0.5 0.5", "Ns 1500",
  "newmtl NegativeNs", "Kd 0.5 0.5 0.5", "Ns -50",
  "newmtl Mid", "Kd 0.5 0.5 0.5", "Ns 400",
].join("\n");
const tri = (k) => [
  `v ${k} 0 0`, `v ${k + 0.5} 0 0`, `v ${k} 1 0`,
  `f ${k * 3 + 1} ${k * 3 + 2} ${k * 3 + 3}`,
];
const OBJ = [
  "o First", "usemtl Red", ...tri(0),
  "usemtl Blue", ...tri(1),
  "usemtl Green", ...tri(2),
  "g PersistedGroup", ...tri(3),
  "o PersistedObj", ...tri(4),
  "usemtl Missing", ...tri(5),
  "usemtl Shiny", ...tri(6),
  "usemtl NegativeNs", ...tri(7),
  "usemtl Mid", ...tri(8),
].join("\n");
globalThis.fetch = async (url) => ({ text: async () => String(url).endsWith(".mtl") ? MTL : OBJ });
const loaded = [];
console.log = console.warn = () => {};
for await (const proto of F.Prototype.fromObj("scene.obj", "scene.mtl")) loaded.push(proto);
console.log = LOG;
console.warn = WARN;
const near = (a, b, tol = 1e-6) => Number.isFinite(a) && Math.abs(a - b) <= tol;
const EXPECTED = [
  ["Red", 0, [1, 0, 0], 0.5],
  ["Blue", 1, [0, 0, 1], 0.5],
  ["Green", 2, [0, 1, 0], 0.5],
  ["PersistedGroup", 3, [0, 1, 0], 0.5],
  ["PersistedObj", 4, [0, 1, 0], 0.5],
  ["Missing", 5, [1, 1, 1], 0.5],
  ["Shiny", 6, [0.5, 0.5, 0.5], 0],
  ["NegativeNs", 7, [0.5, 0.5, 0.5], 1],
  ["Mid", 8, [0.5, 0.5, 0.5], 0.6],
];
let bad = loaded.length !== EXPECTED.length ? 1 : 0;
console.log(`count: ${loaded.length} of ${EXPECTED.length}`);
for (let i = 0; i < Math.min(loaded.length, EXPECTED.length); i++) {
  const [name, x, rgb, rough] = EXPECTED[i], p = loaded[i], m = p.material;
  const ok = near(p.triangles[0], x) && rgb.every((c, k) => near(m.color[k], c)) && near(m.roughness, rough);
  console.log(`${name}: ${ok ? "ok" : "WRONG"} (x=${p.triangles[0]} color=[${m.color.join(",")}] roughness=${m.roughness})`);
  if (!ok) bad++;
}
// Concave CCW polygons whose vertex 1 is reflex: Newell normal must stay +Z and ear-clipping must triangulate interior.
const CONCAVE_OBJ = [
  "o Dart",
  "v 0 0 0", "v 0.5 0.5 0", "v 2 0 0", "v 1 2 0",
  "f 1 2 3 4",
  "o LShape",
  "v 1 0 0", "v 1 1 0", "v 2 1 0", "v 2 2 0", "v 0 2 0", "v 0 0 0",
  "f 5 6 7 8 9 10",
  "o TiltedDart",
  "v 0 0 0", "v 0 0.5 0.5", "v 0 0 2", "v 0 2 1",
  "f 11 12 13 14",
].join("\n");
globalThis.fetch = async (url) => ({ text: async () => String(url).endsWith(".mtl") ? MTL : CONCAVE_OBJ });
const concave = [];
console.log = console.warn = () => {};
for await (const proto of F.Prototype.fromObj("concave.obj", "scene.mtl")) concave.push(proto);
console.log = LOG;
console.warn = WARN;
const checkPoly = (proto, name, wantTris, wantArea, wantN) => {
  const t = proto.triangles, nTris = t.length / 24;
  let area = 0, signed = 0, normalsOk = true, windingOk = true;
  for (let i = 0; i < nTris; i++) {
    const o = i * 24;
    const e1 = [t[o + 3] - t[o], t[o + 4] - t[o + 1], t[o + 5] - t[o + 2]];
    const e2 = [t[o + 6] - t[o], t[o + 7] - t[o + 1], t[o + 8] - t[o + 2]];
    const c = [e1[1] * e2[2] - e1[2] * e2[1], e1[2] * e2[0] - e1[0] * e2[2], e1[0] * e2[1] - e1[1] * e2[0]];
    const a = 0.5 * Math.hypot(...c), d = 0.5 * (c[0] * wantN[0] + c[1] * wantN[1] + c[2] * wantN[2]);
    area += a; signed += d;
    if (d <= 0) windingOk = false;
    for (let k = 0; k < 3; k++) for (let j = 0; j < 3; j++) if (!near(t[o + 9 + k * 3 + j], wantN[j], 1e-4)) normalsOk = false;
  }
  const ok = nTris === wantTris && near(area, wantArea, 1e-4) && near(signed, wantArea, 1e-4) && normalsOk && windingOk;
  console.log(`${name}: ${ok ? "ok" : "WRONG"} (tris=${nTris}/${wantTris} area=${area.toFixed(4)}/${wantArea} signed=${signed.toFixed(4)} normalsOk=${normalsOk} windingOk=${windingOk})`);
  if (!ok) bad++;
};
checkPoly(concave[0], "Dart", 2, 1.5, [0, 0, 1]);
checkPoly(concave[1], "LShape", 4, 3.0, [0, 0, 1]);
checkPoly(concave[2], "TiltedDart", 2, 1.5, [-1, 0, 0]);
// Scientific notation (e+NN, E+NN, e-NN) and unary '+' in OBJ vertices/normals/UVs and MTL parameters.
const SCI_MTL = [
  "newmtl Sci",
  "Kd 5e-1\t+2.5e-1 1.0e+00",
  "Ke 2.0e+00 +0.0e+00 0",
  "Ns 5.0e+02",
  "d +1.0e+00",
  "Ni +1.5E+00",
].join("\n");
const SCI_OBJ = [
  "o SciTri",
  "usemtl Sci",
  "v +0.0e+00 0 0",
  "v\t1.5e+01\t0\t0",
  "v 0 +2.0E+00 0",
  "vt +2.5e-01 5.0e-01",
  "vn 0 0 +1.0e+00",
  "f 1/1/1 2/1/1 3/1/1",
].join("\n");
globalThis.fetch = async (url) => ({ text: async () => String(url).endsWith(".mtl") ? SCI_MTL : SCI_OBJ });
const SCI = [];
console.log = console.warn = () => {};
for await (const proto of F.Prototype.fromObj("sci.obj", "sci.mtl")) SCI.push(proto);
console.log = LOG;
console.warn = WARN;
const SCI_VERTS = [0, 0, 0, 15, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0.25, 0.5, 0.25, 0.5, 0.25, 0.5];
{
  const proto = SCI[0], mat = proto?.material;
  const vertsOk = SCI.length === 1 && proto.triangles.length === 24 && SCI_VERTS.every((v, i) => near(proto.triangles[i], v));
  const matOk = !!mat && [0.5, 0.25, 1].every((c, i) => near(mat.color[i], c)) && [2, 0, 0].every((c, i) => near(mat.emissive[i], c))
    && near(mat.roughness, 0.5) && near(mat.transmission, 0) && near(mat.ior, 1.5);
  console.log(`SciVerts: ${vertsOk ? "ok" : "WRONG"} (${proto ? proto.triangles.slice(0, 9).join(",") : "none"})`);
  console.log(`SciMtl: ${matOk ? "ok" : "WRONG"} (color=[${mat?.color.join(",")}] emissive=[${mat?.emissive.join(",")}] rough=${mat?.roughness} trans=${mat?.transmission} ior=${mat?.ior})`);
  if (!vertsOk) bad++;
  if (!matOk) bad++;
}
process.exit(bad ? 1 : 0);
