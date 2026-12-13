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

struct UniformFloat {
    view_matrix: mat3x3<f32>,
    inv_view_matrix: mat3x3<f32>,

    camera_position: vec3<f32>,
    ambient: vec3<f32>,

    max_reprojection: f32,

    prev_view_matrix: mat3x3<f32>,
    prev_camera_position: vec3<f32>,
};

struct UniformUint {
    render_size: vec2<u32>,
    temporal_target: u32,
    temporal_max: u32,

    is_temporal: u32,
    samples: u32,
    max_bounces: u32,
    tonemapping_operator: u32,

    environment_map_size: vec2<u32>,
    light_count: u32,
    frame: u32,
    restir_decorrelation: u32,
    restir_neighbours: u32,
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
// Luminance CDF of the environment map, rows with the marginal CDF in the last column, probabilities in the second channel
@group(1) @binding(4) var environment_cdf: texture_2d<f32>;
// ComputeGeometryBindGroup
@group(2) @binding(0) var triangles: texture_2d_array<f32>;
@group(2) @binding(1) var triangle_bvh: texture_2d_array<u32>;
@group(2) @binding(2) var triangle_bounding_vertices: texture_2d_array<f32>;
// Light BVH: header, nodes of four texels and trails, addressed as the triangles
@group(2) @binding(3) var light_tree: texture_2d_array<u32>;

// ComputeDynamicBindGroup
@group(3) @binding(0) var<uniform> uniforms_float: UniformFloat;
@group(3) @binding(1) var<uniform> uniforms_uint: UniformUint;
@group(3) @binding(2) var<storage, read> lights: array<Light>;

@group(3) @binding(3) var<storage, read> instance_uint: array<u32>;
@group(3) @binding(4) var<storage, read> instance_transform: array<Transform>;
@group(3) @binding(5) var<storage, read> instance_material: array<Material>;
@group(3) @binding(6) var<storage, read> instance_bvh: array<u32>;
@group(3) @binding(7) var<storage, read> instance_bounding_vertices: array<vec4<f32>>;

// Whether the scene has a translucent material: without, materials read as none, and translucency compiles out
override TRANSLUCENT: bool = false;
// Whether the scene has a material with a sheen: without, materials read as none, and sheen compiles out
override SHEEN: bool = false;
// Whether the scene has an anisotropic material: without, materials read as isotropic, and anisotropy compiles out
override ANISOTROPY: bool = false;
// Whether the scene has rough glass: without, light's second meeting with it compiles out
override ROUGH_GLASS: bool = false;
// Whether the scene has closed coloured glass, which absorbs a path's whole way through it: without, that compiles out
override ABSORPTION: bool = false;
// Whether the scene has a transmissive material of IOR 1: without, every occluder blocks shadow rays
override STRAIGHT_THROUGH: bool = false;
// Whether glass disperses light, whose wavelengths' light is kept apart then
override DISPERSION: bool = true;
// Whether ReSTIR reuses the initial samples: without, restir_initial writes the image itself
override RESTIR_USED: bool = true;

struct Hit {
    uv: vec2<f32>,
    instance_index: u32,
    triangle_index: u32,
    is_point_light: u32,
    distance: f32,
};

// Ray sphere intersection test.
fn raySphere(center: vec3<f32>, radius: f32, ray: Ray, max_len: f32) -> f32 {
    let L: vec3<f32> = center - ray.origin;
    let tca: f32 = dot(L, ray.unit_direction);

    let d2: f32 = dot(L, L) - tca * tca;
    if (d2 > radius * radius) {
        return POW32;
    }

    let thc: f32 = sqrt(radius * radius - d2);
    let t0: f32 = tca - thc;
    let t1: f32 = tca + thc;

    if (t0 > BIAS && t0 < max_len) {
        return t0;
    }

    if (t1 > BIAS && t1 < max_len) {
        return t1;
    }

    return POW32;
}

// Test for closest ray triangle intersection
fn traverseTriangleBVH(instance_index: u32, ray: Ray, max_len: f32, skip: Hit) -> Hit {
    // Maximal distance a triangle can be away from the ray origin
    let instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    let inverse_transform: Transform = instance_transform[instance_index * 2u + 1u];
    let inverse_dir = inverse_transform.rotation * ray.unit_direction;
    let len_factor: f32 = length(inverse_dir);
    let len_factor_inv: f32 = 1.0f / len_factor;

    let t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        inverse_dir * len_factor_inv + 1e-20f // No part is 0 => no 0 * infinity in the boxes' test
    );

    let triangle_instance_offset: u32 = instance_uint[instance_uint_offset];
    let instance_bvh_offset: u32 = instance_uint[instance_uint_offset + 1u];
    let instance_vertex_offset: u32 = instance_uint[instance_uint_offset + 2u];

    // Hit object
    // First element of vector is current closest intersection point
    var hit: Hit = Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, max_len);
    // Stack for BVH traversal
    var stack = array<u32, 24>();
    var stack_index: u32 = 1u;

    while (stack_index > 0u && stack_index < 24u) {
        stack_index -= 1u;
        var node_index: u32 = stack[stack_index];

        let bvh_offset: u32 = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        let vertex_offset: u32 = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        let indicator_and_children: vec3<u32> = access_triangle_bvh(bvh_offset).xyz;

        let bv0 = access_triangle_bounding_vertices(vertex_offset);
        let bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        let bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);
        let bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
        let bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);

        if (indicator_and_children.x == 0u) {
            // Run Moeller-Trumbore algorithm for both triangles
            // Test if ray even intersects
            let intersect0: vec3<f32> = rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, hit.distance * len_factor, true);
            if (intersect0.z != 0.0 && !(instance_index == skip.instance_index
                && triangle_instance_offset / TRIANGLE_SIZE + indicator_and_children.y == skip.triangle_index)) {
                // Calculate intersection point
                hit.distance = intersect0.z * len_factor_inv;
                hit.uv = intersect0.xy;
                hit.instance_index = instance_index;
                hit.triangle_index = triangle_instance_offset / TRIANGLE_SIZE + indicator_and_children.y;
            }

            if (indicator_and_children.z != UINT_MAX) {
                // Test if ray even intersects
                let intersect1: vec3<f32> = rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, hit.distance * len_factor, true);
                if (intersect1.z != 0.0 && !(instance_index == skip.instance_index
                    && triangle_instance_offset / TRIANGLE_SIZE + indicator_and_children.z == skip.triangle_index)) {
                    // Calculate intersection point
                    hit.distance = intersect1.z * len_factor_inv;
                    hit.uv = intersect1.xy;
                    hit.instance_index = instance_index;
                    hit.triangle_index = triangle_instance_offset / TRIANGLE_SIZE + indicator_and_children.z;
                }
            }

        } else {
            let dist0: f32 = rayBoundingVolume(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), t_ray, hit.distance * len_factor);
            var dist1: f32 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoundingVolume(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, t_ray, hit.distance * len_factor);
            }

            let near_child = select(indicator_and_children.z, indicator_and_children.y, dist0 < dist1);
            let far_child = select(indicator_and_children.y, indicator_and_children.z, dist0 < dist1);

            // If node is an AABB, push children to stack, furthest first
            if (max(dist0, dist1) != POW32) {
                stack[stack_index] = far_child;
                // distance_stack[stack_index] = max(dist0, dist1);
                stack_index += 1u;
            }
            if (min(dist0, dist1) != POW32) {
                stack[stack_index] = near_child;
                // distance_stack[stack_index] = min(dist0, dist1);
                stack_index += 1u;
            }
        }
    }
    // Return hit object
    return hit;
}

// Simplified rayTracer to only test if ray intersects anything
// skip: the triangle a straight pass leaves by, which its continuing ray ignores; instance UINT_MAX for none
fn traverseInstanceBVH(ray: Ray, consider_point_lights: bool, max_len: f32, skip: Hit) -> Hit {
    // Hit object
    // Maximal distance a triangle can be away from the ray origin is max_len at initialisation
    var hit: Hit = Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, max_len);
    // Stack for BVH traversal
    var stack = array<u32, 16>();
    var stack_index: u32 = 1u;

    while (stack_index > 0u && stack_index < 16u) {
        stack_index -= 1u;
        var node_index: u32 = stack[stack_index];
        let bvh_offset: u32 = node_index * BVH_INSTANCE_SIZE;
        let vertex_offset: u32 = node_index * INSTANCE_BOUNDING_VERTICES_SIZE;

        // let indicator_and_children: vec3<u32> = instance_bvh[bvh_offset];
        let indicator = instance_bvh[bvh_offset];
        let child0 = instance_bvh[bvh_offset + 1u];
        let child1 = instance_bvh[bvh_offset + 2u];

        let bv0 = instance_bounding_vertices[vertex_offset];
        let bv1 = instance_bounding_vertices[vertex_offset + 1u];
        let bv2 = instance_bounding_vertices[vertex_offset + 2u];

        var dist0: f32 = POW32;
        var dist1: f32 = POW32;
        if (child0 == UINT_MAX_M1 && consider_point_lights) {
            // Child 0 is a point light
            let light_dist: f32 = raySphere(bv0.xyz, bv0.w, ray, hit.distance);
            if (light_dist != POW32) {
                hit = Hit(vec2<f32>(0.0f, 0.0f), u32(bv1.y), UINT_MAX, 1u, light_dist);
            }
        } else if (child0 != UINT_MAX_M1) {
            // Child 0 is an instance
            dist0 = rayInstanceBox(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), ray, hit.distance);
        }

        if (child1 == UINT_MAX_M1 && consider_point_lights) {
            // Child 1 is a point light
            let light_dist: f32 = raySphere(vec3<f32>(bv1.zw, bv2.x), bv2.y, ray, hit.distance);
            if (light_dist != POW32) {
                hit = Hit(vec2<f32>(0.0f, 0.0f), u32(bv2.w), UINT_MAX, 1u, light_dist);
            }
        } else if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            // Child 1 is an instance
            dist1 = rayInstanceBox(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, ray, hit.distance);
        }

        let dist_near = min(dist0, dist1);
        let dist_far = max(dist0, dist1);
        let near_child = select(child1, child0, dist0 < dist1);
        let far_child = select(child0, child1, dist0 < dist1);

        if (indicator == 0u) {
            // If node is an instance, test for intersection, closest first
            if (dist_near != POW32) {
                let new_hit: Hit = traverseTriangleBVH(near_child, ray, hit.distance, skip);
                if (new_hit.distance < hit.distance) {
                    hit = new_hit;
                }
            }
            if (dist_far != POW32 && dist_far < hit.distance) {
                let new_hit: Hit = traverseTriangleBVH(far_child, ray, hit.distance, skip);
                if (new_hit.distance < hit.distance) {
                    hit = new_hit;
                }
            }
        } else {
            // If node is an AABB, push children to stack, furthest first
            if (dist_far != POW32) {
                stack[stack_index] = far_child;
                // distance_stack[stack_index] = dist_far;
                stack_index += 1u;
            }
            if (dist_near != POW32) {
                stack[stack_index] = near_child;
                // distance_stack[stack_index] = dist_near;
                stack_index += 1u;
            }
        }
    }
    // Return hit object
    return hit;
}

// Light let through along a shadow ray of length l: occluders of IOR 1 pass it straight through, layer by layer from the
// nearest, by FlexKernels' occluderTransmittance, as flex-cuda-pt's light sampling; any other occluder blocks it. Each
// layer lies beyond BIAS from the last, so the layers end with the length left. Closed glass absorbs the way through it,
// first the one the ray starts in, by its extinction
fn shadowTransmittance(ray: Ray, l: f32, extinction: vec3<f32>) -> vec3<f32> {
    if (!shadowTraverseInstanceBVH(ray, l, true)) {
        return select(vec3<f32>(1.0f), exp(- extinction * l), ABSORPTION);
    }
    var medium: vec3<f32> = extinction;
    var transmitted: vec3<f32> = vec3<f32>(f32(STRAIGHT_THROUGH));
    var start: vec3<f32> = ray.origin;
    var left: f32 = l;
    while (any(transmitted > vec3<f32>(0.0f))) {
        let hit: Hit = traverseInstanceBVH(Ray(start, ray.unit_direction), false, left,
            Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, 0.0f));
        if (hit.instance_index == UINT_MAX) {
            return transmitted * select(vec3<f32>(1.0f), exp(- medium * left), ABSORPTION);
        }
        let surface: Surface = surfaceAt(hit, start, 0u);
        if (ABSORPTION) {
            // Closed glass lies behind its layer where the ray enters it, before it where the ray leaves; an open pane is thin
            let own: vec3<f32> = - log(max(surface.material.absorption, vec3<f32>(BIAS)));
            let enters: bool = dot(ray.unit_direction, surface.geometry_n) < 0.0f;
            transmitted *= exp(- select(medium, own, surface.encloses && !enters) * hit.distance);
            medium = select(medium, select(vec3<f32>(0.0f), own, enters), surface.encloses);
        }
        transmitted *= occluderTransmittance(ray.unit_direction, surface.smooth_n, surface.material, 1.0f);
        start += ray.unit_direction * hit.distance;
        left -= hit.distance;
    }
    return transmitted;
}

fn access_light_tree(index: u32) -> vec4<u32> {
    return textureLoad(light_tree, vec2<u32>(index & 0x7FFu, (index >> 11u) & 0x7FFu), index >> 22u, 0);
}

// Bounds of node n of the light BVH
fn lightBounds(n: u32) -> LightBounds {
    let t0: vec4<u32> = access_light_tree(1u + 4u * n);
    let t1: vec4<u32> = access_light_tree(2u + 4u * n);
    let t2: vec4<u32> = access_light_tree(3u + 4u * n);
    return LightBounds(bitcast<vec3<f32>>(t0.xyz), bitcast<vec3<f32>>(t1.xyz), bitcast<vec3<f32>>(t2.xyz), bitcast<f32>(t0.w), bitcast<f32>(t1.w));
}

// World space vertices of the triangle of instance_index at triangle_index of the prototype triangles
fn worldTriangle(instance_index: u32, triangle_index: u32) -> mat3x3<f32> {
    let t0 = access_triangle(triangle_index * TRIANGLE_SIZE);
    let t1 = access_triangle(triangle_index * TRIANGLE_SIZE + 1u);
    let t2 = access_triangle(triangle_index * TRIANGLE_SIZE + 2u);
    let transform: Transform = instance_transform[instance_index * 2u];
    return transform.rotation * mat3x3<f32>(t0.xyz, vec3<f32>(t0.w, t1.xy), vec3<f32>(t1.zw, t2.x)) + mat3x3<f32>(transform.shift, transform.shift, transform.shift);
}

// Trail slot of a triangle hit or of a point light hit
fn lightSlot(hit: Hit) -> u32 {
    if (hit.is_point_light == 1u) {
        return access_light_tree(0u).z + hit.instance_index;
    }
    return instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 8u] + hit.triangle_index - instance_uint[hit.instance_index * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE;
}

fn calculatePointLightContrib(point_light_index: u32) -> vec3<f32> {
    let point_light: Light = lights[point_light_index];
    return pointLightRadiance(point_light.color, point_light.intensity, point_light.variance);
}

struct Surface {
    smooth_n: vec3<f32>,
    geometry_n: vec3<f32>,
    geometry_offset: f32,
    material: Material,
    skip: bool,
    random_state: u32,
    // Whether it is of closed coloured glass, which absorbs what crosses it
    encloses: bool
}

// Blender's default tangent at the point p of the instance's prototype: radial about z through the middle of the
// prototype's bounds, of its generated point, its corners those of its BVH's root, two triangles or two boxes
fn radialTangent(instance_index: u32, p: vec3<f32>) -> vec3<f32> {
    let instance_uint_offset: u32 = instance_index * INSTANCE_UINT_SIZE;
    let root: vec3<u32> = access_triangle_bvh(instance_uint[instance_uint_offset + 1u]).xyz;
    let vertex_offset: u32 = instance_uint[instance_uint_offset + 2u];
    let bv0 = access_triangle_bounding_vertices(vertex_offset);
    let bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
    let bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);
    let bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
    let bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
    // A box's two corners or a triangle's first two vertices, its third, then the second box or triangle
    var low: vec3<f32> = min(bv0.xyz, vec3<f32>(bv0.w, bv1.xy));
    var high: vec3<f32> = max(bv0.xyz, vec3<f32>(bv0.w, bv1.xy));
    if (root.x == 0u) {
        low = min(low, vec3<f32>(bv1.zw, bv2.x));
        high = max(high, vec3<f32>(bv1.zw, bv2.x));
    }
    if (root.z != UINT_MAX && root.x == 0u) {
        low = min(low, min(bv2.yzw, min(bv3.xyz, vec3<f32>(bv3.w, bv4.xy))));
        high = max(high, max(bv2.yzw, max(bv3.xyz, vec3<f32>(bv3.w, bv4.xy))));
    } else if (root.z != UINT_MAX) {
        low = min(low, vec3<f32>(bv1.zw, bv2.x));
        high = max(high, bv2.yzw);
    }
    // A flat side's generated coordinate is its middle, as Blender's
    let g: vec3<f32> = select(vec3<f32>(0.5f), (p - low) / (high - low), high > low);
    return vec3<f32>(0.5f - g.y, g.x - 0.5f, 0.0f);
}

// Fetch geometry and textured material of a triangle hit, transparent texels are skipped stochastically
fn surfaceAt(hit: Hit, origin: vec3<f32>, init_random_state: u32) -> Surface {
    // A point light's sphere at origin, as FlexKernels' light samples shade it: its radiance, facing out
    if (hit.is_point_light == 1u) {
        var lamp: Surface;
        lamp.material.emissive = calculatePointLightContrib(hit.instance_index);
        lamp.smooth_n = normalize(origin - lights[hit.instance_index].position);
        lamp.random_state = init_random_state;
        return lamp;
    }
    var random_state: u32 = init_random_state;
    var skip_hit: bool = false;
    let triangle_offset: u32 = hit.triangle_index * TRIANGLE_SIZE;
    // Fetch triangle coordinates from scene graph texture
    let t0 = access_triangle(triangle_offset);
    let t1 = access_triangle(triangle_offset + 1u);
    let t2 = access_triangle(triangle_offset + 2u);
    let t3 = access_triangle(triangle_offset + 3u);
    let t4 = access_triangle(triangle_offset + 4u);
    let t5 = access_triangle(triangle_offset + 5u);
    // Fetch triangle coordinates from scene graph texture
    let transform: Transform = instance_transform[hit.instance_index * 2u];
    // Assemble and transform triangle
    let t: mat3x3<f32> = transform.rotation * mat3x3<f32>(t0.xyz, vec3<f32>(t0.w, t1.xy), vec3<f32>(t1.zw, t2.x));
    // Assemble and transform normals, by the inverse transpose, which keeps them normal under a scale that is not uniform
    let normals: mat3x3<f32> = transpose(instance_transform[hit.instance_index * 2u + 1u].rotation) * mat3x3<f32>(t2.yzw, t3.xyz, vec3<f32>(t3.w, t4.xy));
    let offset_ray_target: vec3<f32> = origin - transform.shift;
    // Compute edge vectors
    let edge1: vec3<f32> = t[1] - t[0];
    let edge2: vec3<f32> = t[2] - t[0];

    // Outward by the winding, which a transform that mirrors turns round
    let geometry_n: vec3<f32> = normalize(cross(edge1, edge2)) * select(1.0f, -1.0f, determinant(transform.rotation) < 0.0f);
    // Calculate barycentric coordinates
    let geometry_uvw: vec3<f32> = vec3<f32>(1.0f - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y);
    // Interpolate smooth normal
    var smooth_n: vec3<f32> = normalize(normals * geometry_uvw);
    let geometry_offset: f32 = geometryOffset(t[0], t[1], t[2], normals[0], normals[1], normals[2], geometry_n, geometry_uvw, offset_ray_target);
    // Interpolate final barycentric texture coordinates between UV's of the respective vertices
    let barycentric: vec2<f32> = fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * geometry_uvw);
    // Sample material
    var material: Material = instance_material[hit.instance_index];
    // Closed glass encloses what absorbs, the tangent's y telling a closed mesh until the tangent is written
    let encloses: bool = ABSORPTION && material.tangent.y > 0.0f && material.transmission > 0.0f;
    material.translucent = select(vec3<f32>(0.0f), material.translucent, TRANSLUCENT);
    material.sheen = select(vec3<f32>(0.0f), material.sheen, SHEEN);
    material.anisotropy = select(0.0f, material.anisotropy, ANISOTROPY);
    // Anisotropic materials' tangent, Blender's default in its object, transformed into the world as a normal, or the UV
    // map's, the triangle's made normal to the smooth normal
    if (material.anisotropy != 0.0f && material.tangent_source != 0.0f) {
        material.tangent = normalMapTBN(t[0], t[1], t[2], t4.zw, t5.xy, t5.zw, smooth_n)[0];
    } else if (material.anisotropy != 0.0f) {
        material.tangent = transpose(instance_transform[hit.instance_index * 2u + 1u].rotation) * radialTangent(
            hit.instance_index, mat3x3<f32>(t0.xyz, vec3<f32>(t0.w, t1.xy), vec3<f32>(t1.zw, t2.x)) * geometry_uvw);
    }
    let hit_instance_location: u32 = hit.instance_index * INSTANCE_UINT_SIZE;
    // Read material textures
    let albedo_texture_id: u32 = instance_uint[hit_instance_location + 3u];
    if (albedo_texture_id != UINT_MAX) {
        let albedo_data: vec4<f32> = textureSample(albedo_texture_id, barycentric) * INV_255;
        material.albedo = albedo_data.xyz;
        // Enable transparent textures
        // Yeild random value between 0 and 1 and update state
        let transparancy_random_value: Random = pcg(random_state);
        random_state = transparancy_random_value.state;
        if (1.0f - albedo_data.w > transparancy_random_value.value) {
            skip_hit = true;
        }
    }

    if (!skip_hit) {
        let normal_texture_id: u32 = instance_uint[hit_instance_location + 4u];
        if (normal_texture_id != UINT_MAX) {
            let uv0: vec2<f32> = t4.zw;
            let uv1: vec2<f32> = t5.xy;
            let uv2: vec2<f32> = t5.zw;
            let tbn: mat3x3<f32> = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
            var normal_data: vec3<f32> = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0f - 1.0f);
            normal_data.y = -normal_data.y;
            smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
        }

        let emissive_texture_id: u32 = instance_uint[hit_instance_location + 5u];
        if (emissive_texture_id != UINT_MAX) {
            material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
        }

        let roughness_texture_id: u32 = instance_uint[hit_instance_location + 6u];
        if (roughness_texture_id != UINT_MAX) {
            material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
        }

        let metallic_texture_id: u32 = instance_uint[hit_instance_location + 7u];
        if (metallic_texture_id != UINT_MAX) {
            material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
        }
    }
    // Rays leave a translucent or rough transmitting surface from the hit, lifted by its rounding alone, not by the geometry offset
    let passes: bool = passesLight(select(0.0f, material.transmission, material.roughness > 0.0f),
        material.translucent);
    // Rays leave on the face's side: against the smooth normal where it, by the mesh or a normal map, points to the face's back
    return Surface(smooth_n, geometry_n, max(select(geometry_offset, 0.0f, passes), roundingLift(origin, hit.distance)) * sign(dot(smooth_n, geometry_n)), material, skip_hit, random_state, encloses);
}

fn env_map_sample(dir: vec3<f32>) -> vec3<f32> {
    let len:f32 = sqrt (dir.x * dir.x + dir.z * dir.z);
    var s:f32 = acos( dir.x / len);
    if (dir.z < 0) {
        s = 2.0 * PI - s;
    }

    s = s / (2.0 * PI);
    var tex_coord: vec2<f32> = vec2(s , ((asin(dir.y) * -2.0 / PI ) + 1.0) * 0.5);
    // return vec3<f32>(0.5f, 0.5f, 0.5f);
    let texel: vec4<f32> = textureSampleLevel(environment_map, environment_map_sampler, tex_coord, 0.0f);
    // The last channel holds the map's scale
    return texel.xyz * texel.w * 255.0f;
}

@compute
@workgroup_size(8, 8)
fn compute(
    @builtin(workgroup_id) workgroup_id : vec3<u32>,
    @builtin(local_invocation_id) local_invocation_id : vec3<u32>,
    @builtin(global_invocation_id) global_invocation_id : vec3<u32>,
    @builtin(local_invocation_index) local_invocation_index: u32,
    @builtin(num_workgroups) num_workgroups: vec3<u32>
) {
    // Get texel position of screen
    let screen_pos: vec2<u32> = global_invocation_id.xy;
    let buffer_index: u32 = global_invocation_id.x + uniforms_uint.render_size.x * global_invocation_id.y;
    // Get based clip space coordinates (with 0.0 at upper left corner)
    // Load attributes from fragment shader out ofad(texture_triangle_id, screen_pos).x;
    // Subtract 1 to have 0 as invalid index
    let instance_index: u32 = texture_offset[buffer_index * 2u] - 1u;
    let triangle_index: u32 = texture_offset[buffer_index * 2u + 1u] - 1u;

    let screen_space: vec2<f32> = vec2<f32>(global_invocation_id.xy) / vec2<f32>(uniforms_uint.render_size.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
    let view_direction: vec3<f32> = normalize(uniforms_float.inv_view_matrix * vec3<f32>(screen_space, 1.0f));

    if (instance_index == UINT_MAX && triangle_index == UINT_MAX) {
        var env_color: vec3<f32> = vec3<f32>(0.0f);
        if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {
            env_color = env_map_sample(view_direction);
        } else {
            // If no environment map is present, use ambient color
            env_color = uniforms_float.ambient;
        }
        // If there is no triangle render ambient color
        textureStore(compute_out, screen_pos, 0, vec4<f32>(env_color, 1.0f));
        // And overwrite position with 0 0 0 0
        if (uniforms_uint.is_temporal == 1u) {
            // Store position in target
            textureStore(compute_out, screen_pos, 1, vec4<f32>(0.0f));
        }
        return;
    }

    let absolute_position: vec3<f32> = textureLoad(texture_absolute_position, screen_pos, 0).xyz;
    var dom: Domain;
    hitDomain(vec2<i32>(screen_pos), instance_index, triangle_index, &dom);
    // Paths seeded as restir_initial seeds them, their contributions summed
    let pixel_seed: u32 = stream(hash(uniforms_uint.frame), buffer_index);
    var sel: Selection;
    // FlexKernels' STREAM_SELECT, the stream restir_initial draws its selection from
    sel.random_state = stream(pixel_seed, 193u);
    for (var i: u32 = 0u; i < uniforms_uint.samples; i++) {
        var r: Reservoir;
        r.seed = stream(pixel_seed, i);
        // The wavelength stratified over the pixel's samples, as restir_initial marks it: bit 24 on, bits 25 - 31
        // FlexKernels' stratum of sample n = frame * samples + i
        let stratum: u32 = wavelengthStratum(buffer_index, uniforms_uint.frame * uniforms_uint.samples + i);
        r.path = insertBits(insertBits(0u, 1u, 24u, 1u), stratum, 25u, 7u);
        walk_hook(dom, r, false, 1.0f / f32(uniforms_uint.samples), &sel);
    }
    // The walk leaves out the primary hit's emission
    let primary: Surface = surfaceAt(dom.hit, dom.x1, sel.random_state);
    var final_color: vec3<f32> = sel.color + select(primary.material.emissive * max(sign(dot(normalize(dom.x0 - dom.x1), primary.smooth_n)), 0.0f), vec3<f32>(0.0f), primary.skip);

    // A colour that is infinite or no number would stay in the pixel's average for good: black in its place, for this frame
    // alone. Asked by its size, as compilers take neither to occur and drop a question for them, even one on the bits
    final_color = select(vec3<f32>(0.0f), final_color, all(abs(final_color) < vec3<f32>(1e37f)));
    // Write to additional textures for temporal pass
    if (uniforms_uint.is_temporal == 1u) {
        // Render to compute target
        textureStore(compute_out, screen_pos, 0, vec4<f32>(final_color, 1.0f));
        textureStore(compute_out, screen_pos, 1, vec4<f32>(absolute_position, f32(instance_index)));
    } else {
        // Render to compute target
        textureStore(compute_out, screen_pos, 0, vec4<f32>(final_color, 1.0f));
    }
}

// FlexKernels' light of a primary miss: the environment along the view ray, or the ambient colour
fn missed(p: vec2<i32>, dom: Domain, scale: f32) -> vec3<f32> {
    if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {
        return scale * env_map_sample(normalize(dom.x1 - dom.x0));
    }
    // If no environment map is present, use ambient color
    return scale * uniforms_float.ambient;
}

// FlexKernels' colour of a pass (w 1 initial, 0 ReSTIR's spatial, which adds the primary emission), the temporal layer
// too; under ReSTIR the initial pass writes only primary misses (their sky), the spatial pass only hits, with the light
// the initial pass kept for them
fn addColor(p: vec2<i32>, color: vec4<f32>) {
    var dom: Domain;
    _ = currentDomain(p, &dom);
    if (RESTIR_USED && (color.w == 1.0f) != (dom.hit.instance_index == UINT_MAX)) {
        kept_light = color.xyz;
        return;
    }
    let buffer_index: u32 = u32(p.x) + uniforms_uint.render_size.x * u32(p.y);
    let primary: Surface = surfaceAt(dom.hit, dom.x1, stream(stream(hash(uniforms_uint.frame), buffer_index), 193u));
    var final_color: vec3<f32> = color.xyz + kept_light + select(primary.material.emissive * max(sign(dot(normalize(dom.x0 - dom.x1),
        primary.smooth_n)), 0.0f), vec3<f32>(0.0f), primary.skip || color.w == 1.0f);
    // A colour that is infinite or no number would stay in the pixel's average for good: black in its place, for this frame
    // alone. Asked by its size, as compilers take neither to occur and drop a question for them, even one on the bits
    final_color = select(vec3<f32>(0.0f), final_color, all(abs(final_color) < vec3<f32>(1e37f)));
    textureStore(compute_out, p, 0, vec4<f32>(final_color, 1.0f));
    // Write to additional textures for temporal pass
    if (uniforms_uint.is_temporal == 1u) {
        let miss: bool = dom.hit.instance_index == UINT_MAX;
        textureStore(compute_out, p, 1, select(vec4<f32>(dom.x1, f32(dom.hit.instance_index)), vec4<f32>(0.0f), miss));
    }
}

// ReSTIR PT Enhanced (Lin, Kettunen and Wyman 2026)

// Layers 0 - 5 previous frame reservoirs, 6 - 10 temporal reservoirs, 11 - 15 initial reservoirs or paired shifts, 16 duplication map
@group(0) @binding(6) var reservoir_prev: texture_2d_array<u32>;
@group(0) @binding(7) var reservoir_temp: texture_2d_array<u32>;
@group(0) @binding(8) var reservoir_temp_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(9) var reservoir_prev_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(15) var reservoir_initial: texture_2d_array<u32>;
@group(0) @binding(16) var reservoir_initial_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(10) var shift_data: texture_2d_array<u32>;
@group(0) @binding(11) var shift_data_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(12) var duplication: texture_2d_array<u32>;
@group(0) @binding(13) var duplication_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(14) var pairing: texture_2d_array<i32>;
@group(0) @binding(18) var<storage, read_write> shift_queue: ShiftQueue;
// The queue again, read only while it also holds the indirect dispatch size
@group(0) @binding(19) var<storage, read> queued_shifts: array<u32>;
// Layers 17 - 18 shifts of temporal reuse
@group(0) @binding(17) var temporal_shifts_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(20) var temporal_shifts: texture_2d_array<u32>;
// Layer 19, with dispersion alone: the light of a hit's initial samples that no reservoir holds, which may be negative
@group(0) @binding(22) var kept_light_out: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(23) var kept_light_in: texture_2d_array<u32>;
var<private> kept_light: vec3<f32>;

// Stream compaction of the temporal and paired spatial shifts (Sec. 6.2.2), sorted into bins of equal reconnection type and replay depth
const SHIFT_BINS: u32 = 40u;

struct ShiftQueue {
    // Workgroups of restir_shift, jobs per bin, jobs written per bin and the jobs of all bins back to back
    dispatch: array<u32, 3>,
    counts: array<atomic<u32>, SHIFT_BINS>,
    cursors: array<atomic<u32>, SHIFT_BINS>,
    jobs: array<u32>,
}

fn loadReservoir(source: texture_2d_array<u32>, p: vec2<i32>) -> Reservoir {
    let l0: vec4<u32> = textureLoad(source, p, 0, 0);
    let l1: vec4<u32> = textureLoad(source, p, 1, 0);
    let l3: vec4<u32> = textureLoad(source, p, 3, 0);
    let l4: vec4<u32> = textureLoad(source, p, 4, 0);
    return Reservoir(l0.x, l0.y, bitcast<f32>(l0.z), bitcast<f32>(l0.w), bitcast<vec3<f32>>(l1.xyz), bitcast<f32>(l1.w),
        textureLoad(source, p, 2, 0), bitcast<vec3<f32>>(l3.xyz),
        vec3<f32>(bitcast<f32>(l3.w), bitcast<vec2<f32>>(l4.xy)),
        select((l4.z >> 27u) << 24u, 0u, l4.z == UINT_MAX));
}

fn reservoirLayers(r: Reservoir, x1: Hit) -> array<vec4<u32>, 5> {
    return array<vec4<u32>, 5>(
        vec4<u32>(r.seed, r.path, bitcast<u32>(r.w), bitcast<u32>(r.c)),
        vec4<u32>(bitcast<vec3<u32>>(r.f), bitcast<u32>(r.jac)),
        r.rc,
        vec4<u32>(bitcast<vec3<u32>>(r.dir), bitcast<u32>(r.radiance.x)),
        vec4<u32>(bitcast<vec2<u32>>(r.radiance.yz),
            select(x1.instance_index | (extractBits(r.bounces, 24u, 5u) << 27u), UINT_MAX, x1.instance_index == UINT_MAX),
            x1.triangle_index));
}

// FlexKernels' stores, one per texture, as Firefox lets none be written that is a function's argument
fn storeReservoirInitial(p: vec2<i32>, r: Reservoir, x1: Hit) {
    let layers: array<vec4<u32>, 5> = reservoirLayers(r, x1);
    textureStore(reservoir_initial_out, p, 0, layers[0]);
    textureStore(reservoir_initial_out, p, 1, layers[1]);
    textureStore(reservoir_initial_out, p, 2, layers[2]);
    textureStore(reservoir_initial_out, p, 3, layers[3]);
    textureStore(reservoir_initial_out, p, 4, layers[4]);
}

fn storeReservoirTemporal(p: vec2<i32>, r: Reservoir, x1: Hit) {
    let layers: array<vec4<u32>, 5> = reservoirLayers(r, x1);
    textureStore(reservoir_temp_out, p, 0, layers[0]);
    textureStore(reservoir_temp_out, p, 1, layers[1]);
    textureStore(reservoir_temp_out, p, 2, layers[2]);
    textureStore(reservoir_temp_out, p, 3, layers[3]);
    textureStore(reservoir_temp_out, p, 4, layers[4]);
}

fn storeReservoirPrevious(p: vec2<i32>, r: Reservoir, x1: Hit) {
    let layers: array<vec4<u32>, 5> = reservoirLayers(r, x1);
    textureStore(reservoir_prev_out, p, 0, layers[0]);
    textureStore(reservoir_prev_out, p, 1, layers[1]);
    textureStore(reservoir_prev_out, p, 2, layers[2]);
    textureStore(reservoir_prev_out, p, 3, layers[3]);
    textureStore(reservoir_prev_out, p, 4, layers[4]);
}

// Layer 4's z: instance, bits 27-31 the transparent bounces
fn storedInstance(z: u32) -> u32 {
    return select(z & 0x7FFFFFFu, z, z == UINT_MAX);
}

fn hitPosition(hit: Hit) -> vec3<f32> {
    let triangle_offset: u32 = hit.triangle_index * TRIANGLE_SIZE;
    let t0 = access_triangle(triangle_offset);
    let t1 = access_triangle(triangle_offset + 1u);
    let t2 = access_triangle(triangle_offset + 2u);
    let transform: Transform = instance_transform[hit.instance_index * 2u];
    let t: mat3x3<f32> = mat3x3<f32>(t0.xyz, vec3<f32>(t0.w, t1.xy), vec3<f32>(t1.zw, t2.x));
    return transform.rotation * (t * vec3<f32>(1.0f - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y)) + transform.shift;
}

// Camera and primary hit of a pixel in the current frame, false for background pixels
fn currentDomain(p: vec2<i32>, dom: ptr<function, Domain>) -> bool {
    if (any(p < vec2<i32>(0)) || any(p >= vec2<i32>(uniforms_uint.render_size))) {
        return false;
    }
    let buffer_index: u32 = u32(p.x) + uniforms_uint.render_size.x * u32(p.y);
    if (hitDomain(p, texture_offset[buffer_index * 2u] - 1u, texture_offset[buffer_index * 2u + 1u] - 1u, dom)) {
        return true;
    }
    // A raster miss, its instance UINT_MAX: the view ray from the camera, whose light FlexKernels takes from missed
    let screen_space: vec2<f32> = vec2<f32>(p) / vec2<f32>(uniforms_uint.render_size.xy) * vec2<f32>(2.0f, -2.0f)
        + vec2<f32>(-1.0f, 1.0f);
    (*dom).x0 = uniforms_float.camera_position;
    (*dom).x1 = uniforms_float.camera_position
        + normalize(uniforms_float.inv_view_matrix * vec3<f32>(screen_space, 1.0f));
    return true;
}

// Current domain from the primary hit stored with the pixel's initial or temporal reservoir
fn storedDomain(source: texture_2d_array<u32>, p: vec2<i32>, dom: ptr<function, Domain>) -> bool {
    if (any(p < vec2<i32>(0)) || any(p >= vec2<i32>(uniforms_uint.render_size))) {
        return false;
    }
    let hit: vec2<u32> = textureLoad(source, p, 4, 0).zw;
    return hitDomain(p, storedInstance(hit.x), hit.y, dom);
}

// The instance index marks background pixels in stored reservoirs
fn hitDomain(p: vec2<i32>, instance_index: u32, triangle_index: u32, dom: ptr<function, Domain>) -> bool {
    (*dom).hit.instance_index = instance_index;
    if (instance_index == UINT_MAX) {
        return false;
    }
    let x1: vec3<f32> = textureLoad(texture_absolute_position, p, 0).xyz;
    let uv: vec2<f32> = textureLoad(texture_uv, p, 0).xy;
    let distance_x1: f32 = distance(x1, uniforms_float.camera_position);
    (*dom).x0 = uniforms_float.camera_position;
    (*dom).x1 = x1;
    (*dom).hit = Hit(vec2<f32>(uv.y, 1.0f - uv.x - uv.y), instance_index, triangle_index, 0u, distance_x1);
    return true;
}

// Camera and primary hit a pixel had in the previous frame
fn previousDomain(q: vec2<i32>) -> Domain {
    let l4: vec4<u32> = textureLoad(reservoir_prev, q, 4, 0);
    var hit: Hit = Hit(bitcast<vec2<f32>>(textureLoad(reservoir_prev, q, 5, 0).xy), storedInstance(l4.z), l4.w, 0u,
        0.0f);
    let x1: vec3<f32> = hitPosition(hit);
    hit.distance = distance(x1, uniforms_float.prev_camera_position);
    var dom: Domain;
    dom.x0 = uniforms_float.prev_camera_position;
    dom.x1 = x1;
    dom.hit = hit;
    return dom;
}

@compute
@workgroup_size(8, 8)
fn restir_initial(@builtin(global_invocation_id) global_invocation_id: vec3<u32>) {
    restir_initial_hook(global_invocation_id);
    if (DISPERSION) {
        textureStore(kept_light_out, global_invocation_id.xy, 0, vec4<u32>(bitcast<vec3<u32>>(kept_light), 0u));
    }
}

// Temporal reuse with the shifts of the temporal round
@compute
@workgroup_size(8, 8)
fn restir_temporal(@builtin(global_invocation_id) global_invocation_id: vec3<u32>) {
    restir_temporal_hook(global_invocation_id);
}

// The temporal round of the shift queue
@compute
@workgroup_size(8, 8)
fn restir_temporal_count(@builtin(global_invocation_id) global_invocation_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_temporal_count_hook(global_invocation_id, local_invocation_index);
}

@compute
@workgroup_size(8, 8)
fn restir_temporal_prepass(@builtin(global_invocation_id) global_invocation_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_temporal_prepass_hook(global_invocation_id, local_invocation_index);
}

@compute
@workgroup_size(64)
fn restir_temporal_shift(@builtin(workgroup_id) workgroup_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_temporal_shift_hook(workgroup_id, local_invocation_index);
}

// The spatial round of the shift queue, every pixel's sample to its partners of all reuse textures
@compute
@workgroup_size(8, 8)
fn restir_count(@builtin(global_invocation_id) global_invocation_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_count_hook(global_invocation_id, local_invocation_index);
}

@compute
@workgroup_size(8, 8)
fn restir_prepass(@builtin(global_invocation_id) global_invocation_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_prepass_hook(global_invocation_id, local_invocation_index);
}

@compute
@workgroup_size(64)
fn restir_shift(@builtin(workgroup_id) workgroup_id: vec3<u32>, @builtin(local_invocation_index) local_invocation_index: u32) {
    restir_shift_hook(workgroup_id, local_invocation_index);
}

// Paired spatial reuse with pairwise MIS (Sec. 3) and shading with vector-valued weights (Sec. 6.3)
@compute
@workgroup_size(8, 8)
fn restir_spatial(@builtin(global_invocation_id) global_invocation_id: vec3<u32>) {
    if (DISPERSION) {
        kept_light = bitcast<vec3<f32>>(textureLoad(kept_light_in, global_invocation_id.xy, 0, 0).xyz);
    }
    restir_spatial_hook(global_invocation_id);
}

// Fraction of the 17 x 17 neighborhood sharing each pixel's sample (Sec. 5)
@compute
@workgroup_size(8, 8)
fn restir_duplicates(
    @builtin(global_invocation_id) global_invocation_id: vec3<u32>,
    @builtin(local_invocation_id) local_invocation_id: vec3<u32>,
    @builtin(local_invocation_index) local_invocation_index: u32
) {
    restir_duplicates_hook(global_invocation_id, local_invocation_id, local_invocation_index);
}

// Mean emission r + g + b over each triangle of an instance with an emissive texture at stratified points, as
// flex-cuda-pt's __raygen__lights, one instance per row of workgroups
@group(0) @binding(21) var<storage, read_write> triangle_emission: array<f32>;
const LIGHT_SAMPLES: u32 = 256u;

@compute
@workgroup_size(64)
fn triangle_emissions(
    @builtin(global_invocation_id) global_invocation_id: vec3<u32>,
    @builtin(num_workgroups) num_workgroups: vec3<u32>
) {
    let location: u32 = global_invocation_id.y * INSTANCE_UINT_SIZE;
    let first: u32 = instance_uint[location + 8u];
    let end: u32 = select(arrayLength(&triangle_emission), instance_uint[location + INSTANCE_UINT_SIZE + 8u], global_invocation_id.y + 1u < num_workgroups.y);
    let emissive_texture_id: u32 = instance_uint[location + 5u];
    if (emissive_texture_id == UINT_MAX || first + global_invocation_id.x >= end) {
        return;
    }
    let triangle_offset: u32 = instance_uint[location] + global_invocation_id.x * TRIANGLE_SIZE;
    let t4 = access_triangle(triangle_offset + 4u);
    let t5 = access_triangle(triangle_offset + 5u);
    var random_state: u32 = hash(first + global_invocation_id.x);
    var mean: f32 = 0.0f;
    for (var i: u32 = 0u; i < LIGHT_SAMPLES; i++) {
        let random_side: Random = pcg(random_state);
        let random_along: Random = pcg(random_side.state);
        random_state = random_along.state;
        let side: f32 = sqrt((f32(i) + random_side.value) / f32(LIGHT_SAMPLES));
        let geometry_uvw: vec3<f32> = vec3<f32>(1.0f - side, side * (1.0f - random_along.value), side * random_along.value);
        let emission: vec3<f32> = textureSample(emissive_texture_id, fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * geometry_uvw)).xyz * INV_255;
        mean += (emission.x + emission.y + emission.z) / f32(LIGHT_SAMPLES);
    }
    triangle_emission[first + global_invocation_id.x] = mean;
}
