// The BVH builder, on the CPU alone, after `bash ./build-script`: every leaf holds at most the two objects the shaders
// read and lies no deeper than their walks' stacks reach, 14 for the instances' BVH and 22 for a triangle BVH, and the
// leaves hold every object once. On objects each 13 times as far away as the last (argument instances) and triangles
// each twice as far (argument triangles), which a split parts one at a time, and beside each a thousand of them at one
// place, which no split parts. And of triangles from millimetres to kilometres from the origin, flat ones too (argument
// boxes), every box as the shaders read it, a node's and the prototype's, is the least one about the corners as they read them,
// and an instance, scaled and moved, gives them the mesh's largest coordinate as its reach, by which they give a ray room there
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
const INSTANCES = process.argv[2] === "instances", NODE = INSTANCES ? 3 : 4, REACH = INSTANCES ? 14 : 22;
// A leaf's child from here on is a point light, as every scene starts with one, or none
const LIGHT = 2 ** 32 - 2;
const triangle = (x) => [x, x, x, 1.1 * x, x, x, x, 1.1 * x, x, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0];
const at = INSTANCES ? Array.from({ length: 30 }, (_, i) => 13 ** i) : Array.from({ length: 60 }, (_, i) => 2 ** i);
at.push(...Array(1000).fill(1));
const prototype = (triangles) => F.Prototype.fromTriangleArray({ triangles, material: new F.Material(), label: "" });
let bvh;
if (INSTANCES) {
  const scene = new F.Scene(), one = await prototype(triangle(1));
  for (const x of at) {
    const { transform } = scene.instance(one);
    transform.position = new F.Vector(x, 0, 0);
    transform.scale(0.1 * x);
  }
  scene.updateBuffers();
  bvh = scene.instanceBVHManager.bufferView;
} else {
  bvh = (await prototype(at.flatMap(triangle))).bvh;
}
if (process.argv[2] === "boxes") {
  const spread = (k) => (k % 2 ? 1 : -1) * 10 ** (k % 60 / 10 - 3), all = Array.from({ length: 6000 }, (_, i) => triangle(1).map((x, k) => k > 8 ? x
    : i % 3 === k % 3 ? spread(i) : spread(i * 7 + (k % 3) * 11) * (1 + 0.1 * Math.sin(i + k)))).flat();
  const mesh = await prototype(all), { bvh, boundingVertices: v, bounding } = mesh;
  let boxes = 0, open = 0, wide = 0;
  const check = (low, high, corners) => { boxes++; const past = [0, 1, 2].flatMap((axis) => { const x = corners.map((c) => c[axis]); return [Math.min(...x) - low[axis], high[axis] - Math.max(...x)]; });
    open += past.some((d) => d < 0), wide += past.some((d) => d > 0); };
  const below = (node) => { const [inner, ...children] = bvh.slice(node * 4, node * 4 + 3), at = (i, n) => Array.from(v.slice(node * 20 + i, node * 20 + i + n));
    return children.flatMap((child, k) => { if (child >= LIGHT) return []; if (!inner) return [0, 3, 6].map((i) => at(9 * k + i, 3)); const corners = below(child); check(at(6 * k, 3), at(6 * k + 3, 3), corners); return corners; }); };
  const corners = below(0), { transform } = new F.Scene().instance(mesh), most = corners.flat().reduce((a, c) => Math.max(a, Math.abs(c)), 0);
  check([...bounding.min], [...bounding.max], corners);
  transform.position = new F.Vector(1, 2, 3), transform.scale(0.01);
  const reach = transform.transformArray[31];
  console.log(`boxes: of ${boxes}, ${open} don't hold their corners and ${wide} are wider; reach ${reach} of ${most}`), process.exit(open || wide || reach !== most ? 1 : 0);
}
const seen = Array(at.length).fill(0);
let deepest = 0;
const walk = (node, depth) => {
  deepest = Math.max(deepest, depth);
  const [inner, ...children] = bvh.slice(node * NODE, node * NODE + 3);
  for (const child of children) if (child < LIGHT) inner ? walk(child, depth + 1) : seen[child]++;
};
walk(0, 0);
const lost = seen.filter((n) => n === 0).length, twice = seen.filter((n) => n > 1).length;
console.log(`${process.argv[2]}: ${at.length} objects, ${lost} in no leaf, ${twice} in more than one, deepest leaf ${deepest} of ${REACH}`);
process.exit(lost === 0 && twice === 0 && deepest <= REACH ? 0 : 1);
