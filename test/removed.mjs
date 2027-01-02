// What a page writes to an instance it has removed stays with that instance, on the CPU alone, after `bash ./build-script`: the
// others keep their place and colour in the scene's buffers, the removed one reads its own back, and nothing throws, also once
// the scene is empty, on a stand-in for the graphics device that refuses to copy more than there is, as WebGPU does.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {};
const constants = new Proxy({}, { get: () => 0 });
const pass = new Proxy({}, { get: () => NOOP }), resource = () => ({ createView: () => ({}), destroy: NOOP });
const device = new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeTexture: NOOP, submit: NOOP, writeBuffer: (_, __, data, offset = 0, length = data.length - offset) => {
    if (offset + length > data.length) throw new Error(`copies ${length} numbers from ${offset} on of ${data.length}`); } }
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
  : name === "createComputePipelineAsync" ? async () => ({}) : resource });
const canvas = { clientWidth: 8, clientHeight: 8, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getContext: () => ({ configure: NOOP, getCurrentTexture: resource }) };
Object.assign(globalThis, { window: globalThis, document: {}, addEventListener: NOOP, removeEventListener: NOOP, requestAnimationFrame: NOOP,
  WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants });
Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } });
console.log = NOOP;
const { FlexLight, Material, Prototype, Vector } = await import(BUNDLE);
const engine = new FlexLight(canvas), { scene } = engine;
const triangle = await Prototype.fromTriangleArray({ triangles: [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1], material: new Material(), label: "triangle" });
const place = (instance, at) => { instance.transform.position = new Vector(at, at, at); instance.material.color = new Vector(at / 8, 0, 1); };
const instances = [1, 2, 3].map((at) => { const instance = scene.instance(triangle); place(instance, at); return instance; });
await engine.renderer.render();
// Each instance in the scene's buffers by the x of its place and the red of its colour
const held = () => { const places = scene.instanceTransformManager.bufferView, colours = scene.instanceMaterialManager.bufferView, count = places.length / 32;
  return Array.from({ length: count }, (_, i) => `${places[32 * i + 12]} ${colours[i * colours.length / count]}`).join(", ") || "none"; };
let wrong = 0;
const check = (name, got, due) => { if (got !== due) wrong++; process.stdout.write(`${name}: ${got}${got === due ? "" : `, due ${due}, WRONG`}\n`); };
const written = (instance, at) => new Promise((resolve) => resolve(place(instance, at))).then(held, (error) => error.message);
const [first, second, third] = instances;
check("three instances", held(), "1 0.125, 2 0.25, 3 0.375");
scene.remove(first);
check("the first removed and written to", await written(first, 7), "2 0.25, 3 0.375");
check("its own colour", String(first.material.color.x), "0.875");
check("the second moved", await written(second, 4), "4 0.5, 3 0.375");
scene.remove(third);
check("the last removed and written to", await written(third, 6), "4 0.5");
scene.remove(second);
check("the only one removed and written to", await written(second, 5), "none");
process.exit(wrong ? 1 : 0);
