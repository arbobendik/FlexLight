// WebGPU EnvironmentMapWebGPU texture/buffer leak check, headless on Dawn after `bash ./build-script`:
// verifies constructor does not leak an uninitialized mipmapped rgba16float texture, loadHDRImage destroys
// the prior texture, destroy() destroys both _gpuTexture and cdf, and RendererWGPU.halt/swap cleans up.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 16;
Object.assign(globalThis, globals);
const GPU = create([]);
let activeHook = null, activeRaf = (cb) => setTimeout(() => cb(0), 0);
Object.defineProperty(globalThis, "navigator", { value: { gpu: {
  requestAdapter: async () => {
    const adapter = await GPU.requestAdapter(), req = adapter.requestDevice.bind(adapter);
    adapter.requestDevice = async (desc) => { const d = await req(desc); activeHook?.(d); return d; };
    return adapter;
  },
  getPreferredCanvasFormat: () => "rgba8unorm"
} } });
globalThis.requestAnimationFrame = (cb) => { activeRaf(cb); return 1; };
globalThis.cancelAnimationFrame = () => {};
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });

const F = await import(BUNDLE);
function makeEnv(w, h, v = 0.5) {
  return { imageArray: new Float16Array(w * h * 3).fill(v), imageSize: new F.Vector(w, h), gamma: 1, exposure: 1 };
}
function trackDevice(d) {
  const textures = [], buffers = [];
  const createTex = d.createTexture.bind(d), createBuf = d.createBuffer.bind(d);
  d.createTexture = (desc) => {
    const size = ArrayBuffer.isView(desc.size) ? Array.from(desc.size) : Array.isArray(desc.size) ? [...desc.size] : [desc.size.width, desc.size.height ?? 1];
    const tex = createTex({ ...desc, size });
    const rec = { format: desc.format, size, mipLevelCount: desc.mipLevelCount ?? 1, destroyed: false };
    const origDestroy = tex.destroy.bind(tex);
    tex.destroy = () => { rec.destroyed = true; return origDestroy(); };
    textures.push(rec); return tex;
  };
  d.createBuffer = (desc) => {
    const buf = createBuf(desc), rec = { size: desc.size, destroyed: false };
    const origDestroy = buf.destroy.bind(buf);
    buf.destroy = () => { rec.destroyed = true; return origDestroy(); };
    buffers.push(rec); return buf;
  };
  const q = d.queue, wb = q.writeBuffer.bind(q), wt = q.writeTexture.bind(q);
  const bytes = (x) => x instanceof Float16Array ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength) : x;
  q.writeBuffer = (b, o, x, s = 0, l) => x instanceof Float16Array ? wb(b, o, bytes(x), s * 2, l === undefined ? undefined : l * 2) : wb(b, o, x, s, l);
  q.writeTexture = (t, x, layout, size) => wt(t, bytes(x), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
  d.addEventListener("uncapturederror", (e) => { console.error("GPU error:", e.error.message); process.exit(1); });
  return { textures, buffers };
}

let failed = 0;
function check(name, ok, detail) { console.log(`${name}: ${ok ? "PASS" : "FAIL"} (${detail})`); if (!ok) failed++; }

// 1. Direct EnvironmentMapWebGPU lifecycle via constructor captured from renderer
let envMapCtor = null;
async function runRenderer(rendererType, swapAfterFirst) {
  let device, tracked, stopLoop = false, frames = 0, swapped = false;
  activeHook = (d) => { device = d; tracked = trackDevice(d); };
  activeRaf = (cb) => { if (!stopLoop) (device?.queue.onSubmittedWorkDone() ?? Promise.resolve()).then(() => { if (!stopLoop) setTimeout(() => cb(0), 0); }); };
  const context = { configure(c) { this.config = c; this.texture = undefined; }, unconfigure() {},
    getCurrentTexture() { return this.texture ??= device.createTexture({ size: [SIZE, SIZE], format: this.config.format, usage: this.config.usage }); } };
  const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  const engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { temporal: false, restir: false, antialiasing: undefined, samplesPerPixel: 1, maxBounces: 1 });
  engine.scene.environmentMap = makeEnv(16, 8, 0.5);
  if (rendererType === "rasterizer") engine.renderer = "rasterizer";
  return await new Promise((resolve) => {
    const orig = engine.renderer.renderFrame.bind(engine.renderer);
    engine.renderer.renderFrame = (...args) => {
      const mgrs = args[7];
      if (mgrs?.environmentMapGPUManager && !envMapCtor) envMapCtor = mgrs.environmentMapGPUManager.constructor;
      const res = orig(...args);
      frames++;
      if (swapAfterFirst && !swapped && frames >= 2) {
        swapped = true; engine.scene.environmentMap = makeEnv(8, 4, 0.25); return res;
      }
      if ((!swapAfterFirst && frames >= 2) || (swapAfterFirst && frames >= 4)) {
        stopLoop = true; engine.renderer.halt();
        device.queue.onSubmittedWorkDone().then(() => { device.destroy(); resolve(tracked); });
      }
      return res;
    };
    engine.renderer.render();
  });
}

const PT = await runRenderer("pathtracer", false);
const PT_ENV = PT.textures.filter((t) => t.format === "rgba16float" && t.size[0] === 16 && t.size[1] === 8);
const PT_CDF = PT.textures.filter((t) => t.format === "rg32float" && t.size[0] === 17 && t.size[1] === 8);
check("2A_pathtracer_16x8", PT_ENV.length === 1 && PT_CDF.length === 1 && PT_ENV.every((t) => t.destroyed) && PT_CDF.every((t) => t.destroyed),
  `envCount=${PT_ENV.length} envDestroyed=${PT_ENV.filter((t) => t.destroyed).length} cdfCount=${PT_CDF.length} cdfDestroyed=${PT_CDF.filter((t) => t.destroyed).length}`);

const RAST = await runRenderer("rasterizer", true);
const RAST_ENV1 = RAST.textures.filter((t) => t.format === "rgba16float" && t.size[0] === 16 && t.size[1] === 8);
const RAST_CDF1 = RAST.textures.filter((t) => t.format === "rg32float" && t.size[0] === 17 && t.size[1] === 8);
const RAST_ENV2 = RAST.textures.filter((t) => t.format === "rgba16float" && t.size[0] === 8 && t.size[1] === 4);
const RAST_CDF2 = RAST.textures.filter((t) => t.format === "rg32float" && t.size[0] === 9 && t.size[1] === 4);
check("2B_rasterizer_swap_halt", RAST_ENV1.length === RAST_CDF1.length && RAST_ENV1.length >= 1 && RAST_ENV2.length === 1 && RAST_CDF2.length === 1
  && [...RAST_ENV1, ...RAST_ENV2, ...RAST_CDF1, ...RAST_CDF2].every((t) => t.destroyed),
  `env1=${RAST_ENV1.length}(d=${RAST_ENV1.filter((t) => t.destroyed).length}) env2=${RAST_ENV2.length}(d=${RAST_ENV2.filter((t) => t.destroyed).length}) cdf1=${RAST_CDF1.length}(d=${RAST_CDF1.filter((t) => t.destroyed).length}) cdf2=${RAST_CDF2.length}(d=${RAST_CDF2.filter((t) => t.destroyed).length})`);

// 2C. Direct EnvironmentMapWebGPU create -> reload -> destroy tracks every GPU texture & buffer
const ADAPTER = await GPU.requestAdapter();
const DEV = await ADAPTER.requestDevice();
const DIRECT = trackDevice(DEV);
const SCENE = new F.Scene();
SCENE.environmentMap = makeEnv(16, 8, 0.5);
const M1 = new envMapCtor(DEV, SCENE, "direct-mip", true);
const AFTER_CTOR = DIRECT.textures.length;
M1.loadHDRImage(makeEnv(8, 4, 0.25), false);
const LIVE_AFTER_RELOAD = DIRECT.textures.filter((t) => !t.destroyed).length;
M1.destroy();
const LEAKED_TEX = DIRECT.textures.filter((t) => !t.destroyed).length;
const LEAKED_BUF = DIRECT.buffers.filter((b) => !b.destroyed).length;
await DEV.queue.onSubmittedWorkDone(); DEV.destroy();
check("2C_direct_load_reload_destroy", AFTER_CTOR === 2 && LIVE_AFTER_RELOAD === 2 && LEAKED_TEX === 0 && LEAKED_BUF === 0,
  `afterCtor=${AFTER_CTOR} liveAfterReload=${LIVE_AFTER_RELOAD} leakedTex=${LEAKED_TEX} leakedBuf=${LEAKED_BUF}`);

console.log(`SUMMARY: ${failed === 0 ? "ALL PASS" : `${failed} FAILED`}`);
process.exit(failed ? 1 : 0);
