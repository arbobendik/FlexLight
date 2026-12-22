// Shapes and scenes that rows of furnace.mjs and webgl2.mjs share, described there: triangles of positions, normals and
// uvs, and the scenes built of them by the engine F
const flat = (p, n) => [...p.flat(), ...n, ...n, ...n, 0, 0, 0, 0, 0, 0];
const vector = (F, v) => new F.Vector(v, v, v);
const matte = (F, albedo, emissive = 0) => new F.Material(vector(F, albedo), vector(F, emissive), 1, 0, 0, 1);
const instance = async (F, scene, triangles, material) => scene.instance(await F.Prototype.fromTriangleArray({ triangles, material, label: "shape" }));

// The square of side 2h about (x, y, z), of normal n
export const square = (h, z, n = [0, 0, 1], [x, y] = [0, 0]) => [[[-h, -h], [h, -h], [h, h]], [[-h, -h], [h, h], [-h, h]]]
  .flatMap((t) => flat(t.map(([u, v]) => [u + x, v + y, z]), n));

// A closed slab 4 x 4 x 0.05 about z = c, smooth, its corner normals the diagonals of the faces meeting there, the face
// toward +z last
export const slab = (c) => {
  const out = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const h = [2, 2, 0.025], p = (u, v) => { const q = [0, 0, c]; q[k] += s * h[k];
      q[(k + 1) % 3] += u * h[(k + 1) % 3]; q[(k + 2) % 3] += v * h[(k + 2) % 3]; return q; };
    const q = [p(-1, -1), p(1, -1), p(1, 1), p(-1, 1)];
    const n = (x) => [Math.sign(x[0]), Math.sign(x[1]), Math.sign(x[2] - c)].map((y) => y / Math.sqrt(3));
    for (const t of s > 0 ? [[0, 1, 2], [0, 2, 3]] : [[0, 2, 1], [0, 3, 2]])
      out.push(...t.flatMap((i) => q[i]), ...t.flatMap((i) => n(q[i])), 0, 0, 0, 0, 0, 0);
  }
  return out;
};

// The closed box of half side 4 around a scene, its faces wound and smooth along the inward normal
export const room = () => {
  const out = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const at = (a, b) => [0, 1, 2].map((j) => j === k ? 4 * s : j === (k + 1) % 3 ? -4 * a * s : 4 * b);
    const n = [0, 1, 2].map((j) => j === k ? -s : 0), q = [at(-1, -1), at(1, -1), at(1, 1), at(-1, 1)];
    for (const t of [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]) out.push(...flat(t, n));
  }
  return out;
};

export const instanceHidden = async (F, scene) => {
  await instance(F, scene, slab(1).slice(-48), matte(F, 0, 1));
  await instance(F, scene, slab(1).slice(0, -48), matte(F, 0));
  await instance(F, scene, square(10, 0), matte(F, 1));
};

export const instanceLeaning = async (F, scene) => {
  await instance(F, scene, square(4, 0, [0.95, 0, -0.3122499]), matte(F, 1));
  await instance(F, scene, square(4, -2), matte(F, 0, 1));
};

// The floor under the pane of glass of the given roughness, which is returned
export const instanceGlasspane = async (F, scene, roughness) => {
  scene.addPointLight(new F.PointLight(new F.Vector(1.5, 0, 1.5), vector(F, 1), 5, 0.1));
  await instance(F, scene, square(10, 0), matte(F, 1));
  return instance(F, scene, slab(0.25), new F.Material(vector(F, 1), vector(F, 0), roughness, 0, 1, 1.5));
};

// The plate spans x and the slope [0, -s, c], its front wound along [0, c, s], its back 0.05 behind it
export const instancePlate = async (F, scene) => {
  const [c, s] = [Math.cos(11 * Math.PI / 180), Math.sin(11 * Math.PI / 180)], p = (u, v, d) => [u, -s * v - c * d, c * v - s * d];
  const front = [[-2, 2], [2, 2], [2, -2], [-2, 2], [2, -2], [-2, -2]], side = (t, d, n) => flat(t.map((i) => p(...front[i], d)), n);
  scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 4000), vector(F, 1), 2.5e7, 20));
  await instance(F, scene, [[0, 1, 2], [3, 4, 5]].flatMap((t) => [...side(t, 0, [0, -0.5, Math.sqrt(3) / 2]), ...side(t.reverse(), 0.05, [0, -c, -s])]), matte(F, 1));
};

export const instanceMirrored = async (F, scene) => {
  const box = [];
  for (let k = 0; k < 3; k++) for (const s of [-1, 1]) {
    const p = (u, v) => { const q = []; q[k] = 0.5 * s; q[(k + 1) % 3] = 0.5 * u * s; q[(k + 2) % 3] = 0.5 * v; return q; }, n = [0, 1, 2].map((j) => j === k ? s : 0);
    for (const t of [[p(-1, -1), p(1, -1), p(1, 1)], [p(-1, -1), p(1, 1), p(-1, 1)]]) box.push(...flat(t, n));
  }
  scene.addPointLight(new F.PointLight(new F.Vector(0, 2000, 2000 * Math.sqrt(3)), vector(F, 1), 2.5e7, 20));
  (await instance(F, scene, box, matte(F, 1))).transform.scale(new F.Vector(-1, 1, 1));
};

// Two squares of an 8 x 8 image, seen in the middle of its last column on the left and of its last row on the right
export const instanceBorder = async (F, scene, image) => {
  for (const [x, u, v] of [[-1, 7.5, 2.5], [0, 4.5, 7.5]])
    (await instance(F, scene, [[[0, -1], [1, -1], [1, 1]], [[0, -1], [1, 1], [0, 1]]].flatMap((t) =>
      [...t.flatMap(([a, y]) => [x + a, y, 0]), 0, 0, 1, 0, 0, 1, 0, 0, 1, ...t.flatMap(() => [u / 8, v / 8])]), matte(F, 0, 1))).emissive = new F.EmissiveTexture(image);
};
