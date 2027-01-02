// WebGPU TAA first-frame readback, headless on Dawn after `bash ./build-script`: TAA.renderFrame must upload
// taaParams with the current frameIndex before advancing it, so frames 1..10 of a white scene all render white.
import { create, globals } from "webgpu";

const SIZE = 16, FRAMES = 10, MODE = process.argv[2] ?? "pathtracer";
Object.assign(globalThis, globals);
const gpu = create([]);
let device, engine;
const row = Math.ceil(SIZE * 4 / 256) * 256, means = [];
let reading = Promise.resolve();
const context = { configure(config) { this.config = config, this.texture = undefined; }, unconfigure() {},
  getCurrentTexture() { return this.texture ??= device.createTexture({ size: [canvas.width, canvas.height], format: this.config.format, usage: this.config.usage | GPUTextureUsage.COPY_SRC }); } };
const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
  addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
const hookDevice = (d) => {
  const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue), submit = queue.submit.bind(queue);
  const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
  queue.writeBuffer = (buffer, offset, data, start = 0, length) => data instanceof Float16Array
    ? writeBuffer(buffer, offset, bytes(data), start * 2, length === undefined ? undefined : length * 2) : writeBuffer(buffer, offset, data, start, length);
  queue.writeTexture = (texture, data, layout, size) => writeTexture(texture, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
  queue.submit = (commands) => {
    const result = submit(commands);
    if (!context.texture || means.length >= FRAMES) return result;
    const buffer = d.createBuffer({ size: row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
    const encoder = d.createCommandEncoder();
    encoder.copyTextureToBuffer({ texture: context.texture }, { buffer, bytesPerRow: row }, [SIZE, SIZE]);
    submit([encoder.finish()]);
    reading = reading.then(async () => {
      await buffer.mapAsync(GPUMapMode.READ);
      const data = new Uint8Array(buffer.getMappedRange());
      let sum = 0;
      for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) {
        const i = y * row + x * 4;
        sum += (data[i] + data[i + 1] + data[i + 2]) / 765;
      }
      means.push(sum / (SIZE * SIZE));
      buffer.unmap(); buffer.destroy();
      if (means.length === FRAMES) {
        engine.renderer.halt();
        const ok = means.every((m) => m > 0.9);
        console.log(`${MODE} TAA frames 1..${FRAMES}: [${means.map((m) => m.toFixed(4)).join(", ")}] (${ok ? "ok" : "WRONG"})`);
        process.exit(ok ? 0 : 1);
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
Object.assign(engine.config, { temporal: MODE === "temporal", restir: false, tonemapping: false, antialiasing: "taa", samplesPerPixel: 1, maxBounces: 1 });
engine.scene.ambientLight = new F.Vector(1, 1, 1);
if (MODE === "rasterizer") engine.renderer = "rasterizer";
engine.renderer.render();
