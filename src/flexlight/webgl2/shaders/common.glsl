#version 300 es

precision highp float;
precision highp int;
precision highp sampler2D;
precision highp usampler2D;
precision highp sampler2DArray;
precision highp usampler2DArray;

// FlexKernels' blue-noise tensor, not bound in FlexLight yet: every draw takes its white noise
uint fkBlueNoise(uint x, uint y, uint t) { return 4294967295u; }
uint fkBlueNoiseSize() { return 512u; }

const uint TRIANGLE_SIZE = 6u;

const uint INSTANCE_UINT_SIZE = 9u;

const uint TEXTURE_INSTANCE_SIZE = 4u;

const uint BVH_TRIANGLE_SIZE = 1u;
const uint BVH_INSTANCE_SIZE = 3u;

const uint TRIANGLE_BOUNDING_VERTICES_SIZE = 5u;
const uint INSTANCE_BOUNDING_VERTICES_SIZE = 3u;

const float PI = 3.141592653589793;
const float POW32 = 4294967296.0;
const uint UINT_MAX = 4294967295u;
const uint UINT_MAX_M1 = 4294967294u;
const float BIAS = 0.0000152587890625;
const float INV_255 = 0.00392156862745098;

struct Transform {
    mat3 rotation;
    vec3 shift;
};

struct Ray {
    vec3 origin;
    vec3 unit_direction;
};

struct Light {
    vec3 position;
    float is_area_light;
    vec3 color;
    float intensity;
    float variance;
};

struct Hit {
    vec2 uv;
    uint instance_index;
    uint triangle_index;
    uint is_point_light;
    float dist;
};

// Geometry buffer of raster pass
uniform sampler2D texture_absolute_position;
uniform usampler2D texture_offset;
// Texture data
uniform usampler2DArray texture_data;
uniform usampler2DArray texture_instance;
uniform sampler2D environment_map;
// Geometry
uniform sampler2DArray triangles;
uniform usampler2DArray triangle_bvh;
uniform sampler2DArray triangle_bounding_vertices;
// Scene
uniform sampler2DArray lights;
uniform usampler2DArray instance_uint;
uniform sampler2DArray instance_transform;
uniform sampler2DArray instance_material;
uniform usampler2DArray instance_bvh;
uniform sampler2DArray instance_bounding_vertices;

uniform mat3 inv_view_matrix;
uniform vec3 camera_position;
uniform vec3 ambient;

uniform uvec2 render_size;
uniform uint frame;
uniform uint samples;
uniform uint max_bounces;
uniform uvec2 environment_map_size;
uniform uint light_count;

layout(location = 0) out vec4 render_out;

ivec3 buffer_position(uint index) {
    // Divide index by 2048 * 2048 to get layer, remainder is split into row and column
    return ivec3(int(index & 0x7FFu), int((index >> 11u) & 0x7FFu), int(index >> 22u));
}

vec4 access_triangle(uint index) {
    return texelFetch(triangles, buffer_position(index), 0);
}

uvec4 access_triangle_bvh(uint index) {
    return texelFetch(triangle_bvh, buffer_position(index), 0);
}

vec4 access_triangle_bounding_vertices(uint index) {
    return texelFetch(triangle_bounding_vertices, buffer_position(index), 0);
}

uvec4 access_texture_data(uint index) {
    return texelFetch(texture_data, buffer_position(index), 0);
}

uint access_texture_instance(uint index) {
    return texelFetch(texture_instance, buffer_position(index), 0).x;
}

uint access_instance_uint(uint index) {
    return texelFetch(instance_uint, buffer_position(index), 0).x;
}

uint access_instance_bvh(uint index) {
    return texelFetch(instance_bvh, buffer_position(index), 0).x;
}

vec4 access_instance_bounding_vertices(uint index) {
    return texelFetch(instance_bounding_vertices, buffer_position(index), 0);
}

// Transforms are stored as 3 rotation columns followed by the shift, each padded to 4 floats
Transform access_instance_transform(uint index) {
    uint offset = index * 4u;
    return Transform(
        mat3(texelFetch(instance_transform, buffer_position(offset), 0).xyz, texelFetch(instance_transform, buffer_position(offset + 1u), 0).xyz, texelFetch(instance_transform, buffer_position(offset + 2u), 0).xyz),
        texelFetch(instance_transform, buffer_position(offset + 3u), 0).xyz
    );
}

// Position, is area light | color, intensity | variance, pad
Light access_light(uint index) {
    uint offset = index * 3u;
    vec4 l0 = texelFetch(lights, buffer_position(offset), 0);
    vec4 l1 = texelFetch(lights, buffer_position(offset + 1u), 0);
    vec4 l2 = texelFetch(lights, buffer_position(offset + 2u), 0);
    return Light(l0.xyz, l0.w, l1.xyz, l1.w, l2.x);
}

vec4 textureSample(uint index, vec2 uv) {
    uint texture_instance_offset = index * TEXTURE_INSTANCE_SIZE;
    // Fetch data from texture instance buffer
    uint texture_data_offset = access_texture_instance(texture_instance_offset);
    uint width = access_texture_instance(texture_instance_offset + 2u);
    uint height = access_texture_instance(texture_instance_offset + 3u);

    vec2 texel_position = uv * vec2(float(width), float(height));
    uvec2 texel_position_u32 = uvec2(texel_position);
    vec2 frac = texel_position - floor(texel_position);
    // Convert to index, the neighbours of the last column and row being the first ones, as the texture repeats
    uvec2 next_texel = uvec2(texel_position_u32.x + 1u < width ? texel_position_u32.x + 1u : 0u, texel_position_u32.y + 1u < height ? texel_position_u32.y + 1u : 0u);
    uint row0 = texture_data_offset + texel_position_u32.y * width;
    uint row1 = texture_data_offset + next_texel.y * width;
    vec4 c00 = vec4(access_texture_data(row0 + texel_position_u32.x));
    vec4 c10 = vec4(access_texture_data(row0 + next_texel.x));
    vec4 c01 = vec4(access_texture_data(row1 + texel_position_u32.x));
    vec4 c11 = vec4(access_texture_data(row1 + next_texel.x));
    return mix(mix(c00, c10, frac.x), mix(c01, c11, frac.x), frac.y);
}

#if CLEAR_TEXELS
// The share of a shadow ray's light that the clear texels on its way let through
float let_through = 1.0;

// Whether a shadow ray goes on through the texel of a triangle that it met at uv: let_through keeps the share that passes, by
// which a path's ray passes at random
bool passesTexel(uint instance_index, uint triangle_index, vec2 uv) {
    uint instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;
    uint albedo_texture_id = access_instance_uint(instance_uint_offset + 3u);
    if (albedo_texture_id == UINT_MAX || access_texture_instance(albedo_texture_id * TEXTURE_INSTANCE_SIZE + 1u) != 4u) {
        return false;
    }
    uint triangle_offset = access_instance_uint(instance_uint_offset) + triangle_index * TRIANGLE_SIZE;
    vec4 t4 = access_triangle(triangle_offset + 4u);
    vec4 t5 = access_triangle(triangle_offset + 5u);
    vec2 barycentric = fract(mat3x2(t4.zw, t5.xy, t5.zw) * vec3(1.0 - uv.x - uv.y, uv));
    let_through *= 1.0 - textureSample(albedo_texture_id, barycentric).w * INV_255;
    return let_through > 0.0;
}

#endif
// The least a ray leaves a face at p by, where another came to it a way long: four steps of the larger of that way and p's largest
// coordinate, by which p and the face may lie apart by rounding
float roundingLift(vec3 p, float way) {
    return max(max(max(abs(p.x), abs(p.y)), abs(p.z)), way) * exp2(-21.0);
}

// The share of a triangle by which each of its edges is let out
const float EDGE_ROOM = exp2(-14.0);

// Where a ray meets a triangle: the weights of b and c and the distance along the ray, 0 for no hit. By Moeller and Trumbore, each
// edge let out a little: triangles that share an edge overlap there, where a gap let light through. One lower, seen along the ray,
// than 2^-18 of the way to a is no hit, as its place would be rounding, and the ones beside it are met
vec3 rayTriangle(vec3 a, vec3 b, vec3 c, Ray ray, float l, bool two_sided) {
    vec3 edge1 = b - a;
    vec3 edge2 = c - a;
    vec3 pvec = cross(ray.unit_direction, edge2);
    float det = dot(edge1, pvec);
    if (!(two_sided || det > 0.0) || det == 0.0) {
        return vec3(0.0);
    }
    float inv_det = 1.0 / det;
    vec3 tvec = ray.origin - a;
    float u = dot(tvec, pvec) * inv_det;
    if (!(u >= - EDGE_ROOM && u <= 1.0 + EDGE_ROOM)) {
        return vec3(0.0);
    }
    vec3 qvec = cross(tvec, edge1);
    float v = dot(ray.unit_direction, qvec) * inv_det;
    if (!(v >= - EDGE_ROOM && u + v <= 1.0 + EDGE_ROOM)) {
        return vec3(0.0);
    }
    float s = dot(edge2, qvec) * inv_det;
    if (!(s <= l && s > BIAS)) {
        return vec3(0.0);
    }
    if (!(dot(tvec, tvec) * (dot(edge1, edge1) + dot(edge2, edge2)) <= exp2(36.0) * det * det)) {
        return vec3(0.0);
    }
    float first = clamp(u, 0.0, 1.0);
    return vec3(first, clamp(v, 0.0, 1.0 - first), s);
}

// Bounding volume intersection test with precomputed inverse ray direction
float rayBoxInv(vec3 min_corner, vec3 max_corner, vec3 origin, vec3 inv_dir, float max_len) {
    vec3 v0 = (min_corner - origin) * inv_dir;
    vec3 v1 = (max_corner - origin) * inv_dir;
    vec3 lo = min(v0, v1);
    vec3 hi = max(v0, v1);
    float tmin = max(max(lo.x, lo.y), lo.z);
    // Corner less start rounds by its own size alone => a few steps of the distance as room
    float tmax = min(min(hi.x, hi.y), hi.z) * (1.0 + exp2(-20.0));
    return tmax >= max(tmin, BIAS) && tmin < max_len ? tmin : POW32;
}

// Bounding volume intersection test
float rayBoundingVolume(vec3 min_corner, vec3 max_corner, Ray ray, float max_len) {
    return rayBoxInv(min_corner, max_corner, ray.origin, 1.0 / ray.unit_direction, max_len);
}

// Bounding volume intersection test of an instance's box, let out by the room rounding needs between the world and the instance: eight
// roundings of the ray's start, or of 2048 units nearer to the origin
float rayInstanceBox(vec3 min_corner, vec3 max_corner, Ray ray, float max_len) {
    float room = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0) * exp2(-21.0);
    return rayBoundingVolume(min_corner - room, max_corner + room, Ray(ray.origin, ray.unit_direction + 1e-20), max_len);
}

// Simplified rayTracer to only test if ray intersects anything
bool shadowTraverseTriangleBVH(uint instance_index, Ray ray, float l, bool two_sided, uvec2 skip) {
    // Maximal distance a triangle can be away from the ray origin
    uint instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    Transform inverse_transform = access_instance_transform(instance_index * 2u + 1u);
    vec3 inverse_dir = inverse_transform.rotation * ray.unit_direction;
    float len_factor = length(inverse_dir);

    Ray t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        inverse_dir / len_factor + 1e-20 // No part is 0 => no 0 * infinity in the boxes' test
    );
    vec3 inv_dir = 1.0 / t_ray.unit_direction;
    float max_len = len_factor * l;

    uint instance_bvh_offset = access_instance_uint(instance_uint_offset + 1u);
    uint instance_vertex_offset = access_instance_uint(instance_uint_offset + 2u);

    uint stack[24];
    uint stack_index = 0u;
    uint node_index = 0u;

    while (stack_index < 24u) {
        uint bvh_offset = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        uint vertex_offset = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        uvec3 indicator_and_children = access_triangle_bvh(bvh_offset).xyz;

        vec4 bv0 = access_triangle_bounding_vertices(vertex_offset);
        vec4 bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        vec4 bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);

        if (indicator_and_children.x == 0u) {
#if CLEAR_TEXELS
            if (any(notEqual(uvec2(instance_index, indicator_and_children.y), skip))) {
                vec3 met = rayTriangle(bv0.xyz, vec3(bv0.w, bv1.xy), vec3(bv1.zw, bv2.x), t_ray, max_len, two_sided);
                if (met.z != 0.0 && !passesTexel(instance_index, indicator_and_children.y, met.xy)) return true;
            }
#else
            if (any(notEqual(uvec2(instance_index, indicator_and_children.y), skip)) && rayTriangle(bv0.xyz, vec3(bv0.w, bv1.xy), vec3(bv1.zw, bv2.x), t_ray, max_len, two_sided).z != 0.0) {
                return true;
            }
#endif

            if (indicator_and_children.z != UINT_MAX) {
                vec4 bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
                vec4 bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
#if CLEAR_TEXELS
                if (any(notEqual(uvec2(instance_index, indicator_and_children.z), skip))) {
                    vec3 met = rayTriangle(bv2.yzw, bv3.xyz, vec3(bv3.w, bv4.xy), t_ray, max_len, two_sided);
                    if (met.z != 0.0 && !passesTexel(instance_index, indicator_and_children.z, met.xy)) return true;
                }
#else
                if (any(notEqual(uvec2(instance_index, indicator_and_children.z), skip)) && rayTriangle(bv2.yzw, bv3.xyz, vec3(bv3.w, bv4.xy), t_ray, max_len, two_sided).z != 0.0) {
                    return true;
                }
#endif
            }
        } else {
            float dist0 = rayBoxInv(bv0.xyz, vec3(bv0.w, bv1.xy), t_ray.origin, inv_dir, max_len);
            float dist1 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoxInv(vec3(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, max_len);
            }

            uint near_child = dist0 < dist1 ? indicator_and_children.y : indicator_and_children.z;
            uint far_child = dist0 < dist1 ? indicator_and_children.z : indicator_and_children.y;

            if (max(dist0, dist1) != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (min(dist0, dist1) != POW32) {
                node_index = near_child;
                continue;
            }
        }
        if (stack_index == 0u) break;
        stack_index -= 1u;
        node_index = stack[stack_index];
    }

    // If nothing was hit, return false (not in shadow)
    return false;
}

// Simplified rayTracer to only test if ray intersects anything
bool shadowTraverseInstanceBVH(Ray ray, float l, bool two_sided, uvec2 skip) {
#if CLEAR_TEXELS
    let_through = 1.0;
#endif
    uint stack[16];
    uint stack_index = 0u;
    uint node_index = 0u;
    float room = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0) * exp2(-21.0);
    vec3 inv_dir = 1.0 / (ray.unit_direction + 1e-20);

    while (stack_index < 16u) {
        uint bvh_offset = node_index * BVH_INSTANCE_SIZE;
        uint vertex_offset = node_index * INSTANCE_BOUNDING_VERTICES_SIZE;

        uint indicator = access_instance_bvh(bvh_offset);
        uint child0 = access_instance_bvh(bvh_offset + 1u);
        uint child1 = access_instance_bvh(bvh_offset + 2u);

        vec4 bv0 = access_instance_bounding_vertices(vertex_offset);
        vec4 bv1 = access_instance_bounding_vertices(vertex_offset + 1u);
        vec4 bv2 = access_instance_bounding_vertices(vertex_offset + 2u);

        float dist0 = POW32;
        float dist1 = POW32;
        if (child0 != UINT_MAX_M1) {
            dist0 = rayBoxInv(bv0.xyz - room, vec3(bv0.w, bv1.xy) + room, ray.origin, inv_dir, l);
        }

        if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            dist1 = rayBoxInv(vec3(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, l);
        }

        float dist_near = min(dist0, dist1);
        float dist_far = max(dist0, dist1);
        uint near_child = dist0 < dist1 ? child0 : child1;
        uint far_child = dist0 < dist1 ? child1 : child0;

        if (indicator == 0u) {
            // If node is a triangle, test for intersection, closest first
            if (dist_near != POW32) {
                if (shadowTraverseTriangleBVH(near_child, ray, l, two_sided, skip)) {
                    return true;
                }
            }
            if (dist_far != POW32) {
                if (shadowTraverseTriangleBVH(far_child, ray, l, two_sided, skip)) {
                    return true;
                }
            }
        } else {
            // If node is an AABB, push children to stack, furthest first
            if (dist_far != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (dist_near != POW32) {
                node_index = near_child;
                continue;
            }
        }
        if (stack_index == 0u) break;
        stack_index -= 1u;
        node_index = stack[stack_index];
    }
    // If nothing was hit, return false (not in shadow)
    return false;
}

// Distance along a sphere-light shadow ray to the sphere surface (entry outside, exit inside), clamped on grazing miss
float sphereShadowLen(vec3 center, float radius, vec3 origin, vec3 dir, float fallback) {
    vec3 to_c = center - origin;
    float tca = dot(to_c, dir);
    vec3 perp = to_c - tca * dir;
    float d2 = dot(perp, perp);
    float r2 = radius * radius;
    if (d2 > r2) return tca > BIAS ? min(tca, fallback) : fallback;
    float thc = sqrt(r2 - d2);
    float t0 = tca - thc;
    float t1 = tca + thc;
    return t0 > BIAS ? t0 : (t1 > BIAS ? t1 : fallback);
}

