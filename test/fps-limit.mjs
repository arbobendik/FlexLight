// Frames drawn in ten seconds under an fpsLimit, by each renderer on screens of 60 and 144 Hz, on stand-ins for the browser, its
// clock and the graphics card after `bash ./build-script`: as many as the limit allows, or the screen's own where that is less.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {}, SECONDS = 10, DRAWING = 4;
const turn = () => new Promise((resolve) => setImmediate(resolve)), constants = new Proxy({}, { get: () => 0 });
const pass = new Proxy({}, { get: () => NOOP }), resource = () => ({ createView: () => ({}), destroy: NOOP });
let clock = 0, hertz = 60, calls = [], drawn = 0;
// Drawing keeps the processor busy for a while
const draw = () => { drawn++; clock += DRAWING; };
const makeDevice = () => new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeBuffer: NOOP, writeTexture: NOOP, submit: draw }
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
  : name === "createComputePipelineAsync" ? async () => ({}) : resource });
const gl = new Proxy({}, { get: (_, name) => name === "isContextLost" ? () => false : name === "drawArraysInstanced" ? draw : name === name.toUpperCase() ? 0 : () => ({}) });
const makeCanvas = () => ({ clientWidth: 16, clientHeight: 16, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document,
  getContext: (api) => api === "webgl2" ? gl : { configure: NOOP, drawImage: NOOP, getCurrentTexture: resource } });
// Timers as the browser keeps them, in whole milliseconds, and its frames at the screen's next picture
const later = (at, call) => { const entry = { at, call }; calls.push(entry); return entry; }, cancel = (entry) => { calls = calls.filter((each) => each !== entry); };
Object.defineProperty(globalThis, "performance", { configurable: true, value: { now: () => clock } });
Object.assign(globalThis, { window: globalThis, document: { createElement: makeCanvas }, addEventListener: NOOP, removeEventListener: NOOP, cancelAnimationFrame: cancel,
  requestAnimationFrame: (call) => later((Math.floor(clock * hertz / 1000 + 1e-6) + 1) * 1000 / hertz, call), setTimeout: (call, ms = 0) => later(clock + Math.trunc(ms), call), clearTimeout: cancel,
  WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants });
console.log = console.warn = NOOP;
const { FlexLight } = await import(BUNDLE);
const run = async (until) => { for (;;) {
  calls.sort((a, b) => a.at - b.at);
  if (!calls.length || calls[0].at > until) return;
  const { at, call } = calls.shift();
  clock = Math.max(clock, at); call(clock); await turn();
} };
let wrong = 0;
for (const api of ["webgpu", "webgl2"]) for (const type of ["pathtracer", "rasterizer"]) for (const [screen, limit, due] of [[60, 60, 60], [60, 30, 30], [60, 50, 50], [60, 1000, 60], [144, 60, 60], [144, 144, 144], [60, Infinity, 60]]) {
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: api === "webgpu" ? { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => makeDevice() }) } } : {} });
  hertz = screen; calls = [];
  const engine = new FlexLight(makeCanvas());
  if (type === "rasterizer") engine.renderer = type;
  engine.renderer.fpsLimit = limit;
  engine.renderer.render();
  for (let i = 0; i < 4; i++) await turn();
  await run(clock + 1000);
  drawn = 0;
  await run(clock + SECONDS * 1000);
  engine.renderer.halt();
  const rate = drawn / SECONDS, right = Math.abs(rate / due - 1) < 0.05;
  if (!right) wrong++;
  process.stdout.write(`${api} ${type}, ${screen} Hz, limit ${limit}: ${rate.toFixed(1)} frames a second, due ${due}${right ? "" : ", WRONG"}\n`);
}
process.exit(wrong ? 1 : 0);
