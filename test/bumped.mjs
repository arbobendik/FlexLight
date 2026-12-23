// A white floor in four strips under one lamp, for furnace.mjs and webgl2.mjs (argument bumped): each bears the image of
// a normal map of one slope, the image upright, turned a quarter, mirrored, its right to the left, and mirrored by its
// instance's transform, a scale of -1 along y. The map's normal leans 0.36 to the image's right and 0.48 up the image, of
// a height of 0.8, as glTF and OpenGL have it; the turned strip's image holds it with y down, DirectX's way, and says so. Each strip returns the Lambert term
// a I (n . l) / (PI d^2) of the slope its image shows, within 2%, so that a bump is lit as a bump, not as a dent; of so low an
// albedo a that what the slopes send each other is lost beside it.
const LAMP = [2, 1, 3], POWER = 800, ALBEDO = 0.05, WIDTH = 0.0131;
// The ways the image's right and up point on the floor
const WAYS = [[1, 0, 0, 1], [0, 1, -1, 0], [-1, 0, 0, 1], [1, 0, 0, -1]];
const BUMPS = WAYS.map(([a, b, c, d], k) => {
  const l = [LAMP[0] - (k - 1.5) * WIDTH, LAMP[1], LAMP[2]], n = [0.36 * a + 0.48 * c, 0.36 * b + 0.48 * d, 0.8];
  return ALBEDO * POWER * n.reduce((s, m, i) => s + m * l[i], 0) / (Math.PI * Math.hypot(...l) ** 3); });

// image(r, g, b) gives an image of that colour alone
export const instanceBumped = async (F, scene, image) => {
  for (const [k, [a, b, c, d]] of WAYS.entries()) {
    const down = k === 1, flip = k === 3 ? -1 : 1, x = [k === 0 ? -1 : (k - 2) * WIDTH, k === 3 ? 1 : (k - 1) * WIDTH];
    const corner = [[x[0], -1], [x[1], -1], [x[1], 1], [x[0], 1]], uv = ([x, y]) => [0.5 + 0.2 * (a * x + b * y), 0.5 - 0.2 * (c * x + d * flip * y)];
    const floor = scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[0, 1, 2], [0, 2, 3]].flatMap((t) => [...t.flatMap((i) => [...corner[i], 0]),
      0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap((i) => uv(corner[i]))]), material: new F.Material(new F.Vector(ALBEDO, ALBEDO, ALBEDO), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "floor" }));
    floor.normal = new F.NormalTexture(await image(173, down ? 66 : 189, 230), undefined, undefined, down);
    floor.transform.scale(new F.Vector(1, flip, 1));
  }
  scene.addPointLight(new F.PointLight(new F.Vector(...LAMP), new F.Vector(1, 1, 1), POWER, 0.01));
};
// Whether the image's quarters, each by the middle half of its columns, meet the strips' values
export const bumped = (pixels, size) => {
  const strips = BUMPS.map((_, k) => { const v = pixels.filter((_, i) => Math.abs(i % size + 0.5 - (k + 0.5) * size / 4) < size / 16); return v.reduce((s, c) => s + c) / v.length; });
  console.log(`strips ${strips.map((m) => m.toFixed(4)).join(", ")} of ${BUMPS.map((m) => m.toFixed(4)).join(", ")}`);
  return strips.every((m, k) => Math.abs(m / BUMPS[k] - 1) < 0.02);
};
