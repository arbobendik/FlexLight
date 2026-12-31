// The OBJ/MTL parser, on the CPU alone, after `bash ./build-script`: usemtl flushes preceding faces with the previous
// active material before switching, the active material persists across o/g boundaries per Wavefront OBJ, an unknown
// usemtl falls back to the default material without shifting prior faces, and Ns outside [0, 1000] clamps roughness.
const LOG = console.log, WARN = console.warn;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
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
process.exit(bad ? 1 : 0);
