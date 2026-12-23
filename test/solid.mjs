// Rays from inside closed solids, for furnace.mjs and webgl2.mjs: every one meets its solid, whatever it is aimed at, so none
// may pass where it is aimed at an edge two triangles share or at a corner several share, by the closest hit's walk or by the
// shadow rays'. A ray laid in a face's plane may meet the solid or not, but where it says it does, the place it names is in the
// triangle, and on the ray where the distance it names ends. Solids of 320 triangles, each begun at a random corner of its own,
// a sphere's corners moved in and out by a tenth, 2 mm in radius at the origin, and 1 m on either side of it.
// And a plate of 7200 triangles with legs of 2 mm facing down between a lamp and a white floor, which lies in the dark beneath it.
export const SOLIDS = [["1 m", 1, 0.8], ["2 mm", 0.002, 0], ["1 m beyond the origin", 1, -0.8]];
const unit = (v) => v.map((c) => c / Math.hypot(...v)), G = (1 + Math.sqrt(5)) / 2;

export const instanceSolids = async (F, scene) => {
  for (const [label, size, off] of SOLIDS) {
    const corners = [[-1, G, 0], [1, G, 0], [-1, -G, 0], [1, -G, 0]].flatMap(([x, y, z]) => [[x, y, z], [z, x, y], [y, z, x]]).map(unit), moved = new Map();
    let faces = corners.flatMap((a, i) => corners.flatMap((b, j) => corners.flatMap((c, k) => i < j && i < k && [[a, b], [b, c], [c, a]].every(([p, q]) => Math.hypot(...p.map((v, m) => v - q[m])) < 1.1)
      && a[0] * (b[1] * c[2] - b[2] * c[1]) + a[1] * (b[2] * c[0] - b[0] * c[2]) + a[2] * (b[0] * c[1] - b[1] * c[0]) > 0 && j !== k ? [[a, b, c]] : [])));
    for (let n = 0; n < 2; n++) faces = faces.flatMap(([a, b, c]) => { const [p, q, r] = [[a, b], [b, c], [c, a]].map(([u, v]) => unit(u.map((x, m) => x + v[m])));
      return [[a, p, r], [p, b, q], [r, q, c], [p, q, r]]; });
    const at = (p) => { const key = p.map((c) => c.toFixed(6) * 1 + 0).join(); if (!moved.has(key)) { const r = size * (0.9 + 0.2 * Math.random()); moved.set(key, p.map((c) => Math.fround(off + r * c))); } return moved.get(key); };
    const triangles = faces.flatMap((face) => { const turn = Math.floor(3 * Math.random()); return [0, 1, 2].flatMap((k) => at(face[(k + turn) % 3])).concat(...face, 0, 0, 0, 0, 0, 0); });
    scene.instance(await F.Prototype.fromTriangleArray({ triangles, label, material: new F.Material(new F.Vector(0, 0, 0), new F.Vector(0, 0, 0), 1, 0, 0, 1) }));
  }
};

export const instancePlate = async (F, scene) => {
  const white = new F.Vector(1, 1, 1), black = new F.Vector(0, 0, 0), square = (x, y, w, h, z) => [[[x, y, z], [x + w, y, z], [x + w, y + h, z]], [[x, y, z], [x + w, y + h, z], [x, y + h, z]]]
    .flatMap((corners) => [...corners.flat(), 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  const cells = Array.from({ length: 3600 }, (_, k) => square(0.06 - 0.002 * (k % 60), 0.002 * Math.floor(k / 60) - 0.06, -0.002, 0.002, 3.2)).flat();
  for (const [label, triangles, albedo] of [["plate", cells, black], ["floor", square(-1, -1, 2, 2, 0), white]])
    scene.instance(await F.Prototype.fromTriangleArray({ triangles, material: new F.Material(albedo, black, 1, 0, 0, 1), label }));
  scene.addPointLight(new F.PointLight(new F.Vector(0, 0, 3.3), white, 100, 0.01));
};

// The path tracer's shader with such rays in place of its paths: solid x % 3 by the pixel's column, in every third row
// aimed at an edge, at a corner and laid in a face's plane; red one that passes the closest hit's walk or, in a plane, names no
// place in the triangle or one over 1 % of an edge from the ray's end, green one that passes the shadow rays'
export const aimed = (code) => !/pt_initial_hook\(global_invocation_id\)/.test(code) ? code : code.replace(/(fn compute\([^{]*\{\s*)pt_initial_hook\(global_invocation_id\)/, "$1aimedRay(global_invocation_id.xy)") + `
fn aimedRay(p: vec2<u32>) {
    var state: u32 = p.x + uniforms_uint.render_size.x * (p.y + uniforms_uint.render_size.y * uniforms_uint.frame);
    var random: array<f32, 6>;
    for (var i: u32 = 0u; i < 6u; i++) { let next: Random = pcg(state); state = next.state; random[i] = next.value; }
    let solid: u32 = p.x % 3u;
    let t: mat3x3<f32> = worldTriangle(solid, instance_uint[solid * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE + min(u32(random[0] * 320.0f), 319u));
    let k: u32 = min(u32(random[1] * 3.0f), 2u);
    let aim: vec3<f32> = select(t[k], mix(t[k], t[(k + 1u) % 3u], random[2]), p.y % 3u == 0u);
    let start: vec3<f32> = vec3<f32>(${SOLIDS.map(([, , off]) => `${off.toFixed(1)}f`).join(", ")})[solid] + (vec3<f32>(random[3], random[4], random[5]) - 0.5f) * 0.2f * vec3<f32>(${SOLIDS.map(([, size]) => size + "f").join(", ")})[solid];
    if (p.y % 3u == 2u) {
        let way: vec3<f32> = normalize((random[2] - 0.5f) * (t[1] - t[0]) + (random[3] - 0.5f) * (t[2] - t[0]));
        let before: vec3<f32> = (t[0] + t[1] + t[2]) / 3.0f - way * distance(t[0], t[1]) * (1.0f + random[4]);
        let met: Hit = traverseInstanceBVH(Ray(before, way), false, POW32, Hit(vec2<f32>(0.0f), UINT_MAX, UINT_MAX, 0u, 0.0f));
        let bits: vec2<u32> = bitcast<vec2<u32>>(met.uv);
        let named: vec3<f32> = worldTriangle(solid, met.triangle_index) * vec3<f32>(1.0f - met.uv.x - met.uv.y, met.uv);
        let wrong: bool = any(bits > vec2<u32>(0x3F800001u)) || distance(named, before + way * met.distance) > 0.01f * distance(t[0], t[1]);
        textureStore(compute_out, p, 0, vec4<f32>(f32(met.instance_index == solid && wrong), 0.0f, 0.0f, 1.0f));
        return;
    }
    let ray: Ray = Ray(start, normalize(aim - start));
    let hit: Hit = traverseInstanceBVH(ray, false, POW32, Hit(vec2<f32>(0.0f), UINT_MAX, UINT_MAX, 0u, 0.0f));
    let shadowed: bool = shadowTraverseInstanceBVH(ray, 2.0f * distance(start, aim), true);
    textureStore(compute_out, p, 0, vec4<f32>(f32(hit.instance_index != solid), f32(!shadowed), 0.0f, 1.0f));
}
`;

// The same rays in WebGL2's path tracer, whose picture they leave white where one passes in any frame, else black
export const aimedGl = (code) => !/^Hit traverseInstanceBVH/m.test(code) ? code : code.replace("    // Average with previous frames", "    final_color = aimedRay(uvec2(screen_pos)) * 65519.0;\n$&").replace(/^void main/m, `
vec3 aimedRay(uvec2 p) {
    uint state = p.x + render_size.x * (p.y + render_size.y * frame);
    float random[6];
    for (int i = 0; i < 6; i++) { Random next = pcg(state); state = next.state; random[i] = next.value; }
    uint solid = p.x % 3u, first = (access_instance_uint(solid * INSTANCE_UINT_SIZE) / TRIANGLE_SIZE + min(uint(random[0] * 320.0), 319u)) * TRIANGLE_SIZE;
    vec4 t0 = access_triangle(first), t1 = access_triangle(first + 1u), t2 = access_triangle(first + 2u);
    vec3 t[3] = vec3[3](t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x));
    uint k = min(uint(random[1] * 3.0), 2u);
    vec3 aim = p.y % 3u == 0u ? mix(t[k], t[(k + 1u) % 3u], random[2]) : t[k];
    float off[3] = float[3](${SOLIDS.map(([, , off]) => off.toFixed(1)).join()}), size[3] = float[3](${SOLIDS.map(([, size]) => size.toFixed(3)).join()});
    vec3 start = off[solid] + (vec3(random[3], random[4], random[5]) - 0.5) * 0.2 * size[solid];
    if (p.y % 3u == 2u) {
        vec3 way = normalize((random[2] - 0.5) * (t[1] - t[0]) + (random[3] - 0.5) * (t[2] - t[0])), before = (t[0] + t[1] + t[2]) / 3.0 - way * distance(t[0], t[1]) * (1.0 + random[4]);
        Hit met = traverseInstanceBVH(Ray(before, way), false, UINT_MAX);
        if (met.instance_index != solid) return vec3(0.0);
        t0 = access_triangle(met.triangle_index * TRIANGLE_SIZE), t1 = access_triangle(met.triangle_index * TRIANGLE_SIZE + 1u), t2 = access_triangle(met.triangle_index * TRIANGLE_SIZE + 2u);
        vec3 named = t0.xyz * (1.0 - met.uv.x - met.uv.y) + vec3(t0.w, t1.xy) * met.uv.x + vec3(t1.zw, t2.x) * met.uv.y;
        return vec3(any(greaterThan(floatBitsToUint(met.uv), uvec2(0x3F800001u))) || distance(named, before + way * met.dist) > 0.01 * distance(t[0], t[1]), 0.0, 0.0);
    }
    Ray ray = Ray(start, normalize(aim - start));
    return vec3(traverseInstanceBVH(ray, false, UINT_MAX).instance_index != solid, !shadowTraverseInstanceBVH(ray, 2.0 * distance(start, aim), true, uvec2(UINT_MAX)), 0.0);
}

$&`);

// How many rays passed each solid, by the sums of red and green over the frames, and whether none did
export const passed = ([red, green], size, frames) => SOLIDS.map(([label], solid) => ["edges", "corners", "faces laid along"].map((what, kind) => {
  const own = Array.from({ length: size * size }, (_, p) => p).filter((p) => p % size % 3 === solid && Math.floor(p / size) % 3 === kind), of = (c) => own.reduce((a, p) => a + c[p], 0);
  console.log(`${label}: ${of(red)} closest hits and ${of(green)} shadow rays of ${own.length * frames} wrong at ${what}`);
  return of(red) + of(green);
})).flat().every((n) => n === 0);
