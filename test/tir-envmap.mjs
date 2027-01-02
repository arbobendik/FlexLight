// WebGPU Rasterizer TIR & env_map_sample vertical pole guards, headless on Dawn after `bash ./build-script`:
// TIR glass (front ior=0.5, tinted, exiting ior=1.5) must reflect sky matching PT, non-TIR must refract, poles stay finite.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 16, S45 = Math.SQRT1_2;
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
const makeQuad = (nx, ny, nz) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]]
  .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), nx, ny, nz, nx, ny, nz, nx, ny, nz, 0, 0, 0, 0, 0, 0]);
function make3BandEnv(w = 32, h = 16) {
  const img = new Float16Array(w * h * 3);
  for (let y = 0; y < h; y++) {
    const dirY = Math.sin((1 - 2 * (y + 0.5) / h) * Math.PI * 0.5);
    for (let x = 0; x < w; x++) {
      const o = (y * w + x) * 3;
      const [r, g, b] = dirY > 0.25 ? [0, 0.8, 0] : dirY < -0.25 ? [0, 0, 0.8] : x === 0 ? [0.9, 0, 0.9] : [0.9, 0.1, 0];
      img[o] = r / 255; img[o + 1] = g / 255; img[o + 2] = b / 255;
    }
  }
  return { imageArray: img, imageSize: new F.Vector(w, h), gamma: 1, exposure: 1 };
}
async function renderCase({ mode, frames, env, mat, n }) {
  let device, estimate, pending = 0, stopLoop = false, frame = 0, read = 0, nanCount = 0;
  const row = Math.ceil(SIZE * 16 / 256) * 256, sum = [0, 0, 0], ctr = [0, 0, 0];
  activeHook = (d) => {
    device = d;
    for (const fn of ["createComputePipeline", "createComputePipelineAsync"]) {
      const orig = d[fn].bind(d);
      d[fn] = (desc) => { const p = orig(desc); if (p instanceof Promise) { pending++; p.then(() => pending--, () => pending--); } return p; };
    }
    const createTex = d.createTexture.bind(d);
    d.createTexture = (desc) => {
      const size = ArrayBuffer.isView(desc.size) ? Array.from(desc.size) : desc.size;
      if (desc.format !== "rgba32float" || !Array.isArray(size) || (mode === "raster" ? size.length !== 2 : size[2] !== 2)) return createTex({ ...desc, size });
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
  engine.scene.ambientLight = BLACK; engine.scene.environmentMap = env;
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: makeQuad(n[0], n[1], n[2]), material: mat, label: "q" }));
  if (mode === "raster") engine.renderer = "rasterizer";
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
      const data = new Float32Array(buf.getMappedRange()), cIdx = (SIZE >> 1) * (row / 4) + (SIZE >> 1) * 4;
      for (let k = 0; k < 3; k++) ctr[k] += data[cIdx + k];
      for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) for (let k = 0; k < 3; k++) {
        const v = data[y * (row / 4) + x * 4 + k]; if (!Number.isFinite(v)) nanCount++; else sum[k] += v;
      }
      buf.unmap(); buf.destroy();
      if (++read >= frames) {
        stopLoop = true; engine.renderer.halt(); device.destroy();
        resolve({ mean: sum.map((s) => s / (frames * SIZE * SIZE)), ctr: ctr.map((s) => s / frames), nanCount });
      }
      return res;
    };
    engine.renderer.render();
  });
}

const ENV = make3BandEnv();
let failed = 0;
const fmt = (a) => `[${a.map((v) => v.toFixed(4)).join(", ")}]`, near = (a, b, tol = 0.02) => a.every((v, k) => Math.abs(v - b[k]) <= tol);
const check = (name, ok, detail) => { console.log(`${name}: ${ok ? "PASS" : "FAIL"} (${detail})`); if (!ok) failed++; };

const tirFrontR = await renderCase({ mode: "raster", frames: 4, env: ENV, mat: new F.Material(WHITE, BLACK, 0, 0, 1, 0.5), n: [0, S45, S45] });
const tirFrontP = await renderCase({ mode: "pt", frames: 8, env: ENV, mat: new F.Material(WHITE, BLACK, 0, 0, 1, 0.5), n: [0, S45, S45] });
check("tirFrontParity", tirFrontR.nanCount === 0 && tirFrontP.nanCount === 0 && near(tirFrontR.mean, [0, 0.8, 0]) && near(tirFrontR.mean, tirFrontP.mean), `raster=${fmt(tirFrontR.mean)} pt=${fmt(tirFrontP.mean)}`);
const tint = new F.Vector(0.2, 0.2, 0.2);
const tirTintR = await renderCase({ mode: "raster", frames: 4, env: ENV, mat: new F.Material(tint, BLACK, 0, 0, 1, 0.5), n: [0, S45, S45] });
const tirTintP = await renderCase({ mode: "pt", frames: 8, env: ENV, mat: new F.Material(tint, BLACK, 0, 0, 1, 0.5), n: [0, S45, S45] });
check("tirTintedParity", tirTintR.nanCount === 0 && tirTintP.nanCount === 0 && near(tirTintR.mean, [0, 0.8, 0]) && near(tirTintR.mean, tirTintP.mean), `raster=${fmt(tirTintR.mean)} pt=${fmt(tirTintP.mean)}`);
const tirExitR = await renderCase({ mode: "raster", frames: 4, env: ENV, mat: new F.Material(WHITE, BLACK, 0, 0, 1, 1.5), n: [0, -S45, -S45] });
check("tirExitRaster", tirExitR.nanCount === 0 && near(tirExitR.mean, [0, 0.8, 0]), `raster=${fmt(tirExitR.mean)}`);
const refrR = await renderCase({ mode: "raster", frames: 4, env: ENV, mat: new F.Material(WHITE, BLACK, 0, 0, 1, 1.5), n: [0, S45, S45] });
check("refractControl", refrR.nanCount === 0 && refrR.mean[2] > 0.6 && refrR.mean[0] < 0.05, `raster=${fmt(refrR.mean)}`);
for (const [label, n, want] of [["zenith", [0, S45, S45], [0, 0.8, 0]], ["nadir", [0, -S45, S45], [0, 0, 0.8]]]) {
  for (const mode of ["raster", "pt"]) {
    const r = await renderCase({ mode, frames: 4, env: ENV, mat: new F.Material(WHITE, BLACK, 0, 1, 0, 1.5), n });
    check(`${label}Pole_${mode}`, r.nanCount === 0 && near(r.mean, want), `mean=${fmt(r.mean)} nans=${r.nanCount}`);
  }
}
console.log(`SUMMARY: ${failed === 0 ? "ALL PASS" : `${failed} FAILED`}`);
process.exit(failed ? 1 : 0);
