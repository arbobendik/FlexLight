// Static glTF 2.0 scene selection, node hierarchy, TRS/matrix transforms, inverse-transpose normals, and negative-det winding.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.location = { href: "http://test/" };
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
const S2 = Math.SQRT1_2;
const POS = new Float32Array([
  0, 0, 0, 1, 0, 0, 0, 1, 0,
  0, 0, 0, 1, 1, 0, 0, 0, 1,
]);
const NRM = new Float32Array([
  0, 0, 1, 0, 0, 1, 0, 0, 1,
  -S2, S2, 0, -S2, S2, 0, -S2, S2, 0,
]);
const UV = new Float32Array([0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1]);
const BUF = new ArrayBuffer(POS.byteLength + NRM.byteLength + UV.byteLength);
new Float32Array(BUF, 0, POS.length).set(POS);
new Float32Array(BUF, POS.byteLength, NRM.length).set(NRM);
new Float32Array(BUF, POS.byteLength + NRM.byteLength, UV.length).set(UV);
const GLTF = {
  scene: 1,
  scenes: [{ nodes: [7] }, { nodes: [0, 3, 4, 5, 6] }],
  nodes: [
    { name: "parent", translation: [10, 20, 30], children: [1] },
    { name: "child", scale: [2, 2, 2], mesh: 0 },
    { name: "rotChild", rotation: [0, 0, S2, S2], mesh: 0 },
    { name: "matParent", matrix: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 2, 3, 1], children: [2] },
    { name: "nonUniform", scale: [2, 1, 1], mesh: 1 },
    { name: "mirrored", scale: [-1, 1, 1], mesh: 0 },
    { name: "mirroredNoNormal", scale: [-1, 1, 1], mesh: 2 },
    { name: "unusedScene", mesh: 0 },
  ],
  meshes: [
    { primitives: [{ attributes: { POSITION: 0, NORMAL: 2, TEXCOORD_0: 4 } }] },
    { primitives: [{ attributes: { POSITION: 1, NORMAL: 3, TEXCOORD_0: 4 } }] },
    { primitives: [{ attributes: { POSITION: 0 } }] },
  ],
  accessors: [
    { bufferView: 0, byteOffset: 0, componentType: 5126, count: 3, type: "VEC3" },
    { bufferView: 0, byteOffset: 36, componentType: 5126, count: 3, type: "VEC3" },
    { bufferView: 1, byteOffset: 0, componentType: 5126, count: 3, type: "VEC3" },
    { bufferView: 1, byteOffset: 36, componentType: 5126, count: 3, type: "VEC3" },
    { bufferView: 2, byteOffset: 0, componentType: 5126, count: 3, type: "VEC2" },
  ],
  bufferViews: [
    { buffer: 0, byteOffset: 0, byteLength: POS.byteLength },
    { buffer: 0, byteOffset: POS.byteLength, byteLength: NRM.byteLength },
    { buffer: 0, byteOffset: POS.byteLength + NRM.byteLength, byteLength: UV.byteLength },
  ],
  buffers: [{ uri: "mesh.bin", byteLength: BUF.byteLength }],
};
globalThis.fetch = async (url) => String(url).endsWith(".gltf")
  ? { json: async () => GLTF } : { arrayBuffer: async () => BUF };
const loaded = new Map();
console.log = () => {};
for await (const proto of F.Prototype.fromGltf("scene.gltf")) loaded.set(proto.label, proto);
console.log = LOG;
const near = (a, b, tol = 1e-5) => Number.isFinite(a) && Math.abs(a - b) <= tol;
const vecNear = (a, b, tol = 1e-5) => b.every((v, i) => near(a[i], v, tol));
let bad = 0;
const check = (name, ok, detail) => { console.log(`${name}: ${ok ? "ok" : "WRONG"} (${detail})`); if (!ok) bad++; };
check("sceneSelection", loaded.size === 5 && !loaded.has("unusedScene"), `count=${loaded.size} unused=${loaded.has("unusedScene")}`);
const t0 = loaded.get("child").triangles;
check("parentChildTRS", vecNear(t0.slice(0, 9), [10, 20, 30, 12, 20, 30, 10, 22, 30]), `pos=[${t0.slice(0, 9).join(",")}]`);
const t1 = loaded.get("rotChild").triangles;
check("matrixAndQuat", vecNear(t1.slice(0, 9), [1, 2, 3, 1, 3, 3, 0, 2, 3]), `pos=[${t1.slice(0, 9).join(",")}]`);
const t2 = loaded.get("nonUniform").triangles, inv5 = 1 / Math.sqrt(5);
const dot = (t2[3] - t2[0]) * t2[9] + (t2[4] - t2[1]) * t2[10] + (t2[5] - t2[2]) * t2[11];
check("invTransposeNormal", vecNear(t2.slice(9, 12), [-inv5, 2 * inv5, 0], 2e-3) && near(dot, 0, 2e-3),
  `n=[${t2.slice(9, 12).map((x) => x.toFixed(4)).join(",")}] dot=${dot.toExponential(2)}`);
const t3 = loaded.get("mirrored").triangles;
const nz3 = (t3[3] - t3[0]) * (t3[7] - t3[1]) - (t3[4] - t3[1]) * (t3[6] - t3[0]);
check("negDetWinding", vecNear(t3.slice(0, 9), [0, 0, 0, 0, 1, 0, -1, 0, 0]) && vecNear(t3.slice(9, 12), [0, 0, 1])
  && nz3 > 0 && vecNear(t3.slice(18, 24), [0, 0, 0, 1, 1, 0]),
  `pos=[${t3.slice(0, 9).join(",")}] n=[${t3.slice(9, 12).join(",")}] crossZ=${nz3} uv=[${t3.slice(18, 24).join(",")}]`);
const t4 = loaded.get("mirroredNoNormal").triangles;
check("negDetFlatNormal", vecNear(t4.slice(0, 9), [0, 0, 0, 0, 1, 0, -1, 0, 0]) && vecNear(t4.slice(9, 12), [0, 0, 1]),
  `pos=[${t4.slice(0, 9).join(",")}] n=[${t4.slice(9, 12).join(",")}]`);
process.exit(bad ? 1 : 0);
