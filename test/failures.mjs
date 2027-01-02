// What the console says of a page without a picture, on stand-ins for the browser, after `bash ./build-script`: after an
// error of the device, a path tracer that doesn't compile, a lost device or a card that answers no request it names the failure, a device given up on
// purpose leaving no word, nor a WebGL2 context lost once its renderer has stopped. Of a context given back a new renderer
// draws, the old one's waiting frame drawing no more. A browser without WebGPU draws by
// WebGL2 and says so, also when a page asks for WebGPU. The path tracer's shader reads the environment map's size by SKY.
let frames = [], devices = 0;
const element = () => ({ style: {}, addEventListener() {}, removeEventListener() {} });
Object.assign(globalThis, { document: element(), addEventListener() {}, removeEventListener() {},
  requestAnimationFrame(frame) { frames.push(frame); }, cancelAnimationFrame() {}, WebGL2RenderingContext: {}, GPUShaderStage: {} });
globalThis.window = globalThis;
const { FlexLight } = await import("../public/build/flexlight/flexlight.js");
let said, shader;
console.warn = console.error = (...words) => said = words.join(" ");
const check = (name, expected) => { console.log(`${name}: ${said}`); if (said !== expected) process.exit(1); said = undefined; };
// A renderer that asked for a device lost as given, compiling the path tracer early unless through ReSTIR
const start = async (lost, restir = true) => {
  const device = Object.assign(new EventTarget(), { lost, createShaderModule({ code }) { if (/^fn compute\(/m.test(code)) shader = code; }, createPipelineLayout() {},
    createBindGroupLayout() {},
    createComputePipelineAsync: async () => { throw new Error("no entry point"); } });
  Object.defineProperty(globalThis, "navigator", { configurable: true,
    value: { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => (devices++, device) }) } } });
  const engine = new FlexLight({ ...element(), getContext: () => ({}) });
  engine.config.restir = restir;
  await new Promise((resolve) => setTimeout(resolve, 0));
  return { device, engine };
};
Object.defineProperty(globalThis, "navigator", { configurable: true, value: {} });
const engine = new FlexLight(element());
check("no WebGPU", "This browser has no WebGPU, WebGL2 draws instead");
engine.api = "webgpu";
check(`webgpu asked for, ${engine.api} drawing`, "This browser has no WebGPU, WebGL2 draws instead");
if (engine.api !== "webgl2") process.exit(1);
// WebGL2's constants are read as zero, everything else is a function returning something, or nothing while the context is lost
let gone = false;
const gl = new Proxy({}, { get: (_, name) => name === "isContextLost" ? () => gone : name === name.toUpperCase() ? 0 : () => gone ? null : {} });
document.createElement = () => Object.assign(new EventTarget(), { style: {}, getContext: () => gl });
const canvas = document.createElement(), drawing = new FlexLight(canvas);
said = undefined;
frames = [];
drawing.renderer.render();
const old = frames[0], lost = new Event("webglcontextlost", { cancelable: true });
canvas.dispatchEvent(lost);
check("lost context", "The graphics device was lost, the picture comes back once the browser gives it back, else reload the page");
frames = [];
canvas.dispatchEvent(new Event("webglcontextrestored"));
old();
console.log(`context given back: asked for ${lost.defaultPrevented}, frames waiting ${frames.length}`);
if (!lost.defaultPrevented || frames.length !== 1) process.exit(1);
// So it does for a page that changes the renderer while the context is lost
gone = true;
canvas.dispatchEvent(new Event("webglcontextlost"));
drawing.renderer = "rasterizer";
gone = false;
frames = [];
canvas.dispatchEvent(new Event("webglcontextrestored"));
console.log(`changed while lost: ${drawing.rendererType}, frames waiting ${frames.length}`);
if (drawing.rendererType !== "rasterizer" || frames.length !== 1) process.exit(1);
said = undefined;
drawing.renderer.halt();
canvas.dispatchEvent(new Event("webglcontextlost"));
check("lost context after the stop", undefined);
await start(Promise.resolve({ reason: "unknown", message: "gone" }));
check("lost device", "The graphics device was lost, the picture comes back once the browser gives it back, else reload the page: gone");
// Asked for anew, but not again when that one is lost at once
console.log(`devices asked for: ${devices}`);
if (devices !== 2) process.exit(1);
await start(Promise.resolve({ reason: "destroyed", message: "" }));
check("destroyed device", undefined);
if (devices !== 3) process.exit(1);
// A page changed over from WebGPU loses the device it drew by along with its context, told of either first, and draws by WebGL2 again
for (const deviceFirst of [true, false]) {
  let lose;
  const { engine } = await start(new Promise((resolve) => lose = resolve));
  engine.api = "webgl2";
  engine.renderer.render();
  const told = [() => lose({ reason: "unknown", message: "gone" }), () => engine.canvas.dispatchEvent(new Event("webglcontextlost"))];
  gone = true;
  for (const tell of deviceFirst ? told : told.reverse()) tell(), await new Promise((resolve) => setTimeout(resolve, 0));
  gone = false;
  frames = [];
  engine.canvas.dispatchEvent(new Event("webglcontextrestored"));
  console.log(`changed over, the ${deviceFirst ? "device" : "context"} lost first: frames waiting ${frames.length}`);
  if (frames.length !== 1) process.exit(1);
}
const { device } = await start(new Promise(() => {}));
device.dispatchEvent(Object.assign(new Event("uncapturederror"), { error: { message: "bad shader" } }));
check("error of the device", "WebGPU failed, the picture may stay black: bad shader");
await start(new Promise(() => {}), false);
check("path tracer", "The path tracer failed to compile: no entry point");
// Requests for the adapter or its device that are never answered, and answered ones, the 10 s the page would wait gone at once
const waits = new Map(), { setTimeout: wait, clearTimeout: stop } = globalThis;
Object.assign(globalThis, { setTimeout: (f, ms = 0) => { const id = wait(f, ms); if (ms >= 1000) waits.set(id, f), stop(id); return id; }, clearTimeout: (id) => { waits.delete(id), stop(id); } });
const never = new Promise(() => {}), silent = "The graphics card doesn't answer, the picture comes once it does, else end the browser and start it again";
for (const [name, adapter, due] of [["adapter", never, silent], ["device", { limits: {}, requestDevice: () => never }, silent], ["answer", undefined, undefined]]) {
  if (adapter) Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => adapter } } }), new FlexLight({ ...element(), getContext: () => ({}) }), await new Promise((resolve) => wait(resolve, 0));
  else await start(new Promise(() => {}));
  waits.forEach((say) => say()), waits.clear();
  check(`${name} ${due ? "that never comes" : "of the card"}`, due);
}
// By SKY's value, which is worked out in the text already
if (!/uniforms_uint\.environment_map_size, (SKY|true|false)\)/.test(shader)) console.log("FlexKernels names the environment map's size otherwise, SKY has no effect"), process.exit(1);
process.exit(0);
