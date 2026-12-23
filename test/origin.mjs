// A mirror sends every ray straight back past the scene's origin onto a wall that shines white, for furnace.mjs and webgl2.mjs:
// one in every pixel. With the lamp each scene starts with they are three objects, so that a leaf of their tree holds one alone.
export const instanceOrigin = async (F, scene) => {
  const square = (h, z, n) => [[[-h, -h], [h, -h], [h, h]], [[-h, -h], [h, h], [-h, h]]].flatMap((t) => [...(n > 0 ? t : t.toReversed()).flatMap(([x, y]) => [x, y, z]), 0, 0, n, 0, 0, n, 0, 0, n, 0, 0, 0, 0, 0, 0]);
  const white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0);
  scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(1, -0.05, 1), material: new F.Material(white, black, 0, 1), label: "mirror" }));
  scene.instance(await F.Prototype.fromTriangleArray({ triangles: square(9, 5, -1), material: new F.Material(black, white, 1, 0, 0, 1), label: "wall" }));
};
