// The WebGL2 path tracer in headless Chromium on SwiftShader, the CPU alone, after `bash ./build-script`: the furnace's
// sheet, its left half of Blender's Translucent BSDF alone, its right half half diffuse, its light emitting a half, so
// that no pixel clips in the 8-bit canvas. Lit only from behind by a black square of side 4 a quarter below it
// (argument backlit), each half's mean, the columns next to the middle aside, carries the square's view of the sheet's
// center, 4 / PI * s * atan(s) for s = 2 / hypot(2, 0.25), times a half and a quarter, within 2%, as it does with a sheet
// between whose texture's texels are all clear (argument leafveiled), and 127 / 255 of it where they are black and of alpha
// 128 (argument leafhalf); 128 / 255 of it from a square whose own texels are those (argument lamphalf) or, in place of a half,
// shine 64 / 255 (argument lamptexel). In the box of
// furnace.mjs emitting a half (argument furnace), its shading normals tilted to (0.95, 0, 0.3122499), the lossless sheet
// returns all of it, a half, within four standard errors of each half's pixels; white diffuse on both halves (argument
// diffuse) too. Black for the first half of the frames (argument changed), which then count as three beside the n white ones,
// they show n / (n + 3) of it. furnace.mjs's metal square, built in object space and turned by its instance's scale (1, 2, 1), its
// normals the object's (argument scaled), returns all it receives, white as it is, under white light of 0.9,
// to 1% from below, the error of the fit its bounces between facets are taken from, and no more beyond the canvas's rounding; the rasterizer's beside one built in world space (argument rasterscaled), lit by a sphere light above,
// the same mean: the halves' difference within four standard errors of it, which the mirror image's pairs of pixels
// give. Of anisotropy 1 about Blender's default tangent (argument aniso), its bounds moved by furnace.mjs's triangle of
// no area at x = 10, the square returns all of the white light too, within the same bounds, turned a quarter (argument
// anisoturned) and of anisotropy 1e-6 (argument anisolimit) as well; a white sheen of roughness 0.5 over black (argument sheen), furnace.mjs's 0.2671, and as velvet
// (argument velvet) its 0.2800, within the 8-bit canvas's rounding where that passes 0.5%, as the square's pixels share
// it. After 1364 frames; it fails unless the renderer is SwiftShader. cylinder.mjs' cylinders (argument cylinder),
// under the white light. furnace.mjs's closed slab whose hidden face alone emits (argument hidden) leaves the wall it
// hides that face from black, light sampling's shadow rays ending at the sampled point: a mean under 1e-4, at most 1%
// of its pixels lit. furnace.mjs's glossy metal in that box emitting a half (argument glossy), returning all it receives,
// a half, within the same bounds. The furnace's
// sheet of glass of IOR 1.5 dispersing, of Abbe number 20 (argument dispersive), returns a half at every wavelength its
// path draws, the channels' weights each integrating to one over the spectrum: each channel's mean a half within four
// standard errors of its pixels, and, its wavelength stratified over each pixel's samples, the pixels' spread about it
// under 0.01 (0.0006 to 0.0015 measured; 0.018 to 0.030 drawn unstratified). Of the averaged light itself, as cards round a half,
// which lies between two of the 8-bit canvas's steps, down more often than up.
// solid.mjs's rays aimed from inside closed solids at their edges and corners (argument solid) all meet them, and its plate
// of triangles of 2 mm leaves the floor beneath it black (arguments plate and rasterplate).
// furnace.mjs's image seen at its border (argument border) shines white in its last column and half as bright in its last
// row. moved.mjs's square (argument moved) and origin.mjs's mirror (argument origin) shine white in every column.
// Under furnace.mjs's coats (arguments coatwhite, coatcolour, coattint and coatleaf) the square holds their values there under
// the white light, each channel within the 8-bit canvas's rounding where that passes 0.5%. furnace.mjs's slab of rough
// clear glass above the floor under its point light (argument glasspane) leaves the floor more than half as bright as
// bare; of smooth clear glass a rough roughness texture covers (argument texturedpane), the same. A point
// light of intensity 0.7 four behind a sheet of frosted glass of roughness 0.7 and IOR 1.5 seen from the front (argument
// frosted) shines through as path traced by WebGPU, 0.4947, within 2%, not dropped as behind the normal.
// lamplit.mjs's lamps light a floor in an edge's soft shadow and near them (arguments edge, near, rasteredge and
// rasternear), and a leaf whose plane cuts one (arguments cut and rastercut), by their whole cones, 300 away from the origin too
// (arguments nearfar, rasternearfar, cutfar and rastercutfar), and rasterized a leaf shut off by another (arguments rastershut and rastershutfar), a single frame's noise averaged over 256 x 256 pixels in the rasterizer.
// A row whose graphics context is lost at frame 64 and given back (second argument restored) holds the same value, drawn anew.
// Under a sheet facing the lamp or away from it the floor stays black, and a ball shades nothing of itself, rasterized (arguments
// rasterunder, rasterunderback and rasterball).
// bumped.mjs's floor under normal maps (arguments bumped and rasterbumped) returns the light of the slopes they show.
// groove.mjs's floor under a low sun of irradiance 6 (argument groove) sends up what the groove its bumps stand for does.
// sun.mjs's white floor under its sky at an exposure of 1 / 204000 (argument sun) returns the light of a sky's one bright texel within 2%, and
// evenly, each half's standard error under 0.001: met by rays' chance alone, it comes as sparks (0.0036).
// furnace.mjs's sheet whose shading normals lie 108 degrees off its face (argument leaning) hides the light behind it.
// Its thin plate under a far point light, rasterized (argument rasterleaning), returns 2.5e7 cos(30 deg) / (PI * 4000^2),
// within 0.5%, as does its box mirrored along x, path traced and rasterized (arguments mirrored and rastermirrored).
// Closed glass of absorption a = (0.9, 0.5, 0.2) absorbs a path's and a light sample's whole way through it, each channel
// within 0.5%: smooth, 1 - F_0 = 0.96, an emitter of 0.9 seen in it, 0.8 behind its face (argument glassemitter), 0.864 a^0.8,
// and through all of 0.8 of it (argument glassthrough), 0.96 of that; a white sheet in it, 0.5 behind its face, by a lamp of
// 10 in it, 1 beside and 0.4 above the point seen, at one bounce (argument glasslamp), 3.84 / (PI * 1.16^1.5) a^(0.5 + 1.16^0.5).
// The ray that leaves a path's last vertex brings the light it meets: glassthrough's at one bounce, whose last vertex is the
// glass's far face (argument glasslast), the same; before a white sky of 1 in the emitter's place (argument glasslastsky),
// F_0 + (1 - F_0)^2 a^0.8; with a lamp of radiance 1 there that fills the picture (argument glasslastlamp), (1 - F_0)^2 a^0.8;
// through that lamp's ball a sheet emitting 0.9 too (argument glasspastlamp), 1.9 times that, as a pass through a lamp is no
// bounce, nor is one through a clear texel: the sheet behind three clear ones at no bounce (argument clearpast), 0.9;
// and a white matte sheet under that sky at no bounce (argument lastwhite) returns 1, what its light
// sample leaves to its own ray and no more, within four standard errors.
// Of absorption (0.97, 0.84, 0.67) and frosted, the frosted sheet's lamp 4 deep in it (argument glassfrosted), 0.4947 of its
// fourth power within 2%; the sheet itself of it, a pane built as one plane (argument glasspanel), 0.4947 as before. The
// page posts what it read back to the server that serves it; CHROMIUM names the browser, chromium by default.
// A closed box over a white floor in the white light (argument leafbox), of IOR 1, half of its light refracted, tinted by the
// root of its albedo of 1/4, the other half scattered, 1/4 before the face and 3/4 behind it, holds 5/7 of the light around
// it, l = (3/8 + 1/4) + l / 8, and sends out 1/8 + 5/7 (3/8 + 1/4) = 4/7: emitting the other 3/7 it shines as the floor and
// the light do, whatever way a path takes, within 0.5%.
// A sheet of black smooth glass of IOR 1.5 seen exiting at 38 degrees, its face tilted 78 degrees so refraction crosses
// to the wrong side of the face (argument blackglass), returns only its Fresnel reflection, 0.1422, not revived to 1.
import { createServer } from "node:http";
import { readFileSync, mkdtempSync, rmSync } from "node:fs";
import { spawn, spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { bumped } from "./bumped.mjs";
import { grooved } from "./groove.mjs";
import { SUNLIT } from "./sun.mjs";
import { deviation } from "./cylinder.mjs";
import { FACES } from "./faces.mjs";
import { BRIGHT } from "./bright.mjs";
import { away, LAMPLIT, placed } from "./lamplit.mjs";

const [CASE = "backlit", RESTORED] = process.argv.slice(2);
// The panes' floor, a mean against half the bare floor's, holds at 16 x 16 pixels after 128 frames, far above its noise
const LAMP_CASE = CASE.replace(/^raster/, ""), LIT = LAMPLIT[LAMP_CASE] ?? FACES[LAMP_CASE], CLOSED = CASE === "solid" || CASE === "plate" || CASE === "rasterplate", THINSHELL = CASE === "thinshell", IOR1 = CASE === "ior1open" || CASE === "ior1pane" || CASE === "ior1opaque" || CASE === "ior1sky" || CASE === "ior1far" || CASE === "ior1seam", SMOOTHEMIT = LAMP_CASE === "smoothemit" || CASE === "mirroremit", MULTI = { brusheddelta: 0.4780, brushedsphere: 0.4664, roughglassdelta: 0.4138, brushedsky: 1, brushedarea: 0.5 }[CASE], EMITPASS = CASE === "coatemit" || CASE === "coatemitnee" || CASE === "sheenemit" || CASE === "coatemit0" || CASE === "coatemit70" || CASE === "coatemit0edge", PRIMLAMP = CASE === "lampdirect" || CASE === "lampfront" || CASE === "lampbehind", ENVZ = LAMP_CASE === "envzsky" || LAMP_CASE === "envzref" || LAMP_CASE === "envztrans", CUTOUT = LAMP_CASE === "cutout" || LAMP_CASE === "cutouthalf", LOW = LIT !== undefined || CASE === "glasspane" || CASE === "texturedpane" || THINSHELL || IOR1 || SMOOTHEMIT || MULTI !== undefined || EMITPASS || PRIMLAMP || ENVZ || CUTOUT;
const BORDER = CASE === "border", MOVED = CASE === "moved" || CASE === "origin", BUMPED = CASE === "bumped" || CASE === "rasterbumped", LASTWHITE = CASE === "lastwhite", BUMPWHITE = CASE === "bumpwhite" || LASTWHITE;
const SIZE = ((LIT !== undefined || SMOOTHEMIT) && CASE !== LAMP_CASE) || CASE === "rasterlamptexonly" ? 256 : MULTI !== undefined ? 32 : LOW ? 16 : 64, FRAMES = CLOSED ? 64 : ENVZ || (CUTOUT && CASE !== LAMP_CASE) ? 4 : CASE === "rasterlamptexonly" ? 2 : CASE === "lamptexonly" ? 256 : LIT !== undefined || SMOOTHEMIT ? CASE !== LAMP_CASE ? 16 : SMOOTHEMIT ? 128 : 1364 : MULTI !== undefined || CASE === "ior1sky" ? 512 : LOW || BORDER || MOVED || BUMPED || CASE === "blackglass" || CASE === "smoothplastic" || CASE in BRIGHT ? 128 : CASE === "leafbox" ? 340 : CASE === "smoothpoint" ? 512 : 1364, S = 2 / Math.hypot(2, 0.25);
const ANISO = { aniso: 1, anisoturned: 1, anisolimit: 1, sheen: 0.2671, velvet: 0.2800 }[CASE];
// furnace.mjs's coats over the square's base, each channel's value
const COATED = { coatwhite: [1, 1, 1], coatcolour: [0.6516, 0.1727, 0.1081], coattint: [0.6652, 0.2577, 0.1242], coatleaf: [1, 1, 1] }[CASE];
// The glass's value where it absorbs nothing, the way through it, its depth, 0 of a plane, what lies in or behind it, and the bounces
const TINT = CASE === "glassfrosted" || CASE === "glasspanel" ? [0.97, 0.84, 0.67] : [0.9, 0.5, 0.2];
const GLASS = { glassemitter: [0.864, 0.8, 2, -0.8, 7], glassthrough: [0.864 * 0.96, 0.8, 0.8, -1, 2], glasslast: [0.864 * 0.96, 0.8, 0.8, -1, 1], glasslastsky: [0.96 ** 2, 0.8, 0.8, 0, 1, 0.04], glasslastlamp: [0.96 ** 2, 0.8, 0.8, 0, 1], glasspastlamp: [1.9 * 0.96 ** 2, 0.8, 0.8, -6, 1], clearpast: [0.9, 0, 0, -1, 0], glasslamp: [3.84 / (Math.PI * 1.16 ** 1.5),
  0.5 + 1.16 ** 0.5 - 0.02 / 3, 2, -0.5, 1], glassfrosted: [0.4947, 4 - 0.1 / 3, 5, 0, 0], glasspanel: [0.4947, 0, 0, 0, 7] }[CASE];
const HIDDEN = CASE === "hidden", SQUARE = CASE === "scaled" || CASE === "rasterscaled" || ANISO !== undefined
  || COATED !== undefined, RASTER = CASE === "rasterscaled";
const GLOSSY = CASE === "glossy", DISPERSIVE = CASE === "dispersive", FROSTED = CASE === "frosted", LEANING = CASE === "leaning", PLATE = CASE === "rasterleaning", MIRRORED = CASE === "mirrored" || CASE === "rastermirrored", BLACKGLASS = CASE === "blackglass", SMOOTHPLASTIC = CASE === "smoothplastic", SMOOTHPOINT = CASE === "smoothpoint";
const LEAFBOX = CASE === "leafbox", SKYLIT = CASE === "glasslastsky", PAST = CASE === "glasspastlamp", BRUSHED = CASE.startsWith("aniso") || MULTI !== undefined || EMITPASS || PRIMLAMP, FLOATS = BRUSHED || SMOOTHEMIT || CASE === "rasterlamptexonly" || CASE in BRIGHT || BUMPWHITE || DISPERSIVE || SKYLIT || PAST, PANE = CASE === "glasspane" || CASE === "texturedpane";
const BACKLIT = CASE === "backlit" || ["veiled", "veiledlast", "leafveiled", "leafhalf", "lamphalf", "lamptexel", "lamptexonly", "rasterlamptexonly"].includes(CASE), FURNACE = !BACKLIT && !SQUARE && !HIDDEN && !PANE && !FROSTED && !LEANING && !PLATE && !MIRRORED && !BORDER && !MOVED && !GLASS && !LEAFBOX && !BUMPED && !BUMPWHITE && !BLACKGLASS && !THINSHELL && !IOR1 && !SMOOTHEMIT && !SMOOTHPOINT && MULTI === undefined && !EMITPASS && !PRIMLAMP && !ENVZ && !CUTOUT, [LEFT, RIGHT] = MOVED ? [1, 1] : LEAFBOX ? [0.9, 0.9] : SMOOTHEMIT ? [0.5, 0.5] : MULTI !== undefined ? [MULTI, MULTI] : CASE === "coatemit" ? [0.32, 0.32] : CASE === "coatemitnee" ? [0, 0] : CASE === "sheenemit" ? [0.7329, 0.7329] : PRIMLAMP ? [CASE === "lampbehind" ? 0 : 0.5, CASE === "lampbehind" ? 0 : 0.5] : BORDER ? [1, 0.5] : BLACKGLASS ? [0.1422, 0.1422] : CASE === "ior1sky" ? [0.33536, 0.33536] : IOR1 ? [10 / (4 * Math.PI) * (CASE === "ior1far" ? 0.25 : CASE === "ior1seam" ? 0.5 : 1), 10 / (4 * Math.PI) * (CASE === "ior1far" ? 0.25 : CASE === "ior1seam" ? 0.5 : 1)] : SMOOTHPOINT ? [0.4, 0.4] : PLATE || MIRRORED ? [1, 1].map((k) => k * 2.5e7 * Math.cos(Math.PI / 6) / (Math.PI * 4000 ** 2)) : FROSTED ? [0.4947, 0.4947] : SQUARE ? [0.9 * (ANISO ?? 1), 0.9 * (ANISO ?? 1)] : FURNACE ? [0.5, 0.5].map((k) => GLOSSY || SMOOTHPLASTIC ? k : CASE === "changed" ? k * FRAMES / (FRAMES + 6) : k) : [2, 1].map((k) => 1 / Math.PI * k * S * Math.atan(S) * (CASE === "leafhalf" ? 127 / 255 : CASE === "lamphalf" ? 128 / 255 : CASE === "lamptexel" || CASE === "lamptexonly" || CASE === "rasterlamptexonly" ? 128 / 255 : 1));
const PAGE = `<!doctype html><style>canvas { width: ${SIZE}px; height: ${SIZE}px }</style><canvas></canvas><script type="module">
// The drawing buffer is kept for the readback after the last frame, of the canvas WebGL2 replaces the page's with,
// every animation frame's callbacks dropped once the renderer has rendered a fixed count, its own count, not the
// callbacks', which the renderer's timeout and the camera's loop interleave by timing
const getContext = HTMLCanvasElement.prototype.getContext;
let gl, engine, lost, read = false;
HTMLCanvasElement.prototype.getContext = function (type, attributes) {
  const context = getContext.call(this, type, { ...attributes, preserveDrawingBuffer: true });
  if (type === "webgl2") gl = context;
  return context;
};
const requestFrame = requestAnimationFrame.bind(window);
window.requestAnimationFrame = (cb) => requestFrame((t) => {
  if (${CASE === "changed"} && engine) [...engine.scene.instances].slice(0, 2).forEach(({ material }) => material.color = new F.Vector(...Array(3).fill(Number(engine.renderer.frameCounter >= ${FRAMES / 2}))));
  if (${RESTORED === "restored"} && !lost && engine?.renderer.frameCounter >= 64) {
    lost = gl.getExtension("WEBGL_lose_context");
    gl.canvas.addEventListener("webglcontextlost", () => setTimeout(() => lost.restoreContext()));
    lost.loseContext();
  }
  return (engine?.renderer.frameCounter ?? 0) < ${FRAMES} ? cb(t) : read || (read = true, done());
});
const done = () => {
  const pixels = new Uint8Array(${SIZE * SIZE * 4});
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  gl.readPixels(0, 0, ${SIZE}, ${SIZE}, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
  // The averaged light itself, from the texture the canvas was drawn from, as the canvas ends at 1
  const floats = new Float32Array(${FLOATS ? SIZE * SIZE * 4 : 0});
  if (${FLOATS}) {
    gl.activeTexture(gl.TEXTURE0);
    const shown = gl.getParameter(gl.TEXTURE_BINDING_2D);
    gl.bindFramebuffer(gl.FRAMEBUFFER, gl.createFramebuffer());
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, shown, 0);
    gl.readPixels(0, 0, ${SIZE}, ${SIZE}, gl.RGBA, gl.FLOAT, floats);
  }
  // By its number, as a context still lost has no extension to name it
  gl.getExtension("WEBGL_debug_renderer_info");
  fetch("/result", { method: "POST", body: JSON.stringify({ pixels: Array.from(pixels), floats: Array.from(floats), renderer: gl.getParameter(0x9246) }) });
};
const F = await import("/public/build/flexlight/flexlight.js");
if (${CASE === "solid"}) {
  const { aimedGl } = await import("/test/solid.mjs"), shaderSource = WebGL2RenderingContext.prototype.shaderSource;
  WebGL2RenderingContext.prototype.shaderSource = function (shader, source) { shaderSource.call(this, shader, aimedGl(source)); };
}
// The sheet in the plane z = 0, its halves x < 0 and x > 0, smooth along n, positions, normals and uvs per triangle
const n = ${FURNACE ? "[0.95, 0, 0.3122499]" : "[0, 0, 1]"};
const half = (x) => [[[0, -3, 0], [x, -3, 0], [x, 3, 0]], [[0, -3, 0], [x, 3, 0], [0, 3, 0]]].flatMap((t) =>
  [...(x > 0 ? t : [t[0], t[2], t[1]]).flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]);
// The box of furnace.mjs, its faces wound and smooth along the inward normal, or the square
const box = [];
for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
  const at = (a, b) => [0, 1, 2].map((j) => j === k ? 4 * s : j === (k + 1) % 3 ? -4 * a * s : 4 * b);
  const n = [0, 1, 2].map((j) => j === k ? -s : 0), q = [at(-1, -1), at(1, -1), at(1, 1), at(-1, 1)];
  for (const t of [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]) box.push(...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0);
}
const lamp = ${FURNACE} ? box : [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]]
  .flatMap((t) => [...t.flatMap(([x, y]) => [x, y, -0.25]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
// An image of one colour alone, for a normal map
const image = async (...rgb) => {
  const texels = document.createElement("canvas"), context = texels.getContext("2d"), image = new Image();
  texels.width = texels.height = 4;
  context.fillStyle = "rgb(" + rgb + ")";
  context.fillRect(0, 0, 4, 4);
  image.src = texels.toDataURL();
  await image.decode();
  return image;
};
// An image of one black texel, clear or of the alpha given
const clearImage = async (alpha = 0) => {
  const texel = document.createElement("canvas"), image = new Image();
  texel.width = texel.height = 1;
  const context = texel.getContext("2d");
  context.fillStyle = "rgba(0, 0, 0, " + alpha + ")";
  context.fillRect(0, 0, 1, 1);
  image.src = texel.toDataURL();
  await image.decode();
  return image;
};
const material = (albedo, translucent, emissive = 0) => new F.Material(new F.Vector(albedo, albedo, albedo),
  new F.Vector(emissive, emissive, emissive), 1, 0, 0, 1, undefined, undefined, undefined, new F.Vector(translucent, translucent, translucent));
engine = new F.FlexLight(document.querySelector("canvas"));
engine.api = "webgl2";
Object.assign(engine.config, { temporal: true, antialiasing: undefined, tonemapping: false, samplesPerPixel: 1 });
// The square of furnace.mjs, shifted along x and built in object space under the scale k, its normal S^T n
const tilt = Math.sqrt(3) / 2, corners = [[-0.5, -0.5, tilt], [0.5, -0.5, tilt], [0.5, 0.5, -tilt], [-0.5, 0.5, -tilt]];
const square = (shift, k) => { const o = [0, tilt, 0.5].map((c, i) => c * k[i]), l = Math.hypot(...o);
  return [[0, 1, 2], [0, 2, 3]].flatMap((t) => [...t.flatMap((j) => corners[j].map((c, i) => (c + shift * (i === 0)) / k[i])), ...t.flatMap(() => o.map((c) => c / l)), 0, 0, 0, 0, 0, 0]); };
if (${HIDDEN}) {
  const lit = [], dark = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const h = [2, 2, 0.025], p = (u, v) => { const q = [0, 0, 1]; q[k] += s * h[k]; q[(k + 1) % 3] += u * h[(k + 1) % 3]; q[(k + 2) % 3] += v * h[(k + 2) % 3]; return q; };
    const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)], n = (c) => [Math.sign(c[0]), Math.sign(c[1]), Math.sign(c[2] - 1)].map((x) => x / Math.sqrt(3));
    for (const t of s > 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]]) (k === 2 && s > 0 ? lit : dark).push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
  }
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lit, material: material(0, 0, 1), label: "hidden" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: dark, material: material(0, 0), label: "slab" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-10, -10], [10, -10], [10, 10]], [[-10, -10], [10, 10], [-10, 10]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: material(1, 0), label: "wall" }));
} else if (${PANE}) {
  // A closed slab 4 x 4 x 0.05 about z = c, smooth, its corner normals the diagonals of the faces meeting there
  const slab = (c) => { const out = [];
    for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
      const h = [2, 2, 0.025], p = (u, v) => { const q = [0, 0, c]; q[k] += s * h[k];
        q[(k + 1) % 3] += u * h[(k + 1) % 3]; q[(k + 2) % 3] += v * h[(k + 2) % 3]; return q; };
      const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)];
      const n = (x) => [Math.sign(x[0]), Math.sign(x[1]), Math.sign(x[2] - c)].map((y) => y / Math.sqrt(3));
      for (const t of s > 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]])
        out.push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
    } return out; };
  const floor = [[[-10, -10], [10, -10], [10, 10]], [[-10, -10], [10, 10], [-10, 10]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  engine.scene.addPointLight(new F.PointLight(new F.Vector(1.5, 0, 1.5), new F.Vector(1, 1, 1), 5, 0.1));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: floor, material: material(1, 0),
    label: "floor" }));
  const pane = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: slab(0.25), material: new F.Material(
    new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), ${CASE === "texturedpane" ? 0 : 0.5}, 0, 1, 1.5), label: "pane" }));
  // Smooth glass made rough by its roughness texture, a texel of a half, which the rule reads after the texture
  if (${CASE === "texturedpane"}) {
    const texel = document.createElement("canvas");
    texel.width = texel.height = 1;
    const context = texel.getContext("2d");
    context.fillStyle = "rgb(128, 128, 128)";
    context.fillRect(0, 0, 1, 1);
    const image = new Image();
    image.src = texel.toDataURL();
    await image.decode();
    pane.roughness = new F.RoughnessTexture(image);
  }
} else if (${FROSTED}) {
  const sheet = [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -4), new F.Vector(1, 1, 1), 0.7, 0.05));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sheet, material: new F.Material(
    new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.7, 0, 1, 1.5), label: "frosted" }));
} else if (${GLASS !== undefined}) {
  const [, , depth, within, bounces] = ${JSON.stringify(GLASS)}, frosted = ${CASE === "glassfrosted" || CASE === "glasspanel"}, white = new F.Vector(1, 1, 1);
  // The box of 4 x 4 x depth behind the plane z = 0, its diagonals beside the picture's middle, wound and smooth outward, or of no depth its front alone
  const face = (k, s) => { const at = (a, b) => { const q = [0.3, 0.1, -depth / 2], h = [2, 2, depth / 2]; q[k] += s * h[k];
    q[(k + 1) % 3] += a * s * h[(k + 1) % 3]; q[(k + 2) % 3] += b * h[(k + 2) % 3]; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    return [[at(-1, -1), at(1, -1), at(1, 1)], [at(-1, -1), at(1, 1), at(-1, 1)]].flatMap((t) => [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]); };
  const glass = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: depth ? [0, 1, 2].flatMap((k) => [...face(k, -1), ...face(k, 1)]) : face(2, 1),
    material: new F.Material(white, new F.Vector(0, 0, 0), frosted ? 0.7 : 0, 0, 1, 1.5, new F.Vector(${TINT})), label: "glass" }));
  if (within) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x + 0.3, y + 0.1, within]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: ${CASE === "glasslamp" ? "material(1, 0)" : "material(0, 0, 0.9)"}, label: "within" }));
  if (frosted) engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -4), white, 0.7, 0.05));
  if (${CASE === "glasslamp"}) engine.scene.addPointLight(new F.PointLight(new F.Vector(1, 0, -0.1), white, 10, 0.01));
  if (${SKYLIT}) engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
  if (${CASE === "glasslastlamp" || PAST}) engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -4), white, Math.PI, 1));
  // Three sheets no texel of which is there, in place of the glass
  if (${CASE === "clearpast"}) {
    glass.transform.move(100, 0, 0);
    const clear = await clearImage();
    for (const z of [0, -0.3, -0.6]) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
      [...t.flatMap(([x, y]) => [x + 0.3, y + 0.1, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: material(1, 0), label: "clear" })).albedo = new F.AlbedoTexture(clear);
  }
  engine.config.maxBounces = bounces;
} else if (${LEANING}) {
  for (const [z, normal, albedo, emissive] of [[0, [0.95, 0, -0.3122499], 1, 0], [-2, [0, 0, 1], 0, 1]])
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
      [...t.flatMap(([x, y]) => [x, y, z]), ...normal, ...normal, ...normal, 0, 0, 0, 0, 0, 0]), material: material(albedo, 0, emissive), label: "sheet" }));
} else if (${PLATE}) {
  // The plate spans x and the slope [0, -s, c], its front wound along [0, c, s], its back 0.05 behind it
  const [c, s] = [Math.cos(11 * Math.PI / 180), Math.sin(11 * Math.PI / 180)], p = (u, v, d) => [u, -s * v - c * d, c * v - s * d];
  const front = [[-2, 2], [2, 2], [2, -2], [-2, 2], [2, -2], [-2, -2]], plate = [[0, 1, 2], [3, 4, 5]].flatMap((t) =>
    [...t.flatMap((i) => p(...front[i], 0)), ...t.flatMap(() => [0, -0.5, Math.sqrt(3) / 2]), 0, 0, 0, 0, 0, 0,
      ...t.reverse().flatMap((i) => p(...front[i], 0.05)), ...t.flatMap(() => [0, -c, -s]), 0, 0, 0, 0, 0, 0]);
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 4000), new F.Vector(1, 1, 1), 2.5e7, 20));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: plate, material: material(1, 0), label: "plate" }));
  engine.renderer = "rasterizer";
} else if (${BORDER}) {
  const texels = document.createElement("canvas");
  texels.width = texels.height = 8;
  const context = texels.getContext("2d");
  for (const [colour, y] of [["white", 0], ["black", 4]]) context.fillStyle = colour, context.fillRect(0, y, 8, 4);
  const image = new Image();
  image.src = texels.toDataURL();
  await image.decode();
  for (const [x, u, v] of [[-1, 7.5, 2.5], [0, 4.5, 7.5]])
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[0, -1], [1, -1], [1, 1]], [[0, -1], [1, 1], [0, 1]]].flatMap((t) =>
      [...t.flatMap(([a, y]) => [x + a, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap(() => [u / 8, v / 8])]), material: material(0, 0, 1), label: "tile" }))
      .emissive = new F.EmissiveTexture(image);
} else if (${MIRRORED}) {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const p = (u, v) => { const q = []; q[k] = 0.5 * s; q[(k + 1) % 3] = 0.5 * u * s; q[(k + 2) % 3] = 0.5 * v; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    for (const t of [[p(-1, -1), p(1, -1), p(1, 1)], [p(-1, -1), p(1, 1), p(-1, 1)]]) box.push(...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0);
  }
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 2000, 2000 * Math.sqrt(3)), new F.Vector(1, 1, 1), 2.5e7, 20));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, material: material(1, 0), label: "mirrored" })).transform.scale(new F.Vector(-1, 1, 1));
  if (${CASE === "rastermirrored"}) engine.renderer = "rasterizer";
} else if (${LEAFBOX}) {
  // The box of side 1 about [0.3, 0.1, 0], its diagonals beside the picture's middle, wound and smooth outward
  const face = (k, s) => { const at = (a, b) => { const q = [0.3, 0.1, 0]; q[k] += s / 2; q[(k + 1) % 3] += a * s / 2; q[(k + 2) % 3] += b / 2; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    return [[at(-1, -1), at(1, -1), at(1, 1)], [at(-1, -1), at(1, 1), at(-1, 1)]].flatMap((t) => [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]); };
  const grey = (v) => new F.Vector(v, v, v);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [0, 1, 2].flatMap((k) => [...face(k, -1), ...face(k, 1)]),
    material: new F.Material(grey(0.25), grey(0.9 * 3 / 7), 0.5, 0, 0.5, 1, undefined, undefined, undefined, grey(0.75)), label: "box" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x + 0.7, y, -1]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: material(1, 0), label: "floor" }));
  engine.config.maxBounces = 64;
} else if (${CLOSED}) {
  const { instanceSolids, instancePlate } = await import("/test/solid.mjs");
  await (${CASE === "solid"} ? instanceSolids : instancePlate)(F, engine.scene);
  if (${CASE === "rasterplate"}) engine.renderer = "rasterizer";
} else if (${LIT !== undefined}) {
  if (${LAMP_CASE in FACES}) await (await import("/test/faces.mjs")).instanceFace(F, engine.scene, "${LAMP_CASE}");
  else await (await import("/test/lamplit.mjs")).instanceLamplit(F, engine.scene, "${LAMP_CASE}");
  if (${CASE !== LAMP_CASE}) engine.renderer = "rasterizer";
} else if (${CASE in BRIGHT}) {
  await (await import("/test/bright.mjs")).instanceBright(F, engine.scene, "${CASE}");
} else if (${BUMPWHITE}) {
  // White matte floor painted 53 degrees aslant over black ground, under a uniform white sky of 1 (texels * 255 = 1)
  const sheet = (z) => [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) => [...t.flatMap((c) => [...c, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flat().map((c) => 0.5 + 0.2 * c)]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sheet(-0.01), material: material(0, 0), label: "ground" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sheet(0), material: material(1, 0), label: "bumps" }))${LASTWHITE ? "" : ".normal = new F.NormalTexture(await image(230, 128, 204))"};
  if (${LASTWHITE}) engine.config.maxBounces = 0;
  engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
} else if (${MOVED}) {
  await (await import("/test/${CASE}.mjs"))["${CASE === "origin" ? "instanceOrigin" : "instanceMoved"}"](F, engine.scene);
} else if (${BUMPED}) {
  await (await import("/test/bumped.mjs")).instanceBumped(F, engine.scene, image);
  if (${CASE === "rasterbumped"}) engine.renderer = "rasterizer";
} else if (${CASE === "groove"}) {
  await (await import("/test/groove.mjs")).instanceGroove(F, engine.scene, image, 6);
} else if (${CASE === "sun"}) {
  await (await import("/test/sun.mjs")).instanceSun(F, engine.scene, 1, 1 / 204000);
} else if (${CASE === "cylinder"}) {
  await (await import("/test/cylinder.mjs")).instanceCylinders(F, engine.scene);
} else if (${COATED !== undefined}) {
  const coated = new F.Material(new F.Vector(${CASE === "coatcolour" ? "0.8, 0.2, 0.05" : CASE === "coatleaf" ? "0, 0, 0" : "1, 1, 1"}),
    new F.Vector(0, 0, 0), 1, 0, 0, 1.5, undefined, undefined, 0, ${CASE === "coatleaf" ? "new F.Vector(1, 1, 1)" : "undefined"}, undefined, undefined, undefined,
    undefined, undefined, undefined, 1, 0.03, 1.5, new F.Vector(${CASE === "coattint" ? "0.9, 0.6, 0.3" : "1, 1, 1"}));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(0, [1, 1, 1]), material: coated,
    label: "coat" }));
} else if (${ANISO !== undefined}) {
  const metal = ${CASE === "sheen" || CASE === "velvet"} ? new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 1, 0, 0, 1, undefined, undefined,
    undefined, undefined, new F.Vector(1, 1, 1), 0.5, undefined, undefined, undefined, ${CASE === "velvet"}) : new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.5, 1, 0, 1.5,
    undefined, undefined, undefined, undefined, undefined, undefined, ${CASE === "anisolimit" ? 1e-6 : 1}, ${CASE === "anisoturned" ? 0.25 : 0});
  const o = [0, tilt, 0.5], far = [...[10, 0, 0, 10, 0, 0, 10, 0, 0], ...o, ...o, ...o, 0, 0, 0, 0, 0, 0];
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [...square(0, [1, 1, 1]), ...far], material: metal, label: "aniso" }));
} else if (${SQUARE}) {
  const white = new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), ${RASTER ? "1, 0" : "0.5, 1"}, 0);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(${RASTER ? 0.6 : 0}, [1, 2, 1]), material: white, label: "scaled" })).transform.scale(new F.Vector(1, 2, 1));
  if (${RASTER}) engine.renderer = "rasterizer", engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 1, 2), new F.Vector(1, 1, 1), 12, 0.5)),
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(-0.6, [1, 1, 1]), material: white, label: "twin" }));
} else if (${GLOSSY}) {
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(0, [1, 1, 1]), material: new F.Material(new F.Vector(1, 1, 1),
    new F.Vector(0, 0, 0), 0.15, 1, 0), label: "glossy" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lamp, material: material(0, 0, 0.5), label: "lamp" }));
} else if (${BLACKGLASS}) {
  const a = 78 * Math.PI / 180, b = 38 * Math.PI / 180, n = [0, -Math.sin(b), -Math.cos(b)];
  const p = (s, t) => [s, -t * Math.cos(a), t * Math.sin(a)];
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5]], [[-0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 1]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1), label: "entry" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[p(-0.5, -0.5), p(0.5, -0.5), p(0.5, 0.5)], [p(-0.5, -0.5), p(0.5, 0.5), p(-0.5, 0.5)]].flatMap((t) =>
    [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 0, 0, 1, 1.5), label: "blackglass" }));
} else if (${THINSHELL}) {
  const octa = (r, out) => [1, -1].flatMap((x) => [1, -1].flatMap((y) => [1, -1].flatMap((z) => {
    const v = [[x, 0, 0], [0, y, 0], [0, 0, z]], t = x * y * z * out > 0 ? v : [v[0], v[2], v[1]];
    return [...t.flatMap((p) => p.map((c) => c * r)), ...t.flatMap((p) => p.map((c) => c * out)), 0, 0, 0, 0, 0, 0];
  })));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [...octa(1, 1), ...octa(0.96, -1)],
    material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5, new F.Vector(0.02, 0.02, 0.02)), label: "thinshell" }));
  engine.config.maxBounces = 8;
} else if (${IOR1}) {
  const far = ${CASE === "ior1far" ? 2000 : 0}, quad = (z, s = 2) => [[[-s, -s], [s, -s], [s, s]], [[-s, -s], [s, s], [-s, s]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  const floor = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0), material: material(1, 0), label: "floor" }));
  if (far) floor.transform.move(0, 0, far);
  if (${CASE === "ior1sky"}) {
    const face = (k, s) => { const h = [100, 100, 0.5], at = (a, b) => { const q = [0, 0, 0.7]; q[k] += s * h[k]; q[(k + 1) % 3] += a * s * h[(k + 1) % 3]; q[(k + 2) % 3] += b * h[(k + 2) % 3]; return q; };
      const n = [0, 1, 2].map((j) => j === k ? s : 0); return [[at(-1, -1), at(1, -1), at(1, 1)], [at(-1, -1), at(1, 1), at(-1, 1)]].flatMap((t) => [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]); };
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [0, 1, 2].flatMap((k) => [...face(k, -1), ...face(k, 1)]),
      material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1, new F.Vector(0.5, 0.5, 0.5)), label: "slab" }));
    engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
  } else {
    if (${CASE !== "ior1open"}) {
      const tq = [[[-0.1, -2], [0.1, -2], [0.1, 2]], [[-0.1, -2], [0.1, 2], [-0.1, 2]]].flatMap((t) =>
        [...t.flatMap(([x, y]) => [x, y, 0.3 + 1.5 * x]), -1.5, 0, 1, -1.5, 0, 1, -1.5, 0, 1, 0, 0, 0, 0, 0, 0]);
      const pane = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: far ? tq : quad(1, ${CASE === "ior1seam" ? 100 : 2}),
        material: ${CASE === "ior1far" || CASE === "ior1seam" ? "new F.Material(new F.Vector(0.25, 0.25, 0.25), new F.Vector(0, 0, 0), 0, 0, 1, 1)" : CASE === "ior1pane" ? "new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1)" : "material(1, 0)"}, label: "pane" }));
      if (far) pane.transform.move(0, 0, far);
    }
    if (far) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0.5),
      material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1), label: "pane2" })).transform.move(0, 0, far);
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, far + 2), new F.Vector(1, 1, 1), 10, 0.001));
  }
} else if (${SMOOTHEMIT}) {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const p = (u, v) => { const q = [0, 0, 0]; q[k] = 2 * s; q[(k + 1) % 3] = 2 * u; q[(k + 2) % 3] = 2 * v; return q; };
    const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)], n = (c) => c.map((x) => -Math.sign(x) / Math.sqrt(3));
    for (const t of s < 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]]) box.push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
  }
  const emit = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, material: material(0, 0, 0.5), label: "smoothemit" }));
  if (${CASE === "mirroremit"}) emit.transform.scale(new F.Vector(-1, 1, 1));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5]], [[-0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: material(1, 0), label: "sheet" }));
  if (${CASE !== LAMP_CASE}) engine.renderer = "rasterizer";
} else if (${SMOOTHPLASTIC}) {
  const a = 80 * Math.PI / 180, n = [0, Math.sin(a), Math.cos(a)], p = (s, t) => [s, t * Math.cos(a), -t * Math.sin(a)];
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[p(-1, -1), p(1, -1), p(1, 1)], [p(-1, -1), p(1, 1), p(-1, 1)]].flatMap((t) =>
    [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 0, 1.5), label: "plastic" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lamp, material: material(0, 0, 0.5), label: "lamp" }));
} else if (${SMOOTHPOINT}) {
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 0, 0, 0, 1.5), label: "plastic" }));
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 5), new F.Vector(1, 1, 1), 2.5 * Math.PI, 0.5));
} else if (${MULTI !== undefined}) {
  const quad = [...[[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), 10, 0, 0, 10, 0, 0, 10, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0];
  const mat = ${CASE === "roughglassdelta"} ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.8, 0, 1, 1.5)
    : Object.assign(new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.9, 1, 0), { anisotropy: 0.9 });
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad, material: mat, label: "multi" }));
  if (${CASE === "brushedsky"}) engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
  else if (${CASE === "brushedarea"}) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, material: material(0, 0, 0.5), label: "lamp" }));
  else engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 2), new F.Vector(1, 1, 1), ${CASE === "roughglassdelta" ? 200 : 4}, ${CASE === "brushedsphere" ? 0.4 : 0}));
  engine.config.maxBounces = 1;
} else if (${EMITPASS}) {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = (z, n) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]);
  if (${CASE === "coatemit"}) {
    const m = Object.assign(new F.Material(black, white, 1, 0, 0, 1), { coat: 1, coatRoughness: 0.03, coatIor: 1.5, coatTint: new F.Vector(1, 0, 0) });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, 0, 1]), material: m, label: "emit" }));
  } else if (${CASE === "coatemit0" || CASE === "coatemit70" || CASE === "coatemit0edge"}) {
    const a = 70 * Math.PI / 180, n = ${CASE === "coatemit70"} ? [0, Math.sin(a), Math.cos(a)] : [0, 0, 1];
    const tint = ${CASE === "coatemit0"} ? new F.Vector(0.04, 0.25, 0.64) : ${CASE === "coatemit70"} ? new F.Vector(0.25, 0.25, 0.25) : new F.Vector(0, -0.5, 0.25);
    const m = Object.assign(new F.Material(black, white, 1, 0, 0, 1), { coat: 1, coatRoughness: 0, coatIor: 1.5, coatTint: tint });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, n), material: m, label: "emit" }));
  } else if (${CASE === "coatemitnee"}) {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, 0, 1]), material: new F.Material(white, black, 1, 0, 0, 1, undefined, undefined, 0), label: "floor" }));
    const m = Object.assign(new F.Material(black, new F.Vector(4, 4, 4), 1, 0, 0, 1), { coat: 1, coatRoughness: 0.03, coatIor: 1.5, coatTint: black });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(4, [0, 0, -1]), material: m, label: "lamp" }));
  } else {
    const m = Object.assign(new F.Material(black, white, 1, 0, 0, 1), { sheen: white, sheenRoughness: 0.5 });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, Math.sqrt(0.75), 0.5]), material: m, label: "sheen" }));
  }
} else if (${PRIMLAMP}) {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = (z) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  if (${CASE === "lampdirect"}) {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [2, 0, -1, 2.5, 0, -1, 2, 0.5, -1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], material: new F.Material(black, black, 1, 0, 0, 1), label: "aside" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 0), white, 0.5 * Math.PI * 0.25, 0.5));
  } else if (${CASE === "lampfront"}) {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(-2), material: new F.Material(black, black, 1, 0, 0, 1), label: "wall" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 0), white, 0.5 * Math.PI * 0.25, 0.5));
  } else {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0), material: new F.Material(black, black, 1, 0, 0, 1), label: "wall" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -2), white, 0.5 * Math.PI * 0.25, 0.5));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 1), white, 10, 0));
  }
} else if (${ENVZ}) {
  const img = new Float16Array(8 * 4 * 3);
  for (let y = 0; y < 4; y++) for (let x = 0; x < 8; x++) { const o = (y * 8 + x) * 3; if (x < 4) img[o] = 0.8 / 255; else img[o + 2] = 0.8 / 255; }
  engine.scene.environmentMap = { imageArray: img, imageSize: new F.Vector(8, 4), gamma: 1, exposure: 1 };
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  if (${LAMP_CASE === "envzref"}) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad, material: new F.Material(white, black, 0, 1, 0, 1.5), label: "mirror" }));
  if (${LAMP_CASE === "envztrans"}) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad, material: new F.Material(white, black, 0, 0, 1, 1), label: "pane" }));
  if (${CASE !== LAMP_CASE}) engine.renderer = "rasterizer";
} else if (${CUTOUT}) {
  const black = new F.Vector(0, 0, 0), quad = (z) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(-1), material: new F.Material(black, new F.Vector(0.8, 0.8, 0.8), 1, 0, 0, 1), label: "wall" }));
  const tex = new F.AlbedoTexture(await clearImage(${LAMP_CASE === "cutout" ? 0 : 128 / 255}));
  for (let i = 0; i < ${LAMP_CASE === "cutout" ? 12 : 1}; i++) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(i * 0.05), material: new F.Material(black, black, 1, 0, 0, 1), label: "cutout" + i })).albedo = tex;
  if (${CASE !== LAMP_CASE}) engine.renderer = "rasterizer";
} else if (${DISPERSIVE}) {
  const glass = Object.assign(new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5),
    { abbeNumber: 20 });
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [...half(-3), ...half(3)], material: glass,
    label: "glass" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lamp, material: material(0, 0, 0.5),
    label: "lamp" }));
} else {
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: half(-3), material: material(${CASE === "diffuse" || CASE === "changed" ? "1, 0" : "0, 1"}), label: "translucent" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: half(3), material: material(${CASE === "diffuse" || CASE === "changed" ? "1, 0" : "0.5, 0.5"}), label: "mix" }));
  const lit = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lamp, material: material(0, 0, ${CASE === "lamptexonly" || CASE === "rasterlamptexonly" ? 0 : 0.5}), label: "lamp" }));
  if (${CASE === "lamphalf"}) lit.albedo = new F.AlbedoTexture(await clearImage(128 / 255));
  if (${CASE === "lamptexel" || CASE === "lamptexonly" || CASE === "rasterlamptexonly"}) lit.emissive = new F.EmissiveTexture(await image(64, 64, 64));
  if (${CASE === "lamptexonly"}) engine.config.maxBounces = 0;
  if (${CASE === "rasterlamptexonly"}) engine.renderer = "rasterizer", engine.config.samplesPerPixel = 16;
  if (${CASE === "veiled" || CASE === "veiledlast"}) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, -0.125]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1), label: "veil" }));
  if (${CASE === "veiledlast"}) engine.config.maxBounces = 0;
  if (${CASE === "leafveiled" || CASE === "leafhalf"}) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, -0.125]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: material(1, 0), label: "veil" })).albedo = new F.AlbedoTexture(await clearImage(${CASE === "leafhalf" ? 128 / 255 : 0}));
}
engine.scene.ambientLight = new F.Vector(${BLACKGLASS || THINSHELL ? "1, 1, 1" : LEAFBOX || CASE === "scaled" || CASE === "cylinder" || ANISO !== undefined
  || COATED !== undefined ? "0.9, 0.9, 0.9" : "0, 0, 0"});
engine.camera.position = new F.Vector(${HIDDEN ? "5, 0, 3" : CASE === "ior1sky" ? "0, 0, 0.1" : CASE === "ior1far" ? "0, 0, 2000.7" : IOR1 ? "0, 0, 0.5" : SMOOTHEMIT || CASE === "brushedsphere" ? "0, 0, 1.5" : LEANING || MIRRORED || THINSHELL ? "0.3, 0.1, 3" : placed(LAMP_CASE) + ", 0, " + away(LAMP_CASE)});
engine.camera.direction = new F.Vector(0, 0);
engine.camera.fov = ${HIDDEN ? 60 : RASTER || CASE === "cylinder" ? 40 : BLACKGLASS ? 0.1 : 1};
engine.renderer.render();
</script>`;

const profile = mkdtempSync(join(tmpdir(), "flexlight-webgl2-"));
let browser;
// The browser and every process it started, in its own process group, then its profile
const stop = () => browser && spawnSync("pkill", ["-KILL", "-g", String(browser.pid)]);
const finish = (code) => { stop(); rmSync(profile, { recursive: true, force: true }); process.exit(code); };
process.on("exit", stop);
// Ended from outside, by a time limit say, which raises no exit by itself
for (const signal of ["SIGTERM", "SIGINT", "SIGHUP"]) process.on(signal, () => finish(1));
const server = createServer((req, res) => {
  if (req.method === "POST") {
    let body = "";
    req.on("data", (chunk) => body += chunk).on("end", () => {
      res.end();
      const { pixels, floats, renderer } = JSON.parse(body);
      // Each half's mean of (r + g + b) / 3, of the columns more than two away from the middle, and its standard error
      const half = (x) => { let sum = 0, squares = 0, n = 0; for (let p = 0; p < SIZE * SIZE; p++) if (x * (p % SIZE + 0.5 - SIZE / 2) > 2) {
        // Brushed metal's 0.9 lies halfway between two of the canvas's steps, so that its averaged light is read itself
        const v = BRUSHED || SMOOTHEMIT || CASE === "rasterlamptexonly" ? (floats[4 * p] + floats[4 * p + 1] + floats[4 * p + 2]) / 3 : (pixels[4 * p] + pixels[4 * p + 1] + pixels[4 * p + 2]) / 765; sum += v, squares += v * v, n++; }
        return [sum / n, Math.sqrt((squares / n - (sum / n) ** 2) / n)]; };
      const [[left, leftError], [right, rightError]] = [half(-1), half(1)];
      console.log(`${renderer}: halves ${left.toFixed(4)} ± ${leftError.toFixed(4)} and ${right.toFixed(4)} ± ${rightError.toFixed(4)} of ${LEFT.toFixed(4)} and ${RIGHT.toFixed(4)}`);
      // The rasterizer's twins mirror each other across the middle: each left pixel less its mirror image on the right,
      // whose mean is the halves' difference, and its standard error
      const pairs = [], value = (p) => (pixels[4 * p] + pixels[4 * p + 1] + pixels[4 * p + 2]) / 765;
      for (let p = 0; p < SIZE * SIZE; p++) if (p % SIZE + 0.5 - SIZE / 2 < -2) pairs.push(value(p) - value(p + SIZE - 1 - 2 * (p % SIZE)));
      const difference = pairs.reduce((a, b) => a + b) / pairs.length;
      const differenceError = Math.sqrt(pairs.reduce((a, d) => a + (d - difference) ** 2, 0) / (pairs.length - 1) / pairs.length);
      if (RASTER) console.log(`halves differ by ${difference.toFixed(4)} ± ${differenceError.toFixed(4)}`);
      if (CASE === "cylinder") console.log(`columns within ${(100 * deviation(value, SIZE)).toFixed(2)}% of their mirror images`);
      const lit = Array.from({ length: SIZE * SIZE }, (_, p) => value(p)), mean = lit.reduce((a, b) => a + b) / lit.length;
      // Each channel's mean over the image and its standard error
      const channels = [0, 1, 2].map((k) => {
        const v = Array.from({ length: SIZE * SIZE }, (_, p) => DISPERSIVE || SKYLIT || PAST || EMITPASS || PRIMLAMP ? floats[4 * p + k] : pixels[4 * p + k] / 255);
        const m = v.reduce((a, b) => a + b) / v.length;
        return [m, Math.sqrt(v.reduce((a, x) => a + (x - m) ** 2, 0) / v.length / v.length)]; });
      if (ENVZ) console.log(`${CASE} rgb ${channels.map(([m]) => m.toFixed(4)).join(", ")} want ${LAMP_CASE === "envzref" ? "red" : "blue"}`);
      if (CUTOUT) console.log(`${CASE} ${mean.toFixed(4)} of ${(LAMP_CASE === "cutout" ? 0.8 : 0.8 * 127 / 255).toFixed(4)}`);
      if (EMITPASS) console.log(`${CASE} rgb ${channels.map(([m]) => m.toFixed(4)).join(", ")}`);
      if (PRIMLAMP) console.log(`${CASE} ${channels[0][0].toFixed(4)} of ${LEFT.toFixed(4)}`);
      if (DISPERSIVE) console.log(`channels ${channels.map(([m, e]) => `${m.toFixed(4)} ± ${e.toFixed(4)}`).join(", ")}`
        + " of 0.5");
      if (COATED) console.log(`channels ${channels.map(([m]) => m.toFixed(4)).join(", ")} of `
        + COATED.map((c) => (0.9 * c).toFixed(4)).join(", "));
      const light = floats.reduce((a, v, i) => a + (i % 4 ? 0 : v), 0) / SIZE ** 2;
      const bumpError = BUMPWHITE ? Math.sqrt(Array.from({ length: SIZE * SIZE }, (_, p) => (floats[4 * p] - light) ** 2).reduce((a, b) => a + b, 0) / SIZE ** 4) : 0;
      if (CASE in BRIGHT) console.log(`light ${light.toFixed(1)} of ${BRIGHT[CASE].toFixed(1)}`);
      if (BUMPWHITE) console.log(`${CASE} ${light.toFixed(4)} ± ${bumpError.toFixed(4)} of 1`);
      if (CLOSED) console.log(`${lit.filter((v) => v > 0).length} of ${lit.length} pixels lit`);
      if (LIT !== undefined) console.log(`lamplit ${mean.toFixed(4)} of ${LIT}`);
      if (PANE) console.log(`floor ${mean.toFixed(4)}`);
      if (THINSHELL) console.log(`thinshell ${mean.toFixed(4)}`);
      if (HIDDEN || LEANING) console.log(`${HIDDEN ? "wall" : "sheet"} mean ${mean.toExponential(2)}, ${lit.filter((v) => v > 0).length} of ${lit.length} pixels lit`);
      if (GLASS) console.log(`channels ${channels.map(([m]) => m.toFixed(4)).join(", ")} of `
        + TINT.map((a) => ((GLASS[5] ?? 0) + GLASS[0] * a ** GLASS[1]).toFixed(4)).join(", "));
      const WHITE = GLOSSY || SQUARE && !COATED && CASE !== "sheen" && CASE !== "velvet", within = (v, error, truth) => WHITE ? v / truth > 0.99 && v / truth - 1 < 0.5 / 255 / truth : FURNACE ? Math.abs(v - truth) < 4 * error : Math.abs(v / truth - 1) < (SQUARE || LEAFBOX || PLATE || MIRRORED ? Math.max(0.005, 0.5 / 255 / truth) : 0.02);
      finish(/SwiftShader/.test(renderer) && (CASE in BRIGHT ? Math.abs(light / BRIGHT[CASE] - 1) < 0.03 : BUMPWHITE ? Math.abs(light - 1) <= 4 * bumpError + 1e-4 : CLOSED || CASE === "ior1opaque" ? mean === 0 : LIT !== undefined ? Math.abs(mean - LIT) <= 0.03 * LIT : HIDDEN || LEANING ? mean < 1e-4 && lit.filter((v) => v > 0).length <= 0.01 * lit.length : CASE === "cylinder" ? deviation(value, SIZE) < 0.02 : RASTER ? Math.abs(difference) < 4 * differenceError
        : BUMPED ? bumped(lit, SIZE)
        : CASE === "groove" ? grooved(lit, SIZE, 6)
        : CASE === "sun" ? (console.log(`sun ${mean.toFixed(4)} of ${(SUNLIT / 800).toFixed(4)}`), Math.abs(mean * 800 / SUNLIT - 1) < 0.02 && Math.max(leftError, rightError) < 0.001)
        : THINSHELL ? mean > 0.7
        : PANE ? mean > 0.5 * 5 * Math.SQRT1_2 / (Math.PI * 4.5)
        : DISPERSIVE ? channels.every(([m, e]) => Math.abs(m - 0.5) < 4 * e && e * SIZE < 0.01)
        : COATED ? channels.every(([m], k) => within(m, 0, 0.9 * COATED[k]))
        : EMITPASS ? (CASE === "coatemit" ? channels[0][0] > 0.94 && channels[0][0] < 0.98 && channels[1][0] < 1e-3 && channels[2][0] < 1e-3 : CASE === "coatemit0" ? floats.every((v) => typeof v === "number" && Number.isFinite(v)) && [0.1920, 0.4800, 0.7680].every((w, k) => Math.abs(channels[k][0] - w) < 0.005) : CASE === "coatemit70" ? floats.every((v) => typeof v === "number" && Number.isFinite(v)) && channels.every(([m]) => Math.abs(m - 0.3407) < 0.005) : CASE === "coatemit0edge" ? floats.every((v) => typeof v === "number" && Number.isFinite(v)) && [0, 0, 0.4800].every((w, k) => Math.abs(channels[k][0] - w) < 0.005) : CASE === "coatemitnee" ? channels.every(([m]) => m < 1e-3) : channels.every(([m]) => Math.abs(m - 0.7329) < 0.015))
        : ENVZ ? (LAMP_CASE === "envzref" ? channels[0][0] > 0.7 && channels[2][0] < 0.05 : channels[2][0] > 0.7 && channels[0][0] < 0.05)
        : CUTOUT ? Math.abs(mean - (LAMP_CASE === "cutout" ? 0.8 : 0.8 * 127 / 255)) < (CASE !== LAMP_CASE ? 0.01 : 0.03)
        : PRIMLAMP ? channels.every(([m]) => CASE === "lampbehind" ? m < 1e-4 : Math.abs(m - 0.5) < 0.005)
        : GLASS ? channels.every(([m], k) => Math.abs(m / ((GLASS[5] ?? 0) + GLASS[0] * TINT[k] ** GLASS[1]) - 1) < (GLASS[0] === 0.4947 ? 0.02 : 0.005))
        : within(left, leftError, LEFT) && within(right, rightError, RIGHT)) ? 0 : 1);
    });
    return;
  }
  if (req.url === "/") return res.setHeader("Content-Type", "text/html"), res.end(PAGE);
  if (!req.url.startsWith("/public/build/") && !/^\/test\/(bright|bumped|cylinder|faces|lamplit|groove|moved|origin|solid|sun)\.mjs$/.test(req.url)) return res.writeHead(404), res.end();
  res.setHeader("Content-Type", "text/javascript");
  res.end(readFileSync(new URL(".." + req.url, import.meta.url)));
}).listen(0, () => {
  browser = spawn(process.env.CHROMIUM ?? "chromium", ["--headless=new", "--ozone-platform=headless", "--disable-features=Vulkan",
    "--disable-vulkan-surface", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--no-first-run",
    `--user-data-dir=${profile}`, `http://localhost:${server.address().port}/`], { stdio: "ignore", detached: true,
    // Without the Vulkan loader's variables, which a GPU's driver in them would let ANGLE render on in place of SwiftShader
    env: Object.fromEntries(Object.entries(process.env).filter(([name]) => !name.startsWith("VK_"))) });
});
setTimeout(() => { console.log("no result within 240 s"); finish(1); }, 240000);
