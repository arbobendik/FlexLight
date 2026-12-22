// Ridges of 20 degrees either way under a lamp straight above, seen 12 degrees over their plane, for furnace.mjs and
// webgl2.mjs (argument ridges): on the image's left as triangles, whose slopes that lean from the view stand hidden
// behind the others, on its right as the normal map of a flat sheet, which shows them too. Lit as the slopes toward
// the view are, not as their backs, they leave the right half within 3% of the left.
const SLOPE = Math.PI / 9, WIDTH = 0.1, VIEW = 78 / 180 * Math.PI;
// The map's one texel: tilted up the image, on every other strip down, its v turned round
export const RIDGE_TEXEL = [0, Math.sin(SLOPE), Math.cos(SLOPE)].map((n) => Math.round((n + 1) * 127.5)).concat(255);

export const instanceRidges = async (F, scene, camera, normalMap) => {
  const all = (x) => new F.Vector(x, x, x), height = WIDTH * Math.tan(SLOPE);
  for (const flat of [false, true]) {
    const triangles = [], [a, b] = flat ? [0, 1] : [-1, 0];
    for (let k = -20; k < 20; k++) {
      const rises = k % 2 === 0, z = flat ? [0, 0] : rises ? [0, height] : [height, 0], up = rises ? -1 : 1;
      const corners = [[a, 0], [b, 0], [b, 1], [a, 1]], normal = flat ? [0, 0, 1] : [0, up * Math.sin(SLOPE), Math.cos(SLOPE)];
      for (const t of [[0, 1, 2], [0, 2, 3]]) triangles.push(...t.flatMap((i) => [corners[i][0], (k + corners[i][1]) * WIDTH, z[corners[i][1]]]),
        ...normal, ...normal, ...normal, ...t.flatMap((i) => [corners[i][0] === a ? 0.3 : 0.7, corners[i][1] === (up > 0 ? 0 : 1) ? 0.7 : 0.3]));
    }
    const ridges = scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(all(0.2), all(0), 1, 0, 0, 1), label: flat ? "mapped" : "ridges" }));
    if (flat) ridges.normal = normalMap;
  }
  scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 4000), all(1), 1e8, 20));
  camera.position = new F.Vector(0, 10 * Math.sin(VIEW), 10 * Math.cos(VIEW));
  camera.direction = new F.Vector(0, VIEW);
  camera.fov = 3;
};

// Whether the image's halves, the ridges' and the map's, are as bright
export const alike = (ridges, mapped) => ridges > 0.3 && Math.abs(mapped / ridges - 1) < 0.03;
