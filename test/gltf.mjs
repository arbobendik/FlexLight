// The glTF parser, on the CPU alone, after `bash ./build-script`: metallicFactor is read, omitted metallicFactor and
// roughnessFactor (and a primitive without a material) default to 1 as glTF 2.0 has it, explicit zeroes stay zero, and
// KHR_materials_anisotropy keeps a roughness-0 brushed surface above zero without clamping FlexKernels' aspect domain.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.location = { href: "http://test/" };
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
const POSITIONS = new Float32Array([0, 0, 0, 1, 0, 0, 0, 1, 0]).buffer;
const CASES = [
  ["metal", { pbrMetallicRoughness: { metallicFactor: 1, roughnessFactor: 0.3 } }],
  ["partial", { pbrMetallicRoughness: { metallicFactor: 0.4, roughnessFactor: 0.2 } }],
  ["dielectric", { pbrMetallicRoughness: { metallicFactor: 0, roughnessFactor: 0 } }],
  ["emptyPbr", { pbrMetallicRoughness: {} }],
  ["noPbr", {}],
  ["anisoZero", { pbrMetallicRoughness: { metallicFactor: 1, roughnessFactor: 0 }, extensions: { KHR_materials_anisotropy: { anisotropyStrength: 0.8, anisotropyRotation: Math.PI / 2 } } }],
  ["anisoLow", { pbrMetallicRoughness: { metallicFactor: 1, roughnessFactor: 0.1 }, extensions: { KHR_materials_anisotropy: { anisotropyStrength: 1 } } }],
  ["anisoFull", { pbrMetallicRoughness: { metallicFactor: 1, roughnessFactor: 1 }, extensions: { KHR_materials_anisotropy: { anisotropyStrength: 0.8 } } }],
  ["noMaterial", undefined],
];
const GLTF = {
  scenes: [{ nodes: CASES.map((_, i) => i) }],
  nodes: CASES.map(([name], i) => ({ mesh: i, name })),
  meshes: CASES.map(([name, mat], i) => ({ name, primitives: [{ attributes: { POSITION: 0 }, ...(mat ? { material: i } : {}) }] })),
  materials: CASES.filter(([, mat]) => mat).map(([, mat]) => mat),
  accessors: [{ bufferView: 0, componentType: 5126, count: 3, type: "VEC3" }],
  bufferViews: [{ buffer: 0, byteLength: POSITIONS.byteLength }],
  buffers: [{ uri: "mesh.bin", byteLength: POSITIONS.byteLength }],
};
globalThis.fetch = async (url) => String(url).endsWith(".gltf")
  ? { json: async () => GLTF } : { arrayBuffer: async () => POSITIONS };
const loaded = new Map();
console.log = () => {};
for await (const proto of F.Prototype.fromGltf("scene.gltf")) loaded.set(proto.label, proto);
console.log = LOG;
const near = (a, b, tol = 1e-6) => Number.isFinite(a) && Math.abs(a - b) <= tol;
let bad = 0;
const check = (name, ok, detail) => { console.log(`${name}: ${ok ? "ok" : "WRONG"} (${detail})`); if (!ok) bad++; };
for (const [name, metallic, roughness] of [
  ["metal", 1, 0.3], ["partial", 0.4, 0.2], ["dielectric", 0, 0], ["emptyPbr", 1, 1], ["noPbr", 1, 1], ["noMaterial", 1, 1],
]) {
  const m = loaded.get(name).material;
  check(name, near(m.metallic, metallic) && near(m.roughness, roughness), `metallic=${m.metallic} roughness=${m.roughness}`);
}
const unpack = (m) => {
  const alpha = Math.fround(m.roughness) ** 2, aspect = Math.sqrt(Math.fround(1 - Math.fround(0.9 * Math.fround(m.anisotropy))));
  return [alpha / aspect, alpha * aspect];
};
const z = loaded.get("anisoZero");
const [zAlong, zAcross] = unpack(z.material);
const scene = new F.Scene();
scene.instance(z);
check("anisoZero", z.material.metallic === 1 && near(z.material.roughness, (1e-6 * 0.64 * 0.64) ** 0.25) && near(z.material.anisotropy, (1 - 1e-6) / 0.9)
  && near(zAlong, 0.64, 1e-2) && zAcross > 0 && near(z.material.anisotropicRotation, 0.25) && z.material.tangentSource === "uv" && scene.roughGlass,
  `metallic=${z.material.metallic} roughness=${z.material.roughness} aniso=${z.material.anisotropy} alphas=[${zAlong.toFixed(4)}, ${zAcross.toExponential(2)}] roughGlass=${scene.roughGlass}`);
const low = loaded.get("anisoLow").material;
const [lowAlong, lowAcross] = unpack(low);
check("anisoLow", low.metallic === 1 && near(low.anisotropy, 1.1) && near(lowAlong, 1, 1e-4) && near(lowAcross, 0.01, 1e-4),
  `metallic=${low.metallic} roughness=${low.roughness} aniso=${low.anisotropy} alphas=[${lowAlong.toFixed(4)}, ${lowAcross.toFixed(4)}]`);
const full = loaded.get("anisoFull").material;
check("anisoFull", full.metallic === 1 && near(full.roughness, 1) && near(full.anisotropy, 0),
  `metallic=${full.metallic} roughness=${full.roughness} aniso=${full.anisotropy}`);
// glTF 2.0 §3.6.2.2: accessor.normalized=true converts BYTE/UNSIGNED_BYTE/SHORT/UNSIGNED_SHORT to [-1,1] / [0,1].
const u16Uv = new Uint16Array([0, 0, 65535, 32768, 65535, 65535]);
const u8Uv = new Uint8Array([0, 0, 255, 128, 255, 255]);
const i16Pos = new Int16Array([-32768, 0, 0, 32767, 0, 0, 0, 32767, 0]);
const i8Pos = new Int8Array([-128, 0, 0, 127, 0, 0, 0, 127, 0]);
const pad4 = (n) => (n + 3) & ~3;
const o0 = 0, o1 = pad4(POSITIONS.byteLength), o2 = o1 + pad4(u16Uv.byteLength), o3 = o2 + pad4(u8Uv.byteLength), o4 = o3 + pad4(i16Pos.byteLength);
const normBuf = new ArrayBuffer(o4 + pad4(i8Pos.byteLength));
new Uint8Array(normBuf, o0, POSITIONS.byteLength).set(new Uint8Array(POSITIONS));
new Uint8Array(normBuf, o1, u16Uv.byteLength).set(new Uint8Array(u16Uv.buffer));
new Uint8Array(normBuf, o2, u8Uv.byteLength).set(new Uint8Array(u8Uv.buffer));
new Uint8Array(normBuf, o3, i16Pos.byteLength).set(new Uint8Array(i16Pos.buffer));
new Uint8Array(normBuf, o4, i8Pos.byteLength).set(new Uint8Array(i8Pos.buffer));
const NORM_GLTF = {
  scenes: [{ nodes: [0, 1, 2, 3] }],
  nodes: ["u16Uv", "u8Uv", "i16Pos", "i8Pos"].map((name, i) => ({ mesh: i, name })),
  meshes: [
    { name: "u16Uv", primitives: [{ attributes: { POSITION: 0, TEXCOORD_0: 1 } }] },
    { name: "u8Uv", primitives: [{ attributes: { POSITION: 0, TEXCOORD_0: 2 } }] },
    { name: "i16Pos", primitives: [{ attributes: { POSITION: 3 } }] },
    { name: "i8Pos", primitives: [{ attributes: { POSITION: 4 } }] },
  ],
  accessors: [
    { bufferView: 0, componentType: 5126, count: 3, type: "VEC3" },
    { bufferView: 1, componentType: 5123, normalized: true, count: 3, type: "VEC2" },
    { bufferView: 2, componentType: 5121, normalized: true, count: 3, type: "VEC2" },
    { bufferView: 3, componentType: 5122, normalized: true, count: 3, type: "VEC3" },
    { bufferView: 4, componentType: 5120, normalized: true, count: 3, type: "VEC3" },
  ],
  bufferViews: [
    { buffer: 0, byteOffset: o0, byteLength: POSITIONS.byteLength },
    { buffer: 0, byteOffset: o1, byteLength: u16Uv.byteLength },
    { buffer: 0, byteOffset: o2, byteLength: u8Uv.byteLength },
    { buffer: 0, byteOffset: o3, byteLength: i16Pos.byteLength },
    { buffer: 0, byteOffset: o4, byteLength: i8Pos.byteLength },
  ],
  buffers: [{ uri: "norm.bin", byteLength: normBuf.byteLength }],
};
globalThis.fetch = async (url) => String(url).endsWith(".gltf") ? { json: async () => NORM_GLTF } : { arrayBuffer: async () => normBuf };
const normLoaded = new Map();
console.log = () => {};
for await (const proto of F.Prototype.fromGltf("norm.gltf")) normLoaded.set(proto.label, proto);
console.log = LOG;
const vecNear = (a, b, tol = 2e-3) => b.every((v, i) => near(a[i], v, tol));
const tU16 = normLoaded.get("u16Uv").triangles.slice(18, 24);
check("normU16Uv", vecNear(tU16, [0, 0, 1, 0.5, 1, 1]), `uv=[${tU16.join(",")}]`);
const tU8 = normLoaded.get("u8Uv").triangles.slice(18, 24);
check("normU8Uv", vecNear(tU8, [0, 0, 1, 128 / 255, 1, 1]), `uv=[${tU8.join(",")}]`);
const tI16 = normLoaded.get("i16Pos").triangles.slice(0, 9);
check("normI16Pos", vecNear(tI16, [-1, 0, 0, 1, 0, 0, 0, 1, 0]), `pos=[${tI16.join(",")}]`);
const tI8 = normLoaded.get("i8Pos").triangles.slice(0, 9);
check("normI8Pos", vecNear(tI8, [-1, 0, 0, 1, 0, 0, 0, 1, 0]), `pos=[${tI8.join(",")}]`);
// glTF 2.0 §3.6.2.1: omitted bufferView produces a zero-filled typed array (with optional §3.6.2.3 sparse overrides).
const SPARSE_IDX = new Uint16Array([1, 2]);
const SPARSE_VAL = new Float32Array([2, 0, 0, 0, 3, 0]);
const SO1 = pad4(POSITIONS.byteLength), SO2 = SO1 + pad4(SPARSE_IDX.byteLength);
const OMIT_BUF = new ArrayBuffer(SO2 + pad4(SPARSE_VAL.byteLength));
new Uint8Array(OMIT_BUF, 0, POSITIONS.byteLength).set(new Uint8Array(POSITIONS));
new Uint8Array(OMIT_BUF, SO1, SPARSE_IDX.byteLength).set(new Uint8Array(SPARSE_IDX.buffer));
new Uint8Array(OMIT_BUF, SO2, SPARSE_VAL.byteLength).set(new Uint8Array(SPARSE_VAL.buffer));
const OMIT_GLTF = {
  scenes: [{ nodes: [0, 1, 2, 3, 4] }],
  nodes: ["omitUvFloat", "omitUvNormU16", "omitNormal", "omitIndices", "omitPosSparse"].map((name, i) => ({ mesh: i, name })),
  meshes: [
    { name: "omitUvFloat", primitives: [{ attributes: { POSITION: 0, TEXCOORD_0: 1 } }] },
    { name: "omitUvNormU16", primitives: [{ attributes: { POSITION: 0, TEXCOORD_0: 2 } }] },
    { name: "omitNormal", primitives: [{ attributes: { POSITION: 0, NORMAL: 3 } }] },
    { name: "omitIndices", primitives: [{ attributes: { POSITION: 0 }, indices: 4 }] },
    { name: "omitPosSparse", primitives: [{ attributes: { POSITION: 5 } }] },
  ],
  accessors: [
    { bufferView: 0, componentType: 5126, count: 3, type: "VEC3" },
    { componentType: 5126, count: 3, type: "VEC2" },
    { componentType: 5123, normalized: true, count: 3, type: "VEC2" },
    { componentType: 5126, count: 3, type: "VEC3" },
    { componentType: 5123, count: 3, type: "SCALAR" },
    { componentType: 5126, count: 3, type: "VEC3", sparse: { count: 2, indices: { bufferView: 1, componentType: 5123 }, values: { bufferView: 2 } } },
  ],
  bufferViews: [
    { buffer: 0, byteOffset: 0, byteLength: POSITIONS.byteLength },
    { buffer: 0, byteOffset: SO1, byteLength: SPARSE_IDX.byteLength },
    { buffer: 0, byteOffset: SO2, byteLength: SPARSE_VAL.byteLength },
  ],
  buffers: [{ uri: "omit.bin", byteLength: OMIT_BUF.byteLength }],
};
globalThis.fetch = async (url) => String(url).endsWith(".gltf") ? { json: async () => OMIT_GLTF } : { arrayBuffer: async () => OMIT_BUF };
const OMIT_LOADED = new Map();
console.log = () => {};
for await (const proto of F.Prototype.fromGltf("omit.gltf")) OMIT_LOADED.set(proto.label, proto);
console.log = LOG;
check("omitUvFloat", vecNear(OMIT_LOADED.get("omitUvFloat").triangles.slice(18, 24), [0, 0, 0, 0, 0, 0]), `uv=[${OMIT_LOADED.get("omitUvFloat").triangles.slice(18, 24).join(",")}]`);
check("omitUvNormU16", vecNear(OMIT_LOADED.get("omitUvNormU16").triangles.slice(18, 24), [0, 0, 0, 0, 0, 0]), `uv=[${OMIT_LOADED.get("omitUvNormU16").triangles.slice(18, 24).join(",")}]`);
check("omitNormal", vecNear(OMIT_LOADED.get("omitNormal").triangles.slice(9, 18), [0, 0, 1, 0, 0, 1, 0, 0, 1]), `n=[${OMIT_LOADED.get("omitNormal").triangles.slice(9, 18).join(",")}]`);
check("omitIndices", vecNear(OMIT_LOADED.get("omitIndices").triangles.slice(0, 9), [0, 0, 0, 0, 0, 0, 0, 0, 0]), `pos=[${OMIT_LOADED.get("omitIndices").triangles.slice(0, 9).join(",")}]`);
check("omitPosSparse", vecNear(OMIT_LOADED.get("omitPosSparse").triangles.slice(0, 9), [0, 0, 0, 2, 0, 0, 0, 3, 0]), `pos=[${OMIT_LOADED.get("omitPosSparse").triangles.slice(0, 9).join(",")}]`);
const NOBUF_GLTF = {
  scenes: [{ nodes: [0] }], nodes: [{ mesh: 0, name: "noBuf" }],
  meshes: [{ name: "noBuf", primitives: [{ attributes: { POSITION: 0 } }] }],
  accessors: [{ componentType: 5126, count: 3, type: "VEC3" }],
};
globalThis.fetch = async () => ({ json: async () => NOBUF_GLTF });
const NOBUF_LOADED = new Map();
console.log = () => {};
for await (const proto of F.Prototype.fromGltf("nobuf.gltf")) NOBUF_LOADED.set(proto.label, proto);
console.log = LOG;
check("omitAllNoBuffers", vecNear(NOBUF_LOADED.get("noBuf").triangles.slice(0, 9), [0, 0, 0, 0, 0, 0, 0, 0, 0]), `pos=[${NOBUF_LOADED.get("noBuf").triangles.slice(0, 9).join(",")}]`);
// glTF 2.0 §3.10.2: reject assets with unsupported extensionsRequired; allow supported ones and extensionsUsed.
const drainGltf = (doc) => {
  let fetchedBin = false;
  globalThis.fetch = async (url) => String(url).endsWith(".gltf")
    ? { json: async () => doc } : (fetchedBin = true, { arrayBuffer: async () => POSITIONS });
  console.log = () => {};
  return (async () => {
    const items = [];
    for await (const proto of F.Prototype.fromGltf("ext.gltf")) items.push(proto);
    return { items, err: null, fetchedBin };
  })().then((r) => (console.log = LOG, r), (err) => (console.log = LOG, { items: [], err, fetchedBin }));
};
const EXT_BASE = {
  scenes: [{ nodes: [0] }], nodes: [{ mesh: 0, name: "tri" }],
  meshes: [{ name: "tri", primitives: [{ attributes: { POSITION: 0 }, material: 0 }] }],
  materials: [{ pbrMetallicRoughness: { metallicFactor: 0, roughnessFactor: 0.5 }, extensions: { KHR_materials_specular: { specularFactor: 0.5 } } }],
  accessors: [{ bufferView: 0, componentType: 5126, count: 3, type: "VEC3" }],
  bufferViews: [{ buffer: 0, byteLength: POSITIONS.byteLength }],
  buffers: [{ uri: "mesh.bin", byteLength: POSITIONS.byteLength }],
};
const R_DRACO = await drainGltf({ ...EXT_BASE, extensionsRequired: ["KHR_draco_mesh_compression"] });
check("extReqUnsupported", R_DRACO.err instanceof Error && R_DRACO.err.message.includes("KHR_draco_mesh_compression") && !R_DRACO.fetchedBin,
  `err=${R_DRACO.err?.message ?? "none"} fetchedBin=${R_DRACO.fetchedBin}`);
const R_MIXED = await drainGltf({ ...EXT_BASE, extensionsRequired: ["KHR_materials_specular", "KHR_draco_mesh_compression", "KHR_mesh_quantization"] });
check("extReqMixed", R_MIXED.err instanceof Error && R_MIXED.err.message.includes("KHR_draco_mesh_compression") && R_MIXED.err.message.includes("KHR_mesh_quantization") && !R_MIXED.err.message.includes("KHR_materials_specular"),
  `err=${R_MIXED.err?.message ?? "none"}`);
const R_SUPP = await drainGltf({ ...EXT_BASE, extensionsRequired: ["KHR_materials_specular", "KHR_materials_anisotropy", "KHR_materials_dispersion"] });
check("extReqSupported", !R_SUPP.err && R_SUPP.items.length === 1 && near(R_SUPP.items[0].material.specularLevel, 0.5),
  `err=${R_SUPP.err?.message ?? "none"} count=${R_SUPP.items.length}`);
const R_EMPTY = await drainGltf({ ...EXT_BASE, extensionsRequired: [] });
check("extReqEmpty", !R_EMPTY.err && R_EMPTY.items.length === 1, `err=${R_EMPTY.err?.message ?? "none"} count=${R_EMPTY.items.length}`);
const R_USED = await drainGltf({ ...EXT_BASE, extensionsUsed: ["KHR_draco_mesh_compression"] });
check("extUsedUnsupportedAllowed", !R_USED.err && R_USED.items.length === 1, `err=${R_USED.err?.message ?? "none"} count=${R_USED.items.length}`);
process.exit(bad ? 1 : 0);
