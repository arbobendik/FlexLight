// A white floor seen from 3 above it, by a lamp's light alone, for furnace.mjs and webgl2.mjs, each case's value within
// 3%. A quarter of the way into the soft shadow of a straight edge halfway to a lamp of radius 0.4, whose light meets it
// from 8 above (argument edge): the part of an even disc beyond half its radius lights it, (acos(1/2) - sqrt(3) / 4) / PI
// = 0.1955 of an intensity of 64 PI, 0.1956 by quadrature over the cone the lamp fills; points crowding at the lamp's rim
// give a quarter. A lamp only two of its radii away, all above the floor (argument near), lights it as its centre would,
// I * cos / (PI * d^2) = 0.5.
export const LAMPLIT = { edge: 0.1956, near: 0.5 };
const square = ([x, y], [u, v], z, up) => [[[x, y, z], [u, y, z], [u, v, z]], [[x, y, z], [u, v, z], [x, v, z]]].flatMap(([a, b, c]) =>
  [...a, ...(up > 0 ? b : c), ...(up > 0 ? c : b), 0, 0, up, 0, 0, up, 0, 0, up, 0, 0, 0, 0, 0, 0]);

export const instanceLamplit = async (F, scene, near) => {
  const white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0);
  for (const [label, triangles, albedo] of [["plate", square([-3, -3], [0.2, 3], 4, -1), black], ["floor", square([-1, -1], [1, 1], 0, 1), white]].slice(Number(near)))
    scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(albedo, black, 1, 0, 0, 1), label }));
  scene.addPointLight(near ? new F.PointLight(new F.Vector(0.6, 0, 0.8), white, 0.625 * Math.PI, 0.5) : new F.PointLight(new F.Vector(0.2, 0, 8), white, 64 * Math.PI, 0.4));
};
