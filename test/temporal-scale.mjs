// WebGPU PathTracer temporal shift world-space tolerance check, headless on Dawn after `bash ./build-script`:
// scaled meshes (1.0, 0.01, 0.005) must all preserve accumulated temporal history across 0.25px and 0.50px pans.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 32, STATIC_FRAMES = 20, TOTAL_FRAMES = STATIC_FRAMES + 2, MARGIN = 6;
const CAM_Z = 4, FOV = 60, PX_WORLD = 2 * CAM_Z * Math.tan(FOV * Math.PI / 360) / SIZE;
Object.assign(globalThis, globals);
const GPU = create([]);
let activeHook = null, activeRaf = (cb) => setTimeout(() => cb(0), 0);
Object.defineProperty(globalThis, "navigator", { value: { gpu: {
  requestAdapter: async () => {
    const adapter = await GPU.requestAdapter(), requestDevice = adapter.requestDevice.bind(adapter);
    adapter.requestDevice = async (desc) => { const d = await requestDevice(desc); activeHook?.(d); return d; };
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
function makeQuad(h) {
  return [[[-h, -h, 0, 0], [h, -h, 1, 0], [h, h, 1, 1]], [[-h, -h, 0, 0], [h, h, 1, 1], [-h, h, 0, 1]]]
    .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap(([, , u, v]) => [u, v])]);
}

async function runScale(scale) {
  const row = Math.ceil(SIZE * 16 / 256) * 256, stats = [], errors = [];
  let device, engine, accUint = null, uintCount = 0, gotTexture = false, done = false, reading = Promise.resolve(), resolveDone;
  const finished = new Promise((r) => { resolveDone = r; });
  const context = { configure(c) { this.config = c; this.texture = undefined; }, unconfigure() {},
    getCurrentTexture() { gotTexture = true; return this.texture ??= device.createTexture({ size: [SIZE, SIZE], format: this.config.format, usage: this.config.usage }); } };
  const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  activeRaf = (cb) => { reading.then(() => device?.queue.onSubmittedWorkDone()).then(() => { if (!done) setTimeout(() => cb(0), 0); }); };
  activeHook = (d) => {
    device = d;
    const createTexture = d.createTexture.bind(d);
    d.createTexture = (desc) => {
      const isUintArr = desc.format === "rgba32uint" && Array.isArray(desc.size) && desc.size[2] === 2;
      const tex = createTexture(isUintArr ? { ...desc, usage: desc.usage | GPUTextureUsage.COPY_SRC } : desc);
      if (isUintArr && ++uintCount === 2) accUint = tex;
      return tex;
    };
    const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue), submit = queue.submit.bind(queue);
    const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
    queue.writeBuffer = (b, o, data, s = 0, l) => data instanceof Float16Array
      ? writeBuffer(b, o, bytes(data), s * 2, l === undefined ? undefined : l * 2) : writeBuffer(b, o, data, s, l);
    queue.writeTexture = (t, data, layout, size) => writeTexture(t, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
    queue.submit = (commands) => {
      const result = submit(commands);
      if (!gotTexture || !accUint || done) return result;
      gotTexture = false;
      const buffer = d.createBuffer({ size: row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
      const encoder = d.createCommandEncoder();
      encoder.copyTextureToBuffer({ texture: accUint, origin: [0, 0, 0] }, { buffer, bytesPerRow: row }, [SIZE, SIZE, 1]);
      submit([encoder.finish()]);
      reading = reading.then(async () => {
        await buffer.mapAsync(GPUMapMode.READ);
        const raw = new Uint32Array(buffer.getMappedRange());
        let sum = 0, min = Infinity, max = 0, n = 0;
        for (let y = MARGIN; y < SIZE - MARGIN; y++) for (let x = MARGIN; x < SIZE - MARGIN; x++) {
          const c = raw[(y * row) / 4 + x * 4 + 3] >>> 16;
          sum += c; min = Math.min(min, c); max = Math.max(max, c); n++;
        }
        buffer.unmap(); buffer.destroy();
        const idx = stats.length;
        stats.push({ mean: sum / n, min, max });
        if (idx === STATIC_FRAMES - 1) engine.camera.position = new F.Vector(0.25 * PX_WORLD, 0, CAM_Z);
        else if (idx === STATIC_FRAMES) engine.camera.position = new F.Vector(0.50 * PX_WORLD, 0, CAM_Z);
        if (stats.length >= TOTAL_FRAMES) { done = true; engine.renderer.halt(); resolveDone(); }
      });
      return result;
    };
    d.addEventListener("uncapturederror", (e) => { errors.push(e.error.message); });
  };
  engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { temporal: true, restir: false, tonemapping: false, antialiasing: undefined, samplesPerPixel: 1, maxBounces: 1 });
  engine.camera.position = new F.Vector(0, 0, CAM_Z); engine.camera.direction = new F.Vector(0, 0); engine.camera.fov = FOV;
  engine.scene.ambientLight = new F.Vector(0, 0, 0);
  const mat = new F.Material(new F.Vector(0, 0, 0), new F.Vector(0.5, 0.5, 0.5), 1, 0, 0, 1);
  const inst = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: makeQuad(3 / scale), material: mat, label: `s_${scale}` }));
  inst.transform.scale(scale);
  engine.renderer.render();
  await finished; await device.queue.onSubmittedWorkDone(); device.destroy();
  return { s20: stats[STATIC_FRAMES - 1], p25: stats[STATIC_FRAMES], p50: stats[STATIC_FRAMES + 1], errors };
}

let failures = 0;
for (const scale of [1.0, 0.01, 0.005]) {
  const { s20, p25, p50, errors } = await runScale(scale);
  const ok = !errors.length && s20.min === 20 && p25.min >= 20 && p50.min >= 21;
  console.log(`${ok ? "PASS" : "FAIL"} scale=${scale}: static20=${s20.mean.toFixed(1)}[${s20.min},${s20.max}] pan0.25px=${p25.mean.toFixed(1)}[${p25.min},${p25.max}] pan0.50px=${p50.mean.toFixed(1)}[${p50.min},${p50.max}] errs=${errors.length}`);
  if (!ok) failures++;
}
process.exit(failures ? 1 : 0);
