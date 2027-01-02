// What a renderer of the given API (webgpu or webgl2) leaves on the graphics card, on stand-ins for it after `bash ./build-script`:
// a new render resolution or antialiasing takes no more objects than before, and none is left once the renderer halts.
const API = process.argv[2], BUNDLE = process.argv[3] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 16, FRAMES = 4, NOOP = () => {};
const GPU_KINDS = { createTexture: "texture", createBuffer: "buffer" };
const GL_KINDS = ["Texture", "Framebuffer", "Renderbuffer", "Program", "Shader"];
// Objects made and not destroyed yet, each with its kind
const LIVE = new Map();
let frames = [];
const make = (kind, object) => { LIVE.set(object, kind); return object; };
const pass = { setPipeline: NOOP, setBindGroup: NOOP, draw: NOOP, dispatchWorkgroups: NOOP, end: NOOP };
const device = new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeBuffer: NOOP, writeTexture: NOOP, submit: NOOP }
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: () => ({}) })
  : name === "createComputePipelineAsync" ? async () => ({})
  : name in GPU_KINDS ? () => { const made = { createView: () => ({}), destroy: () => LIVE.delete(made) }; return make(GPU_KINDS[name], made); }
  : () => ({}) });
const gl = new Proxy({}, { get: (_, name) => {
  const kind = GL_KINDS.find((known) => name === "create" + known || name === "delete" + known);
  if (kind) return name.startsWith("create") ? () => make(kind, {}) : (object) => LIVE.delete(object);
  return name === "isContextLost" ? () => false : name === name.toUpperCase() ? 0 : () => ({});
} });
const constants = new Proxy({}, { get: () => 0 });
const canvas = () => ({ clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document,
  getContext: (api) => api === "webgl2" ? gl : { configure: NOOP, drawImage: NOOP, getCurrentTexture: () => ({ createView: () => ({}) }) } });
Object.assign(globalThis, { document: { createElement: canvas }, addEventListener: NOOP, removeEventListener: NOOP, WebGL2RenderingContext: constants,
  GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants, requestAnimationFrame: (frame) => frames.push(frame), cancelAnimationFrame: NOOP });
globalThis.window = globalThis;
console.log = NOOP;
const turn = () => new Promise((resolve) => setTimeout(resolve, 1));
const draw = async () => { for (let i = 0; i < FRAMES; i++) { const due = frames; frames = []; due.forEach((frame) => frame(0)); await turn(); } };
const count = () => JSON.stringify([...LIVE.values()].sort().reduce((kinds, kind) => ({ ...kinds, [kind]: (kinds[kind] ?? 0) + 1 }), {}));

let wrong = 0;
for (const type of ["pathtracer", "rasterizer"]) {
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: API === "webgpu" ? { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } : {} });
  frames = [];
  LIVE.clear();
  const { FlexLight } = await import(BUNDLE);
  const engine = new FlexLight(canvas());
  if (type !== "pathtracer") engine.rendererType = type;
  await engine.renderer.render();
  await draw();
  const first = count();
  for (const resolution of [0.5, 2, 1]) { engine.config.renderResolution = resolution; await draw(); }
  const resized = count();
  for (const antialiasing of ["fxaa", "taa", undefined]) { engine.config.antialiasing = antialiasing; await draw(); }
  const swapped = count();
  engine.config.antialiasing = "taa";
  await draw();
  engine.renderer.halt();
  const right = first !== "{}" && resized === first && swapped === first && count() === "{}";
  if (!right) wrong++;
  process.stdout.write(`${API} ${type}: first ${first}, after three resolutions ${resized}, after three antialiasings ${swapped}, halted ${count()}${right ? "" : ", WRONG"}\n`);
}
process.exit(wrong ? 1 : 0);
