
// Previous frame and count of frames it has accumulated
uniform sampler2D accumulated;
uniform float accumulation_count;
// Light BVH: header, nodes of four texels and trails, addressed as the triangles
uniform usampler2DArray light_tree;
// Luminance CDF of the environment map, rows with the marginal CDF in the last column, probabilities in the second channel
uniform sampler2D environment_cdf;

struct Intersect {
    vec2 uv;
    float dist;
};

Intersect moellerTrumbore(vec3 a, vec3 b, vec3 c, Ray ray, float l) {
    vec3 edge1 = b - a;
    vec3 edge2 = c - a;
    vec3 pvec = cross(ray.unit_direction, edge2);
    float det = dot(edge1, pvec);
    if (abs(det) < BIAS) {
        return Intersect(vec2(0.0, 0.0), 0.0);
    }
    float inv_det = 1.0 / det;
    vec3 tvec = ray.origin - a;
    float u = dot(tvec, pvec) * inv_det;
    if (u < BIAS || u > 1.0) {
        return Intersect(vec2(0.0, 0.0), 0.0);
    }
    vec3 qvec = cross(tvec, edge1);
    float v = dot(ray.unit_direction, qvec) * inv_det;
    float uv_sum = u + v;
    if (v < BIAS || uv_sum > 1.0) {
        return Intersect(vec2(0.0, 0.0), 0.0);
    }
    float s = dot(edge2, qvec) * inv_det;
    if (s <= l && s > BIAS) {
        return Intersect(vec2(u, v), s);
    } else {
        return Intersect(vec2(0.0, 0.0), 0.0);
    }
}

// Ray sphere intersection test.
float raySphere(vec3 center, float radius, Ray ray, float max_len) {
    vec3 L = center - ray.origin;
    float tca = dot(L, ray.unit_direction);

    float d2 = dot(L, L) - tca * tca;
    if (d2 > radius * radius) {
        return POW32;
    }

    float thc = sqrt(radius * radius - d2);
    float t0 = tca - thc;
    float t1 = tca + thc;

    if (t0 > BIAS && t0 < max_len) {
        return t0;
    }

    if (t1 > BIAS && t1 < max_len) {
        return t1;
    }

    return POW32;
}

// First triangle of an instance among the triangles of all prototypes
uint triangleOffset(uint instance_index) {
    return access_instance_uint(instance_index * INSTANCE_UINT_SIZE) / TRIANGLE_SIZE;
}

// Test for closest ray triangle intersection
Hit traverseTriangleBVH(uint instance_index, Ray ray, float max_len, Hit skip) {
    // Maximal distance a triangle can be away from the ray origin
    uint instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    Transform inverse_transform = access_instance_transform(instance_index * 2u + 1u);
    vec3 inverse_dir = inverse_transform.rotation * ray.unit_direction;
    float len_factor = length(inverse_dir);
    float len_factor_inv = 1.0 / len_factor;

    Ray t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        inverse_dir * len_factor_inv
    );

    uint triangle_offset = triangleOffset(instance_index);
    uint instance_bvh_offset = access_instance_uint(instance_uint_offset + 1u);
    uint instance_vertex_offset = access_instance_uint(instance_uint_offset + 2u);

    // Hit object
    // First element of vector is current closest intersection point
    Hit hit = Hit(vec2(0.0, 0.0), UINT_MAX, UINT_MAX, 0u, max_len);
    // Stack for BVH traversal
    uint stack[24];
    stack[0] = 0u;
    uint stack_index = 1u;

    while (stack_index > 0u && stack_index < 24u) {
        stack_index -= 1u;
        uint node_index = stack[stack_index];

        uint bvh_offset = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        uint vertex_offset = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        uvec3 indicator_and_children = access_triangle_bvh(bvh_offset).xyz;

        vec4 bv0 = access_triangle_bounding_vertices(vertex_offset);
        vec4 bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        vec4 bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);
        vec4 bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
        vec4 bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);

        if (indicator_and_children.x == 0u) {
            // Run Moeller-Trumbore algorithm for both triangles
            // Test if ray even intersects
            Intersect intersect0 = moellerTrumbore(bv0.xyz, vec3(bv0.w, bv1.xy), vec3(bv1.zw, bv2.x), t_ray, hit.distance * len_factor);
            if (intersect0.dist != 0.0 && !(instance_index == skip.instance_index
                && triangle_offset + indicator_and_children.y == skip.triangle_index)) {
                // Calculate intersection point
                hit.distance = intersect0.dist * len_factor_inv;
                hit.uv = intersect0.uv;
                hit.instance_index = instance_index;
                hit.triangle_index = triangle_offset + indicator_and_children.y;
            }

            if (indicator_and_children.z != UINT_MAX) {
                // Test if ray even intersects
                Intersect intersect1 = moellerTrumbore(bv2.yzw, bv3.xyz, vec3(bv3.w, bv4.xy), t_ray, hit.distance * len_factor);
                if (intersect1.dist != 0.0 && !(instance_index == skip.instance_index
                    && triangle_offset + indicator_and_children.z == skip.triangle_index)) {
                    // Calculate intersection point
                    hit.distance = intersect1.dist * len_factor_inv;
                    hit.uv = intersect1.uv;
                    hit.instance_index = instance_index;
                    hit.triangle_index = triangle_offset + indicator_and_children.z;
                }
            }

        } else {
            float dist0 = rayBoundingVolume(bv0.xyz, vec3(bv0.w, bv1.xy), t_ray, hit.distance * len_factor);
            float dist1 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoundingVolume(vec3(bv1.zw, bv2.x), bv2.yzw, t_ray, hit.distance * len_factor);
            }

            uint near_child = dist0 < dist1 ? indicator_and_children.y : indicator_and_children.z;
            uint far_child = dist0 < dist1 ? indicator_and_children.z : indicator_and_children.y;

            // If node is an AABB, push children to stack, furthest first
            if (max(dist0, dist1) != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (min(dist0, dist1) != POW32) {
                stack[stack_index] = near_child;
                stack_index += 1u;
            }
        }
    }
    // Return hit object
    return hit;
}

// Find closest intersection with instances and optionally point lights within max_len
// skip: the triangle a straight pass leaves by, which its continuing ray ignores; instance UINT_MAX for none
Hit traverseInstanceBVH(Ray ray, bool consider_point_lights, float max_len, Hit skip) {
    // Hit object
    // Maximal distance a triangle can be away from the ray origin is max_len at initialisation
    Hit hit = Hit(vec2(0.0, 0.0), UINT_MAX, UINT_MAX, 0u, max_len);
    // Stack for BVH traversal
    uint stack[16];
    stack[0] = 0u;
    uint stack_index = 1u;

    while (stack_index > 0u && stack_index < 16u) {
        stack_index -= 1u;
        uint node_index = stack[stack_index];
        uint bvh_offset = node_index * BVH_INSTANCE_SIZE;
        uint vertex_offset = node_index * INSTANCE_BOUNDING_VERTICES_SIZE;

        uint indicator = access_instance_bvh(bvh_offset);
        uint child0 = access_instance_bvh(bvh_offset + 1u);
        uint child1 = access_instance_bvh(bvh_offset + 2u);

        vec4 bv0 = access_instance_bounding_vertices(vertex_offset);
        vec4 bv1 = access_instance_bounding_vertices(vertex_offset + 1u);
        vec4 bv2 = access_instance_bounding_vertices(vertex_offset + 2u);

        float dist0 = POW32;
        float dist1 = POW32;
        if (child0 == UINT_MAX_M1 && consider_point_lights) {
            // Child 0 is a point light
            float light_dist = raySphere(bv0.xyz, bv0.w, ray, hit.distance);
            if (light_dist != POW32) {
                hit.distance = light_dist;
                hit.is_point_light = 1u;
                hit.instance_index = uint(bv1.y);
            }
        } else if (child0 != UINT_MAX_M1) {
            // Child 0 is an instance
            dist0 = rayBoundingVolume(bv0.xyz, vec3(bv0.w, bv1.xy), ray, hit.distance);
        }

        if (child1 == UINT_MAX_M1 && consider_point_lights) {
            // Child 1 is a point light
            float light_dist = raySphere(vec3(bv1.zw, bv2.x), bv2.y, ray, hit.distance);
            if (light_dist != POW32) {
                hit.distance = light_dist;
                hit.is_point_light = 1u;
                hit.instance_index = uint(bv2.w);
            }
        } else if (child0 != UINT_MAX && child1 != UINT_MAX_M1) {
            // Child 1 is an instance
            dist1 = rayBoundingVolume(vec3(bv1.zw, bv2.x), bv2.yzw, ray, hit.distance);
        }

        float dist_near = min(dist0, dist1);
        float dist_far = max(dist0, dist1);
        uint near_child = dist0 < dist1 ? child0 : child1;
        uint far_child = dist0 < dist1 ? child1 : child0;

        if (indicator == 0u) {
            // If node is an instance, test for intersection, closest first
            if (dist_near != POW32) {
                Hit new_hit = traverseTriangleBVH(near_child, ray, hit.distance, skip);
                if (new_hit.distance < hit.distance) {
                    hit = new_hit;
                }
            }
            if (dist_far != POW32 && dist_far < hit.distance) {
                Hit new_hit = traverseTriangleBVH(far_child, ray, hit.distance, skip);
                if (new_hit.distance < hit.distance) {
                    hit = new_hit;
                }
            }
        } else {
            // If node is an AABB, push children to stack, furthest first
            if (dist_far != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (dist_near != POW32) {
                stack[stack_index] = near_child;
                stack_index += 1u;
            }
        }
    }
    // Return hit object
    return hit;
}

// Blender's default tangent at the point p of the instance's prototype, as the WebGPU path tracer's radialTangent: radial
// about z through the middle of the prototype's bounds, those of its BVH's root, two triangles or two boxes
vec3 radialTangent(uint instance_index, vec3 p) {
    uint instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;
    uvec3 root = access_triangle_bvh(access_instance_uint(instance_uint_offset + 1u)).xyz;
    uint vertex_offset = access_instance_uint(instance_uint_offset + 2u);
    vec4 bv0 = access_triangle_bounding_vertices(vertex_offset);
    vec4 bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
    vec4 bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);
    vec4 bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
    vec4 bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
    // A box's two corners or a triangle's first two vertices, its third, then the second box or triangle
    vec3 low = min(bv0.xyz, vec3(bv0.w, bv1.xy));
    vec3 high = max(bv0.xyz, vec3(bv0.w, bv1.xy));
    if (root.x == 0u) low = min(low, vec3(bv1.zw, bv2.x)), high = max(high, vec3(bv1.zw, bv2.x));
    if (root.z != UINT_MAX && root.x == 0u) {
        low = min(low, min(bv2.yzw, min(bv3.xyz, vec3(bv3.w, bv4.xy))));
        high = max(high, max(bv2.yzw, max(bv3.xyz, vec3(bv3.w, bv4.xy))));
    } else if (root.z != UINT_MAX) {
        low = min(low, vec3(bv1.zw, bv2.x));
        high = max(high, bv2.yzw);
    }
    // A flat side's generated coordinate is its middle, as Blender's
    vec3 g = mix(vec3(0.5), (p - low) / (high - low), greaterThan(high, low));
    return vec3(0.5 - g.y, g.x - 0.5, 0.0);
}

uvec4 access_light_tree(uint index) {
    return texelFetch(light_tree, buffer_position(index), 0);
}

// Bounds of node n of the light BVH
LightBounds lightBounds(uint n) {
    uvec4 t0 = access_light_tree(1u + 4u * n);
    uvec4 t1 = access_light_tree(2u + 4u * n);
    uvec4 t2 = access_light_tree(3u + 4u * n);
    return LightBounds(uintBitsToFloat(t0.xyz), uintBitsToFloat(t1.xyz), uintBitsToFloat(t2.xyz), uintBitsToFloat(t0.w), uintBitsToFloat(t1.w));
}

// World space vertices of the triangle of instance_index at triangle_index of the prototype triangles
mat3 worldTriangle(uint instance_index, uint triangle_index) {
    vec4 t0 = access_triangle(triangle_index * TRIANGLE_SIZE);
    vec4 t1 = access_triangle(triangle_index * TRIANGLE_SIZE + 1u);
    vec4 t2 = access_triangle(triangle_index * TRIANGLE_SIZE + 2u);
    Transform transform = access_instance_transform(instance_index * 2u);
    return transform.rotation * mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x)) + mat3(transform.shift, transform.shift, transform.shift);
}

// Trail slot of a triangle hit or of a point light hit
uint lightSlot(Hit hit) {
    if (hit.is_point_light == 1u) {
        return access_light_tree(0u).z + hit.instance_index;
    }
    return access_instance_uint(hit.instance_index * INSTANCE_UINT_SIZE + 8u) + hit.triangle_index - triangleOffset(hit.instance_index);
}

vec3 hitPosition(Hit hit) {
    uint triangle_offset = hit.triangle_index * TRIANGLE_SIZE;
    vec4 t0 = access_triangle(triangle_offset);
    vec4 t1 = access_triangle(triangle_offset + 1u);
    vec4 t2 = access_triangle(triangle_offset + 2u);
    Transform transform = access_instance_transform(hit.instance_index * 2u);
    mat3 t = mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x));
    return transform.rotation * (t * vec3(1.0 - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y)) + transform.shift;
}

vec3 env_map_sample(vec3 dir) {
    float len = sqrt(dir.x * dir.x + dir.z * dir.z);
    float s = acos(dir.x / len);
    if (dir.z < 0.0) {
        s = 2.0 * PI - s;
    }

    s = s / (2.0 * PI);
    vec2 tex_coord = vec2(s, ((asin(dir.y) * -2.0 / PI) + 1.0) * 0.5);
    return textureLod(environment_map, tex_coord, 0.0).xyz * 255.0;
}

// Cell of the environment map's luminance CDF and the CDF's size, which FlexKernels samples the environment by
vec4 environmentCdf(uvec2 cell) {
    return texelFetch(environment_cdf, ivec2(cell), 0);
}

uvec2 environmentCdfSize() {
    return uvec2(textureSize(environment_cdf, 0));
}

// Camera and primary hit of a pixel in the current frame, its row p.y counted from the top
bool currentDomain(ivec2 p, inout Domain dom) {
    ivec2 texel = ivec2(p.x, int(uniforms_uint.render_size.y) - 1 - p.y);
    // Subtract 1 to have 0 as invalid index
    uvec4 offset = texelFetch(texture_offset, texel, 0);
    dom.x0 = uniforms_float.camera_position;
    dom.hit.instance_index = offset.x - 1u;
    if (dom.hit.instance_index == UINT_MAX) {
        // A raster miss, its instance UINT_MAX: the view ray from the camera, whose light FlexKernels takes from missed
        vec2 screen_space = vec2(p) / vec2(uniforms_uint.render_size) * vec2(2.0, -2.0) + vec2(-1.0, 1.0);
        dom.x1 = dom.x0 + normalize(uniforms_float.inv_view_matrix * vec3(screen_space, 1.0));
        return true;
    }
    dom.x1 = texelFetch(texture_absolute_position, texel, 0).xyz;
    vec2 uv = uintBitsToFloat(offset.zw);
    dom.hit = Hit(vec2(uv.y, 1.0 - uv.x - uv.y), offset.x - 1u, offset.y - 1u, 0u, distance(dom.x1, dom.x0));
    return true;
}

// FlexKernels' light of a primary miss: the environment along the view ray, or the ambient colour
vec3 missed(ivec2 p, Domain dom, float scale) {
    if (uniforms_uint.environment_map_size.x > 1u && uniforms_uint.environment_map_size.y > 1u) {
        return scale * env_map_sample(normalize(dom.x1 - dom.x0));
    }
    // If no environment map is present, use ambient color
    return scale * uniforms_float.ambient;
}

// FlexKernels' colour of a pixel, its samples summed, averaged with previous frames while the camera is still
void addColor(ivec2 p, vec4 color) {
    // Clamp color to 16 bit float
    // Maximal representable number in f16 is 65520
    vec3 final_color = clamp(color.xyz, vec3(-65519.0), vec3(65519.0));
    // Average with previous frames while camera is still, skip read on reset to not carry over invalid values
    if (accumulation_count > 0.0) {
        final_color = mix(texelFetch(accumulated, ivec2(gl_FragCoord.xy), 0).xyz, final_color, 1.0 / (accumulation_count + 1.0));
    }
    render_out = vec4(final_color, 1.0);
}

// The emissive texture and the triangle meanEmission samples, which lightEmission reads
uint emitting_texture;
uint emitting_triangle;

// FlexKernels' emission at a light's barycentric point uv, of its emissive texture alone, which has no back
vec3 lightEmission(uint index, vec2 uv, bool back) {
    if (back) {
        return vec3(0.0);
    }
    vec4 t4 = access_triangle(emitting_triangle + 4u);
    vec4 t5 = access_triangle(emitting_triangle + 5u);
    vec3 geometry_uvw = vec3(1.0 - uv.x - uv.y, uv);
    return textureSample(emitting_texture, fract(mat3x2(t4.zw, t5.xy, t5.zw) * geometry_uvw)).xyz * INV_255;
}

// The hooks taking FlexKernels' functions, defined after them
Surface surfaceAt(Hit hit, vec3 origin, uint init_random_state);
vec3 shadowTransmittance(Ray ray, float l);
vec3 calculatePointLightContrib(uint point_light_index);
