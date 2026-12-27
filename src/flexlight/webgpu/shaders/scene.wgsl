// The scene's bindings, the ray, the lights and the reads of the scene's textures the path tracer and the rasterizer share,
// composed before each, which declares its uniforms and the bindings it alone reads

// FlexKernels' blue-noise tensor, not bound in FlexLight yet: every draw takes its white noise
fn fkBlueNoise(x: u32, y: u32, t: u32) -> u32 { return 4294967295u; }
fn fkBlueNoiseSize() -> u32 { return 512u; }

const TRIANGLE_SIZE: u32 = 6u;

const INSTANCE_UINT_SIZE: u32 = 9u;

const TEXTURE_INSTANCE_SIZE: u32 = 4u;

// const INSTANCE_TRANSFORM_SIZE: u32 = 1u;
// const INSTANCE_MATERIAL_SIZE: u32 = 11u;

const BVH_TRIANGLE_SIZE: u32 = 1u;
const BVH_INSTANCE_SIZE: u32 = 3u;

const TRIANGLE_BOUNDING_VERTICES_SIZE: u32 = 5u;
const INSTANCE_BOUNDING_VERTICES_SIZE: u32 = 3u;

// const ZERO_FLOAT: f16 = 0.0;

const PI: f32 = 3.141592653589793;
const POW32: f32 = 4294967296.0;
const UINT_MAX: u32 = 4294967295u;
const UINT_MAX_M1: u32 = 4294967294u;
const BIAS: f32 = 0.0000152587890625;
const INV_255: f32 = 0.00392156862745098;

struct Transform {
    rotation: mat3x3<f32>,
    shift: vec3<f32>,
};

@group(0) @binding(0) var compute_out: texture_storage_2d_array<rgba32float, write>;
@group(0) @binding(1) var<storage, read> texture_offset: array<u32>;
@group(0) @binding(2) var texture_absolute_position: texture_2d<f32>;
@group(0) @binding(3) var texture_uv: texture_2d<f32>;
// ComputeTextureBindGroup
@group(1) @binding(0) var texture_data: texture_2d_array<u32>;
@group(1) @binding(1) var<storage, read> texture_instance: array<u32>;
// textureSample(hdri_map, hdri_sampler, direction * vec3f(1, 1, -1));
@group(1) @binding(2) var environment_map: texture_2d<f32>;
@group(1) @binding(3) var environment_map_sampler: sampler;
// ComputeGeometryBindGroup
@group(2) @binding(0) var triangles: texture_2d_array<f32>;
@group(2) @binding(1) var triangle_bvh: texture_2d_array<u32>;
@group(2) @binding(2) var triangle_bounding_vertices: texture_2d_array<f32>;

// ComputeDynamicBindGroup
@group(3) @binding(0) var<uniform> uniforms_float: UniformFloat;
@group(3) @binding(1) var<uniform> uniforms_uint: UniformUint;
@group(3) @binding(2) var<storage, read> lights: array<Light>;

@group(3) @binding(3) var<storage, read> instance_uint: array<u32>;
@group(3) @binding(4) var<storage, read> instance_transform: array<Transform>;
@group(3) @binding(5) var<storage, read> instance_material: array<Material>;
@group(3) @binding(6) var<storage, read> instance_bvh: array<u32>;
@group(3) @binding(7) var<storage, read> instance_bounding_vertices: array<vec4<f32>>;

// The least a ray leaves a face at p by, where another came to it a way long: four steps of the larger of that way and p's largest
// coordinate, by which p and the face may lie apart by rounding
fn roundingLift(p: vec3<f32>, way: f32) -> f32 {
    return max(max(max(abs(p.x), abs(p.y)), abs(p.z)), way) * exp2(-21.0f);
}

struct Ray {
    origin: vec3<f32>,
    unit_direction: vec3<f32>,
};

struct Light {
    position: vec3<f32>,
    is_area_light: f32,
    color: vec3<f32>,
    intensity: f32,
    variance: f32
};

fn access_triangle(index: u32) -> vec4<f32> {
    // Divide triangle index by 2048 * 2048 to get layer
    let layer: u32 = index >> 22u;
    // Get height of triangle
    let height: u32 = (index >> 11u) & 0x7FFu;
    // Get width of triangle
    let width: u32 = index & 0x7FFu;
    // Return triangle
    return textureLoad(triangles, vec2<u32>(width, height), layer, 0);
}

fn access_triangle_bvh(index: u32) -> vec4<u32> {
    // Divide triangle index by 2048 * 2048 to get layer
    let layer: u32 = index >> 22u;
    // Get height of triangle
    let height: u32 = (index >> 11u) & 0x7FFu;
    // Get width of triangle
    let width: u32 = index & 0x7FFu;
    // Return triangle
    return textureLoad(triangle_bvh, vec2<u32>(width, height), layer, 0);
}

fn access_triangle_bounding_vertices(index: u32) -> vec4<f32> {
    // Fetch from texture
    // Divide triangle index by 2048 * 2048 to get layer
    let layer: u32 = index >> 22u;
    // Get height of triangle
    let height: u32 = (index >> 11u) & 0x7FFu;
    // Get width of triangle
    let width: u32 = index & 0x7FFu;
    return textureLoad(triangle_bounding_vertices, vec2<u32>(width, height), layer, 0);
}

fn access_texture_data(index: u32) -> vec4<u32> {
    // Divide triangle index by 2048 * 2048 to get layer
    let layer: u32 = index >> 22u;
    // Get height of triangle
    let height: u32 = (index >> 11u) & 0x7FFu;
    // Get width of triangle
    let width: u32 = index & 0x7FFu;
    return textureLoad(texture_data, vec2<u32>(width, height), layer, 0);
    // return vec4<u32>(255u, 255u, 255u, 1u);
}

fn textureSample(index: u32, uv: vec2<f32>) -> vec4<f32> {
    let texture_instance_offset: u32 = index * TEXTURE_INSTANCE_SIZE;
    // Fetch data from texture instance buffer
    let texture_data_offset: u32 = texture_instance[texture_instance_offset];
    let width: u32 = texture_instance[texture_instance_offset + 2u];
    let height: u32 = texture_instance[texture_instance_offset + 3u];

    let texel_position: vec2<f32> = uv * vec2<f32>(f32(width), f32(height));
    let texel_position_u32: vec2<u32> = vec2<u32>(u32(texel_position.x), u32(texel_position.y));
    let frac: vec2<f32> = texel_position - floor(texel_position);
    // Convert to index, the neighbours of the last column and row being the first ones, as the texture repeats
    let next_texel: vec2<u32> = select(texel_position_u32 + 1u, vec2<u32>(0u), texel_position_u32 + 1u >= vec2<u32>(width, height));
    let row0: u32 = texture_data_offset + texel_position_u32.y * width;
    let row1: u32 = texture_data_offset + next_texel.y * width;
    // Fetch texel and return result
    let c00: vec4<f32> = vec4<f32>(access_texture_data(row0 + texel_position_u32.x));
    let c10: vec4<f32> = vec4<f32>(access_texture_data(row0 + next_texel.x));
    let c01: vec4<f32> = vec4<f32>(access_texture_data(row1 + texel_position_u32.x));
    let c11: vec4<f32> = vec4<f32>(access_texture_data(row1 + next_texel.x));
    return mix(mix(c00, c10, frac.x), mix(c01, c11, frac.x), frac.y);
}

// Stacks of the BVH traversals, one of the instances' and one of a triangle BVH, which no two traversals hold at once
var<private> instance_stack: array<u32, 16>;
var<private> triangle_stack: array<u32, 24>;

// Bounding volume intersection test with precomputed inverse ray direction
fn rayBoxInv(min_corner: vec3<f32>, max_corner: vec3<f32>, origin: vec3<f32>, inv_dir: vec3<f32>, max_len: f32) -> f32 {
    let v0: vec3<f32> = (min_corner - origin) * inv_dir;
    let v1: vec3<f32> = (max_corner - origin) * inv_dir;
    let lo: vec3<f32> = min(v0, v1);
    let hi: vec3<f32> = max(v0, v1);
    let tmin: f32 = max(max(lo.x, lo.y), lo.z);
    // Corner less start rounds by its own size alone => a few steps of the distance as room
    let tmax: f32 = min(min(hi.x, hi.y), hi.z) * (1.0f + exp2(-20.0f));
    return select(POW32, tmin, tmax >= max(tmin, BIAS) && tmin < max_len);
}

// Bounding volume intersection test
fn rayBoundingVolume(min_corner: vec3<f32>, max_corner: vec3<f32>, ray: Ray, max_len: f32) -> f32 {
    return rayBoxInv(min_corner, max_corner, ray.origin, 1.0f / ray.unit_direction, max_len);
}

// Bounding volume intersection test of an instance's box, let out by the room rounding needs between the world and the instance: eight
// roundings of the ray's start, or of 2048 units nearer to the origin
fn rayInstanceBox(min_corner: vec3<f32>, max_corner: vec3<f32>, ray: Ray, max_len: f32) -> f32 {
    let room: f32 = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0f) * exp2(-21.0f);
    return rayBoundingVolume(min_corner - room, max_corner + room, Ray(ray.origin, ray.unit_direction + 1e-20f), max_len);
}

// The share of a triangle by which each of its edges is let out
const EDGE_ROOM: f32 = exp2(-14.0f);

// Where a ray meets a triangle: the weights of b and c and the distance along the ray, 0 for no hit. By Moeller and Trumbore, each
// edge let out a little: triangles that share an edge overlap there, where a gap let light through. One lower, seen along the ray,
// than 2^-18 of the way to a is no hit, as its place would be rounding, and the ones beside it are met
fn rayTriangle(a: vec3<f32>, b: vec3<f32>, c: vec3<f32>, ray: Ray, l: f32, two_sided: bool) -> vec3<f32> {
    let edge1: vec3<f32> = b - a;
    let edge2: vec3<f32> = c - a;
    let pvec: vec3<f32> = cross(ray.unit_direction, edge2);
    let det: f32 = dot(edge1, pvec);
    if (!(two_sided || det > 0.0f) || det == 0.0f) {
        return vec3<f32>(0.0f);
    }
    let inv_det: f32 = 1.0f / det;
    let tvec: vec3<f32> = ray.origin - a;
    let u: f32 = dot(tvec, pvec) * inv_det;
    if (!(u >= - EDGE_ROOM && u <= 1.0f + EDGE_ROOM)) {
        return vec3<f32>(0.0f);
    }
    let qvec: vec3<f32> = cross(tvec, edge1);
    let v: f32 = dot(ray.unit_direction, qvec) * inv_det;
    if (!(v >= - EDGE_ROOM && u + v <= 1.0f + EDGE_ROOM)) {
        return vec3<f32>(0.0f);
    }
    let s: f32 = dot(edge2, qvec) * inv_det;
    if (!(s <= l && s > BIAS)) {
        return vec3<f32>(0.0f);
    }
    if (!(dot(tvec, tvec) * (dot(edge1, edge1) + dot(edge2, edge2)) <= exp2(36.0f) * det * det)) {
        return vec3<f32>(0.0f);
    }
    let first: f32 = clamp(u, 0.0f, 1.0f);
    return vec3<f32>(first, clamp(v, 0.0f, 1.0f - first), s);
}

#if CLEAR_TEXELS
// The share of a shadow ray's light that the clear texels on its way let through
var<private> let_through: f32;

// Whether a shadow ray goes on through the texel of a triangle that it met at uv: let_through keeps the share that passes, by
// which a path's ray passes at random
fn passesTexel(instance_index: u32, triangle_index: u32, uv: vec2<f32>) -> bool {
    let instance_uint_offset: u32 = instance_index * INSTANCE_UINT_SIZE;
    let albedo_texture_id: u32 = instance_uint[instance_uint_offset + 3u];
    if (albedo_texture_id == UINT_MAX || texture_instance[albedo_texture_id * TEXTURE_INSTANCE_SIZE + 1u] != 4u) {
        return false;
    }
    let triangle_offset: u32 = instance_uint[instance_uint_offset] + triangle_index * TRIANGLE_SIZE;
    let t4: vec4<f32> = access_triangle(triangle_offset + 4u);
    let t5: vec4<f32> = access_triangle(triangle_offset + 5u);
    let barycentric: vec2<f32> = fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * vec3<f32>(1.0f - uv.x - uv.y, uv));
    let_through *= 1.0f - textureSample(albedo_texture_id, barycentric).w * INV_255;
    return let_through > 0.0f;
}

#endif
// Simplified rayTracer to only test if ray intersects anything
fn shadowTraverseTriangleBVH(instance_index: u32, ray: Ray, l: f32, two_sided: bool) -> bool {
    // Maximal distance a triangle can be away from the ray origin
    let instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    let inverse_transform: Transform = instance_transform[instance_index * 2u + 1u];
    let inverse_dir = inverse_transform.rotation * ray.unit_direction;
    let len_factor: f32 = length(inverse_dir);

    let t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        inverse_dir / len_factor + 1e-20f // No part is 0 => no 0 * infinity in the boxes' test
    );
    let inv_dir: vec3<f32> = 1.0f / t_ray.unit_direction;
    let max_len: f32 = len_factor * l;

    let instance_bvh_offset: u32 = instance_uint[instance_uint_offset + 1u];
    let instance_vertex_offset: u32 = instance_uint[instance_uint_offset + 2u];

    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;

    // Counted up to a bound no walk reaches, as each node is met once at most: a loop Chrome can't prove to end gets a counter of two words
    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (stack_index >= 24u) { break; }
        let bvh_offset: u32 = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        let vertex_offset: u32 = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        let indicator_and_children: vec3<u32> = access_triangle_bvh(bvh_offset).xyz;

        let bv0 = access_triangle_bounding_vertices(vertex_offset);
        let bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        let bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);

        if (indicator_and_children.x == 0u) {
#if CLEAR_TEXELS
            let met: vec3<f32> = rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, max_len, two_sided);
            if (met.z != 0.0f && !passesTexel(instance_index, indicator_and_children.y, met.xy)) {
#else
            if (rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, max_len, two_sided).z != 0.0f) {
#endif
                return true;
            }

            if (indicator_and_children.z != UINT_MAX) {
                let bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
                let bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
#if CLEAR_TEXELS
                let met: vec3<f32> = rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, max_len, two_sided);
                if (met.z != 0.0f && !passesTexel(instance_index, indicator_and_children.z, met.xy)) {
#else
                if (rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, max_len, two_sided).z != 0.0f) {
#endif
                    return true;
                }
            }
        } else {
            let dist0: f32 = rayBoxInv(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), t_ray.origin, inv_dir, max_len);
            var dist1: f32 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, max_len);
            }

            let near_child = select(indicator_and_children.z, indicator_and_children.y, dist0 < dist1);
            let far_child = select(indicator_and_children.y, indicator_and_children.z, dist0 < dist1);

            if (max(dist0, dist1) != POW32) {
                triangle_stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (min(dist0, dist1) != POW32) {
                node_index = near_child;
                continue;
            }
        }
        // Go on with the last child on the stack
        if (stack_index == 0u) {
            break;
        }
        stack_index -= 1u;
        node_index = triangle_stack[stack_index];
    }

    // If nothing was hit, return false (not in shadow)
    return false;
}

// Simplified rayTracer to only test if ray intersects anything
fn shadowTraverseInstanceBVH(ray: Ray, l: f32, two_sided: bool) -> bool {
#if CLEAR_TEXELS
    let_through = 1.0f;
#endif
    // Get texture size as max iteration value
    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;
    let room: f32 = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0f) * exp2(-21.0f);
    let inv_dir: vec3<f32> = 1.0f / (ray.unit_direction + 1e-20f);

    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (stack_index >= 16u) { break; }
        let bvh_offset: u32 = node_index * BVH_INSTANCE_SIZE;
        let vertex_offset: u32 = node_index * INSTANCE_BOUNDING_VERTICES_SIZE;

        let indicator = instance_bvh[bvh_offset];
        let child0 = instance_bvh[bvh_offset + 1u];
        let child1 = instance_bvh[bvh_offset + 2u];

        let bv0 = instance_bounding_vertices[vertex_offset];
        let bv1 = instance_bounding_vertices[vertex_offset + 1u];
        let bv2 = instance_bounding_vertices[vertex_offset + 2u];

        var dist0: f32 = POW32;
        var dist1: f32 = POW32;
        if (child0 != UINT_MAX_M1) {
            dist0 = rayBoxInv(bv0.xyz - room, vec3<f32>(bv0.w, bv1.xy) + room, ray.origin, inv_dir, l);
        }

        if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            dist1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, l);
        }

        let dist_near = min(dist0, dist1);
        let dist_far = max(dist0, dist1);
        let near_child = select(child1, child0, dist0 < dist1);
        let far_child = select(child0, child1, dist0 < dist1);

        if (indicator == 0u) {
            // If node is an instance, test for intersection, closest first. Both from one place, as two calls take longer
            for (var turn: u32 = 0u; turn < 2u; turn++) {
                if (select(dist_near, dist_far, turn == 1u) == POW32) { break; }
                if (shadowTraverseTriangleBVH(select(near_child, far_child, turn == 1u), ray, l, two_sided)) {
                    return true;
                }
            }
        } else {
            // If node is an AABB, push the further child to stack and go on with the nearer one
            if (dist_far != POW32) {
                instance_stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (dist_near != POW32) {
                node_index = near_child;
                continue;
            }
        }
        // Go on with the last child on the stack
        if (stack_index == 0u) {
            break;
        }
        stack_index -= 1u;
        node_index = instance_stack[stack_index];
    }
    // If nothing was hit, return false (not in shadow)
    return false;
}
