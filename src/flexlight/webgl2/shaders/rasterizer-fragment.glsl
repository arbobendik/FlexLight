
uniform uint env_map_mip_level_count;

vec3 fresnel(vec3 f0, float cos_theta) {
    // Use Schlick approximation
    return f0 + (1.0 - f0) * pow(1.0 - cos_theta, 5.0);
}

struct SampledColor {
    vec3 color;
    uint random_state;
};

SampledColor sampleLights(Material material, Ray camera_ray, uint init_random_state, vec3 smooth_n, vec3 geometry_n,
    float geometry_offset) {
    uint size = light_count + 1u;

    if (size <= 1u) {
        return SampledColor(material.emissive, init_random_state);
    }

    vec3 local_color = vec3(0.0);
    uint random_state = init_random_state;
    // FlexKernels' BSDF toward the lights, its roughness at least 0.2 for better looking smooth metals, as point lights
    // leave a smooth one's delta lobes dark, entering the surface from the side the camera ray arrives on
    Material shaded = material;
    shaded.roughness = max(material.roughness, 0.2);
    bool front = dot(camera_ray.unit_direction, smooth_n) < 0.0;
    float eta_i = front ? 1.0 : material.ior;
    float eta_o = front ? material.ior : 1.0;
    // Each lobe's throughput and PDF toward a light, by the vertex's facets drawn once
    Facets facets = drawFacets(camera_ray.unit_direction, smooth_n, shaded, init_random_state);
    vec3 throughputs[6];
    float pdfs[6];
    // A translucent or rough transmitting face takes light from behind too, by shadow rays lifted to the light's side of it
    bool passes = passesLight(material.roughness > 0.0 ? material.transmission : 0.0, material.translucent);

    for (uint i = 1u; i < size; i++) {
        // Read light from storage buffer
        Light light = access_light(i);

        vec3 light_dir = vec3(0.0);
        vec3 color_for_light = vec3(0.0);
        uvec2 target = uvec2(UINT_MAX);

        // Handle if light is an area light
        if (light.is_area_light == 1.0) {
            // CASE 0: Area ligh
            uint instance_id = uint(light.position.x);
            float triangle_count = light.position.y;

            Random random_triangle = pcg(random_state);
            random_state = random_triangle.state;

            uint triangle_instance_offset = access_instance_uint(instance_id * INSTANCE_UINT_SIZE);

            // Choose random triangle from instance
            target = uvec2(instance_id, uint(random_triangle.value * triangle_count));
            uint triangle_offset = triangle_instance_offset + target.y * TRIANGLE_SIZE;
            // Fetch triangle coordinates from scene graph texture
            vec4 t0 = access_triangle(triangle_offset);
            vec4 t1 = access_triangle(triangle_offset + 1u);
            vec4 t2 = access_triangle(triangle_offset + 2u);
            vec4 t3 = access_triangle(triangle_offset + 3u);
            vec4 t4 = access_triangle(triangle_offset + 4u);

            // Fetch triangle coordinates from scene graph texture
            Transform transform = access_instance_transform(instance_id * 2u);
            // Assemble and transform triangle with shift.
            mat3 t = transform.rotation * mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x)) + mat3(transform.shift, transform.shift, transform.shift);

            // Assemble and transform normals
            // Normals by the inverse transpose of the instance's matrix, which keeps them normal under a scale that is not uniform
            mat3 normals = transpose(access_instance_transform(instance_id * 2u + 1u).rotation) * mat3(t2.yzw, t3.xyz, vec3(t3.w, t4.xy));
            // Compute edge vectors
            vec3 edge1 = t[1] - t[0];
            vec3 edge2 = t[2] - t[0];
            // Choose random barycentric coordinates
            Random random_value_0 = pcg(random_state);
            Random random_value_1 = pcg(random_value_0.state);
            random_state = random_value_1.state;

            vec2 u = vec2(random_value_0.value, random_value_1.value);
            if (u.x + u.y > 1.0) {
                u = vec2(1.0 - u.x, 1.0 - u.y);
            }
            vec3 geometry_uvw = vec3(1.0 - u.x - u.y, u.x, u.y);
            // Interpolate smooth normal
            vec3 light_smooth_n = normalize(normals * geometry_uvw);
            // Interpolate point on triangle
            vec3 light_position = t * geometry_uvw;
            // Calculate normal
            vec3 edge_cross = cross(edge1, edge2);
            // Calculate light direction
            vec3 dir = light_position - camera_ray.origin;
            float len = length(dir);

            vec3 l = normalize(dir);
            // Solid-angle Jacobian uses the geometric face normal; one-sided radiance stays gated by the smooth normal
            float projected_area = dot(light_smooth_n, - l) > 0.0 ? 0.5 * abs(dot(edge_cross, - l)) : 0.0;
            uint emissive_texture_id = access_instance_uint(instance_id * INSTANCE_UINT_SIZE + 5u);
            vec3 light_color = light.color;
            if (emissive_texture_id != UINT_MAX) {
                vec4 t5 = access_triangle(triangle_offset + 5u);
                vec2 light_uv = fract(mat3x2(t4.zw, t5.xy, t5.zw) * geometry_uvw);
                light_color = textureSample(emissive_texture_id, light_uv).xyz * INV_255;
            }
            // Calculate brightness
            vec3 brightness = light_color * projected_area * triangle_count / max(len * len, BIAS);
            // The light across the face by the geometry normal reaches the lobes that refract or pass through
            bool refracted = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0;
            BSDF(camera_ray.unit_direction, l, smooth_n, shaded, eta_i, eta_o, refracted, facets, init_random_state, throughputs, pdfs);
            color_for_light = lobeSum(throughputs, pdfs, 0.0, false) * brightness;
            light_dir = dir;
        } else if (light.is_area_light == 0.0) {
            // CASE 1: Point light
            // Yeild random values and update state
            Random random_u = pcg(random_state);
            Random random_v = pcg(random_u.state);
            random_state = random_v.state;
            // Uniform over the cone the light's sphere fills, as FlexKernels' walk samples it, as far as the sphere's centre
            float d = distance(light.position, camera_ray.origin);
            vec3 light_position = camera_ray.origin + d * sampleSphere(light.position, light.variance, camera_ray.origin, random_u.value, random_v.value);
            // Radiance I / (PI R^2) times the cone's solid angle, 2 PI sin^2 / (1 + cos_theta_max), 4 PI inside, sin^2 = (R / d)^2
            // => I / d^2 * 2 / (1 + cos_theta_max), I / d^2 * 4 / sin^2 inside
            float sin2 = light.variance * light.variance / (d * d);
            float intensity = light.intensity * (sin2 < 1.0 ? 2.0 / (1.0 + sqrt(1.0 - sin2)) : 4.0 / sin2);
            // Alter light source position according to variation.
            vec3 dir = light_position - camera_ray.origin;
            float len = length(dir);
            // Apply inverse square law
            vec3 brightness = light.color * intensity / (len * len);
            vec3 l = dir / len;
            // The light across the face by the geometry normal reaches the lobes that refract or pass through
            bool refracted = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0;
            BSDF(camera_ray.unit_direction, l, smooth_n, shaded, eta_i, eta_o, refracted, facets, init_random_state, throughputs, pdfs);
            color_for_light = lobeSum(throughputs, pdfs, 0.0, false) * brightness;
            light_dir = dir;
        }

        float color_intensity = rgb_to_greyscale(color_for_light);

        vec3 lift_n = passes && dot(geometry_n, light_dir) > 0.0 ? - smooth_n : smooth_n;
        vec3 unit_light_dir = normalize(light_dir - geometry_offset * lift_n);
        // Compute quick exit criterion to potentially skip expensive shadow test
        bool show_color = color_intensity == 0.0;
        bool show_shadow = dot(lift_n, unit_light_dir) < 0.0;
        // Test if in shadow
        if (show_color) {
            local_color += color_for_light;
        } else if (!show_shadow) {
            // Apply geometry offset
            vec3 offset_target = camera_ray.origin + geometry_offset * lift_n;
            vec3 shadow = camera_ray.origin + light_dir - offset_target;
            Ray light_ray = Ray(offset_target, normalize(shadow));
            float shadow_len = light.is_area_light == 0.0 && light.variance > 0.0
                ? sphereShadowLen(light.position, light.variance, offset_target, light_ray.unit_direction, length(shadow))
                : length(shadow);
            if (!shadowTraverseInstanceBVH(light_ray, shadow_len, true, target)) {
#if CLEAR_TEXELS
                color_for_light *= let_through;
#endif
                local_color += color_for_light;
            }
        }
    }

    // Apply emissive texture and ambient light
    vec3 base_luminance = material.emissive;
    return SampledColor(local_color + base_luminance, random_state);
}

vec3 env_map_sample(vec3 dir, float roughness) {
    float len = sqrt(dir.x * dir.x + dir.z * dir.z);
    float s = 0.0;
    if (len > 1e-6) {
        s = atan(dir.z, dir.x) / (2.0 * PI);
        if (s < 0.0) {
            s += 1.0;
        }
    }
    vec2 tex_coord = vec2(s, ((asin(clamp(dir.y, -1.0, 1.0)) * -2.0 / PI) + 1.0) * 0.5);
    float mip_level = max(0.0, ceil(float(env_map_mip_level_count - 1u) * (1.0 - (1.0 - roughness) * (1.0 - roughness))));
    vec4 texel = textureLod(environment_map, tex_coord, mip_level);
    // The last channel holds the map's scale
    return texel.xyz * texel.w * 255.0;
}

SampledColor lightTrace(Hit init_hit, vec3 origin, vec3 camera, uint init_random_state) {
    // Use additive color mixing technique, so start with black
    Hit hit = init_hit;
    Ray ray = Ray(origin, normalize(origin - camera));
    uint random_state = init_random_state;
    uint triangle_offset = hit.triangle_index * TRIANGLE_SIZE;
    // Fetch triangle coordinates from scene graph texture
    vec4 t0 = access_triangle(triangle_offset);
    vec4 t1 = access_triangle(triangle_offset + 1u);
    vec4 t2 = access_triangle(triangle_offset + 2u);
    vec4 t3 = access_triangle(triangle_offset + 3u);
    vec4 t4 = access_triangle(triangle_offset + 4u);
    vec4 t5 = access_triangle(triangle_offset + 5u);
    // Fetch triangle coordinates from scene graph texture
    Transform transform = access_instance_transform(hit.instance_index * 2u);
    // Assemble and transform triangle
    mat3 t = transform.rotation * mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x));
    // Assemble and transform normals
    // Normals by the inverse transpose of the instance's matrix, which keeps them normal under a scale that is not uniform
    mat3 normals = transpose(access_instance_transform(hit.instance_index * 2u + 1u).rotation) * mat3(t2.yzw, t3.xyz, vec3(t3.w, t4.xy));
    vec3 offset_ray_target = ray.origin - transform.shift;

    // Inward by the winding, which a transform that mirrors turns round
    vec3 geometry_n = normalize(cross(t[2] - t[0], t[1] - t[0])) * (determinant(transform.rotation) < 0.0 ? -1.0 : 1.0);
    vec3 diffs = vec3(
        distance(offset_ray_target, t[0]),
        distance(offset_ray_target, t[1]),
        distance(offset_ray_target, t[2])
    );

    // Calculate barycentric coordinates
    vec3 geometry_uvw = vec3(1.0 - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y);
    // Interpolate smooth normal
    vec3 smooth_n = normalize(normals * geometry_uvw);
    // to prevent unnatural hard shadow / reflection borders due to the difference between the smooth normal and geometry
    vec3 angles = acos(abs(vec3(
        dot(geometry_n, normalize(normals[0])),
        dot(geometry_n, normalize(normals[1])),
        dot(geometry_n, normalize(normals[2]))
    )));

    // Limit angles to 45 degrees, as the path tracer does
    vec3 angle_tan = clamp(tan(angles), vec3(0.0), vec3(PI * 0.25));
    // Keep geometry offset within reasonable range, an eighth of the shortest edge at most
    float min_edge_length = min(length(t[1] - t[0]), min(length(t[2] - t[0]), length(t[2] - t[1])));
    float geometry_offset = clamp(dot(diffs * angle_tan, geometry_uvw), 0.0, min_edge_length * 0.125);
    // Interpolate final barycentric texture coordinates between UV's of the respective vertices
    vec2 barycentric = fract(mat3x2(t4.zw, t5.xy, t5.zw) * geometry_uvw);
    // Sample material
    Material material = access_instance_material(hit.instance_index);
    // The tangent as uploaded, whether it is the UV map's, which the rasterizer leaves to FlexKernels' default
    material.tangent = vec3(0.0);
    // Read material textures
    uint albedo_texture_id = access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 3u);
    if (albedo_texture_id != UINT_MAX) {
        material.albedo = textureSample(albedo_texture_id, barycentric).xyz * INV_255;
    }

    uint normal_texture_id = access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 4u);
    if (normal_texture_id != UINT_MAX) {
        vec2 uv0 = t4.zw;
        vec2 uv1 = t5.xy;
        vec2 uv2 = t5.zw;
        mat3 tbn = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
        vec3 normal_data = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0 - 1.0);
        smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
    }

    uint emissive_texture_id = access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 5u);
    if (emissive_texture_id != UINT_MAX) {
        material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
    }

    uint roughness_texture_id = access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 6u);
    if (roughness_texture_id != UINT_MAX) {
        material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
    }

    uint metallic_texture_id = access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 7u);
    if (metallic_texture_id != UINT_MAX) {
        material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
    }

    // Rays leave a translucent or rough transmitting surface from the hit, lifted by its rounding alone, not by the geometry offset
    if (passesLight(material.roughness > 0.0 ? material.transmission : 0.0, material.translucent)) {
        geometry_offset = 0.0;
    }
    // Rays leave on the face's side, geometry_n pointing to its back: against the smooth normal where it, by the mesh or a
    // normal map, points there too
    geometry_offset = - max(geometry_offset, roundingLift(ray.origin, hit.dist)) * sign(dot(smooth_n, geometry_n));
    // An opaque face's normal painted into it and away from the view is that of the same facet as its opposite, by which the
    // BSDF shades: lamps are looked for along it too, the lift staying on its side
    if (material.transmission == 0.0 && dot(smooth_n, geometry_n) > 0.0 && dot(smooth_n, ray.unit_direction) > 0.0) {
        smooth_n = - smooth_n;
        geometry_offset = - geometry_offset;
    }

    float n_dot_v = abs(dot(smooth_n, - ray.unit_direction));

    float f0_sqrt = (1.0 - material.ior) / (1.0 + material.ior);
    vec3 f0 = mix(vec3(f0_sqrt * f0_sqrt), material.albedo, material.metallic);

    vec3 final_color = vec3(0.0);
    // Determine local color considering PBR attributes and lighting
    for (uint i = 0u; i < samples; i++) {
        SampledColor local_sampled = sampleLights(material, ray, random_state, smooth_n, geometry_n, geometry_offset);
        random_state = local_sampled.random_state;
        final_color += local_sampled.color;
    }
    // Average the color over samples
    final_color /= float(samples);

    // If ray reflects from inside or onto an transparent object,
    // the surface faces in the opposite direction as usual
    float sign_dir = sign(dot(ray.unit_direction, smooth_n));
    smooth_n *= - sign_dir;

    // Sample environment map if present
    if (environment_map_size.x > 1u && environment_map_size.y > 1u) {
        float reflect_component = rgb_to_greyscale(fresnel(f0, n_dot_v));
        float diffuse_component = (1.0 - material.metallic) * (1.0 - material.transmission);
        float refract_component = material.transmission;
        // Calculate ratio of reflection and transmission
        float total_component = reflect_component + diffuse_component + refract_component;
        float total_component_inv = 1.0 / total_component;
        float reflect_ratio = reflect_component * total_component_inv;
        float diffuse_ratio = diffuse_component * total_component_inv;
        float refract_ratio = refract_component * total_component_inv;
        // Does ray reflect or refract or diffuse?

        vec3 reflect_diffuse_ray_dir = reflect(ray.unit_direction, smooth_n);
        vec3 reflect_importancy_factor = mix(vec3(1.0), material.albedo, material.metallic);
        vec3 diffuse_importancy_factor = material.albedo;
        vec3 env_color_reflect_diffuse = env_map_sample(reflect_diffuse_ray_dir, material.roughness);

        final_color += env_color_reflect_diffuse * reflect_ratio * reflect_importancy_factor;
        final_color += env_color_reflect_diffuse * diffuse_ratio * diffuse_importancy_factor;

        if (material.transmission > 0.0) {
            float eta = mix(1.0 / material.ior, material.ior, max(sign_dir, 0.0));
            // Refract ray depending on IOR of material
            vec3 refract_ray_dir = refract(ray.unit_direction, smooth_n, eta);
            if (dot(refract_ray_dir, refract_ray_dir) > 0.0) {
                vec3 refract_importancy_factor = material.albedo;
                vec3 env_color_refract = env_map_sample(refract_ray_dir, material.roughness) * refract_importancy_factor;
                final_color += env_color_refract * refract_ratio;
            } else {
                final_color += env_color_reflect_diffuse * refract_ratio * reflect_importancy_factor;
            }
        }
    } else {
        // If no environment map is present, use ambient color
        final_color += material.albedo * ambient;
    }
    // Return final pixel color
    return SampledColor(final_color, random_state);
}

#if CLEAR_TEXELS
Hit nearestTraverseTriangleBVH(uint instance_index, Ray ray, Hit best, uint skip_tri) {
    Hit hit = best;
    uint uo = instance_index * INSTANCE_UINT_SIZE, tri_base = access_instance_uint(uo) / TRIANGLE_SIZE;
    Transform inv_t = access_instance_transform(instance_index * 2u + 1u);
    vec3 inv_d = inv_t.rotation * ray.unit_direction; float lf = length(inv_d);
    Ray t_ray = Ray(inv_t.rotation * (ray.origin + inv_t.shift), inv_d / lf + 1e-20);
    vec3 inv_dir = 1.0 / t_ray.unit_direction; float t_hit = min(POW32, lf * hit.dist);
    uint bvh_base = access_instance_uint(uo + 1u), vtx_base = access_instance_uint(uo + 2u), stack[24], sp = 0u, node = 0u;
    while (sp < 24u) {
        uvec3 ic = access_triangle_bvh(bvh_base + node * BVH_TRIANGLE_SIZE).xyz;
        uint vo = vtx_base + node * TRIANGLE_BOUNDING_VERTICES_SIZE;
        vec4 bv0 = access_triangle_bounding_vertices(vo), bv1 = access_triangle_bounding_vertices(vo + 1u), bv2 = access_triangle_bounding_vertices(vo + 2u);
        if (ic.x == 0u) {
            vec3 m0 = rayTriangle(bv0.xyz, vec3(bv0.w, bv1.xy), vec3(bv1.zw, bv2.x), t_ray, t_hit, true);
            if (m0.z != 0.0 && tri_base + ic.y != skip_tri) { t_hit = m0.z; hit = Hit(m0.xy, instance_index, tri_base + ic.y, 0u, t_hit / lf); }
            if (ic.z != UINT_MAX) {
                vec4 bv3 = access_triangle_bounding_vertices(vo + 3u), bv4 = access_triangle_bounding_vertices(vo + 4u);
                vec3 m1 = rayTriangle(bv2.yzw, bv3.xyz, vec3(bv3.w, bv4.xy), t_ray, t_hit, true);
                if (m1.z != 0.0 && tri_base + ic.z != skip_tri) { t_hit = m1.z; hit = Hit(m1.xy, instance_index, tri_base + ic.z, 0u, t_hit / lf); }
            }
        } else {
            float d0 = rayBoxInv(bv0.xyz, vec3(bv0.w, bv1.xy), t_ray.origin, inv_dir, t_hit);
            float d1 = ic.z != UINT_MAX ? rayBoxInv(vec3(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, t_hit) : POW32;
            if (max(d0, d1) != POW32) { stack[sp] = d0 < d1 ? ic.z : ic.y; sp += 1u; }
            if (min(d0, d1) != POW32) { node = d0 < d1 ? ic.y : ic.z; continue; }
        }
        if (sp == 0u) break; sp -= 1u; node = stack[sp];
    }
    return hit;
}
Hit nearestTraverseInstanceBVH(Ray ray, uint skip_inst, uint skip_tri) {
    Hit hit = Hit(vec2(0.0), UINT_MAX, UINT_MAX, 0u, POW32); uint stack[16], sp = 0u, node = 0u;
    float room = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0) * exp2(-21.0);
    vec3 inv_dir = 1.0 / (ray.unit_direction + 1e-20);
    while (sp < 16u) {
        uint bo = node * BVH_INSTANCE_SIZE, vo = node * INSTANCE_BOUNDING_VERTICES_SIZE;
        uint ind = access_instance_bvh(bo), c0 = access_instance_bvh(bo + 1u), c1 = access_instance_bvh(bo + 2u);
        vec4 bv0 = access_instance_bounding_vertices(vo), bv1 = access_instance_bounding_vertices(vo + 1u), bv2 = access_instance_bounding_vertices(vo + 2u);
        float d0 = c0 != UINT_MAX_M1 ? rayBoxInv(bv0.xyz - room, vec3(bv0.w, bv1.xy) + room, ray.origin, inv_dir, hit.dist) : POW32;
        float d1 = (c1 != UINT_MAX && c1 != UINT_MAX_M1) ? rayBoxInv(vec3(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, hit.dist) : POW32;
        uint near_c = d0 < d1 ? c0 : c1, far_c = d0 < d1 ? c1 : c0;
        if (ind == 0u) {
            if (min(d0, d1) < hit.dist) hit = nearestTraverseTriangleBVH(near_c, ray, hit, near_c == skip_inst ? skip_tri : UINT_MAX);
            if (max(d0, d1) < hit.dist) hit = nearestTraverseTriangleBVH(far_c, ray, hit, far_c == skip_inst ? skip_tri : UINT_MAX);
        } else {
            if (max(d0, d1) != POW32) { stack[sp] = far_c; sp += 1u; }
            if (min(d0, d1) != POW32) { node = near_c; continue; }
        }
        if (sp == 0u) break; sp -= 1u; node = stack[sp];
    }
    return hit;
}
#endif

void main() {
    // Get texel position of screen
    ivec2 screen_pos = ivec2(gl_FragCoord.xy);
    // Row counted from the top, like the screen position of the WebGPU compute shader
    uint row = render_size.y - 1u - uint(screen_pos.y);
    // Subtract 1 to have 0 as invalid index
    uvec4 offset = texelFetch(texture_offset, screen_pos, 0);
    uint instance_index = offset.x - 1u;
    uint triangle_index = offset.y - 1u;

    vec2 screen_space = vec2(float(screen_pos.x), float(row)) / vec2(render_size) * vec2(2.0, -2.0) + vec2(-1.0, 1.0);
    vec3 view_direction = normalize(inv_view_matrix * vec3(screen_space, 1.0));

    if (instance_index == UINT_MAX && triangle_index == UINT_MAX) {
        vec3 env_color = vec3(0.0);
        if (environment_map_size.x > 1u && environment_map_size.y > 1u) {
            env_color = env_map_sample(view_direction, 0.0);
        } else {
            // If no environment map is present, use ambient color
            env_color = ambient;
        }
        // If there is no triangle render ambient color
        render_out = vec4(env_color, 1.0);
        return;
    }

    vec3 absolute_position = texelFetch(texture_absolute_position, screen_pos, 0).xyz;
    vec2 uv = uintBitsToFloat(offset.zw);
    vec3 uvw = vec3(uv, 1.0 - uv.x - uv.y);
    // Generate hit struct for rasterizer
    Hit init_hit = Hit(uvw.yz, instance_index, triangle_index, 0u, distance(absolute_position, camera_position));

    uint random_state = stream(hash(frame), uint(screen_pos.x) + render_size.x * row);
    // Generate sample
#if CLEAR_TEXELS
    vec3 ray_dir = normalize(absolute_position - camera_position), cur_pos = absolute_position, final_color = vec3(0.0);
    Hit cur_hit = init_hit; float transmittance = 1.0;
    for (uint steps = 0u, layer = 0u; steps < 64u && layer < 8u; steps++) {
        uint local_tri = cur_hit.triangle_index - access_instance_uint(cur_hit.instance_index * INSTANCE_UINT_SIZE) / TRIANGLE_SIZE;
        let_through = 1.0; bool passes = passesTexel(cur_hit.instance_index, local_tri, cur_hit.uv);
        float pass_share = passes ? let_through : 0.0, alpha = 1.0 - pass_share;
        if (alpha > 0.0) {
            layer++;
            SampledColor sampled_color = lightTrace(cur_hit, cur_pos, camera_position, random_state);
            random_state = sampled_color.random_state; final_color += transmittance * (layer == 8u ? 1.0 : alpha) * sampled_color.color;
        }
        transmittance *= pass_share;
        if (transmittance <= 1e-4 || layer >= 8u) break;
        cur_hit = nearestTraverseInstanceBVH(Ray(cur_pos, ray_dir), cur_hit.instance_index, cur_hit.triangle_index);
        if (cur_hit.instance_index == UINT_MAX) {
            final_color += transmittance * (environment_map_size.x > 1u && environment_map_size.y > 1u ? env_map_sample(ray_dir, 0.0) : ambient);
            break;
        }
        cur_pos += ray_dir * cur_hit.dist; cur_hit.dist = distance(cur_pos, camera_position);
    }
    render_out = vec4(final_color, 1.0);
#else
    SampledColor sampled_color = lightTrace(init_hit, absolute_position, camera_position, random_state);
    // Render to compute target
    render_out = vec4(sampled_color.color, 1.0);
#endif
}
