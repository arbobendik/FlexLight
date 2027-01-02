// WebGPU PathTracer emissionPass single-pass Beer-Lambert coat tint, headless on Dawn after `bash ./build-script`:
// checks 0 deg non-binary tint, 70 deg grazing tint, coatTint<=0 NaN guard, and coat+sheen bounce-back.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 16;
const ANG70 = 70 * Math.PI / 180;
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
globalThis.requestAnimationFrame = (cb) => { activeRaf(cb); return 0; };
globalThis.cancelAnimationFrame = () => {};
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });

const F = await import(BUNDLE);
const WHITE = new F.Vector(1, 1, 1), BLACK = new F.Vector(0, 0, 0);
const N0 = [0, 0, 1], N70 = [0, Math.sin(ANG70), Math.cos(ANG70)];
function makeQuad(nx, ny, nz) {
  return [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]]
    .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), nx, ny, nz, nx, ny, nz, nx, ny, nz, 0, 0, 0, 0, 0, 0]);
}

async function renderCase({ frames, mat, n }) {
  let device, estimate, pending = 0, stopLoop = false, frame = 0, read = 0, nanCount = 0;
  const row = Math.ceil(SIZE * 16 / 256) * 256, sum = [0, 0, 0];
  activeHook = (d) => {
    device = d;
    for (const fn of ["createComputePipeline", "createComputePipelineAsync"]) {
      const orig = d[fn].bind(d);
      d[fn] = (desc) => { const p = orig(desc); if (p instanceof Promise) { pending++; p.then(() => pending--, () => pending--); } return p; };
    }
    const createTex = d.createTexture.bind(d);
    d.createTexture = (desc) => {
      const size = ArrayBuffer.isView(desc.size) ? Array.from(desc.size) : desc.size;
      if (desc.format !== "rgba32float" || !Array.isArray(size) || size[2] !== 2) return createTex({ ...desc, size });
      return estimate = createTex({ ...desc, size, usage: desc.usage | GPUTextureUsage.COPY_SRC });
    };
    const q = d.queue, wb = q.writeBuffer.bind(q), wt = q.writeTexture.bind(q);
    const bytes = (x) => x instanceof Float16Array ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength) : x;
    q.writeBuffer = (b, o, x, s = 0, l) => x instanceof Float16Array ? wb(b, o, bytes(x), s * 2, l === undefined ? undefined : l * 2) : wb(b, o, x, s, l);
    q.writeTexture = (t, x, layout, size) => wt(t, bytes(x), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
    d.addEventListener("uncapturederror", (e) => { console.error("GPU error:", e.error.message); process.exit(1); });
  };
  activeRaf = (cb) => { if (!stopLoop) (device?.queue.onSubmittedWorkDone() ?? Promise.resolve()).then(() => { if (!stopLoop) setTimeout(() => cb(0), 0); }); };
  const context = { configure(c) { this.config = c; this.texture = undefined; }, unconfigure() {},
    getCurrentTexture() { return this.texture ??= device.createTexture({ size: [SIZE, SIZE], format: this.config.format, usage: this.config.usage }); } };
  const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  const engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { temporal: true, restir: false, antialiasing: undefined, samplesPerPixel: 1, maxBounces: 4 });
  engine.scene.ambientLight = BLACK;
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: makeQuad(n[0], n[1], n[2]), material: mat(), label: "q" }));
  engine.camera.position = new F.Vector(0, 0, 3); engine.camera.direction = new F.Vector(0, 0); engine.camera.fov = 1;
  return await new Promise((resolve) => {
    const orig = engine.renderer.renderFrame.bind(engine.renderer);
    engine.renderer.renderFrame = async (...args) => {
      if (frame >= frames) return;
      const res = orig(...args);
      if (pending > 0 || !estimate) return res;
      const buf = device.createBuffer({ size: row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
      const enc = device.createCommandEncoder();
      enc.copyTextureToBuffer({ texture: estimate }, { buffer: buf, bytesPerRow: row }, [SIZE, SIZE, 1]);
      device.queue.submit([enc.finish()]); frame++;
      await buf.mapAsync(GPUMapMode.READ);
      const data = new Float32Array(buf.getMappedRange());
      for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) for (let k = 0; k < 3; k++) {
        const v = data[y * (row / 4) + x * 4 + k];
        if (!Number.isFinite(v)) nanCount++; else sum[k] += v;
      }
      buf.unmap(); buf.destroy();
      if (++read >= frames) {
        stopLoop = true; engine.renderer.halt(); device.destroy();
        resolve({ mean: sum.map((s) => s / (frames * SIZE * SIZE)), nanCount });
      }
      return res;
    };
    engine.renderer.render();
  });
}

let failed = 0;
function fmt(a) { return `[${a.map((v) => v.toFixed(4)).join(", ")}]`; }
function near(a, b, tol = 0.005) { return a.every((v, k) => Number.isFinite(v) && Math.abs(v - b[k]) <= tol); }
function check(name, ok, detail) { console.log(`${name}: ${ok ? "PASS" : "FAIL"} (${detail})`); if (!ok) failed++; }

const R_0DEG = await renderCase({ frames: 4, n: N0,
  mat: () => Object.assign(new F.Material(BLACK, WHITE, 1, 0, 0, 1), { coat: 1, coatRoughness: 0, coatIor: 1.5, coatTint: new F.Vector(0.04, 0.25, 0.64) }) });
check("1A_0deg_nonbinary", R_0DEG.nanCount === 0 && near(R_0DEG.mean, [0.1920, 0.4800, 0.7680]), `mean=${fmt(R_0DEG.mean)} want=[0.1920, 0.4800, 0.7680] nan=${R_0DEG.nanCount}`);

const R_70DEG = await renderCase({ frames: 4, n: N70,
  mat: () => Object.assign(new F.Material(BLACK, WHITE, 1, 0, 0, 1), { coat: 1, coatRoughness: 0, coatIor: 1.5, coatTint: new F.Vector(0.25, 0.25, 0.25) }) });
check("1B_70deg_grazing", R_70DEG.nanCount === 0 && near(R_70DEG.mean, [0.3407, 0.3407, 0.3407]), `mean=${fmt(R_70DEG.mean)} want=[0.3407, 0.3407, 0.3407] nan=${R_70DEG.nanCount}`);

const R_ZERO = await renderCase({ frames: 4, n: N0,
  mat: () => Object.assign(new F.Material(BLACK, WHITE, 1, 0, 0, 1), { coat: 1, coatRoughness: 0, coatIor: 1.5, coatTint: new F.Vector(0, -0.5, 0.25) }) });
check("1C_zero_neg_guard", R_ZERO.nanCount === 0 && near(R_ZERO.mean, [0.0000, 0.0000, 0.4800]), `mean=${fmt(R_ZERO.mean)} want=[0.0000, 0.0000, 0.4800] nan=${R_ZERO.nanCount}`);

const R_SHEEN = await renderCase({ frames: 4, n: N0,
  mat: () => Object.assign(new F.Material(BLACK, WHITE, 1, 0, 0, 1), { coat: 1, coatRoughness: 0, coatIor: 1.5, coatTint: new F.Vector(0.04, 0.25, 0.64), sheen: new F.Vector(0.5, 0.5, 0.5), sheenRoughness: 0.5 }) });
const RATIO_OK = R_SHEEN.mean[2] > 0.5 && Math.abs(R_SHEEN.mean[0] / R_SHEEN.mean[2] - 0.25) < 0.005 && Math.abs(R_SHEEN.mean[1] / R_SHEEN.mean[2] - 0.625) < 0.005;
check("1D_coat_sheen_combo", R_SHEEN.nanCount === 0 && RATIO_OK, `mean=${fmt(R_SHEEN.mean)} ratios=[${(R_SHEEN.mean[0] / R_SHEEN.mean[2]).toFixed(4)}, ${(R_SHEEN.mean[1] / R_SHEEN.mean[2]).toFixed(4)}] nan=${R_SHEEN.nanCount}`);

console.log(`SUMMARY: ${failed === 0 ? "ALL PASS" : `${failed} FAILED`}`);
process.exit(failed ? 1 : 0);
