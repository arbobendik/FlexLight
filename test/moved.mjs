// A black square out of sight, made before the scene grew to ten objects, is moved in front of the camera and made to
// emit white once an object made before it was removed, for furnace.mjs and webgl2.mjs: it fills the picture, one in every pixel.
export const instanceMoved = async (F, scene) => {
  const triangles = [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) => [...t.flatMap(([x, y]) => [x, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  const square = await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 1, 0, 0, 1), label: "square" });
  const [first, moved] = Array.from({ length: 10 }, (_, i) => {
    const instance = scene.instance(square);
    instance.transform.position = new F.Vector(50 + 3 * i, 0, 0);
    return instance;
  });
  scene.remove(first);
  moved.transform.position = new F.Vector(0, 0, 0);
  moved.material.emissive = new F.Vector(1, 1, 1);
};
