// WebGPU PathTracer emissionPass sheen attenuation clamp, headless on Dawn after `bash ./build-script`:
// HDR sheen > 1 must clamp attenuation to [0, 1] (no negative emission, white-sky emitter ON >= OFF),
// negative sheen must not amplify emission, and coat-sheen bounce-back must stay bounded.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 16;
const ANG75 = 75 * Math.PI / 180, ANG40 = 40 * Math.PI / 180;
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
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });

const F = await import(BUNDLE);
const WHITE = new F.Vector(1, 1, 1), BLACK = new F.Vector(0, 0, 0);
const N75 = [0, Math.sin(ANG75), Math.cos(ANG75)];
const WHITE_ENV = { imageArray: new Float16Array(8 * 4 * 3).fill(1 / 255), imageSize: new F.Vector(8, 4), gamma: 1, exposure: 1 };
const makeQuad = (nx, ny, nz) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]]
  .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), nx, ny, nz, nx, ny, nz, nx, ny, nz, 0, 0, 0, 0, 0, 0]);

async function renderCase({ frames, sky, mat, n }) {
  let device, estimate, pending = 0, stopLoop = false, frame = 0, read = 0, nanCount = 0;
  const row = Math.ceil(SIZE * 16 / 256) * 256, sum = [0, 0, 0];
  const minVal = [Infinity, Infinity, Infinity], maxVal = [-Infinity, -Infinity, -Infinity];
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
  Object.assign(engine.config, { temporal: true, restir: false, antialiasing: undefined, samplesPerPixel: 1, maxBounces: 8 });
  engine.scene.ambientLight = BLACK;
  if (sky) engine.scene.environmentMap = sky;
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
        if (!Number.isFinite(v)) nanCount++;
        else { sum[k] += v; if (v < minVal[k]) minVal[k] = v; if (v > maxVal[k]) maxVal[k] = v; }
      }
      buf.unmap(); buf.destroy();
      if (++read >= frames) {
        stopLoop = true; engine.renderer.halt(); device.destroy();
        resolve({ mean: sum.map((s) => s / (frames * SIZE * SIZE)), minVal, maxVal, nanCount });
      }
      return res;
    };
    engine.renderer.render();
  });
}

let failed = 0;
const fmt = (a) => `[${a.map((v) => v.toFixed(4)).join(", ")}]`, near = (a, b, tol = 0.02) => a.every((v, k) => Math.abs(v - b[k]) <= tol);
const check = (name, ok, detail) => { console.log(`${name}: ${ok ? "PASS" : "FAIL"} (${detail})`); if (!ok) failed++; };

const rCtrl = await renderCase({ frames: 8, sky: null, n: N75,
  mat: () => Object.assign(new F.Material(BLACK, new F.Vector(0.8, 0.6, 0.4), 1, 0, 0, 1), { sheen: new F.Vector(0.5, 0.5, 0.5), sheenRoughness: 0.5 }) });
check("4A_ctrl_sheen05", rCtrl.nanCount === 0 && near(rCtrl.mean, [0.6369, 0.4777, 0.3185]) && rCtrl.minVal.every((v) => v > 0), `mean=${fmt(rCtrl.mean)} min=${fmt(rCtrl.minVal)}`);

const r4a = await renderCase({ frames: 8, sky: null, n: N75,
  mat: () => Object.assign(new F.Material(BLACK, new F.Vector(0.8, 0.6, 0.4), 1, 0, 0, 1), { sheen: new F.Vector(4, 4, 4), sheenRoughness: 0.5 }) });
check("4A_hdr_sheen40", r4a.nanCount === 0 && r4a.minVal.every((v) => v >= -1e-6) && r4a.mean.every((v) => v >= 0 && v <= 0.01), `mean=${fmt(r4a.mean)} min=${fmt(r4a.minVal)}`);

const r4bOff = await renderCase({ frames: 16, sky: WHITE_ENV, n: N75,
  mat: () => Object.assign(new F.Material(BLACK, BLACK, 1, 0, 0, 1), { sheen: new F.Vector(4, 4, 4), sheenRoughness: 0.5 }) });
const r4bOn = await renderCase({ frames: 16, sky: WHITE_ENV, n: N75,
  mat: () => Object.assign(new F.Material(BLACK, new F.Vector(2.0, 1.5, 1.0), 1, 0, 0, 1), { sheen: new F.Vector(4, 4, 4), sheenRoughness: 0.5 }) });
check("4B_whiteSky_emitOnVsOff", r4bOn.nanCount === 0 && r4bOn.minVal.every((v) => v >= -1e-6) && r4bOn.mean.every((v, k) => v >= r4bOff.mean[k] - 0.15),
  `off=${fmt(r4bOff.mean)} on=${fmt(r4bOn.mean)} onMin=${fmt(r4bOn.minVal)}`);

const rNeg = await renderCase({ frames: 8, sky: null, n: N75,
  mat: () => Object.assign(new F.Material(BLACK, new F.Vector(0.5, 0.5, 0.5), 1, 0, 0, 1), { sheen: new F.Vector(0.5, -2.0, 0.5), sheenRoughness: 0.5 }) });
check("4C_negSheen_guard", rNeg.nanCount === 0 && rNeg.maxVal[1] <= 0.51 && near([rNeg.mean[1]], [0.5]), `mean=${fmt(rNeg.mean)} max=${fmt(rNeg.maxVal)}`);

const rCoat = await renderCase({ frames: 8, sky: null, n: [0, 0, 1],
  mat: () => Object.assign(new F.Material(BLACK, WHITE, 1, 0, 0, 1), { coat: 1, coatRoughness: 0.03, coatIor: 3.5, coatNormal: new F.Vector(0, Math.sin(ANG40), Math.cos(ANG40)), sheen: new F.Vector(8, 8, 8), sheenRoughness: 0.5 }) });
check("4D_coatSheen_bounce", rCoat.nanCount === 0 && rCoat.minVal.every((v) => v >= -1e-6) && rCoat.maxVal.every((v) => v <= 1.0), `mean=${fmt(rCoat.mean)} max=${fmt(rCoat.maxVal)}`);

console.log(`SUMMARY: ${failed === 0 ? "ALL PASS" : `${failed} FAILED`}`);
process.exit(failed ? 1 : 0);
