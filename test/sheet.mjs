// A black sheet 0.12 wide just behind a camera that looks straight down at a floor, a mirror left of the middle and white
// right of it, hides a bright lamp from both: every pixel is black, as neither a mirrored ray nor a shadow ray passes the
// sheet, also where it meets the edge two triangles share. Of two triangles, whose diagonal is the image's (argument
// seam), or of 7,200 with legs of 2 mm (argument fine).
export const CELLS = { seam: 1, fine: 60 };
const square = ([x, y], [u, v], z, up) => [[[x, y, z], [u, y, z], [u, v, z]], [[x, y, z], [u, v, z], [x, v, z]]].flatMap(([a, b, c]) =>
  [...a, ...(up > 0 ? b : c), ...(up > 0 ? c : b), 0, 0, up, 0, 0, up, 0, 0, up, 0, 0, 0, 0, 0, 0]);

export const instanceSheet = async (F, scene, cells) => {
  const all = (x) => new F.Vector(x, x, x), at = (i) => 0.12 * i / cells - 0.06;
  const add = async (label, triangles, ...material) => scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(...material), label }));
  const grid = Array.from({ length: cells * cells }, (_, k) => [k % cells, Math.floor(k / cells)]);
  await add("sheet", grid.flatMap(([i, j]) => square([at(i), at(j)], [at(i + 1), at(j + 1)], 3.2, -1)), all(0), all(0), 1, 0, 0, 1);
  // Its diagonal beside the sheet's, whose crack leads to the lamp, not to its crack
  await add("lamp", square([-0.056, -0.059], [0.056, 0.056], 3.3, -1), all(0), all(1e4), 1, 0, 0, 1);
  await add("mirror", square([-1, -1], [0, 1], 0, 1), all(1), all(0), 0, 1, 0);
  await add("floor", square([0, -1], [1, 1], 0, 1), all(1), all(0), 1, 0, 0, 1);
};

// The pixels of the image's left and right half the lamp reaches
export const reached = (value, size) => [0, 1].map((half) => Array.from({ length: size * size }, (_, p) => p)
  .filter((p) => Math.floor(p % size * 2 / size) === half && value(p) > 0.002).length);
