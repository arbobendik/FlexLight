
// Previous frame and count of frames it has accumulated
uniform sampler2D accumulated;
uniform float accumulation_count;
// Luminance CDF of the environment map, rows with the marginal CDF in the last column, probabilities in the second channel
uniform sampler2D environment_cdf;

// Ray sphere intersection test, where the ray enters it, or if inside where a ray that starts in it leaves it
float raySphere(vec3 center, float radius, Ray ray, float max_len, bool inside) {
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

    if (inside && t1 > BIAS && t1 < max_len) {
        return t1;
    }

    return POW32;
}

// Test for closest ray triangle intersection
Hit traverseTriangleBVH(uint instance_index, Ray ray, float max_len) {
    // Maximal distance a triangle can be away from the ray origin
    uint instance_uint_offset = instance_index * INSTANCE_UINT_SIZE;

    Transform inverse_transform = access_instance_transform(instance_index * 2u + 1u);
    vec3 inverse_dir = inverse_transform.rotation * ray.unit_direction;
    float len_factor = length(inverse_dir);
    float len_factor_inv = 1.0 / len_factor;

    Ray t_ray = Ray(
        inverse_transform.rotation * (ray.origin + inverse_transform.shift),
        inverse_dir * len_factor_inv + 1e-20 // No part is 0 => no 0 * infinity in the boxes' test
    );
    vec3 inv_dir = 1.0 / t_ray.unit_direction;

    uint triangle_base = access_instance_uint(instance_uint_offset) / TRIANGLE_SIZE;
    uint instance_bvh_offset = access_instance_uint(instance_uint_offset + 1u);
    uint instance_vertex_offset = access_instance_uint(instance_uint_offset + 2u);

    // Hit object; t_hit tracks closest hit in object space and converts back once after traversal
    Hit hit = Hit(vec2(0.0, 0.0), UINT_MAX, UINT_MAX, 0u, max_len);
    float t_hit = max_len * len_factor;
    // Stack for BVH traversal
    uint stack[24];
    uint stack_index = 0u;
    uint node_index = 0u;

    while (stack_index < 24u) {
        uint bvh_offset = instance_bvh_offset + node_index * BVH_TRIANGLE_SIZE;
        uint vertex_offset = instance_vertex_offset + node_index * TRIANGLE_BOUNDING_VERTICES_SIZE;

        uvec3 indicator_and_children = access_triangle_bvh(bvh_offset).xyz;

        vec4 bv0 = access_triangle_bounding_vertices(vertex_offset);
        vec4 bv1 = access_triangle_bounding_vertices(vertex_offset + 1u);
        vec4 bv2 = access_triangle_bounding_vertices(vertex_offset + 2u);

        if (indicator_and_children.x == 0u) {
            // Run Moeller-Trumbore algorithm for both triangles
            // Test if ray even intersects
            vec3 intersect0 = rayTriangle(bv0.xyz, vec3(bv0.w, bv1.xy), vec3(bv1.zw, bv2.x), t_ray, t_hit, true);
            if (intersect0.z != 0.0) {
                // Calculate intersection point
                t_hit = intersect0.z;
                hit.uv = intersect0.xy;
                hit.instance_index = instance_index;
                hit.triangle_index = triangle_base + indicator_and_children.y;
            }

            if (indicator_and_children.z != UINT_MAX) {
                vec4 bv3 = access_triangle_bounding_vertices(vertex_offset + 3u);
                vec4 bv4 = access_triangle_bounding_vertices(vertex_offset + 4u);
                // Test if ray even intersects
                vec3 intersect1 = rayTriangle(bv2.yzw, bv3.xyz, vec3(bv3.w, bv4.xy), t_ray, t_hit, true);
                if (intersect1.z != 0.0) {
                    // Calculate intersection point
                    t_hit = intersect1.z;
                    hit.uv = intersect1.xy;
                    hit.instance_index = instance_index;
                    hit.triangle_index = triangle_base + indicator_and_children.z;
                }
            }

        } else {
            float dist0 = rayBoxInv(bv0.xyz, vec3(bv0.w, bv1.xy), t_ray.origin, inv_dir, t_hit);
            float dist1 = POW32;
            if (indicator_and_children.z != UINT_MAX) {
                dist1 = rayBoxInv(vec3(bv1.zw, bv2.x), bv2.yzw, t_ray.origin, inv_dir, t_hit);
            }

            uint near_child = dist0 < dist1 ? indicator_and_children.y : indicator_and_children.z;
            uint far_child = dist0 < dist1 ? indicator_and_children.z : indicator_and_children.y;

            // If node is an AABB, push the further child to stack and go on with the nearer one
            if (max(dist0, dist1) != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (min(dist0, dist1) != POW32) {
                node_index = near_child;
                continue;
            }
        }
        if (stack_index == 0u) break;
        stack_index -= 1u;
        node_index = stack[stack_index];
    }
    if (hit.instance_index != UINT_MAX) {
        hit.dist = t_hit * len_factor_inv;
    }
    // Return hit object
    return hit;
}

// Find closest intersection with instances and optionally point lights
// passed: the lamp the ray goes on from, which it met where it entered it, as it meets every further one; UINT_MAX for none
Hit traverseInstanceBVH(Ray ray, bool consider_point_lights, uint passed) {
    // Hit object
    // Maximal distance a triangle can be away from the ray origin is POW32 at initialisation
    Hit hit = Hit(vec2(0.0, 0.0), UINT_MAX, UINT_MAX, 0u, POW32);
    // Stack for BVH traversal
    uint stack[16];
    uint stack_index = 0u;
    uint node_index = 0u;
    float room = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0) * exp2(-21.0);
    vec3 inv_dir = 1.0 / (ray.unit_direction + 1e-20);

    while (stack_index < 16u) {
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
        if (child0 == UINT_MAX_M1 && consider_point_lights && uint(bv1.y) != passed) {
            // Child 0 is a point light
            float light_dist = raySphere(bv0.xyz, bv0.w, ray, hit.dist, passed == UINT_MAX);
            if (light_dist != POW32) {
                hit.dist = light_dist;
                hit.is_point_light = 1u;
                hit.instance_index = uint(bv1.y);
            }
        } else if (child0 != UINT_MAX_M1) {
            // Child 0 is an instance
            dist0 = rayBoxInv(bv0.xyz - room, vec3(bv0.w, bv1.xy) + room, ray.origin, inv_dir, hit.dist);
        }

        if (child1 == UINT_MAX_M1 && consider_point_lights && uint(bv2.w) != passed) {
            // Child 1 is a point light
            float light_dist = raySphere(vec3(bv1.zw, bv2.x), bv2.y, ray, hit.dist, passed == UINT_MAX);
            if (light_dist != POW32) {
                hit.dist = light_dist;
                hit.is_point_light = 1u;
                hit.instance_index = uint(bv2.w);
            }
        } else if (child1 != UINT_MAX && child1 != UINT_MAX_M1) {
            // Child 1 is an instance
            dist1 = rayBoxInv(vec3(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, hit.dist);
        }

        float dist_near = min(dist0, dist1);
        float dist_far = max(dist0, dist1);
        uint near_child = dist0 < dist1 ? child0 : child1;
        uint far_child = dist0 < dist1 ? child1 : child0;

        if (indicator == 0u) {
            // If node is an instance, test for intersection, closest first
            if (dist_near != POW32) {
                Hit new_hit = traverseTriangleBVH(near_child, ray, hit.dist);
                if (new_hit.dist < hit.dist) {
                    hit = new_hit;
                }
            }
            if (dist_far != POW32 && dist_far < hit.dist) {
                Hit new_hit = traverseTriangleBVH(far_child, ray, hit.dist);
                if (new_hit.dist < hit.dist) {
                    hit = new_hit;
                }
            }
        } else {
            // If node is an AABB, push the further child to stack and go on with the nearer one
            if (dist_far != POW32) {
                stack[stack_index] = far_child;
                stack_index += 1u;
            }
            if (dist_near != POW32) {
                node_index = near_child;
                continue;
            }
        }
        if (stack_index == 0u) break;
        stack_index -= 1u;
        node_index = stack[stack_index];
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

struct SampledColor {
    vec3 color;
    uint random_state;
};

// Density per solid angle of light sampling meeting a point at distance d on a triangle of area A of an emitter of n
// triangles, its cosine cos_l there, as reservoirSample draws a candidate: a triangle uniformly, a point uniformly
// on it; 0 for an emitter among no lights
// => p_light = d^2 / (A * n * cos_l)
float lightDensity(uint instance_index, float area, float d, float cos_l) {
    for (uint i = 0u; i < light_count; i++) {
        Light light = access_light(i + 1u);
        if (light.is_area_light == 1.0 && uint(light.position.x) == instance_index) {
            return d * d / max(area * light.position.y * cos_l, BIAS);
        }
    }
    return 0.0;
}

#if EMISSIVE_TEX
// What the point uv of an emitter's triangle shines with: its emissive texture's texel, else color
vec3 emissionAt(uvec2 target, vec2 uv, vec3 color) {
    uint instance_uint_offset = target.x * INSTANCE_UINT_SIZE;
    uint emissive_texture_id = access_instance_uint(instance_uint_offset + 5u);
    if (emissive_texture_id == UINT_MAX) return color;
    uint triangle_offset = access_instance_uint(instance_uint_offset) + target.y * TRIANGLE_SIZE;
    vec4 t4 = access_triangle(triangle_offset + 4u);
    vec4 t5 = access_triangle(triangle_offset + 5u);
    return textureSample(emissive_texture_id, fract(mat3x2(t4.zw, t5.xy, t5.zw) * vec3(1.0 - uv.x - uv.y, uv))).xyz * INV_255;
}

#endif
// A bump of an opaque surface stands for the relief it paints, as in FlexKernels' walk: a V groove whose one side has the painted
// normal m, the other m' = G - m, G = 2 (m.g) g about the mesh's normal g. RELIEF: an instance has a normal map
// The groove met: G toward the view, the height on the side m = smooth_n, from 0 at the bottom to 1 on top, 0 without a groove
vec3 relief_n = vec3(0.0);
float relief_height = 0.0;
// The vertices a path has at most with its passes through lamps and clear texels, but where its bounces are more
const uint LAST_VERTEX = 30u;
// Past so many sides roulette ends a path by the share it still carries, and past so many it leaves straight
const uint RELIEF_BOUNCES = 32u;
const uint RELIEF_MOST = 1024u;
const float LEAST_NORMAL = 1.17549435e-38;

// How far up the other side a ray off the side m along d meets it: s' = s (m.d) / -(m'.d), 0 where it leaves
float reliefAhead(vec3 m, vec3 d) {
    float toward = dot(m, d) - dot(relief_n, d);
    float ahead = relief_height * max(dot(m, d), 0.0) / max(toward, LEAST_NORMAL);
    return toward > 0.0 && ahead <= 1.0 ? max(ahead, LEAST_NORMAL) : 0.0;
}

// Whether light along d of the side m is stopped by the other side
bool reliefStops(vec3 m, vec3 d) {
    float along = dot(m, d);
    return RELIEF && relief_height != 0.0 && dot(relief_n, d) <= min((1.0 - relief_height) * along, along);
}

// The start a ray toward point leaves the surface by: lifted by the geometry offset along the smooth normal,
// translucent and transmitting surfaces to the side of the face the point lies on
vec3 liftedStart(vec3 origin, vec3 smooth_n, vec3 geometry_n, float geometry_offset, Material material, vec3 point) {
    float side = (TRANSMISSION || TRANSLUCENT) && passesLight(material.roughness > 0.0 ? material.transmission : 0.0, material.translucent) ? sign(dot(geometry_n, point - origin)) : 1.0;
    // Off a groove along the mesh's normal, as its sides stand for what is finer than the face
    return origin + geometry_offset * side * (RELIEF && relief_height != 0.0 ? normalize(relief_n) : smooth_n);
}

// sigma_a = -ln(absorption) of a glass, by Beer's law e^(-sigma_a * d) through d of it
vec3 glassExtinction(Material material) {
    return - log(max(material.absorption, vec3(BIAS)));
}

// One triangle hit along a straight-through shadow ray; updates medium and returns geometric normal (0 if blocked)
vec3 shadowHit(uint instance_index, uint local_tri, vec2 uv, vec3 dir, float dist, inout vec3 transmitted, inout vec3 medium) {
    Material material = access_instance_material(instance_index);
    uint loc = instance_index * INSTANCE_UINT_SIZE, albedo_texture_id = access_instance_uint(loc + 3u);
    if (material.ior != 1.0) {
#if CLEAR_TEXELS
        if (albedo_texture_id == UINT_MAX) return vec3(0.0);
#else
        return vec3(0.0);
#endif
    }
    bool encloses = material.tangent.y > 0.0 && material.transmission > 0.0;
    uint tri_off = access_instance_uint(loc) + local_tri * TRIANGLE_SIZE;
    vec3 uvw = vec3(1.0 - uv.x - uv.y, uv.x, uv.y), smooth_n = - dir;
    vec4 t0 = access_triangle(tri_off), t1 = access_triangle(tri_off + 1u), t2 = access_triangle(tri_off + 2u);
    Transform tr = access_instance_transform(instance_index * 2u);
    mat3 t = tr.rotation * mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x));
    vec3 geom_n = normalize(cross(t[1] - t[0], t[2] - t[0])) * (determinant(tr.rotation) < 0.0 ? -1.0 : 1.0);
    vec2 bary = vec2(0.0);
    if (albedo_texture_id != UINT_MAX || METALLIC_TEX || (RELIEF && (COAT || SHEEN))) {
        vec4 t4 = access_triangle(tri_off + 4u), t5 = access_triangle(tri_off + 5u);
        bary = fract(mat3x2(t4.zw, t5.xy, t5.zw) * uvw);
    }
    float coverage = 1.0;
    if (albedo_texture_id != UINT_MAX) {
        vec4 albedo_data = textureSample(albedo_texture_id, bary) * INV_255;
        material.albedo = albedo_data.xyz;
#if CLEAR_TEXELS
        coverage = albedo_data.w;
#endif
    }
    if (METALLIC_TEX) { uint met_id = access_instance_uint(loc + 7u); if (met_id != UINT_MAX) material.metallic = textureSample(met_id, bary).x * INV_255; }
    if (COAT || SHEEN) {
        vec4 t3 = access_triangle(tri_off + 3u), t4 = access_triangle(tri_off + 4u);
        mat3 normals = transpose(access_instance_transform(instance_index * 2u + 1u).rotation) * mat3(t2.yzw, t3.xyz, vec3(t3.w, t4.xy));
        smooth_n = normalize(normals * uvw);
        if (RELIEF) {
            uint norm_id = access_instance_uint(loc + 4u);
            if (norm_id != UINT_MAX) { vec4 t5 = access_triangle(tri_off + 5u); smooth_n = normalize(tangentToWorldNormalMap(normalize(textureSample(norm_id, bary).xyz * INV_255 * 2.0 - 1.0), normalMapTBN(t[0], t[1], t[2], t4.zw, t5.xy, t5.zw, smooth_n))); }
        }
    }
    if (TRANSMISSION) {
        bool enters = dot(dir, geom_n) < 0.0;
        vec3 own = encloses ? glassExtinction(material) : vec3(0.0), seg = encloses && !enters ? own : medium;
        if (seg != vec3(0.0)) transmitted *= exp(- seg * dist);
        if (encloses) medium = enters ? own : vec3(0.0);
    }
    transmitted *= occluderTransmittance(dir, smooth_n, material, coverage);
    return transmitted == vec3(0.0) ? vec3(0.0) : geom_n;
}

#if STRAIGHT_THROUGH
// Inclusive watertight ray-triangle intersection (Woop/Benthin/Wald 2013) with zero edge overlap; nearest-hit walk deduplicates shared edges/vertices
float edgeFn(vec2 p, vec2 q, vec3 p3, vec3 q3) {
    bool lt = p3.x != q3.x ? p3.x < q3.x : (p3.y != q3.y ? p3.y < q3.y : p3.z < q3.z);
    return lt ? q.x * p.y - q.y * p.x : -(p.x * q.y - p.y * q.x);
}

vec3 rayTriangleExact(vec3 a, vec3 b, vec3 c, vec3 orig, vec3 dir, float l) {
    vec3 ad = abs(dir), A = a - orig, B = b - orig, C = c - orig, D = dir;
    if (ad.x > ad.y && ad.x > ad.z) { A = A.yzx; B = B.yzx; C = C.yzx; D = D.yzx; }
    else if (ad.y > ad.z) { A = A.zxy; B = B.zxy; C = C.zxy; D = D.zxy; }
    float sz = 1.0 / D.z, sx = D.x * sz, sy = D.y * sz;
    vec2 pa = A.xy - vec2(sx, sy) * A.z, pb = B.xy - vec2(sx, sy) * B.z, pc = C.xy - vec2(sx, sy) * C.z;
    float U = edgeFn(pb, pc, b, c), V = edgeFn(pc, pa, c, a), W = edgeFn(pa, pb, a, b);
    if ((U < 0.0 || V < 0.0 || W < 0.0) && (U > 0.0 || V > 0.0 || W > 0.0)) return vec3(0.0);
    float det = U + V + W;
    if (det == 0.0) return vec3(0.0);
    float inv_det = 1.0 / det, s = (U * A.z + V * B.z + W * C.z) * sz * inv_det;
    return s <= l && s > BIAS ? vec3(V * inv_det, W * inv_det, s) : vec3(0.0);
}

// Nearest triangle hit in one instance for straight-through shadow walk, skipping target triangle
Hit shadowNearestTriangleBVH(uint instance_index, Ray ray, float max_len, uvec2 skip) {
    uint loc = instance_index * INSTANCE_UINT_SIZE, bvh_base = access_instance_uint(loc + 1u), vtx_base = access_instance_uint(loc + 2u), stack[24], sp = 0u, node = 0u;
    Transform inv = access_instance_transform(instance_index * 2u + 1u);
    vec3 inv_d = inv.rotation * ray.unit_direction;
    float lf = length(inv_d), t_hit = max_len * lf;
    vec3 orig = inv.rotation * (ray.origin + inv.shift), dir = inv_d / lf, inv_dir = 1.0 / (dir + 1e-20);
    Hit hit = Hit(vec2(0.0), UINT_MAX, UINT_MAX, 0u, max_len);
    while (sp < 24u) {
        uvec3 ic = access_triangle_bvh(bvh_base + node * BVH_TRIANGLE_SIZE).xyz;
        uint vo = vtx_base + node * TRIANGLE_BOUNDING_VERTICES_SIZE;
        vec4 bv0 = access_triangle_bounding_vertices(vo), bv1 = access_triangle_bounding_vertices(vo + 1u), bv2 = access_triangle_bounding_vertices(vo + 2u);
        if (ic.x == 0u) {
            for (int k = 0; k < 2; k++) {
                uint tri = k == 0 ? ic.y : ic.z;
                if (tri == UINT_MAX || all(equal(uvec2(instance_index, tri), skip))) continue;
                vec3 a = bv0.xyz, b = vec3(bv0.w, bv1.xy), c = vec3(bv1.zw, bv2.x);
                if (k == 1) { vec4 bv3 = access_triangle_bounding_vertices(vo + 3u), bv4 = access_triangle_bounding_vertices(vo + 4u); a = bv2.yzw; b = bv3.xyz; c = vec3(bv3.w, bv4.xy); }
                vec3 met = rayTriangleExact(a, b, c, orig, dir, t_hit);
                if (met.z != 0.0) { t_hit = met.z; hit = Hit(met.xy, instance_index, tri, 0u, max_len); }
            }
        } else {
            float d0 = rayBoxInv(bv0.xyz, vec3(bv0.w, bv1.xy), orig, inv_dir, t_hit);
            float d1 = ic.z != UINT_MAX ? rayBoxInv(vec3(bv1.zw, bv2.x), bv2.yzw, orig, inv_dir, t_hit) : POW32;
            if (max(d0, d1) != POW32) stack[sp++] = d0 < d1 ? ic.z : ic.y;
            if (min(d0, d1) != POW32) { node = d0 < d1 ? ic.y : ic.z; continue; }
        }
        if (sp == 0u) break;
        node = stack[--sp];
    }
    if (hit.instance_index != UINT_MAX) hit.dist = t_hit / lf;
    return hit;
}

// Nearest instance hit along a straight-through shadow ray up to max_len, skipping target triangle
Hit shadowNearestInstanceBVH(Ray ray, float max_len, uvec2 skip) {
    Hit hit = Hit(vec2(0.0), UINT_MAX, UINT_MAX, 0u, max_len);
    uint stack[16], sp = 0u, node = 0u;
    float room = max(max(max(abs(ray.origin.x), abs(ray.origin.y)), abs(ray.origin.z)), 2048.0) * exp2(-21.0);
    vec3 inv_dir = 1.0 / (ray.unit_direction + 1e-20);
    while (sp < 16u) {
        uint bo = node * BVH_INSTANCE_SIZE, vo = node * INSTANCE_BOUNDING_VERTICES_SIZE;
        uint ind = access_instance_bvh(bo), c0 = access_instance_bvh(bo + 1u), c1 = access_instance_bvh(bo + 2u);
        vec4 bv0 = access_instance_bounding_vertices(vo), bv1 = access_instance_bounding_vertices(vo + 1u), bv2 = access_instance_bounding_vertices(vo + 2u);
        float d0 = c0 != UINT_MAX_M1 ? rayBoxInv(bv0.xyz - room, vec3(bv0.w, bv1.xy) + room, ray.origin, inv_dir, hit.dist) : POW32;
        float d1 = c1 != UINT_MAX && c1 != UINT_MAX_M1 ? rayBoxInv(vec3(bv1.zw, bv2.x) - room, bv2.yzw + room, ray.origin, inv_dir, hit.dist) : POW32;
        float dn = min(d0, d1), df = max(d0, d1);
        uint near_c = d0 < d1 ? c0 : c1, far_c = d0 < d1 ? c1 : c0;
        if (ind == 0u) {
            if (dn != POW32) { Hit nh = shadowNearestTriangleBVH(near_c, ray, hit.dist, skip); if (nh.instance_index != UINT_MAX && (hit.instance_index == UINT_MAX || nh.dist < hit.dist)) hit = nh; }
            if (df != POW32 && df < hit.dist) { Hit nh = shadowNearestTriangleBVH(far_c, ray, hit.dist, skip); if (nh.instance_index != UINT_MAX && (hit.instance_index == UINT_MAX || nh.dist < hit.dist)) hit = nh; }
        } else {
            if (df != POW32) stack[sp++] = far_c;
            if (dn != POW32) { node = near_c; continue; }
        }
        if (sp == 0u) break;
        node = stack[--sp];
    }
    return hit;
}
#endif

// Light let through along a shadow ray of length l: opaque fast path, or layer-by-layer straight-through transmittance
vec3 shadowTransmittance(Ray ray, float l, vec3 extinction, uvec2 skip) {
    if (!shadowTraverseInstanceBVH(ray, l, true, skip)) {
        vec3 att = TRANSMISSION && extinction != vec3(0.0) && l < POW32 ? exp(- extinction * l) : vec3(1.0);
#if CLEAR_TEXELS
        return let_through * att;
#else
        return att;
#endif
    }
#if STRAIGHT_THROUGH
    vec3 transmitted = vec3(1.0), medium = extinction, start = ray.origin;
    float left = l;
    for (int step = 0; step < 64; step++) {
        Hit hit = shadowNearestInstanceBVH(Ray(start, ray.unit_direction), left, skip);
        if (hit.instance_index == UINT_MAX) return transmitted * (TRANSMISSION && medium != vec3(0.0) && left < POW32 ? exp(- medium * left) : vec3(1.0));
        vec3 geom_n = shadowHit(hit.instance_index, hit.triangle_index, hit.uv, ray.unit_direction, hit.dist, transmitted, medium);
        if (geom_n == vec3(0.0)) return vec3(0.0);
        vec3 p = start + ray.unit_direction * hit.dist;
        float step_dist = hit.dist + roundingLift(p, hit.dist) / max(abs(dot(ray.unit_direction, geom_n)), 0.05);
        start += ray.unit_direction * step_dist;
        if (l < POW32) { left -= step_dist; if (left <= BIAS) return transmitted; }
    }
    return transmitted;
#else
    return vec3(0.0);
#endif
}

// Attenuation of surface emission through overlying sheen and coat layers toward view direction v
vec3 emissionPass(vec3 v, vec3 n, Material material) {
    vec3 pass = vec3(1.0);
#if SHEEN
    SheenProfile sp = sheenProfile(v, n, material);
    if (sp.on) pass *= clamp(vec3(1.0) - max(material.sheen, vec3(0.0)) * sp.albedo, vec3(0.0), vec3(1.0));
#endif
    float coat_refl = 0.0;
    vec3 coat_n = n;
#if COAT
    if (material.coat > 0.0) {
        CoatFrame cf = coatFrame(material, n);
        if (cf.ior > 0.0) {
            float mu = max(dot(cf.normal, v), 0.0);
            float r = (cf.ior - 1.0) / (cf.ior + 1.0), a = max(cf.alpha, 1e-4), m = min(mu, 1.0), q = m / a;
            float mu_e = sqrt(clamp(m * m + a * a * (1.0 + (0.3297 + 3.79067 * a) * m) / (0.18957 + a * (2.1265 + 1.52453 * a)) - a * m * m * (1.66846 - 0.97955 * m) / (1.0 - 0.5452 * a), 0.0, 1.0));
            float c2 = 0.59986 - 0.17709 * a;
            float loss = (0.10527 + a * (0.23215 + 0.05449 * a) + (0.02944 + a * (0.46638 * a - 0.0554)) * q) / (1.0 + (a * (0.19257 + 0.15214 * a) - 0.34041) * q + c2 * c2 * q * q);
            float refl = fresnel(mu_e, 1.0 - r, 1.0 + r) * clamp(1.0 - loss, 0.0, 1.0);
            float cos_t = sqrt(max(1.0 - (1.0 - m * m) / (cf.ior * cf.ior), 0.0));
            bvec3 pos_tint = greaterThan(material.coat_tint, vec3(0.0));
            vec3 coat_tint = mix(vec3(0.0), pow(mix(vec3(1.0), material.coat_tint, pos_tint), vec3(0.5 / max(cos_t, BIAS))), pos_tint);
            pass *= mix(vec3(1.0), (1.0 - refl) * coat_tint, material.coat);
            coat_refl = material.coat * refl;
            coat_n = cf.normal;
        }
    }
#endif
#if SHEEN
    if (coat_refl > 0.0) {
        SheenProfile s2 = sheenProfile(normalize(reflect(- v, coat_n)), n, material);
        if (s2.on) pass /= max(vec3(1.0) - vec3(coat_refl) * clamp(max(material.sheen, vec3(0.0)) * s2.albedo, vec3(0.0), vec3(1.0)), vec3(BIAS));
    }
#endif
    return pass;
}

vec3 env_map_sample(vec3 dir) {
    float len = sqrt(dir.x * dir.x + dir.z * dir.z);
    float s = 0.0;
    if (len > 1e-6) {
        s = atan(dir.z, dir.x) / (2.0 * PI);
        if (s < 0.0) {
            s += 1.0;
        }
    }
    vec2 tex_coord = vec2(s, ((asin(clamp(dir.y, -1.0, 1.0)) * -2.0 / PI) + 1.0) * 0.5);
    vec4 texel = textureLod(environment_map, tex_coord, 0.0);
    // The last channel holds the map's scale
    return texel.xyz * texel.w * 255.0;
}

// SKY: the scene has a sky or expects one, without which its sampling compiles out
bool hasSky() {
    return SKY && environment_map_size.x > 1u && environment_map_size.y > 1u;
}

// The density by solid angle skySample draws a direction with: its cell's probability over 2 PI^2 cos(latitude) / (w * h)
float skyDensity(vec3 dir) {
    ivec2 size = textureSize(environment_cdf, 0) - ivec2(1, 0);
    float cos_latitude = sqrt(dir.x * dir.x + dir.z * dir.z);
    float longitude = atan(dir.z, dir.x) / (2.0 * PI);
    vec2 uv = vec2(longitude < 0.0 ? longitude + 1.0 : longitude, 0.5 - asin(clamp(dir.y, - 1.0, 1.0)) / PI);
    ivec2 cell = min(ivec2(uv * vec2(size)), size - 1);
    return texelFetch(environment_cdf, cell, 0).y * texelFetch(environment_cdf, ivec2(size.x, cell.y), 0).y
        * float(size.x * size.y) / (2.0 * PI * PI * max(cos_latitude, BIAS));
}

// The first cell of a row, or of the last column, whose CDF passes u
int skyCell(ivec2 start, ivec2 along, int count, float u) {
    int low = 0;
    int high = count - 1;
    while (low < high) {
        int middle = (low + high) / 2;
        if (texelFetch(environment_cdf, start + along * middle, 0).x > u) high = middle;
        else low = middle + 1;
    }
    return low;
}

// A direction drawn by the sky's luminance
vec3 skyDirection(inout uint random_state) {
    Random row = pcg(random_state);
    Random column = pcg(row.state);
    Random across = pcg(column.state);
    Random down = pcg(across.state);
    random_state = down.state;
    ivec2 size = textureSize(environment_cdf, 0) - ivec2(1, 0);
    int y = skyCell(ivec2(size.x, 0), ivec2(0, 1), size.y, row.value);
    int x = skyCell(ivec2(0, y), ivec2(1, 0), size.x, column.value);
    vec2 angles = (vec2(x, y) + vec2(across.value, down.value)) / vec2(size) * vec2(2.0 * PI, PI);
    return vec3(sin(angles.y) * cos(angles.x), cos(angles.y), sin(angles.y) * sin(angles.x));
}

// Spectral scaling and dispersed IOR compiled in only when the scene has dispersive materials
vec3 scenePathColor(vec3 f, vec3 w, float wl) { return DISPERSION ? pathColor(f, w, wl) : f; }
vec2 sceneEta(Material material, float n_dot_v, float wl) { return DISPERSION ? wavelengthEta(material, n_dot_v, wl) : vertexEta(material, n_dot_v); }

// Sum of each lobe's throughput * pdf * MIS weight for a light of solid-angle density light_density (0 for point lights)
vec3 bsdfLight(vec3 view, vec3 l, vec3 n, Material material, float eta_i, float eta_o, bool refracted, Facets facets, uint state, float light_density) {
    vec3 throughputs[6];
    float pdfs[6];
    BSDF(view, l, n, material, eta_i, eta_o, refracted, facets, state, throughputs, pdfs);
    vec3 total = vec3(0.0);
    int max_k = COAT ? 6 : SHEEN ? 4 : 3;
    for (int k = 0; k < max_k; k++) {
        if (pdfs[k] > 0.0) total += throughputs[k] * pdfs[k] * (light_density > 0.0 ? light_density / (light_density + pdfs[k]) : 1.0);
    }
#if ROUGH_GLASS
    if (bouncesOn(material, eta_i, eta_o)) {
        float chance = bouncesAsked(material, eta_i, eta_o, dot(n, view));
        if (chance >= 1.0 || pcg(stream(state, 648u)).value < chance) {
            bool competing = light_density > 0.0;
            total += (competing ? light_density : 1.0) / chance * glassToward(view, l, n, material, eta_i, eta_o, refracted,
                facets, state, competing ? light_density : 1.0, competing, competing);
        }
    }
#endif
    return total;
}

// front and behind: the extinction on each side of the face; when grooved, draws one unshadowed light sample
// weighed by the groove's mesh normal (passed in smooth_n) for every side the path meets in the groove
SampledColor reservoirSample(Material material, vec3 front, vec3 behind, float eta_i, float eta_o, Ray camera_ray, uint init_random_state, Facets facets, vec3 smooth_n, vec3 geometry_n, float geometry_offset, vec2 light_offset, bool grooved, out vec3 lit_l, out vec3 lit_rad, out float lit_pdf) {
    lit_l = vec3(0.0);
    lit_rad = vec3(0.0);
    lit_pdf = 0.0;
    // The sky counts as one light more
    uint m = light_count + (hasSky() ? 2u : 1u);
    // If no lights, return emissive color
    if (m <= 1u) {
        return SampledColor(vec3(0.0), init_random_state);
    }

    float w_sum = 0.0;
    vec3 reservoir_color = vec3(0.0);
    vec3 reservoir_dir = vec3(0.0);
    float reservoir_shadow_len = 0.0;
    // The kept light's lifted start, which its shadow ray leaves by
    vec3 reservoir_start = camera_ray.origin;
    uvec2 reservoir_target = uvec2(UINT_MAX);
    float reservoir_pdf = 0.0;
    uint random_state = init_random_state;
    // Iterate over lights
    for (uint i = 0u; i < light_count; i++) {
        // Read light from storage buffer
        Light light = access_light(i + 1u);

        vec3 light_position = vec3(0.0);
        vec3 dir = vec3(0.0);
        float intensity = 0.0;
        uvec2 target = uvec2(UINT_MAX);
        vec3 start = camera_ray.origin;
        // Handle if light is an area light
        if (AREA_LIGHTS && light.is_area_light == 1.0) {
            // CASE 0: Area ligh
            uint instance_id = uint(light.position.x);
            float triangle_count = light.position.y;

            Random random_triangle = pcg(random_state);
            random_state = random_triangle.state;

            uint triangle_instance_offset = access_instance_uint(instance_id * INSTANCE_UINT_SIZE);

            // Choose random triangle from instance
            target = uvec2(instance_id, uint(random_triangle.value * triangle_count));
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
            light_position = t * geometry_uvw;
            // Calculate normal
            vec3 edge_cross = cross(edge1, edge2);

            // Calculate light direction, from the lifted start, as FlexKernels' walk measures its lights
            start = liftedStart(camera_ray.origin, smooth_n, geometry_n, geometry_offset, material, light_position);
            dir = light_position - start;
            // Solid-angle Jacobian uses the geometric face normal; one-sided radiance stays gated by the smooth normal
            vec3 to_start = - normalize(dir);
            float projected_area = dot(light_smooth_n, to_start) > 0.0 ? 0.5 * abs(dot(edge_cross, to_start)) : 0.0;
            // Calculate intensity with respect to sampling probability of triangle and point on triangle
            intensity = projected_area * triangle_count;
#if EMISSIVE_TEX
            light.color = emissionAt(target, u, light.color);
#endif
#if CLEAR_TEXELS
            // As the rays that meet it do, in the mean: they pass its clear texels without their light
            let_through = 1.0;
            if (passesTexel(target.x, target.y, u)) light.color *= 1.0 - let_through;
#endif
            if ((COAT || SHEEN) && light.color != vec3(0.0)) {
                light.color *= emissionPass(- normalize(dir), light_smooth_n, access_instance_material(target.x));
            }
        } else if (light.is_area_light == 0.0) {
            // CASE 1: Point light
            // Uniform over the cone the light's sphere fills, as FlexKernels' walk samples it, as far as the sphere's centre
            float d = distance(light.position, camera_ray.origin);
            light_position = camera_ray.origin + d * sampleSphere(light.position, light.variance, camera_ray.origin, light_offset.x, light_offset.y);
            // Calculate light direction
            start = liftedStart(camera_ray.origin, smooth_n, geometry_n, geometry_offset, material, light_position);
            dir = light_position - start;
            // Radiance I / (PI R^2) times the cone's solid angle, 2 PI sin^2 / (1 + cos_theta_max), 4 PI inside, sin^2 = (R / d)^2
            // => I / d^2 * 2 / (1 + cos_theta_max), I / d^2 * 4 / sin^2 inside
            float sin2 = light.variance * light.variance / (d * d);
            intensity = light.intensity * (sin2 < 1.0 ? 2.0 / (1.0 + sqrt(1.0 - sin2)) : 4.0 / sin2);
        }

        float len = length(dir);
        vec3 l = dir / len;
        float shadow_len = light.is_area_light == 0.0 && light.variance > 0.0
            ? sphereShadowLen(light.position, light.variance, start, l, len) : len;
        // Apply inverse square law
        vec3 brightness = light.color * intensity / max(len * len, BIAS);
        float light_density = AREA_LIGHTS && light.is_area_light == 1.0 ? len * len / max(intensity, BIAS) : 0.0;
        vec3 color_for_light;
        float w_i;
        if (RELIEF && grooved) {
            float cos_g = dot(smooth_n, l);
            color_for_light = brightness;
            w_i = cos_g > 0.0 ? rgb_to_greyscale(brightness) * max(cos_g, 1e-4) : 0.0;
            if (w_i <= 0.0) continue;
        } else {
            bool refracted = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0;
            color_for_light = bsdfLight(camera_ray.unit_direction, l, smooth_n, material, eta_i, eta_o, refracted, facets, init_random_state, light_density) * brightness;
            w_i = rgb_to_greyscale(color_for_light);
            if (w_i <= BIAS) continue;
        }

        w_sum += w_i;
        // Yeild random value between 0 and 1 and update state
        Random random_value = pcg(random_state);
        random_state = random_value.state;
        if (random_value.value * w_sum <= w_i) {
            reservoir_color = color_for_light / w_i;
            reservoir_dir = dir;
            reservoir_shadow_len = shadow_len;
            reservoir_start = start;
            reservoir_target = target;
            reservoir_pdf = light_density;
        }
    }

    // The sky's light from a direction drawn by its luminance, one light more to choose from, weighed against each lobe's
    // sampling of it as an area light's is, the sky the lobe's ray escapes to taking the rest
    if (hasSky()) {
        vec3 l = skyDirection(random_state);
        float density = skyDensity(l);
        vec3 color = vec3(0.0);
        float w_i = 0.0;
        if (RELIEF && grooved) {
            float cos_g = dot(smooth_n, l);
            if (density > 0.0 && cos_g > 0.0) {
                color = env_map_sample(l) / density;
                w_i = rgb_to_greyscale(color) * max(cos_g, 1e-4);
            }
        } else if (density > 0.0) {
            bool refracted = dot(geometry_n, - camera_ray.unit_direction) * dot(geometry_n, l) <= 0.0;
            color = bsdfLight(camera_ray.unit_direction, l, smooth_n, material, eta_i, eta_o, refracted, facets, init_random_state, density) * env_map_sample(l) / density;
            w_i = rgb_to_greyscale(color);
        }
        Random random_value = pcg(random_state);
        random_state = random_value.state;
        if (w_i > 0.0) {
            w_sum += w_i;
            if (random_value.value * w_sum <= w_i) {
                reservoir_color = color / w_i;
                reservoir_dir = l * POW32;
                reservoir_shadow_len = POW32;
                reservoir_start = liftedStart(camera_ray.origin, smooth_n, geometry_n, geometry_offset, material, camera_ray.origin + l);
                reservoir_target = uvec2(UINT_MAX);
                reservoir_pdf = density;
            }
        }
    }

    // Translucent and transmitting surfaces see light all around, the shadow ray leaving to the side of the face it lies on
    vec3 reservoir_point = reservoir_start + reservoir_dir;
    vec3 lift_n = (TRANSMISSION || TRANSLUCENT) && passesLight(material.transmission, material.translucent)
        ? smooth_n * sign(dot(geometry_n, reservoir_point - camera_ray.origin)) : smooth_n;
    // Compute quick exit criterion to potentially skip expensive shadow test, behind the normal seen from the surface, as the
    // BSDF weighs the light: seen from the lifted start, it would drop those lying less than the lift above its tangent plane
    bool show_shadow = w_sum == 0.0 || dot(lift_n, reservoir_point - camera_ray.origin) < 0.0;
    // Test if in shadow
    if (show_shadow) {
        return SampledColor(vec3(0.0), random_state);
    }
    // Apply geometry offset: the lifted start the light was measured from
    vec3 shadow = reservoir_dir;
    Ray light_ray = Ray(reservoir_start, normalize(shadow));

    vec3 extinction = TRANSMISSION ? (dot(geometry_n, shadow) < 0.0 ? behind : front) : vec3(0.0);
    vec3 transmitted = shadowTransmittance(light_ray, reservoir_shadow_len, extinction, reservoir_target);
    if (transmitted == vec3(0.0)) {
        return SampledColor(vec3(0.0), random_state);
    } else {
        vec3 result = reservoir_color * transmitted * w_sum;
        if (RELIEF && grooved) {
            lit_l = light_ray.unit_direction;
            lit_rad = result;
            lit_pdf = reservoir_pdf;
            return SampledColor(vec3(0.0), random_state);
        }
        return SampledColor(result, random_state);
    }
}

vec3 calculatePointLightContrib(uint point_light_index) {
    Light point_light = access_light(point_light_index);
    return pointLightRadiance(point_light.color, point_light.intensity, point_light.variance);
}

// pixel and n, the pixel and its sample n = frame * samples + i, over which FlexKernels stratifies the wavelength
SampledColor lightTrace(Hit init_hit, vec3 origin, vec3 camera, uint init_random_state, uint pixel, uint n) {
    // Use additive color mixing technique, so start with black
    vec3 final_color = vec3(0.0);
    vec3 importancy_factor = vec3(1.0);
    Hit hit = init_hit;
    Ray ray = Ray(origin, normalize(origin - camera));
    uint random_state = init_random_state;
    bool add_ambient = false;
    // The extinction of the closed glass the path is in
    vec3 medium = vec3(0.0);
    uint i = 0u;
    // The path's last vertex: its bounces' last, pushed back by each pass through a lamp or a clear texel up to LAST_VERTEX, as
    // in FlexKernels' walk
    uint last = max_bounces;
    // Precalculate where in their cones the point lights are sampled
    Random light_offset_u = pcg(random_state);
    Random light_offset_v = pcg(light_offset_u.state);
    vec2 light_offset = vec2(light_offset_u.value, light_offset_v.value);

    random_state = light_offset_v.state;
    bool direct_light_emission = true;
    // The sampled lobe's density of the ray leaving a vertex that sampled lights, 0 where it sampled none
    float nee_pdf = 0.0;
#if STRAIGHT_THROUGH || CLEAR_TEXELS
    // The way from there through clear texels or straight IOR-1 panes to the last of them. A pass through a lamp leaves no density to weigh
    float way = 0.0;
#endif
    // The path's wavelength, 0 while it is RGB, and its colour weight w_c(λ) / p(λ) once spectral, as FlexKernels'
    // walk keeps them
    float wavelength = 0.0;
    vec3 spectral_weight = vec3(1.0);
    // Iterate over each bounce and modify color accordingly
    while (true) {
        float geometry_offset = 0.0;
        vec3 smooth_n = vec3(0.0);
        bool skip_hit = false;
#if STRAIGHT_THROUGH || CLEAR_TEXELS
        bool straight = false;
#endif
        bool point_light_lighting = hit.is_point_light == 1u && direct_light_emission;
        bool current_direct_light_emission = direct_light_emission;
#if STRAIGHT_THROUGH
        float prev_nee_pdf = nee_pdf;
#endif
        // Absorbed on its whole way by the closed glass the ray went through, whatever it met
        if (TRANSMISSION && medium != vec3(0.0)) importancy_factor *= exp(- medium * hit.dist);

        if (!point_light_lighting) {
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
            vec3 offset_ray_target = ray.origin - transform.shift;
            // Compute edge vectors
            vec3 edge1 = t[1] - t[0];
            vec3 edge2 = t[2] - t[0];

            // Outward by the winding, which a transform that mirrors turns round
            vec3 geometry_n = normalize(cross(edge1, edge2)) * (determinant(transform.rotation) < 0.0 ? -1.0 : 1.0);
            // Calculate barycentric coordinates
            vec3 geometry_uvw = vec3(1.0 - hit.uv.x - hit.uv.y, hit.uv.x, hit.uv.y);
            // Interpolate smooth normal
            smooth_n = normalize(normals * geometry_uvw);
            geometry_offset = geometryOffset(t[0], t[1], t[2], normals[0], normals[1], normals[2], geometry_n, geometry_uvw, offset_ray_target);
            // Interpolate final barycentric texture coordinates between UV's of the respective vertices
            vec2 barycentric = fract(mat3x2(t4.zw, t5.xy, t5.zw) * geometry_uvw);
            // Sample material
            Material material = access_instance_material(hit.instance_index);
            // Told in the tangent, which is written below
            bool closed = material.tangent.y > 0.0;
            // Anisotropic materials' tangent, Blender's default in its object, transformed into the world as a normal, or
            // the UV map's, the triangle's made normal to the smooth normal
            if (ANISOTROPY && material.anisotropy != 0.0 && material.tangent.x != 0.0) {
                material.tangent = normalMapTBN(t[0], t[1], t[2], t4.zw, t5.xy, t5.zw, smooth_n)[0];
            } else if (ANISOTROPY && material.anisotropy != 0.0) {
                material.tangent = transpose(access_instance_transform(hit.instance_index * 2u + 1u).rotation)
                    * radialTangent(hit.instance_index, mat3(t0.xyz, vec3(t0.w, t1.xy), vec3(t1.zw, t2.x)) * geometry_uvw);
            }
            // Told by the face each ray meets, not kept along the path: a translucent face that transmits lets rays through by its
            // diffuse lobe too, which counts as no way into glass
            bool is_inside = TRANSMISSION && material.transmission > 0.0 && dot(ray.unit_direction, geometry_n) > 0.0;
            // If the ray is behind a pane built as one plane, apply Beer's law for absorption to its other side.
            if (is_inside && medium == vec3(0.0)) {
                // The amount of light transmitted is T = exp(-sigma_a * d).
                vec3 absorption = material.absorption;
                vec3 absorption_coefficient = max(absorption, vec3(BIAS));
                vec3 transmittance = exp(hit.dist * log(absorption_coefficient));
                importancy_factor *= transmittance;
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
                uint normal_texture_id = RELIEF ? access_instance_uint(hit_instance_location + 4u) : UINT_MAX;
                vec3 mesh_n = smooth_n;
                if (RELIEF && normal_texture_id != UINT_MAX) {
                    vec2 uv0 = t4.zw;
                    vec2 uv1 = t5.xy;
                    vec2 uv2 = t5.zw;
                    mat3 tbn = normalMapTBN(t[0], t[1], t[2], uv0, uv1, uv2, smooth_n);
                    vec3 normal_data = normalize(textureSample(normal_texture_id, barycentric).xyz * INV_255 * 2.0 - 1.0);
                    smooth_n = normalize(tangentToWorldNormalMap(normal_data, tbn));
                }

                if (EMISSIVE_TEX) {
                    uint emissive_texture_id = access_instance_uint(hit_instance_location + 5u);
                    if (emissive_texture_id != UINT_MAX) {
                        material.emissive = textureSample(emissive_texture_id, barycentric).xyz * INV_255;
                    }
                }

                if (ROUGHNESS_TEX) {
                    uint roughness_texture_id = access_instance_uint(hit_instance_location + 6u);
                    if (roughness_texture_id != UINT_MAX) {
                        material.roughness = textureSample(roughness_texture_id, barycentric).x * INV_255;
                    }
                }

                if (METALLIC_TEX) {
                    uint metallic_texture_id = access_instance_uint(hit_instance_location + 7u);
                    if (metallic_texture_id != UINT_MAX) {
                        material.metallic = textureSample(metallic_texture_id, barycentric).x * INV_255;
                    }
                }
                // Rays leave a translucent or transmitting surface from the hit, lifted by its rounding alone, not by
                // the geometry offset
                if ((TRANSMISSION || TRANSLUCENT) && passesLight(material.transmission, material.translucent)) {
                    geometry_offset = 0.0;
                }
                // Rays leave on the face's side: against the smooth normal where it, by the mesh or a normal map, points to
                // the face's back
                geometry_offset = max(geometry_offset, roundingLift(ray.origin, hit.dist)) * sign(dot(smooth_n, geometry_n));
                // Determine local color considering PBR attributes and lighting
                // Hybrid method
                vec3 emitted = AREA_LIGHTS && (COAT || SHEEN) && material.emissive != vec3(0.0)
                    ? material.emissive * emissionPass(- ray.unit_direction, smooth_n, material) : material.emissive;
                if (current_direct_light_emission) {
                    if (AREA_LIGHTS) final_color += scenePathColor(emitted * importancy_factor, spectral_weight, wavelength)
                        * max(sign(dot(- ray.unit_direction, smooth_n)), 0.0);
                    direct_light_emission = false;
                } else if (AREA_LIGHTS && nee_pdf > 0.0) {
                    // The vertex the ray left sampled lights too: its BSDF sample weighed against light sampling of
                    // this point by the balance heuristic, both from the lifted start the ray left by
                    // => w_bsdf = p_bsdf / (p_bsdf + p_light)
                    float cos_l = dot(- ray.unit_direction, smooth_n);
#if STRAIGHT_THROUGH || CLEAR_TEXELS
                    float light_density = lightDensity(hit.instance_index, length(cross(edge1, edge2)) * 0.5, way + hit.dist,
#else
                    float light_density = lightDensity(hit.instance_index, length(cross(edge1, edge2)) * 0.5, hit.dist,
#endif
                        abs(dot(- ray.unit_direction, geometry_n)));
                    final_color += scenePathColor(emitted * importancy_factor, spectral_weight, wavelength)
                        * max(sign(cos_l), 0.0) * nee_pdf / (nee_pdf + light_density);
                }
                // Past the last vertex the ray came for this alone, except passing straight through an IOR-1 pane
                if (i > last) {
#if STRAIGHT_THROUGH
                    if (i < LAST_VERTEX && material.ior == 1.0 && material.transmission > 0.0) {
                        vec3 through = occluderTransmittance(ray.unit_direction, smooth_n, material, 1.0);
                        if (through != vec3(0.0)) {
                            importancy_factor *= through;
                            bool encloses = TRANSMISSION && closed && material.transmission > 0.0;
                            vec3 behind = encloses ? glassExtinction(material) : medium;
                            vec3 front = encloses && dot(ray.unit_direction, geometry_n) > 0.0 ? vec3(0.0) : medium;
                            medium = dot(ray.unit_direction, geometry_n) < 0.0 ? behind : front;
                            direct_light_emission = current_direct_light_emission;
                            nee_pdf = prev_nee_pdf;
                            last = min(last + 1u, LAST_VERTEX);
                            way += hit.dist;
                            ray.origin += roundingLift(ray.origin, hit.dist) * (dot(ray.unit_direction, geometry_n) < 0.0 ? - geometry_n : geometry_n);
                            i = i + 1u;
                            hit = traverseInstanceBVH(ray, direct_light_emission, UINT_MAX);
                            if (hit.instance_index == UINT_MAX) { add_ambient = true; break; }
                            ray.origin += hit.dist * ray.unit_direction;
                            continue;
                        }
                    }
#endif
                    break;
                }
                // First dispersive hit: λ drawn, which the rest of the path keeps, as FlexKernels' walk does
                // f_c = integral w_c(λ) f(λ) dλ ≈ w_c(λ) / p(λ) * f(λ)
                if (DISPERSION && wavelength == 0.0 && dispersive(material)) {
                    Random random_wavelength = pcg(random_state);
                    random_state = random_wavelength.state;
                    // λ stratified over the pixel's samples, as FlexKernels' walk draws it
                    vec2 drawn = sampleWavelength(stratifiedWavelengthU(pixel, n, random_wavelength.value));
                    wavelength = drawn.x;
                    // From here the wavelength chooses the glass's index alone: the path keeps its three colours, which pathColor
                    // takes at λ where they meet light
                    spectral_weight = wavelengthWeights(drawn.x) / drawn.y;
                }
                // Surfaces transmitting nothing face the ray with both normals once they emitted, as in flex-cuda-pt's walk and Cycles
                float facing = material.transmission > 0.0 || dot(geometry_n, ray.unit_direction) < 0.0 ? 1.0 : -1.0;
                smooth_n *= facing;
                geometry_n *= facing;
                relief_n = vec3(0.0);
                relief_height = 0.0;
                if (RELIEF && normal_texture_id != UINT_MAX && material.transmission == 0.0 && material.translucent == vec3(0.0)
                    && dot(material.coat_normal, material.coat_normal) == 0.0) {
                    // The view v sees of the side m the share x = 2 (m.v) / (G.v), of both 2: a texel shows m by the chance
                    // min(1, x), else m', at a height even in [1 - min(1, 2 / x), 1], as the other side hides what lies below
                    mesh_n *= dot(mesh_n, geometry_n) < 0.0 ? -1.0 : 1.0;
                    vec3 both = 2.0 * dot(smooth_n, mesh_n) * mesh_n;
                    float up = - dot(both, ray.unit_direction);
                    if (up > 0.0) {
                        float shown = - 2.0 * dot(smooth_n, ray.unit_direction) / up;
                        Random random_side = pcg(random_state);
                        Random random_height = pcg(random_side.state);
                        random_state = random_height.state;
                        if (random_side.value >= shown) {
                            smooth_n = both - smooth_n;
                            shown = 2.0 - shown;
                        }
                        relief_n = both;
                        relief_height = 1.0 - random_height.value * min(1.0, 2.0 / shown);
                        if (dot(geometry_n, relief_n) < 0.0) geometry_n = - geometry_n;
                        geometry_offset = abs(geometry_offset);
                    }
                }
                bool grooved = RELIEF && relief_height != 0.0;
                // An opaque face's normal painted into it and away from the view is that of the same facet as its opposite, by which the
                // BSDF shades: lamps are looked for along it too, the lift staying on its side
                if (!grooved && material.transmission == 0.0 && dot(smooth_n, geometry_n) < 0.0 && dot(smooth_n, ray.unit_direction) > 0.0) {
                    smooth_n = - smooth_n;
                    geometry_offset = - geometry_offset;
                }

                float n_dot_v = dot(smooth_n, - ray.unit_direction);
                vec2 eta = sceneEta(material, n_dot_v, wavelength);
                float eta_i = eta.x;
                float eta_o = eta.y;

                // The vertex's facets, drawn once for its lights and its bounce
                Facets facets = drawFacets(ray.unit_direction, smooth_n, material, random_state);
                // Behind closed glass's face its own medium; before it the one the ray came through, none where it came from behind
                bool encloses = TRANSMISSION && closed && material.transmission > 0.0;
                vec3 behind = encloses ? glassExtinction(material) : medium;
                vec3 front = encloses && dot(ray.unit_direction, geometry_n) > 0.0 ? vec3(0.0) : medium;
                bool nee = neeDecision(material, n_dot_v, eta_i, eta_o);
                vec3 lit_l = vec3(0.0);
                vec3 lit_rad = vec3(0.0);
                float lit_pdf = 0.0;
                vec3 groove_n = grooved ? normalize(relief_n) : smooth_n;
                if (grooved ? (material.roughness > 0.1 || material.metallic < 0.96) : nee) {
                    // Do NEE once per hit; a grooved hit reuses the unshadowed sample across every side it meets
                    SampledColor local_sampled = reservoirSample(material, front, behind, eta_i, eta_o, ray, random_state, facets, groove_n, geometry_n, geometry_offset, light_offset, grooved, lit_l, lit_rad, lit_pdf);
                    random_state = local_sampled.random_state;
                    if (!grooved) final_color += scenePathColor(local_sampled.color * importancy_factor, spectral_weight, wavelength);
                } else if (!grooved) {
                    // Sample directly next round
                    direct_light_emission = true;
                }
                SampleBSDF bsdf_sampled;
                bool relief_dead = false;
                for (uint turn = 0u; ; turn++) {
                    if (grooved) {
                        if (turn > 0u) {
                            n_dot_v = dot(smooth_n, - ray.unit_direction);
                            eta = sceneEta(material, n_dot_v, wavelength); eta_i = eta.x; eta_o = eta.y;
                            facets = drawFacets(ray.unit_direction, smooth_n, material, random_state);
                            nee = neeDecision(material, n_dot_v, eta_i, eta_o);
                        }
                        direct_light_emission = !nee;
                        if (nee && lit_rad != vec3(0.0) && !reliefStops(smooth_n, lit_l))
                            final_color += scenePathColor(bsdfLight(ray.unit_direction, lit_l, smooth_n, material, eta_i, eta_o, false, facets, random_state, lit_pdf) * lit_rad * importancy_factor, spectral_weight, wavelength);
                    }
                    // Attempt ray bounce with material normal first
                    bsdf_sampled = sampleBSDF(ray.unit_direction, smooth_n, material, eta_i, eta_o, facets, random_state, vec2(0.0));
                    random_state = bsdf_sampled.random_state;
                    if (!nee || bsdf_sampled.pdf == 0.0) {
                        nee_pdf = 0.0;
                        direct_light_emission = true;
                    } else {
                        nee_pdf = abs(bsdf_sampled.pdf);
                    }
                    if (!grooved) break;
                    float ahead = turn < RELIEF_MOST ? reliefAhead(smooth_n, bsdf_sampled.unit_direction) : 0.0;
                    if (ahead <= 0.0) {
                        if (turn == RELIEF_MOST) bsdf_sampled.unit_direction = groove_n, nee_pdf = 0.0, direct_light_emission = true;
                        break;
                    }
                    // On to the other side at the same hit
                    importancy_factor *= max(bsdf_sampled.throughput, vec3(0.0));
                    float stays = turn < RELIEF_BOUNCES ? 1.0 : min(max(importancy_factor.x, max(importancy_factor.y, importancy_factor.z)), 1.0);
                    Random random_stay = pcg(random_state); random_state = random_stay.state;
                    if (importancy_factor == vec3(0.0) || random_stay.value >= stays) { relief_dead = true; break; }
                    importancy_factor /= stays; smooth_n = relief_n - smooth_n; relief_height = ahead;
                    ray.unit_direction = bsdf_sampled.unit_direction;
                }
                if (grooved && relief_dead) { add_ambient = false; break; }
                // Meassure if outgoing ray points towards incorrect side of the sphere.
                bool expected_out_dir_normal_aligned = (!is_inside && !bsdf_sampled.refracted) || (is_inside && bsdf_sampled.refracted);
                bool out_dir_normal_aligned = dot(bsdf_sampled.unit_direction, geometry_n) > 0.0;
                // Rays sampled to the wrong side of the face lose no energy there: surfaces transmitting light sample again
                // against the geometry normal, opaque ones mirror the ray into their side by it
                if (expected_out_dir_normal_aligned != out_dir_normal_aligned) {
                    // Light sampling covers no direction it reaches, so the emission it meets counts in full
                    direct_light_emission = true;
                    nee_pdf = 0.0;
                    if (TRANSMISSION && material.transmission > 0.0) {
                        // Continue ray bounce and pretend the self reflection faces according to the geometry normal, making incorrect bounces impossible.
                        SampleBSDF geometry_bsdf_sampled = sampleBSDF(bsdf_sampled.unit_direction, geometry_n, material, eta_i, eta_o, drawFacets(bsdf_sampled.unit_direction, geometry_n, material, random_state), random_state, vec2(0.0));
                        random_state = geometry_bsdf_sampled.random_state;
                        // Redirect outgoing ray according to new bsdf sample.
                        bsdf_sampled.unit_direction = geometry_bsdf_sampled.unit_direction;
                        bsdf_sampled.refracted = geometry_bsdf_sampled.refracted;
                        bsdf_sampled.lobe = geometry_bsdf_sampled.lobe;
                        // Multiply to compute combined throughput, doing proper self shadowing.
                        bsdf_sampled.throughput *= geometry_bsdf_sampled.throughput;
                    } else {
                        bsdf_sampled.unit_direction -= 2.0 * dot(bsdf_sampled.unit_direction, geometry_n) * geometry_n;
                    }
                }
#if STRAIGHT_THROUGH
                straight = !grooved && bsdf_sampled.lobe == 1u && material.ior == 1.0;
                if (straight) {
                    direct_light_emission = current_direct_light_emission;
                    nee_pdf = prev_nee_pdf;
                }
#endif
                medium = dot(bsdf_sampled.unit_direction, geometry_n) < 0.0 ? behind : front;
                ray.unit_direction = bsdf_sampled.unit_direction;
                importancy_factor *= max(bsdf_sampled.throughput, vec3(0.0));

                vec3 out_dir_aligned_normal = dot(bsdf_sampled.unit_direction, geometry_n) < 0.0 ? - groove_n : groove_n;
#if STRAIGHT_THROUGH
                ray.origin += straight
                    ? roundingLift(ray.origin, hit.dist) * (dot(bsdf_sampled.unit_direction, geometry_n) < 0.0 ? - geometry_n : geometry_n)
                    : geometry_offset * out_dir_aligned_normal;
#else
                ray.origin += geometry_offset * out_dir_aligned_normal;
#endif
            }
        }

        if (point_light_lighting && !skip_hit) {
            vec3 point_light = calculatePointLightContrib(hit.instance_index);
            final_color += scenePathColor(importancy_factor * point_light, spectral_weight, wavelength);
        }
#if STRAIGHT_THROUGH
        if (skip_hit || point_light_lighting || straight) last = max(last, min(last + 1u, LAST_VERTEX));
#else
        if (skip_hit || point_light_lighting) last = max(last, min(last + 1u, LAST_VERTEX));
#endif
#if STRAIGHT_THROUGH || CLEAR_TEXELS
        way = skip_hit || straight ? way + hit.dist : 0.0;
#endif
        float survival_probability = 1.0;
        if (!skip_hit) {
            survival_probability = clamp(max(importancy_factor.x, max(importancy_factor.y, importancy_factor.z)), 0.0, 1.0);
        }

        Random random_value = pcg(random_state);
        random_state = random_value.state;
        // Test for early termination. The last vertex's ray goes on for the light it meets, a lamp's, a face's or the sky's, which its
        // light sample leaves to it in part, or in full where there was none, as past smooth glass; it ends there
        if (survival_probability < random_value.value || i > last) {
            add_ambient = false;
            break;
        }
        // Continue with next bounce
        importancy_factor /= survival_probability;
        // Increment hit iterator
        i = i + 1u;
        // Calculate next intersection
        hit = traverseInstanceBVH(ray, direct_light_emission, point_light_lighting ? hit.instance_index : UINT_MAX);
        // Stop loop if there is no intersection and ray goes in the void
        if (hit.instance_index == UINT_MAX) {
            add_ambient = true;
            break;
        }
        // Project ray origin to hit point
        ray.origin += hit.dist * ray.unit_direction;
    }
    // Sample environment map if present
    if (add_ambient) {
        if (environment_map_size.x > 1u && environment_map_size.y > 1u) {
            // The vertex the ray left sampled the sky too, unless its emission counts in full
            float w_bsdf = !SKY || direct_light_emission || nee_pdf <= 0.0 ? 1.0 : nee_pdf / (nee_pdf + skyDensity(ray.unit_direction));
            final_color += scenePathColor(importancy_factor * env_map_sample(ray.unit_direction) * w_bsdf, spectral_weight,
                wavelength);
        } else {
            // If no environment map is present, use ambient color
            final_color += scenePathColor(importancy_factor * ambient, spectral_weight, wavelength);
        }
    }
    // Return final pixel color
    return SampledColor(final_color, random_state);
}

// Closest shining finite-radius sphere point light hit along ray closer than max_len, UINT_MAX if none
uint primaryLamp(Ray ray, float max_len) {
    uint best = UINT_MAX;
    float best_dist = max_len;
    for (uint i = 1u; i <= light_count; i++) {
        Light light = access_light(i);
        if (light.is_area_light != 0.0) break;
        if (light.variance <= 0.0 || light.intensity <= 0.0 || light.color.x + light.color.y + light.color.z <= 0.0) continue;
        float dist = raySphere(light.position, light.variance, ray, best_dist, false);
        if (dist < best_dist) {
            best_dist = dist;
            best = i;
        }
    }
    return best;
}

void main() {
    // Get texel position of screen
    ivec2 screen_pos = ivec2(gl_FragCoord.xy);
    // Row counted from the top, like the screen position of the WebGPU compute shader
    uint row = render_size.y - 1u - uint(screen_pos.y);
    // Subtract 1 to have 0 as invalid index
    uvec4 offset = texelFetch(texture_offset, screen_pos, 0);
    uint instance_index = offset.x - 1u;
    uint triangle_index = offset.y - 1u;

    vec2 screen_space = vec2(float(screen_pos.x), float(row)) / vec2(render_size) * vec2(2.0, -2.0) + vec2(-1.0, 1.0);
    vec3 view_direction = normalize(inv_view_matrix * vec3(screen_space, 1.0));

    vec3 final_color = vec3(0.0);
    bool raster_miss = instance_index == UINT_MAX && triangle_index == UINT_MAX;
    vec3 absolute_position = raster_miss ? vec3(0.0) : texelFetch(texture_absolute_position, screen_pos, 0).xyz;
    vec3 primary_dir = raster_miss ? view_direction : normalize(absolute_position - camera_position);
    float primary_dist = raster_miss ? POW32 : distance(absolute_position, camera_position);
    uint primary_lamp = primaryLamp(Ray(camera_position, primary_dir), primary_dist);
    if (primary_lamp != UINT_MAX) {
        final_color = calculatePointLightContrib(primary_lamp);
        final_color = all(lessThan(abs(final_color), vec3(1e37))) ? final_color : vec3(0.0);
    } else if (raster_miss) {
        if (environment_map_size.x > 1u && environment_map_size.y > 1u) {
            final_color = env_map_sample(view_direction);
        } else {
            // If no environment map is present, use ambient color
            final_color = ambient;
        }
    } else {
        vec2 uv = uintBitsToFloat(offset.zw);
        vec3 uvw = vec3(uv, 1.0 - uv.x - uv.y);
        // Generate hit struct for pathtracer
        Hit init_hit = Hit(uvw.yz, instance_index, triangle_index, 0u, primary_dist);
        // Init random state
        uint random_state = stream(hash(frame), uint(screen_pos.x) + render_size.x * row);
        // Generate multiple samples
        for (uint i = 0u; i < samples; i++) {
            SampledColor sampled_color = lightTrace(init_hit, absolute_position, camera_position, random_state,
                uint(screen_pos.x) + render_size.x * row, frame * samples + i);
            random_state = sampled_color.random_state;
            final_color += sampled_color.color;
        }
        // Average ray colors over samples.
        final_color *= 1.0 / float(samples);
        // A colour that is infinite or no number would stay in the pixel's average for good: black in its place, for this
        // frame alone. Asked by its size, as compilers take neither to occur and drop a question for them, even one on the bits
        final_color = all(lessThan(abs(final_color), vec3(1e37))) ? final_color : vec3(0.0);
    }
    // Average with previous frames while camera is still, skip read on reset to not carry over invalid values
    if (accumulation_count > 0.0) {
        final_color = mix(texelFetch(accumulated, screen_pos, 0).xyz, final_color, 1.0 / (accumulation_count + 1.0));
    }
    render_out = vec4(final_color, 1.0);
}
