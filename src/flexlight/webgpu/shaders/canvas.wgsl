// const KERNEL_SIZE: u32 = 5u;
// const NUM_SAMPLES: u32 = KERNEL_SIZE * KERNEL_SIZE;

struct UniformUint {
    render_size: vec2<u32>,
    temporal_target: u32,
    temporal_max: u32,
    is_temporal: u32,

    samples: u32,
    max_reflections: u32,

    tonemapping_operator: u32,
    point_light_count: u32,
};

@group(0) @binding(0) var compute_out: texture_2d<f32>;
@group(0) @binding(1) var canvas_out: texture_storage_2d<rgba8unorm, write>;

@group(1) @binding(1) var<uniform> uniforms_uint: UniformUint;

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
    if (screen_pos.x >= uniforms_uint.render_size.x || screen_pos.y >= uniforms_uint.render_size.y) {
        return;
    }
    

    let center_texel: vec4<f32> = textureLoad(compute_out, screen_pos, 0);
    var median_color: vec3<f32> = center_texel.xyz;

    let alpha: f32 = center_texel.w;

    median_color = toned(median_color, uniforms_uint.tonemapping_operator);

    // Write the final color to canvas.
    textureStore(canvas_out, screen_pos, vec4<f32>(median_color, alpha));
}
