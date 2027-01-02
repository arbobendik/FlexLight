// Furnace test of the WebGPU path tracer, headless on Dawn after `bash ./build-script`: a closed, lossless prism of
// glass or of a perfect mirror (argument glass or mirror), faceted with smooth normals, under white ambient light only,
// must come out white, path traced or through ReSTIR (argument pt or restir), which keeps only the mirror exact. Rays
// sampled to the wrong side of a facet lose no energy, so no pixel gains light, the image's mean stays at one and no
// pixel turns black. A square of white metal of roughness 0.5 (argument metal), facing the camera at a cosine of
// 0.5 across its narrow view, returns all the light it receives, as white metal takes none, however often light meets its facets:
// one, to which the image's mean comes within 1% from below, the error of the fit FlexKernels takes those bounces from, and
// which it passes by no more than four standard errors of its pixels', the bounces weighing single samples above one, and pixel 0 draws other random numbers each frame. A square of a white opaque dielectric of IOR
// 1.5 and roughness 0.2 (argument dielectric) in its place holds the diffuse of what its Fresnel does not reflect
// beside that reflection's single-scatter albedo, together 1, all it receives, which the mean meets
// likewise. Its diffuse samples each carry all of the light, so its pixel 0 need not vary. The rasterizer shading a
// white square in a sphere light's random points (argument raster) has pixel 0 draw other random numbers each frame as
// well.
// Built in object space and turned by its instance's scale (1, 2, 1), its normals those of the object (mode scaled), the
// metal's square holds its albedo still, and the rasterizer's, beside one built in world space, the same mean: the
// halves' difference within four standard errors of it, which the frames' differences give.
// The prism of white diffuse in a closed box emitting white in place of the ambient light (argument lit) must come out
// white too: rays sampled to the wrong side of a facet, without a density, take the full weight of the emission they
// meet. Light sampling's noise lets its single pixels exceed one, and ReSTIR's fall below a half; its mean stays at one.
// A white sheet of Blender's Translucent BSDF in that box (argument translucent), its left half translucent alone, its
// right half wound the other way and half diffuse, shading normals tilted to (0.95, 0, 0.3122499) off the face, comes
// out white within four standard errors path traced, light all around sampled and the diffuse lobe's transmission
// entering no medium, and within 2% through ReSTIR, which reconnects through it. Lit only from behind by a black square
// of side 4 emitting white a quarter below it (argument backlit), its untilted left half carries the square's view of its
// center, 4 / PI * s * atan(s) for s = 2 / hypot(2, 0.25), and its right half half of it, within 2%, of direct light
// alone (mode direct, 1024 frames, their standard error 0.4%, that of 64 frames 1.5%), path traced or
// through ReSTIR; as well behind a clear sheet of IOR 1 between (argument veiled),
// which shadow rays pass straight through, and behind one whose texture's texels are all clear (argument leafveiled); behind
// black ones of alpha 128, 127 / 255 of it (argument leafhalf), and with the sheet of IOR 1 as well (argument leafpane).
// Of black texels of alpha 128 itself, the square gives 128 / 255 (argument lamphalf), of emissive ones of 64, 64 / 255 (argument lamptexel). Under a white sheen of roughness 0.5 over black (argument sheen), the
// metal's square holds the sheen's directional albedo at that cosine, 0.2671 by midpoint quadrature, which the
// mean meets within four standard errors; over white diffuse (argument sheenwhite), no more light than it receives, within
// four standard errors, and within 1% of it. The sheen's noise lets single pixels of either exceed it. Of anisotropy 1
// (argument aniso), its tangent Blender's default, radial about z through the middle of its prototype's bounds, which a
// triangle of no area at x = 10 moves so that it runs along the view where seen, the white metal returns
// all it receives too, within the same bounds, and turned a quarter about the normal (argument anisoturned). Of 4096 frames, cylinder.mjs' cylinders (argument
// cylinder). A white diffuse sphere of radius 1 beside a clear shell of IOR 1
// and radius 2 above it, under a uniform environment map of white (argument shell), returns all it receives: its sky
// light passing the shell reaches the sphere's light sampling and its escapes alike and counts once, the image's mean
// within four standard errors of one path traced and within 2% through ReSTIR. A closed slab 4 x 4 x 0.05 at z = 1, smooth
// with its corner normals averaged over the faces meeting there, its face away from the white wall at z = 0 alone
// emitting and its others black (argument hidden), leaves the wall it hides that face from black, as light sampling's
// shadow rays end at the sampled point, short of it: a mean under 1e-4, path traced or by the rasterizer (mode raster) at
// most 1% of its pixels lit, through ReSTIR, whose reuse spreads light over every pixel, its mean alone. A white diffuse
// floor seen straight down through a pane 4 x 4 of rough clear glass of IOR 1, 0.25 above it, its normals tilted 37
// degrees off the face (argument pane), under a point light of intensity 5 at (1.5, 0, 1.5), shows the floor as without the
// pane, 5 cos(45 deg) / (PI * 4.5) beneath the light: the ray passing straight through starts at the pane, not lifted past
// the floor, within 3% path traced or through ReSTIR, the rough pane keeping 97.6% of it. A smooth one of albedo 0.25, tilted
// and with its floor at (500, 100, 900) (argument farpane), where a ray's place on it is rounded by more than BIAS, dims the lamp
// once, by the root of its albedo, and a clear one there under a white sky (mode sky) leaves the floor white and ends. As the Sheen BSDF's Ashikhmin
// distribution over black (argument velvet), the sheen's square holds that sheen's albedo at that cosine, 0.2800 by
// midpoint quadrature, within four standard errors. The metal's square of roughness 0.15 (argument glossy), white, in
// the closed box of the lit case, holds all it receives likewise,
// through ReSTIR no more than 0.2% above one, four times the spread of eight independent
// runs, whose pixels share samples: where light sampling skips it, the emission its reflection meets takes the full
// weight, and its mean stays at most one. The metal's square of roughness 0.2, black and opaque, its specular tinted
// (1, 0.5, 0.25) at level 0.5 (argument tint), holds the tinted reflection alone in each channel, (0.0593, 0.0498,
// 0.0450) by FlexKernels' sampling of its BSDF, within four standard errors path traced. Through ReSTIR, whose pixels
// share samples, the metal, dielectric, sheen and anisotropic squares meet their values within 2%, the sheen over white
// diffuse at most what it receives and within 2% of it. Under a smooth clear coat of IOR 1.5, its base diffuse and of
// specular level 0, the square at that cosine returns E_c + (1 - E_c) t^2 c (1 - R_i) / (1 - c t^2 R_i) per channel, E_c =
// 0.0892 the coat's own return by midpoint quadrature, R_i = 0.5963 its internal reflection, c the base's albedo and t
// the coat's tint, taken at each crossing, by what the coat's surface sends back down as well: over white (argument coatwhite) all it receives, within four standard errors and never above one
// plus them; over (0.8, 0.2, 0.05) (argument coatcolour) (0.6516, 0.1727, 0.1081); tinted (0.9, 0.6, 0.3) over white
// (argument coattint) (0.6652, 0.2577, 0.1242); over a white leaf, whose Translucent BSDF sends all it scatters out behind
// (argument coatleaf), all it receives, as neither of the two absorbs; each within four standard errors path traced;
// through ReSTIR each channel's mean over eight independent realisations within 2%. The prism's glass dispersing, of Abbe number 20
// (argument dispersive), returns white at every wavelength its path draws, and the channels' weights each integrate
// to one over the spectrum, integral w_c(λ) dλ = 1, so each channel meets one: within four standard errors path traced
// and, through ReSTIR, its channels' means over eight independent realisations within 2%, its single pixels above one
// or black at one wavelength. The metal's square set to transmit, of roughness 0.5 (argument clearmetal), is opaque all
// the same: its left half returns what its right half does, which isn't set to transmit, within 0.004. Path traced, its wavelength stratified over each pixel's samples, the pixels' spread
// about each channel's mean stays under 0.06 (0.03 measured; 0.18 drawn unstratified). A pane of the same glass with
// parallel faces (argument dispersivepane) sends every wavelength on the way it came, so that the white around it stays
// white in each pixel, each channel within 2% of one after 64 frames, path traced and through ReSTIR, without specks of
// colour. A closed slab 4 x 4 x 0.05,
// smooth, its corner normals the diagonals of the faces meeting there, lets light through from where rays enter it,
// not from a start lifted past its far side: of white Translucent BSDF lit from behind by the black square emitting
// white a quarter below it (argument slab), more than half of it; of rough clear glass of IOR 1.5 a quarter above the
// pane's floor (argument glasspane), the floor more than half as bright as without it, path traced. A closed box whose
// walls emit 0.75 and mirror 0.25 (argument lamp) comes out white, 0.75 / (1 - 0.25), though each reflected ray passes a
// black point light: the light's number, 1, is the box's, whose wall behind it the ray going on must still meet.
// A white opaque sheet whose shading normals lie 108 degrees off its face (argument leaning), over a square behind it
// that emits white up at its back, stays black, as its front sees nothing but black: its rays start on the face's side
// of it, not lifted along the normal to its back. Rasterized (mode raster), a thin plate whose normals lie 109 degrees
// off its front and 30 off the view returns its far point light's 2.5e7 cos(30 deg) / (PI * 4000^2), within 0.5%, which
// shadow rays started behind the plate lose.
// An .obj file's square bears the image of a white upper and a black lower half (argument upright) the right way up, as
// its v grows up the image, on the left; on the right, read as a file whose v grows down (vDown), upside down.
// A white box wound and smooth outward, mirrored along x by its transform (argument mirrored), returns the plate's value
// from its front under the plate's light, path traced and rasterized (mode raster), not its inside drawn or its front's
// normals taken for its back's.
// lamplit.mjs's lamps light a floor in an edge's soft shadow and near them (arguments edge and near) by their whole cones,
// path traced and rasterized (mode raster), and a leaf whose plane cuts one (argument cut); floor and leaf 300 away from
// the origin too (arguments nearfar and cutfar); rasterized, a leaf shut off by another (arguments shut and shutfar).
// bumped.mjs's floor under normal maps (argument bumped), path traced and rasterized.
// A square seen in the middle of an image's last column (argument border), whose rows are white to the fourth of eight and
// black from there, shines white in its third row on the left; on the right, in the middle of the last row, half as
// bright, as the image repeats: a neighbour texel past the border is the first one of the same row or column.
// webgl2.mjs's coloured glass, closed and a pane (arguments glassemitter, glassthrough, glasslamp, glassfrosted and
// glasspanel), returns the same values, and a white wall lit by a lamp of 20 in the middle of such a block of IOR 1 and edge 1,
// 2.5 away and at a cosine of 0.6 (argument glasswall), 12 / (PI * 6.25) a^0.625, with a clear open pane within the block too
// (argument glasslayer), and through the block's side alone, an open pane that absorbs nothing (argument glassopen),
// 12 / (PI * 6.25), within 0.5%, the frosted and ReSTIR's 2%. A lamp's light starts on its surface, on average two thirds of
// its radius nearer than its middle, and is absorbed over that much less.
// The metal's square drawing two samples per pixel in the middle third of its frames (mode samples) holds its albedo still,
// as a frame is the mean of its samples, however many. Black until its last frame but one and white in the last (mode
// changed), it has its albedo in that one frame through ReSTIR, within 2%, whose black samples weigh nothing there. That one
// frame may have black pixels, where a sample of the rough metal leaves into the square.
// A scene without any object (argument empty), as a page draws until its first one is loaded, shows the ambient light in
// every pixel, path traced, through ReSTIR and rasterized (mode raster), without an error of the device.
// The edge's floor averaged over 4 frames, the least the page's slider asks for (mode reprojections), for 256 frames: an
// average of weights from 0 to 1 stays between the least and the greatest of what it averages, so each pixel of each
// frame's picture lies between its own single frames until then, half floats' rounding beside it, and no picture
// scatters more over its pixels than the single frames do.
// The edge's floor averaged over the page's 32 frames and at rest (mode still): the newest frame weighing 1 / 32, a picture holds
// independent frames by weights 31^k / 32^(k + 1), whose squares sum to 1 / 63, so its pixels scatter 1 / sqrt(63) of a single
// frame's, within 5%, from frame 96 on, the light's slope over the image taken off both, and its mean is theirs within 1%.
// Two samples per pixel in the edge's first third of the frames and one from then on (mode fewer): the frames draw random
// numbers of their own, so the pixels of none of the later ones correlate with those of any earlier one, within five
// standard errors, 1 / 64 each over the 4096 pixels, beside which the light's slope over the image is lost.
// solid.mjs's rays from inside closed solids (argument solid) all meet them, those laid in a face's plane where they say, and its
// plate of triangles of 2 mm leaves the floor beneath it black (argument plate), path traced and rasterized.
// moved.mjs's square shines white in every pixel (argument moved), and so does origin.mjs's mirror (argument origin).
// A floor of albedo 0.01 under a black .hdr sky of 64 x 32 whose one texel of 128000, twice what half floats hold,
// stands over it (argument sun) returns a hundredth of that texel's light whole, integrated over its filtered pixel's
// solid angle and cosine, within 2%: no sky is cut unasked.
// Mode lost counts the frames after the device was lost at the eighth, which a new renderer on a new device draws.
// A scene without an environment map draws by the path tracer without a sky; in mode sky it expects one that never comes, and
// draws by the one with it.
import { spawnSync } from "node:child_process";
import { create, globals } from "webgpu";
import { bumped, instanceBumped } from "./bumped.mjs";
import { grooved, instanceGroove } from "./groove.mjs";
import { SUNLIT, instanceSun } from "./sun.mjs";
import { deviation, instanceCylinders } from "./cylinder.mjs";
import { FACES, instanceFace } from "./faces.mjs";
import { BRIGHT, instanceBright } from "./bright.mjs";
import { away, instanceLamplit, LAMPLIT, placed } from "./lamplit.mjs";
import { instanceMoved } from "./moved.mjs";
import { instanceOrigin } from "./origin.mjs";
import { aimed, instancePlate, instanceSolids, passed } from "./solid.mjs";

// The slab's and the pane's means, against half their light, hold at 16 x 16 pixels after 16 frames, far above their
// noise; glass keeps 64 x 64, its few black pixels the loss it guards against
const LOW = process.argv[2] === "farpane" || process.argv[2] === "slab" || process.argv[2] === "glasspane" || process.argv[2] === "thinshell" || process.argv[2] === "dispemit" || process.argv[2] === "hdri2x1" || process.argv[2] === "hdri4x1" || process.argv[2] === "coatemit" || process.argv[2] === "coatemitnee" || process.argv[2] === "coatemitred" || process.argv[2] === "sheenemit" || process.argv[2] === "lampdirect" || process.argv[2] === "lampfront" || process.argv[2] === "lampbehind" || process.argv[2] === "envzsky" || process.argv[2] === "envzref" || process.argv[2] === "envztrans" || process.argv[2] === "cutout" || process.argv[2] === "cutouthalf";
const SIZE = LOW ? 16 : 64, FRAMES = process.argv[2] === "cylinder" ? 4096 : process.argv[2] === "groove" ? 1024 : process.argv[3] === "direct" ? 1024 : process.argv[3] === "still" ? 288 : process.argv[3] === "reprojections" ? 256 : LOW ? 16 : 64, SIDES = 6, DIELECTRIC = 1, [MATERIAL, MODE] = process.argv.slice(2);
const S = 2 / Math.hypot(2, 0.25), BACKLIT = 4 / Math.PI * S * Math.atan(S) * (MATERIAL === "leafhalf" || MATERIAL === "leafpane" ? 127 / 255 : MATERIAL === "lamphalf" ? 128 / 255 : MATERIAL === "lamptexel" || MATERIAL === "lamptexonly" ? 64 / 255 : 1), PANE = 5 * Math.SQRT1_2 / (Math.PI * 4.5), SHEEN = 0.2671, VELVET = 0.2800;
// Where the far pane stands, and what its floor shows under the lamp at (1, 0.5, 2.5) from it or the white sky
const FAR = [500, 100, 900], FARPANE = process.argv[3] === "sky" ? 1 : Math.sqrt(0.25) * 10 * 2.5 / (Math.PI * 7.5 ** 1.5);
const TINT = [0.0593, 0.0498, 0.0450];
const COATED = { coatwhite: [1, 1, 1], coatcolour: [0.6516, 0.1727, 0.1081], coattint: [0.6652, 0.2577, 0.1242], coatleaf: [1, 1, 1] };
// The glass's value where it absorbs nothing, the way through it, a lamp's less 2 / 3 of its radius, its depth, 0 of a plane, what lies in or behind it, and the bounces
const FROST = MATERIAL === "glassfrosted" || MATERIAL === "glasspanel", TINTS = FROST ? [0.97, 0.84, 0.67] : [0.9, 0.5, 0.2];
const GLASS = { glassemitter: [0.864, 0.8, 2, -0.8, 7], glassthrough: [0.864 * 0.96, 0.8, 0.8, -1, 2], glasslast: [0.864 * 0.96, 0.8, 0.8, -1, 1], glasslamp: [3.84 / (Math.PI * 1.16 ** 1.5),
  0.5 + 1.16 ** 0.5 - 0.02 / 3, 2, -0.5, 1], glassfrosted: [0.4984, 4 - 0.1 / 3, 5, 0, 0], glasspanel: [0.4984, 0, 0, 0, 7], glasswall: [12 / (Math.PI * 6.25), 0.625 - 0.02 / 3, 1, 0, 7], glasslayer: [12 / (Math.PI * 6.25), 0.625 - 0.02 / 3, 1, 0, 7], glassopen: [12 / (Math.PI * 6.25), 0, 0, 0, 7] }[MATERIAL];
// The channels' values a coat or the dispersive prism meets
const CHANNELS = MATERIAL === "dispersive" ? [1, 1, 1] : COATED[MATERIAL];
// Through ReSTIR, whose pixels share samples, a coat row or the dispersive row is eight independent realisations: this
// file run again with each index as a third argument, which seeds the pairings and starts the frame counter apart, each
// channel the mean of the eight within 2% of its value
const REALISATION = Number(process.argv[4] ?? 0);
if (CHANNELS && MODE === "restir" && process.argv[4] === undefined) {
  const runs = Array.from({ length: 8 }, (_, k) =>
    spawnSync(process.execPath, [process.argv[1], MATERIAL, MODE, String(k)], { encoding: "utf8" }));
  const realised = runs.map((r) => r.stdout.match(/^channels ([0-9., ]+) of/m)[1].split(", ").map(Number));
  const means = [0, 1, 2].map((k) => realised.reduce((a, r) => a + r[k], 0) / realised.length);
  console.log(`channels ${means.map((m) => m.toFixed(4)).join(", ")} of ${CHANNELS.join(", ")}`
    + `, of 8 realisations ${realised.map((r) => r.map((m) => m.toFixed(4)).join(" ")).join("; ")}`);
  process.exit(runs.every((r) => r.status === 0)
    && means.every((m, k) => Math.abs(m / CHANNELS[k] - 1) < 0.02) ? 0 : 1);
}
// ReSTIR shuffles its pairings with Math.random, seeded here so that every run is the same, each realisation its own
let seed = 1 + REALISATION;
Math.random = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296;
Object.assign(globalThis, globals);
const gpu = create([]);
let device, estimate, picture;
// Compiles asked for that are not over. While one is, a scene may be drawn by a path tracer it changes from, one with lamps
// where it has none say: no frame of that counts, and no row ends with a compile under way, in which Dawn crashes
let pending = 0;
// The renderer's own estimate of each frame, layer 0 of its temporal input, kept readable
let mipNans = 0;
const hookDevice = (d) => {
  // Firefox's compiler, naga, refuses a whole shader for a storage texture as a function's argument, and for a function
  // returning a value that ends in a loop, without a return after it
  const createShaderModule = d.createShaderModule.bind(d);
  d.createShaderModule = (desc) => {
    for (const [, name, head, body] of desc.code.matchAll(/^fn (\w+)\(([^{]*)\{([^]*?)^\}/gm))
      if (/texture_storage_/.test(head) || /->/.test(head) && /^ {4}loop\b/.test(body.match(/^ {4}[^\s{}].*$/gm)?.at(-1)))
        console.error(`Firefox refuses ${name}`), process.exit(1);
    // What a scene has no material for stands in no path tracer of it, as the driver compiles it for seconds: unfolded, a plain
    // metal's took 30 s in place of 6
    if (/^fn compute\(/m.test(desc.code) && engine.renderer.type === "pathtracer") for (const [name, used] of [["reliefAhead", engine.scene.relief], ["bounceOn", engine.scene.roughGlass], ["lampLeft", engine.scene.lamps]])
      if (!used && new RegExp(`^fn ${name}`, "m").test(desc.code)) console.error(`the path tracer compiles ${name} for a scene without`), process.exit(1);
    return createShaderModule(MATERIAL === "solid" ? { ...desc, code: aimed(desc.code) } : desc);
  };
  // ReSTIR's passes are asked for side by side, all before the first is ready, so that the first picture waits for the
  // longest to compile, not for the sum of all; one asked for without a promise holds up all behind it
  let ready = false;
  const passes = (compile) => (desc) => {
    const pipeline = compile(desc);
    if (!desc.compute.entryPoint.startsWith("restir")) return pipeline;
    // The first of a new set, where the page asks for another
    ready &&= desc.compute.entryPoint !== "restir_initial";
    if (ready || !(pipeline instanceof Promise)) console.error(`${desc.compute.entryPoint} compiles only after another or holds up the next`), process.exit(1);
    return pipeline.then((compiled) => (ready = true, compiled));
  };
  // A path tracer with lamps in, asked for before a lamp shines, is a second compile that the first picture waits for
  const counted = (compile) => (desc) => {
    if (desc.compute.entryPoint === "compute" && desc.compute.constants?.LAMPS && !engine.scene.lamps) console.error("a path tracer with lamps compiles for a scene without"), process.exit(1);
    const pipeline = compile(desc), ended = () => { pending--; };
    if (pipeline instanceof Promise) pending++, pipeline.then(ended, ended);
    return pipeline;
  };
  for (const name of ["createComputePipeline", "createComputePipelineAsync"]) d[name] = passes(counted(d[name].bind(d)));
  const createTexture = d.createTexture.bind(d);
  // The picture shown, averaged over the frames, is kept in the first layer of the path tracer's last pair of integer textures
  d.createTexture = (desc) => {
    const size = ArrayBuffer.isView(desc.size) ? Array.from(desc.size) : desc.size;
    // The rasterizer's own estimate, the last of its 2D float textures
    if (desc.format !== "rgba32float" || !Array.isArray(size)
      || (MATERIAL === "raster" || MODE === "raster" ? size.length !== 2 : size[2] !== 2))
      return desc.format === "rgba32uint" && size[2] === 2 ? picture = createTexture({ ...desc, size, usage: desc.usage | GPUTextureUsage.COPY_SRC }) : createTexture({ ...desc, size });
    return estimate = createTexture({ ...desc, size, usage: desc.usage | GPUTextureUsage.COPY_SRC });
  };
  const queue = d.queue, writeBuffer = queue.writeBuffer.bind(queue), writeTexture = queue.writeTexture.bind(queue);
  const bytes = (data) => data instanceof Float16Array ? new Uint8Array(data.buffer, data.byteOffset, data.byteLength) : data;
  queue.writeBuffer = (buffer, offset, data, start = 0, length) => data instanceof Float16Array
    ? writeBuffer(buffer, offset, bytes(data), start * 2, length === undefined ? undefined : length * 2) : writeBuffer(buffer, offset, data, start, length);
  queue.writeTexture = (texture, data, layout, size) => {
    if (texture.mipLevel > 0 && data instanceof ArrayBuffer) for (const v of new Float16Array(data)) if (Number.isNaN(v)) mipNans++;
    return writeTexture(texture, bytes(data), layout, ArrayBuffer.isView(size) ? Array.from(size) : size);
  };
  d.addEventListener("uncapturederror", (e) => { console.error(e.error.message); process.exit(1); });
};
Object.defineProperty(globalThis, "navigator", { value: { gpu: {
  requestAdapter: async () => {
    const adapter = await gpu.requestAdapter();
    const requestDevice = adapter.requestDevice.bind(adapter);
    adapter.requestDevice = async (desc) => {
      hookDevice(device = await requestDevice(desc));
      // A device destroyed in earnest, but for the reason of one its driver lost, which Dawn gives none in the middle of the work
      if (MODE === "lost") Object.defineProperty(device, "lost", { value: device.lost.then(({ message }) => ({ reason: "unknown", message })) });
      return device;
    };
    return adapter;
  },
  getPreferredCanvasFormat: () => "rgba8unorm"
} } });
// No window: frames follow the queue, the canvas is an offscreen texture, WebGL2's constants are read but unused
globalThis.requestAnimationFrame = (cb) => { (device?.queue.onSubmittedWorkDone() ?? Promise.resolve()).then(() => setTimeout(() => cb(0), 0)); return 0; };
globalThis.window = globalThis;
globalThis.addEventListener = globalThis.removeEventListener = () => {};
globalThis.document = { addEventListener: () => {} };
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const context = { configure(config) { this.config = config, this.texture = undefined; }, unconfigure() {},
  getCurrentTexture() { return this.texture ??= device.createTexture({ size: [canvas.width, canvas.height], format: this.config.format, usage: this.config.usage }); } };
const canvas = { clientWidth: SIZE, clientHeight: SIZE, width: SIZE, height: SIZE, style: {}, getContext: () => context,
  addEventListener: () => {}, removeEventListener: () => {}, requestPointerLock: () => {}, getRootNode: () => document, focus: () => {}, blur: () => {} };
const F = await import("../public/build/flexlight/flexlight.js");

// Hexagonal prism: flat facets whose corners carry the radial normal, flat caps; positions, normals, uvs per triangle
const corner = (i, y) => [Math.cos(2 * Math.PI * i / SIDES), y, Math.sin(2 * Math.PI * i / SIDES)];
const radial = (i) => [Math.cos(2 * Math.PI * i / SIDES), 0, Math.sin(2 * Math.PI * i / SIDES)];
const triangles = [];
const push = (p, n) => triangles.push(...p.flat(), ...n.flat(), 0, 0, 0, 0, 0, 0);
for (let i = 0; i < SIDES; i++) {
  push([corner(i, -1), corner(i, 1), corner(i + 1, 1)], [radial(i), radial(i), radial(i + 1)]);
  push([corner(i, -1), corner(i + 1, 1), corner(i + 1, -1)], [radial(i), radial(i + 1), radial(i + 1)]);
  push([[0, 1, 0], corner(i + 1, 1), corner(i, 1)], [[0, 1, 0], [0, 1, 0], [0, 1, 0]]);
  push([[0, -1, 0], corner(i, -1), corner(i + 1, -1)], [[0, -1, 0], [0, -1, 0], [0, -1, 0]]);
}
// groove.mjs's floor under a low sun (argument groove) sends up what the groove its bumps stand for does.
// A floor whose normal map paints it 53 degrees aslant (argument bumpwhite) stands for a relief, which sends all light back, whatever lies
// under it: black ground.
// The square of the metal, dielectric and raster cases, in the plane of normal (0, sqrt(3) / 2, 1 / 2) through the
// origin
const tilt = Math.sqrt(3) / 2, metal = [[-0.5, -0.5, tilt], [0.5, -0.5, tilt], [0.5, 0.5, -tilt], [-0.5, 0.5, -tilt]];
// Its corner k, that of the half on one side of x = 0 where the case sets two metals side by side
const part = (k, side) => MATERIAL === "clearmetal" ? [side * Math.max(0, side * metal[k][0]), metal[k][1], metal[k][2]] : metal[k];
// White glass of IOR 1.5 and roughness 1, seen from outside and from within, returns all light, as it takes none; where every
// sample returns exactly that, no spread allows for the rounding of the frames' sum in floats, which this does
const ROUGH_GLASS = { roughglass: 1, glassinside: 1 }, ROUNDING = 1e-4;
const sheen = MATERIAL === "sheen" || MATERIAL === "sheenwhite" || MATERIAL === "velvet";
const aniso = MATERIAL === "aniso" || MATERIAL === "anisoturned";
const square = MATERIAL === "metal" || MATERIAL === "glossy" || MATERIAL === "dielectric" || MATERIAL === "raster"
  || sheen || aniso || MATERIAL === "tint" || MATERIAL in COATED || MATERIAL === "clearmetal" || MATERIAL in ROUGH_GLASS;
const SCALE = MODE === "scaled" ? [1, 2, 1] : [1, 1, 1], twin = MATERIAL === "raster" && MODE === "scaled" ? 0.6 : 0;
const scaled = [0, tilt, 0.5].map((c, i) => c * SCALE[i]), length = Math.hypot(...scaled);
if (square) triangles.length = 0, [[0, 1, 2], [0, 2, 3]].forEach((t) => push(t.map((k) => part(k, -1).map((c, i) => (c + twin * (i === 0)) / SCALE[i])),
  t.map(() => scaled.map((c) => c / length))));
if (aniso) push([[10, 0, 0], [10, 0, 0], [10, 0, 0]], [[0, tilt, 0.5], [0, tilt, 0.5], [0, tilt, 0.5]]);
// The sheet of the translucent and backlit cases in the plane z = 0, of its left half x < 0 and right half x > 0, wound
// along z or against it and smooth along normal
const sheet = (x, z, normal) => [[[0, -3, 0], [x, -3, 0], [x, 3, 0]], [[0, -3, 0], [x, 3, 0], [0, 3, 0]]].forEach((t) =>
  push(z > 0 === x > 0 ? t : [t[0], t[2], t[1]], t.map(() => normal)));
if (MATERIAL === "glassinside") triangles.length = 0, [[0, 2, 1], [0, 3, 2]].forEach((t) => push(t.map((k) => metal[k]), t.map(() => [0, -tilt, -0.5])));
const LEAF = MATERIAL.startsWith("leaf"), backlit = MATERIAL === "backlit" || MATERIAL === "veiled" || LEAF || MATERIAL === "lamphalf" || MATERIAL === "lamptexel" || MATERIAL === "lamptexonly", thin = MATERIAL === "translucent" || backlit, tilted = MATERIAL === "translucent" ? 0.95 : 0;
const normal = [tilted, 0, Math.sqrt(1 - tilted * tilted)];
if (thin) triangles.length = 0, sheet(-3, 1, normal);
const material = MATERIAL === "mirror" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 1, 0)
  : MATERIAL === "metal" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.5, 1, 0)
  : MATERIAL === "glossy" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.15, 1, 0)
  : MATERIAL === "dielectric" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.2, 0, 0, 1.5)
  : sheen ? new F.Material(new F.Vector(...Array(3).fill(Number(MATERIAL === "sheenwhite"))), new F.Vector(0, 0, 0), 1, 0, 0, 1, undefined,
    undefined, undefined, undefined, new F.Vector(1, 1, 1), 0.5, undefined, undefined, undefined, MATERIAL === "velvet")
  : aniso ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.5, 1, 0, 1.5, undefined, undefined, undefined,
    undefined, undefined, undefined, 1, MATERIAL === "anisoturned" ? 0.25 : 0)
  : MATERIAL in COATED ? new F.Material(new F.Vector(...(MATERIAL === "coatcolour" ? [0.8, 0.2, 0.05] : MATERIAL === "coatleaf" ? [0, 0, 0] : [1, 1, 1])),
    new F.Vector(0, 0, 0), 1, 0, 0, 1.5, undefined, undefined, 0, MATERIAL === "coatleaf" ? new F.Vector(1, 1, 1) : undefined, undefined, undefined, undefined, undefined,
    undefined, undefined, 1, 0.03, 1.5,
    new F.Vector(...(MATERIAL === "coattint" ? [0.9, 0.6, 0.3] : [1, 1, 1])))
  : MATERIAL === "tint" ? new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 0.2, 0, 0, 1.5, undefined,
    new F.Vector(1, 0.5, 0.25), 0.5)
  : MATERIAL in ROUGH_GLASS ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 1, 1.5)
  : MATERIAL === "clearmetal" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.5, 1, 1)
  : MATERIAL === "raster" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0)
  : MATERIAL === "lit" ? new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1)
  : thin ? new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 1, 0, 0, 1, undefined, undefined, undefined, new F.Vector(1, 1, 1))
  : MATERIAL === "dispersive"
    ? Object.assign(new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5), { abbeNumber: 20 })
  : new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5);
const engine = new F.FlexLight(canvas);
if (MODE === "sky") engine.scene.expectsEnvironmentMap = true;
Object.assign(engine.config, { temporal: true, restir: MODE === "restir" || MODE === "changed", antialiasing: undefined, samplesPerPixel: MODE === "raster" && backlit ? 8 : 1, maxBounces: MODE === "direct" ? 0 : 32, ...(MODE === "reprojections" && { maxReprojections: 4 }), ...(MODE === "fewer" && { samplesPerPixel: 2 }) });
if (MATERIAL === "cylinder") await instanceCylinders(F, engine.scene);
else if (MATERIAL === "moved") await instanceMoved(F, engine.scene);
else if (MATERIAL === "origin") await instanceOrigin(F, engine.scene);
else if (MATERIAL === "solid" || MATERIAL === "plate") await (MATERIAL === "solid" ? instanceSolids : instancePlate)(F, engine.scene);
else if (MATERIAL in LAMPLIT) await instanceLamplit(F, engine.scene, MATERIAL);
else if (MATERIAL in FACES) await instanceFace(F, engine.scene, MATERIAL);
else if (MATERIAL in BRIGHT) await instanceBright(F, engine.scene, MATERIAL);
else if (MATERIAL === "bumped" || MATERIAL === "groove") {
  let drawn;
  document.createElement = () => ({ getContext: () => ({ drawImage: (image) => drawn = image, getImageData: () => ({ data: drawn.data }) }) });
  await (MATERIAL === "groove" ? instanceGroove : instanceBumped)(F, engine.scene, (...rgb) => ({ width: 4, height: 4, data: Uint8ClampedArray.from({ length: 64 }, (_, i) => [...rgb, 255][i % 4]) }));
}
else if (MATERIAL === "sun") await instanceSun(F, engine.scene, 0.01);
else if (MATERIAL === "pane") {
  const n = [Math.sin(37 * Math.PI / 180), 0, Math.cos(37 * Math.PI / 180)], black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const square = (h, z, normal) => [[[-h, -h], [h, -h], [h, h]], [[-h, -h], [h, h], [-h, h]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), ...normal, ...normal, ...normal, 0, 0, 0, 0, 0, 0]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(10, 0, [0, 0, 1]), material: new F.Material(white, black, 1, 0, 0, 1), label: "floor" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(2, 0.25, n), material: new F.Material(white, black, 0.5, 0, 1, 1), label: "pane" }));
  engine.scene.addPointLight(new F.PointLight(new F.Vector(1.5, 0, 1.5), white, 5, 0.1));
}
else if (MATERIAL === "farpane") {
  const quad = (h, x, y) => [[[-h, -h], [h, -h], [h, h]], [[-h, -h], [h, h], [-h, h]]].flatMap((t) =>
    [...t.flatMap(([u, v]) => [u, v, (x || y) && 1 + x * u + y * v]), ...t.flatMap(() => [-x, -y, 1].map((c) => c / Math.hypot(x, y, 1))), 0, 0, 0, 0, 0, 0]);
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1), pane = MODE === "sky" ? white : new F.Vector(0.25, 0.25, 0.25);
  for (const [label, triangles, material] of [["floor", quad(10, 0, 0), new F.Material(white, black, 1, 0, 0, 1)], ["pane", quad(1, 0.5, 0.3), new F.Material(pane, black, 0, 0, 1, 1)]])
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles, material, label })).transform.move(...FAR);
  if (MODE === "sky") engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
  else engine.scene.addPointLight(new F.PointLight(new F.Vector(FAR[0] + 1, FAR[1] + 0.5, FAR[2] + 2.5), white, 10, 0.1));
  // A ray that meets the pane without end keeps the process from ending by itself
  setTimeout(() => { console.log(`no ${FRAMES} frames within 60 s`); process.kill(process.pid, "SIGKILL"); }, 60000);
}
else if (MATERIAL === "slab" || MATERIAL === "glasspane") {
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
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const square = (h, z) => [[[-h, -h], [h, -h], [h, h]], [[-h, -h], [h, h], [-h, h]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  if (MATERIAL === "slab") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(2, -0.25),
    material: new F.Material(black, white, 1, 0, 0, 1), label: "lamp" }));
  else engine.scene.addPointLight(new F.PointLight(new F.Vector(1.5, 0, 1.5), white, 5, 0.1)),
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(10, 0),
      material: new F.Material(white, black, 1, 0, 0, 1), label: "floor" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: slab(MATERIAL === "slab" ? 0 : 0.25),
    material: MATERIAL === "slab" ? new F.Material(black, black, 1, 0, 0, 1, undefined, undefined, undefined, white)
      : new F.Material(white, black, 0.5, 0, 1, 1.5), label: MATERIAL }));
}
else if (MATERIAL === "lamp") {
  // Instance 0, a black triangle aside. Light 0 is the scene's own, so this one's number is 1, as the box's below
  const black = new F.Vector(0, 0, 0);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [2, 0, -1, 2.5, 0, -1, 2, 0.5, -1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0],
    material: new F.Material(black, black, 1, 0, 0, 1), label: "aside" }));
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -1), black, 0, 1));
}
else if (MATERIAL === "upright") {
  const data = Uint8ClampedArray.from({ length: 256 }, (_, i) => i < 128 || i % 4 === 3 ? 255 : 0);
  document.createElement = () => ({ getContext: () => ({ drawImage: () => {}, getImageData: () => ({ data }) }) });
  for (const down of [false, true]) {
    const [a, b] = down ? [0, 1] : [-1, 0];
    globalThis.fetch = async () => ({ text: async () => `v ${a} -0.04 0\nv ${b} -0.04 0\nv ${b} 0.04 0\nv ${a} 0.04 0\nvt 0.3 0\nvt 0.6 0\nvt 0.6 1\nvt 0.3 1\nf 1/1 2/2 3/3 4/4` });
    const square = engine.scene.instance(await F.Prototype.fromObjStatic("square.obj", undefined, down));
    square.albedo = new F.AlbedoTexture({ width: 8, height: 8 });
    [square.material.roughness, square.material.ior] = [1, 1];
  }
}
else if (MATERIAL === "border") {
  const data = Uint8ClampedArray.from({ length: 256 }, (_, i) => i < 128 || i % 4 === 3 ? 255 : 0);
  document.createElement = () => ({ getContext: () => ({ drawImage: () => {}, getImageData: () => ({ data }) }) });
  for (const [x, u, v] of [[-1, 7.5, 2.5], [0, 4.5, 7.5]])
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[0, -1], [1, -1], [1, 1]], [[0, -1], [1, 1], [0, 1]]].flatMap((t) =>
      [...t.flatMap(([a, y]) => [x + a, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap(() => [u / 8, v / 8])]),
      material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(1, 1, 1), 1, 0, 0, 1), label: "tile" })).emissive = new F.EmissiveTexture({ width: 8, height: 8 });
}
else if (GLASS) {
  const [, , depth, within, bounces] = GLASS, wall = MATERIAL === "glasswall" || MATERIAL === "glasslayer" || MATERIAL === "glassopen", black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  // The box of 4 x 4 x depth behind the plane z = 0, its diagonals beside the picture's middle, or of edge 1 about (2, 0, 1.5), wound and smooth outward, or of no depth its front alone, the edge's side to the wall
  const middle = wall ? [2, 0, 1.5] : [0.3, 0.1, -depth / 2], h = wall ? [0.5, 0.5, 0.5] : [2, 2, depth / 2];
  const face = (k, s) => { const at = (a, b) => { const q = [...middle]; q[k] += s * h[k]; q[(k + 1) % 3] += a * s * h[(k + 1) % 3];
    q[(k + 2) % 3] += b * h[(k + 2) % 3]; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    return [[at(-1, -1), at(1, -1), at(1, 1)], [at(-1, -1), at(1, 1), at(-1, 1)]].flatMap((t) => [...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]); };
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: depth ? [0, 1, 2].flatMap((k) => [...face(k, -1), ...face(k, 1)]) : face(wall ? 0 : 2, wall ? -1 : 1), label: "glass",
    material: new F.Material(white, black, FROST ? 0.7 : 0, 0, 1, wall ? 1 : 1.5, new F.Vector(...TINTS)) }));
  if (MATERIAL === "glasslayer") h[0] /= 2, engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: face(0, -1), label: "pane",
    material: new F.Material(white, black, 0, 0, 1, 1, white) }));
  if (within || wall) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x + 0.3, y + 0.1, within]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), label: "within",
    material: wall || MATERIAL === "glasslamp" ? new F.Material(white, black, 1, 0, 0, 1) : new F.Material(black, new F.Vector(0.9, 0.9, 0.9), 1, 0, 0, 1) }));
  if (FROST) engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -4), white, 0.7, 0.05));
  if (wall) engine.scene.addPointLight(new F.PointLight(new F.Vector(...middle), white, 20, 0.01));
  if (MATERIAL === "glasslamp") engine.scene.addPointLight(new F.PointLight(new F.Vector(1, 0, -0.1), white, 10, 0.01));
  engine.config.maxBounces = bounces;
}
else if (MATERIAL === "leaning" && MODE === "raster") {
  // The plate spans x and the slope [0, -s, c], its front wound along [0, c, s], its back 0.05 behind it
  const [c, s] = [Math.cos(11 * Math.PI / 180), Math.sin(11 * Math.PI / 180)], p = (u, v, d) => [u, -s * v - c * d, c * v - s * d];
  const front = [[-2, 2], [2, 2], [2, -2], [-2, 2], [2, -2], [-2, -2]], plate = [[0, 1, 2], [3, 4, 5]].flatMap((t) =>
    [...t.flatMap((i) => p(...front[i], 0)), ...t.flatMap(() => [0, -0.5, Math.sqrt(3) / 2]), 0, 0, 0, 0, 0, 0,
      ...t.reverse().flatMap((i) => p(...front[i], 0.05)), ...t.flatMap(() => [0, -c, -s]), 0, 0, 0, 0, 0, 0]);
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 4000), new F.Vector(1, 1, 1), 2.5e7, 20));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: plate, material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "plate" }));
}
else if (MATERIAL === "mirrored" || MATERIAL === "dispersivepane") {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const p = (u, v) => { const q = []; q[k] = 0.5 * s; q[(k + 1) % 3] = 0.5 * u * s; q[(k + 2) % 3] = 0.5 * v; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    for (const t of [[p(-1, -1), p(1, -1), p(1, 1)], [p(-1, -1), p(1, 1), p(-1, 1)]]) box.push(...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0);
  }
  if (MATERIAL === "dispersivepane") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, label: "pane", material: Object.assign(
    new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5), { abbeNumber: 20 }) })).transform.scale(new F.Vector(4, 4, 0.05));
  else engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 2000, 2000 * Math.sqrt(3)), new F.Vector(1, 1, 1), 2.5e7, 20)),
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "box" })).transform.scale(new F.Vector(-1, 1, 1));
}
else if (MATERIAL === "leaning") {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  for (const [z, normal, albedo, emissive] of [[0, [0.95, 0, -0.3122499], white, black], [-2, [0, 0, 1], black, white]])
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
      [...t.flatMap(([x, y]) => [x, y, z]), ...normal, ...normal, ...normal, 0, 0, 0, 0, 0, 0]), material: new F.Material(albedo, emissive, 1, 0, 0, 1), label: "sheet" }));
}
else if (MATERIAL === "hidden") {
  const lit = [], dark = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const h = [2, 2, 0.025], p = (u, v) => { const q = [0, 0, 1]; q[k] += s * h[k]; q[(k + 1) % 3] += u * h[(k + 1) % 3]; q[(k + 2) % 3] += v * h[(k + 2) % 3]; return q; };
    const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)], n = (c) => [Math.sign(c[0]), Math.sign(c[1]), Math.sign(c[2] - 1)].map((x) => x / Math.sqrt(3));
    for (const t of s > 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]]) (k === 2 && s > 0 ? lit : dark).push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
  }
  const black = new F.Vector(0, 0, 0);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: lit, material: new F.Material(black, new F.Vector(1, 1, 1), 1, 0, 0, 1), label: "hidden" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: dark, material: new F.Material(black, black, 1, 0, 0, 1), label: "slab" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-10, -10], [10, -10], [10, 10]], [[-10, -10], [10, 10], [-10, 10]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), black, 1, 0, 0, 1), label: "wall" }));
}
else if (MATERIAL === "thinshell") {
  // Closed thin smooth glass octahedron shell (outer radius 1, inner 0.96, wall ~0.023 m) with strong glass absorption
  const octa = (r, out) => [1, -1].flatMap((x) => [1, -1].flatMap((y) => [1, -1].flatMap((z) => {
    const v = [[x, 0, 0], [0, y, 0], [0, 0, z]], t = x * y * z * out > 0 ? v : [v[0], v[2], v[1]];
    return [...t.flatMap((p) => p.map((c) => c * r)), ...t.flatMap((p) => p.map((c) => c * out)), 0, 0, 0, 0, 0, 0];
  })));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [...octa(1, 1), ...octa(0.96, -1)],
    material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1.5, new F.Vector(0.02, 0.02, 0.02)), label: "thinshell" }));
  engine.config.maxBounces = 8;
}
else if (MATERIAL === "smoothemit" || MATERIAL === "mirroremit") {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const p = (u, v) => { const q = [0, 0, 0]; q[k] = 2 * s; q[(k + 1) % 3] = 2 * u; q[(k + 2) % 3] = 2 * v; return q; };
    const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)], n = (c) => c.map((x) => -Math.sign(x) / Math.sqrt(3));
    for (const t of s < 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]]) box.push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
  }
  const black = new F.Vector(0, 0, 0);
  const emit = engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box, material: new F.Material(black, new F.Vector(0.5, 0.5, 0.5), 1, 0, 0, 1), label: "smoothemit" }));
  if (MATERIAL === "mirroremit") emit.transform.scale(new F.Vector(-1, 1, 1));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5]], [[-0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), black, 1, 0, 0, 1), label: "sheet" }));
}
else if (MATERIAL === "dispemit") {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = (x0, z) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x + x0, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, 0), material: new F.Material(black, white, 1, 0, 0, 1), label: "emit" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(20, 0),
    material: Object.assign(new F.Material(white, black, 0, 0, 1, 1.5), { abbeNumber: 20 }), label: "disp" }));
}
else if (MATERIAL === "hdri2x1" || MATERIAL === "hdri4x1") {
  const h = MATERIAL === "hdri2x1" ? 8 : 4, white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(white, black, 1, 0, 0, 1), label: "sheet" }));
  engine.scene.environmentMap = { imageArray: new Float16Array(16 * h * 3).fill(1 / 255), imageSize: new F.Vector(16, h), gamma: 1, exposure: 1 };
}
else if (MATERIAL === "coatemit" || MATERIAL === "coatemitnee" || MATERIAL === "coatemitred" || MATERIAL === "sheenemit") {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = (z, n) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]);
  if (MATERIAL === "coatemit") {
    const m = Object.assign(new F.Material(black, white, 1, 0, 0, 1), { coat: 1, coatRoughness: 0.03, coatIor: 1.5, coatTint: new F.Vector(1, 0, 0) });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, 0, 1]), material: m, label: "emit" }));
  } else if (MATERIAL === "coatemitnee" || MATERIAL === "coatemitred") {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, 0, 1]), material: new F.Material(white, black, 1, 0, 0, 1, undefined, undefined, 0), label: "floor" }));
    const m = Object.assign(new F.Material(black, new F.Vector(4, 4, 4), 1, 0, 0, 1), { coat: 1, coatRoughness: 0.03, coatIor: 1.5, coatTint: MATERIAL === "coatemitred" ? new F.Vector(1, 0, 0) : black });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(4, [0, 0, -1]), material: m, label: "lamp" }));
  } else {
    const m = Object.assign(new F.Material(black, white, 1, 0, 0, 1), { sheen: white, sheenRoughness: 0.5 });
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0, [0, Math.sqrt(0.75), 0.5]), material: m, label: "sheen" }));
  }
}
else if (MATERIAL === "lampdirect" || MATERIAL === "lampfront" || MATERIAL === "lampbehind") {
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = (z) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  if (MATERIAL === "lampdirect") {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [2, 0, -1, 2.5, 0, -1, 2, 0.5, -1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], material: new F.Material(black, black, 1, 0, 0, 1), label: "aside" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 0), white, 0.5 * Math.PI * 0.25, 0.5));
  } else if (MATERIAL === "lampfront") {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(-2), material: new F.Material(black, black, 1, 0, 0, 1), label: "wall" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 0), white, 0.5 * Math.PI * 0.25, 0.5));
  } else {
    engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(0), material: new F.Material(black, black, 1, 0, 0, 1), label: "wall" }));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, -2), white, 0.5 * Math.PI * 0.25, 0.5));
    engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 1), white, 10, 0));
  }
}
else if (MATERIAL === "envzsky" || MATERIAL === "envzref" || MATERIAL === "envztrans") {
  const img = new Float16Array(8 * 4 * 3);
  for (let y = 0; y < 4; y++) for (let x = 0; x < 8; x++) {
    const o = (y * 8 + x) * 3;
    if (x < 4) img[o] = 0.8 / 255; else img[o + 2] = 0.8 / 255;
  }
  engine.scene.environmentMap = { imageArray: img, imageSize: new F.Vector(8, 4), gamma: 1, exposure: 1 };
  const black = new F.Vector(0, 0, 0), white = new F.Vector(1, 1, 1);
  const quad = [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  if (MATERIAL === "envzref") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad, material: new F.Material(white, black, 0, 1, 0, 1.5), label: "mirror" }));
  if (MATERIAL === "envztrans") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad, material: new F.Material(white, black, 0, 0, 1, 1), label: "pane" }));
}
else if (MATERIAL === "cutout" || MATERIAL === "cutouthalf") {
  const black = new F.Vector(0, 0, 0), quad = (z) => [[[-2, -2], [2, -2], [2, 2]], [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(-1), material: new F.Material(black, new F.Vector(0.8, 0.8, 0.8), 1, 0, 0, 1), label: "wall" }));
  const a = MATERIAL === "cutout" ? 0 : 128, n = MATERIAL === "cutout" ? 12 : 1;
  document.createElement = () => ({ getContext: () => ({ drawImage: () => 0, getImageData: () => ({ data: Uint8ClampedArray.from({ length: 64 }, (_, i) => i % 4 === 3 ? a : 0) }) }) });
  const tex = new F.AlbedoTexture({ width: 4, height: 4 });
  for (let i = 0; i < n; i++) engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: quad(i * 0.05), material: new F.Material(black, black, 1, 0, 0, 1), label: `cutout${i}` })).albedo = tex;
}
else if (MATERIAL === "shell") {
  // A sphere of 32 by 16 quads, smooth, wound outward, of radius r about c, the poles' triangles of no area left out
  const at = (i, j) => [Math.sin(Math.PI * i / 16) * Math.cos(Math.PI * j / 16), Math.cos(Math.PI * i / 16), Math.sin(Math.PI * i / 16) * Math.sin(Math.PI * j / 16)];
  const sphere = (r, c) => Array.from({ length: 512 }, (_, q) => [q >> 5, q & 31]).flatMap(([i, j]) => [i > 0 && [at(i, j), at(i, j + 1), at(i + 1, j + 1)],
    i < 15 && [at(i, j), at(i + 1, j + 1), at(i + 1, j)]].filter(Boolean)).flatMap((t) => [...t.flatMap((n) => n.map((v, k) => r * v + c[k])), ...t.flat(), 0, 0, 0, 0, 0, 0]);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sphere(1, [0, 0, 0]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "sphere" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sphere(2, [0, 3.2, 0]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1), label: "shell" }));
  // A white sky: the walk reads texels times 255, so 1 / 255, which half floats hold to 1.5e-5
  engine.scene.environmentMap = { imageArray: new Float16Array(4 * 2 * 3).fill(1 / 255), imageSize: new F.Vector(4, 2), gamma: 1, exposure: 1 };
}
else if (MATERIAL === "bumpwhite") {
  document.createElement = () => ({ getContext: () => ({ drawImage: () => 0, getImageData: () => ({ data: Uint8ClampedArray.from({ length: 64 }, (_, i) => [230, 128, 204, 255][i % 4]) }) }) });
  const sheet = (z) => [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) => [...t.flatMap((c) => [...c, z]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flat().map((c) => 0.5 + 0.2 * c)]), black = new F.Vector(0, 0, 0);
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sheet(-0.01), material: new F.Material(black, black, 1, 0, 0, 1), label: "ground" }));
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: sheet(0), material: new F.Material(new F.Vector(1, 1, 1), black, 1, 0, 0, 1), label: "bumps" })).normal = new F.NormalTexture({ width: 4, height: 4 });
}
else if (MATERIAL !== "empty") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles, material, label: "prism" })).transform.scale(new F.Vector(...SCALE));
if (MATERIAL === "clearmetal") triangles.length = 0, [[0, 1, 2], [0, 2, 3]].forEach((t) => push(t.map((k) => part(k, 1)), t.map(() => [0, tilt, 0.5]))),
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0.5, 1, 0), label: "metal" }));
// The raster's twin in world space, on the left
if (twin) triangles.length = 0, [[0, 1, 2], [0, 2, 3]].forEach((t) => push(t.map((k) => metal[k].map((c, i) => c - twin * (i === 0))),
  t.map(() => [0, tilt, 0.5]))), engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles, material, label: "twin" }));
// The sheet's right half, half diffuse, wound against z where tilted
if (thin) triangles.length = 0, sheet(3, -tilted || 1, normal.map((c) => tilted ? -c : c)),
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(new F.Vector(0.5, 0.5, 0.5),
    new F.Vector(0, 0, 0), 1, 0, 0, 1, undefined, undefined, undefined, new F.Vector(0.5, 0.5, 0.5)), label: "mix" }));
// Backlit, the square of side 4 a quarter below the sheet emits white up at it
const lamp = backlit && engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-2, -2], [2, -2], [2, 2]],
  [[-2, -2], [2, 2], [-2, 2]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, -0.25]), ...t.flatMap(() => [0, 0, 1]), 0, 0, 0, 0, 0, 0]),
  material: new F.Material(new F.Vector(0, 0, 0), MATERIAL === "lamptexonly" ? new F.Vector(0, 0, 0) : new F.Vector(1, 1, 1), 1, 0, 0, 1), label: "lamp" }));
// Its own texels black and of alpha 128, or shining a quarter as bright
if (MATERIAL === "lamphalf" || MATERIAL === "lamptexel" || MATERIAL === "lamptexonly") document.createElement = () => ({ getContext: () => ({ drawImage: () => 0, getImageData: () => ({ data: Uint8ClampedArray.from({ length: 64 }, (_, i) => MATERIAL === "lamphalf" ? i % 4 === 3 ? 128 : 0 : i % 4 === 3 ? 255 : 64) }) }) }),
  MATERIAL === "lamphalf" ? lamp.albedo = new F.AlbedoTexture({ width: 4, height: 4 }) : lamp.emissive = new F.EmissiveTexture({ width: 4, height: 4 });
// Veiled, a clear sheet of side 8 between, smooth, white, transmissive and of IOR 1, which lets all light through
if (MATERIAL === "veiled" || MATERIAL === "leafpane") engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]],
  [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, -0.125]), ...t.flatMap(() => [0, 0, 1]), 0, 0, 0, 0, 0, 0]),
  material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 0, 0, 1, 1), label: "veil" }));
// Or a matte one nearer to the lamp, black, whose texture has no texel there or half of each
if (LEAF) document.createElement = () => ({ getContext: () => ({ drawImage: () => 0, getImageData: () => ({ data: Uint8ClampedArray.from({ length: 64 }, (_, i) => i % 4 === 3 && MATERIAL !== "leafveiled" ? 128 : 0) }) }) }),
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-4, -4], [4, -4], [4, 4]], [[-4, -4], [4, 4], [-4, 4]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, -0.1875]), ...t.flatMap(() => [0, 0, 1]), 0, 0, 0, 0, 0, 0]),
    material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "veil" })).albedo = new F.AlbedoTexture({ width: 4, height: 4 });
// Lit, the prism stands in a closed box whose faces, wound and smooth along the inward normal, emit white
if (MATERIAL === "lit" || MATERIAL === "translucent" || MATERIAL === "glossy" || MATERIAL === "lamp") {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const at = (a, b) => [0, 1, 2].map((j) => j === k ? 4 * s : j === (k + 1) % 3 ? -4 * a * s : 4 * b);
    const n = [0, 1, 2].map((j) => j === k ? -s : 0), q = [at(-1, -1), at(1, -1), at(1, 1), at(-1, 1)];
    for (const t of [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]) box.push(...t.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0);
  }
  engine.scene.instance(await F.Prototype.fromTriangleArray({ triangles: box,
    material: MATERIAL === "lamp" ? new F.Material(new F.Vector(0.25, 0.25, 0.25), new F.Vector(0.75, 0.75, 0.75), 0, 1, 0)
      : new F.Material(new F.Vector(0, 0, 0), new F.Vector(1, 1, 1), 1, 0, 0, 1), label: "box" }));
}
engine.scene.ambientLight = GLASS || MATERIAL in BRIGHT || MATERIAL === "bumped" || MATERIAL === "groove" || MATERIAL in LAMPLIT || MATERIAL === "origin" || MATERIAL === "moved" || MATERIAL === "plate" || MATERIAL in FACES || MATERIAL === "lit" || MATERIAL === "glossy" || thin || MATERIAL === "lamp" || MATERIAL === "hidden" || MATERIAL === "smoothemit" || MATERIAL === "mirroremit" || MATERIAL === "dispemit" || MATERIAL === "hdri2x1" || MATERIAL === "hdri4x1" || MATERIAL === "coatemit" || MATERIAL === "coatemitnee" || MATERIAL === "coatemitred" || MATERIAL === "sheenemit" || MATERIAL === "lampdirect" || MATERIAL === "lampfront" || MATERIAL === "lampbehind" || MATERIAL === "envzsky" || MATERIAL === "envzref" || MATERIAL === "envztrans" || MATERIAL === "cutout" || MATERIAL === "cutouthalf" || MATERIAL === "leaning" || MATERIAL === "mirrored" || MATERIAL === "border" || MATERIAL === "pane" || MATERIAL === "farpane" || MATERIAL === "slab" || MATERIAL === "glasspane" ? new F.Vector(0, 0, 0) : new F.Vector(1, 1, 1);
engine.camera.position = new F.Vector(0, 0.5, 3);
engine.camera.direction = new F.Vector(0, 0.15);
if (MODE === "raster") engine.renderer = "rasterizer";
if (MATERIAL === "raster") engine.renderer = "rasterizer",
  engine.scene.addPointLight(new F.PointLight(new F.Vector(0, 1, 2), new F.Vector(1, 1, 1), 10, 0.5));
// The wall beside the slab, which the hidden face's smooth normals tilt toward
if (MATERIAL in LAMPLIT || MATERIAL === "bumped" || MATERIAL === "groove" || MATERIAL === "sun" || MATERIAL === "origin" || MATERIAL === "moved" || MATERIAL === "plate" || MATERIAL in FACES || MATERIAL in BRIGHT || MATERIAL === "pane" || MATERIAL === "slab" || MATERIAL === "glasspane" || MATERIAL === "upright" || MATERIAL === "border")
  engine.camera.position = new F.Vector(placed(MATERIAL), 0, away(MATERIAL)), engine.camera.direction = new F.Vector(0, 0), engine.camera.fov = 1;
else if (MATERIAL === "farpane") engine.camera.position = new F.Vector(FAR[0], FAR[1], FAR[2] + 0.8), engine.camera.direction = new F.Vector(0, 0), engine.camera.fov = 1;
else if (MATERIAL === "hidden") engine.camera.position = new F.Vector(5, 0, 3), engine.camera.direction = new F.Vector(0, 0), engine.camera.fov = 60;
else if (MATERIAL === "smoothemit" || MATERIAL === "mirroremit") engine.camera.position = new F.Vector(0, 0, 1.5), engine.camera.direction = new F.Vector(0, 0), engine.camera.fov = 1;
else if (square || MATERIAL === "bumpwhite" || thin || GLASS || MATERIAL === "lamp" || MATERIAL === "thinshell" || MATERIAL === "dispemit" || MATERIAL === "hdri2x1" || MATERIAL === "hdri4x1" || MATERIAL === "coatemit" || MATERIAL === "coatemitnee" || MATERIAL === "coatemitred" || MATERIAL === "sheenemit" || MATERIAL === "lampdirect" || MATERIAL === "lampfront" || MATERIAL === "lampbehind" || MATERIAL === "envzsky" || MATERIAL === "envzref" || MATERIAL === "envztrans" || MATERIAL === "cutout" || MATERIAL === "cutouthalf" || MATERIAL === "leaning" || MATERIAL === "mirrored" || MATERIAL === "dispersivepane" || MATERIAL === "cylinder" || MATERIAL === "shell") engine.camera.position = new F.Vector(0, 0, 3), engine.camera.direction = new F.Vector(0, 0),
  engine.camera.fov = twin || MATERIAL === "cylinder" || MATERIAL === "shell" || MATERIAL === "coatemitred" ? 40 : 1;
// Off the diagonal of the box's walls and the sheet, an edge its rays would slip through
if (MATERIAL === "lamp" || MATERIAL === "leaning" || MATERIAL === "mirrored" || MATERIAL === "dispersivepane" || MATERIAL === "thinshell") engine.camera.position = new F.Vector(0.3, 0.1, 3);

// Each frame's estimate summed per pixel, then the bounds checked over their mean
const channels = [0, 1, 2].map(() => new Float64Array(SIZE * SIZE)), sum = new Float64Array(SIZE * SIZE);
const row = Math.ceil(SIZE * 16 / 256) * 256, first = new Set(), differences = [];
// Each pixel's least and greatest single frame so far, and of the averaged pictures the pixels outside them, the least and
// greatest value, and the scatter over the pixels, the single frames' and the pictures', summed over the frames
const low = new Float64Array(SIZE * SIZE).fill(Infinity), high = new Float64Array(SIZE * SIZE), scatter = [0, 0], still = [0, 1].map(() => [new Float64Array(SIZE * SIZE), 0]);
// The frames' deviations from their means in units of their spreads
const deviations = [];
let outside = 0, least = Infinity, greatest = 0;
let frame = 0, read = 0;
if (MODE === "lost") {
  const { renderer } = engine, until = async (done) => { for (let i = 0; i < 1000 && !done(); i++) await new Promise((resolve) => setTimeout(resolve, 50)); return done(); };
  renderer.render();
  if (!await until(() => renderer.frameCounter >= 8)) console.log("no picture before the loss"), process.exit(1);
  device.destroy();
  if (!await until(() => engine.renderer !== renderer || renderer.frameCounter >= 1000)) console.log("no frame"), process.exit(1);
  if (engine.renderer === renderer) console.log("the lost device isn't replaced, the page stays black"), process.exit(1);
}
const renderFrame = engine.renderer.renderFrame.bind(engine.renderer);
engine.renderer.renderFrame = async (...args) => {
  if (frame === FRAMES) return;
  const result = renderFrame(...args);
  if (pending > 0) return result;
  const buffer = device.createBuffer({ size: 2 * row * SIZE, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ });
  const encoder = device.createCommandEncoder();
  encoder.copyTextureToBuffer({ texture: estimate }, { buffer, bytesPerRow: row }, [SIZE, SIZE, 1]);
  if (MODE === "reprojections" || MODE === "still" || MATERIAL in BRIGHT) encoder.copyTextureToBuffer({ texture: picture }, { buffer, offset: row * SIZE, bytesPerRow: row }, [SIZE, SIZE, 1]);
  device.queue.submit([encoder.finish()]);
  frame++;
  // Two samples per pixel in the middle third of the frames
  if (MODE === "samples") engine.config.samplesPerPixel = frame >= FRAMES / 3 && frame < 2 * FRAMES / 3 ? 2 : 1;
  if (MODE === "fewer") engine.config.samplesPerPixel = frame < FRAMES / 3 ? 2 : 1;
  // One frame of radiance that is infinite or no number, whose pixels stay black in it and are whole again after it
  if (MODE === "infinite" || MODE === "undefined") for (const { material } of engine.scene.instances) material.emissive = new F.Vector(...Array(3).fill(frame === 40 ? MODE === "infinite" ? Infinity : NaN : BRIGHT[MATERIAL]));
  if (MODE === "changed") for (const { material } of engine.scene.instances) material.color = new F.Vector(...Array(3).fill(Number(frame === FRAMES - 1)));
  await buffer.mapAsync(GPUMapMode.READ);
  const data = new Float32Array(buffer.getMappedRange());
  // An average is three half floats and the exponent of the power of two that divides them
  const halves = new Float16Array(data.buffer, SIZE * row), averages = MODE === "reprojections" || MODE === "still" || MATERIAL in BRIGHT;
  if (averages) for (let i = 0; i < SIZE * row / 4; i += 4) data.set(Array.from(halves.subarray(2 * i, 2 * i + 3), (v) => v * 2 ** halves[2 * i + 3]), SIZE * row / 4 + i);
  if (MODE === "changed") sum.fill(0);
  // And the frame's left half's mean less its right half's, of the columns more than two away from the middle
  let split = 0;
  for (let p = 0, i, v, x; p < SIZE * SIZE; p++) i = (p / SIZE | 0) * row / 4 + p % SIZE * 4, v = (data[i] + data[i + 1] + data[i + 2]) / 3,
    sum[p] += v, channels.forEach((c, k) => c[p] += data[i + k]), x = p % SIZE + 0.5 - SIZE / 2,
    split += Math.abs(x) > 2 ? -Math.sign(x) * v / (SIZE * (SIZE / 2 - 2)) : 0;
  if (MODE === "fewer") {
    const x = Float64Array.from(low, (_, p) => data[(p / SIZE | 0) * row / 4 + p % SIZE * 4]), m = x.reduce((a, b) => a + b) / x.length;
    const spread = Math.sqrt(x.reduce((a, v) => a + (v - m) ** 2, 0));
    deviations.push(x.map((v) => (v - m) / spread));
  }
  if (MODE === "still" && read >= 96) [0, SIZE].forEach((from, k) => low.forEach((_, p) => { const v = data[(from + (p / SIZE | 0)) * row / 4 + p % SIZE * 4]; still[k][0][p] += v, still[k][1] += v * v; }));
  // The pictures' mean from the first on that averages 32 frames
  if (MATERIAL in BRIGHT && read >= 31) low.forEach((_, p) => still[1][1] += data[(SIZE + (p / SIZE | 0)) * row / 4 + p % SIZE * 4] / (FRAMES - 31) / SIZE ** 2);
  if (MODE === "reprojections") {
    const [single, shown] = [0, SIZE].map((from) => Float64Array.from(low, (_, p) => data[(from + (p / SIZE | 0)) * row / 4 + p % SIZE * 4]));
    single.forEach((v, p) => { low[p] = Math.min(low[p], v), high[p] = Math.max(high[p], v); });
    // A half float rounds by at most 2^-11 of its value, which adds up over the 4 frames
    outside += shown.filter((v, p) => !(v >= low[p] - high[p] / 512 && v <= high[p] * (1 + 1 / 512))).length;
    least = Math.min(least, ...shown), greatest = Math.max(greatest, ...shown);
    [single, shown].forEach((x, k) => { const m = x.reduce((a, b) => a + b) / x.length; scatter[k] += x.reduce((a, v) => a + (v - m) ** 2, 0) / x.length / FRAMES; });
  }
  differences.push(split);
  first.add(data[0]);
  buffer.destroy();
  if (++read < FRAMES) return result;
  const pixels = Array.from(sum, (s) => s / (MODE === "changed" ? 1 : FRAMES)), mean = pixels.reduce((a, b) => a + b) / pixels.length;
  const brightest = Math.max(...pixels), black = pixels.filter((v) => v < 0.5).length / pixels.length;
  const error = Math.sqrt(pixels.reduce((a, v) => a + (v - mean) ** 2, 0) / pixels.length / pixels.length);
  console.log(`mean ${mean.toFixed(5)}, standard error ${error.toFixed(5)}, brightest ${brightest.toFixed(4)}, ` +
    `black share ${(100 * black).toFixed(2)}%, pixel 0 took ${first.size} values`);
  // The halves' difference over the frames, and its standard error, of the frames' differences
  const difference = differences.reduce((a, b) => a + b) / FRAMES;
  const differenceError = Math.sqrt(differences.reduce((a, d) => a + (d - difference) ** 2, 0) / (FRAMES - 1) / FRAMES);
  if (twin) console.log(`halves differ by ${difference.toFixed(4)} ± ${differenceError.toFixed(4)}`);
  if (MODE === "still") {
    const n = FRAMES - 96, pixel = still.map(([s]) => s.map((v) => v / n)), [single, shown] = pixel.map((x) => x.reduce((a, b) => a + b) / x.length), noise = [single, shown].map((m, k) => still[k][1] / n / SIZE ** 2 - m * m);
    // The pixels' means scatter by the slope and a part of the single frames' noise
    const slope = (pixel[0].reduce((a, v) => a + (v - single) ** 2, 0) / SIZE ** 2 - noise[0] / n) / (1 - 1 / n), ratio = Math.sqrt((noise[1] - slope) / (noise[0] - slope) * 63);
    console.log(`the picture scatters ${ratio.toFixed(3)} times what an average of 32 frames owes, its mean ${shown.toFixed(4)} beside single frames' ${single.toFixed(4)}`), process.exit(Math.abs(ratio - 1) < 0.05 && Math.abs(shown / single - 1) < 0.01 ? 0 : 1);
  }
  if (MODE === "reprojections") console.log(`${outside} of ${FRAMES * SIZE * SIZE} averaged pixels outside their single frames, from ${least.toFixed(4)} to `
    + `${greatest.toFixed(4)} beside single frames to ${Math.max(...high).toFixed(4)}, scatter ${Math.sqrt(scatter[1]).toFixed(4)} of a single frame's ${Math.sqrt(scatter[0]).toFixed(4)}`),
    process.exit(outside === 0 && scatter[1] <= scatter[0] ? 0 : 1);
  if (MODE === "fewer") {
    const from = Math.ceil(FRAMES / 3), pairs = deviations.slice(from).flatMap((x, i) => deviations.slice(0, from + i).map((y, k) => [x.reduce((a, v, p) => a + v * y[p], 0), from + i, k]));
    const [most, later, earlier] = pairs.reduce((a, b) => Math.abs(b[0]) > Math.abs(a[0]) ? b : a), bound = 5 / SIZE;
    console.log(`${pairs.filter(([c]) => Math.abs(c) > bound).length} of ${pairs.length} pairs of frames correlate by more than ${bound.toFixed(4)}, most frame ${later} with ${earlier}, by ${most.toFixed(4)}`);
    process.exit(Math.abs(most) < bound ? 0 : 1);
  }
  if (MATERIAL === "solid" || MATERIAL === "plate") process.exit((MATERIAL === "solid" ? passed(channels, SIZE, FRAMES) : pixels.every((v) => v === 0)) ? 0 : 1);
  if (MATERIAL in LAMPLIT) console.log(`lamplit ${mean.toFixed(4)} of ${LAMPLIT[MATERIAL]}`), process.exit(Math.abs(mean - LAMPLIT[MATERIAL]) <= 0.03 * LAMPLIT[MATERIAL] ? 0 : 1);
  if (MATERIAL in FACES) console.log(`face ${mean.toFixed(4)} of ${FACES[MATERIAL].toFixed(4)}`), process.exit(Math.abs(mean / FACES[MATERIAL] - 1) < 0.03 ? 0 : 1);
  if (MATERIAL === "sun") console.log(`sun ${(mean / (2.55 * SUNLIT)).toFixed(4)} of ${(2.55 * SUNLIT).toFixed(2)}`), process.exit(Math.abs(mean / (2.55 * SUNLIT) - 1) < 0.02 ? 0 : 1);
  if (MATERIAL in BRIGHT) console.log(`single frames ${mean.toFixed(1)} and pictures ${still[1][1].toFixed(1)} of ${BRIGHT[MATERIAL].toFixed(1)}`),
    process.exit([mean, still[1][1]].every((v) => Math.abs(v / BRIGHT[MATERIAL] - 1) < 0.03) ? 0 : 1);
  if (MATERIAL === "dispersivepane") {
    const off = channels.map((c) => Math.max(...c.map((v) => Math.abs(v / FRAMES - 1))));
    console.log(`channels' farthest pixels off white by ${off.map((o) => o.toFixed(4)).join(", ")}`), process.exit(off.every((o) => o < 0.02) ? 0 : 1);
  }
  if (MATERIAL === "bumped" || MATERIAL === "groove") process.exit((MATERIAL === "groove" ? grooved : bumped)(pixels, SIZE) ? 0 : 1);
  if (MATERIAL === "cylinder") console.log(`columns within ${(100 * deviation((p) => pixels[p], SIZE)).toFixed(2)}% of their mirror images`),
    process.exit(deviation((p) => pixels[p], SIZE) < 0.02 ? 0 : 1);
  if (MATERIAL === "origin") console.log(`${pixels.filter((v) => Math.abs(v - 1) >= 1e-5).length} of ${pixels.length} pixels other than white`), process.exit(pixels.every((v) => Math.abs(v - 1) < 1e-5) ? 0 : 1);
  if (MATERIAL === "empty" || MATERIAL === "moved") process.exit(pixels.every((v) => Math.abs(v - 1) < 1e-6) ? 0 : 1);
  // Two orders above the trace shadow rays ending short of the light let past occluders that close to it, ninety times
  // below the lifted end's; ReSTIR's reuse spreads that trace over every pixel, so its count bounds the other modes alone
  // Light through a surface letting it through: the slab's half of what it receives, the floor's half under the glass
  if (MATERIAL === "slab" || MATERIAL === "glasspane") console.log(`${MATERIAL} ${mean.toFixed(4)}`),
    process.exit(mean > 0.5 * (MATERIAL === "slab" ? 1 : PANE) ? 0 : 1);
  if (MATERIAL === "thinshell") console.log(`thinshell ${mean.toFixed(4)}`), process.exit(mean > 0.7 ? 0 : 1);
  if (MATERIAL === "pane") console.log(`floor ${(mean / PANE).toFixed(4)} of ${PANE.toFixed(4)}`), process.exit(Math.abs(mean / PANE - 1) < 0.03 ? 0 : 1);
  if (MATERIAL === "farpane") console.log(`floor ${mean.toFixed(4)} of ${FARPANE.toFixed(4)}`), process.exit(Math.abs(mean / FARPANE - 1) < 0.03 ? 0 : 1);
  if (MATERIAL === "border") {
    const [left, right] = [0, 1].map((side) => { const px = pixels.filter((_, i) => Math.floor(i % SIZE / SIZE * 4) === 3 * side); return px.reduce((a, b) => a + b) / px.length; });
    console.log(`last column ${left.toFixed(4)} of 1, last row ${right.toFixed(4)} of 0.5`), process.exit(Math.abs(left - 1) < 0.01 && Math.abs(right - 0.5) < 0.01 ? 0 : 1);
  }
  if (MATERIAL === "upright") {
    const [top, bottom] = [0, 1].map((row) => [0, 1].map((side) => { const px = pixels.filter((_, i) => Math.floor(i / SIZE / SIZE * 4) === 3 * row && Math.floor(i % SIZE / SIZE * 4) === 3 * side); return px.reduce((a, b) => a + b) / px.length; }));
    console.log(`top ${top.map((m) => m.toFixed(4)).join(", ")}, bottom ${bottom.map((m) => m.toFixed(4)).join(", ")}`);
    process.exit(top[0] > 0.9 && bottom[1] > 0.9 && top[1] < 0.1 && bottom[0] < 0.1 ? 0 : 1);
  }
  const PLATE = 2.5e7 * Math.cos(Math.PI / 6) / (Math.PI * 4000 ** 2);
  if (MATERIAL === "mirrored" || MATERIAL === "leaning" && MODE === "raster") console.log(`${MATERIAL === "mirrored" ? "box" : "plate"} ${mean.toFixed(4)} of ${PLATE.toFixed(4)}`), process.exit(Math.abs(mean / PLATE - 1) < 0.005 ? 0 : 1);
  if (MATERIAL === "smoothemit" || MATERIAL === "mirroremit") console.log(`${MATERIAL} ${mean.toFixed(4)} of 0.5000`), process.exit(Math.abs(mean / 0.5 - 1) < 0.02 ? 0 : 1);
  if (MATERIAL === "dispemit") console.log(`dispemit ${mean.toFixed(4)} of 1.0000`), process.exit(Math.abs(mean - 1) < 1e-4 ? 0 : 1);
  if (MATERIAL === "hdri2x1" || MATERIAL === "hdri4x1") {
    const pixelNans = pixels.filter((v) => !Number.isFinite(v)).length;
    console.log(`${MATERIAL} mipNans=${mipNans} pixelNans=${pixelNans} mean=${mean.toFixed(4)}`);
    process.exit(mipNans === 0 && pixelNans === 0 && mean > 0.5 ? 0 : 1);
  }
  if (MATERIAL === "coatemit" || MATERIAL === "coatemitnee" || MATERIAL === "coatemitred" || MATERIAL === "sheenemit") {
    const rgb = channels.map((c) => Array.from(c, (v) => v / FRAMES).reduce((a, b) => a + b, 0) / (SIZE * SIZE));
    console.log(`${MATERIAL} rgb ${rgb.map((v) => v.toFixed(4)).join(", ")}`);
    process.exit((MATERIAL === "coatemit" ? rgb[0] > 0.94 && rgb[0] < 0.98 && rgb[1] < 1e-3 && rgb[2] < 1e-3
      : MATERIAL === "coatemitnee" ? rgb.every((v) => v < 1e-3)
      : MATERIAL === "coatemitred" ? rgb[0] > 0.7 && rgb[0] < 1.0 && rgb[1] < 1e-4 && rgb[2] < 1e-4
      : rgb.every((v) => Math.abs(v - 0.7329) < 0.015)) ? 0 : 1);
  }
  if (MATERIAL === "envzsky" || MATERIAL === "envzref" || MATERIAL === "envztrans") {
    const rgb = channels.map((c) => Array.from(c, (v) => v / FRAMES).reduce((a, b) => a + b, 0) / (SIZE * SIZE));
    const wantRed = MATERIAL === "envzref";
    console.log(`${MATERIAL} rgb ${rgb.map((v) => v.toFixed(4)).join(", ")} want ${wantRed ? "red" : "blue"}`);
    process.exit((wantRed ? rgb[0] > 0.7 && rgb[2] < 0.05 : rgb[2] > 0.7 && rgb[0] < 0.05) ? 0 : 1);
  }
  if (MATERIAL === "cutout" || MATERIAL === "cutouthalf") {
    const want = MATERIAL === "cutout" ? 0.8 : 0.8 * 127 / 255;
    console.log(`${MATERIAL} ${mean.toFixed(4)} of ${want.toFixed(4)}`);
    process.exit(Math.abs(mean - want) < (MODE === "raster" ? 0.005 : 0.03) ? 0 : 1);
  }
  if (MATERIAL === "lampdirect" || MATERIAL === "lampfront" || MATERIAL === "lampbehind") {
    const target = MATERIAL === "lampbehind" ? 0 : 0.5;
    console.log(`${MATERIAL} ${mean.toFixed(4)} of ${target.toFixed(4)}`);
    process.exit((target === 0 ? mean < 1e-4 : Math.abs(mean - target) < 0.005) ? 0 : 1);
  }
  if (MATERIAL === "hidden" || MATERIAL === "leaning") process.exit(mean < 1e-4 && (MODE === "restir" || pixels.filter((v) => v > 0).length <= 0.01 * pixels.length) ? 0 : 1);
  // The twins' image leaves pixel 0 in the background, which no random number reaches
  if (MATERIAL === "raster") process.exit((twin ? Math.abs(difference) < 4 * differenceError : first.size > 1) ? 0 : 1);
  // The halves' means, of the columns left and right of the middle but the two next to it on either side
  const half = (x) => { const side = pixels.filter((_, p) => x * (p % SIZE + 0.5 - SIZE / 2) > 2); return side.reduce((a, b) => a + b) / side.length; };
  if (backlit) console.log(`halves ${half(-1).toFixed(4)} and ${half(1).toFixed(4)} of ${BACKLIT.toFixed(4)} and half of it`),
    process.exit(Math.abs(half(-1) / BACKLIT - 1) < 0.02 && Math.abs(half(1) / BACKLIT - 0.5) < 0.01 ? 0 : 1);
  // A derived value met within four standard errors path traced, within 2% through ReSTIR
  const meets = (m, e, x) => MODE === "restir" || MODE === "changed" ? Math.abs(m / x - 1) < 0.02 : Math.abs(m - x) < 4 * e;
  // The tint's channels, each with its own standard error
  const tinted = channels.map((c) => {
    const px = Array.from(c, (v) => v / FRAMES), m = px.reduce((a, b) => a + b) / px.length;
    return [m, Math.sqrt(px.reduce((a, v) => a + (v - m) ** 2, 0) / px.length / px.length)]; });
  if (GLASS) {
    const due = TINTS.map((a) => GLASS[0] * a ** GLASS[1]);
    console.log(`channels ${tinted.map(([m]) => m.toFixed(4)).join(", ")} of ${due.map((x) => x.toFixed(4)).join(", ")}`);
    process.exit(tinted.every(([m], k) => Math.abs(m / due[k] - 1) < (FROST || MODE === "restir" ? 0.02 : 0.005)) ? 0 : 1);
  }
  if (CHANNELS || MATERIAL === "tint") console.log(
    `channels ${tinted.map(([m]) => m.toFixed(4)).join(", ")} of ${(CHANNELS ?? TINT).join(", ")}`);
  if (MATERIAL in ROUGH_GLASS) process.exit(MODE === "restir" ? meets(mean, error, 1) ? 0 : 1 : Math.abs(mean - 1) <= 4 * error + ROUNDING ? 0 : 1);
  if (MATERIAL === "bumpwhite") process.exit(Math.abs(mean - 1) <= 4 * error + ROUNDING ? 0 : 1);
  if (MATERIAL === "clearmetal") console.log(`halves ${half(-1).toFixed(4)} and ${half(1).toFixed(4)}`), process.exit(Math.abs(half(-1) - half(1)) < 0.004 ? 0 : 1);
  // White metal: all it receives, up to 1% less, the error of the fit its bounces between facets are taken from, and no more
  const whole = mean > 0.99 && mean <= 1 + (MODE === "restir" || MODE === "changed" ? 0.002 : 4 * error + ROUNDING);
  process.exit((MATERIAL === "metal" ? whole && first.size > 1
    : MATERIAL === "dielectric" ? meets(mean, error, DIELECTRIC)
    : MATERIAL === "glossy" ? whole
    : aniso ? whole
    : MATERIAL === "tint" ? tinted.every(([m, e], k) => meets(m, e, TINT[k]))
    : MATERIAL === "dispersive" ? MODE === "restir" || tinted.every(([m, e]) => meets(m, e, 1) && e * SIZE < 0.06)
    // White under the coat returns all it receives exactly where every sample does, without a spread: 1e-5 of rounding
    // beside it, one-sided for white, which never comes out above one beyond its four standard errors and that rounding
    : MATERIAL in COATED ? MODE === "restir"
      || tinted.every(([m, e], k) => Math.abs(m - COATED[MATERIAL][k]) < 4 * e + 1e-5
      && (MATERIAL !== "coatwhite" || m <= 1 + 4 * e + 1e-5))
    : MATERIAL === "sheen" ? meets(mean, error, SHEEN) : MATERIAL === "velvet" ? meets(mean, error, VELVET)
    : MATERIAL === "sheenwhite" ? (MODE === "restir" ? mean > 0.98 && mean <= 1 : mean > 0.99 && mean <= 1 + 4 * error)
    : (thin || MATERIAL === "shell") && MODE !== "restir" ? Math.abs(mean - 1) < 4 * error : Math.abs(mean - 1) < 0.02)
    && (MATERIAL === "lit" || MATERIAL === "lamp" || MATERIAL === "metal" || MATERIAL === "glossy" || aniso || thin || sheen || MATERIAL === "shell"
      || MATERIAL in COATED || MATERIAL === "dispersive" || brightest < 1.05)
    && ((MATERIAL === "lit" || thin) && MODE === "restir" || MODE === "changed" || MATERIAL === "sheen" || MATERIAL === "velvet" || aniso
      || MATERIAL === "tint" || MATERIAL in COATED || MATERIAL === "dispersive" || MATERIAL === "shell" || black === 0)
      ? 0 : 1);
};
engine.renderer._frameCounter = REALISATION * 1000003;
if (MODE !== "lost") engine.renderer.render();
