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
// Whether the scene has a coated material: without, the coat compiles out
override COAT: bool = false;
// Whether the scene has a dispersive material: without, dispersion compiles out
override DISPERSION: bool = false;
// Whether the scene has a transmissive material: without, refraction compiles out
override TRANSMISSION: bool = false;
// Whether the scene has a metallic material: without, metal lobes compile out
override METALLIC: bool = false;
// Whether the scene has rough glass or brushed metal: without, light's bounces between their facets compile out
override ROUGH_GLASS: bool = false;
// Whether the scene has a point light that shines: without, their sampling and what rays meet of them compiles out
override LAMPS: bool = true;
// Whether an instance has a normal map: without, light within the relief its bumps stand for compiles out
override RELIEF: bool = false;
// Whether an instance emits light or carries emissive, roughness or metallic textures
override AREA_LIGHTS: bool = false;
override EMISSIVE_TEX: bool = false;
override ROUGHNESS_TEX: bool = false;
override METALLIC_TEX: bool = false;
// Whether a point light may be other than a ball, which none here is
const FLAT_LAMPS: bool = false;
// Whether the scene has closed coloured glass, which absorbs a path's whole way through it: without, that compiles out
override ABSORPTION: bool = false;
// Whether the scene has a transmissive material of IOR 1: without, every occluder blocks shadow rays
override STRAIGHT_THROUGH: bool = false;
#if CLEAR_TEXELS
// Whether the scene has a texture with clear texels: without, no shadow ray reads a texture, and the program has no word of it
override CLEAR_TEXELS: bool = false;
#endif
// Whether the scene has an environment map: without, FlexKernels reads its size as none, and the sampling of the sky compiles out
override SKY: bool = true;
// Whether ReSTIR reuses the initial samples: without, restir_initial writes the image itself
override RESTIR_USED: bool = true;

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
    let inv_dir: vec3<f32> = 1.0f / t_ray.unit_direction;

    let triangle_base: u32 = instance_uint[instance_uint_offset] / TRIANGLE_SIZE;
    let instance_bvh_offset: u32 = instance_uint[instance_uint_offset + 1u];
    let instance_vertex_offset: u32 = instance_uint[instance_uint_offset + 2u];
    let skip_tri: u32 = select(UINT_MAX, skip.triangle_index, instance_index == skip.instance_index);

    // Hit object; t_hit tracks closest hit in object space and converts back once after traversal
    var hit: Hit = Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, max_len);
    var t_hit: f32 = max_len * len_factor;
    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;

    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (stack_index >= 24u) { break; }
        let bvh_offset: u32 = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        let vertex_offset: u32 = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        let indicator_and_children: vec3<u32> = access_triangle_bvh(bvh_offset).xyz;

        let bv0 = access_triangle_bounding_vertices(vertex_offset);
        let bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        let bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);

        if (indicator_and_children.x == 0u) {
            // Run Moeller-Trumbore algorithm for both triangles
            // Test if ray even intersects
            let intersect0: vec3<f32> = rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, t_hit, true);
            let tri0: u32 = triangle_base + indicator_and_children.y;
            if (intersect0.z != 0.0 && tri0 != skip_tri) {
                // Calculate intersection point
                t_hit = intersect0.z;
                hit.uv = intersect0.xy;
                hit.instance_index = instance_index;
                hit.triangle_index = tri0;
            }

            if (indicator_and_children.z != UINT_MAX) {
                let bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
                let bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
                // Test if ray even intersects
                let intersect1: vec3<f32> = rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, t_hit, true);
                let tri1: u32 = triangle_base + indicator_and_children.z;
                if (intersect1.z != 0.0 && tri1 != skip_tri) {
                    // Calculate intersection point
                    t_hit = intersect1.z;
                    hit.uv = intersect1.xy;
                    hit.instance_index = instance_index;
                    hit.triangle_index = tri1;
                }
            }

        } else {
            let dist0: f32 = rayBoxInv(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), t_ray.origin, inv_dir, t_hit);
            var dist1: f32 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, t_hit);
            }

            let near_child = select(indicator_and_children.z, indicator_and_children.y, dist0 < dist1);
            let far_child = select(indicator_and_children.y, indicator_and_children.z, dist0 < dist1);

            // If node is an AABB, push the further child to stack and go on with the nearer one
            if (max(dist0, dist1) != POW32) {
                triangle_stack[stack_index] = far_child;
                // distance_stack[stack_index] = max(dist0, dist1);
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
    if (hit.instance_index != UINT_MAX) {
        hit.distance = t_hit * len_factor_inv;
    }
    // Return hit object
    return hit;
}

// Simplified rayTracer to only test if ray intersects anything
// skip: the triangle a straight pass leaves by, which its continuing ray ignores; instance UINT_MAX for none. Or the lamp the
// ray goes on from, at whose far side it would meet it again
fn traverseInstanceBVH(ray: Ray, consider_point_lights: bool, max_len: f32, skip: Hit) -> Hit {
    // Hit object
    // Maximal distance a triangle can be away from the ray origin is max_len at initialisation
    var hit: Hit = Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, max_len);
    var stack_index: u32 = 0u;
    var node_index: u32 = 0u;
    let passed: u32 = select(UINT_MAX, skip.instance_index, skip.is_point_light == 1u);
    let room: f32 = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0f) * exp2(-21.0f);
    let inv_dir: vec3<f32> = 1.0f / (ray.unit_direction + 1e-20f);

    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (stack_index >= 16u) { break; }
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
        if (child0 == UINT_MAX_M1 && consider_point_lights && LAMPS && u32(bv1.y) != passed) {
            // Child 0 is a point light
            let light_dist: f32 = raySphere(bv0.xyz, bv0.w, ray, hit.distance);
            if (light_dist != POW32) {
                hit = Hit(vec2<f32>(0.0f, 0.0f), u32(bv1.y), UINT_MAX, 1u, light_dist);
            }
        } else if (child0 != UINT_MAX_M1) {
            // Child 0 is an instance
            dist0 = rayBoxInv(bv0.xyz - room, vec3<f32>(bv0.w, bv1.xy) + room, ray.origin, inv_dir, hit.distance);
        }

        if (child1 == UINT_MAX_M1 && consider_point_lights && LAMPS && u32(bv2.w) != passed) {
            // Child 1 is a point light
            let light_dist: f32 = raySphere(vec3<f32>(bv1.zw, bv2.x), bv2.y, ray, hit.distance);
            if (light_dist != POW32) {
                hit = Hit(vec2<f32>(0.0f, 0.0f), u32(bv2.w), UINT_MAX, 1u, light_dist);
            }
        } else if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            // Child 1 is an instance
            dist1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, hit.distance);
        }

        let dist_near = min(dist0, dist1);
        let dist_far = max(dist0, dist1);
        let near_child = select(child1, child0, dist0 < dist1);
        let far_child = select(child0, child1, dist0 < dist1);

        if (indicator == 0u) {
            // If node is an instance, test for intersection, closest first. Both from one place, as two calls take longer
            for (var turn: u32 = 0u; turn < 2u; turn++) {
                if (select(dist_near, dist_far, turn == 1u) == POW32 || (turn == 1u && dist_far >= hit.distance)) { break; }
                let new_hit: Hit = traverseTriangleBVH(select(near_child, far_child, turn == 1u), ray, hit.distance, skip);
                if (new_hit.distance < hit.distance) {
                    hit = new_hit;
                }
            }
        } else {
            // If node is an AABB, push the further child to stack and go on with the nearer one
            if (dist_far != POW32) {
                instance_stack[stack_index] = far_child;
                // distance_stack[stack_index] = dist_far;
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
    // Return hit object
    last_ray_origin = ray.origin;
    last_ray_dir = ray.unit_direction;
    last_hit_id = vec2<u32>(hit.instance_index, hit.triangle_index);
    return hit;
}

// Last traced ray / shadow ray / domain camera, so surfaceAt evaluates directional coat/sheen emissionPass
var<private> last_ray_origin: vec3<f32>;
var<private> last_ray_dir: vec3<f32>;
var<private> last_shadow_dir: vec3<f32>;
var<private> last_hit_id: vec2<u32> = vec2<u32>(UINT_MAX);
var<private> domain_cam_prev: bool = false;

// Attenuation of surface emission through overlying sheen and coat layers toward view direction v
fn emissionPass(v: vec3<f32>, n: vec3<f32>, material: Material) -> vec3<f32> {
    var through: vec3<f32> = vec3<f32>(1.0f);
#if SHEEN
    let sp: SheenProfile = sheenProfile(v, n, material);
    if (sp.on) {
        through *= saturate(vec3<f32>(1.0f) - max(material.sheen, vec3<f32>(0.0f)) * sp.albedo);
    }
#endif
    var coat_refl: f32 = 0.0f;
    var coat_n: vec3<f32> = n;
#if COAT
    if (material.coat > 0.0f) {
        let cf: CoatFrame = coatFrame(material, n);
        if (cf.ior > 0.0f) {
            let mu: f32 = max(dot(cf.normal, v), 0.0f);
            let r: f32 = (cf.ior - 1.0f) / (cf.ior + 1.0f);
            let a: f32 = max(cf.alpha, 1e-4f);
            let m: f32 = min(mu, 1.0f);
            let q: f32 = m / a;
            let mu_e: f32 = sqrt(clamp(m * m + a * a * (1.0f + (0.3297f + 3.79067f * a) * m) / (0.18957f + a * (2.1265f + 1.52453f * a)) - a * m * m * (1.66846f - 0.97955f * m) / (1.0f - 0.5452f * a), 0.0f, 1.0f));
            let c2: f32 = 0.59986f - 0.17709f * a;
            let loss: f32 = (0.10527f + a * (0.23215f + 0.05449f * a) + (0.02944f + a * (0.46638f * a - 0.0554f)) * q) / (1.0f + (a * (0.19257f + 0.15214f * a) - 0.34041f) * q + c2 * c2 * q * q);
            let refl: f32 = fresnel(mu_e, 1.0f - r, 1.0f + r) * clamp(1.0f - loss, 0.0f, 1.0f);
            let cos_t: f32 = sqrt(max(1.0f - (1.0f - m * m) / (cf.ior * cf.ior), 0.0f));
            let pos_tint: vec3<bool> = material.coat_tint > vec3<f32>(0.0f);
            let coat_tint: vec3<f32> = select(vec3<f32>(0.0f), pow(select(vec3<f32>(1.0f), material.coat_tint, pos_tint), vec3<f32>(0.5f / max(cos_t, BIAS))), pos_tint);
            through *= mix(vec3<f32>(1.0f), (1.0f - refl) * coat_tint, material.coat);
            coat_refl = material.coat * refl;
            coat_n = cf.normal;
        }
    }
#endif
#if SHEEN
    if (coat_refl > 0.0f) {
        let s2: SheenProfile = sheenProfile(normalize(reflect(- v, coat_n)), n, material);
        if (s2.on) {
            through /= max(vec3<f32>(1.0f) - vec3<f32>(coat_refl) * saturate(max(material.sheen, vec3<f32>(0.0f)) * s2.albedo), vec3<f32>(BIAS));
        }
    }
#endif
    return through;
}

// Light let through along a shadow ray of length l: occluders of IOR 1 pass it straight through, layer by layer from the
// nearest, by FlexKernels' occluderTransmittance, as flex-cuda-pt's light sampling; any other occluder blocks it. Each
// start is lifted past its layer by more than rounding may leave it before that, else far from the origin the ray meets the same
// layer again, and the layers end with the length left, 64 at most as in WebGL2. Closed glass absorbs the way through it,
// first the one the ray starts in, by its extinction
fn shadowTransmittance(ray: Ray, l: f32, extinction: vec3<f32>) -> vec3<f32> {
    last_shadow_dir = ray.unit_direction;
    last_hit_id = vec2<u32>(UINT_MAX);
    if (!shadowTraverseInstanceBVH(ray, l, true)) {
#if CLEAR_TEXELS
        return let_through * select(vec3<f32>(1.0f), exp(- extinction * l), ABSORPTION);
#else
        return select(vec3<f32>(1.0f), exp(- extinction * l), ABSORPTION);
#endif
    }
    if (!STRAIGHT_THROUGH) {
        return vec3<f32>(0.0f);
    }
    var medium: vec3<f32> = extinction;
    var transmitted: vec3<f32> = vec3<f32>(f32(STRAIGHT_THROUGH));
    var start: vec3<f32> = ray.origin;
    var left: f32 = l;
    for (var layer: u32 = 0u; layer < 64u && any(transmitted > vec3<f32>(0.0f)); layer++) {
        let hit: Hit = traverseInstanceBVH(Ray(start, ray.unit_direction), false, left,
            Hit(vec2<f32>(0.0f, 0.0f), UINT_MAX, UINT_MAX, 0u, 0.0f));
        if (hit.instance_index == UINT_MAX) {
            last_hit_id = vec2<u32>(UINT_MAX);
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
#if CLEAR_TEXELS
        let_through = 1.0f;
        let passes: bool = passesTexel(hit.instance_index, hit.triangle_index - instance_uint[hit.instance_index * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE, hit.uv);
        transmitted *= mix(occluderTransmittance(ray.unit_direction, surface.smooth_n, surface.material, 1.0f), vec3<f32>(1.0f), select(0.0f, let_through, passes));
#else
        transmitted *= occluderTransmittance(ray.unit_direction, surface.smooth_n, surface.material, 1.0f);
#endif
        let way: f32 = hit.distance + roundingLift(start + ray.unit_direction * hit.distance, hit.distance) / max(abs(dot(ray.unit_direction, surface.geometry_n)), 0.05f);
        start += ray.unit_direction * way;
        left = max(left - way, 0.0f);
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
    if (LAMPS && hit.is_point_light == 1u) {
        var lamp: Surface;
        lamp.material.emissive = calculatePointLightContrib(hit.instance_index);
        lamp.smooth_n = normalize(origin - lights[hit.instance_index].position);
        lamp.random_state = init_random_state;
        return lamp;
    }
    let from_trace: bool = hit.instance_index == last_hit_id.x && hit.triangle_index == last_hit_id.y;
    last_hit_id = vec2<u32>(UINT_MAX);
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
    // Load only the material fields active in this scene so disabled lobes never fetch or occupy registers
    var material: Material;
    let mi: u32 = hit.instance_index;
    material.albedo = instance_material[mi].albedo;
    if (AREA_LIGHTS) { material.emissive = instance_material[mi].emissive; }
    material.roughness = instance_material[mi].roughness;
    if (METALLIC) { material.metallic = instance_material[mi].metallic; }
    if (TRANSMISSION) { material.transmission = instance_material[mi].transmission; material.absorption = instance_material[mi].absorption; }
    material.ior = instance_material[mi].ior;
    material.specular_tint = instance_material[mi].specular_tint;
    material.specular_level = instance_material[mi].specular_level;
    if (TRANSLUCENT) { material.translucent = instance_material[mi].translucent; }
    if (SHEEN) { material.sheen = instance_material[mi].sheen; material.sheen_roughness = instance_material[mi].sheen_roughness; material.velvet = instance_material[mi].velvet; }
    if (ANISOTROPY) { material.anisotropy = instance_material[mi].anisotropy; material.anisotropic_rotation = instance_material[mi].anisotropic_rotation; material.tangent = instance_material[mi].tangent; }
    if (DISPERSION) { material.dispersion = instance_material[mi].dispersion; }
    if (COAT) { material.coat = instance_material[mi].coat; material.coat_roughness = instance_material[mi].coat_roughness; material.coat_ior = instance_material[mi].coat_ior; material.coat_tint = instance_material[mi].coat_tint; material.coat_normal = instance_material[mi].coat_normal; }
    // Closed glass encloses what absorbs, the tangent's y telling a closed mesh until the tangent is written
    let encloses: bool = ABSORPTION && instance_material[mi].tangent.y > 0.0f && material.transmission > 0.0f;
    // Anisotropic materials' tangent, Blender's default in its object, transformed into the world as a normal, or the UV
    // map's, the triangle's made normal to the smooth normal
    if (ANISOTROPY && material.anisotropy != 0.0f && material.tangent.x != 0.0f) {
        material.tangent = normalMapTBN(t[0], t[1], t[2], t4.zw, t5.xy, t5.zw, smooth_n)[0];
    } else if (ANISOTROPY && material.anisotropy != 0.0f) {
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

    // The mesh's smooth normal on geometry_n's side, where a normal map paints another, 0 else
    var relief_n: vec3<f32> = vec3<f32>(0.0f);
    if (!skip_hit) {
        if (RELIEF) {
            let normal_texture_id: u32 = instance_uint[hit_instance_location + 4u];
            if (normal_texture_id != UINT_MAX) {
                let uv0: vec2<f32> = t4.zw;
                let uv1: vec2<f32> = t5.xy;
                let uv2: vec2<f32> = t5.zw;
                let tbn: mat3x3<f32> = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
                let normal_data: vec3<f32> = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0f - 1.0f);
                relief_n = smooth_n * sign(dot(smooth_n, geometry_n));
                smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
            }
        }

        if (EMISSIVE_TEX) {
            let emissive_texture_id: u32 = instance_uint[hit_instance_location + 5u];
            if (emissive_texture_id != UINT_MAX) {
                material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
            }
        }
        if (AREA_LIGHTS && (COAT || SHEEN) && any(material.emissive > vec3<f32>(0.0f))) {
            var view_dir: vec3<f32>;
            if (hit.distance == 0.0f) {
                view_dir = - last_shadow_dir;
            } else if (from_trace) {
                let to_origin: vec3<f32> = last_ray_origin - origin;
                view_dir = select(- last_ray_dir, normalize(to_origin), dot(to_origin, to_origin) > BIAS * BIAS);
            } else {
                let cam: vec3<f32> = select(uniforms_float.camera_position, uniforms_float.prev_camera_position, RESTIR_USED && domain_cam_prev);
                view_dir = normalize(cam - origin);
            }
            material.emissive *= emissionPass(view_dir, smooth_n, material);
        }

        if (ROUGHNESS_TEX) {
            let roughness_texture_id: u32 = instance_uint[hit_instance_location + 6u];
            if (roughness_texture_id != UINT_MAX) {
                material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
            }
        }

        if (METALLIC_TEX) {
            let metallic_texture_id: u32 = instance_uint[hit_instance_location + 7u];
            if (metallic_texture_id != UINT_MAX) {
                material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
            }
        }
    }
    // Rays leave a translucent or transmitting surface from the hit, lifted by its rounding alone, not by the geometry offset
    let passes: bool = (TRANSMISSION || TRANSLUCENT) && passesLight(material.transmission, material.translucent);
    // Rays leave on the face's side: against the smooth normal where it, by the mesh or a normal map, points to the face's back
    return Surface(smooth_n, geometry_n, max(select(geometry_offset, 0.0f, passes), roundingLift(origin, hit.distance)) * sign(dot(smooth_n, geometry_n)),
        material, skip_hit, random_state, 1.0f, encloses, Medium(), UINT_MAX, vec3<f32>(0.0f), 0u, 0u, false, relief_n, 0.0f);
}

fn env_map_sample(dir: vec3<f32>) -> vec3<f32> {
    let len: f32 = sqrt(dir.x * dir.x + dir.z * dir.z);
    var s: f32 = 0.0f;
    if (len > 1e-6f) {
        s = atan2(dir.z, dir.x) / (2.0f * PI);
        if (s < 0.0f) {
            s += 1.0f;
        }
    }
    var tex_coord: vec2<f32> = vec2<f32>(s, ((asin(clamp(dir.y, -1.0f, 1.0f)) * -2.0f / PI) + 1.0f) * 0.5f);
    // return vec3<f32>(0.5f, 0.5f, 0.5f);
    let texel: vec4<f32> = textureSampleLevel(environment_map, environment_map_sampler, tex_coord, 0.0f);
    // The last channel holds the map's scale
    return texel.xyz * texel.w * 255.0f;
}

// The path tracer without ReSTIR: FlexKernels' initial pass, writing the image, its reservoirs unstored
@compute @workgroup_size(8, 8)
fn compute(@builtin(global_invocation_id) global_invocation_id: vec3<u32>) {
    pt_initial_hook(global_invocation_id);
}

// Closest shining finite-radius sphere point light hit along ray closer than max_len, UINT_MAX if none
fn primaryLamp(ray: Ray, max_len: f32) -> u32 {
    if (!LAMPS) { return UINT_MAX; }
    var best: u32 = UINT_MAX;
    var best_dist: f32 = max_len;
    for (var i: u32 = 1u; i <= uniforms_uint.light_count; i++) {
        let light: Light = lights[i];
        if (light.is_area_light != 0.0f) { break; }
        if (light.variance <= 0.0f || light.intensity <= 0.0f || light.color.x + light.color.y + light.color.z <= 0.0f) { continue; }
        let offset: vec3<f32> = light.position - ray.origin;
        if (dot(offset, offset) <= light.variance * light.variance) { continue; }
        let dist: f32 = raySphere(light.position, light.variance, ray, best_dist);
        if (dist < best_dist) {
            best_dist = dist;
            best = i;
        }
    }
    return best;
}

// FlexKernels' light of a primary miss: a sphere point light on the view ray, else the environment or ambient colour
fn missed(p: vec2<i32>, dom: Domain, scale: f32) -> vec3<f32> {
    let dir: vec3<f32> = normalize(dom.x1 - dom.x0);
    let lamp: u32 = primaryLamp(Ray(dom.x0, dir), POW32);
    if (lamp != UINT_MAX) {
        return scale * calculatePointLightContrib(lamp);
    }
    if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {
        return scale * env_map_sample(dir);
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
    var final_color: vec3<f32> = color.xyz + select(vec3<f32>(0.0f), kept_light, RESTIR_USED);
    if (RESTIR_USED && !DISPERSION && color.w != 1.0f) {
        let buffer_index: u32 = u32(p.x) + uniforms_uint.render_size.x * u32(p.y);
        let primary: Surface = surfaceAt(dom.hit, dom.x1, stream(stream(hash(uniforms_uint.frame), buffer_index), 193u));
        final_color += select(primary.material.emissive * max(sign(dot(normalize(dom.x0 - dom.x1),
            primary.smooth_n)), 0.0f), vec3<f32>(0.0f), primary.skip);
    }
    // A colour that is infinite or no number would stay in the pixel's average for good: black in its place, for this frame
    // alone. Asked by its size, as compilers take neither to occur and drop a question for them, even one on the bits
    final_color = select(vec3<f32>(0.0f), final_color, all(abs(final_color) < vec3<f32>(1e37f)));
    textureStore(compute_out, p, 0, vec4<f32>(final_color, 1.0f));
    // Write to additional textures for temporal pass
    if (uniforms_uint.is_temporal == 1u) {
        let miss: bool = dom.hit.instance_index == UINT_MAX;
        textureStore(compute_out, p, 1, select(vec4<f32>(dom.x1, f32(dom.hit.instance_index)), vec4<f32>(0.0f, 0.0f, 0.0f, -1.0f), miss));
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
        if (LAMPS) {
            let dir: vec3<f32> = normalize((*dom).x1 - (*dom).x0);
            if (primaryLamp(Ray((*dom).x0, dir), (*dom).hit.distance) != UINT_MAX) {
                (*dom).hit.instance_index = UINT_MAX;
                (*dom).x1 = (*dom).x0 + dir;
            }
        }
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
    last_hit_id = vec2<u32>(UINT_MAX);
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
    last_hit_id = vec2<u32>(UINT_MAX);
    domain_cam_prev = true;
    return dom;
}

// A world point's pixel through the current camera or the previous frame's, its y down from the top
fn pixelOf(position: vec3<f32>, previous: bool) -> vec2<f32> {
    var view: mat3x3<f32> = uniforms_float.view_matrix;
    var camera: vec3<f32> = uniforms_float.camera_position;
    if (previous) {
        view = uniforms_float.prev_view_matrix;
        camera = uniforms_float.prev_camera_position;
    }
    let clip: vec3<f32> = view * (position - camera);
    let half: vec2<f32> = vec2<f32>(0.5f);
    let screen: vec2<f32> = clip.xy / vec2<f32>(clip.z) * half + half;
    return vec2<f32>(screen.x, 1.0f - screen.y) * vec2<f32>(uniforms_uint.render_size);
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

// Mean emission r + g + b over each triangle of an instance with an emissive texture, by FlexKernels' meanEmission,
// one instance per row of workgroups
@group(0) @binding(21) var<storage, read_write> triangle_emission: array<f32>;
// The emissive texture and the triangle meanEmission samples, which lightEmission reads
var<private> emitting_texture: u32;
var<private> emitting_triangle: u32;

// FlexKernels' emission at a light's barycentric point uv, of its emissive texture alone, which has no back
fn lightEmission(light: u32, uv: vec2<f32>, back: bool) -> vec3<f32> {
    if (back) {
        return vec3<f32>(0.0f);
    }
    let t4 = access_triangle(emitting_triangle + 4u);
    let t5 = access_triangle(emitting_triangle + 5u);
    let geometry_uvw: vec3<f32> = vec3<f32>(1.0f - uv.x - uv.y, uv);
    return textureSample(emitting_texture, fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * geometry_uvw)).xyz * INV_255;
}

@compute
@workgroup_size(64)
fn triangle_emissions(
    @builtin(global_invocation_id) global_invocation_id: vec3<u32>,
    @builtin(num_workgroups) num_workgroups: vec3<u32>
) {
    let location: u32 = global_invocation_id.y * INSTANCE_UINT_SIZE;
    let first: u32 = instance_uint[location + 8u];
    let end: u32 = select(arrayLength(&triangle_emission), instance_uint[location + INSTANCE_UINT_SIZE + 8u], global_invocation_id.y + 1u < num_workgroups.y);
    emitting_texture = instance_uint[location + 5u];
    if (emitting_texture == UINT_MAX || first + global_invocation_id.x >= end) {
        return;
    }
    emitting_triangle = instance_uint[location] + global_invocation_id.x * TRIANGLE_SIZE;
    triangle_emission[first + global_invocation_id.x] = meanEmission_hook(first + global_invocation_id.x, 0.0f);
}
