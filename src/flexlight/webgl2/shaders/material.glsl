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
