// The canvas follows its size on the page, which changes without the window's, on stand-ins for the browser and the graphics
// card after `bash ./build-script`: laid out after the start, in a panel that is dragged and in a tab that closes and opens
// again, by each renderer of both backends. Nothing is drawn while it takes no room, no texture is made without pixels, and a
// canvas that no style sizes is fitted once to a render resolution instead of growing in every frame.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {};
const turn = () => new Promise((resolve) => setImmediate(resolve)), constants = new Proxy({}, { get: () => 0 });
let frames = [], drawn = 0, empty = 0, wrong = 0;
const pass = new Proxy({}, { get: () => NOOP }), resource = () => ({ createView: () => ({}), destroy: NOOP });
const device = new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeBuffer: NOOP, writeTexture: NOOP, submit: () => { drawn++; } }
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
  : name === "createTexture" ? ({ size }) => { if (!size[0] || !size[1]) empty++; return resource(); }
  : name === "createComputePipelineAsync" ? async () => ({}) : resource });
const gl = new Proxy({}, { get: (_, name) => name === "isContextLost" ? () => false : name === "drawArraysInstanced" ? () => { drawn++; }
  : name === name.toUpperCase() ? 0 : () => ({}) });
const context = { configure: NOOP, drawImage: NOOP, getCurrentTexture: resource };
// On the page as large as a style says, or as its pixels without one
const makeCanvas = (style) => ({ style, width: 300, height: 150, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document, getContext: (api) => api === "webgl2" ? gl : context,
  get clientWidth() { return this.style.width ?? this.width; }, get clientHeight() { return this.style.height ?? this.height; } });
Object.assign(globalThis, { window: globalThis, document: { createElement: () => makeCanvas({}) }, addEventListener: NOOP, removeEventListener: NOOP,
  requestAnimationFrame: (frame) => frames.push(frame), cancelAnimationFrame: NOOP, setTimeout: (call, ms = 0) => { if (ms < 1000) setImmediate(call); return 0; }, clearTimeout: NOOP,
  WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: constants, GPUTextureUsage: constants });
console.log = NOOP;
const draw = async () => { drawn = 0; for (let i = 0; i < 6; i++) { frames.splice(0).forEach((frame) => frame(0)); await turn(); await turn(); } };
for (const api of ["webgpu", "webgl2"]) for (const type of ["pathtracer", "rasterizer"]) {
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: api === "webgpu" ? { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } : {} });
  const { FlexLight } = await import(BUNDLE);
  const start = async (style, resolution) => { frames = []; const engine = new FlexLight(makeCanvas(style)); engine.config.renderResolution = resolution;
    if (type === "rasterizer") engine.renderer = type; await engine.renderer.render(); await turn(); await draw(); return engine; };
  const check = (name, { canvas }, size, draws) => { const got = `${canvas.width}x${canvas.height}, ${drawn ? "drawn" : "nothing drawn"}`, due = `${size}, ${draws ? "drawn" : "nothing drawn"}`;
    if (got !== due) wrong++; process.stdout.write(`${api} ${type}, ${name}: ${got}${got === due ? "" : `, due ${due}, WRONG`}\n`); };
  empty = 0;
  const engine = await start({ width: 0, height: 0 }, 1), { style } = engine.canvas;
  check("without room at the start", engine, "300x150", false);
  for (const [name, width, height, size, draws] of [["laid out", 800, 600, "800x600", true], ["dragged", 500, 600, "500x600", true],
    ["closed", 0, 0, "500x600", false], ["opened again", 500, 600, "500x600", true]]) { Object.assign(style, { width, height }); await draw(); check(name, engine, size, draws); }
  Object.assign(style, { width: 0, height: 0 }); engine.config.renderResolution = 0.5; await draw();
  Object.assign(style, { width: 500, height: 600 }); await draw(); check("opened at another resolution", engine, "250x300", true);
  engine.config.renderResolution = 0.1;
  for (const [width, height, size] of [[800, 4, "80x1"], [3, 600, "1x60"]]) { Object.assign(style, { width, height }); await draw(); check(`${width}x${height} at resolution 0.1`, engine, size, true); }
  engine.renderer.halt();
  const unsized = await start({}, 1); unsized.config.renderResolution = 2; await draw(); await draw();
  check("without a style at resolution 2", unsized, "600x300", true);
  unsized.renderer.halt();
  if (empty) wrong++, process.stdout.write(`${api} ${type}: ${empty} textures without pixels, WRONG\n`);
}
process.exit(wrong ? 1 : 0);
