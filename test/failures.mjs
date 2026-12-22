// What the console says of a page without a picture, on stand-ins for the browser, after `bash ./build-script`: after an
// error of the device, a path tracer that doesn't compile or a lost device it names the failure, a device given up on
// purpose leaving no word.
const element = () => ({ style: {}, addEventListener() {}, removeEventListener() {} });
Object.assign(globalThis, { document: element(), addEventListener() {}, requestAnimationFrame() {},
  WebGL2RenderingContext: {}, GPUShaderStage: {} });
globalThis.window = globalThis;
const { FlexLight } = await import("../public/build/flexlight/flexlight.js");
let said;
console.error = (...words) => said = words.join(" ");
const check = (name, expected) => { console.log(`${name}: ${said}`); if (said !== expected) process.exit(1); said = undefined; };
// A renderer that asked for a device lost as given, compiling the path tracer early unless through ReSTIR
const start = async (lost, restir = true) => {
  const device = Object.assign(new EventTarget(), { lost, createShaderModule() {}, createPipelineLayout() {},
    createBindGroupLayout() {},
    createComputePipelineAsync: async () => { throw new Error("no entry point"); } });
  Object.defineProperty(globalThis, "navigator", { configurable: true,
    value: { gpu: { requestAdapter: async () => ({ requestDevice: async () => device }) } } });
  new FlexLight({ ...element(), getContext: () => ({}) }).config.restir = restir;
  await new Promise((resolve) => setTimeout(resolve, 0));
  return device;
};
await start(Promise.resolve({ reason: "unknown", message: "gone" }));
check("lost device", "The graphics device was lost, reload the page: gone");
await start(Promise.resolve({ reason: "destroyed", message: "" }));
check("destroyed device", undefined);
const device = await start(new Promise(() => {}));
device.dispatchEvent(Object.assign(new Event("uncapturederror"), { error: { message: "bad shader" } }));
check("error of the device", "WebGPU failed, the picture may stay black: bad shader");
await start(new Promise(() => {}), false);
check("path tracer", "The path tracer failed to compile: no entry point");
process.exit(0);
