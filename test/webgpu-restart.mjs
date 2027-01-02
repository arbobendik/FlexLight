// WebGPU RendererWGPU halt() + render() restart check, headless on Dawn after `bash ./build-script`:
// halting drops the GPUDevice and must clear antialiasingModule/antialiasing so fxaa/taa recreate on the new device.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
const SIZE = 32, PHASE_FRAMES = 3;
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

async function runCase(rendererType, antialiasing) {
  const row = Math.ceil(SIZE * 4 / 256) * 256, devices = [];
  let device, engine, gotTexture = false, phase = 0, count = 0, reading = Promise.resolve();
  const means = [[], []], errors = [[], []];
  let resolvePhase, phaseDone = new Promise((r) => { resolvePhase = r; });
  const context = { configure(c) { this.config = c; this.texture = undefined; }, unconfigure() {},
    getCurrentTexture() { gotTexture = true; return this.texture ??= device.createTexture({ size: [SIZE, SIZE], format: this.config.format, usage: this.config.usage | GPUTextureUsage.COPY_SRC }); } };
  const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  activeRaf = (cb) => { reading.then(() => device?.queue.onSubmittedWorkDone()).then(() => setTimeout(() => cb(0), 0)); };
  activeHook = (d) => {
    device = d; devices.push(d);
    const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue), submit = queue.submit.bind(queue);
    const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
    queue.writeBuffer = (b, o, data, s = 0, l) => data instanceof Float16Array
      ? writeBuffer(b, o, bytes(data), s * 2, l === undefined ? undefined : l * 2) : writeBuffer(b, o, data, s, l);
    queue.writeTexture = (t, data, layout, size) => writeTexture(t, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
    queue.submit = (commands) => {
      const result = submit(commands);
      if (!gotTexture || count >= PHASE_FRAMES) return result;
      gotTexture = false;
      const targetPhase = phase;
      const buffer = d.createBuffer({ size: row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
      const encoder = d.createCommandEncoder();
      encoder.copyTextureToBuffer({ texture: context.texture }, { buffer, bytesPerRow: row }, [SIZE, SIZE]);
      submit([encoder.finish()]);
      reading = reading.then(async () => {
        await buffer.mapAsync(GPUMapMode.READ);
        const raw = new Uint8Array(buffer.getMappedRange());
        let sum = 0;
        for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) {
          const i = y * row + x * 4;
          sum += (raw[i] + raw[i + 1] + raw[i + 2]) / 3;
        }
        buffer.unmap(); buffer.destroy();
        means[targetPhase].push(sum / (SIZE * SIZE));
        if (++count === PHASE_FRAMES) resolvePhase();
      });
      return result;
    };
    d.addEventListener("uncapturederror", (e) => { errors[phase].push(e.error.message); });
  };
  engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { temporal: false, restir: false, tonemapping: false, antialiasing, samplesPerPixel: 1, maxBounces: 1 });
  engine.scene.ambientLight = new F.Vector(1, 1, 1);
  if (rendererType === "rasterizer") engine.renderer = "rasterizer";
  engine.renderer.render();
  await phaseDone;
  engine.renderer.halt();
  await reading;
  await device.queue.onSubmittedWorkDone();
  await new Promise((r) => setTimeout(r, 20));
  phase = 1; count = 0; gotTexture = false;
  phaseDone = new Promise((r) => { resolvePhase = r; });
  engine.renderer.render();
  await phaseDone;
  engine.renderer.halt();
  await reading;
  await new Promise((r) => setTimeout(r, 20));
  for (const d of devices) { await d.queue.onSubmittedWorkDone(); d.destroy(); }
  return { before: means[0].at(-1), after: means[1].at(-1), beforeErrs: errors[0].length, afterErrs: errors[1].length };
}

let failures = 0;
for (const [rendererType, aa] of [["pathtracer", undefined], ["pathtracer", "fxaa"], ["pathtracer", "taa"], ["rasterizer", "fxaa"], ["rasterizer", "taa"]]) {
  const { before, after, beforeErrs, afterErrs } = await runCase(rendererType, aa);
  const ok = beforeErrs === 0 && afterErrs === 0 && before > 200 && after > 200 && Math.abs(after - before) <= 2;
  console.log(`${ok ? "PASS" : "FAIL"} ${rendererType} aa=${aa}: before=(mean=${before.toFixed(1)}, errs=${beforeErrs}) after=(mean=${after.toFixed(1)}, new_errs=${afterErrs})`);
  if (!ok) failures++;
}
process.exit(failures ? 1 : 0);
