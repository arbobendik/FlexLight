// DepthBindGroup
@group(0) @binding(0) var<storage, read_write> depth_buffer: array<atomic<u32>>;

// FRAGMENT SHADER ------------------------------------------------------------------------------------------------------------------------

@fragment
fn fragment(
    @location(0) absolute_position: vec3<f32>,
    @location(1) uv: vec2<f32>,
    @location(2) clip_space: vec3<f32>
) -> @location(0) vec4<f32> {

    // Get canvas size
    let screen_space: vec2<f32> = (clip_space.xy / clip_space.z) * 0.5 + 0.5;
    let coord: vec2<u32> = vec2<u32>(
        u32(f32(uniform_uint.render_size.x) * screen_space.x),
        u32(f32(uniform_uint.render_size.y)  * (1.0 - screen_space.y))
    );

    let buffer_index: u32 = coord.x + uniform_uint.render_size.x * coord.y;
    // Only save if texel is closer to camera then previously
    let current_depth: u32 = UINT_MAX - bitcast<u32>(clip_space.z); //POW23M1U - u32(POW23M1 / (1.0f + exp(- clip_space.z * INV_255)));
    // Store in texture
    atomicMax(&depth_buffer[buffer_index], current_depth);
    // Return meaningless value, as this shader is only used to populate the atomic depth buffer.
    return vec4<f32>(1.0f);
}
