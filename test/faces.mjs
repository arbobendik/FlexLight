// A white square facing the camera under one lamp far away, each case's value within 3%, for furnace.mjs and webgl2.mjs. A normal
// painted 53 degrees off into an opaque face and away from the camera (argument inward) is that of the same facet as its
// opposite: it takes the Lambert term of the lamp it sees, along that normal, 0.5. Plastic of IOR 1.5 and roughness 0.2 (argument
// plasticsun) and white diffuse under a clear coat of roughness 0.03 (argument coatsun), the lamp 15 degrees above them: a face
// returns R(l) of the light coming in and keeps R(v) of what leaves toward the camera, and its inside sends the rest back until it
// leaves, so that E / PI (1 - R(l)) (1 - R(v)) / (1 - Re) leaves, E / PI = 0.6, Re the cosine mean of R, by quadrature of Fresnel's
// equations over GGX's facets 0.7988 of it for the plastic and 0.7896 for the coat.
const SUN = Math.PI / 12, FAR = 1000;
export const FACES = { inward: 0.5, plasticsun: 0.6 * 0.7988, coatsun: 0.6 * 0.7896 };
export const instanceFace = async (F, scene, name) => {
  const white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0), n = name === "inward" ? [0.6, 0, -0.8] : [0, 0, 1];
  const material = name === "plasticsun" ? new F.Material(white, black, 0.2, 0, 0, 1.5) : new F.Material(white, black, 1, 0, 0, name === "inward" ? 1 : 1.5);
  if (name === "coatsun") material.specularLevel = 0, material.coat = 1;
  scene.instance(await F.Prototype.fromTriangleArray({ triangles: [[[-1, -1], [1, -1], [1, 1]], [[-1, -1], [1, 1], [-1, 1]]].flatMap((t) =>
    [...t.flatMap(([x, y]) => [x, y, 0]), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0]), material, label: name }));
  scene.addPointLight(name === "inward" ? new F.PointLight(new F.Vector(-150, 0, 200), white, 0.5 * Math.PI * 250 ** 2, 1)
    : new F.PointLight(new F.Vector(FAR * Math.cos(SUN), 0, FAR * Math.sin(SUN)), white, 0.6 * Math.PI * FAR ** 2 / Math.sin(SUN), 1));
};
