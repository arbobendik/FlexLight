// A white square facing the camera under one lamp, each case's value within 3%, for furnace.mjs and webgl2.mjs. A normal
// painted 53 degrees off into an opaque face and away from the camera (argument inward) is that of the same facet as its
// opposite: it takes the Lambert term of the lamp it sees, far away along that normal, 0.5.
export const FACES = { inward: 0.5 };
export const instanceFace = async (F, scene, name) => {
  const white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0), n = [0.6, 0, -0.8];
  scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]), material: new F.Material(white, black, 1, 0, 0, 1), label: name }));
  scene.addPointLight(new F.PointLight(new F.Vector(-150, 0, 200), white, 0.5 * Math.PI * 250 ** 2, 1));
};
