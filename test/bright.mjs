// Pictures whose single samples pass 65504, a half float's end, for furnace.mjs and webgl2.mjs, each case's value within 3%. An
// emitter of radiance 200000 seen straight on (argument flare) has it in every pixel. A white floor lit by one over a mirror alone
// (argument spark), which no light sample reaches, as the emitter shows the floor its black back: the floor's rays meet the
// emitter's image by chance, one of 37, each then worth 200000, and their mean is that times the integral over the image of side
// 2, moved by 2.2 and 6 away, of cos^2 / (PI d^2).
const RADIANCE = 200000, SIDE = 2.2, N = 256;
let share = 0;
for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const x = SIDE + (2 * i + 1) / N - 1, y = (2 * j + 1) / N - 1; share += 36 / (x * x + y * y + 36) ** 2 / Math.PI * 4 / N ** 2; }
export const BRIGHT = { flare: RADIANCE, spark: RADIANCE * share };
const square = (x, z, half, up) => [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
  [...(up > 0 ? t : t.reverse()).flatMap(([a, b]) => [x + half * a, half * b, z]), 0, 0, up, 0, 0, up, 0, 0, up, 0, 0, 0, 0, 0, 0]);
export const instanceBright = async (F, scene, name) => {
  const grey = (v) => new F.Vector(v, v, v), add = async (label, triangles, ...material) =>
    scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(...material), label }));
  if (name === "flare") return add("emitter", square(0, 0, 1, 1), grey(0), grey(RADIANCE), 1, 0, 0, 1);
  await add("floor", square(0, 0, 0.5, 1), grey(1), grey(0), 1, 0, 0, 1);
  await add("emitter", square(SIDE, 2, 1, 1), grey(0), grey(RADIANCE), 1, 0, 0, 1);
  await add("mirror", square(0, 4, 20, -1), grey(1), grey(0), 0, 1, 0);
};
