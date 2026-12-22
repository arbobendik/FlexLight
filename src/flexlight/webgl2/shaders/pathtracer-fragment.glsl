
// One more than the instance whose triangles' mean emission the draw is of in place of the image, 0 for the image
uniform uint emitting_instance;

vec3 calculatePointLightContrib(uint point_light_index) {
    Light point_light = light(point_light_index);
    return pointLightRadiance(point_light.color, point_light.intensity, point_light.variance);
}

// Fetch geometry and textured material of a triangle hit, transparent texels are skipped stochastically
Surface surfaceAt(Hit hit, vec3 origin, uint init_random_state) {
    // A point light's sphere at origin, as FlexKernels' light samples shade it: its radiance, facing out, the fields
    // they read
    if (hit.is_point_light == 1u) {
        Surface lamp;
        lamp.material.emissive = calculatePointLightContrib(hit.instance_index);
        lamp.smooth_n = normalize(origin - light(hit.instance_index).position);
        lamp.skip = false;
        lamp.random_state = init_random_state;
        return lamp;
    }
    uint random_state = init_random_state;
    bool skip_hit = false;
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
    vec3 offset_ray_target = origin - transform.shift;
    // Compute edge vectors
    vec3 edge1 = t[1] - t[0];
    vec3 edge2 = t[2] - t[0];

    vec3 geometry_n = normalize(cross(edge1, edge2));
    // Calculate barycentric coordinates
    vec3 geometry_uvw = vec3(1.0 - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y);
    // Interpolate smooth normal
    vec3 smooth_n = normalize(normals * geometry_uvw);
    float geometry_offset = geometryOffset(t[0], t[1], t[2], normals[0], normals[1], normals[2], geometry_n, geometry_uvw, offset_ray_target);
    // Interpolate final barycentric texture coordinates between UV's of the respective vertices
    vec2 barycentric = fract(mat3x2(t4.zw, t5.xy, t5.zw) * geometry_uvw);
    // Sample material
    Material material = access_instance_material(hit.instance_index);
    // Anisotropic materials' tangent, Blender's default in its object, transformed into the world as a normal, or
    // the UV map's, the triangle's made normal to the smooth normal
    if (material.anisotropy != 0.0 && material.tangent.x != 0.0) {
        material.tangent = normalMapTBN(t[0], t[1], t[2], t4.zw, t5.xy, t5.zw, smooth_n)[0];
    } else if (material.anisotropy != 0.0) {
        material.tangent = transpose(access_instance_transform(hit.instance_index * 2u + 1u).rotation)
            * radialTangent(hit.instance_index, mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x)) * geometry_uvw);
    }

    uint hit_instance_location = hit.instance_index * INSTANCE_UINT_SIZE;
    // Read material textures
    uint albedo_texture_id = access_instance_uint(hit_instance_location + 3u);
    if (albedo_texture_id != UINT_MAX) {
        vec4 albedo_data = textureSample(albedo_texture_id, barycentric) * INV_255;
        material.albedo = albedo_data.xyz;
        // Enable transparent textures
        // Yeild random value between 0 and 1 and update state
        Random transparancy_random_value = pcg(random_state);
        random_state = transparancy_random_value.state;
        if (1.0 - albedo_data.w > transparancy_random_value.value) {
            skip_hit = true;
        }
    }

    if (!skip_hit) {
        uint normal_texture_id = access_instance_uint(hit_instance_location + 4u);
        if (normal_texture_id != UINT_MAX) {
            vec2 uv0 = t4.zw;
            vec2 uv1 = t5.xy;
            vec2 uv2 = t5.zw;
            mat3 tbn = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
            vec3 normal_data = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0 - 1.0);
            normal_data.y = -normal_data.y;
            smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
        }

        uint emissive_texture_id = access_instance_uint(hit_instance_location + 5u);
        if (emissive_texture_id != UINT_MAX) {
            material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
        }

        uint roughness_texture_id = access_instance_uint(hit_instance_location + 6u);
        if (roughness_texture_id != UINT_MAX) {
            material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
        }

        uint metallic_texture_id = access_instance_uint(hit_instance_location + 7u);
        if (metallic_texture_id != UINT_MAX) {
            material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
        }
    }
    // Rays leave a translucent or rough transmitting surface from the hit, not lifted by the geometry offset
    bool passes = passesLight(material.roughness > 0.0 ? material.transmission : 0.0, material.translucent);
    return Surface(smooth_n, geometry_n, passes ? 0.0 : geometry_offset, material, skip_hit, random_state, 1.0, false,
        Medium(vec3(0.0), vec3(0.0), 0.0), UINT_MAX, vec3(0.0), 0u, 0u, false);
}

// Light let through along a shadow ray of length l: occluders of IOR 1 pass it straight through, layer by layer from the
// nearest, by FlexKernels' occluderTransmittance, as flex-cuda-pt's light sampling; any other occluder blocks it. Each
// layer lies beyond BIAS from the last, so the layers end with the length left
vec3 shadowTransmittance(Ray ray, float l) {
    if (!shadowTraverseInstanceBVH(ray, l, true, uvec2(UINT_MAX))) {
        return vec3(1.0);
    }
    vec3 transmitted = vec3(float(STRAIGHT_THROUGH));
    vec3 start = ray.origin;
    float left = l;
    while (any(greaterThan(transmitted, vec3(0.0)))) {
        Hit hit = traverseInstanceBVH(Ray(start, ray.unit_direction), false, left, Hit(vec2(0.0), UINT_MAX, UINT_MAX, 0u, 0.0));
        if (hit.instance_index == UINT_MAX) {
            return transmitted;
        }
        Surface surface = surfaceAt(hit, start, 0u);
        transmitted *= occluderTransmittance(ray.unit_direction, surface.smooth_n, surface.material, 1.0);
        start += ray.unit_direction * hit.distance;
        left -= hit.distance;
    }
    return transmitted;
}

void main() {
    uvec2 p = uvec2(gl_FragCoord.xy);
    // Mean emission r + g + b over each triangle of an instance with an emissive texture, by FlexKernels' meanEmission,
    // its triangle x + 2048 y, as the WebGPU path tracer's triangle_emissions
    if (emitting_instance > 0u) {
        uint location = (emitting_instance - 1u) * INSTANCE_UINT_SIZE;
        uint triangle = p.x + 2048u * p.y;
        emitting_texture = access_instance_uint(location + 5u);
        emitting_triangle = access_instance_uint(location) + triangle * TRIANGLE_SIZE;
        render_out = vec4(meanEmission_hook(access_instance_uint(location + 8u) + triangle, 0.0));
        return;
    }
    // The path tracer without ReSTIR: FlexKernels' initial pass, the pixel's row counted from the top, like the screen
    // position of the WebGPU compute shader
    pt_initial_hook(uvec3(p.x, uniforms_uint.render_size.y - 1u - p.y, 0u));
}
