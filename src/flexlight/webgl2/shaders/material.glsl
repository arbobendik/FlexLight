// Albedo, pad | emissive, roughness | metallic, transmission, ior, pad | absorption, pad | specular tint and level |
// translucent, pad | sheen and its roughness | anisotropy, its rotation, pad | tangent, velvet | dispersion, coat, its
// roughness and IOR | coat tint, pad | coat normal, pad
// The tangent, which the hit writes, until then whether it is the UV map's over Blender's default
Material access_instance_material(uint index) {
    uint offset = index * 12u;
    vec4 m0 = texelFetch(instance_material, buffer_position(offset), 0);
    vec4 m1 = texelFetch(instance_material, buffer_position(offset + 1u), 0);
    vec4 m2 = texelFetch(instance_material, buffer_position(offset + 2u), 0);
    vec4 m3 = TRANSMISSION ? texelFetch(instance_material, buffer_position(offset + 3u), 0) : vec4(1.0);
    vec4 m4 = texelFetch(instance_material, buffer_position(offset + 4u), 0);
    vec4 m5 = TRANSLUCENT ? texelFetch(instance_material, buffer_position(offset + 5u), 0) : vec4(0.0);
    vec4 m6 = SHEEN ? texelFetch(instance_material, buffer_position(offset + 6u), 0) : vec4(0.0, 0.0, 0.0, 0.5);
    vec4 m7 = ANISOTROPY ? texelFetch(instance_material, buffer_position(offset + 7u), 0) : vec4(0.0);
    vec4 m8 = (ANISOTROPY || VELVET || TRANSMISSION) ? texelFetch(instance_material, buffer_position(offset + 8u), 0) : vec4(0.0);
    vec4 m9 = (DISPERSION || COAT) ? texelFetch(instance_material, buffer_position(offset + 9u), 0) : vec4(0.0, 0.0, 0.03, 1.5);
    vec4 m10 = COAT ? texelFetch(instance_material, buffer_position(offset + 10u), 0) : vec4(1.0);
    vec4 m11 = COAT ? texelFetch(instance_material, buffer_position(offset + 11u), 0) : vec4(0.0);
    // Without a lobe active in the scene, none, which compiles both its fetches and shading out
    return Material(m0.xyz, AREA_LIGHTS ? m1.xyz : vec3(0.0), m1.w, METALLIC ? m2.x : 0.0, TRANSMISSION ? m2.y : 0.0, m2.z, m3.xyz, m4.xyz, m4.w, m5.xyz,
        m6.xyz, m6.w, m7.x, m7.y, m8.xyz, VELVET ? m8.w : 0.0, DISPERSION ? m9.x : 0.0, COAT ? m9.y : 0.0, m9.z, m9.w, m10.xyz,
        m11.xyz);
}

// A point of an area light: its place, the light's smooth normal there, the area of its triangle, of the light's
// light.position.y triangles, its instance and triangle, and its barycentric coordinates
struct AreaPoint {
    vec3 position;
    vec3 smooth_n;
    float area;
    uvec2 target;
    vec2 uv;
};

// Drawn uniformly over one of the light's triangles, each as likely
AreaPoint sampleAreaLight(Light light, inout uint random_state) {
    uint instance_id = uint(light.position.x);
    float triangle_count = light.position.y;

    Random random_triangle = pcg(random_state);
    random_state = random_triangle.state;

    uint triangle_instance_offset = access_instance_uint(instance_id * INSTANCE_UINT_SIZE);

    // Choose random triangle from instance
    uvec2 target = uvec2(instance_id, uint(random_triangle.value * triangle_count));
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
    float light_area = max(length(edge_cross) * 0.5, BIAS);

    return AreaPoint(light_position, light_smooth_n, light_area, target, u);
}
