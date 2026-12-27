// RasterRenderBindGroup
@group(0) @binding(0) var<storage, read> depth_buffer: array<u32>;
@group(0) @binding(1) var<storage, read_write> texture_offset: array<u32>;
@group(0) @binding(2) var texture_absolute_position: texture_storage_2d<rgba32float, write>;
@group(0) @binding(3) var texture_uv: texture_storage_2d<rg32float, write>;

// FRAGMENT SHADER ------------------------------------------------------------------------------------------------------------------------

@fragment
fn fragment(
    @location(0) absolute_position: vec3<f32>,
    @location(1) uv: vec2<f32>,
    @location(2) clip_space: vec3<f32>,
    @location(3) @interpolate(flat) instance_index: u32,
    @location(4) @interpolate(flat) triangle_index: u32
) -> @location(0) vec4<f32> {

    // Get canvas size
    let screen_space: vec2<f32> = (clip_space.xy / clip_space.z) * 0.5f + 0.5f;
    let coord: vec2<u32> = vec2<u32>(
        u32(f32(uniform_uint.render_size.x) * screen_space.x),
        u32(f32(uniform_uint.render_size.y)  * (1.0f - screen_space.y))
    );

    let buffer_index: u32 = coord.x + uniform_uint.render_size.x * coord.y;
    // Only save if texel is closer to camera then previously
    // let current_depth: u32 = u32(POW23M1 / (1.0f + exp(- clip_space.z * INV_255)));
    let current_depth: u32 = UINT_MAX - bitcast<u32>(clip_space.z); //POW23M1U - u32(POW23M1 / (1.0f + exp(- clip_space.z * INV_255)));

    if (current_depth == depth_buffer[buffer_index]) {
        // Save values for compute pass
        textureStore(texture_absolute_position, coord, vec4<f32>(absolute_position, 0.0f));
        textureStore(texture_uv, coord, vec4<f32>(uv, 0.0f, 0.0f));
        // Add 1 to have 0 as invalid index
        texture_offset[buffer_index * 2u] = instance_index + 1u;
        texture_offset[buffer_index * 2u + 1u] = triangle_index + 1u;
    }
    /*
    return vec4<f32>(f32(triangle_index % 3u) * 3.0f, f32(triangle_index % 5u) * 5.0f, f32(triangle_index % 7u) * 7.0f, 1.0f);
    */
    return vec4<f32>(1.0f);
}
