// Canvases whose storage buffers exceed WebGPU's default limits, on a stand-in for the graphics device that holds to the limits it
// was asked for, after `bash ./build-script`: each renderer draws them without an error where the adapter allows such buffers, and
// asks an adapter with the defaults for no more than it has, as WebGPU gives no device for that. Where even the adapter's are too
// small, the canvas is drawn with fewer pixels of the same shape, which one message tells, however often its size changes meanwhile.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {};
const DEFAULTS = { maxStorageBufferBindingSize: 2 ** 27, maxBufferSize: 2 ** 28 }, LARGE = { maxStorageBufferBindingSize: 2 ** 31 - 4, maxBufferSize: 2 ** 32 }, SMALL = { ...LARGE, maxBufferSize: 2 ** 28 };
const USAGE = { UNIFORM: 64, STORAGE: 128, COPY_DST: 8, COPY_SRC: 4, MAP_READ: 1, INDIRECT: 256 };
const constants = new Proxy({}, { get: () => 0 }), pass = new Proxy({}, { get: () => NOOP }), resource = () => ({ createView: () => ({}), destroy: NOOP });
const turn = () => new Promise((resolve) => setTimeout(resolve, 1));
let frames = [], drawn, refused, largest, warned;
const makeDevice = (limits) => {
  const refuse = (what, size, limit) => { if (size > limits[limit]) refused ??= `${what} of ${size} bytes over ${limit} ${limits[limit]}`; };
  return new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
    : name === "then" ? undefined : name === "limits" ? limits : name === "lost" ? new Promise(NOOP)
    : name === "queue" ? { writeBuffer: NOOP, writeTexture: NOOP, submit: () => { drawn++; } }
    : name === "createBuffer" ? ({ size, usage }) => { refuse("buffer", size, "maxBufferSize"); return { ...resource(), size, usage }; }
    : name === "createBindGroup" ? ({ entries }) => { for (const { resource: { buffer } } of entries) if (buffer?.usage & USAGE.STORAGE) {
      largest = Math.max(largest, buffer.size); refuse("storage binding", buffer.size, "maxStorageBufferBindingSize"); } return {}; }
    : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
    : name === "createComputePipelineAsync" ? async ({ label }) => ({ label }) : resource });
};
const makeAdapter = (limits) => ({ limits, requestDevice: async ({ requiredLimits = {} } = {}) => {
  for (const [name, asked] of Object.entries(requiredLimits)) if (!(asked <= limits[name])) throw new Error(`asks for ${name} ${asked} of ${limits[name]}`);
  return makeDevice({ ...DEFAULTS, ...requiredLimits });
} });
const makeCanvas = (clientWidth, clientHeight) => ({ clientWidth, clientHeight, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document,
  getContext: () => ({ configure: NOOP, drawImage: NOOP, getCurrentTexture: resource }) });
Object.assign(globalThis, { window: globalThis, document: { createElement: () => makeCanvas(1, 1) }, addEventListener: NOOP, removeEventListener: NOOP,
  requestAnimationFrame: (frame) => frames.push(frame), cancelAnimationFrame: NOOP,
  WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: USAGE, GPUTextureUsage: constants });
console.log = NOOP, console.warn = (message) => warned.push(message);
const { FlexLight } = await import(BUNDLE);
let wrong = 0;
for (const [adapter, limits, type, restir, width, height, resolution, due, lowered] of [
  ["large", LARGE, "pathtracer", false, 3840, 2160, 1.5, 149299200], ["large", LARGE, "rasterizer", false, 3840, 2160, 1.5, 149299200],
  ["large", LARGE, "pathtracer", true, 2560, 1440, 1.8, 143327564], ["large", LARGE, "pathtracer", true, 3840, 2160, 2, 398131532],
  ["default", DEFAULTS, "pathtracer", false, 3840, 2160, 1, 66355200], ["default", DEFAULTS, "rasterizer", false, 3840, 2160, 1, 66355200],
  ["default", DEFAULTS, "pathtracer", false, 4096, 4096, 1, 134217728],
  ["default", DEFAULTS, "pathtracer", false, 3840, 2160, 1.5, 134209536, "1.42"], ["default", DEFAULTS, "rasterizer", false, 3840, 2160, 1.5, 134209536, "1.42"],
  ["default", DEFAULTS, "pathtracer", true, 2560, 1440, 1.8, 134198396, "1.74"], ["small", SMALL, "pathtracer", true, 3840, 2160, 2, 268408916, "1.64"]]) {
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => makeAdapter(limits) } } });
  frames = []; drawn = largest = 0; refused = undefined; warned = [];
  const engine = new FlexLight(makeCanvas(width, height)), { canvas } = engine;
  Object.assign(engine.config, { renderResolution: resolution, restir });
  if (type === "rasterizer") engine.renderer = type;
  const failed = await engine.renderer.render().then(NOOP, (error) => error.message);
  for (let i = 0; i < 4; i++) { frames.splice(0).forEach((frame) => frame(0)); await turn(); }
  const [told = "no message"] = warned, size = `${canvas.width}x${canvas.height}`, shape = Math.abs(canvas.width / canvas.height / (width / height) - 1) < 0.001;
  // A pixel less each way, as while the window is dragged
  canvas.clientWidth--; canvas.clientHeight--;
  for (let i = 0; i < 4; i++) { frames.splice(0).forEach((frame) => frame(0)); await turn(); }
  engine.renderer.halt();
  const right = !failed && !refused && drawn > 0 && largest === due && shape && warned.length === (lowered ? 1 : 0) && (!lowered || told.includes(`resolution ${lowered} instead of ${resolution}`));
  if (!right) wrong++;
  process.stdout.write(`${adapter} adapter, ${type}${restir ? " with ReSTIR" : ""}, ${width}x${height} at ${resolution}: ${failed ?? refused ?? `${drawn} frames, largest storage buffer ${largest} bytes, canvas ${size}, ${told}`}${right ? "" : ", WRONG"}\n`);
}
process.exit(wrong ? 1 : 0);
