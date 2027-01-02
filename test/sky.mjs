// Which path tracer draws which frame, on a stand-in for the graphics device that finishes a compile when told to, after
// `bash ./build-script`. A scene without an environment map never compiles the one with a sky, however long it draws. One that
// expects a map, or has it at the start, compiles that one alone. One whose map comes after the first compile but before the
// first frame shows it from that frame on. One given a map while it draws goes on without the sky, no
// frame held back, until the other one has compiled, and one whose map is taken away shows none from the next picture on. In
// every frame the size the shaders read is that of the map bound, and a sky is shown only by the path tracer that samples it.
// A scene without a point light compiles the path tracer without them alone, and draws by it on until the one with them has compiled
// once it gets one, back once it loses it.
const constants = new Proxy({}, { get: () => 1 }), tick = () => new Promise((resolve) => setTimeout(resolve, 5));
const any = () => new Proxy(() => {}, { get: (_, key) => key === "then" ? undefined : any(), apply: () => any() });
const element = () => ({ style: {}, addEventListener() {}, removeEventListener() {} });
Object.assign(globalThis, { document: element(), addEventListener() {}, removeEventListener() {}, WebGL2RenderingContext: constants,
  GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants, GPUMapMode: constants });
globalThis.window = globalThis;
console.log = () => {};
const { FlexLight, PointLight, Vector } = await import("../public/build/flexlight/flexlight.js");
let now = 0, waiting = [], compiles, frames, averages;
performance.now = () => now;
globalThis.requestAnimationFrame = (callback) => waiting.push(callback);
const texture = ({ size, format }) => { const [x, y, layers] = size; if (format === "rgba32float" && layers === 2) averages++;
  return { createView: () => ({ size: [x, y] }), destroy() {} }; };
const lamp = () => new PointLight(new Vector(0, 9, 0), new Vector(1, 1, 1), 5, 1);
const start = async (prepare = () => {}, loaded = () => {}, lamps = [lamp()]) => {
  [compiles, frames, averages, waiting] = [[], [], 0, []];
  let shown, bound, drawing;
  const pass = new Proxy({}, { get: (_, key) => (value) => { if (key === "setPipeline" && typeof value.sky === "number") drawing = value; } });
  const device = new Proxy(Object.assign(new EventTarget(), { limits: {}, lost: new Promise(() => {}), createTexture: texture,
    createComputePipelineAsync: ({ compute }) => new Promise((resolve) => compiles.push({ sky: compute.constants.SKY, lamps: compute.constants.LAMPS, finish: () => resolve({ sky: compute.constants.SKY, lamps: compute.constants.LAMPS }) })),
    createBindGroup({ label, entries }) { if (label === "bind group for compute texture pass") bound = entries[2].resource.size; },
    createCommandEncoder: () => ({ clearBuffer() {}, beginRenderPass: () => pass, beginComputePass: () => pass, finish() {} }),
    queue: { writeTexture() {}, writeBuffer(_, __, data) { if (data instanceof Uint32Array && data.length >= 14) shown = [data[8], data[9]]; },
      submit() { frames.push({ sky: drawing.sky, lamps: drawing.lamps, shown, bound }); } } }), { get: (target, key) => {
    const value = target[key] ?? (key === "then" ? undefined : any()); return typeof value === "function" && key in EventTarget.prototype ? value.bind(target) : value; } });
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } });
  const context = { configure() {}, getCurrentTexture: () => texture({ size: [8, 8] }) };
  const engine = new FlexLight({ ...element(), clientWidth: 8, clientHeight: 8, getRootNode: () => document, getContext: () => context });
  engine.config.temporal = true;
  prepare(engine.scene);
  lamps.forEach((light) => engine.scene.addPointLight(light));
  await tick();
  loaded(engine.scene);
  engine.renderer.render();
  await tick();
  return engine;
};
// Draws for as many milliseconds as given, a frame each 100, and counts the frames
const draw = async (ms) => { const before = frames.length;
  for (const end = now + ms; now < end; now += 100) { waiting.splice(0).forEach((callback) => callback()); await tick(); }
  return frames.length - before; };
const finish = async () => { compiles.forEach(({ finish }) => finish()); await tick(); };
const map = (x, y) => ({ imageArray: new Float16Array(x * y * 3).fill(1), imageSize: new Vector(x, y), gamma: 1, exposure: 1 });
let failed = false;
const check = (name, got, due) => { [got, due] = [got, due].map((x) => JSON.stringify(x)); console.info(`${got === due ? "ok " : "BAD"} ${name}: ${got}${got === due ? "" : `, due ${due}`}`); failed ||= got !== due; };
const compiled = () => compiles.map(({ sky }) => sky);
// The path tracer and the map's size of each run of equal frames
const drawn = () => frames.map(({ sky, shown }) => `${sky ? "sky" : "none"} ${shown.join("x")}`).filter((frame, i, all) => frame !== all[i - 1]);
const whole = (name) => check(`${name}, frames whose size isn't the bound map's or that show a sky they don't sample`,
  frames.filter(({ sky, shown, bound }) => shown[0] > 1 && !sky || (shown[0] > 1 || sky) && String(shown) !== String(bound)).length, 0);

await start(); await finish(); await draw(20000); await finish(); await draw(500);
check("no sky, compiled", compiled(), [0]), check("no sky, drawn", drawn(), ["none 1x1"]), whole("no sky");

let engine = await start((scene) => { scene.environmentMap = map(4, 2); }); await finish(); await draw(500);
check("sky at once, compiled", compiled(), [1]), check("sky at once, drawn", drawn(), ["sky 4x2"]), whole("sky at once");
engine.scene.environmentMap = map(1, 1); await draw(1000); await finish(); await draw(1000);
check("sky taken away, compiled", compiled(), [1, 0]), check("sky taken away, drawn", drawn(), ["sky 4x2", "sky 1x1", "none 1x1"]), whole("sky taken away");

await start(undefined, (scene) => { scene.environmentMap = map(4, 2); }); await finish(); await draw(500);
check("sky before the first frame, compiled", compiled(), [0, 1]), check("sky before the first frame, drawn", drawn(), ["sky 4x2"]), whole("sky before the first frame");

engine = await start((scene) => { scene.expectsEnvironmentMap = true; }); await finish(); await draw(2000);
engine.scene.environmentMap = map(4, 2); await draw(1000);
check("sky expected, compiled", compiled(), [1]), check("sky expected, drawn", drawn(), ["sky 1x1", "sky 4x2"]), whole("sky expected");

engine = await start((scene) => { scene.expectsEnvironmentMap = true; }); await finish(); await draw(500);
engine.scene.expectsEnvironmentMap = false; await draw(500); await finish(); await draw(500);
check("sky failed to load, compiled", compiled(), [1, 0]), check("sky failed to load, drawn", drawn(), ["sky 1x1", "none 1x1"]), whole("sky failed to load");

engine = await start(); await finish(); await draw(2000);
engine.scene.environmentMap = map(4, 2);
const [held, before] = [await draw(1000), averages]; await finish(); await draw(1000);
check("sky after 2 s, compiled", compiled(), [0, 1]), check("sky after 2 s, drawn", drawn(), ["none 1x1", "sky 4x2"]), whole("sky after 2 s");
check("sky after 2 s, frames drawn in the 1 s of the compile", held, 10), check("sky after 2 s, averages begun with it", averages - before, 1);

const light = lamp(), byLamps = () => frames.map(({ lamps }) => lamps).filter((lamps, i, all) => lamps !== all[i - 1]);
engine = await start(undefined, undefined, []); await finish();
const drawnOn = await draw(1000); await finish(); await draw(500);
check("no lamp, compiled", compiles.map(({ lamps }) => lamps), [0]), check("no lamp, drawn", byLamps(), [0]), check("no lamp, frames drawn in the 1 s of the compile", drawnOn, 10);
engine.scene.addPointLight(light); await draw(500); await finish(); await draw(500);
check("lamp added, drawn", byLamps(), [0, 1]);
engine.scene.removePointLight(light); await draw(500); await finish(); await draw(500);
check("lamp taken away, drawn", byLamps(), [0, 1, 0]);
process.exit(failed ? 1 : 0);
