const PI: f32 = 3.141592653589793;
const BIAS: f32 = 0.0000152587890625;
// Mean share the neighbours' long and short averages differ by where their light changed with the scene, and its size in standard errors
const CHANGED_LIGHT: f32 = 0.05f;
const CHANGED_ERRORS: f32 = 3.0f;

/*
const YUV_MATRIX: mat3x3<f32> = mat3x3<f32>(
    0.299,      0.587,     0.114,
  - 0.14713,  - 0.28886,   0.436,
    0.615,    - 0.51499, - 0.10001
);
*/

@group(0) @binding(0) var compute_out: texture_2d_array<f32>;
@group(0) @binding(1) var shift_out_float: texture_2d_array<f32>;
@group(0) @binding(2) var shift_out_uint: texture_2d_array<u32>;
@group(0) @binding(3) var accumulated_float: texture_storage_2d_array<rgba32float, write>;
@group(0) @binding(4) var accumulated_uint: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(5) var canvas_in: texture_storage_2d<rgba32float, write>;

@group(1) @binding(0) var<uniform> uniforms_float: UniformFloat;
@group(1) @binding(1) var<uniform> uniforms_uint: UniformUint;
@group(1) @binding(2) var<storage, read> instance_transform: array<Transform>;
/*

var<workgroup> preload_data_float0: array<vec4<f32>, 81u>;
var<workgroup> preload_data_float1: array<vec4<f32>, 81u>;

var<workgroup> preload_data_uint0: array<vec4<u32>, 81u>;
var<workgroup> preload_data_uint1: array<vec4<u32>, 81u>;
var<workgroup> preload_data_uint2: array<vec4<u32>, 81u>;

*/


@compute
@workgroup_size(8, 8)
fn compute(
    @builtin(workgroup_id) workgroup_id : vec3<u32>,
    @builtin(local_invocation_id) local_invocation_id : vec3<u32>,
    @builtin(global_invocation_id) global_invocation_id : vec3<u32>,
    @builtin(local_invocation_index) local_invocation_index: u32,
    @builtin(num_workgroups) num_workgroups: vec3<u32>
) {

    var neighs: array<vec2<i32>, 9u> = array<vec2<i32>, 9u>(
        vec2<i32>(0, 0),
        vec2<i32>(1, 0), vec2<i32>(-1, 0),
        vec2<i32>(0, 1), vec2<i32>(0, -1),
        vec2<i32>(1, 1), vec2<i32>(-1, 1),
        vec2<i32>(1, -1), vec2<i32>(-1, -1)
    );
    /*
    // Preload all data required for workgroup
    if (local_invocation_id.x % 2u == 0u && local_invocation_id.y % 2u == 0u) {
        for(var i: u32 = 0u; i < 4u; i++) {
            let global_coord: vec2<u32> = global_invocation_id.xy + neighs[i];
            let neigh_coord: vec2<u32> = local_invocation_id.xy + neighs[i];
            let neigh_index: u32 = neigh_coord.y * 9u + neigh_coord.x;
            preload_data_float0[neigh_index] = textureLoad(shift_out_float, global_coord, 0, 0);
            preload_data_float1[neigh_index] = textureLoad(shift_out_float, global_coord, 1, 0);
            preload_data_uint0[neigh_index] = textureLoad(shift_out_uint, global_coord, 0, 0);
            preload_data_uint1[neigh_index] = textureLoad(shift_out_uint, global_coord, 1, 0);
            preload_data_uint2[neigh_index] = textureLoad(shift_out_uint, global_coord, 2, 0);
        }
    }
    // storageBarrier();
    // workgroupBarrier();
    */
    
    // Get texel position of screen
    let screen_pos: vec2<u32> = global_invocation_id.xy;
    if (screen_pos.x >= uniforms_uint.render_size.x || screen_pos.y >= uniforms_uint.render_size.y) {
        return;
    }



    // let is_pos = rel_position_cur.x != 0.0f || rel_position_cur.y != 0.0f || rel_position_cur.z != 0.0f;


    // Get current color and position.
    let color_cur: vec4<f32> = textureLoad(compute_out, screen_pos, 0, 0);
    let geometry_context: vec4<f32> = textureLoad(compute_out, screen_pos, 1, 0);
    // Current instance index is stored in the last channel of position
    var abs_position_cur: vec3<f32> = geometry_context.xyz;  

    // Exit if position is all zeros (no hit)
    let is_pos = abs_position_cur.x != 0.0f || abs_position_cur.y != 0.0f || abs_position_cur.z != 0.0f;
    /*
    if (!is_pos) {
        return;
    }
    */

    let instance_index: u32 = u32(geometry_context.w);
    // Calculate relative position
    let inverse_transform: Transform = instance_transform[instance_index * 2u + 1u];
    var rel_position_cur: vec3<f32> = inverse_transform.rotation * (abs_position_cur.xyz + inverse_transform.shift);




    

    // Map postion according to current camera positon and view matrix to clip space
    // Reproject position to jitter if temporal is enabled
    // let clip_space: vec3<f32> = uniforms_float.view_matrix_jitter * (abs_position_cur - uniforms_float.camera_position);
    // Project onto screen and shift origin to the corner
    // let screen_space: vec2<f32> = (clip_space.xy / clip_space.z) * 0.5 + 0.5;
    // Translate to texel value
    var fine_color_acc: vec4<f32> = vec4<f32>(0.0f);
    var fine_color_low_acc: vec4<f32> = vec4<f32>(0.0f);
    var coarse_color_acc: vec4<f32> = vec4<f32>(0.0f);
    var coarse_color_low_acc: vec4<f32> = vec4<f32>(0.0f);
    var rel_position_old: vec3<f32> = vec3<f32>(0.0f);
    var old_fine_count: f32 = 0.0f;
    var old_low_count: f32 = 0.0f;

    var sum: f32 = 0.0f;
    var unstable: u32 = 0u;
    var changed: u32 = 0u;
    // Number, sum and sum of squares of the neighbours' differences
    var differences: vec3<f32> = vec3<f32>(0.0f);

    if (is_pos) {
        for (var i: i32 = 0; i < 5; i++) {
            let neigh_coord: vec2<i32> = vec2<i32>(global_invocation_id.xy) + neighs[i];
            
            let shift_out_float_0: vec4<f32> = textureLoad(shift_out_float, neigh_coord, 0, 0);

            let shift_out_uint_0: vec4<u32> = textureLoad(shift_out_uint, neigh_coord, 0, 0);
            let shift_out_uint_1: vec4<u32> = textureLoad(shift_out_uint, neigh_coord, 1, 0);
            let shift_out_uint_2: vec4<u32> = textureLoad(shift_out_uint, neigh_coord, 2, 0);
            
            // Extract color values
            let fine_color_acc_i: vec4<f32> = vec4<f32>(unpack2x16float(shift_out_uint_0.x), unpack2x16float(shift_out_uint_0.y));
            let fine_color_low_acc_i: vec4<f32> = vec4<f32>(unpack2x16float(shift_out_uint_0.z), unpack2x16float(shift_out_uint_0.w));
            let coarse_color_acc_i: vec4<f32> = vec4<f32>(unpack2x16float(shift_out_uint_1.x), unpack2x16float(shift_out_uint_1.y));
            let coarse_color_low_acc_i: vec4<f32> = vec4<f32>(unpack2x16float(shift_out_uint_1.z), unpack2x16float(shift_out_uint_1.w));
            // Extract 3d position value
            let rel_position_old_i: vec3<f32> = shift_out_float_0.xyz;
            // let abs_position_old_i: vec3<f32> = shift_out_float_1.xyz;

            let old_temporal_target_i: u32 = shift_out_uint_2.x;
            let old_instance_index_i: u32 = shift_out_uint_2.y;
            let old_fine_count_i: u32 = shift_out_uint_2.z & 0xffffu;
            let old_low_count_i: u32 = shift_out_uint_2.z >> 16u;
            
            // If absolute position is all zeros then there is nothing to do
            let dist_i: f32 = distance(rel_position_cur, rel_position_old_i);
            let cur_depth_i: f32 = distance(rel_position_cur, inverse_transform.rotation * (uniforms_float.camera_position.xyz + inverse_transform.shift));
            let is_pos_i: bool = rel_position_old_i.x != 0.0f || rel_position_old_i.y != 0.0f || rel_position_old_i.z != 0.0f;

            if (
                // Still on the same instance
                (old_instance_index_i == instance_index
                // Pixel are close enough to each other
                && dist_i <= cur_depth_i * 8.0f / f32(uniforms_uint.render_size.x)
                // Pixel is from last frame
                && old_temporal_target_i == uniforms_uint.temporal_target)
                && is_pos_i
            ) {
                fine_color_acc += fine_color_acc_i;
                fine_color_low_acc += fine_color_low_acc_i;
                coarse_color_acc += coarse_color_acc_i;
                coarse_color_low_acc += coarse_color_low_acc_i;
                rel_position_old += rel_position_old_i;
                old_fine_count += f32(old_fine_count_i);
                old_low_count += f32(old_low_count_i);
                sum += 1.0f;
                // If center is a valid pixel only use center values
                if (i == 0) {
                    // Neighbours on any surface whose own two histories differ: chosen by the pixel's own, rare bright samples counted several times
                    for (var j: i32 = 1; j < 9; j++) {
                        let coord: vec2<i32> = neigh_coord + neighs[j];
                        let neigh: vec4<u32> = textureLoad(shift_out_uint, coord, 2, 0);
                        // A read outside the texture may return the center
                        if (neigh.x == uniforms_uint.temporal_target && all(coord >= vec2<i32>(0)) && all(coord < vec2<i32>(uniforms_uint.render_size))) {
                            // Long and short average of the light, the long one negative where the two histories differ
                            let light: vec2<f32> = unpack2x16float(neigh.w);
                            unstable += u32(light.x < 0.0f);
                            let difference: f32 = 2.0f * (light.y - abs(light.x)) / (light.y + abs(light.x) + BIAS);
                            changed += u32(abs(difference) > 1.0f);
                            differences += vec3<f32>(1.0f, difference, difference * difference);
                        }
                    }
                    break;
                }
            }
        }

        if (sum > 0.0f) {
            fine_color_acc /= sum;
            fine_color_low_acc /= sum;
            coarse_color_acc /= sum;
            coarse_color_low_acc /= sum;
            rel_position_old /= sum;
            old_fine_count /= sum;
            old_low_count /= sum;
        }
    }


    let croped_cur_color: vec4<f32> = min(color_cur, vec4<f32>(1.0f));

    var fine_color: vec4<f32> = color_cur;
    var fine_color_low: vec4<f32> = croped_cur_color;
    var fine_count: f32 = 1.0f;

    var coarse_color: vec4<f32> = color_cur;
    var coarse_color_low: vec4<f32> = croped_cur_color;
    var low_count: f32 = 1.0f;


    if (sum != 0.0f) {
        // Add color to total and increase counter by one
        fine_count = min(old_fine_count + 1.0f, uniforms_float.max_temporal_reproject);
        fine_color = mix(fine_color_acc, color_cur, 1.0f / fine_count);
        // The low colours choose for the neighbours, so their count runs on through a switch, or pixels would steer each other
        low_count = min(old_low_count + 1.0f, uniforms_float.max_temporal_reproject);
        fine_color_low = mix(fine_color_low_acc, croped_cur_color, 1.0f / low_count);

        rel_position_cur = mix(rel_position_old, rel_position_cur, 1.0f / fine_count);
        // abs_position_cur = mix(abs_position_old, abs_position_cur, 1.0f / f32(fine_count));

        let coarse_count: f32 = min(low_count, uniforms_float.max_temporal_reproject / 8.0f);
        coarse_color = mix(coarse_color_acc, color_cur, 1.0f / coarse_count);
        coarse_color_low = mix(coarse_color_low_acc, croped_cur_color, 1.0f / coarse_count);


        // If two neighbours are not stable enough, use the coarse color, the low one kept for its neighbours to see the change too.
        // Shortly after the scene changed one that differs by half is enough, or a mean beyond what their scatter explains:
        // mean^2 > e^2 * variance / n, variance = (n * squares - sum^2) / (n * (n - 1))
        let sum_squared: f32 = differences.y * differences.y;
        let light_changed: bool = changed > 0u || (abs(differences.y) > CHANGED_LIGHT * differences.x
            && sum_squared * (differences.x - 1.0f) > CHANGED_ERRORS * CHANGED_ERRORS * (differences.x * differences.z - sum_squared));
        if (unstable >= 2u || (uniforms_uint.scene_changed == 1u && light_changed)) {
            fine_color = coarse_color;
            fine_count = coarse_count;
        }
    }

    let low_variance_color_length: f32 = (length(fine_color_low) + length(coarse_color_low)) * 0.5f;
    let is_unstable: bool = is_pos && (
        dot(normalize(fine_color_low + BIAS), normalize(coarse_color_low + BIAS)) < cos(PI * 0.125)
        || abs(length(fine_color_low) - length(coarse_color_low)) > low_variance_color_length
    );
    
    // Write to accumulate buffer
    textureStore(accumulated_float, screen_pos, 0, vec4<f32>(rel_position_cur, 1.0f));


    textureStore(accumulated_uint, screen_pos, 0, vec4<u32>(
        pack2x16float(fine_color.xy), pack2x16float(fine_color.zw),
        pack2x16float(fine_color_low.xy), pack2x16float(fine_color_low.zw)
    ));

    textureStore(accumulated_uint, screen_pos, 1, vec4<u32>(
        pack2x16float(coarse_color.xy), pack2x16float(coarse_color.zw),
        pack2x16float(coarse_color_low.xy), pack2x16float(coarse_color_low.zw)
    ));

    textureStore(accumulated_uint, screen_pos, 2, vec4<u32>(
        (uniforms_uint.temporal_target + 1u) % uniforms_uint.temporal_max, instance_index,
        u32(fine_count) | (u32(low_count) << 16u), pack2x16float(vec2<f32>(select(1.0f, -1.0f, is_unstable), 1.0f)
            * vec2<f32>(dot(fine_color_low.xyz, vec3<f32>(1.0f)), dot(coarse_color_low.xyz, vec3<f32>(1.0f))))
    ));

    textureStore(canvas_in, screen_pos, vec4<f32>(fine_color.xyz, 1.0f));
}