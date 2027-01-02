// A running WebGL2 renderer in headless Chromium on SwiftShader, the CPU alone, after `bash ./build-script`, its canvas as
// FlexLight makes it. A triangle emitting a half over black, drawn by the path tracer and the rasterizer, each antialiasing
// swapped in while it draws and then once more through halt() and render(): the canvas shows a half in the triangle and
// black beside it, with values between the two along its edges if and only if one antialiases, and WebGL reports no error.
// Nor does it once the context was lost under each antialiasing and given back, the new renderer drawing the same.
// A screenshot has the triangle too, whenever it is taken between two frames of a limited rate or after the renderer halted,
// without the browser keeping each frame's picture, which costs a copy of it.
// CHROMIUM names the browser, chromium by default, and the first argument another bundle than the built one.
import { createServer } from "node:http";
import { readFileSync, mkdtempSync, rmSync } from "node:fs";
import { spawn, spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const BUNDLE = new URL(process.argv[2] ?? "../public/build/flexlight/flexlight.js", import.meta.url);
const SIZE = 32, FRAMES = 16, LIMIT = 100000;
const PAGE = `<!doctype html><style>canvas { width: ${SIZE}px; height: ${SIZE}px }</style><canvas></canvas><script type="module">
const post = (result) => fetch("/result", { method: "POST", body: JSON.stringify(result) });
window.onerror = (message) => post({ lines: [message + ", WRONG"] });
window.onunhandledrejection = ({ reason }) => post({ lines: [reason + ", WRONG"] });
// The renderer draws in a timeout of its own. What waits for a frame goes on in that same task, before the page shows the frame
let engine, due = Infinity, go;
const timeout = setTimeout.bind(window);
window.setTimeout = (callback, delay) => timeout(() => { callback(); if (engine.renderer.frameCounter >= due) due = Infinity, go(); }, delay);
const drawn = () => new Promise((resolve) => { go = resolve; due = engine.renderer.frameCounter + ${FRAMES}; });
const F = await import("/flexlight.js");
engine = new F.FlexLight(document.querySelector("canvas"));
engine.api = "webgl2";
Object.assign(engine.config, { temporal: false, tonemapping: false, maxBounces: 0 });
const black = new F.Vector(0, 0, 0), half = new F.Vector(0.5, 0.5, 0.5);
engine.scene.instance(await F.Prototype.fromTriangleArray({ label: "triangle", material: new F.Material(black, half, 1, 0, 0, 1),
  triangles: [-1.2, -1, 0, 1.2, -1, 0, 0.1, 1.3, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0] }));
engine.scene.ambientLight = black;
engine.camera.position = new F.Vector(0, 0, 3);
engine.camera.direction = new F.Vector(0, 0);
engine.camera.fov = 60;
const lines = [], pause = (ms) => new Promise((resolve) => timeout(resolve, ms));
// The red a screenshot has in the triangle, its file kept from being saved
let taken;
URL.createObjectURL = (blob) => (taken(blob), "");
HTMLAnchorElement.prototype.click = () => {};
const shoot = async () => {
  const blob = new Promise((resolve) => { taken = resolve; }), context = document.createElement("canvas").getContext("2d");
  engine.screenshot();
  context.drawImage(await createImageBitmap(await blob), 0, 0);
  return context.getImageData(${SIZE / 2}, ${SIZE / 2}, 1, 1).data[0];
};
const look = (name, antialiasing) => {
  const gl = engine.canvas.getContext("webgl2"), pixels = new Uint8Array(${SIZE * SIZE * 4}), errors = [];
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  gl.readPixels(0, 0, ${SIZE}, ${SIZE}, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
  for (let error; error = gl.getError();) errors.push(error);
  const red = pixels.filter((_, i) => i % 4 === 0), inside = red[${SIZE / 2 * SIZE + SIZE / 2}], outside = red[0];
  const between = red.filter((value) => value > 2 && value < 125).length;
  const right = !errors.length && Math.abs(inside - 127.5) < 2 && outside === 0 && between > 0 === (antialiasing !== undefined);
  lines.push(name + ": " + inside + " inside, " + outside + " outside, " + between + " pixels between, errors [" + errors + "]" + (right ? "" : ", WRONG"));
};
for (const type of ["pathtracer", "rasterizer"]) {
  engine.rendererType = type;
  engine.renderer.render();
  for (const antialiasing of ["fxaa", "taa", undefined]) {
    engine.config.antialiasing = antialiasing;
    await drawn();
    look(type + " " + antialiasing + " swapped in", antialiasing);
    engine.renderer.halt();
    engine.renderer.render();
    await drawn();
    look(type + " " + antialiasing + " restarted", antialiasing);
    const { canvas } = engine, lose = canvas.getContext("webgl2").getExtension("WEBGL_lose_context");
    const told = (name) => new Promise((resolve) => canvas.addEventListener(name, () => timeout(resolve), { once: true }));
    const lost = told("webglcontextlost"), restored = told("webglcontextrestored");
    lose.loseContext();
    await lost;
    // The loss itself is reported once
    canvas.getContext("webgl2").getError();
    await pause(200);
    lose.restoreContext();
    await restored;
    await drawn();
    look(type + " " + antialiasing + " given back", antialiasing);
  }
  engine.renderer.fpsLimit = 10;
  const shots = [];
  for (let i = 0; i < 29; i++) await pause(37), shots.push(await shoot());
  engine.renderer.halt();
  await pause(200);
  shots.push(await shoot());
  const lit = shots.filter((red) => Math.abs(red - 127.5) < 2).length, kept = engine.canvas.getContext("webgl2").getContextAttributes().preserveDrawingBuffer;
  lines.push(type + " screenshots: " + lit + " of 30 lit, 29 taken at 10 frames a second and 1 halted, each frame kept " + kept + (lit === 30 && !kept ? "" : ", WRONG"));
}
post({ lines, renderer: (engine.canvas.getContext("webgl2").getExtension("WEBGL_debug_renderer_info"), engine.canvas.getContext("webgl2").getParameter(0x9246)) });
</script>`;

const profile = mkdtempSync(join(tmpdir(), "flexlight-webgl2-live-"));
let browser;
// The browser and every process it started, in its own process group, then its profile
const stop = () => browser && spawnSync("pkill", ["-KILL", "-g", String(browser.pid)]);
const finish = (code) => { stop(); rmSync(profile, { recursive: true, force: true }); process.exit(code); };
for (const signal of ["SIGTERM", "SIGINT", "SIGHUP"]) process.on(signal, () => finish(1));
const server = createServer((req, res) => {
  if (req.method === "POST") {
    let body = "";
    req.on("data", (chunk) => body += chunk).on("end", () => {
      res.end();
      const { lines, renderer } = JSON.parse(body);
      console.log([renderer, ...lines].join("\n"));
      finish(/SwiftShader/.test(renderer) && lines.every((line) => !line.endsWith("WRONG")) ? 0 : 1);
    });
  } else if (req.url === "/") res.setHeader("Content-Type", "text/html"), res.end(PAGE);
  else if (req.url === "/flexlight.js") res.setHeader("Content-Type", "text/javascript"), res.end(readFileSync(BUNDLE));
  else res.writeHead(404), res.end();
}).listen(0, () => {
  browser = spawn(process.env.CHROMIUM ?? "chromium", ["--headless=new", "--ozone-platform=headless", "--disable-features=Vulkan",
    "--disable-vulkan-surface", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--no-first-run",
    `--user-data-dir=${profile}`, `http://localhost:${server.address().port}/`], { stdio: "ignore", detached: true,
    // Without the Vulkan loader's variables, which a GPU's driver in them would let ANGLE render on in place of SwiftShader
    env: Object.fromEntries(Object.entries(process.env).filter(([name]) => !name.startsWith("VK_"))) });
});
setTimeout(() => { console.log(`no result within ${LIMIT / 1000} s`); finish(1); }, LIMIT);
