// WebGPU PathTracer temporal reprojection checks, headless on Dawn after `bash ./build-script`:
// miss/sky & primary sphere-lamp sentinel vs translated instance 0, exact (0,0,0) hit accumulation,
// 4-way camera pan border clamping/row-wrap, non-multiple-of-8 resolution + behind-camera, empty sky.
import { create, globals } from "webgpu";

const BUNDLE = process.argv[2] ?? "../public/build/flexlight/flexlight.js";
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
globalThis.requestAnimationFrame = (cb) => { activeRaf(cb); return 0; };
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });

const F = await import(BUNDLE);
function makeQuad(h, z) {
  return [[[-h, -h, 0, 0], [h, -h, 1, 0], [h, h, 1, 1]], [[-h, -h, 0, 0], [h, h, 1, 1], [-h, h, 0, 1]]]
    .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap(([, , u, v]) => [u, v])]);
}
function makeEmissiveTex(w, h, fn) {
  const data = new Uint8ClampedArray(w * h * 4);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const [r, g, b] = fn(x, y), i = (y * w + x) * 4;
    data[i] = r; data[i + 1] = g; data[i + 2] = b; data[i + 3] = 255;
  }
  globalThis.document.createElement = () => ({ getContext: () => ({ drawImage: () => 0, getImageData: () => ({ data }) }) });
  return new F.EmissiveTexture({ width: w, height: h });
}
function px(frame, x, y) { const i = (y * frame.w + x) * 3; return [frame.rgb[i], frame.rgb[i + 1], frame.rgb[i + 2]]; }
function blackMat() { return new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 1, 0, 0, 1); }
function maxChan(f, c) { let m = 0; for (let i = c; i < f.rgb.length; i += 3) m = Math.max(m, f.rgb[i]); return m; }
function minChan(f, c) { let m = 255; for (let i = c; i < f.rgb.length; i += 3) m = Math.min(m, f.rgb[i]); return m; }

async function runScenario({ w, h, totalFrames, setup, afterFrame }) {
  const row = Math.ceil(w * 4 / 256) * 256, frames = [], errors = [];
  let device, engine, gotTexture = false, done = false, reading = Promise.resolve(), resolveDone;
  const finished = new Promise((r) => { resolveDone = r; });
  const context = { configure(c) { this.config = c; this.texture = undefined; }, unconfigure() {},
    getCurrentTexture() { gotTexture = true; return this.texture ??= device.createTexture({ size: [w, h], format: this.config.format, usage: this.config.usage | GPUTextureUsage.COPY_SRC }); } };
  const canvas = { clientWidth: w, clientHeight: h, width: w, height: h, style: {}, getContext: () => context,
    addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
  activeRaf = (cb) => { reading.then(() => device?.queue.onSubmittedWorkDone()).then(() => { if (!done) setTimeout(() => cb(0), 0); }); };
  activeHook = (d) => {
    device = d;
    const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue), submit = queue.submit.bind(queue);
    const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
    queue.writeBuffer = (b, o, data, s = 0, l) => data instanceof Float16Array
      ? writeBuffer(b, o, bytes(data), s * 2, l === undefined ? undefined : l * 2) : writeBuffer(b, o, data, s, l);
    queue.writeTexture = (t, data, layout, size) => writeTexture(t, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
    queue.submit = (commands) => {
      const result = submit(commands);
      if (!gotTexture || done) return result;
      gotTexture = false;
      const buffer = d.createBuffer({ size: row * h, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
      const encoder = d.createCommandEncoder();
      encoder.copyTextureToBuffer({ texture: context.texture }, { buffer, bytesPerRow: row }, [w, h]);
      submit([encoder.finish()]);
      reading = reading.then(async () => {
        await buffer.mapAsync(GPUMapMode.READ);
        const raw = new Uint8Array(buffer.getMappedRange()), rgb = new Uint8Array(w * h * 3);
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
          const si = y * row + x * 4, di = (y * w + x) * 3;
          rgb[di] = raw[si]; rgb[di + 1] = raw[si + 1]; rgb[di + 2] = raw[si + 2];
        }
        buffer.unmap(); buffer.destroy();
        const idx = frames.length, frame = { w, h, rgb };
        frames.push(frame);
        afterFrame?.(idx, engine, frame);
        if (frames.length >= totalFrames) { done = true; engine.renderer.halt(); resolveDone(); }
      });
      return result;
    };
    d.addEventListener("uncapturederror", (e) => { errors.push(e.error.message); });
  };
  engine = new F.FlexLight(canvas);
  Object.assign(engine.config, { temporal: true, restir: false, tonemapping: false, antialiasing: undefined, samplesPerPixel: 1, maxBounces: 1 });
  engine.camera.position = new F.Vector(0, 0, 4); engine.camera.direction = new F.Vector(0, 0); engine.camera.fov = 60;
  await setup(engine);
  engine.renderer.render();
  await finished; await device.queue.onSubmittedWorkDone(); device.destroy();
  return { frames, errors };
}

let failures = 0;
function check(name, ok, detail) { console.log(`${ok ? "PASS" : "FAIL"} ${name}: ${detail}`); if (!ok) failures++; }

// 1. Translated instance 0 near (0,0,0) with red sky (worldZ=0 and worldZ=0.5)
for (const [label, shiftZ] of [["skyStampZ0", 1], ["skyStampZ05", 1.5]]) {
  const { frames, errors } = await runScenario({ w: 17, h: 17, totalFrames: 4, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(1, 0, 0);
    const inst = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: makeQuad(1, -1), material: blackMat(), label }));
    inst.transform.position = new F.Vector(0, 0, shiftZ);
  } });
  const skyOk = px(frames[3], 0, 0)[0] >= 250 && px(frames[3], 0, 0)[1] === 0;
  const centers = frames.map((f) => px(f, 8, 8));
  check(label, !errors.length && skyOk && centers.every(([r, g, b]) => !r && !g && !b), `centers=${JSON.stringify(centers)} errs=${errors.length}`);
}

// 2. Translated instance 0 near (0,0,0) with primary sphere lamp filling sky
{
  const { frames, errors } = await runScenario({ w: 17, h: 17, totalFrames: 4, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(0, 0, 0);
    const inst = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: makeQuad(1, -1), material: blackMat(), label: "lampQuad" }));
    inst.transform.position = new F.Vector(0, 0, 1);
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -15), new F.Vector(0, 1, 0), 4000, 14));
  } });
  const lampG = px(frames[3], 0, 0)[1], centers = frames.map((f) => px(f, 8, 8));
  check("lampStamp", !errors.length && lampG >= 200 && centers.every(([r, g, b]) => !r && !g && !b), `centers=${JSON.stringify(centers)} lampG=${lampG} errs=${errors.length}`);
}

// 3. Real hit at exact (0,0,0) accumulates across frames (keep emissive > 0 so areaLights doesn't recompile)
{
  let inst;
  const { frames, errors } = await runScenario({ w: 17, h: 17, totalFrames: 2, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(0, 0, 0); engine.camera.fov = 90; engine.camera.position = new F.Vector(0, 0, 2);
    inst = engine.scene.instance(await F.Prototype.fromTriangleArray({
      triangles: makeQuad(2, 0), material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(1, 1, 1), 1, 0, 0, 1), label: "origin"
    }));
  }, afterFrame: (idx) => { if (idx === 0) inst.material.emissive = new F.Vector(0.2, 0.2, 0.2); } });
  const c0 = px(frames[0], 8, 8)[0], c1 = px(frames[1], 8, 8)[0], n1 = px(frames[1], 7, 8)[0];
  check("originHit", !errors.length && c0 >= 250 && c1 >= 135 && c1 <= 170 && Math.abs(c1 - n1) <= 2, `f0=${c0} f1=${c1} neigh=${n1} errs=${errors.length}`);
}

// 4. Camera pans right/left and down/up across green/blue seams on single instance
for (const [axis, texArgs, positions, probes, names] of [
  ["x", [32, 1, (x) => (x < 8 || x >= 24 ? [0, 255, 0] : [0, 0, 255])], [-8.4, -3.0, 8.4, 3.0], [[0, 8], [15, 8]], ["panRight", "panLeft"]],
  ["y", [1, 32, (_, y) => (y < 8 || y >= 24 ? [0, 255, 0] : [0, 0, 255])], [8.4, 3.0, -8.4, -3.0], [[8, 0], [8, 15]], ["panDown", "panUp"]],
]) {
  const pos = (v) => (axis === "x" ? new F.Vector(v, 0, 4) : new F.Vector(0, v, 4));
  const { frames, errors } = await runScenario({ w: 16, h: 16, totalFrames: 4, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(0, 0, 0); engine.camera.position = pos(positions[0]);
    const inst = engine.scene.instance(await F.Prototype.fromTriangleArray({
      triangles: makeQuad(12, 0), material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(1, 1, 1), 1, 0, 0, 1), label: `pan_${axis}`
    }));
    inst.emissive = makeEmissiveTex(...texArgs);
  }, afterFrame: (idx, engine) => { if (idx < 3) engine.camera.position = pos(positions[idx + 1]); } });
  for (const [k, f0, f1] of [[0, 0, 1], [1, 2, 3]]) {
    const [px0, py0] = probes[k], sawG = px(frames[f0], px0, py0)[1] >= 250, mg = maxChan(frames[f1], 1), mb = minChan(frames[f1], 2);
    check(names[k], !errors.length && sawG && mg === 0 && mb >= 250, `sawG=${sawG} maxG=${mg} minB=${mb} edge=${JSON.stringify(px(frames[f1], px0, py0))}`);
  }
}

// 5. Non-multiple-of-8 resolution (17x19) + behind-camera transition
{
  const { frames, errors } = await runScenario({ w: 17, h: 19, totalFrames: 3, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(1, 0, 0);
    engine.scene.instance(await F.Prototype.fromTriangleArray({
      triangles: makeQuad(4, 0), material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 1), 1, 0, 0, 1), label: "odd"
    }));
  }, afterFrame: (idx, engine) => {
    if (idx === 0) engine.camera.position = new F.Vector(0.8, -0.5, 4);
    if (idx === 1) engine.camera.position = new F.Vector(0, 0, -2);
  } });
  const allRed = minChan(frames[2], 0) >= 250 && maxChan(frames[2], 2) === 0;
  check("nonMul8BehindCam", !errors.length && px(frames[0], 8, 9)[2] >= 250 && allRed, `f0c=${JSON.stringify(px(frames[0], 8, 9))} allRed=${allRed} errs=${errors.length}`);
}

// 6. Empty sky-only scene (0 instances)
{
  const { frames, errors } = await runScenario({ w: 17, h: 19, totalFrames: 4, setup: async (engine) => {
    engine.scene.ambientLight = new F.Vector(0, 0, 1);
  } });
  const allBlue = frames.every((f) => maxChan(f, 0) === 0 && maxChan(f, 1) === 0 && minChan(f, 2) >= 250);
  check("emptySky", !errors.length && allBlue, `allBlue=${allBlue} errs=${errors.length}`);
}

process.exit(failures ? 1 : 0);
