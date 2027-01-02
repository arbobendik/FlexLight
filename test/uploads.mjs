// What WebGPU uploads to its data textures, on a stand-in for the graphics device after `bash ./build-script`: a light that moves
// or ten small prototypes cost less than a MiB, and every texture then holds its buffer's bytes and zeros behind them, also where
// data shrinks, moves down or lies over two layers.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {}, MIB = 1048576, LAYER = 4 * 2048 * 2048;
const constants = new Proxy({}, { get: () => 0 }), pass = new Proxy({}, { get: () => NOOP });
const turn = () => new Promise((resolve) => setTimeout(resolve, 1));
// The data textures by their label, each with its bytes
const TEXTURES = new Map();
let frames = [], uploaded = 0;
const createTexture = ({ size: [width, height = 1, layers = 1], format, label }) => {
  const bytes = 4 * (format.match(/^rgba(\d+)/)?.[1] ?? 0) / 8;
  const texture = { width, height, layers, bytes, createView: () => ({}), destroy: () => { texture.data = undefined; } };
  if (label?.endsWith("buffer")) texture.data = new Uint8Array(width * height * layers * bytes), TEXTURES.set(label, texture);
  return texture;
};
// Copies as WebGPU does, which refuses what lies outside of the texture or of the data
const writeTexture = ({ texture, origin = {} }, data, { offset = 0, bytesPerRow, rowsPerImage }, { width, height = 1, depthOrArrayLayers = 1 }) => {
  if (![...TEXTURES.values()].includes(texture)) return;
  const { x = 0, y = 0, z = 0 } = origin, row = width * texture.bytes, source = new Uint8Array(data.buffer, data.byteOffset, data.byteLength);
  if (!texture.data || x + width > texture.width || y + height > texture.height || z + depthOrArrayLayers > texture.layers) throw new Error("writes outside of the texture");
  for (let layer = 0; layer < depthOrArrayLayers; layer++) for (let line = 0; line < height; line++) {
    const from = offset + (layer * (rowsPerImage ?? height) + line) * (bytesPerRow ?? row);
    if (from + row > source.length) throw new Error("reads past the data");
    texture.data.set(source.subarray(from, from + row), (((z + layer) * texture.height + y + line) * texture.width + x) * texture.bytes);
  }
  uploaded += row * height * depthOrArrayLayers;
};
const device = new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeBuffer: NOOP, submit: NOOP, writeTexture } : name === "createTexture" ? createTexture
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
  : name === "createComputePipelineAsync" ? async () => ({}) : () => ({ destroy: NOOP }) });
const canvas = { clientWidth: 8, clientHeight: 8, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document,
  getContext: () => ({ configure: NOOP, getCurrentTexture: () => ({ createView: () => ({}) }) }) };
Object.assign(globalThis, { window: globalThis, document: {}, addEventListener: NOOP, removeEventListener: NOOP, requestAnimationFrame: (frame) => frames.push(frame),
  cancelAnimationFrame: NOOP, WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants });
Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } });
console.log = NOOP;
const { FlexLight, Material, PointLight, Prototype, Texture, Vector } = await import(BUNDLE);
const engine = new FlexLight(canvas), { scene } = engine;
const MANAGERS = { "triangle buffer": Prototype.triangleManager, "bvh buffer": Prototype.BVHManager, "bounding vertex buffer": Prototype.boundingVertexManager,
  "texture data buffer": Texture.textureDataBufferManager, "light tree buffer": scene.lightTreeManager };
const mesh = (count) => Prototype.fromTriangleArray({ material: new Material(), label: "mesh",
  triangles: Array.from({ length: count }, (_, i) => [i, 0, 0, i + 1, 0, 0, i, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1]).flat() });
const light = (at) => new PointLight(new Vector(at, 3, 0), new Vector(1, 1, 1), 100, 1);
let wrong = 0;
// The labels of textures that don't hold their buffer's bytes and zeros behind them
const unlike = () => Object.entries(MANAGERS).filter(([label, { bufferView }]) => { const { data } = TEXTURES.get(label), { byteLength } = bufferView;
  return Buffer.compare(new Uint8Array(bufferView.buffer, 0, byteLength), data.subarray(0, byteLength)) || data.subarray(byteLength).some(Boolean); }).map(([label]) => label);
const check = async (name, most, act) => {
  uploaded = 0;
  await act();
  for (let i = 0; i < 4; i++) { frames.splice(0).forEach((frame) => frame(0)); await turn(); }
  const differ = unlike(), right = uploaded <= most * MIB && !differ.length;
  if (!right) wrong++;
  process.stdout.write(`${name}: ${(uploaded / MIB).toFixed(3)} MiB, due at most ${most}, ${differ.length ? `${differ.join(", ")} differ` : "contents right"}${right ? "" : ", WRONG"}\n`);
};
const lamp = light(0), lamps = Array.from({ length: 600 }, (_, i) => light(i)), data = Texture.textureDataBufferManager;
const texels = (length, seed) => data.allocateArray(Uint8Array.from({ length }, (_, i) => i * seed % 255 + 1));
let large, last, bytes, few;
scene.addPointLight(lamp);
scene.instance(await mesh(1));
await engine.renderer.render();
await check("first frames", 1, NOOP);
await check("nothing changed", 0, NOOP);
await check("one light moved", 1, () => { lamp.position = new Vector(0, 4, 0); });
await check("ten prototypes of a triangle", 1, async () => { for (let i = 0; i < 10; i++) scene.instance(await mesh(1)); });
await check("600 lights more", 1, () => lamps.forEach((each) => scene.addPointLight(each)));
await check("and gone again", 1, () => lamps.forEach((each) => scene.removePointLight(each)));
await check("a prototype of 4000 triangles", 2, async () => { large = await mesh(4000); });
await check("one of a triangle behind it", 1, async () => { last = await mesh(1); });
await check("the large one destroyed", 2, () => large.destroy());
await check("the last one destroyed", 1, () => last.destroy());
await check("texels of 2.2 layers", 36, () => { few = texels(8192, 3); bytes = texels(Math.floor(2.2 * LAYER), 7); });
await check("freed", 36, () => { data.freeArray(bytes); data.freeArray(few); });
await check("texels up to a layer's last row", 16, () => { texels(LAYER - 8192, 11); });
await check("twelve bytes of the last row", 1, () => { texels(12, 13); });
await check("texels over two layers", 1, () => { texels(16384, 17); });
process.exit(wrong ? 1 : 0);
