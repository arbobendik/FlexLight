// The ray, the lights and the reads of the scene's textures the path tracer and the rasterizer share, composed before
// each, which declares the bindings they read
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
    let texel_position_mat: mat4x2<f32> = mat4x2<f32>(texel_position, texel_position, texel_position, texel_position);

    let texel_pos: mat4x2<f32> = mat4x2<f32>(
        floor(texel_position + vec2<f32>(0.0f, 0.0f)),
        floor(texel_position + vec2<f32>(1.0f, 0.0f)),
        floor(texel_position + vec2<f32>(0.0f, 1.0f)),
        floor(texel_position + vec2<f32>(1.0f, 1.0f))
    );

    let difference: mat4x2<f32> = texel_pos - texel_position_mat;

    var texel_weights: vec4<f32> = vec4<f32>(
        abs(difference[0].x * difference[0].y),
        abs(difference[1].x * difference[1].y),
        abs(difference[2].x * difference[2].y),
        abs(difference[3].x * difference[3].y),
    );
    // Convert to index, the neighbours of the last column and row being the first ones, as the texture repeats
    let next_texel: vec2<u32> = select(texel_position_u32 + 1u, vec2<u32>(0u), texel_position_u32 + 1u >= vec2<u32>(width, height));
    let t_texel_pos_u32_x: vec4<u32> = vec4<u32>(texel_position_u32.x, next_texel.x, texel_position_u32.x, next_texel.x);
    let t_texel_pos_u32_y: vec4<u32> = vec4<u32>(texel_position_u32.y, texel_position_u32.y, next_texel.y, next_texel.y);
    let texel_index: vec4<u32> = texture_data_offset + t_texel_pos_u32_x + t_texel_pos_u32_y * width;
    // Fetch texel and return result
    let uint_data_00: vec4<u32> = access_texture_data(texel_index.x);
    let uint_data_10: vec4<u32> = access_texture_data(texel_index.y);
    let uint_data_01: vec4<u32> = access_texture_data(texel_index.z);
    let uint_data_11: vec4<u32> = access_texture_data(texel_index.w);

    let float_data: mat4x4<f32> = mat4x4<f32>(
        vec4<f32>(uint_data_00),
        vec4<f32>(uint_data_10),
        vec4<f32>(uint_data_01),
        vec4<f32>(uint_data_11)
    );
    // Add weighted texels
    return float_data * texel_weights.wzyx;
}

// Stacks of the BVH traversals, one of the instances' and one of a triangle BVH, which no two traversals hold at once
var<private> instance_stack: array<u32, 16>;
var<private> triangle_stack: array<u32, 24>;

// Bounding volume intersection test
fn rayBoundingVolume(min_corner: vec3<f32>, max_corner: vec3<f32>, ray: Ray, max_len: f32) -> f32 {
    let inv_dir: vec3<f32> = 1.0f / ray.unit_direction;
    let v0: vec3<f32> = (min_corner - ray.origin) * inv_dir;
    let v1: vec3<f32> = (max_corner - ray.origin) * inv_dir;
    let tmin: f32 = max(max(min(v0.x, v1.x), min(v0.y, v1.y)), min(v0.z, v1.z));
    // Corner less start rounds by its own size alone => a few steps of the distance as room, and a hair for a ray along a side
    let far: vec3<f32> = fma(max(v0, v1), vec3<f32>(1.0f + exp2(-20.0f)), abs(inv_dir) * 1e-15f);
    let tmax: f32 = min(min(far.x, far.y), far.z);

    if (tmax >= max(tmin, BIAS) && tmin < max_len) {
        return tmin;
    } else {
        return POW32;
    }
}

// Bounding volume intersection test of an instance's box, let out by the room rounding needs between the world and the instance: eight
// roundings of the ray's start, or of 2048 units nearer to the origin
fn rayInstanceBox(min_corner: vec3<f32>, max_corner: vec3<f32>, ray: Ray, max_len: f32) -> f32 {
    let room: f32 = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0f) * exp2(-21.0f);
    return rayBoundingVolume(min_corner - room, max_corner + room, Ray(ray.origin, ray.unit_direction + 1e-20f), max_len);
}

// Where a ray meets a triangle: the weights of b and c and the distance along the ray, 0 for no hit. By Moeller and Trumbore, each
// edge let out across the ray by eight roundings of a's distance and the edges, more than this test's own rounding: triangles that
// share an edge overlap there, where a gap let light through. But by an eighth of a weight at most, as one seen nearly from its side
// would else be met far from its place, and one thinner than the room is no hit, as the ones beside it are
fn rayTriangle(a: vec3<f32>, b: vec3<f32>, c: vec3<f32>, ray: Ray, l: f32, two_sided: bool) -> vec3<f32> {
    let edge1: vec3<f32> = b - a;
    let edge2: vec3<f32> = c - a;
    let tvec: vec3<f32> = ray.origin - a;
    let pvec: vec3<f32> = cross(ray.unit_direction, edge2);
    let det: f32 = dot(edge1, pvec);
    let size: f32 = select(det, abs(det), two_sided);
    let extent: vec3<f32> = abs(tvec) + abs(edge1) + abs(edge2);
    let room: vec2<f32> = max(max(extent.x, extent.y), extent.z) * exp2(-21.0f) * vec2<f32>(dot(abs(pvec), vec3<f32>(1.0f)), dot(abs(edge1), vec3<f32>(1.0f)));
    let turn: f32 = sign(det);
    let u: f32 = dot(tvec, pvec) * turn;
    if (size <= room.x + room.y || u < - min(room.x, 0.125f * size) || u > size + min(room.x + room.y, 0.125f * size)) {
        return vec3<f32>(0.0f);
    }
    let qvec: vec3<f32> = cross(tvec, edge1);
    let v: f32 = dot(ray.unit_direction, qvec) * turn;
    if (v < - min(room.y, 0.125f * size) || u + v > size + min(room.x + room.y, 0.125f * size)) {
        return vec3<f32>(0.0f);
    }
    let first: f32 = clamp(u / size, 0.0f, 1.0f);
    let second: f32 = clamp(v / size, 0.0f, 1.0f - first);
    // The distance to the place named, so that both agree on a triangle seen nearly from its side too
    let s: f32 = dot(first * edge1 + second * edge2 - tvec, ray.unit_direction);
    return select(vec3<f32>(0.0f), vec3<f32>(first, second, s), s <= l && s > BIAS);
}

// Simplified rayTracer to only test if ray intersects anything
fn shadowTraverseTriangleBVH(instance_index: u32, ray: Ray, l: f32, two_sided: bool) -> bool {
    // Maximal distance a triangle can be away from the ray origin
    let instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    let inverse_transform: Transform = instance_transform[instance_index * 2u + 1u];
    let inverse_dir = inverse_transform.rotation * ray.unit_direction;

    let t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        normalize(inverse_dir) + 1e-20f // No part is 0 => no 0 * infinity in the boxes' test
    );
    let max_len: f32 = length(inverse_dir) * l;

    let instance_bvh_offset: u32 = instance_uint[instance_uint_offset + 1u];
    let instance_vertex_offset: u32 = instance_uint[instance_uint_offset + 2u];

    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;

    while (stack_index < 24u) {
        let bvh_offset: u32 = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        let vertex_offset: u32 = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        let indicator_and_children: vec3<u32> = access_triangle_bvh(bvh_offset).xyz;

        let bv0 = access_triangle_bounding_vertices(vertex_offset);
        let bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        let bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);

        if (indicator_and_children.x == 0u) {
            if (rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, max_len, two_sided).z != 0.0f) {
                return true;
            }

            if (indicator_and_children.z != UINT_MAX) {
                let bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
                let bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
                if (rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, max_len, two_sided).z != 0.0f) {
                    return true;
                }
            }
        } else {
            let dist0: f32 = rayBoundingVolume(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), t_ray, max_len);
            var dist1: f32 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoundingVolume(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, t_ray, max_len);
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
    // Get texture size as max iteration value
    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;

    while (stack_index < 16u) {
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
            dist0 = rayInstanceBox(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), ray, l);
        }

        if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            dist1 = rayInstanceBox(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, ray, l);
        }

        let dist_near = min(dist0, dist1);
        let dist_far = max(dist0, dist1);
        let near_child = select(child1, child0, dist0 < dist1);
        let far_child = select(child0, child1, dist0 < dist1);

        if (indicator == 0u) {
            // If node is a triangle, test for intersection, closest first
            if (dist_near != POW32) {
                if (shadowTraverseTriangleBVH(near_child, ray, l, two_sided)) {
                    return true;
                }
            }
            if (dist_far != POW32) {
                if (shadowTraverseTriangleBVH(far_child, ray, l, two_sided)) {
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
