// What the console says of a page without a picture, on stand-ins for the browser, after `bash ./build-script`: after an
// error of the device, a path tracer that doesn't compile or a lost device it names the failure, a device given up on
// purpose leaving no word, nor a WebGL2 context lost once its renderer has stopped. Of a context given back a new renderer
// draws, the old one's waiting frame drawing no more. A browser without WebGPU draws by
// WebGL2 and says so, also when a page asks for WebGPU. A page left draws no more and gives its device back once, also one
// left before that came; a page the browser keeps draws on by the same device when shown again. The path tracer's shader reads the environment map's size by SKY.
let frames = [], devices = 0, page = new EventTarget();
const element = () => ({ style: {}, addEventListener() {}, removeEventListener() {} });
Object.assign(globalThis, { document: element(), addEventListener(...listener) { page.addEventListener(...listener); }, removeEventListener(...listener) { page.removeEventListener(...listener); },
  requestAnimationFrame(frame) { frames.push(frame); }, WebGL2RenderingContext: {}, GPUShaderStage: {} });
globalThis.window = globalThis;
const { FlexLight } = await import("../public/build/flexlight/flexlight.js");
let said, shader;
console.warn = console.error = (...words) => said = words.join(" ");
const check = (name, expected) => { console.log(`${name}: ${said}`); if (said !== expected) process.exit(1); said = undefined; };
// A renderer that asked for a device lost as given, compiling the path tracer early unless through ReSTIR
const start = async (lost, restir = true) => {
  const device = Object.assign(new EventTarget(), { lost, createShaderModule({ code }) { shader = code; }, createPipelineLayout() {},
    createBindGroupLayout() {},
    createComputePipelineAsync: async () => { throw new Error("no entry point"); } });
  Object.defineProperty(globalThis, "navigator", { configurable: true,
    value: { gpu: { requestAdapter: async () => ({ requestDevice: async () => (devices++, device) }) } } });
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
// Whatever is asked of it is itself, a number where one is due
const anything = new Proxy(function () {}, { get: (_, name) => name === "then" ? undefined : name === Symbol.toPrimitive ? () => 1 : anything, apply: () => anything });
Object.assign(globalThis, { GPUBufferUsage: anything, GPUTextureUsage: anything, GPUMapMode: anything, GPUShaderStage: anything });
const turns = async (count) => { while (count--) { const due = frames; frames = []; due.forEach((frame) => frame()); await new Promise((resolve) => setTimeout(resolve, 2)); } };
for (const api of ["webgpu", "webgl2"]) for (const type of ["pathtracer", "rasterizer"]) for (const kept of [false, true]) for (const waiting of api === "webgpu" ? [false, true] : [false]) {
  let drawn = 0, destroyed = 0, asked = 0, grant;
  const own = { lost: new Promise(() => {}), queue: new Proxy({}, { get: (_, name) => name === "submit" ? () => drawn++ : anything }), destroy: () => destroyed++, createComputePipelineAsync: async () => anything };
  const device = new Proxy(own, { get: (_, name) => name === "then" ? undefined : own[name] ?? anything }), granted = new Promise((resolve) => grant = () => resolve(device));
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => ({ requestDevice: () => (asked++, granted) }) } } });
  const context = new Proxy({}, { get: (_, name) => name === "isContextLost" ? () => false : name.startsWith?.("draw") ? () => drawn++ : anything });
  const surface = () => Object.assign(new EventTarget(), { style: {}, width: 8, height: 8, clientWidth: 8, clientHeight: 8, getContext: () => context });
  document.createElement = surface, page = new EventTarget(), frames = [];
  const engine = new FlexLight(surface()), told = (name) => page.dispatchEvent(Object.assign(new Event(name), { persisted: kept }));
  engine.api = api, engine.renderer = type;
  if (!waiting) grant();
  engine.renderer.render();
  await turns(6);
  const before = drawn;
  told("pagehide");
  if (waiting) grant();
  await turns(6);
  const left = drawn, askedBefore = asked;
  told("pageshow");
  await turns(6);
  console.log(`${api} ${type} left ${waiting ? "waiting for its device" : "drawing"}, ${kept ? "kept" : "gone"}: ${before} draws before, ${left - before} after it left, ${drawn - left} shown again, device destroyed ${destroyed} times`);
  if (before > 0 === waiting || left !== before || drawn > left !== kept || destroyed !== Number(!kept && api === "webgpu") || asked !== askedBefore) process.exit(1);
}
if (!shader.includes("uniforms_uint.environment_map_size, SKY)")) console.log("FlexKernels names the environment map's size otherwise, SKY has no effect"), process.exit(1);
process.exit(0);
