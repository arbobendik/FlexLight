// Albedo, pad | emissive, roughness | metallic, transmission, ior, pad | absorption, pad | specular tint and level |
// translucent, pad | sheen and its roughness | anisotropy, its rotation, pad | tangent, velvet | dispersion, coat, its
// roughness and IOR | coat tint, pad | coat normal, pad
// The tangent, which the hit writes, until then whether it is the UV map's over Blender's default
Material access_instance_material(uint index) {
    uint offset = index * 12u;
    vec4 m0 = texelFetch(instance_material, buffer_position(offset), 0);
    vec4 m1 = texelFetch(instance_material, buffer_position(offset + 1u), 0);
    vec4 m2 = texelFetch(instance_material, buffer_position(offset + 2u), 0);
    vec4 m3 = texelFetch(instance_material, buffer_position(offset + 3u), 0);
    vec4 m4 = texelFetch(instance_material, buffer_position(offset + 4u), 0);
    vec4 m5 = texelFetch(instance_material, buffer_position(offset + 5u), 0);
    vec4 m6 = texelFetch(instance_material, buffer_position(offset + 6u), 0);
    vec4 m7 = texelFetch(instance_material, buffer_position(offset + 7u), 0);
    vec4 m8 = texelFetch(instance_material, buffer_position(offset + 8u), 0);
    vec4 m9 = texelFetch(instance_material, buffer_position(offset + 9u), 0);
    vec4 m10 = texelFetch(instance_material, buffer_position(offset + 10u), 0);
    vec4 m11 = texelFetch(instance_material, buffer_position(offset + 11u), 0);
    // Without a translucent, sheen or anisotropic material in the scene, none, which compiles it out
    return Material(m0.xyz, m1.xyz, m1.w, m2.x, m2.y, m2.z, m3.xyz, m4.xyz, m4.w, TRANSLUCENT ? m5.xyz : vec3(0.0),
        SHEEN ? m6.xyz : vec3(0.0), m6.w, ANISOTROPY ? m7.x : 0.0, m7.y, m8.xyz, m8.w, m9.x, m9.y, m9.z, m9.w, m10.xyz,
        m11.xyz);
}
