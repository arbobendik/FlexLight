// Temporal antialiasing moves the picture by the same part of a pixel at any field of view, shape of the canvas and pitch of the
// camera, on stand-ins for the browser and the graphics card after `bash ./build-script`: the matrices each renderer of both
// backends uploads over the frames averaged put points in the middle and toward a corner up to half a pixel apart, and the
// inverse, by which the rays start, takes them back.
const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js", NOOP = () => {}, FRAMES = 8, UNIFORM = 64;
const turn = () => new Promise((resolve) => setTimeout(resolve, 1)), constants = new Proxy({}, { get: () => 0 });
const pass = new Proxy({}, { get: () => NOOP }), resource = () => ({ createView: () => ({}), destroy: NOOP });
// The matrices uploaded, each by its three columns
let frames = [], views = [], inverses = [];
const device = new Proxy(new EventTarget(), { get: (target, name) => name in target ? target[name].bind(target)
  : name === "then" ? undefined : name === "lost" ? new Promise(NOOP)
  : name === "queue" ? { writeTexture: NOOP, submit: NOOP, writeBuffer: (buffer, _, data) => { if (buffer.usage === UNIFORM && data instanceof Float32Array && data.length >= 24)
    for (const [list, start] of [[views, 0], [inverses, 12]]) list.push([0, 4, 8].map((i) => data.slice(start + i, start + i + 3))); } }
  : name === "createBuffer" ? ({ usage }) => ({ ...resource(), usage })
  : name === "createCommandEncoder" ? () => ({ clearBuffer: NOOP, beginRenderPass: () => pass, beginComputePass: () => pass, finish: NOOP })
  : name === "createComputePipelineAsync" ? async () => ({}) : resource });
const gl = new Proxy({}, { get: (_, name) => name === "isContextLost" ? () => false : name === "getUniformLocation" ? (_, uniform) => uniform
  : name === "uniformMatrix3fv" ? (uniform, _, data) => { ({ view_matrix: views, inv_view_matrix: inverses })[uniform].push([0, 3, 6].map((i) => data.slice(i, i + 3))); }
  : name === name.toUpperCase() ? 0 : () => ({}) });
const makeCanvas = (clientWidth, clientHeight) => ({ clientWidth, clientHeight, style: {}, addEventListener: NOOP, removeEventListener: NOOP, getRootNode: () => document,
  getContext: (api) => api === "webgl2" ? gl : { configure: NOOP, drawImage: NOOP, getCurrentTexture: resource } });
Object.assign(globalThis, { window: globalThis, document: { createElement: () => makeCanvas(1, 1) }, addEventListener: NOOP, removeEventListener: NOOP,
  requestAnimationFrame: (frame) => frames.push(frame), cancelAnimationFrame: NOOP,
  WebGL2RenderingContext: constants, GPUShaderStage: constants, GPUBufferUsage: { UNIFORM, STORAGE: 128, COPY_DST: 0, COPY_SRC: 0, MAP_READ: 1, INDIRECT: 256 }, GPUTextureUsage: constants });
console.log = console.warn = NOOP;
const times = (columns, vector) => [0, 1, 2].map((row) => columns.reduce((sum, column, i) => sum + column[row] * vector[i], 0));
let wrong = 0;
for (const api of ["webgpu", "webgl2"]) for (const type of ["pathtracer", "rasterizer"]) for (const [fov, width, height, pitch] of [
  [20, 1920, 1080, 0], [60, 1920, 1080, 0], [120, 1920, 1080, 0], [60, 1080, 1920, 0], [60, 1920, 1080, 1.4]]) {
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: api === "webgpu" ? { gpu: { requestAdapter: async () => ({ limits: {}, requestDevice: async () => device }) } } : {} });
  const { FlexLight, Vector } = await import(BUNDLE), engine = new FlexLight(makeCanvas(width, height));
  frames = []; views = []; inverses = [];
  engine.config.antialiasing = "taa";
  Object.assign(engine.camera, { fov, direction: new Vector(0.3, pitch) });
  if (type === "rasterizer") engine.renderer = type;
  await engine.renderer.render();
  for (let i = 0; views.length < 2 * FRAMES && i < 100; i++) { frames.splice(0).forEach((frame) => frame(0)); await turn(); }
  engine.renderer.halt();
  const wide = Math.tan(fov * Math.PI / 360), tall = wide * height / width, [sinX, cosX, sinY, cosY] = [Math.sin(0.3), Math.cos(0.3), Math.sin(pitch), Math.cos(pitch)];
  let astray = 0;
  // How far apart in pixels the frames put the point this far from the middle to the right and up, of the way to the picture's side
  const spans = [0, 0.8].map((off) => {
    const [x, y] = [off * wide, off * tall], point = [x * cosX - y * sinX * sinY - sinX * cosY, y * cosY - sinY, -x * sinX - y * cosX * sinY - cosX * cosY];
    const places = views.slice(-FRAMES).map((view, i) => {
      const clip = times(view, point), back = times(inverses.slice(-FRAMES)[i], clip);
      astray = Math.max(astray, ...back.map((value, axis) => Math.abs(value - point[axis])));
      return [clip[0] / clip[2] * width / 2, clip[1] / clip[2] * height / 2];
    });
    return [0, 1].map((axis) => Math.max(...places.map((place) => place[axis])) - Math.min(...places.map((place) => place[axis])));
  });
  const right = views.length >= 2 * FRAMES && spans.flat().every((span) => span > 0.4 && span < 0.5) && astray < 1e-5;
  if (!right) wrong++;
  process.stdout.write(`${api} ${type}, ${fov} degrees on ${width}x${height} at pitch ${pitch}: ${spans.map((span) => span.map((pixels) => pixels.toFixed(2)).join("x")).join(" in the middle, ")} pixels toward a corner, rays astray by ${astray.toExponential(0)}${right ? "" : ", WRONG"}\n`);
}
process.exit(wrong ? 1 : 0);
