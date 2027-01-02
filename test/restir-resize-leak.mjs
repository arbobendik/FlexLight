// WebGPU ReSTIR & sized-resource leak check, headless on Dawn after `bash ./build-script`:
// verifies 3 canvas resizes and halt() destroy all nested restirResources (reservoirs 3D texture,
// shiftQueue buffer), pairing texture, temporal/shared sized resources, and AA resources with 0 errors.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZES = [32, 40, 48, 56];
Object.assign(globalThis, globals);
const GPU = create([]);
let activeHook = null, activeRaf = (cb) => setTimeout(() => cb(0), 0);
const RESIZE_LISTENERS = new Set();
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
globalThis.addEventListener = (type, fn) => { if (type === "resize") RESIZE_LISTENERS.add(fn); };
globalThis.removeEventListener = (type, fn) => { if (type === "resize") RESIZE_LISTENERS.delete(fn); };
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });

const F = await import(BUNDLE);

function trackDevice(d) {
  const textures = [], buffers = [], errors = [];
  const createTex = d.createTexture.bind(d), createBuf = d.createBuffer.bind(d);
  d.createTexture = (desc) => {
    const size = ArrayBuffer.isView(desc.size) ? Array.from(desc.size) : Array.isArray(desc.size) ? [...desc.size] : [desc.size.width, desc.size.height ?? 1, desc.size.depthOrArrayLayers ?? 1];
    const tex = createTex({ ...desc, size });
    const rec = { format: desc.format, size, usage: desc.usage, destroyed: false, canvas: Boolean(desc._canvas) };
    const origDestroy = tex.destroy.bind(tex);
    tex.destroy = () => { rec.destroyed = true; return origDestroy(); };
    textures.push(rec); return tex;
  };
  d.createBuffer = (desc) => {
    const buf = createBuf(desc), rec = { size: desc.size, usage: desc.usage, destroyed: false };
    const origDestroy = buf.destroy.bind(buf);
    buf.destroy = () => { rec.destroyed = true; return origDestroy(); };
    buffers.push(rec); return buf;
  };
  const q = d.queue, wb = q.writeBuffer.bind(q), wt = q.writeTexture.bind(q);
  const bytes = (x) => x instanceof Float16Array ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength) : x;
  q.writeBuffer = (b, o, x, s = 0, l) => x instanceof Float16Array ? wb(b, o, bytes(x), s * 2, l === undefined ? undefined : l * 2) : wb(b, o, x, s, l);
  q.writeTexture = (t, x, layout, size) => wt(t, bytes(x), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
  d.addEventListener("uncapturederror", (e) => { errors.push(e.error.message); });
  return { textures, buffers, errors };
}

let failed = 0;
function check(name, ok, detail) { console.log(`${name}: ${ok ? "PASS" : "FAIL"} (${detail})`); if (!ok) failed++; }

async function runResizeCase(rendererType, cfg) {
  let device, tracked, stopLoop = false, step = 0, beforeHalt = null;
  RESIZE_LISTENERS.clear();
  activeHook = (d) => { device = d; tracked = trackDevice(d); };
  activeRaf = (cb) => { if (!stopLoop) (device?.queue.onSubmittedWorkDone() ?? Promise.resolve()).then(() => { if (!stopLoop) setTimeout(() => cb(0), 0); }); };
  const canvas = { clientWidth: SIZES[0], clientHeight: SIZES[0], width: SIZES[0], height: SIZES[0], style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  const context = { configure(c) { this.config = c; this.texture?.destroy(); this.texture = undefined; this.w = this.h = 0; }, unconfigure() {},
    getCurrentTexture() {
      const w = Math.max(1, canvas.width), h = Math.max(1, canvas.height);
      if (!this.texture || this.w !== w || this.h !== h) {
        this.texture?.destroy(); this.w = w; this.h = h;
        this.texture = device.createTexture({ size: [w, h], format: this.config.format, usage: this.config.usage, _canvas: true });
      }
      return this.texture;
    } };
  const engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { samplesPerPixel: 1, maxBounces: 1, ...cfg });
  if (rendererType === "rasterizer") engine.renderer = "rasterizer";
  const snap = () => {
    const isReservoir = (t) => t.format === "rgba32uint" && (t.size[2] === 19 || t.size[2] === 20);
    const isShift = (b) => (b.usage & GPUBufferUsage.INDIRECT) !== 0;
    const isPairing = (t) => t.format === "rg8sint" && t.size[0] === 254;
    const isSizedTex = (t) => !t.canvas && SIZES.includes(t.size[0]) && t.size[0] === t.size[1];
    const priorSizes = new Set(SIZES.slice(0, -1));
    return {
      resCreated: tracked.textures.filter(isReservoir).length, resLive: tracked.textures.filter((t) => isReservoir(t) && !t.destroyed).length,
      shiftCreated: tracked.buffers.filter(isShift).length, shiftLive: tracked.buffers.filter((b) => isShift(b) && !b.destroyed).length,
      pairCreated: tracked.textures.filter(isPairing).length, pairLive: tracked.textures.filter((t) => isPairing(t) && !t.destroyed).length,
      priorTexLive: tracked.textures.filter((t) => isSizedTex(t) && priorSizes.has(t.size[0]) && !t.destroyed).length,
      allSizedTexLive: tracked.textures.filter((t) => isSizedTex(t) && !t.destroyed).length,
      sizedBufLive: tracked.buffers.filter((b) => !b.destroyed && SIZES.some((s) => b.size === s * s * 4 || b.size === s * s * 8)).length,
    };
  };
  return await new Promise((resolve) => {
    const orig = engine.renderer.renderFrame.bind(engine.renderer);
    engine.renderer.renderFrame = (...args) => {
      const res = orig(...args);
      step++;
      if (step < SIZES.length) {
        canvas.clientWidth = canvas.clientHeight = SIZES[step];
        for (const fn of RESIZE_LISTENERS) fn();
        return res;
      }
      stopLoop = true;
      beforeHalt = snap();
      engine.renderer.halt();
      context.texture?.destroy();
      const afterHalt = snap();
      device.queue.onSubmittedWorkDone().then(() => { const errs = [...tracked.errors]; device.destroy(); resolve({ beforeHalt, afterHalt, errs }); });
      return res;
    };
    engine.renderer.render();
  });
}

const PT = await runResizeCase("pathtracer", { restir: true, temporal: true, antialiasing: "fxaa" });
check("pt_restir_3resizes", PT.beforeHalt.resCreated === 4 && PT.beforeHalt.resLive === 1 && PT.beforeHalt.shiftCreated === 4 && PT.beforeHalt.shiftLive === 1 && PT.beforeHalt.priorTexLive === 0 && PT.errs.length === 0,
  `res=${PT.beforeHalt.resLive}/${PT.beforeHalt.resCreated} shift=${PT.beforeHalt.shiftLive}/${PT.beforeHalt.shiftCreated} priorTexLive=${PT.beforeHalt.priorTexLive} errs=${PT.errs.length}`);
check("pt_restir_halt", PT.afterHalt.resLive === 0 && PT.afterHalt.shiftLive === 0 && PT.afterHalt.pairLive === 0 && PT.afterHalt.allSizedTexLive === 0 && PT.afterHalt.sizedBufLive === 0 && PT.errs.length === 0,
  `resLive=${PT.afterHalt.resLive} shiftLive=${PT.afterHalt.shiftLive} pairLive=${PT.afterHalt.pairLive} sizedTexLive=${PT.afterHalt.allSizedTexLive} sizedBufLive=${PT.afterHalt.sizedBufLive} errs=${PT.errs.length}`);

const RAST = await runResizeCase("rasterizer", { restir: false, temporal: false, antialiasing: "fxaa" });
check("rasterizer_3resizes_halt", RAST.beforeHalt.priorTexLive === 0 && RAST.afterHalt.allSizedTexLive === 0 && RAST.afterHalt.sizedBufLive === 0 && RAST.errs.length === 0,
  `priorTexLive=${RAST.beforeHalt.priorTexLive} haltTexLive=${RAST.afterHalt.allSizedTexLive} haltBufLive=${RAST.afterHalt.sizedBufLive} errs=${RAST.errs.length}`);

console.log(`SUMMARY: ${failed === 0 ? "ALL PASS" : `${failed} FAILED`}`);
process.exit(failed ? 1 : 0);
