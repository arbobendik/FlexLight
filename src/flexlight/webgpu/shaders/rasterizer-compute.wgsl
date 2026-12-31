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
const INV_PI: f32 = 0.3183098861837907;
const INV_255: f32 = 0.00392156862745098;

// Distance along a sphere-light shadow ray to the sphere surface (entry outside, exit inside), clamped on grazing miss
fn sphereShadowLen(center: vec3<f32>, radius: f32, origin: vec3<f32>, dir: vec3<f32>, fallback: f32) -> f32 {
    let to_c: vec3<f32> = center - origin;
    let tca: f32 = dot(to_c, dir);
    let perp: vec3<f32> = to_c - tca * dir;
    let d2: f32 = dot(perp, perp);
    let r2: f32 = radius * radius;
    if (d2 > r2) {
        return select(fallback, min(tca, fallback), tca > BIAS);
    }
    let thc: f32 = sqrt(r2 - d2);
    let t0: f32 = tca - thc;
    let t1: f32 = tca + thc;
    return select(select(fallback, t1, t1 > BIAS), t0, t0 > BIAS);
}


struct Transform {
    rotation: mat3x3<f32>,
    shift: vec3<f32>,
};

struct UniformFloat {
    view_matrix: mat3x3<f32>,
    inv_view_matrix: mat3x3<f32>,

    camera_position: vec3<f32>,
    ambient: vec3<f32>,

    max_temporal_reproject: f32,
};

struct UniformUint {
    render_size: vec2<u32>,
    temporal_target: u32,
    temporal_max: u32,

    is_temporal: u32,
    samples: u32,
    max_reflections: u32,
    tonemapping_operator: u32,

    environment_map_size: vec2<u32>,
    point_light_count: u32,
    env_map_mip_level_count: u32,
    frame: u32,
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

struct Hit {
    uv: vec2<f32>,
    distance: f32,
    instance_index: u32,
    triangle_index: u32
};



fn fresnelSchlick(f0: vec3<f32>, cos_theta: f32) -> vec3<f32> {
    // Use Schlick approximation
    return f0 + (1.0f - f0) * pow(1.0f - cos_theta, 5.0f);
}

struct SampledColor {
    color: vec3<f32>,
    random_state: u32
}

fn sample(material: Material, camera_ray: Ray, init_random_state: u32, smooth_n: vec3<f32>, geometry_n: vec3<f32>, geometry_offset: f32) -> SampledColor {
    let size: u32 = uniforms_uint.point_light_count + 1u;

    if (size <= 1u) {
        return SampledColor(material.emissive, init_random_state);
    }

    var local_color: vec3<f32> = vec3<f32>(0.0f);
    var random_state: u32 = init_random_state;
    // FlexKernels' BSDF toward the lights, its roughness at least 0.2 for better looking smooth metals, as point lights
    // leave a smooth one's delta lobes dark, entering the surface from the side the camera ray arrives on
    var shaded: Material = material;
    shaded.roughness = max(material.roughness, 0.2f);
    let front: bool = dot(camera_ray.unit_direction, smooth_n) < 0.0f;
    let eta_i: f32 = select(material.ior, 1.0f, front);
    let eta_o: f32 = select(1.0f, material.ior, front);
    // Each lobe's throughput and PDF toward a light, by the vertex's facets drawn once
    let facets: Facets = drawFacets(camera_ray.unit_direction, smooth_n, shaded, init_random_state);
    var throughputs: array<vec3<f32>, 6>;
    var pdfs: array<f32, 6>;
    // A translucent or rough transmitting face takes light from behind too, by shadow rays lifted to the light's side of it
    let passes: bool = passesLight(select(0.0f, material.transmission, material.roughness > 0.0f), material.translucent);

    //let size: u32 = u32(arrayLength(&lights));
    for (var i: u32 = 1u; i < size; i++) {
        let light_offset: u32 = i;
        // Read light from storage buffer
        let light: Light = lights[light_offset];

        var light_dir: vec3<f32> = vec3<f32>(0.0f);
        var color_for_light: vec3<f32> = vec3<f32>(0.0f);

        // Handle if light is an area light
        if (light.is_area_light == 1.0f) {
            // CASE 0: Area ligh
            let instance_id: u32 = u32(light.position.x);
            let triangle_count: f32 = light.position.y;

            let random_triangle: Random = pcg(random_state);
            random_state = random_triangle.state;

            let triangle_instance_offset: u32 = instance_uint[instance_id * INSTANCE_UINT_SIZE];

            // Choose random triangle from instance
            let triangle_offset: u32 = triangle_instance_offset + u32(random_triangle.value * triangle_count) * TRIANGLE_SIZE;
            // Fetch triangle coordinates from scene graph texture
            let t0 = access_triangle(triangle_offset);
            let t1 = access_triangle(triangle_offset + 1u); 
            let t2 = access_triangle(triangle_offset + 2u);
            let t3 = access_triangle(triangle_offset + 3u);
            let t4 = access_triangle(triangle_offset + 4u);

            // Fetch triangle coordinates from scene graph texture
            let transform: Transform = instance_transform[instance_id * 2u];
            // Assemble and transform triangle with shift.
            let t: mat3x3<f32> = transform.rotation * mat3x3<f32>(t0.xyz, vec3<f32>(t0.w, t1.xy), vec3<f32>(t1.zw, t2.x)) + mat3x3<f32>(transform.shift, transform.shift, transform.shift);

            // Assemble and transform normals, by the inverse transpose, which keeps them normal under a scale that is not uniform
            let normals: mat3x3<f32> = transpose(instance_transform[instance_id * 2u + 1u].rotation) * mat3x3<f32>(t2.yzw, t3.xyz, vec3<f32>(t3.w, t4.xy));
            // Compute edge vectors
            let edge1: vec3<f32> = t[1] - t[0];
            let edge2: vec3<f32> = t[2] - t[0];
            // Choose random barycentric coordinates
            let random_value_0: Random = pcg(random_state);
            let random_value_1: Random = pcg(random_value_0.state);
            random_state = random_value_1.state;

            var u: vec2<f32> = vec2<f32>(random_value_0.value, random_value_1.value);
            if (u.x + u.y > 1.0f) {
                u = vec2<f32>(1.0f - u.x, 1.0f - u.y);
            }
            let geometry_uvw: vec3<f32> = vec3<f32>(1.0f - u.x - u.y, u.x, u.y);
            // Interpolate smooth normal
            var light_smooth_n: vec3<f32> = normalize(normals * geometry_uvw);
            // Interpolate point on triangle
            let light_position_raw: vec3<f32> = t * geometry_uvw;
            // Calculate normal
            let edge_cross: vec3<f32> = cross(edge1, edge2);
            // Offset light position to avoid self shadowing
            let light_position: vec3<f32> = light_position_raw;
            // Calculate light direction
            let dir: vec3<f32> = light_position - camera_ray.origin;
            let len: f32 = length(dir);

            let l: vec3<f32> = normalize(dir);
            // Solid-angle Jacobian uses the geometric face normal; one-sided radiance stays gated by the smooth normal
            let projected_area: f32 = select(0.0f, 0.5f * abs(dot(edge_cross, - l)), dot(light_smooth_n, - l) > 0.0f);
            let emissive_texture_id: u32 = instance_uint[instance_id * INSTANCE_UINT_SIZE + 5u];
            var light_color: vec3<f32> = light.color;
            if (emissive_texture_id != UINT_MAX) {
                let t5 = access_triangle(triangle_offset + 5u);
                let light_uv: vec2<f32> = fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * geometry_uvw);
                light_color = textureSample(emissive_texture_id, light_uv).xyz * INV_255;
            }
            // Calculate brightness
            let brightness: vec3<f32> = light_color * projected_area * triangle_count / max(len * len, BIAS);
            // Calculate BSDF for light
            // The light across the face by the geometry normal reaches the lobes that refract or pass through
            let refracted: bool = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0f;
            BSDF(camera_ray.unit_direction, l, smooth_n, shaded, eta_i, eta_o, refracted, facets, init_random_state, &throughputs, &pdfs);
            color_for_light = lobeSum(&throughputs, &pdfs, 0.0f, false) * brightness;
            light_dir = dir;
        } else if (light.is_area_light == 0.0f) {
            // CASE 1: Point light
            // Yeild random values and update state
            let random_u: Random = pcg(random_state);
            let random_v: Random = pcg(random_u.state);
            random_state = random_v.state;
            // Uniform over the cone the light's sphere fills, as FlexKernels' walk samples it, as far as the sphere's centre
            let d: f32 = distance(light.position, camera_ray.origin);
            let light_position: vec3<f32> = camera_ray.origin + d * sampleSphere(light.position, light.variance, camera_ray.origin, random_u.value, random_v.value);
            // Radiance I / (PI R^2) times the cone's solid angle, 2 PI sin^2 / (1 + cos_theta_max), 4 PI inside, sin^2 = (R / d)^2
            // => I / d^2 * 2 / (1 + cos_theta_max), I / d^2 * 4 / sin^2 inside
            let sin2: f32 = light.variance * light.variance / (d * d);
            let intensity: f32 = light.intensity * select(4.0f / sin2, 2.0f / (1.0f + sqrt(max(1.0f - sin2, 0.0f))), sin2 < 1.0f);
            // Alter light source position according to variation.
            let dir: vec3<f32> = light_position - camera_ray.origin;
            let len: f32 = length(dir);
            // Apply inverse square law
            let brightness: vec3<f32> = light.color * intensity / (len * len);
            let l: vec3<f32> = dir / len;
            // Calculate BSDF for light
            // The light across the face by the geometry normal reaches the lobes that refract or pass through
            let refracted: bool = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0f;
            BSDF(camera_ray.unit_direction, l, smooth_n, shaded, eta_i, eta_o, refracted, facets, init_random_state, &throughputs, &pdfs);
            color_for_light = lobeSum(&throughputs, &pdfs, 0.0f, false) * brightness;
            light_dir = dir;
        }



        let color_intensity: f32 = rgb_to_greyscale(color_for_light);

        let lift_n: vec3<f32> = select(smooth_n, - smooth_n, passes && dot(geometry_n, light_dir) > 0.0f);
        let unit_light_dir: vec3<f32> = normalize(light_dir - geometry_offset * lift_n);
        // Compute quick exit criterion to potentially skip expensive shadow test
        let show_color: bool = color_intensity == 0.0f;
        let show_shadow: bool = dot(lift_n, unit_light_dir) < 0.0f;
        // Test if in shadow
        if (show_color) {
            local_color += color_for_light;
        } else if (!show_shadow) {
            // Apply geometry offset
            let offset_target: vec3<f32> = camera_ray.origin + geometry_offset * lift_n;
            let shadow: vec3<f32> = camera_ray.origin + light_dir - offset_target;
            let light_ray: Ray = Ray(offset_target, normalize(shadow));
            let shadow_len: f32 = select(shadowLength(shadow),
                sphereShadowLen(light.position, light.variance, offset_target, light_ray.unit_direction, shadowLength(shadow)),
                light.is_area_light == 0.0f && light.variance > 0.0f);
            if (!shadowTraverseInstanceBVH(light_ray, shadow_len, true)) {
#if CLEAR_TEXELS
                color_for_light *= let_through;
#endif
                local_color += color_for_light;
            }
        }
    }

    // Apply emissive texture and ambient light
    let base_luminance: vec3<f32> = material.emissive;
    return SampledColor(local_color + base_luminance, random_state);
}


fn env_map_sample(dir: vec3<f32>, roughness: f32) -> vec3<f32> {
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
    var mip_level: f32 = max(0.0f, ceil(f32(uniforms_uint.env_map_mip_level_count - 1u) * (1.0f - (1.0f - roughness) * (1.0f - roughness))));
    let texel: vec4<f32> = textureSampleLevel(environment_map, environment_map_sampler, tex_coord, mip_level);
    // The last channel holds the map's scale
    return texel.xyz * texel.w * 255.0f;
}


fn lightTrace(init_hit: Hit, origin: vec3<f32>, camera: vec3<f32>, clip_space: vec2<f32>, init_random_state: u32) -> SampledColor {
    // Use additive color mixing technique, so start with black
    var hit: Hit = init_hit;
    var ray: Ray = Ray(origin, normalize(origin - camera));
    var random_state: u32 = init_random_state;
    var i: u32 = 0u;
    // Iterate over each bounce and modify color accordingly
    // while (true) {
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
    let offset_ray_target: vec3<f32> = ray.origin - transform.shift;
    // Compute edge vectors
    let edge1: vec3<f32> = t[1] - t[0];
    let edge2: vec3<f32> = t[2] - t[0];

    // Inward by the winding, which a transform that mirrors turns round
    let geometry_n: vec3<f32> = normalize(cross(t[2] - t[0], t[1] - t[0])) * select(1.0f, -1.0f, determinant(transform.rotation) < 0.0f);
    let diffs: vec3<f32> = vec3<f32>(
        distance(offset_ray_target, t[0]),
        distance(offset_ray_target, t[1]),
        distance(offset_ray_target, t[2])
    );

    // Calculate barycentric coordinates
    let geometry_uvw: vec3<f32> = vec3<f32>(1.0f - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y);
    // Interpolate smooth normal
    var smooth_n: vec3<f32> = normalize(normals * geometry_uvw);
    // to prevent unnatural hard shadow / reflection borders due to the difference between the smooth normal and geometry
    let angles: vec3<f32> = acos(abs(vec3<f32>(
        dot(geometry_n, normalize(normals[0])),
        dot(geometry_n, normalize(normals[1])),
        dot(geometry_n, normalize(normals[2]))
    )));

    // Limit angles to 45 degrees, as the path tracer does
    let angle_tan: vec3<f32> = clamp(tan(angles), vec3<f32>(0.0f), vec3<f32>(PI * 0.25f));
    // Keep geometry offset within reasonable range, an eighth of the shortest edge at most
    let min_edge_length: f32 = min(length(t[1] - t[0]), min(length(t[2] - t[0]), length(t[2] - t[1])));
    var geometry_offset: f32 = clamp(dot(diffs * angle_tan, geometry_uvw), 0.0f, min_edge_length * 0.125f);
    // Interpolate final barycentric texture coordinates between UV's of the respective vertices
    let barycentric: vec2<f32> = fract(mat3x2<f32>(t4.zw, t5.xy, t5.zw) * geometry_uvw);
    // Sample material
    var material: Material = instance_material[hit.instance_index];
    // The tangent as uploaded, whether it is the UV map's, which the rasterizer leaves to FlexKernels' default
    material.tangent = vec3<f32>(0.0f);
    // Read material textures
    let albedo_texture_id: u32 = instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 3u];
    if (albedo_texture_id != UINT_MAX) {
        material.albedo = textureSample(albedo_texture_id, barycentric).xyz * INV_255;
    }

    let normal_texture_id: u32 = instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 4u];
    if (normal_texture_id != UINT_MAX) {
        let uv0: vec2<f32> = t4.zw;
        let uv1: vec2<f32> = t5.xy;
        let uv2: vec2<f32> = t5.zw;
        let tbn: mat3x3<f32> = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
        let normal_data: vec3<f32> = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0f - 1.0f);
        smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
    }

    let emissive_texture_id: u32 = instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 5u];
    if (emissive_texture_id != UINT_MAX) {
        material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
    }

    let roughness_texture_id: u32 = instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 6u];
    if (roughness_texture_id != UINT_MAX) {
        material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
    }

    let metallic_texture_id: u32 = instance_uint[hit.instance_index * INSTANCE_UINT_SIZE + 7u];
    if (metallic_texture_id != UINT_MAX) {
        material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
    }

    // Rays leave a translucent or rough transmitting surface from the hit, lifted by its rounding alone, not by the geometry offset
    if (passesLight(select(0.0f, material.transmission, material.roughness > 0.0f), material.translucent)) {
        geometry_offset = 0.0f;
    }
    // Rays leave on the face's side, geometry_n pointing to its back: against the smooth normal where it, by the mesh or a
    // normal map, points there too
    geometry_offset = - max(geometry_offset, roundingLift(ray.origin, hit.distance)) * sign(dot(smooth_n, geometry_n));
    // An opaque face's normal painted into it and away from the view is that of the same facet as its opposite, by which the
    // BSDF shades: lamps are looked for along it too, the lift staying on its side
    if (material.transmission == 0.0f && dot(smooth_n, geometry_n) > 0.0f && dot(smooth_n, ray.unit_direction) > 0.0f) {
        smooth_n = - smooth_n;
        geometry_offset = - geometry_offset;
    }

    let n_dot_v: f32 = abs(dot(smooth_n, - ray.unit_direction));

    let f0_sqrt: f32 = (1.0f - material.ior) / (1.0f + material.ior);
    let f0: vec3<f32> = mix(vec3<f32>(f0_sqrt * f0_sqrt), material.albedo, material.metallic);

    var final_color: vec3<f32>;
    // Determine local color considering PBR attributes and lighting
    for (var i: u32 = 0u; i < uniforms_uint.samples; i++) {
        let local_sampled: SampledColor = sample(material, ray, random_state, smooth_n, geometry_n, geometry_offset);
        random_state = local_sampled.random_state;
        final_color += local_sampled.color;
    }
    // Average the color over samples
    final_color /= f32(uniforms_uint.samples);


    // Calculate primary light sources for this pass if ray hits non translucent object

    // If ray reflects from inside or onto an transparent object,
    // the surface faces in the opposite direction as usual
    var sign_dir: f32 = sign(dot(ray.unit_direction, smooth_n));
    smooth_n *= - sign_dir;

    // Sample environment map if present
    if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {
            let reflect_component: f32 = rgb_to_greyscale(fresnelSchlick(f0, n_dot_v));
            let diffuse_component: f32 = (1.0f - material.metallic) * (1.0f - material.transmission);
            let refract_component: f32 = material.transmission;
            // Calculate ratio of reflection and transmission
            let total_component: f32 = reflect_component + diffuse_component + refract_component;
            let total_component_inv: f32 = 1.0f / total_component;
            let reflect_ratio: f32 = reflect_component * total_component_inv;
            let diffuse_ratio: f32 = diffuse_component * total_component_inv;
            let refract_ratio: f32 = refract_component * total_component_inv;
            // Does ray reflect or refract or diffuse?

            let reflect_diffuse_ray_dir: vec3<f32> = reflect(ray.unit_direction, smooth_n);
            let reflect_importancy_factor: vec3<f32> = mix(vec3<f32>(1.0f), material.albedo, material.metallic);
            let diffuse_importancy_factor: vec3<f32> = material.albedo;
            let env_color_reflect_diffuse: vec3<f32> = env_map_sample(reflect_diffuse_ray_dir, material.roughness);

            final_color += env_color_reflect_diffuse * reflect_ratio * reflect_importancy_factor;
            final_color += env_color_reflect_diffuse * diffuse_ratio * diffuse_importancy_factor;

            if (material.transmission > 0.0f) {
                let eta: f32 = mix(1.0f / material.ior, material.ior, max(sign_dir, 0.0f));
                // Refract ray depending on IOR of material
                let refract_ray_dir: vec3<f32> = refract(ray.unit_direction, smooth_n, eta);
                if (dot(refract_ray_dir, refract_ray_dir) > 0.0f) {
                    let refract_importancy_factor: vec3<f32> = material.albedo;
                    let env_color_refract: vec3<f32> = env_map_sample(refract_ray_dir, material.roughness) * refract_importancy_factor;
                    final_color += env_color_refract * refract_ratio;
                } else {
                    final_color += env_color_reflect_diffuse * refract_ratio * reflect_importancy_factor;
                }
            }
    } else {
        // If no environment map is present, use ambient color
        final_color += material.albedo * uniforms_float.ambient;
    }
    // Return final pixel color
    return SampledColor(final_color, random_state);
}

#if CLEAR_TEXELS
fn nearestTraverseTriangleBVH(instance_index: u32, ray: Ray, best: Hit, skip_tri: u32) -> Hit {
    var hit: Hit = best; var sp: u32 = 0u; var node: u32 = 0u;
    let uo: u32 = instance_index * INSTANCE_UINT_SIZE; let tri_base: u32 = instance_uint[uo] / TRIANGLE_SIZE;
    let inv_t: Transform = instance_transform[instance_index * 2u + 1u];
    let inv_d: vec3<f32> = inv_t.rotation * ray.unit_direction; let lf: f32 = length(inv_d);
    let t_ray: Ray = Ray(inv_t.rotation * (ray.origin + inv_t.shift), inv_d / lf + 1e-20f);
    let inv_dir: vec3<f32> = 1.0f / t_ray.unit_direction; var t_hit: f32 = min(POW32, lf * hit.distance);
    let bvh_base: u32 = instance_uint[uo + 1u]; let vtx_base: u32 = instance_uint[uo + 2u];
    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (sp >= 24u) { break; }
        let ic: vec3<u32> = access_triangle_bvh(bvh_base + node * BVH_TRIANGLE_SIZE).xyz;
        let vo: u32 = vtx_base + node * TRIANGLE_BOUNDING_VERTICES_SIZE;
        let bv0 = access_triangle_bounding_vertices(vo); let bv1 = access_triangle_bounding_vertices(vo + 1u); let bv2 = access_triangle_bounding_vertices(vo + 2u);
        if (ic.x == 0u) {
            let m0: vec3<f32> = rayTriangle(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), vec3<f32>(bv1.zw, bv2.x), t_ray, t_hit, true);
            if (m0.z != 0.0f && tri_base + ic.y != skip_tri) { t_hit = m0.z; hit = Hit(m0.xy, t_hit / lf, instance_index, tri_base + ic.y); }
            if (ic.z != UINT_MAX) {
                let bv3 = access_triangle_bounding_vertices(vo + 3u); let bv4 = access_triangle_bounding_vertices(vo + 4u);
                let m1: vec3<f32> = rayTriangle(bv2.yzw, bv3.xyz, vec3<f32>(bv3.w, bv4.xy), t_ray, t_hit, true);
                if (m1.z != 0.0f && tri_base + ic.z != skip_tri) { t_hit = m1.z; hit = Hit(m1.xy, t_hit / lf, instance_index, tri_base + ic.z); }
            }
        } else {
            let d0: f32 = rayBoxInv(bv0.xyz, vec3<f32>(bv0.w, bv1.xy), t_ray.origin, inv_dir, t_hit);
            var d1: f32 = POW32; if (ic.z != UINT_MAX) { d1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, t_hit); }
            if (max(d0, d1) != POW32) { triangle_stack[sp] = select(ic.y, ic.z, d0 < d1); sp += 1u; }
            if (min(d0, d1) != POW32) { node = select(ic.z, ic.y, d0 < d1); continue; }
        }
        if (sp == 0u) { break; } sp -= 1u; node = triangle_stack[sp];
    }
    return hit;
}
fn nearestTraverseInstanceBVH(ray: Ray, skip_inst: u32, skip_tri: u32) -> Hit {
    var hit: Hit = Hit(vec2<f32>(0.0f), POW32, UINT_MAX, UINT_MAX); var sp: u32 = 0u; var node: u32 = 0u;
    let room: f32 = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0f) * exp2(-21.0f);
    let inv_dir: vec3<f32> = 1.0f / (ray.unit_direction + 1e-20f);
    for (var steps: u32 = 0u; steps < UINT_MAX; steps++) {
        if (sp >= 16u) { break; }
        let bo: u32 = node * BVH_INSTANCE_SIZE; let vo: u32 = node * INSTANCE_BOUNDING_VERTICES_SIZE;
        let ind: u32 = instance_bvh[bo]; let c0: u32 = instance_bvh[bo + 1u]; let c1: u32 = instance_bvh[bo + 2u];
        let bv0 = instance_bounding_vertices[vo]; let bv1 = instance_bounding_vertices[vo + 1u]; let bv2 = instance_bounding_vertices[vo + 2u];
        var d0: f32 = POW32; var d1: f32 = POW32;
        if (c0 != UINT_MAX_M1) { d0 = rayBoxInv(bv0.xyz - room, vec3<f32>(bv0.w, bv1.xy) + room, ray.origin, inv_dir, hit.distance); }
        if (c1 != UINT_MAX && c1 != UINT_MAX_M1) { d1 = rayBoxInv(vec3<f32>(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, hit.distance); }
        let near_c: u32 = select(c1, c0, d0 < d1); let far_c: u32 = select(c0, c1, d0 < d1);
        if (ind == 0u) {
            for (var turn: u32 = 0u; turn < 2u; turn++) {
                if (select(min(d0, d1), max(d0, d1), turn == 1u) >= hit.distance) { break; }
                let ci: u32 = select(near_c, far_c, turn == 1u);
                hit = nearestTraverseTriangleBVH(ci, ray, hit, select(UINT_MAX, skip_tri, ci == skip_inst));
            }
        } else {
            if (max(d0, d1) != POW32) { instance_stack[sp] = far_c; sp += 1u; }
            if (min(d0, d1) != POW32) { node = near_c; continue; }
        }
        if (sp == 0u) { break; } sp -= 1u; node = instance_stack[sp];
    }
    return hit;
}
#endif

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

    let screen_space: vec2<f32> = vec2<f32>(f32(global_invocation_id.x) / f32(uniforms_uint.render_size.x), - f32(global_invocation_id.y) / f32(uniforms_uint.render_size.y)) * 2.0f + vec2<f32>(-1.0f, 1.0f);
    // let clip_space: vec3<f32> = vec3<f32>(screen_space.x, - screen_space.y, 1.0f);
    let view_direction: vec3<f32> = normalize(uniforms_float.inv_view_matrix * vec3<f32>(screen_space, 1.0f));

    if (instance_index == UINT_MAX && triangle_index == UINT_MAX) {

        var env_color: vec3<f32> = vec3<f32>(0.0f);
        if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {

            // let env_color: vec3<f32> = textureSample(shift_out_float, environment_map_sampler, vec2(0.0f,0.0f)).xyz;
            env_color = env_map_sample(view_direction, 0.0f);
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
    let uv: vec2<f32> = textureLoad(texture_uv, screen_pos, 0).xy;

    // let clip_space: vec2<f32> = vec2<f32>(screen_pos) / vec2<f32>(num_workgroups.xy * 8u);
    let uvw: vec3<f32> = vec3<f32>(uv, 1.0f - uv.x - uv.y);
    // Generate hit struct for pathtracer
    let init_hit: Hit = Hit(uvw.yz, distance(absolute_position, uniforms_float.camera_position), instance_index, triangle_index);

    var final_color = vec3<f32>(0.0f);


    var random_state: u32 = stream(hash(uniforms_uint.frame), global_invocation_id.x + uniforms_uint.render_size.x * global_invocation_id.y);
    // Generate sample
#if CLEAR_TEXELS
    let ray_dir: vec3<f32> = normalize(absolute_position - uniforms_float.camera_position);
    var cur_hit: Hit = init_hit; var cur_pos: vec3<f32> = absolute_position; var transmittance: f32 = 1.0f; var layer: u32 = 0u;
    for (var steps: u32 = 0u; steps < 64u && layer < 8u; steps++) {
        let local_tri: u32 = cur_hit.triangle_index - instance_uint[cur_hit.instance_index * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE;
        let_through = 1.0f; let passes: bool = passesTexel(cur_hit.instance_index, local_tri, cur_hit.uv);
        let pass_share: f32 = select(0.0f, let_through, passes); let alpha: f32 = 1.0f - pass_share;
        if (alpha > 0.0f) {
            layer += 1u;
            let sampled_color: SampledColor = lightTrace(cur_hit, cur_pos, uniforms_float.camera_position, screen_space, random_state);
            random_state = sampled_color.random_state; final_color += transmittance * select(alpha, 1.0f, layer == 8u) * sampled_color.color;
        }
        transmittance *= pass_share;
        if (transmittance <= 1e-4f || layer >= 8u) { break; }
        cur_hit = nearestTraverseInstanceBVH(Ray(cur_pos, ray_dir), cur_hit.instance_index, cur_hit.triangle_index);
        if (cur_hit.instance_index == UINT_MAX) {
            if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) { final_color += transmittance * env_map_sample(ray_dir, 0.0f); }
            else { final_color += transmittance * uniforms_float.ambient; }
            break;
        }
        cur_pos += ray_dir * cur_hit.distance; cur_hit.distance = distance(cur_pos, uniforms_float.camera_position);
    }
#else
    let sampled_color: SampledColor = lightTrace(init_hit, absolute_position, uniforms_float.camera_position, screen_space, random_state);
    random_state = sampled_color.random_state;
    final_color += sampled_color.color;
#endif

    // Render to compute target
    textureStore(compute_out, screen_pos, 0, vec4<f32>(final_color, 1.0f));
}