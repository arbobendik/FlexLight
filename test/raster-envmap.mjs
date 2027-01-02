// WebGPU Rasterizer dynamic environmentMap update, headless on Dawn after `bash ./build-script`: assigning or
// swapping scene.environmentMap after the first frame must rebind the GPU environment texture instead of staying white.
import { create, globals } from "webgpu";

const SIZE = 16;
Object.assign(globalThis, globals);
const gpu = create([]);
let device, engine, stage = 0, submitted = 0, reading = Promise.resolve();
const row = Math.ceil(SIZE * 4 / 256) * 256;
const makeEnv = (r, g, b) => {
  const imageArray = new Float16Array(4 * 2 * 3);
  for (let i = 0; i < imageArray.length; i += 3) imageArray[i] = r / 255, imageArray[i + 1] = g / 255, imageArray[i + 2] = b / 255;
  return { imageArray, imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
};
const context = { configure(config) { this.config = config, this.texture = undefined; }, unconfigure() {},
  getCurrentTexture() { return this.texture ??= device.createTexture({ size: [canvas.width, canvas.height], format: this.config.format, usage: this.config.usage | GPUTextureUsage.COPY_SRC }); } };
const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
  addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
let bad = 0;
const approx = (a, b) => Math.abs(a - b) <= 0.02;
const checkRgb = (name, rgb, want) => {
  const ok = want.every((w, k) => approx(rgb[k], w));
  console.log(`${name}: ${ok ? "ok" : "WRONG"} rgb=[${rgb.map((v) => v.toFixed(4)).join(", ")}] want=[${want.join(", ")}]`);
  if (!ok) bad++;
};
const hookDevice = (d) => {
  const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue), submit = queue.submit.bind(queue);
  const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
  queue.writeBuffer = (buffer, offset, data, start = 0, length) => data instanceof Float16Array
    ? writeBuffer(buffer, offset, bytes(data), start * 2, length === undefined ? undefined : length * 2) : writeBuffer(buffer, offset, data, start, length);
  queue.writeTexture = (texture, data, layout, size) => writeTexture(texture, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
  queue.submit = (commands) => {
    const result = submit(commands);
    if (!context.texture || stage >= 3) return result;
    const n = ++submitted;
    const buffer = d.createBuffer({ size: row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
    const encoder = d.createCommandEncoder();
    encoder.copyTextureToBuffer({ texture: context.texture }, { buffer, bytesPerRow: row }, [SIZE, SIZE]);
    submit([encoder.finish()]);
    reading = reading.then(async () => {
      await buffer.mapAsync(GPUMapMode.READ);
      const data = new Uint8Array(buffer.getMappedRange()), rgb = [0, 0, 0];
      for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) for (let k = 0; k < 3; k++) rgb[k] += data[y * row + x * 4 + k] / 255;
      for (let k = 0; k < 3; k++) rgb[k] /= SIZE * SIZE;
      buffer.unmap(); buffer.destroy();
      if (stage === 0 && n === 2) {
        checkRgb("initialAmbient", rgb, [0, 0, 0]);
        engine.scene.environmentMap = makeEnv(0.8, 0.2, 0.1);
        stage = 1; submitted = 0;
      } else if (stage === 1 && n === 3) {
        checkRgb("afterFirstEnvMap", rgb, [0.8, 0.2, 0.1]);
        engine.scene.environmentMap = makeEnv(0.1, 0.2, 0.8);
        stage = 2; submitted = 0;
      } else if (stage === 2 && n === 3) {
        checkRgb("afterSecondEnvMap", rgb, [0.1, 0.2, 0.8]);
        stage = 3; engine.renderer.halt();
        process.exit(bad ? 1 : 0);
      }
    });
    return result;
  };
  d.addEventListener("uncapturederror", (e) => { console.error(e.error.message); process.exit(1); });
};
Object.defineProperty(globalThis, "navigator", { value: { gpu: {
  requestAdapter: async () => {
    const adapter = await gpu.requestAdapter(), requestDevice = adapter.requestDevice.bind(adapter);
    adapter.requestDevice = async (desc) => (hookDevice(device = await requestDevice(desc)), device);
    return adapter;
  },
  getPreferredCanvasFormat: () => "rgba8unorm"
} } });
globalThis.requestAnimationFrame = (cb) => { (device?.queue.onSubmittedWorkDone() ?? Promise.resolve()).then(() => setTimeout(() => cb(0), 0)); return 0; };
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
engine = new F.FlexLight(canvas);
Object.assign(engine.config, { temporal: false, tonemapping: false, antialiasing: undefined, samplesPerPixel: 1 });
engine.scene.ambientLight = new F.Vector(0, 0, 0);
engine.renderer = "rasterizer";
engine.renderer.render();
