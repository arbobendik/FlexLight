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
process.exit(bad ? 1 : 0);
