// A floor under a black .hdr sky of 64 x 32 whose one texel of 128000, twice what half floats hold, stands over it.
// The texel of the sky's sun, its left upper corner straight above the floor, and what a floor of albedo 1 returns of it: radiance
// 128000 / PI times the integral of the texel's linear filter, a tent a texel wide each way, by midpoint quadrature
// over longitude 2 PI u and polar angle PI v, the solid angle 2 PI^2 sin(PI v) du dv, the cosine sin(PI v) sin(2 PI u)
const SUN = [16, 16], TENT = Array.from({ length: 400 }, (_, i) => (i + 0.5) / 200 - 1);
export const SUNLIT = 128000 / Math.PI * TENT.reduce((a, x) => a + TENT.reduce((b, y) => b + (1 - Math.abs(x)) * (1 - Math.abs(y))
  * Math.sin(Math.PI * (SUN[1] + 0.5 + y) / 32) ** 2 * Math.sin(2 * Math.PI * (SUN[0] + 0.5 + x) / 64), 0), 0) / 200 ** 2 * 2 * Math.PI ** 2 / 64 / 32;

// The light such a sky sends is 255 times what its file and exposure say, where ambient white is 1
export const instanceSun = async (F, scene, albedo, exposure = 1) => {
  // Radiance RGBE: 250 * 2^(145 - 136) = 128000, each scanline four runs, a byte's, of red, green, blue and the exponent
  const run = (n, v) => [128 + n, v], scanline = (y) => [2, 2, 0, 64, ...[250, 250, 250, 145].flatMap((v) => y === SUN[1] ? [...run(SUN[0], 0), ...run(1, v), ...run(63 - SUN[0], 0)] : run(64, 0))];
  const file = [...new TextEncoder().encode("#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y 32 +X 64\n"), ...Array.from({ length: 32 }, (_, y) => scanline(y)).flat()];
  scene.environmentMap = new F.EnvironmentMap(new DataView(Uint8Array.from(file).buffer), exposure);
  scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]), material: new F.Material(new F.Vector(albedo, albedo, albedo), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "floor" }));
};
