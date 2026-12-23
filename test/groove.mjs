// A white matte floor whose normal map leans it 53 degrees, to the right in the picture's left half and to the left in its
// right one, under a sun 20 degrees high on the right, of irradiance power, for furnace.mjs and webgl2.mjs (argument groove). A bump stands for a relief, a V
// groove of that slope and its mirror image: from straight above its leaning side sends up what the groove does, by
// radiosity within 3%, not what one free wall would, which is twice as much toward the sun and nothing, black, away from it.
const [S, C] = [0.8, 0.6], SUN = [Math.cos(Math.PI / 9), Math.sin(Math.PI / 9)], FAR = 1000, N = 200;
// The radiance of the shown wall, of normal (S, C), under a sun of irradiance 1 from (toward * SUN.x, SUN.y): both walls have
// length 1, points at the middles of N strips; light and strips meet a wall by their cosines, a strip's over 2 r, as long as the groove
const groove = (toward) => {
  const at = (side, h) => [-side * C * h, S * h], l = [toward * SUN[0], SUN[1]], strips = Array.from({ length: N }, (_, i) => (i + 0.5) / N);
  const lit = (side) => strips.map((h) => { const cos = side * S * l[0] + C * l[1], [x, y] = at(side, h), [a, b] = at(-side, 1);
    return cos <= 0 || (a - x) * l[0] > 0 && l[1] / Math.abs(l[0]) < (b - y) / Math.abs(a - x) ? 0 : cos; });
  const share = strips.map((h) => strips.map((k) => { const [x, y] = at(1, h), [a, b] = at(-1, k), d = [a - x, b - y], r = Math.hypot(...d);
    return Math.max(0, S * d[0] + C * d[1]) * Math.max(0, S * d[0] - C * d[1]) / (2 * r ** 3 * N); }));
  const first = [lit(1), lit(-1)]; let now = first;
  for (let k = 0; k < 100; k++) now = first.map((e, w) => e.map((x, i) => x + share[i].reduce((t, f, j) => t + f * now[1 - w][j], 0)));
  return now[0].reduce((t, x) => t + x, 0) / N / Math.PI;
};
const DUE = [groove(1), groove(-1)];
export const instanceGroove = async (F, scene, image, power = 1) => {
  for (const k of [0, 1]) scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[k - 1, -1], [k, -1], [k, 1]], [[k - 1, -1], [k, 1], [k - 1, 1]]].flatMap((t) =>
    [...t.flatMap((c) => [...c, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flat().map((c) => 0.5 + 0.2 * c)]), material: new F.Material(new F.Vector(1, 1, 1), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "floor" }))
    .normal = new F.NormalTexture(await image(k ? 26 : 230, 128, 204));
  scene.addPointLight(new F.PointLight(new F.Vector(FAR * SUN[0], 0, FAR * SUN[1]), new F.Vector(1, 1, 1), power * FAR ** 2, 0.01));
};
// Whether both halves, without the columns at the seam, meet their dues
export const grooved = (pixels, size, power = 1) => {
  const halves = [0, 1].map((k) => { const v = pixels.filter((_, i) => Math.abs(i % size + 0.5 - (k + 0.5) * size / 2) < size / 8); return v.reduce((s, c) => s + c) / v.length / power; });
  console.log(`grooves ${halves.map((m) => m.toFixed(4)).join(", ")} of ${DUE.map((m) => m.toFixed(4)).join(", ")}`);
  return halves.every((m, k) => Math.abs(m / DUE[k] - 1) < 0.03);
};
