// A white floor seen from 3 above it, by a lamp's light alone, for furnace.mjs and webgl2.mjs, each case's value within
// 3%. A quarter of the way into the soft shadow of a straight edge halfway to a lamp of radius 0.4, whose light meets it
// from 8 above (argument edge): the part of an even disc beyond half its radius lights it, (acos(1/2) - sqrt(3) / 4) / PI
// = 0.1955 of an intensity of 64 PI, 0.1956 by quadrature over the cone the lamp fills; points crowding at the lamp's rim
// give a quarter. A lamp only two of its radii away, all above the floor (argument near), lights it as its centre would,
// I * cos / (PI * d^2) = 0.5. In the floor's place a small white leaf, half diffuse and half Translucent BSDF, whose plane
// cuts a lamp of radius 0.5 beside it, 0.1 below its centre (argument cut): both sides take the light each gets of the
// lamp's cone, 0.5 / PI * I / (PI 0.5^2) * integral |n . l| dl = 0.2379 by quadrature, 29 % of it from the part beyond.
// A sheet covering the floor from the lamp, facing it (argument under) or away (argument underback), leaves the floor black.
// A white ball of 32 x 16 smooth faces under a lamp 84 degrees off its middle, which all of its faces there still see (argument
// ball), shades nothing of itself: 2 cos(84 deg) = 0.2091.
// Turned by 37 degrees about y and moved by 300 along x (arguments nearfar and cutfar), where floats lie 3e-5 apart, floor
// and leaf return the same, as no light changes with a scene's place. A second leaf 0.05 behind the first, now smooth over a curve, the lamp behind
// both, leaves it black by direct light alone (arguments shut and shutfar), rasterized.
// A lamp 1000 away and only 2 degrees above the floor, whose light meets again at once whatever part of the floor its rays start
// below, lights it by 0.5 near the origin (argument low), seen from 30 above (argument lowaway) and turned and moved by 30
// (argument lowmid), and the leaf there by half of that (argument lowleafmid).
// A mirror in the floor's place shows three lamps in one line above it, the last two overlapping (argument lamps): lamps are
// clear, so each adds its radiance I / (PI r^2), 0.5 + 0.25 + 0.125. Or the first one before a face that emits 0.25 (argument
// glow), or alone and 2000 away (argument once), where the place a ray meets it at is rounded by more than BIAS: counted once,
// not again where the ray goes on.
export const LAMPLIT = { edge: 0.1956, near: 0.5, cut: 0.2379, under: 0, underback: 0, ball: 0.2091, nearfar: 0.5, cutfar: 0.2379, low: 0.5, lowaway: 0.5, lowmid: 0.5, lowleafmid: 0.25, shut: 0, shutfar: 0, lamps: 0.875, glow: 0.75, once: 0.5, cap: 4 / (Math.PI * 2.25), incap: 0.475 / Math.PI, capdelta: 0 };
export const placed = (name) => name.endsWith("far") ? 300 : name.endsWith("mid") ? 30 : 0, away = (name) => name === "lowaway" ? 30 : name === "cap" || name === "incap" || name === "capdelta" ? 0.5 : 3;
const square = ([x, y], [u, v], z, up) => [[[x, y, z], [u, y, z], [u, v, z]], [[x, y, z], [u, v, z], [x, v, z]]].flatMap(([a, b, c]) =>
  [...a, ...(up > 0 ? b : c), ...(up > 0 ? c : b), 0, 0, up, 0, 0, up, 0, 0, up, 0, 0, 0, 0, 0, 0]);
const [COS, SIN] = [Math.cos(37 * Math.PI / 180), Math.sin(37 * Math.PI / 180)], turned = ([x, y, z]) => [COS * x + SIN * z, y, COS * z - SIN * x];

export const instanceLamplit = async (F, scene, name) => {
  const far = placed(name), near = name.startsWith("near"), place = far ? turned : (p) => p, white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0);
  const instance = async (triangles, material, label) => scene.instance(await F.Prototype.fromTriangleArray({ material, label,
    triangles: triangles.flatMap((_, i) => i % 24 < 18 && i % 3 === 0 ? place(triangles.slice(i, i + 3)) : i % 24 < 18 ? [] : [0]) })).transform.move(far, 0, 0);
  const lamp = (p, intensity, radius) => { const [x, y, z] = place(p); scene.addPointLight(new F.PointLight(new F.Vector(x + far, y, z), white, intensity, radius)); };
  if (name.startsWith("cut") || name.startsWith("shut")) {
    const half = new F.Vector(0.5, 0.5, 0.5);
    const shut = name.startsWith("shut"), leaf = square([-0.3, -0.3], [0.3, 0.3], 0, 1), material = new F.Material(half, black, 1, 0, 0, 1, undefined, undefined, undefined, half);
    // Smooth over the curve of a sphere of radius 1/3 about [0, 0, -1/3], which lifts a floor's rays by up to 0.075
    if (shut) for (let t = 0; t < 48; t += 24) for (let k = t; k < t + 9; k += 3) { const n = [3 * leaf[k], 3 * leaf[k + 1], 1], l = Math.hypot(...n); n.forEach((c, i) => leaf[k + 9 + i] = c / l); }
    await instance(leaf, material, "leaf");
    if (shut) await instance([-2, -1, -0.05, 0, 2, -0.05, 2, -1, -0.05, 0, 0, -1, 0, 0, -1, 0, 0, -1, 0, 0, 0, 0, 0, 0], material, "shade"), lamp([0, 0, -3], 4 * Math.PI, 0.1);
    else lamp([1, 0, 0.1], 2 * Math.PI, 0.5);
    return;
  }
  if (name === "ball") {
    const at = (i, j) => { const u = (i + 0.3) * Math.PI / 16, v = j * Math.PI / 16; return [Math.sin(v) * Math.sin(u), Math.cos(v), Math.sin(v) * Math.cos(u)]; }, triangles = [];
    for (let i = 0; i < 32; i++) for (let j = 0; j < 16; j++) for (const t of [[at(i, j), at(i, j + 1), at(i + 1, j + 1)], [at(i, j), at(i + 1, j + 1), at(i + 1, j)]].slice(Number(j === 15) * -1, j ? 2 : 1))
      triangles.push(...t.flat(), ...t.flat(), 0, 0, 0, 0, 0, 0);
    await instance(triangles, new F.Material(white, black, 1, 0, 0, 1), "ball");
    const angle = 84 * Math.PI / 180;
    return lamp([1000 * Math.sin(angle), 0, 1000 * Math.cos(angle)], 2e6 * Math.PI, 1);
  }
  if (name.startsWith("under")) {
    const sheet = [[-9, -6, 4], [9, -6, 4], [0, 9, 4]], up = name === "under" ? 1 : -1;
    await instance([...(up > 0 ? sheet : sheet.reverse()).flat(), 0, 0, up, 0, 0, up, 0, 0, up, 0, 0, 0, 0, 0, 0], new F.Material(black, black, 1, 0, 0, 1), "sheet");
    await instance(square([-1, -1], [1, 1], 0, 1), new F.Material(white, black, 1, 0, 0, 1), "floor");
    return lamp([0.2, 0, 8], 64 * Math.PI, 0.4);
  }
  if (name.startsWith("low")) {
    const angle = 2 * Math.PI / 180, leaf = name.startsWith("lowleaf"), albedo = leaf ? new F.Vector(0.5, 0.5, 0.5) : white;
    await instance(square([-1, -1], [1, 1], 0, 1), new F.Material(albedo, black, 1, 0, 0, 1, undefined, undefined, undefined, leaf ? albedo : undefined), "floor");
    return lamp([1000 * Math.cos(angle), 0, 1000 * Math.sin(angle)], 5e5 * Math.PI / Math.sin(angle), 1);
  }
  if (name === "lamps" || name === "glow" || name === "once") {
    await instance(square([-1, -1], [1, 1], 0, 1), new F.Material(white, black, 0, 1, 0), "mirror");
    if (name === "glow") await instance(square([-1, -1.5], [2, 1], 8, -1), new F.Material(black, new F.Vector(0.25, 0.25, 0.25), 1, 0, 0, 1), "glow");
    for (const [z, radius, radiance] of [[5, 0.2, 0.5], [8, 0.5, 0.25], [8.2, 0.5, 0.125]].slice(0, name === "lamps" ? 3 : 1)) { const k = name === "once" ? 400 : 1; lamp([0, 0, k * z], radiance * Math.PI * (k * radius) ** 2, k * radius); }
    return;
  }
  if (name === "cap" || name === "incap" || name === "capdelta") {
    const inside = name === "incap";
    await instance(square([-1, -1], [1, 1], 0, 1), new F.Material(white, black, 1, 0, 0, 1), "floor");
    await instance(square([-20, -20], [20, 20], inside ? 0.95 : 1.2, -1), new F.Material(black, black, 1, 0, 0, 1), "wall");
    return lamp([0, 0, inside ? 0.9 : 1.5], inside ? 1 : 4, name === "capdelta" ? 0 : inside ? 1 : 0.8);
  }
  for (const [label, triangles, albedo] of [["plate", square([-3, -3], [0.2, 3], 4, -1), black], ["floor", square([-1, -1], [1, 1], 0, 1), white]].slice(Number(near)))
    await instance(triangles, new F.Material(albedo, black, 1, 0, 0, 1), label);
  if (near) lamp([0.6, 0, 0.8], 0.625 * Math.PI, 0.5); else lamp([0.2, 0, 8], 64 * Math.PI, 0.4);
};
