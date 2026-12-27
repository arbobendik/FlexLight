// The vertex shader and its bindings the depth and the raster pass share, composed before the fragment shader of each
const TRIANGLE_SIZE: u32 = 6u;

const INSTANCE_UINT_SIZE: u32 = 9u;

const UINT_MAX: u32 = 4294967295u;

struct VertexOut {
    @builtin(position) pos: vec4<f32>,
    @location(0) absolute_position: vec3<f32>,
    @location(1) uv: vec2<f32>,
    @location(2) clip_space: vec3<f32>,
    @location(3) @interpolate(flat) instance_index: u32,
    @location(4) @interpolate(flat) triangle_index: u32,
};

// RasterGeometryBindGroup
@group(1) @binding(0) var triangles: texture_2d_array<f32>;

// RasterDynamicBindGroup
@group(2) @binding(0) var<uniform> uniform_float: UniformFloat;
@group(2) @binding(1) var<uniform> uniform_uint: UniformUint;
@group(2) @binding(2) var<storage, read> instance_uint: array<u32>;
@group(2) @binding(3) var<storage, read> instance_transform: array<Transform>;


fn access_triangle(index: u32) -> vec4<f32> {
    // Divide triangle index by 2048 * 2048 to get layer
    let layer: u32 = index >> 22u;
    // Get height of triangle
    let height: u32 = (index >> 11u) & 0x7FFu;
    // Get width of triangle
    let width: u32 = index & 0x7FFu;
    // Return triangle
    return textureLoad(triangles, vec2<u32>(width, height), layer, 0);
}

fn binary_search_instance(triangle_number: u32) -> u32 {
    var left: u32 = 0u;
    var right: u32 = arrayLength(&instance_uint) / INSTANCE_UINT_SIZE;
    while (left + 1u < right) {
        let mid: u32 = left + (right - left) / 2u;
        let start_number: u32 = instance_uint[mid * INSTANCE_UINT_SIZE + 8u];
        if (start_number <= triangle_number) {
            left = mid;
        } else {
            right = mid;
        }
    }
    return left;
}

@vertex
fn vertex(
    @builtin(vertex_index) global_vertex_index: u32,
    @builtin(instance_index) triangle_index: u32
) -> VertexOut {
    var out: VertexOut;
    let instance_index: u32 = binary_search_instance(triangle_index);
    // Add 1 to have 0 as invalid index
    out.instance_index = instance_index;

    // A transform that mirrors turns the winding round, so the corners come in the opposite order
    let mirrored: bool = determinant(instance_transform[instance_index * 2u].rotation) < 0.0f;
    let vertex_num: u32 = select(global_vertex_index % 3u, 2u - global_vertex_index % 3u, mirrored);

    let instance_uint_offset: u32 = instance_index * INSTANCE_UINT_SIZE;

    let triangle_instance_offset: u32 = instance_uint[instance_uint_offset];
    let triangle_index_offset: u32 = instance_uint[instance_uint_offset + 8u];
    let triangle_offset: u32 = triangle_instance_offset + (triangle_index - triangle_index_offset) * TRIANGLE_SIZE;
    // Add 1 to have 0 as invalid index
    out.triangle_index = triangle_offset / TRIANGLE_SIZE;

    var relative_position: vec3<f32>;
    // Set uv to vertex uv and let the vertex interpolation generate the values in between
    switch (vertex_num) {
        case 0u: {
            relative_position = access_triangle(triangle_offset).xyz;
            out.uv = vec2<f32>(1.0f, 0.0f);
        }
        case 1u: {
            relative_position = vec3<f32>(access_triangle(triangle_offset).w, access_triangle(triangle_offset + 1u).xy);
            out.uv = vec2<f32>(0.0f, 1.0f);
        }
        default: {
            relative_position = vec3<f32>(access_triangle(triangle_offset + 1u).zw, access_triangle(triangle_offset + 2u).x);
            out.uv = vec2<f32>(0.0f, 0.0f);
        }
    }

    // Trasform position
    let transform: Transform = instance_transform[instance_index * 2u];
    out.absolute_position = transform.rotation * relative_position + transform.shift;

    out.clip_space = uniform_float.view_matrix * (out.absolute_position - uniform_float.camera_position);
    // Set triangle position in clip space
    out.pos = vec4<f32>(out.clip_space.xy, 0.0, out.clip_space.z);
    return out;
}
