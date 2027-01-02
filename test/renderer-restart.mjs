// Renderer halt() + render() loop cancellation and runId guard checks on CPU after `bash ./build-script`:
// WebGL2 synchronous halt(); render() and WebGPU fast restarts must leave 1 rAF loop and 1x draws/frame, and a WebGPU
// renderer compiles its shading once for a start. Nor does another backend, canvas or input leave the input's loop behind.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
let nextRaf = 1, nextTimer = 1, cancelledRafs = 0, cancelledTimers = 0, glDraws = 0, gpuSubmits = 0, gpuMode = false, shadings = 0, deferDevice = null;
const RAFS = new Map(), TIMERS = new Map(), NOOP = () => {};
Object.assign(globalThis, {
  window: globalThis, document: { addEventListener: NOOP, createElement: () => makeCanvas() }, addEventListener: NOOP, removeEventListener: NOOP,
  requestAnimationFrame: (cb) => { const id = nextRaf++; RAFS.set(id, cb); return id; },
  cancelAnimationFrame: (id) => { if (RAFS.delete(id)) cancelledRafs++; },
  setTimeout: (cb) => { const id = nextTimer++; TIMERS.set(id, cb); return id; },
  clearTimeout: (id) => { if (TIMERS.delete(id)) cancelledTimers++; },
  WebGL2RenderingContext: new Proxy({}, { get: () => 0 }), WebGLRenderingContext: new Proxy({}, { get: () => 0 }),
  GPUShaderStage: { VERTEX: 1, FRAGMENT: 2, COMPUTE: 4 },
  GPUBufferUsage: { UNIFORM: 64, STORAGE: 128, COPY_DST: 8, COPY_SRC: 4, MAP_READ: 1, INDIRECT: 256 },
  GPUTextureUsage: { RENDER_ATTACHMENT: 16, TEXTURE_BINDING: 4, STORAGE_BINDING: 8, COPY_DST: 2, COPY_SRC: 1 },
});
const GL = new Proxy({}, { get: (_, k) => k === "isContextLost" ? () => false : k === "drawArrays" || k === "drawArraysInstanced" ? () => { glDraws++; } : k === k.toUpperCase() ? 0 : () => ({}) });
const PASS = { setPipeline: NOOP, setBindGroup: NOOP, draw: NOOP, dispatchWorkgroups: NOOP, end: NOOP };
const compile = ({ label }) => { if (label === "compute pipeline") shadings++; return {}; };
function makeDevice() { return Object.assign(new EventTarget(), {
  limits: {}, lost: new Promise(NOOP), createBindGroupLayout: () => ({}), createPipelineLayout: () => ({}), createBindGroup: () => ({}),
  createShaderModule: () => ({}), createSampler: () => ({}), createRenderPipeline: () => ({}), createComputePipeline: compile,
  createComputePipelineAsync: async (pipeline) => compile(pipeline), createBuffer: () => ({ destroy: NOOP }), createTexture: () => ({ createView: () => ({}), destroy: NOOP }),
  createCommandEncoder: () => ({ clearBuffer: NOOP, beginRenderPass: () => PASS, beginComputePass: () => PASS, finish: () => ({}) }),
  queue: { writeBuffer: NOOP, writeTexture: NOOP, submit: () => { gpuSubmits++; } },
}); }
const GPU_CTX = { configure: NOOP, unconfigure: NOOP, drawImage: NOOP, getCurrentTexture: () => ({ createView: () => ({}) }) };
Object.defineProperty(globalThis, "navigator", { configurable: true, get: () => gpuMode ? { gpu: {
  requestAdapter: async () => ({ limits: {}, requestDevice: async () => { if (deferDevice) await deferDevice; return makeDevice(); } }),
} } : {} });
function makeCanvas() { return { clientWidth: 16, clientHeight: 16, width: 16, height: 16, style: {}, addEventListener: NOOP,
  removeEventListener: NOOP, requestPointerLock: NOOP, getRootNode: () => document, focus: NOOP, blur: NOOP, getContext: (k) => k === "webgl2" ? GL : GPU_CTX }; }
function flush(m) { const b = Array.from(m.values()); m.clear(); for (const cb of b) cb(0); }
const F = await import(BUNDLE);
let failures = 0;
function check(name, ok, detail) { console.log(`${ok ? "PASS" : "FAIL"} ${name}: ${detail}`); if (!ok) failures++; }

// 1. WebGL2 control, synchronous render(); halt(); render(); and pending-timer restart
{
  gpuMode = false;
  const engine = new F.FlexLight(makeCanvas());
  RAFS.clear(); TIMERS.clear(); glDraws = 0;
  engine.renderer.render();
  const ctrlQ = RAFS.size; flush(RAFS); const ctrlD = glDraws, ctrlA = RAFS.size;
  engine.renderer.halt();
  check("wgl2Ctrl", ctrlQ === 1 && ctrlD === 3 && ctrlA === 1, `queued=${ctrlQ} draws=${ctrlD} after=${ctrlA}`);

  RAFS.clear(); TIMERS.clear(); glDraws = 0; cancelledRafs = 0;
  engine.renderer.render();
  const staleCb = Array.from(RAFS.values())[0];
  engine.renderer.halt(); engine.renderer.render();
  const qBefore = RAFS.size; flush(RAFS); const d1 = glDraws, qAfter = RAFS.size;
  staleCb?.(0);
  check("wgl2SyncRestart", cancelledRafs >= 1 && qBefore === 1 && d1 === 3 && qAfter === 1 && glDraws === 3,
    `cancelled=${cancelledRafs} queuedBefore=${qBefore} draws1=${d1} queuedAfter=${qAfter} afterStale=${glDraws}`);

  cancelledTimers = 0; glDraws = 0; flush(RAFS);
  const pendingT = TIMERS.size;
  engine.renderer.halt();
  // Halting draws the picture once more to keep it for a screenshot
  glDraws = 0;
  engine.renderer.render();
  flush(TIMERS); flush(RAFS);
  check("wgl2TimerRestart", pendingT === 1 && cancelledTimers >= 1 && glDraws === 3 && RAFS.size === 1,
    `pendingTimers=${pendingT} cancelledTimers=${cancelledTimers} draws=${glDraws} rafs=${RAFS.size}`);
  engine.renderer.halt();
}

// 2. WebGPU PathTracerWGPU & RasterizerWGPU fast restarts (queued rAF + async in-flight render)
for (const kind of ["pathtracer", "rasterizer"]) {
  gpuMode = true; deferDevice = null;
  const engine = new F.FlexLight(makeCanvas());
  engine.config.temporal = false; engine.config.restir = false;
  if (kind === "rasterizer") engine.renderer = "rasterizer";
  RAFS.clear(); TIMERS.clear(); gpuSubmits = 0;
  await engine.renderer.render(); await Promise.resolve(); await Promise.resolve();
  engine.renderer.halt();
  await engine.renderer.render(); await Promise.resolve(); await Promise.resolve();
  const qBefore = RAFS.size;
  flush(RAFS);
  const s1 = gpuSubmits, qAfter = RAFS.size;
  engine.renderer.halt();
  check(`wgpu_${kind}_restart`, qBefore === 1 && s1 === 1 && qAfter === 1, `queuedBefore=${qBefore} submits1=${s1} queuedAfter=${qAfter}`);
}

// 3. Compiling the shading at a start and after another render resolution, for which the path tracer keeps its own
const settle = () => new Promise((resolve) => setImmediate(resolve));
for (const [kind, due] of [["pathtracer", 0], ["rasterizer", 1]]) {
  RAFS.clear(); TIMERS.clear(); shadings = 0;
  const engine = new F.FlexLight(makeCanvas());
  if (kind === "rasterizer") engine.renderer = "rasterizer";
  const frames = async () => { for (let i = 0; i < 8; i++) { flush(RAFS); await settle(); flush(TIMERS); await settle(); } return shadings; };
  await engine.renderer.render();
  const started = await frames();
  engine.config.renderResolution = 0.5;
  const changed = await frames() - started;
  engine.renderer.halt();
  check(`wgpu_${kind}_compiles`, started === 1 && changed === due, `start=${started} otherResolution=${changed}`);
}

// 4. Another scene, renderer or backend while the WebGPU device is pending, which then draws in place of the first, and a halt, after which none does
const SWAPS = { nothing: NOOP, scene: (engine) => { engine.scene = new F.Scene(); }, renderer: (engine) => { engine.renderer = engine.rendererType === "rasterizer" ? "pathtracer" : "rasterizer"; },
  api: (engine) => { engine.api = "webgl2"; }, halt: (engine) => { engine.renderer.halt(); } };
for (const kind of ["pathtracer", "rasterizer"]) for (const [name, swap] of Object.entries(SWAPS)) {
  gpuMode = true; RAFS.clear(); TIMERS.clear();
  let answer;
  deferDevice = new Promise((resolve) => { answer = resolve; });
  const engine = new F.FlexLight(makeCanvas());
  if (kind === "rasterizer") engine.renderer = "rasterizer";
  engine.renderer.render();
  swap(engine);
  await settle(); answer(); await settle();
  glDraws = gpuSubmits = 0;
  for (let i = 0; i < 8; i++) { flush(RAFS); await settle(); flush(TIMERS); await settle(); }
  const drawn = name === "api" ? glDraws : gpuSubmits, other = name === "api" ? gpuSubmits : glDraws;
  check(`wgpu_${kind}_pending_${name}`, (name === "halt" ? drawn === 0 : drawn > 0) && other === 0, `submits=${gpuSubmits} draws=${glDraws}`);
  engine.renderer.halt();
}

// 5. The input's loop, one before and after ten changes each of the backend, the canvas and the input, over the frames that follow too
{
  gpuMode = true; deferDevice = null; RAFS.clear();
  const engine = new F.FlexLight(makeCanvas()), loops = [RAFS.size];
  for (const change of [(i) => { engine.api = i % 2 ? "webgpu" : "webgl2"; }, () => { engine.canvas = makeCanvas(); }, () => { engine.io = "web"; }]) {
    for (let i = 0; i < 10; i++) { change(i); flush(RAFS); }
    loops.push(RAFS.size);
  }
  check("io_loops", String(loops) === "1,1,1,1", `start=${loops[0]} backends=${loops[1]} canvases=${loops[2]} inputs=${loops[3]}`);
}
process.exit(failures ? 1 : 0);
