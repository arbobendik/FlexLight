// What the console says of a page without a picture, on stand-ins for the browser, after `bash ./build-script`: after an
// error of the device, a path tracer that doesn't compile or a lost device it names the failure, a device given up on
// purpose leaving no word, nor a WebGL2 context lost once its renderer has stopped. Of a context given back a new renderer
// draws, the old one's waiting frame drawing no more. A browser without WebGPU draws by
// WebGL2 and says so, also when a page asks for WebGPU. The path tracer's shader reads the environment map's size by SKY.
let frames = [];
const element = () => ({ style: {}, addEventListener() {}, removeEventListener() {} });
Object.assign(globalThis, { document: element(), addEventListener() {}, removeEventListener() {},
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
    value: { gpu: { requestAdapter: async () => ({ requestDevice: async () => device }) } } });
  new FlexLight({ ...element(), getContext: () => ({}) }).config.restir = restir;
  await new Promise((resolve) => setTimeout(resolve, 0));
  return device;
};
Object.defineProperty(globalThis, "navigator", { configurable: true, value: {} });
const engine = new FlexLight(element());
check("no WebGPU", "This browser has no WebGPU, WebGL2 draws instead");
engine.api = "webgpu";
check(`webgpu asked for, ${engine.api} drawing`, "This browser has no WebGPU, WebGL2 draws instead");
if (engine.api !== "webgl2") process.exit(1);
// WebGL2's constants are read as zero, everything else is a function returning something
const gl = new Proxy({}, { get: (_, name) => name === name.toUpperCase() ? 0 : () => ({}) });
const canvas = Object.assign(new EventTarget(), { style: {}, getContext: () => gl }), drawing = new FlexLight(canvas);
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
drawing.renderer.halt();
canvas.dispatchEvent(new Event("webglcontextlost"));
check("lost context after the stop", undefined);
await start(Promise.resolve({ reason: "unknown", message: "gone" }));
check("lost device", "The graphics device was lost, reload the page: gone");
await start(Promise.resolve({ reason: "destroyed", message: "" }));
check("destroyed device", undefined);
const device = await start(new Promise(() => {}));
device.dispatchEvent(Object.assign(new Event("uncapturederror"), { error: { message: "bad shader" } }));
check("error of the device", "WebGPU failed, the picture may stay black: bad shader");
await start(new Promise(() => {}), false);
check("path tracer", "The path tracer failed to compile: no entry point");
if (!shader.includes("uniforms_uint.environment_map_size, SKY)")) console.log("FlexKernels names the environment map's size otherwise, SKY has no effect"), process.exit(1);
process.exit(0);
