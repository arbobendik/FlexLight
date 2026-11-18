struct Shift
{
     f : vec3<f32>,
     jac : f32,
};

struct Domain
{
     x0 : vec3<f32>,
     x1 : vec3<f32>,
     hit : Hit,
};

struct Reservoir
{
     seed : u32,
     path : u32,
     w : f32,
     c : f32,
     f : vec3<f32>,
     jac : f32,
     rc : vec4<u32>,
     dir : vec3<f32>,
     radiance : vec3<f32>,
};

struct Selection
{
     r : Reservoir,
     w_sum : f32,
     color : vec3<f32>,
     random_state : u32,
};

fn Reservoir_x24init_0( seed_0 : u32,  path_0 : u32,  w_0 : f32,  c_0 : f32,  f_0 : vec3<f32>,  jac_0 : f32,  rc_0 : vec4<u32>,  dir_0 : vec3<f32>,  radiance_0 : vec3<f32>) -> Reservoir
{
    var _S1 : Reservoir;
    _S1.seed = seed_0;
    _S1.path = path_0;
    _S1.w = w_0;
    _S1.c = c_0;
    _S1.f = f_0;
    _S1.jac = jac_0;
    _S1.rc = rc_0;
    _S1.dir = dir_0;
    _S1.radiance = radiance_0;
    return _S1;
}

fn Selection_x24init_0( r_0 : Reservoir,  w_sum_0 : f32,  color_0 : vec3<f32>,  random_state_0 : u32) -> Selection
{
    var _S2 : Selection;
    _S2.r = r_0;
    _S2.w_sum = w_sum_0;
    _S2.color = color_0;
    _S2.random_state = random_state_0;
    return _S2;
}

fn Shift_x24init_0( f_1 : vec3<f32>,  jac_1 : f32) -> Shift
{
    var _S3 : Shift;
    _S3.f = f_1;
    _S3.jac = jac_1;
    return _S3;
}

fn Hit_x24init_0( uv_0 : vec2<f32>,  instance_index_0 : u32,  triangle_index_0 : u32,  is_point_light_0 : u32,  distance_0 : f32) -> Hit
{
    var _S4 : Hit;
    _S4.uv = uv_0;
    _S4.instance_index = instance_index_0;
    _S4.triangle_index = triangle_index_0;
    _S4.is_point_light = is_point_light_0;
    _S4.distance = distance_0;
    return _S4;
}

fn Ray_x24init_0( origin_0 : vec3<f32>,  unit_direction_0 : vec3<f32>) -> Ray
{
    var _S5 : Ray;
    _S5.origin = origin_0;
    _S5.unit_direction = unit_direction_0;
    return _S5;
}

struct NEEVertex
{
     none : bool,
     pdf : f32,
     origin : vec3<f32>,
     smooth_n : vec3<f32>,
     start : vec3<f32>,
};

fn NEEVertex_x24init_0( none_0 : bool,  pdf_0 : f32,  origin_1 : vec3<f32>,  smooth_n_0 : vec3<f32>,  start_0 : vec3<f32>) -> NEEVertex
{
    var _S6 : NEEVertex;
    _S6.none = none_0;
    _S6.pdf = pdf_0;
    _S6.origin = origin_1;
    _S6.smooth_n = smooth_n_0;
    _S6.start = start_0;
    return _S6;
}

struct Vertex
{
     rough : bool,
     lobe : u32,
     pdf : f32,
     cos : f32,
     inside : bool,
};

fn Vertex_x24init_0( rough_0 : bool,  lobe_0 : u32,  pdf_1 : f32,  cos_0 : f32,  inside_0 : bool) -> Vertex
{
    var _S7 : Vertex;
    _S7.rough = rough_0;
    _S7.lobe = lobe_0;
    _S7.pdf = pdf_1;
    _S7.cos = cos_0;
    _S7.inside = inside_0;
    return _S7;
}

fn Material_x24init_0( albedo_0 : vec3<f32>,  emissive_0 : vec3<f32>,  roughness_0 : f32,  metallic_0 : f32,  transmission_0 : f32,  ior_0 : f32,  absorption_0 : vec3<f32>,  specular_tint_0 : vec3<f32>,  specular_level_0 : f32,  translucent_0 : vec3<f32>,  sheen_0 : vec3<f32>,  sheen_roughness_0 : f32,  anisotropy_0 : f32,  anisotropic_rotation_0 : f32,  tangent_0 : vec3<f32>,  velvet_0 : f32) -> Material
{
    var _S8 : Material;
    _S8.albedo = albedo_0;
    _S8.emissive = emissive_0;
    _S8.roughness = roughness_0;
    _S8.metallic = metallic_0;
    _S8.transmission = transmission_0;
    _S8.ior = ior_0;
    _S8.absorption = absorption_0;
    _S8.specular_tint = specular_tint_0;
    _S8.specular_level = specular_level_0;
    _S8.translucent = translucent_0;
    _S8.sheen = sheen_0;
    _S8.sheen_roughness = sheen_roughness_0;
    _S8.anisotropy = anisotropy_0;
    _S8.anisotropic_rotation = anisotropic_rotation_0;
    _S8.tangent = tangent_0;
    _S8.velvet = velvet_0;
    return _S8;
}

fn Surface_x24init_0( smooth_n_1 : vec3<f32>,  geometry_n_0 : vec3<f32>,  geometry_offset_0 : f32,  material_0 : Material,  skip_0 : bool,  random_state_1 : u32) -> Surface
{
    var _S9 : Surface;
    _S9.smooth_n = smooth_n_1;
    _S9.geometry_n = geometry_n_0;
    _S9.geometry_offset = geometry_offset_0;
    _S9.material = material_0;
    _S9.skip = skip_0;
    _S9.random_state = random_state_1;
    return _S9;
}

fn hash( x_0 : u32) -> u32
{
    var _S10 : u32 = x_0 * u32(747796405) + u32(2891336453);
    var _S11 : u32 = ((((_S10 >> ((((_S10 >> (u32(28)))) + u32(4))))) ^ (_S10))) * u32(277803737);
    return (((_S11 >> (u32(22)))) ^ (_S11));
}

fn stream( seed_1 : u32,  index_0 : u32) -> u32
{
    var _S12 : u32 = hash(index_0);
    var _S13 : u32 = hash((seed_1 ^ (_S12)));
    return _S13;
}

fn facingSign( transmission_1 : f32,  face_0 : vec3<f32>,  direction_0 : vec3<f32>) -> f32
{
    var _S14 : bool = transmission_1 > 0.0f;
    var _S15 : bool;
    if(_S14)
    {
        _S15 = true;
    }
    else
    {
        _S15 = (dot(face_0, direction_0)) < 0.0f;
    }
    var _S16 : f32 = select(-1.0f, 1.0f, _S15);
    return _S16;
}

fn facingRay_0( surface_0 : Surface,  dir_1 : vec3<f32>) -> Surface
{
    var _S17 : f32 = facingSign(surface_0.material.transmission, surface_0.geometry_n, dir_1);
    var _S18 : vec3<f32> = vec3<f32>(_S17);
    return Surface_x24init_0(surface_0.smooth_n * _S18, surface_0.geometry_n * _S18, surface_0.geometry_offset, surface_0.material, surface_0.skip, surface_0.random_state);
}

fn beerLambert( distance_1 : f32,  absorption_1 : vec3<f32>) -> vec3<f32>
{
    var _S19 : vec3<f32> = max(absorption_1, vec3<f32>(0.0000152587890625f));
    return exp(vec3<f32>(distance_1) * log(_S19));
}

fn vertexEta( material_1 : Material,  n_dot_v_0 : f32) -> vec2<f32>
{
    var _S20 : bool = n_dot_v_0 < 0.0f;
    var _S21 : f32 = select(1.0f, material_1.ior, _S20);
    var _S22 : f32 = select(material_1.ior, 1.0f, _S20);
    return vec2<f32>(_S21, _S22);
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S23 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S24 : f32 = eta_i_0 / eta_o_0 * _S23;
    var _S25 : bool = _S24 < 1.0f;
    var kr_0 : f32;
    if(_S25)
    {
        var _S26 : f32 = sqrt(max(0.0f, 1.0f - _S24 * _S24));
        var _S27 : bool = eta_i_0 == eta_o_0;
        var _S28 : f32 = select(_S26, cos_theta_0, _S27);
        var _S29 : f32 = eta_o_0 * cos_theta_0;
        var _S30 : f32 = eta_i_0 * _S28;
        var _S31 : f32 = (_S29 - _S30) / (_S29 + _S30);
        var _S32 : f32 = eta_i_0 * cos_theta_0;
        var _S33 : f32 = eta_o_0 * _S28;
        var _S34 : f32 = (_S32 - _S33) / (_S32 + _S33);
        var _S35 : f32 = (_S31 * _S31 + _S34 * _S34) / 2.0f;
        kr_0 = _S35;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

fn rgb_to_greyscale( rgb_0 : vec3<f32>) -> f32
{
    return dot(rgb_0, vec3<f32>(0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

fn neeDecision( material_2 : Material,  n_dot_v_1 : f32,  eta_i_1 : f32,  eta_o_1 : f32) -> bool
{
    var _S36 : f32 = fresnel(abs(n_dot_v_1), eta_i_1, eta_o_1);
    var _S37 : vec3<f32> = (mix((vec3<f32>(_S36)), (material_2.albedo), (material_2.metallic)));
    var _S38 : f32 = rgb_to_greyscale(_S37);
    var _S39 : f32 = max((1.0f - _S38) * (1.0f - material_2.metallic) * (1.0f - material_2.transmission), 0.0f);
    var _S40 : bool = _S39 > 0.03999999910593033f;
    var _S41 : bool;
    if(_S40)
    {
        _S41 = true;
    }
    else
    {
        _S41 = (material_2.roughness) > 0.10000000149011612f;
    }
    return _S41;
}

fn isTranslucent_0( material_3 : Material) -> bool
{
    var _S42 : f32 = rgb_to_greyscale(material_3.translucent);
    return _S42 > 0.0f;
}

fn emitted_0( emissive_1 : vec3<f32>,  dir_2 : vec3<f32>,  n_0 : vec3<f32>) -> vec3<f32>
{
    var _S43 : f32 = (sign((dot((vec3<f32>(0) - dir_2), n_0))));
    var _S44 : vec3<f32> = emissive_1 * vec3<f32>(max(_S43, 0.0f));
    var _S45 : bool = ((false));
    var _S46 : vec3<f32> = select(_S44, emissive_1, _S45);
    return _S46;
}

struct LightBounds
{
     low : vec3<f32>,
     high : vec3<f32>,
     w : vec3<f32>,
     phi : f32,
     cos_theta_o : f32,
};

fn sine( c_1 : f32) -> f32
{
    return sqrt(max(1.0f - c_1 * c_1, 0.0f));
}

fn cosSubClamped( sin_a_0 : f32,  cos_a_0 : f32,  sin_b_0 : f32,  cos_b_0 : f32) -> f32
{
    var _S47 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S48 : bool = cos_a_0 > cos_b_0;
    var _S49 : f32 = select(_S47, 1.0f, _S48);
    return _S49;
}

fn importance( node_0 : LightBounds,  p_0 : vec3<f32>,  normal_0 : vec3<f32>) -> f32
{
    var _S50 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S51 : vec3<f32> = node_0.high - node_0.low;
    var _S52 : vec3<f32> = p_0 - _S50;
    var _S53 : vec3<f32> = (normalize((_S52)));
    var _S54 : f32 = dot(_S52, _S52);
    var _S55 : f32 = dot(_S51, _S51) / 4.0f;
    var _S56 : f32 = abs(dot(node_0.w, _S53));
    var _S57 : f32 = sine(node_0.cos_theta_o);
    var _S58 : f32 = sqrt(max(1.0f - _S55 / _S54, 0.0f));
    var _S59 : bool = _S54 < _S55;
    var _S60 : f32 = select(_S58, -1.0f, _S59);
    var _S61 : f32 = sine(_S60);
    var _S62 : f32 = sine(_S56);
    var _S63 : f32 = cosSubClamped(_S62, _S56, _S57, node_0.cos_theta_o);
    var _S64 : f32 = sine(_S56);
    var _S65 : f32 = _S64 * node_0.cos_theta_o - _S56 * _S57;
    var _S66 : bool = _S56 > (node_0.cos_theta_o);
    var _S67 : f32 = select(_S65, 0.0f, _S66);
    var _S68 : f32 = cosSubClamped(_S67, _S63, _S61, _S60);
    var _S69 : bool = _S68 <= 0.0f;
    if(_S69)
    {
        return 0.0f;
    }
    var _S70 : f32 = - dot(_S53, normal_0);
    var _S71 : f32 = node_0.phi * _S68 / max(_S54, length(_S51) / 2.0f);
    var _S72 : f32 = sine(_S70);
    var _S73 : f32 = cosSubClamped(_S72, _S70, _S61, _S60);
    var _S74 : bool = (dot(normal_0, normal_0)) == 0.0f;
    var _S75 : f32 = select(_S73, 1.0f, _S74);
    return max(_S71 * _S75, 0.0f);
}

fn childShare( first_0 : LightBounds,  second_0 : LightBounds,  p_1 : vec3<f32>,  normal_1 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S76 : f32 = importance(first_0, p_1, normal_1);
    var _S77 : f32 = importance(second_0, p_1, normal_1);
    var _S78 : vec2<f32> = vec2<f32>(_S76, _S77);
    var _S79 : f32 = _S78[child_0] / (_S76 + _S77);
    var _S80 : bool = (_S78[child_0]) > 0.0f;
    var _S81 : f32 = select(0.0f, _S79, _S80);
    return _S81;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_0 : f32,  p_2 : vec3<f32>) -> f32
{
    var _S82 : vec3<f32> = center_0 - p_2;
    var _S83 : f32 = radius_0 * radius_0 / dot(_S82, _S82);
    var _S84 : bool = _S83 >= 1.0f;
    if(_S84)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S83)) / (6.28318548202514648f * _S83);
}

fn solidAngle( probability_0 : f32,  normal_2 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    var _S85 : f32 = dot(toward_0, toward_0);
    return 2.0f * probability_0 * _S85 * sqrt(_S85) / abs(dot(normal_2, toward_0));
}

fn lightPdf_0( origin_2 : vec3<f32>,  smooth_n_2 : vec3<f32>,  start_1 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S86 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S87 : vec2<u32> = _S86.xy;
    var n_1 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S87;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S88 : vec4<u32> = (access_light_tree(4u + 4u * (n_1)));
        if((_S88.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S89 : u32 = (access_light_tree(3u + 4u * (n_1)).w);
        var _S90 : u32 = n_1 + u32(1);
        var _S91 : LightBounds = (lightBounds((_S90)));
        var _S92 : LightBounds = (lightBounds((_S89)));
        var _S93 : u32 = trail_0.x;
        var _S94 : u32 = (_S93 & (u32(1)));
        var _S95 : f32 = childShare(_S91, _S92, origin_2, smooth_n_2, _S94);
        var probability_2 : f32 = probability_1 * _S95;
        var _S96 : bool = _S94 == u32(1);
        var _S97 : u32 = select(_S90, _S89, _S96);
        var _S98 : u32 = trail_0.y;
        var _S99 : vec2<u32> = vec2<u32>((((_S93 >> (u32(1)))) | (((_S98 << (u32(31)))))), (_S98 >> (u32(1))));
        n_1 = _S97;
        trail_0 = _S99;
        probability_1 = probability_2;
    }
    var _S100 : bool = (((_S86).z == (n_1)));
    var _S101 : bool = !_S100;
    var _S102 : bool;
    if(_S101)
    {
        _S102 = true;
    }
    else
    {
        var _S103 : LightBounds = (lightBounds((n_1)));
        var _S104 : f32 = importance(_S103, origin_2, smooth_n_2);
        _S102 = !(_S104 > 0.0f);
    }
    if(_S102)
    {
        _S102 = true;
    }
    else
    {
        var _S105 : bool = (dot(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S105)
        {
            _S102 = !((dot(smooth_n_2, light_point_0 - origin_2)) > 0.0f);
        }
        else
        {
            _S102 = false;
        }
    }
    if(_S102)
    {
        return 0.0f;
    }
    var _S106 : vec4<u32> = (access_light_tree(4u + 4u * (n_1)));
    var _S107 : bool = (_S106.x) == u32(2);
    if(_S107)
    {
        var _S108 : Light = (lights[(_S106.y)]);
        var _S109 : f32 = sphereDensity(_S108.position, _S108.variance, start_1);
        return probability_1 * _S109;
    }
    var _S110 : u32 = _S106.y;
    var _S111 : u32 = ((instance_uint[(_S110) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
    var _S112 : mat3x3<f32> = (worldTriangle((_S110), (_S111 + _S106.z)));
    var _S113 : f32 = solidAngle(probability_1, cross(_S112[i32(1)] - _S112[i32(0)], _S112[i32(2)] - _S112[i32(0)]), light_point_0 - start_1);
    return _S113;
}

fn powerHeuristic( a_0 : f32,  b_0 : f32) -> f32
{
    var _S114 : f32 = 1.0f / (1.0f + b_0 / a_0 * (b_0 / a_0));
    var _S115 : bool = b_0 > 0.0f;
    var _S116 : f32 = select(1.0f, _S114, _S115);
    return _S116;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_0 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S117 : u32 = (lightSlot((hit_0)));
    var _S118 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S117, light_point_1);
    var _S119 : f32 = powerHeuristic(vertex_0.pdf, _S118);
    return _S119;
}

struct TreeSample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     density : f32,
     random_state : u32,
};

fn TreeSample_x24init_0( dir_3 : vec3<f32>,  radiance_1 : vec3<f32>,  density_0 : f32,  random_state_2 : u32) -> TreeSample
{
    var _S120 : TreeSample;
    _S120.dir = dir_3;
    _S120.radiance = radiance_1;
    _S120.density = density_0;
    _S120.random_state = random_state_2;
    return _S120;
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S121 : Random;
    _S121.state = state_0;
    _S121.value = value_0;
    return _S121;
}

fn pcg( state_1 : u32) -> Random
{
    var _S122 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S123 : u32 = hash(state_1);
    return Random_x24init_0(_S122, f32(_S123) / 4.294967296e+09f);
}

fn pickChild( first_1 : LightBounds,  second_1 : LightBounds,  p_3 : vec3<f32>,  normal_3 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S124 : f32 = importance(first_1, p_3, normal_3);
    var _S125 : f32 = importance(second_1, p_3, normal_3);
    var _S126 : vec2<f32> = vec2<f32>(_S124, _S125);
    var _S127 : bool = _S124 == 0.0f;
    var _S128 : bool;
    if(_S127)
    {
        _S128 = _S125 == 0.0f;
    }
    else
    {
        _S128 = false;
    }
    if(_S128)
    {
        return u32(2);
    }
    var _S129 : f32 = _S124 + _S125;
    var _S130 : bool = _S125 > 0.0f;
    if(_S130)
    {
        _S128 = ((*pick_0) * _S129) >= _S124;
    }
    else
    {
        _S128 = false;
    }
    var _S131 : u32 = select(u32(0), u32(1), _S128);
    var _S132 : f32 = min(((*pick_0) * _S129 - f32(_S131) * _S124) / _S126[_S131], 0.99999994039535522f);
    (*pick_0) = _S132;
    var _S133 : f32 = (*probability_3) * (_S126[_S131] / _S129);
    (*probability_3) = _S133;
    return _S131;
}

fn tangentToWorld( v_0 : vec3<f32>,  n_2 : vec3<f32>) -> vec3<f32>
{
    const a_1 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S134 : bool = (abs(dot(n_2, a_1))) > 0.9999847412109375f;
    var a_2 : vec3<f32>;
    if(_S134)
    {
        const _S135 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_2 = _S135;
    }
    else
    {
        a_2 = a_1;
    }
    var _S136 : vec3<f32> = (normalize((cross(n_2, a_2))));
    var _S137 : vec3<f32> = cross(n_2, _S136);
    return vec3<f32>(v_0.x) * _S136 + vec3<f32>(v_0.y) * n_2 + vec3<f32>(v_0.z) * _S137;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_4 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S138 : vec3<f32> = center_1 - p_4;
    var _S139 : f32 = radius_1 * radius_1 / dot(_S138, _S138);
    var _S140 : f32 = u1_0 * _S139 / (1.0f + sqrt(max(1.0f - _S139, 0.0f)));
    var _S141 : f32 = 2.0f * u1_0;
    var _S142 : bool = _S139 >= 1.0f;
    var _S143 : f32 = select(_S140, _S141, _S142);
    var _S144 : f32 = sqrt(max(_S143 * (2.0f - _S143), 0.0f));
    var _S145 : f32 = 6.28318548202514648f * u2_0;
    var _S146 : vec3<f32> = vec3<f32>(_S144 * cos(_S145), 1.0f - _S143, _S144 * sin(_S145));
    var _S147 : vec3<f32> = (normalize((_S138)));
    var _S148 : vec3<f32> = tangentToWorld(_S146, _S147);
    return _S148;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S149 : vec3<f32> = center_2 - ray_0.origin;
    var _S150 : f32 = dot(_S149, ray_0.unit_direction);
    var _S151 : f32 = dot(_S149, _S149) - _S150 * _S150;
    var _S152 : f32 = radius_3 * radius_3;
    var _S153 : bool = _S151 > _S152;
    if(_S153)
    {
        return 4.294967296e+09f;
    }
    var _S154 : f32 = sqrt(_S152 - _S151);
    var _S155 : f32 = _S150 - _S154;
    var _S156 : f32 = _S150 + _S154;
    var _S157 : bool = _S155 > 0.0000152587890625f;
    var _S158 : bool;
    if(_S157)
    {
        _S158 = _S155 < max_len_0;
    }
    else
    {
        _S158 = false;
    }
    if(_S158)
    {
        return _S155;
    }
    var _S159 : bool = _S156 > 0.0000152587890625f;
    if(_S159)
    {
        _S158 = _S156 < max_len_0;
    }
    else
    {
        _S158 = false;
    }
    if(_S158)
    {
        return _S156;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_3 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_offset_1 : f32,  light_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S160 : vec3<f32> = (normalize((light_dir_0)));
    var _S161 : bool = (dot(smooth_n_3, _S160)) < 0.0f;
    if(_S161)
    {
        return vec3<f32>(0.0f);
    }
    var _S162 : vec3<f32> = origin_3 + vec3<f32>(geometry_offset_1) * smooth_n_3;
    var _S163 : Ray = Ray_x24init_0(_S162, _S160);
    var _S164 : f32 = shadowLength(light_dir_0);
    var _S165 : vec3<f32> = (shadowTransmittance((_S163), (_S164)));
    return _S165;
}

fn sampleLightTree_0( origin_4 : vec3<f32>,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  geometry_offset_2 : f32,  sided_0 : bool,  init_random_state_0 : u32) -> TreeSample
{
    var _S166 : Random = pcg(init_random_state_0);
    var _S167 : Random = pcg(_S166.state);
    var _S168 : Random = pcg(_S167.state);
    var _S169 : vec3<f32> = vec3<f32>(0.0f);
    var _S170 : TreeSample = TreeSample_x24init_0(_S169, _S169, 0.0f, _S168.state);
    var sample_0 : TreeSample = _S170;
    var _S171 : vec3<f32> = select(smooth_n_4, _S169, sided_0);
    var _S172 : vec3<f32> = vec3<f32>(geometry_offset_2);
    var _S173 : vec3<f32> = origin_4 + _S172 * smooth_n_4;
    var pick_1 : f32 = _S166.value;
    var probability_4 : f32 = 1.0f;
    var n_3 : u32 = u32(0);
    loop
    {
        var _S174 : vec4<u32> = (access_light_tree(4u + 4u * (n_3)));
        if((_S174.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S175 : u32 = (access_light_tree(3u + 4u * (n_3)).w);
        var _S176 : u32 = n_3 + u32(1);
        var _S177 : LightBounds = (lightBounds((_S176)));
        var _S178 : LightBounds = (lightBounds((_S175)));
        var _S179 : u32 = pickChild(_S177, _S178, origin_4, _S171, &(pick_1), &(probability_4));
        var _S180 : bool = _S179 > u32(1);
        if(_S180)
        {
            return sample_0;
        }
        var _S181 : bool = _S179 == u32(1);
        var _S182 : u32 = select(_S176, _S175, _S181);
        n_3 = _S182;
    }
    var _S183 : bool = n_3 == u32(0);
    var _S184 : bool;
    if(_S183)
    {
        var _S185 : LightBounds = (lightBounds((u32(0))));
        var _S186 : f32 = importance(_S185, origin_4, _S171);
        _S184 = !(_S186 > 0.0f);
    }
    else
    {
        _S184 = false;
    }
    if(_S184)
    {
        return sample_0;
    }
    var _S187 : vec4<u32> = (access_light_tree(4u + 4u * (n_3)));
    var _S188 : bool = (_S187.x) == u32(2);
    var start_2 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    if(_S188)
    {
        var _S189 : Light = (lights[(_S187.y)]);
        if(sided_0)
        {
            var _S190 : f32 = (sign((dot(geometry_n_1, _S189.position - origin_4))));
            var lift_n_1 : vec3<f32> = smooth_n_4 * vec3<f32>(_S190);
            var _S191 : vec3<f32> = origin_4 + _S172 * lift_n_1;
            start_2 = _S191;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S173;
            lift_n_0 = smooth_n_4;
        }
        var _S192 : bool = (_S189.variance) == 0.0f;
        if(_S192)
        {
            var _S193 : vec3<f32> = _S189.position - start_2;
            var _S194 : vec3<f32> = (normalize((_S193)));
            sample_0.dir = _S194;
            var _S195 : vec3<f32> = _S189.color * vec3<f32>(_S189.intensity) / vec3<f32>((dot(_S193, _S193) * probability_4));
            sample_0.radiance = _S195;
            shadow_1 = _S193;
        }
        else
        {
            var _S196 : vec3<f32> = sampleSphere(_S189.position, _S189.variance, start_2, _S167.value, _S168.value);
            sample_0.dir = _S196;
            var _S197 : f32 = sphereDensity(_S189.position, _S189.variance, start_2);
            var _S198 : f32 = probability_4 * _S197;
            sample_0.density = _S198;
            var _S199 : vec3<f32> = pointLightRadiance(_S189.color, _S189.intensity, _S189.variance);
            var _S200 : vec3<f32> = _S199 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S200;
            var _S201 : f32 = raySphere_0(_S189.position, _S189.variance, Ray_x24init_0(start_2, sample_0.dir), 4.294967296e+09f);
            var _S202 : vec3<f32> = sample_0.dir * vec3<f32>(_S201);
            shadow_1 = _S202;
        }
    }
    else
    {
        var _S203 : u32 = _S187.y;
        var _S204 : u32 = ((instance_uint[(_S203) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S205 : u32 = _S204 + _S187.z;
        var _S206 : mat3x3<f32> = (worldTriangle((_S203), (_S205)));
        var _S207 : f32 = sqrt(_S167.value);
        var _S208 : vec2<f32> = vec2<f32>(_S207 * (1.0f - _S168.value), _S207 * _S168.value);
        var _S209 : vec3<f32> = (((_S206) * (vec3<f32>(1.0f - _S207, _S208))));
        if(sided_0)
        {
            var _S210 : f32 = (sign((dot(geometry_n_1, _S209 - origin_4))));
            var lift_n_2 : vec3<f32> = smooth_n_4 * vec3<f32>(_S210);
            var _S211 : vec3<f32> = origin_4 + _S172 * lift_n_2;
            start_2 = _S211;
            lift_n_0 = lift_n_2;
        }
        else
        {
            var _S212 : bool = !((dot(smooth_n_4, _S209 - origin_4)) > 0.0f);
            if(_S212)
            {
                return sample_0;
            }
            start_2 = _S173;
            lift_n_0 = smooth_n_4;
        }
        var _S213 : Surface = (surfaceAt((Hit_x24init_0(_S208, _S203, _S205, u32(0), 0.0f)), (_S209), (_S168.state)));
        sample_0.random_state = _S213.random_state;
        var _S214 : vec3<f32> = _S209 - start_2;
        var _S215 : vec3<f32> = (normalize((_S214)));
        sample_0.dir = _S215;
        var _S216 : f32 = solidAngle(probability_4, cross(_S206[i32(1)] - _S206[i32(0)], _S206[i32(2)] - _S206[i32(0)]), _S214);
        sample_0.density = _S216;
        var _S217 : vec3<f32> = emitted_0(_S213.material.emissive, sample_0.dir, _S213.smooth_n);
        var _S218 : vec3<f32> = select(_S217, _S169, _S213.skip);
        var _S219 : vec3<f32> = _S218 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S219;
        shadow_1 = _S214;
    }
    var _S220 : vec3<f32> = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_2, shadow_1);
    var _S221 : vec3<f32> = sample_0.radiance * _S220;
    var _S222 : bool = (all((_S220 == _S169)));
    var _S223 : vec3<f32> = select(_S221, _S169, _S222);
    sample_0.radiance = _S223;
    return sample_0;
}

struct AnisotropicFrame
{
     tangent : vec3<f32>,
     alphas : vec2<f32>,
};

fn AnisotropicFrame_x24init_0( tangent_1 : vec3<f32>,  alphas_0 : vec2<f32>) -> AnisotropicFrame
{
    var _S224 : AnisotropicFrame;
    _S224.tangent = tangent_1;
    _S224.alphas = alphas_0;
    return _S224;
}

fn anisotropicFrame( material_4 : Material,  n_i_0 : vec3<f32>) -> AnisotropicFrame
{
    var _S225 : f32 = material_4.roughness;
    var _S226 : f32 = _S225 * _S225;
    var _S227 : bool = (material_4.anisotropy) == 0.0f;
    var _S228 : bool;
    if(_S227)
    {
        _S228 = true;
    }
    else
    {
        _S228 = !(_S226 > 0.0f);
    }
    if(_S228)
    {
        return AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f));
    }
    var _S229 : vec3<f32> = material_4.tangent - n_i_0 * vec3<f32>(dot(n_i_0, material_4.tangent));
    var _S230 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_i_0);
    var _S231 : bool = (dot(_S229, _S229)) > 0.0f;
    var _S232 : vec3<f32> = select(_S230, _S229, _S231);
    var _S233 : vec3<f32> = (normalize((_S232)));
    var _S234 : f32 = 6.28318548202514648f * material_4.anisotropic_rotation;
    var _S235 : f32 = sqrt(1.0f - 0.89999997615814209f * abs(material_4.anisotropy));
    var _S236 : f32 = 1.0f / _S235;
    var _S237 : bool = (material_4.anisotropy) < 0.0f;
    var _S238 : f32 = select(_S235, _S236, _S237);
    return AnisotropicFrame_x24init_0(_S233 * vec3<f32>(cos(_S234)) + cross(n_i_0, _S233) * vec3<f32>(sin(_S234)), vec2<f32>(_S226 / _S238, _S226 * _S238));
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_1 : f32) -> SheenProfile
{
    var _S239 : SheenProfile;
    _S239.on = on_0;
    _S239.albedo = albedo_1;
    return _S239;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_1 : vec3<f32>,  n_i_1 : vec3<f32>,  material_5 : Material) -> SheenProfile
{
    var _S240 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S241 : f32 = rgb_to_greyscale(material_5.sheen);
    var _S242 : bool = _S241 > 0.0f;
    var profile_0 : SheenProfile;
    if(_S242)
    {
        var _S243 : f32 = clamp(sqrt(max(dot(n_i_1, v_1), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S244 : u32 = min(u32(_S243), u32(22));
        var _S245 : f32 = sqrt(0.05000000074505806f);
        var _S246 : f32 = sqrt(0.00999999977648258f);
        var _S247 : bool = (material_5.velvet) > 0.0f;
        var _S248 : f32 = select(_S245, _S246, _S247);
        var _S249 : f32 = (clamp(sqrt(max(material_5.sheen_roughness, 0.0f)), _S248, 1.0f) - _S248) / (1.0f - _S248) * 23.0f;
        var _S250 : u32 = min(u32(_S249), u32(22));
        var _S251 : u32 = _S244 * u32(24) + _S250;
        var _S252 : f32 = _S243 - f32(_S244);
        var _S253 : f32 = _S249 - f32(_S250);
        if(_S247)
        {
            var _S254 : u32 = _S251 + u32(24);
            var _S255 : f32 = VELVET_ALBEDO_0[_S251] + (VELVET_ALBEDO_0[_S254] - VELVET_ALBEDO_0[_S251]) * _S252;
            var _S256 : u32 = _S251 + u32(1);
            var _S257 : f32 = VELVET_ALBEDO_0[_S256] + (VELVET_ALBEDO_0[_S254 + u32(1)] - VELVET_ALBEDO_0[_S256]) * _S252;
            var _S258 : SheenProfile = SheenProfile_x24init_0(true, _S255 + (_S257 - _S255) * _S253);
            profile_0 = _S258;
        }
        else
        {
            var _S259 : u32 = _S251 + u32(24);
            var _S260 : f32 = SHEEN_ALBEDO_0[_S251] + (SHEEN_ALBEDO_0[_S259] - SHEEN_ALBEDO_0[_S251]) * _S252;
            var _S261 : u32 = _S251 + u32(1);
            var _S262 : f32 = SHEEN_ALBEDO_0[_S261] + (SHEEN_ALBEDO_0[_S259 + u32(1)] - SHEEN_ALBEDO_0[_S261]) * _S252;
            var _S263 : SheenProfile = SheenProfile_x24init_0(true, exp(_S260 + (_S262 - _S260) * _S253));
            profile_0 = _S263;
        }
    }
    else
    {
        profile_0 = _S240;
    }
    return profile_0;
}

struct BSDFLobes
{
     v_dot_h : f32,
     n_dot_h : f32,
     refracted : vec3<f32>,
     F : vec3<f32>,
     F_greyscale : f32,
     reflect_weight : f32,
     diffuse_weight : vec3<f32>,
     refract_weight : vec3<f32>,
     p_diffuse : f32,
     p_reflect : f32,
     p_refract : f32,
     translucent_share : f32,
     sheen : vec3<f32>,
     p_sheen_velvet : f32,
     view : vec3<f32>,
     tangent : vec3<f32>,
     alphas : vec2<f32>,
     visible : f32,
};

fn BSDFLobes_x24init_0( v_dot_h_0 : f32,  n_dot_h_0 : f32,  refracted_0 : vec3<f32>,  F_0 : vec3<f32>,  F_greyscale_0 : f32,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  translucent_share_0 : f32,  sheen_1 : vec3<f32>,  p_sheen_velvet_0 : f32,  view_0 : vec3<f32>,  tangent_2 : vec3<f32>,  alphas_1 : vec2<f32>,  visible_0 : f32) -> BSDFLobes
{
    var _S264 : BSDFLobes;
    _S264.v_dot_h = v_dot_h_0;
    _S264.n_dot_h = n_dot_h_0;
    _S264.refracted = refracted_0;
    _S264.F = F_0;
    _S264.F_greyscale = F_greyscale_0;
    _S264.reflect_weight = reflect_weight_0;
    _S264.diffuse_weight = diffuse_weight_0;
    _S264.refract_weight = refract_weight_0;
    _S264.p_diffuse = p_diffuse_0;
    _S264.p_reflect = p_reflect_0;
    _S264.p_refract = p_refract_0;
    _S264.translucent_share = translucent_share_0;
    _S264.sheen = sheen_1;
    _S264.p_sheen_velvet = p_sheen_velvet_0;
    _S264.view = view_0;
    _S264.tangent = tangent_2;
    _S264.alphas = alphas_1;
    _S264.visible = visible_0;
    return _S264;
}

fn anisotropicLocal( w_1 : vec3<f32>,  t_0 : vec3<f32>,  n_4 : vec3<f32>) -> vec3<f32>
{
    return vec3<f32>(dot(w_1, t_0), dot(w_1, cross(n_4, t_0)), dot(w_1, n_4));
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_0 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S265 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z))));
    var _S266 : f32 = _S265.x;
    var _S267 : f32 = _S265.y;
    var _S268 : f32 = _S266 * _S266 + _S267 * _S267;
    const _S269 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S270 : vec3<f32> = vec3<f32>(- _S267, _S266, 0.0f);
    var _S271 : f32 = (inverseSqrt((_S268)));
    var _S272 : vec3<f32> = _S270 * vec3<f32>(_S271);
    var _S273 : bool = _S268 > 0.0f;
    var _S274 : vec3<f32> = select(_S269, _S272, _S273);
    var _S275 : vec3<f32> = cross(_S265, _S274);
    var _S276 : f32 = sqrt(U1_0);
    var _S277 : f32 = 6.28318548202514648f * U2_0;
    var _S278 : f32 = _S276 * cos(_S277);
    var t2_0 : f32 = _S276 * sin(_S277);
    var _S279 : f32 = 0.5f * (1.0f + _S265.z);
    var t2_1 : f32 = (1.0f - _S279) * sqrt(max(0.0f, 1.0f - _S278 * _S278)) + _S279 * t2_0;
    var _S280 : vec3<f32> = vec3<f32>(_S278) * _S274 + vec3<f32>(t2_1) * _S275;
    var _S281 : f32 = ((_S278));
    var _S282 : f32 = ((_S278));
    var _S283 : vec3<f32> = _S280 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S281 * _S282 - t2_1 * t2_1))) * _S265;
    var _S284 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * _S283.x, alpha_0 * _S283.y, max(0.0f, _S283.z)))));
    return _S284;
}

fn worldToTangent( v_2 : vec3<f32>,  n_5 : vec3<f32>) -> vec3<f32>
{
    const a_3 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S285 : bool = (abs(dot(n_5, a_3))) > 0.9999847412109375f;
    var a_4 : vec3<f32>;
    if(_S285)
    {
        const _S286 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_4 = _S286;
    }
    else
    {
        a_4 = a_3;
    }
    var _S287 : vec3<f32> = (normalize((cross(n_5, a_4))));
    var _S288 : vec3<f32> = cross(n_5, _S287);
    return vec3<f32>(dot(v_2, _S287), dot(v_2, n_5), dot(v_2, _S288));
}

fn sampleHalfVector( v_3 : vec3<f32>,  n_i_2 : vec3<f32>,  alpha_1 : f32,  frame_0 : AnisotropicFrame,  random_state_3 : ptr<function, u32>) -> vec3<f32>
{
    var _S289 : Random = pcg((*random_state_3));
    var _S290 : Random = pcg(_S289.state);
    (*random_state_3) = _S290.state;
    var _S291 : f32 = frame_0.alphas.x;
    var _S292 : bool = _S291 > 0.0f;
    if(_S292)
    {
        var _S293 : vec3<f32> = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        var _S294 : f32 = frame_0.alphas.y;
        var _S295 : vec3<f32> = (normalize((vec3<f32>(_S291 * _S293.x, _S294 * _S293.y, _S293.z))));
        var _S296 : vec3<f32> = sampleGGXVNDF(_S295, 1.0f, _S289.value, _S290.value);
        var _S297 : vec3<f32> = (normalize((vec3<f32>(_S291 * _S296.x, _S294 * _S296.y, _S296.z))));
        return vec3<f32>(_S297.x) * frame_0.tangent + vec3<f32>(_S297.y) * cross(n_i_2, frame_0.tangent) + vec3<f32>(_S297.z) * n_i_2;
    }
    var _S298 : vec3<f32> = worldToTangent(v_3, n_i_2);
    var _S299 : vec3<f32> = sampleGGXVNDF(_S298.xzy, alpha_1, _S289.value, _S290.value);
    var _S300 : vec3<f32> = _S299.xzy;
    var _S301 : vec3<f32> = tangentToWorld(_S300, n_i_2);
    return _S301;
}

fn sampledHalf( in_dir_0 : vec3<f32>,  n_6 : vec3<f32>,  material_6 : Material,  random_state_4 : u32,  frame_1 : AnisotropicFrame) -> vec3<f32>
{
    var state_2 : u32 = random_state_4;
    var _S302 : vec3<f32> = ((-(in_dir_0)));
    var _S303 : f32 = (sign((dot(n_6, _S302))));
    var _S304 : f32 = material_6.roughness;
    var _S305 : vec3<f32> = sampleHalfVector(_S302, n_6 * vec3<f32>(_S303), _S304 * _S304, frame_1, &(state_2));
    return _S305;
}

fn refractedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>,  n_7 : vec3<f32>,  eta_i_2 : f32,  eta_o_2 : f32) -> vec3<f32>
{
    var _S306 : vec3<f32> = ((-(in_dir_1)));
    var _S307 : vec3<f32> = ((-(vec3<f32>(eta_i_2) * _S306 + vec3<f32>(eta_o_2) * out_dir_0)));
    var _S308 : vec3<f32> = (normalize((_S307)));
    var _S309 : f32 = (sign((dot(n_7, _S306))));
    var _S310 : f32 = (sign((dot(_S307, n_7 * vec3<f32>(_S309)))));
    return _S308 * vec3<f32>(_S310);
}

fn reflectedHalf( in_dir_2 : vec3<f32>,  out_dir_1 : vec3<f32>) -> vec3<f32>
{
    var _S311 : vec3<f32> = ((-(in_dir_2)));
    var _S312 : vec3<f32> = (normalize((_S311 + out_dir_1)));
    return _S312;
}

fn smithG1( alpha_2 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S313 : f32 = alpha_2 * alpha_2;
    var _S314 : f32 = 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S313 + (1.0f - _S313) * n_dot_x_0 * n_dot_x_0));
    var _S315 : bool = alpha_2 > 0.0f;
    var _S316 : f32 = select(1.0f, _S314, _S315);
    return _S316;
}

fn anisotropicG1( w_2 : vec3<f32>,  alphas_2 : vec2<f32>) -> f32
{
    var _S317 : f32 = max(w_2.z, 0.0f);
    return 2.0f * _S317 / (_S317 + length(vec3<f32>(alphas_2.x * w_2.x, alphas_2.y * w_2.y, _S317)));
}

fn anisotropicD( h_0 : vec3<f32>,  alphas_3 : vec2<f32>) -> f32
{
    var _S318 : f32 = alphas_3.x;
    var _S319 : f32 = h_0.x / _S318;
    var _S320 : f32 = alphas_3.y;
    var _S321 : f32 = h_0.y / _S320;
    var _S322 : f32 = h_0.z;
    var _S323 : f32 = _S319 * _S319 + _S321 * _S321 + _S322 * _S322;
    return 1.0f / max(3.14159274101257324f * _S318 * _S320 * _S323 * _S323, 1.17549435082228751e-38f);
}

fn bsdfLobes( in_dir_3 : vec3<f32>,  v_4 : vec3<f32>,  n_i_3 : vec3<f32>,  ggx_n_0 : vec3<f32>,  material_7 : Material,  eta_i_3 : f32,  eta_o_3 : f32,  frame_2 : AnisotropicFrame,  sheen_profile_0 : SheenProfile) -> BSDFLobes
{
    var _S324 : f32 = dot(ggx_n_0, v_4);
    var _S325 : f32 = dot(n_i_3, ggx_n_0);
    var _S326 : f32 = eta_i_3 / eta_o_3;
    var _S327 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S326))));
    var _S328 : f32 = min(sqrt(material_7.specular_level) * abs(eta_i_3 - eta_o_3) / (eta_i_3 + eta_o_3), 0.9999847412109375f);
    var _S329 : f32 = _S328 * _S328;
    var _S330 : f32 = (1.0f + _S328) / (1.0f - _S328);
    var _S331 : f32 = abs(_S324);
    var _S332 : bool = eta_i_3 > eta_o_3;
    var _S333 : f32 = select(1.0f, _S330, _S332);
    var _S334 : f32 = select(_S330, 1.0f, _S332);
    var _S335 : f32 = fresnel(_S331, _S333, _S334);
    var _S336 : bool = (eta_i_3 * eta_i_3 * (1.0f - _S324 * _S324)) >= (eta_o_3 * eta_o_3);
    var _S337 : vec3<f32> = material_7.specular_tint * vec3<f32>(_S329);
    var _S338 : vec3<f32> = vec3<f32>(1.0f);
    var _S339 : vec3<f32> = _S337 + (_S338 - _S337) * vec3<f32>((_S335 - _S329)) / vec3<f32>((1.0f - _S329));
    var _S340 : vec3<f32> = vec3<f32>(1.0f);
    var _S341 : vec3<f32> = select(_S339, _S340, _S336);
    var _S342 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_2 : vec3<f32>;
    var view_1 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S343 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S344 : vec3<f32> = _S338 - material_7.sheen * vec3<f32>(_S343);
        var _S345 : f32 = rgb_to_greyscale(material_7.sheen);
        var _S346 : f32 = _S345 * _S343;
        var _S347 : vec3<f32> = material_7.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S344;
        sheen_component_0 = _S346;
        sheen_2 = _S347;
        view_1 = v_4;
    }
    else
    {
        scale_0 = _S340;
        sheen_component_0 = 0.0f;
        sheen_2 = _S342;
        view_1 = _S342;
    }
    var _S348 : f32 = frame_2.alphas.x;
    var _S349 : f32 = sqrt(min(_S348, frame_2.alphas.y));
    var _S350 : bool = _S348 > 0.0f;
    var _S351 : f32 = select(material_7.roughness, _S349, _S350);
    var _S352 : f32 = _S351 * _S351;
    var _S353 : f32 = pow(_S352, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S352) / (1.0f + 1.28094995021820068f * _S352);
    var _S354 : bool = _S352 > 0.0f;
    var _S355 : f32 = select(0.0f, _S353, _S354);
    var _S356 : f32 = clamp(dot(n_i_3, v_4), 0.0f, 1.0f);
    var _S357 : f32 = _S352 * _S351;
    var _S358 : f32 = min(1.00064504146575928f - _S351 * (0.00375499995425344f + _S356 * (-0.04133399948477745f + _S356 * (-0.90938502550125122f + _S356 * 0.35275399684906006f))) - _S352 * (0.27602800726890564f + _S356 * (1.27023398876190186f + _S356 * 0.04740000143647194f)) - _S357 * (0.31452900171279907f - _S356 * 0.34830701351165771f) + _S357 * _S351 * 0.27229699492454529f, 1.0f);
    var _S359 : vec3<f32> = min(_S338 / (_S338 - material_7.albedo * vec3<f32>(_S355)), vec3<f32>((1.0f / max(_S358, 0.0000152587890625f))));
    var _S360 : vec3<f32> = (mix((_S341), (material_7.albedo * _S359), (material_7.metallic)));
    var F_1 : vec3<f32> = _S360 * scale_0;
    var _S361 : f32 = rgb_to_greyscale(F_1);
    var _S362 : vec3<f32> = reflect(in_dir_3, ggx_n_0);
    var _S363 : f32 = smithG1(material_7.roughness * material_7.roughness, max(dot(n_i_3, _S362), 0.0f));
    var G1_l_0 : f32;
    if(_S350)
    {
        var _S364 : vec3<f32> = anisotropicLocal(_S362, frame_2.tangent, n_i_3);
        var _S365 : f32 = anisotropicG1(_S364, frame_2.alphas);
        G1_l_0 = _S365;
    }
    else
    {
        G1_l_0 = _S363;
    }
    var _S366 : f32 = 1.0f - material_7.metallic;
    var _S367 : vec3<f32> = vec3<f32>(((1.0f - material_7.transmission) * _S366)) * (_S338 - _S341 * vec3<f32>(G1_l_0)) * scale_0;
    var _S368 : vec3<f32> = vec3<f32>((material_7.transmission * _S366)) * (_S338 - _S341) * scale_0;
    var _S369 : f32 = max(_S361, 0.0f);
    var _S370 : f32 = rgb_to_greyscale(_S367);
    var _S371 : f32 = max(_S370, 0.0f);
    var _S372 : f32 = rgb_to_greyscale(_S368);
    var _S373 : f32 = (sign((length(_S327))));
    var _S374 : f32 = max(_S372 * _S373, 0.0f);
    var _S375 : f32 = _S369 + _S371 + _S374;
    var _S376 : f32 = min(sheen_component_0, 1.0f);
    var _S377 : bool = sheen_component_0 > 0.0f;
    var _S378 : bool;
    if(_S377)
    {
        _S378 = !(_S375 > 0.0f);
    }
    else
    {
        _S378 = false;
    }
    var _S379 : f32 = select(_S376, 1.0f, _S378);
    var _S380 : f32 = (1.0f - _S379) / max(_S375, 0.0000152587890625f);
    var _S381 : f32 = _S371 * _S380;
    var _S382 : f32 = _S369 * _S380;
    var _S383 : f32 = _S374 * _S380;
    var visible_1 : f32;
    if(_S350)
    {
        var _S384 : vec3<f32> = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        var _S385 : f32 = anisotropicG1(_S384, frame_2.alphas);
        var _S386 : vec3<f32> = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        var _S387 : f32 = anisotropicD(_S386, frame_2.alphas);
        var _S388 : f32 = _S385 * _S387;
        visible_1 = _S388;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S324, _S325, _S327, F_1, _S361, 1.0f, _S367, _S368, _S381, _S382, _S383, 0.0f, sheen_2, _S379, view_1, frame_2.tangent, frame_2.alphas, visible_1);
}

fn translucentShare( material_8 : Material) -> f32
{
    var _S389 : f32 = rgb_to_greyscale(material_8.translucent);
    var _S390 : f32 = rgb_to_greyscale(material_8.albedo);
    var _S391 : f32 = _S389 / (_S390 + _S389);
    var _S392 : bool = _S389 > 0.0f;
    var _S393 : f32 = select(0.0f, _S391, _S392);
    return _S393;
}

fn diffusePDF( n_i_dot_l_0 : f32,  l_dot_h_0 : f32,  n_i_dot_v_0 : f32,  alpha_3 : f32,  lobes_0 : BSDFLobes,  eta_i_4 : f32,  eta_o_4 : f32) -> f32
{
    var _S394 : f32 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S395 : f32 = lobes_0.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S396 : f32 = 1.0f - lobes_0.translucent_share;
    var _S397 : bool = n_i_dot_l_0 < 0.0f;
    var _S398 : f32 = select(_S396, lobes_0.translucent_share, _S397);
    var _S399 : f32 = _S395 * _S398;
    var _S400 : bool = (lobes_0.translucent_share) > 0.0f;
    var _S401 : f32 = select(_S394, _S399, _S400);
    var _S402 : bool = n_i_dot_v_0 > 0.0f;
    var _S403 : f32 = select(0.0f, _S401, _S402);
    return _S403;
}

fn diffuseBSDF( l_0 : vec3<f32>,  n_i_4 : vec3<f32>,  alpha_4 : f32,  material_9 : Material,  lobes_1 : BSDFLobes) -> vec3<f32>
{
    var _S404 : bool = (dot(n_i_4, l_0)) < 0.0f;
    var _S405 : vec3<f32> = select(material_9.albedo, material_9.translucent, _S404);
    var _S406 : f32 = 1.0f - lobes_1.translucent_share;
    var _S407 : f32 = select(_S406, lobes_1.translucent_share, _S404);
    var _S408 : vec3<f32> = _S405 / vec3<f32>(_S407);
    var _S409 : bool = (lobes_1.translucent_share) > 0.0f;
    var _S410 : vec3<f32> = select(material_9.albedo, _S408, _S409);
    return lobes_1.diffuse_weight * _S410 / vec3<f32>(lobes_1.p_diffuse);
}

fn trowbridgeReitz( alpha_5 : f32,  n_dot_h_1 : f32) -> f32
{
    var _S411 : f32 = alpha_5 * alpha_5;
    var _S412 : f32 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S411 * n_dot_h_1 * n_dot_h_1;
    return _S411 / max(3.14159274101257324f * _S412 * _S412, 1.17549435082228751e-38f);
}

fn vndfPDF( n_i_dot_v_1 : f32,  alpha_6 : f32,  lobes_2 : BSDFLobes) -> f32
{
    var _S413 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S414 : f32 = _S413 * lobes_2.v_dot_h;
    var _S415 : f32 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    var _S416 : f32 = _S414 * _S415 / n_i_dot_v_1;
    var _S417 : bool = alpha_6 > 0.0f;
    var _S418 : bool;
    if(_S417)
    {
        _S418 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S418 = false;
    }
    if(_S418)
    {
        _S418 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S418 = false;
    }
    if(_S418)
    {
        _S418 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S418 = false;
    }
    var _S419 : f32 = select(0.0f, _S416, _S418);
    var _S420 : bool = (lobes_2.alphas.x) > 0.0f;
    var pdf_h_0 : f32;
    if(_S420)
    {
        var _S421 : f32 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        var _S422 : bool = (lobes_2.v_dot_h) > 0.0f;
        if(_S422)
        {
            _S418 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S418 = false;
        }
        if(_S418)
        {
            _S418 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S418 = false;
        }
        var _S423 : f32 = select(0.0f, _S421, _S418);
        pdf_h_0 = _S423;
    }
    else
    {
        pdf_h_0 = _S419;
    }
    return pdf_h_0;
}

fn refractPDF( n_i_dot_l_1 : f32,  l_dot_h_1 : f32,  n_i_dot_v_2 : f32,  alpha_7 : f32,  lobes_3 : BSDFLobes,  eta_i_5 : f32,  eta_o_5 : f32) -> f32
{
    var _S424 : f32 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    var _S425 : f32 = eta_i_5 * lobes_3.v_dot_h + eta_o_5 * l_dot_h_1;
    var _S426 : f32 = lobes_3.p_refract * _S424 * eta_o_5 * eta_o_5 * abs(l_dot_h_1) / (_S425 * _S425);
    var _S427 : bool = eta_i_5 != eta_o_5;
    var _S428 : bool;
    if(_S427)
    {
        _S428 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S428 = false;
    }
    var _S429 : f32 = select(0.0f, _S426, _S428);
    return _S429;
}

fn refractBSDF( l_1 : vec3<f32>,  n_i_5 : vec3<f32>,  alpha_8 : f32,  material_10 : Material,  lobes_4 : BSDFLobes) -> vec3<f32>
{
    var _S430 : f32 = - dot(n_i_5, l_1);
    var _S431 : f32 = smithG1(alpha_8, max(_S430, 0.0f));
    var _S432 : bool = (lobes_4.alphas.x) > 0.0f;
    var G1_l_1 : f32;
    if(_S432)
    {
        var _S433 : vec3<f32> = ((-(n_i_5)));
        var _S434 : vec3<f32> = anisotropicLocal(l_1, lobes_4.tangent, _S433);
        var _S435 : f32 = anisotropicG1(_S434, lobes_4.alphas);
        G1_l_1 = _S435;
    }
    else
    {
        G1_l_1 = _S431;
    }
    return lobes_4.refract_weight * vec3<f32>(G1_l_1) * sqrt(material_10.albedo) / vec3<f32>(lobes_4.p_refract);
}

fn sheenVelvetPDF( n_i_dot_l_2 : f32,  l_dot_h_2 : f32,  n_i_dot_v_3 : f32,  alpha_9 : f32,  lobes_5 : BSDFLobes,  eta_i_6 : f32,  eta_o_6 : f32) -> f32
{
    var _S436 : f32 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S437 : bool = n_i_dot_l_2 > 0.0f;
    var _S438 : bool;
    if(_S437)
    {
        _S438 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S438 = false;
    }
    var _S439 : f32 = select(0.0f, _S436, _S438);
    return _S439;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  n_i_6 : vec3<f32>,  alpha_10 : f32,  material_11 : Material,  lobes_6 : BSDFLobes) -> vec3<f32>
{
    var _S440 : vec3<f32> = (normalize((l_2 + lobes_6.view)));
    var _S441 : f32 = dot(n_i_6, _S440);
    var _S442 : f32 = max(dot(n_i_6, l_2), 0.0f);
    var _S443 : f32 = max(dot(n_i_6, lobes_6.view), 0.0f);
    var _S444 : f32 = 1.0f / max(material_11.sheen_roughness, 0.05000000074505806f);
    var _S445 : f32 = 1.0f - _S441 * _S441;
    var _S446 : f32 = (2.0f + _S444) * pow(max(_S445, 0.0f), 0.5f * _S444) * 0.5f * 0.31830987334251404f / max(4.0f * (_S442 + _S443 - _S442 * _S443), 0.0000152587890625f);
    var _S447 : bool = (material_11.velvet) > 0.0f;
    var f_2 : f32;
    if(_S447)
    {
        var _S448 : f32 = max(material_11.sheen_roughness, 0.00999999977648258f);
        var _S449 : f32 = _S448 * _S448;
        var _S450 : f32 = max(_S445, 0.0000152587890625f);
        var _S451 : f32 = exp(- _S441 * _S441 / (_S450 * _S449)) / (3.14159274101257324f * _S449 * _S450 * _S450) * min(1.0f, 2.0f * _S441 * min(_S442, _S443) / max(abs(dot(_S440, lobes_6.view)), 0.0000152587890625f)) / max(4.0f * _S442 * _S443, 0.0000152587890625f);
        f_2 = _S451;
    }
    else
    {
        f_2 = _S446;
    }
    return lobes_6.sheen * vec3<f32>((f_2 * _S442 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet));
}

fn reflectPDF( n_i_dot_l_3 : f32,  l_dot_h_3 : f32,  n_i_dot_v_4 : f32,  alpha_11 : f32,  lobes_7 : BSDFLobes,  eta_i_7 : f32,  eta_o_7 : f32) -> f32
{
    var _S452 : f32 = vndfPDF(n_i_dot_v_4, alpha_11, lobes_7);
    var _S453 : f32 = lobes_7.p_reflect * _S452 / (4.0f * lobes_7.v_dot_h);
    var _S454 : bool = _S452 > 0.0f;
    var _S455 : f32 = select(0.0f, _S453, _S454);
    return _S455;
}

fn reflectBSDF( l_3 : vec3<f32>,  n_i_7 : vec3<f32>,  alpha_12 : f32,  material_12 : Material,  lobes_8 : BSDFLobes) -> vec3<f32>
{
    var _S456 : f32 = dot(n_i_7, l_3);
    var _S457 : f32 = smithG1(alpha_12, max(_S456, 0.0f));
    var _S458 : bool = (lobes_8.alphas.x) > 0.0f;
    var G1_l_2 : f32;
    if(_S458)
    {
        var _S459 : vec3<f32> = anisotropicLocal(l_3, lobes_8.tangent, n_i_7);
        var _S460 : f32 = anisotropicG1(_S459, lobes_8.alphas);
        G1_l_2 = _S460;
    }
    else
    {
        G1_l_2 = _S457;
    }
    return vec3<f32>((lobes_8.reflect_weight * G1_l_2)) * lobes_8.F / vec3<f32>(lobes_8.p_reflect);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_8 : vec3<f32>,  material_13 : Material,  eta_i_8 : f32,  eta_o_8 : f32,  refracted_1 : bool,  random_state_5 : u32,  throughputs_0 : ptr<function, array<vec3<f32>, i32(5)>>,  pdfs_0 : ptr<function, array<f32, i32(5)>>) -> vec3<f32>
{
    var ggx_n_1 : vec3<f32>;
    var _S461 : vec3<f32> = ((-(in_dir_4)));
    var _S462 : f32 = dot(n_8, _S461);
    var _S463 : f32 = (sign((_S462)));
    var _S464 : vec3<f32> = n_8 * vec3<f32>(_S463);
    var _S465 : AnisotropicFrame = anisotropicFrame(material_13, _S464);
    var _S466 : f32 = dot(_S464, out_dir_2);
    var _S467 : f32 = material_13.roughness;
    var _S468 : f32 = _S467 * _S467;
    var _S469 : SheenProfile = sheenProfile(_S461, _S464, material_13);
    var _S470 : f32 = rgb_to_greyscale(material_13.translucent);
    var _S471 : bool = _S470 > 0.0f;
    var _S472 : bool = (dot(n_8, out_dir_2) * _S462) < 0.0f;
    var i_0 : u32 = u32(0);
    loop
    {
        if(i_0 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S473 : vec3<f32> = vec3<f32>(0.0f);
        (*throughputs_0)[i_0] = _S473;
        (*pdfs_0)[i_0] = 0.0f;
        var i_1 : u32 = i_0 + u32(1);
        i_0 = i_1;
    }
    var _S474 : vec3<f32> = vec3<f32>(0.0f);
    var _S475 : BSDFLobes = BSDFLobes_x24init_0(0.0f, 0.0f, _S474, _S474, 0.0f, 0.0f, _S474, _S474, 0.0f, 0.0f, 0.0f, 0.0f, _S474, 0.0f, _S474, _S474, vec2<f32>(0.0f), 0.0f);
    var lobe_terms_0 : BSDFLobes = _S475;
    var half_of_0 : u32 = u32(4294967295);
    var ggx_n_2 : vec3<f32> = _S474;
    i_0 = u32(0);
    loop
    {
        if(i_0 < u32(4))
        {
        }
        else
        {
            break;
        }
        var _S476 : u32;
        if(i_0 == u32(3))
        {
            _S476 = u32(4);
        }
        else
        {
            if(i_0 == u32(4))
            {
                _S476 = u32(6);
            }
            else
            {
                _S476 = i_0;
            }
        }
        var _S477 : bool = _S476 == u32(0);
        var _S478 : bool;
        if(_S477)
        {
            _S478 = _S471;
        }
        else
        {
            _S478 = false;
        }
        var _S479 : bool;
        if(_S478)
        {
            _S479 = _S472;
        }
        else
        {
            _S479 = _S476 == u32(1);
        }
        var _S480 : bool = _S479 != refracted_1;
        if(_S480)
        {
            ggx_n_1 = ggx_n_2;
            var i_2 : u32 = i_0 + u32(1);
            ggx_n_2 = ggx_n_1;
            i_0 = i_2;
            continue;
        }
        var _S481 : u32;
        if(_S476 == u32(6))
        {
            _S481 = u32(0);
        }
        else
        {
            if(_S476 == u32(4))
            {
                _S481 = u32(2);
            }
            else
            {
                _S481 = _S476;
            }
        }
        var _S482 : bool = _S481 != half_of_0;
        var half_of_1 : u32;
        if(_S482)
        {
            var _S483 : bool = _S481 == u32(0);
            if(_S483)
            {
                var _S484 : vec3<f32> = sampledHalf(in_dir_4, n_8, material_13, random_state_5, _S465);
                ggx_n_1 = _S484;
            }
            else
            {
                var _S485 : bool = _S481 == u32(1);
                if(_S485)
                {
                    var _S486 : vec3<f32> = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_8, eta_o_8);
                    ggx_n_1 = _S486;
                }
                else
                {
                    var _S487 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S487;
                }
            }
            var _S488 : vec3<f32> = ((-(in_dir_4)));
            var _S489 : BSDFLobes = bsdfLobes(in_dir_4, _S488, _S464, ggx_n_1, material_13, eta_i_8, eta_o_8, _S465, _S469);
            lobe_terms_0 = _S489;
            var _S490 : f32 = translucentShare(material_13);
            lobe_terms_0.translucent_share = _S490;
            half_of_1 = _S481;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S476)
        {
        case u32(0):
            {
                var _S491 : f32 = diffusePDF(_S466, 0.0f, abs(_S462), _S468, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(0)] = _S491;
                var _S492 : vec3<f32> = diffuseBSDF(out_dir_2, _S464, _S468, material_13, lobe_terms_0);
                (*throughputs_0)[i32(0)] = _S492;
            }
        case u32(1):
            {
                var _S493 : f32 = refractPDF(_S466, dot(out_dir_2, ggx_n_1), abs(_S462), _S468, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(1)] = _S493;
                var _S494 : vec3<f32> = refractBSDF(out_dir_2, _S464, _S468, material_13, lobe_terms_0);
                (*throughputs_0)[i32(1)] = _S494;
            }
        case u32(4):
            {
                var _S495 : f32 = sheenVelvetPDF(_S466, 0.0f, abs(_S462), _S468, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(3)] = _S495;
                var _S496 : vec3<f32> = sheenVelvetBSDF(out_dir_2, _S464, _S468, material_13, lobe_terms_0);
                (*throughputs_0)[i32(3)] = _S496;
            }
        default :
            {
                var _S497 : f32 = reflectPDF(_S466, 0.0f, abs(_S462), _S468, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(2)] = _S497;
                var _S498 : vec3<f32> = reflectBSDF(out_dir_2, _S464, _S468, material_13, lobe_terms_0);
                (*throughputs_0)[i32(2)] = _S498;
            }
        }
        half_of_0 = half_of_1;
        var i_2 : u32 = i_0 + u32(1);
        ggx_n_2 = ggx_n_1;
        i_0 = i_2;
    }
    i_0 = u32(0);
    ggx_n_1 = _S474;
    loop
    {
        if(i_0 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S499 : bool = ((*pdfs_0)[i_0]) > 0.0f;
        if(_S499)
        {
            var f_3 : vec3<f32> = ggx_n_1 + (*throughputs_0)[i_0] * vec3<f32>((*pdfs_0)[i_0]);
            ggx_n_1 = f_3;
        }
        var i_3 : u32 = i_0 + u32(1);
        i_0 = i_3;
    }
    return ggx_n_1;
}

fn lightBSDF_0( in_dir_5 : vec3<f32>,  light_0 : TreeSample,  smooth_n_5 : vec3<f32>,  geometry_n_2 : vec3<f32>,  material_14 : Material,  eta_i_9 : f32,  eta_o_9 : f32,  competing_0 : bool,  random_state_6 : u32) -> vec3<f32>
{
    var _S500 : bool = (dot(geometry_n_2, (vec3<f32>(0) - in_dir_5)) * dot(geometry_n_2, light_0.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(5)>;
    var pdfs_1 : array<f32, i32(5)>;
    var _S501 : vec3<f32> = BSDF(in_dir_5, light_0.dir, smooth_n_5, material_14, eta_i_9, eta_o_9, _S500, random_state_6, &(throughputs_1), &(pdfs_1));
    var _S502 : bool = !competing_0;
    var _S503 : bool;
    if(_S502)
    {
        _S503 = true;
    }
    else
    {
        _S503 = (light_0.density) == 0.0f;
    }
    if(_S503)
    {
        return _S501 * light_0.radiance;
    }
    var _S504 : vec3<f32> = vec3<f32>(0.0f);
    var i_4 : u32 = u32(0);
    var weighted_0 : vec3<f32> = _S504;
    loop
    {
        if(i_4 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S505 : bool = (pdfs_1[i_4]) > 0.0f;
        if(_S505)
        {
            var _S506 : f32 = pdfs_1[i_4] / light_0.density;
            var weighted_1 : vec3<f32> = weighted_0 + throughputs_1[i_4] * vec3<f32>(pdfs_1[i_4]) / vec3<f32>((light_0.density * (1.0f + _S506 * _S506)));
            weighted_0 = weighted_1;
        }
        var i_5 : u32 = i_4 + u32(1);
        i_4 = i_5;
    }
    return weighted_0 * light_0.radiance * vec3<f32>(light_0.density);
}

fn skyFrame_0( dir_4 : vec3<f32>) -> vec3<f32>
{
    var _S507 : vec3<f32> = vec3<f32>(- dir_4.x, dir_4.z, dir_4.y);
    var _S508 : bool = ((false));
    var _S509 : vec3<f32> = select(dir_4, _S507, _S508);
    return _S509;
}

fn environmentPdf_0( dir_5 : vec3<f32>) -> f32
{
    var _S510 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S511 : vec2<u32> = _S510 - vec2<u32>(u32(1), u32(0));
    var _S512 : vec3<f32> = skyFrame_0(dir_5);
    var _S513 : vec2<f32> = vec2<f32>(atan2(- _S512.z, - _S512.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S512.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S514 : vec2<u32> = min(vec2<u32>(_S513 * vec2<f32>(_S511)), _S511 - vec2<u32>(u32(1)));
    var _S515 : vec4<f32> = (textureLoad(environment_cdf, (_S514), 0));
    var _S516 : f32 = _S515.y;
    var _S517 : u32 = _S511.x;
    var _S518 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S517, _S514.y)), 0));
    var _S519 : f32 = _S516 * _S518.y;
    return _S519 * f32(_S517 * _S511.y) / (19.73921012878417969f * length(_S512.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_2 : bool,  dir_6 : vec3<f32>,  geometry_n_3 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_2) != ((dot(dir_6, geometry_n_3)) > 0.0f);
}

fn skyLobes_0( in_dir_6 : vec3<f32>,  dir_7 : vec3<f32>,  surface_1 : Surface,  eta_0 : vec2<f32>,  is_inside_1 : bool,  pdf_2 : f32,  random_state_7 : u32,  terms_0 : ptr<function, array<vec3<f32>, i32(5)>>,  pdfs_2 : ptr<function, array<f32, i32(5)>>) -> vec3<f32>
{
    var _S520 : bool = wrongSide_0(is_inside_1, false, dir_7, surface_1.geometry_n);
    var _S521 : vec3<f32> = BSDF(in_dir_6, dir_7, surface_1.smooth_n, surface_1.material, eta_0.x, eta_0.y, _S520, random_state_7, &((*terms_0)), &((*pdfs_2)));
    var _S522 : vec3<f32> = vec3<f32>(0.0f);
    var i_6 : u32 = u32(0);
    var f_4 : vec3<f32> = _S522;
    loop
    {
        if(i_6 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S523 : bool = ((*pdfs_2)[i_6]) > 0.0f;
        if(_S523)
        {
            var _S524 : vec3<f32> = (*terms_0)[i_6] * vec3<f32>((*pdfs_2)[i_6]) / vec3<f32>(((*pdfs_2)[i_6] + pdf_2));
            (*terms_0)[i_6] = _S524;
            var f_5 : vec3<f32> = f_4 + (*terms_0)[i_6];
            f_4 = f_5;
        }
        var i_7 : u32 = i_6 + u32(1);
        i_6 = i_7;
    }
    return f_4;
}

fn skyBSDF( in_dir_7 : vec3<f32>,  dir_8 : vec3<f32>,  surface_2 : Surface,  eta_1 : vec2<f32>,  is_inside_2 : bool,  pdf_3 : f32,  random_state_8 : u32) -> vec3<f32>
{
    var terms_1 : array<vec3<f32>, i32(5)>;
    var pdfs_3 : array<f32, i32(5)>;
    var _S525 : vec3<f32> = skyLobes_0(in_dir_7, dir_8, surface_2, eta_1, is_inside_2, pdf_3, random_state_8, &(terms_1), &(pdfs_3));
    return _S525;
}

struct SkySample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     color : vec3<f32>,
     random_state : u32,
};

fn searchCDF_0( start_3 : vec2<u32>,  step_0 : vec2<u32>,  count_0 : u32,  u_0 : f32) -> u32
{
    var _S526 : u32 = count_0 - u32(1);
    var low_0 : u32 = u32(0);
    var high_0 : u32 = _S526;
    loop
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        var _S527 : u32 = (low_0 + high_0) / u32(2);
        var _S528 : vec4<f32> = (textureLoad(environment_cdf, (start_3 + step_0 * vec2<u32>(_S527)), 0));
        var _S529 : bool = (_S528.x) > u_0;
        if(_S529)
        {
            high_0 = _S527;
        }
        else
        {
            var _S530 : u32 = _S527 + u32(1);
            low_0 = _S530;
        }
    }
    return low_0;
}

fn SkySample_x24init_0( dir_9 : vec3<f32>,  radiance_2 : vec3<f32>,  color_2 : vec3<f32>,  random_state_9 : u32) -> SkySample
{
    var _S531 : SkySample;
    _S531.dir = dir_9;
    _S531.radiance = radiance_2;
    _S531.color = color_2;
    _S531.random_state = random_state_9;
    return _S531;
}

fn skyRadiance_0( origin_5 : vec3<f32>,  surface_3 : Surface,  is_inside_3 : bool,  dir_10 : vec3<f32>) -> vec3<f32>
{
    var _S532 : bool = wrongSide_0(is_inside_3, false, dir_10, surface_3.geometry_n);
    var _S533 : bool = is_inside_3 != _S532;
    var _S534 : vec3<f32> = (vec3<f32>(0) - surface_3.smooth_n);
    var _S535 : vec3<f32> = select(surface_3.smooth_n, _S534, _S533);
    var _S536 : Ray = Ray_x24init_0(origin_5 + vec3<f32>(surface_3.geometry_offset) * _S535, dir_10);
    var _S537 : vec3<f32> = (env_map_sample((dir_10)));
    var _S538 : vec3<f32> = (shadowTransmittance((_S536), (4.294967296e+09f)));
    return _S537 * _S538;
}

fn sampleSky_0( ray_1 : Ray,  surface_4 : Surface,  eta_2 : vec2<f32>,  is_inside_4 : bool,  init_random_state_1 : u32,  lobe_state_0 : u32) -> SkySample
{
    var _S539 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S540 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S541 : vec2<u32> = _S539 - _S540;
    var _S542 : Random = pcg(init_random_state_1);
    var _S543 : Random = pcg(_S542.state);
    var _S544 : Random = pcg(_S543.state);
    var _S545 : Random = pcg(_S544.state);
    var _S546 : u32 = _S541.x;
    var _S547 : u32 = searchCDF_0(vec2<u32>(_S546, u32(0)), vec2<u32>(u32(0), u32(1)), _S541.y, _S542.value);
    var _S548 : u32 = searchCDF_0(vec2<u32>(u32(0), _S547), _S540, _S546, _S543.value);
    var _S549 : vec2<f32> = (vec2<f32>(f32(_S548), f32(_S547)) + vec2<f32>(_S544.value, _S545.value)) / vec2<f32>(_S541) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S550 : f32 = _S549.y;
    var _S551 : f32 = sin(_S550);
    var _S552 : f32 = _S549.x;
    var _S553 : vec3<f32> = skyFrame_0(vec3<f32>(_S551 * cos(_S552), cos(_S550), _S551 * sin(_S552)));
    var _S554 : f32 = environmentPdf_0(_S553);
    var _S555 : vec3<f32> = skyBSDF(ray_1.unit_direction, _S553, surface_4, eta_2, is_inside_4, _S554, lobe_state_0);
    var _S556 : bool = !(_S554 > 0.0f);
    var _S557 : bool;
    if(_S556)
    {
        _S557 = true;
    }
    else
    {
        _S557 = (all((_S555 == vec3<f32>(0.0f))));
    }
    if(_S557)
    {
        var _S558 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S553, _S558, _S558, _S545.state);
    }
    var _S559 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_4, is_inside_4, _S553);
    return SkySample_x24init_0(_S553, _S559, _S555 * _S559, _S545.state);
}

fn safeDivide( a_5 : vec3<f32>,  b_1 : vec3<f32>) -> vec3<f32>
{
    var _S560 : vec3<f32> = a_5 / b_1;
    var _S561 : vec3<f32> = vec3<f32>(0.0f);
    var _S562 : vec3<bool> = b_1 == _S561;
    var _S563 : vec3<f32> = select(_S560, _S561, _S562);
    return _S563;
}

fn withEnd( r_1 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_6 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_1;
    var _S564 : u32 = (insertBits((r_1.path), (end_0), (u32(0)), (u32(5))));
    var _S565 : u32 = (insertBits((_S564), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S565;
    candidate_0.f = f_6;
    return candidate_0;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_0 : vec3<f32>)
{
    var _S566 : f32 = rgb_to_greyscale(weight_0);
    var _S567 : bool = _S566 > 0.0f;
    var _S568 : bool;
    if(_S567)
    {
        _S568 = _S566 < 3.00000000549775576e+38f;
    }
    else
    {
        _S568 = false;
    }
    var _S569 : bool = !_S568;
    if(_S569)
    {
        return;
    }
    var _S570 : f32 = (*sel_0).w_sum + _S566;
    (*sel_0).w_sum = _S570;
    var _S571 : vec3<f32> = (*sel_0).color + weight_0;
    (*sel_0).color = _S571;
    var _S572 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S572.state;
    var _S573 : bool = (_S572.value * (*sel_0).w_sum) <= _S566;
    if(_S573)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn environmentMapped_0() -> bool
{
    var _S574 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S574 > vec2<u32>(u32(1)))));
}

struct SampleBSDF
{
     unit_direction : vec3<f32>,
     throughput : vec3<f32>,
     random_state : u32,
     refracted : bool,
     lobe : u32,
     pdf : f32,
};

fn SampleBSDF_x24init_0( unit_direction_1 : vec3<f32>,  throughput_0 : vec3<f32>,  random_state_10 : u32,  refracted_3 : bool,  lobe_1 : u32,  pdf_4 : f32) -> SampleBSDF
{
    var _S575 : SampleBSDF;
    _S575.unit_direction = unit_direction_1;
    _S575.throughput = throughput_0;
    _S575.random_state = random_state_10;
    _S575.refracted = refracted_3;
    _S575.lobe = lobe_1;
    _S575.pdf = pdf_4;
    return _S575;
}

fn sheenVelvetSample( n_i_8 : vec3<f32>,  n_i_dot_v_5 : f32,  alpha_13 : f32,  material_15 : Material,  lobes_9 : BSDFLobes,  eta_i_10 : f32,  eta_o_10 : f32,  random_state_11 : u32) -> SampleBSDF
{
    var _S576 : vec3<f32> = vec3<f32>(1.0f);
    var _S577 : SampleBSDF = SampleBSDF_x24init_0(_S576, _S576, u32(0), false, u32(0), 0.0f);
    var sample_1 : SampleBSDF = _S577;
    var _S578 : Random = pcg(random_state_11);
    var _S579 : Random = pcg(_S578.state);
    sample_1.random_state = _S579.state;
    var _S580 : f32 = _S578.value;
    var _S581 : f32 = sqrt(max(0.0f, 1.0f - _S580 * _S580));
    var _S582 : f32 = 6.28318548202514648f * _S579.value;
    var _S583 : vec3<f32> = tangentToWorld(vec3<f32>(_S581 * cos(_S582), _S578.value, _S581 * sin(_S582)), n_i_8);
    sample_1.unit_direction = _S583;
    sample_1.lobe = u32(4);
    var _S584 : vec3<f32> = sheenVelvetBSDF(sample_1.unit_direction, n_i_8, alpha_13, material_15, lobes_9);
    sample_1.throughput = _S584;
    var _S585 : f32 = sheenVelvetPDF(_S578.value, 0.0f, n_i_dot_v_5, alpha_13, lobes_9, eta_i_10, eta_o_10);
    sample_1.pdf = _S585;
    return sample_1;
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S586 : f32 = sqrt(random_1_0);
    var _S587 : f32 = 6.28318548202514648f * random_2_0;
    var _S588 : f32 = _S586 * cos(_S587);
    var _S589 : f32 = _S586 * sin(_S587);
    var _S590 : f32 = sqrt(max(0.0f, 1.0f - _S588 * _S588 - _S589 * _S589));
    return vec3<f32>(_S588, _S590, _S589);
}

fn diffuseSample( u_1 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_6 : f32,  alpha_14 : f32,  material_16 : Material,  lobes_10 : BSDFLobes,  eta_i_11 : f32,  eta_o_11 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S591 : vec3<f32> = vec3<f32>(1.0f);
    var _S592 : SampleBSDF = SampleBSDF_x24init_0(_S591, _S591, u32(0), false, u32(0), 0.0f);
    var sample_2 : SampleBSDF = _S592;
    var _S593 : Random = pcg(random_state_12);
    var _S594 : Random = pcg(_S593.state);
    sample_2.random_state = _S594.state;
    var _S595 : vec3<f32> = sampleCosWeightedHemisphere(_S593.value, _S594.value);
    var _S596 : bool = u_1 < (lobes_10.p_diffuse * lobes_10.translucent_share);
    var _S597 : f32 = _S595.y;
    var _S598 : f32 = - _S597;
    var _S599 : f32 = select(_S597, _S598, _S596);
    var _S600 : vec3<f32> = tangentToWorld(vec3<f32>(_S595.x, _S599, _S595.z), n_i_9);
    sample_2.unit_direction = _S600;
    sample_2.refracted = _S596;
    sample_2.lobe = u32(0);
    var _S601 : vec3<f32> = diffuseBSDF(sample_2.unit_direction, n_i_9, alpha_14, material_16, lobes_10);
    sample_2.throughput = _S601;
    var _S602 : f32 = diffusePDF(_S599, 0.0f, n_i_dot_v_6, alpha_14, lobes_10, eta_i_11, eta_o_11);
    sample_2.pdf = _S602;
    return sample_2;
}

fn refractSample( ggx_n_3 : vec3<f32>,  n_i_10 : vec3<f32>,  n_i_dot_v_7 : f32,  alpha_15 : f32,  material_17 : Material,  lobes_11 : BSDFLobes,  eta_i_12 : f32,  eta_o_12 : f32,  random_state_13 : u32) -> SampleBSDF
{
    var _S603 : vec3<f32> = vec3<f32>(1.0f);
    var _S604 : SampleBSDF = SampleBSDF_x24init_0(_S603, _S603, u32(0), false, u32(0), 0.0f);
    var sample_3 : SampleBSDF = _S604;
    sample_3.unit_direction = lobes_11.refracted;
    sample_3.random_state = random_state_13;
    sample_3.refracted = true;
    sample_3.lobe = u32(1);
    var _S605 : vec3<f32> = refractBSDF(sample_3.unit_direction, n_i_10, alpha_15, material_17, lobes_11);
    sample_3.throughput = _S605;
    var _S606 : f32 = refractPDF(0.0f, dot(sample_3.unit_direction, ggx_n_3), n_i_dot_v_7, alpha_15, lobes_11, eta_i_12, eta_o_12);
    sample_3.pdf = _S606;
    return sample_3;
}

fn reflectSample( in_dir_8 : vec3<f32>,  ggx_n_4 : vec3<f32>,  n_i_11 : vec3<f32>,  n_i_dot_v_8 : f32,  alpha_16 : f32,  material_18 : Material,  lobes_12 : BSDFLobes,  eta_i_13 : f32,  eta_o_13 : f32,  random_state_14 : u32) -> SampleBSDF
{
    var _S607 : vec3<f32> = vec3<f32>(1.0f);
    var _S608 : SampleBSDF = SampleBSDF_x24init_0(_S607, _S607, u32(0), false, u32(0), 0.0f);
    var sample_4 : SampleBSDF = _S608;
    var _S609 : vec3<f32> = (normalize((reflect(in_dir_8, ggx_n_4))));
    sample_4.unit_direction = _S609;
    sample_4.random_state = random_state_14;
    sample_4.lobe = u32(2);
    var _S610 : vec3<f32> = reflectBSDF(sample_4.unit_direction, n_i_11, alpha_16, material_18, lobes_12);
    sample_4.throughput = _S610;
    var _S611 : f32 = reflectPDF(0.0f, 0.0f, n_i_dot_v_8, alpha_16, lobes_12, eta_i_13, eta_o_13);
    sample_4.pdf = _S611;
    return sample_4;
}

fn sampleBSDF( in_dir_9 : vec3<f32>,  n_9 : vec3<f32>,  material_19 : Material,  eta_i_14 : f32,  eta_o_14 : f32,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var random_state_15 : u32 = random_init_0;
    var _S612 : vec3<f32> = ((-(in_dir_9)));
    var _S613 : f32 = dot(n_9, _S612);
    var _S614 : f32 = (sign((_S613)));
    var n_i_12 : vec3<f32> = n_9 * vec3<f32>(_S614);
    var _S615 : f32 = abs(_S613);
    var _S616 : f32 = material_19.roughness;
    var _S617 : f32 = _S616 * _S616;
    var _S618 : AnisotropicFrame = anisotropicFrame(material_19, n_i_12);
    var _S619 : SheenProfile = sheenProfile(_S612, n_i_12, material_19);
    var _S620 : vec3<f32> = sampleHalfVector(_S612, n_i_12, _S617, _S618, &(random_state_15));
    var _S621 : BSDFLobes = bsdfLobes(in_dir_9, _S612, n_i_12, _S620, material_19, eta_i_14, eta_o_14, _S618, _S619);
    var lobes_13 : BSDFLobes = _S621;
    var _S622 : f32 = translucentShare(material_19);
    lobes_13.translucent_share = _S622;
    var _S623 : Random = pcg(random_state_15);
    random_state_15 = _S623.state;
    var _S624 : bool = (_S623.value) < (lobes_13.p_sheen_velvet);
    if(_S624)
    {
        var _S625 : SampleBSDF = sheenVelvetSample(n_i_12, _S615, _S617, material_19, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S625;
    }
    var _S626 : f32 = _S623.value - lobes_13.p_sheen_velvet;
    var _S627 : bool = _S626 < (lobes_13.p_diffuse);
    if(_S627)
    {
        var _S628 : SampleBSDF = diffuseSample(_S626, n_i_12, _S615, _S617, material_19, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S628;
    }
    var _S629 : bool = _S626 < (lobes_13.p_diffuse + lobes_13.p_refract);
    if(_S629)
    {
        var _S630 : SampleBSDF = refractSample(_S620, n_i_12, _S615, _S617, material_19, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S630;
    }
    var _S631 : SampleBSDF = reflectSample(in_dir_9, _S620, n_i_12, _S615, _S617, material_19, lobes_13, eta_i_14, eta_o_14, random_state_15);
    return _S631;
}

fn escapeWeight_0( pdf_5 : f32,  dir_11 : vec3<f32>) -> f32
{
    var _S632 : bool = pdf_5 <= 0.0f;
    var _S633 : bool;
    if(_S632)
    {
        _S633 = true;
    }
    else
    {
        var _S634 : bool = environmentMapped_0();
        _S633 = !_S634;
    }
    if(_S633)
    {
        return 1.0f;
    }
    var _S635 : f32 = environmentPdf_0(dir_11);
    return pdf_5 / (pdf_5 + _S635);
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S636 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S636.x, max(_S636.y, _S636.z)), 0.0f, 1.0f);
}

fn environment_0( dir_12 : vec3<f32>) -> vec3<f32>
{
    var _S637 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S638 : bool = (all((_S637 > vec2<u32>(u32(1)))));
    if(_S638)
    {
        var _S639 : vec3<f32> = (env_map_sample((dir_12)));
        return _S639;
    }
    var _S640 : vec3<f32> = (uniforms_float.ambient);
    return _S640;
}

fn walk_0( dom_0 : Domain,  r_2 : Reservoir,  replay_0 : bool,  scale_1 : f32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S641 : vec3<f32> = vec3<f32>(0.0f);
    var _S642 : Shift = Shift_x24init_0(_S641, 0.0f);
    var _S643 : u32 = (extractBits((r_2.path), (u32(0)), (u32(5))));
    var _S644 : u32 = (extractBits((r_2.path), (u32(5)), (u32(5))));
    var _S645 : u32 = (extractBits((r_2.path), (u32(10)), (u32(2))));
    var _S646 : u32 = (extractBits((r_2.path), (u32(12)), (u32(3))));
    var is_inside_5 : bool;
    if(replay_0)
    {
        var _S647 : bool = _S646 == u32(4);
        var _S648 : u32 = select(u32(0), u32(1), _S647);
        var _S649 : u32 = _S643 + _S648;
        var _S650 : u32 = (uniforms_uint.max_bounces);
        var _S651 : bool = _S646 == u32(1);
        if(_S651)
        {
            is_inside_5 = true;
        }
        else
        {
            is_inside_5 = _S646 == u32(2);
        }
        var _S652 : u32 = select(u32(0), u32(1), is_inside_5);
        is_inside_5 = _S649 > (_S650 + _S652);
    }
    else
    {
        is_inside_5 = false;
    }
    if(is_inside_5)
    {
        return _S642;
    }
    var _S653 : u32 = _S644 - u32(1);
    var _S654 : bool = _S646 == u32(3);
    var _S655 : u32 = select(u32(0), u32(1), _S654);
    var _S656 : u32 = _S643 + _S655;
    var _S657 : bool = _S645 == u32(0);
    var _S658 : u32 = select(_S653, _S656, _S657);
    var _S659 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((r_2.rc.zw))), r_2.rc.x, r_2.rc.y, u32(0), 0.0f);
    var _S660 : vec3<f32> = (normalize((dom_0.x1 - dom_0.x0)));
    var _S661 : Ray = Ray_x24init_0(dom_0.x1, _S660);
    var ray_2 : Ray = _S661;
    var hit_1 : Hit = dom_0.hit;
    var _S662 : vec3<f32> = vec3<f32>(1.0f);
    var _S663 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S641, _S641, _S641);
    var nee_vertex_0 : NEEVertex = _S663;
    var _S664 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_0 : Vertex = _S664;
    var _S665 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S641, 0.0f, vec4<u32>(u32(0)), _S641, _S641);
    var chain_0 : Reservoir = _S665;
    chain_0.seed = r_2.seed;
    is_inside_5 = false;
    var threshold_0 : f32 = 0.0f;
    var chain_throughput_0 : vec3<f32> = _S641;
    var reconnection_0 : vec3<f32> = _S641;
    var b_2 : u32 = u32(0);
    var throughput_2 : vec3<f32> = _S662;
    var density_2 : f32 = 1.0f;
    var sky_pdf_0 : f32 = 0.0f;
    loop
    {
        var _S666 : bool = (hit_1.is_point_light) == u32(1);
        var _S667 : bool;
        if(replay_0)
        {
            _S667 = _S645 == u32(1);
        }
        else
        {
            _S667 = false;
        }
        var _S668 : bool;
        if(_S667)
        {
            _S668 = b_2 == _S644;
        }
        else
        {
            _S668 = false;
        }
        var _S669 : bool;
        if(_S668)
        {
            var _S670 : bool = (hit_1.instance_index) != (_S659.instance_index);
            if(_S670)
            {
                _S669 = true;
            }
            else
            {
                _S669 = (hit_1.triangle_index) != (_S659.triangle_index);
            }
        }
        else
        {
            _S669 = false;
        }
        if(_S669)
        {
            return _S642;
        }
        var _S671 : Surface = Surface_x24init_0(_S641, _S641, 0.0f, Material_x24init_0(_S641, _S641, 0.0f, 0.0f, 0.0f, 0.0f, _S641, _S662, 1.0f, _S641, _S641, 0.5f, 0.0f, 0.0f, _S641, 0.0f), false, u32(0));
        var _S672 : bool = !_S666;
        var scatter_0 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_3 : vec3<f32>;
        var surface_5 : Surface;
        if(_S672)
        {
            var _S673 : u32 = stream(r_2.seed, b_2);
            var _S674 : Surface = (surfaceAt((hit_1), (ray_2.origin), (_S673)));
            var surface_6 : Surface = facingRay_0(_S674, ray_2.unit_direction);
            if(is_inside_5)
            {
                var _S675 : vec3<f32> = beerLambert(hit_1.distance, surface_6.material.absorption);
                var _S676 : vec3<f32> = throughput_2 * _S675;
                front_n_0 = _S676;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            var _S677 : bool = !surface_6.skip;
            var geometry_density_1 : f32 = abs(dot(surface_6.geometry_n, ray_2.unit_direction)) / (hit_1.distance * hit_1.distance);
            var _S678 : bool = b_2 == u32(0);
            if(_S678)
            {
                var _S679 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S679;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S680 : vec3<f32> = front_n_0;
            var _S681 : f32 = geometry_density_0;
            scatter_0 = _S677;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S681;
            surface_5 = surface_6;
            front_n_0 = _S674.smooth_n;
            throughput_3 = _S680;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            surface_5 = _S671;
            front_n_0 = _S641;
            throughput_3 = throughput_2;
        }
        var _S682 : bool;
        if(scatter_0)
        {
            _S682 = prev_0.rough;
        }
        else
        {
            _S682 = false;
        }
        var _S683 : bool;
        if(_S682)
        {
            _S683 = (prev_0.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S683 = false;
        }
        var _S684 : Surface = surface_5;
        var _S685 : Surface = surface_5;
        var _S686 : f32 = dot(surface_5.smooth_n, (vec3<f32>(0) - ray_2.unit_direction));
        var _S687 : vec2<f32> = vertexEta(_S684.material, _S686);
        var _S688 : bool;
        if(scatter_0)
        {
            var _S689 : u32 = (uniforms_uint.max_bounces);
            _S688 = b_2 <= _S689;
        }
        else
        {
            _S688 = false;
        }
        var _S690 : bool;
        if(_S688)
        {
            var _S691 : bool = neeDecision(_S684.material, _S686, _S687.x, _S687.y);
            _S690 = _S691;
        }
        else
        {
            _S690 = false;
        }
        var _S692 : bool = isTranslucent_0(_S684.material);
        var _S693 : vec3<f32> = emitted_0(_S684.material.emissive, ray_2.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S666)
        {
            var _S694 : vec3<f32> = (calculatePointLightContrib((hit_1.instance_index)));
            emission_0 = _S694;
        }
        else
        {
            emission_0 = _S693;
        }
        var _S695 : bool = !replay_0;
        var _S696 : bool;
        if(_S695)
        {
            _S696 = true;
        }
        else
        {
            _S696 = b_2 >= _S658;
        }
        var _S697 : bool;
        if(_S696)
        {
            var _S698 : f32 = rgb_to_greyscale(emission_0);
            _S697 = _S698 > 0.0f;
        }
        else
        {
            _S697 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S697)
        {
            var _S699 : f32 = emissionWeight_0(nee_vertex_0, hit_1, ray_2.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S699);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S700 : bool;
        if(replay_0)
        {
            _S700 = _S645 == u32(1);
        }
        else
        {
            _S700 = false;
        }
        var _S701 : bool;
        if(_S700)
        {
            _S701 = b_2 > _S644;
        }
        else
        {
            _S701 = false;
        }
        var _S702 : bool;
        if(_S701)
        {
            _S702 = b_2 == _S643;
        }
        else
        {
            _S702 = false;
        }
        var _S703 : bool;
        if(_S702)
        {
            var _S704 : bool = _S646 == u32(1);
            if(_S704)
            {
                _S703 = true;
            }
            else
            {
                _S703 = _S646 == u32(2);
            }
        }
        else
        {
            _S703 = false;
        }
        if(_S703)
        {
            var _S705 : bool = _S666 != (_S646 == u32(2));
            if(_S705)
            {
                return _S642;
            }
            return Shift_x24init_0(throughput_3 * emission_1 / vec3<f32>(r_2.jac), density_2 / r_2.jac);
        }
        var _S706 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
        var _S707 : bool = _S706 == u32(1);
        var here_0 : Reservoir = chain_0;
        var _S708 : u32 = (insertBits((u32(0)), (b_2), (u32(5)), (u32(5))));
        var _S709 : u32 = (insertBits((_S708), (u32(1)), (u32(10)), (u32(2))));
        var _S710 : u32 = (insertBits((_S709), (prev_0.lobe), (u32(15)), (u32(3))));
        var _S711 : bool = prev_0.inside;
        var _S712 : u32 = select(u32(0), u32(1), _S711);
        var _S713 : u32 = (insertBits((_S710), (_S712), (u32(22)), (u32(1))));
        here_0.path = _S713;
        var _S714 : f32 = prev_0.pdf * geometry_density_0;
        here_0.jac = _S714;
        var _S715 : vec4<u32> = vec4<u32>(hit_1.instance_index, hit_1.triangle_index, (bitcast<vec2<u32>>((hit_1.uv))));
        here_0.rc = _S715;
        var _S716 : bool;
        if(replay_0)
        {
            _S716 = _S645 == u32(1);
        }
        else
        {
            _S716 = false;
        }
        var _S717 : bool;
        if(_S716)
        {
            _S717 = b_2 == _S644;
        }
        else
        {
            _S717 = false;
        }
        var _S718 : bool = b_2 == _S658;
        var _S719 : bool;
        if(_S718)
        {
            var _S720 : bool = !scatter_0;
            if(_S720)
            {
                _S719 = true;
            }
            else
            {
                var _S721 : bool = _S645 != u32(1);
                if(_S721)
                {
                    _S719 = _S645 != u32(3);
                }
                else
                {
                    _S719 = false;
                }
            }
        }
        else
        {
            _S719 = false;
        }
        var _S722 : bool;
        if(_S719)
        {
            _S722 = _S645 == u32(2);
        }
        else
        {
            _S722 = false;
        }
        var _S723 : bool;
        if(_S722)
        {
            _S723 = !_S683;
        }
        else
        {
            _S723 = false;
        }
        var _S724 : bool;
        if(_S723)
        {
            _S724 = _S646 != u32(4);
        }
        else
        {
            _S724 = false;
        }
        var _S725 : bool = _S644 == _S643;
        var _S726 : bool;
        if(_S725)
        {
            _S726 = _S646 == u32(0);
        }
        else
        {
            _S726 = false;
        }
        var _S727 : bool;
        if(_S726)
        {
            _S727 = (hit_1.instance_index) == (_S659.instance_index);
        }
        else
        {
            _S727 = false;
        }
        var _S728 : bool;
        if(_S727)
        {
            _S728 = (hit_1.triangle_index) == (_S659.triangle_index);
        }
        else
        {
            _S728 = false;
        }
        var _S729 : bool;
        if(_S728)
        {
            _S729 = _S683;
        }
        else
        {
            _S729 = false;
        }
        var _S730 : bool = select(_S724, _S729, _S717);
        var _S731 : bool;
        if(_S690)
        {
            _S731 = select(scatter_0, _S730, replay_0);
        }
        else
        {
            _S731 = false;
        }
        var _S732 : TreeSample = TreeSample_x24init_0(_S641, _S641, 0.0f, u32(0));
        var lit_0 : vec3<f32>;
        var light_1 : TreeSample;
        if(_S731)
        {
            var _S733 : Surface = surface_5;
            var _S734 : bool = isTranslucent_0(_S684.material);
            var _S735 : u32 = stream(r_2.seed, b_2 + u32(64));
            var _S736 : TreeSample = sampleLightTree_0(ray_2.origin, _S685.smooth_n, surface_5.geometry_n, surface_5.geometry_offset, _S734, _S735);
            var _S737 : bool = (any(((_S736.radiance) != _S641)));
            if(_S737)
            {
                var _S738 : f32 = _S687.x;
                var _S739 : f32 = _S687.y;
                var _S740 : u32 = (uniforms_uint.max_bounces);
                var _S741 : vec3<f32> = lightBSDF_0(ray_2.unit_direction, _S736, _S685.smooth_n, _S733.geometry_n, _S684.material, _S738, _S739, b_2 < _S740, surface_5.random_state);
                lit_0 = _S741;
            }
            else
            {
                lit_0 = _S641;
            }
            light_1 = _S736;
        }
        else
        {
            light_1 = _S732;
            lit_0 = _S641;
        }
        var _S742 : bool;
        var _S743 : bool;
        var wrong_side_0 : bool;
        var refracted_4 : bool;
        var _S744 : bool;
        var density_3 : f32;
        var throughput_4 : vec3<f32>;
        if(_S717)
        {
            var _S745 : bool = !_S683;
            if(_S745)
            {
                return _S642;
            }
            var throughput_5 : vec3<f32> = throughput_3 * vec3<f32>(geometry_density_0);
            var density_4 : f32 = density_2 * geometry_density_0;
            if(_S725)
            {
                _S742 = _S646 == u32(1);
            }
            else
            {
                _S742 = false;
            }
            if(_S742)
            {
                return Shift_x24init_0(throughput_5 * emission_1 / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            if(_S725)
            {
                _S743 = _S646 == u32(0);
            }
            else
            {
                _S743 = false;
            }
            if(_S743)
            {
                var _S746 : bool = !_S690;
                if(_S746)
                {
                    is_inside_5 = true;
                }
                else
                {
                    var _S747 : f32 = rgb_to_greyscale(light_1.radiance);
                    is_inside_5 = !(_S747 > 0.0f);
                }
                if(is_inside_5)
                {
                    return _S642;
                }
                return Shift_x24init_0(throughput_5 * lit_0 / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            if(_S725)
            {
                wrong_side_0 = _S646 == u32(4);
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S748 : bool = !_S690;
                if(_S748)
                {
                    return _S642;
                }
                var _S749 : f32 = environmentPdf_0(r_2.dir);
                var _S750 : vec3<f32> = skyBSDF(ray_2.unit_direction, r_2.dir, surface_5, _S687, is_inside_5, _S749, surface_5.random_state);
                return Shift_x24init_0(throughput_5 * _S750 * r_2.radiance / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            var _S751 : u32 = (extractBits((r_2.path), (u32(21)), (u32(1))));
            var _S752 : bool = _S690 != (_S751 == u32(1));
            if(_S752)
            {
                return _S642;
            }
            throughput_4 = throughput_5;
            density_3 = density_4;
        }
        else
        {
            if(replay_0)
            {
                _S742 = _S718;
            }
            else
            {
                _S742 = false;
            }
            if(_S742)
            {
                var _S753 : bool = !scatter_0;
                if(_S753)
                {
                    _S743 = true;
                }
                else
                {
                    var _S754 : bool = _S645 != u32(1);
                    if(_S754)
                    {
                        _S743 = _S645 != u32(3);
                    }
                    else
                    {
                        _S743 = false;
                    }
                }
            }
            else
            {
                _S743 = false;
            }
            if(_S743)
            {
                var _S755 : bool = _S645 == u32(2);
                if(_S755)
                {
                    _S667 = _S690;
                }
                else
                {
                    _S667 = false;
                }
                if(_S667)
                {
                    _S667 = !_S683;
                }
                else
                {
                    _S667 = false;
                }
                if(_S667)
                {
                    _S667 = _S646 == u32(4);
                }
                else
                {
                    _S667 = false;
                }
                if(_S667)
                {
                    var _S756 : u32 = stream(r_2.seed, b_2 + u32(256));
                    var _S757 : SkySample = sampleSky_0(ray_2, surface_5, _S687, is_inside_5, _S756, surface_5.random_state);
                    return Shift_x24init_0(throughput_3 * _S757.color, 1.0f);
                }
                if(_S755)
                {
                    is_inside_5 = _S690;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S683;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S758 : f32 = rgb_to_greyscale(light_1.radiance);
                    var _S759 : bool = !(_S758 > 0.0f);
                    if(_S759)
                    {
                        return _S642;
                    }
                    return Shift_x24init_0(throughput_3 * lit_0, 1.0f);
                }
                if(_S657)
                {
                    is_inside_5 = _S646 == u32(2);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = _S666;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(throughput_3 * emission_1, 1.0f);
                }
                if(_S657)
                {
                    is_inside_5 = _S646 == u32(1);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = scatter_0;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S683;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(throughput_3 * emission_1, 1.0f);
                }
                return _S642;
            }
            else
            {
                if(_S695)
                {
                    wrong_side_0 = scatter_0;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    var _S760 : bool = b_2 > u32(0);
                    if(_S760)
                    {
                        var candidate_2 : Reservoir = chain_0;
                        if(_S707)
                        {
                            var _S761 : vec3<f32> = safeDivide(throughput_3 * emission_1, chain_throughput_0);
                            candidate_2.radiance = _S761;
                        }
                        else
                        {
                            if(_S683)
                            {
                                candidate_2 = here_0;
                            }
                        }
                        var _S762 : vec3<f32> = throughput_3 * emission_1;
                        var _S763 : Reservoir = withEnd(candidate_2, u32(1), b_2, _S762);
                        offer(&((*sel_1)), _S763, _S762 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                    if(_S690)
                    {
                        var _S764 : vec3<f32> = throughput_3 * lit_0;
                        var candidate_3 : Reservoir = chain_0;
                        if(_S707)
                        {
                            var _S765 : vec3<f32> = safeDivide(_S764, chain_throughput_0);
                            candidate_3.radiance = _S765;
                        }
                        else
                        {
                            if(_S683)
                            {
                                candidate_3 = here_0;
                                var _S766 : u32 = (insertBits((candidate_3.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_3.path = _S766;
                                candidate_3.dir = light_1.dir;
                                candidate_3.radiance = light_1.radiance;
                            }
                            else
                            {
                                var _S767 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                                var _S768 : u32 = (insertBits((_S767), (u32(2)), (u32(10)), (u32(2))));
                                candidate_3.path = _S768;
                            }
                        }
                        var _S769 : Reservoir = withEnd(candidate_3, u32(0), b_2, _S764);
                        offer(&((*sel_1)), _S769, _S764 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                    if(_S690)
                    {
                        var _S770 : bool = environmentMapped_0();
                        refracted_4 = _S770;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        var _S771 : u32 = (uniforms_uint.max_bounces);
                        _S744 = b_2 < _S771;
                    }
                    else
                    {
                        _S744 = false;
                    }
                    if(_S744)
                    {
                        var _S772 : u32 = stream(r_2.seed, b_2 + u32(256));
                        var _S773 : SkySample = sampleSky_0(ray_2, surface_5, _S687, is_inside_5, _S772, surface_5.random_state);
                        var _S774 : vec3<f32> = throughput_3 * _S773.color;
                        var candidate_4 : Reservoir = chain_0;
                        if(_S707)
                        {
                            var _S775 : vec3<f32> = safeDivide(_S774, chain_throughput_0);
                            candidate_4.radiance = _S775;
                        }
                        else
                        {
                            if(_S683)
                            {
                                candidate_4 = here_0;
                                var _S776 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S776;
                                candidate_4.dir = _S773.dir;
                                candidate_4.radiance = _S773.radiance;
                            }
                            else
                            {
                                var _S777 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                                var _S778 : u32 = (insertBits((_S777), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S778;
                            }
                        }
                        var _S779 : Reservoir = withEnd(candidate_4, u32(4), b_2, _S774);
                        offer(&((*sel_1)), _S779, _S774 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                }
            }
            throughput_4 = throughput_3;
            density_3 = density_2;
        }
        if(scatter_0)
        {
            var _S780 : u32 = (uniforms_uint.max_bounces);
            _S742 = b_2 <= _S780;
        }
        else
        {
            _S742 = false;
        }
        var _S781 : bool;
        var _S782 : bool;
        var _S783 : bool;
        var straight_0 : bool;
        var _S784 : bool;
        var _S785 : bool;
        var _S786 : bool;
        var _S787 : bool;
        var density_5 : f32;
        var survival_probability_0 : f32;
        if(_S742)
        {
            if(replay_0)
            {
                _S743 = _S718;
            }
            else
            {
                _S743 = false;
            }
            var _S788 : u32 = (extractBits((r_2.path), (u32(15)), (u32(3))));
            var _S789 : u32 = (extractBits((r_2.path), (u32(18)), (u32(3))));
            var _S790 : u32 = select(_S788, _S789, _S717);
            var refracted_5 : bool = _S790 == u32(1);
            var _S791 : SampleBSDF = SampleBSDF_x24init_0(_S641, _S641, u32(0), false, u32(0), 0.0f);
            var lobe_2 : SampleBSDF = _S791;
            var dir_13 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            var lobe_index_0 : u32;
            if(_S743)
            {
                var _S792 : u32 = (extractBits((r_2.path), (u32(22)), (u32(1))));
                var _S793 : bool = is_inside_5 != (_S792 == u32(1));
                if(_S793)
                {
                    return _S642;
                }
                var _S794 : bool = _S645 == u32(1);
                if(_S794)
                {
                    var _S795 : vec3<f32> = (hitPosition((_S659)));
                    dir_13 = _S795;
                }
                else
                {
                    dir_13 = reconnection_0;
                }
                if(refracted_5)
                {
                    refracted_4 = true;
                }
                else
                {
                    var _S796 : bool = isTranslucent_0(_S684.material);
                    if(_S796)
                    {
                        wrong_side_0 = _S790 == u32(0);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S797 : vec3<f32> = dir_13 - ray_2.origin;
                        var _S798 : vec3<f32> = select(r_2.dir, _S797, _S794);
                        refracted_4 = (dot(_S685.smooth_n, _S798) * _S686) < 0.0f;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                }
                if(_S794)
                {
                    var _S799 : vec3<f32> = ray_2.origin;
                    var _S800 : Surface = surface_5;
                    var _S801 : vec3<f32> = (vec3<f32>(0) - _S685.smooth_n);
                    var _S802 : bool = is_inside_5 != refracted_4;
                    var _S803 : vec3<f32> = select(_S685.smooth_n, _S801, _S802);
                    var _S804 : vec3<f32> = (normalize((dir_13 - (_S799 + vec3<f32>(_S800.geometry_offset) * _S803))));
                    reconnection_1 = _S804;
                }
                else
                {
                    reconnection_1 = r_2.dir;
                }
                var _S805 : bool = wrongSide_0(is_inside_5, refracted_4, reconnection_1, surface_5.geometry_n);
                if(_S805)
                {
                    return _S642;
                }
                var _S806 : vec3<f32> = dir_13;
                dir_13 = reconnection_1;
                lobe_index_0 = _S790;
                wrong_side_0 = false;
                reconnection_1 = _S806;
            }
            else
            {
                var _S807 : bool = !_S717;
                if(_S807)
                {
                    var _S808 : f32 = _S687.x;
                    var _S809 : f32 = _S687.y;
                    var _S810 : vec2<f32> = vec2<f32>(0.0f);
                    var _S811 : SampleBSDF = sampleBSDF(ray_2.unit_direction, _S685.smooth_n, _S684.material, _S808, _S809, surface_5.random_state, _S810);
                    var bsdf_sampled_0 : SampleBSDF = _S811;
                    var _S812 : Surface = surface_5;
                    var wrong_side_1 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_5.geometry_n);
                    if(wrong_side_1)
                    {
                        wrong_side_0 = (_S684.material.transmission) > 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S813 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, _S812.geometry_n, _S684.material, _S808, _S809, bsdf_sampled_0.random_state, _S810);
                        bsdf_sampled_0.unit_direction = _S813.unit_direction;
                        bsdf_sampled_0.refracted = _S813.refracted;
                        bsdf_sampled_0.throughput = _S813.throughput;
                        bsdf_sampled_0.lobe = _S813.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            var _S814 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, _S812.geometry_n))) * _S812.geometry_n;
                            bsdf_sampled_0.unit_direction = _S814;
                        }
                    }
                    var _S815 : u32 = bsdf_sampled_0.lobe;
                    var _S816 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S817 : bool = bsdf_sampled_0.refracted;
                    lobe_2 = bsdf_sampled_0;
                    var _S818 : f32 = bsdf_sampled_0.pdf;
                    var _S819 : f32 = select(_S818, 0.0f, wrong_side_1);
                    lobe_2.pdf = _S819;
                    dir_13 = _S816;
                    lobe_index_0 = _S815;
                    wrong_side_0 = wrong_side_1;
                    refracted_4 = _S817;
                }
                else
                {
                    dir_13 = r_2.dir;
                    lobe_index_0 = _S790;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S743)
            {
                _S744 = true;
            }
            else
            {
                _S744 = _S717;
            }
            var throughput_6 : vec3<f32>;
            var throughput_7 : vec3<f32>;
            var chain_throughput_1 : vec3<f32>;
            if(_S744)
            {
                var _S820 : vec3<f32> = ray_2.unit_direction;
                var _S821 : f32 = (sign((_S686)));
                var _S822 : vec3<f32> = _S685.smooth_n * vec3<f32>(_S821);
                var _S823 : f32 = dot(_S822, dir_13);
                var _S824 : f32 = _S684.material.roughness;
                var _S825 : f32 = _S824 * _S824;
                var _S826 : AnisotropicFrame = anisotropicFrame(_S684.material, _S822);
                var _S827 : vec3<f32> = ((-(_S820)));
                var _S828 : SheenProfile = sheenProfile(_S827, _S822, _S684.material);
                var _S829 : vec3<f32> = reflectedHalf(_S820, dir_13);
                var _S830 : bool = lobe_index_0 == u32(1);
                if(_S830)
                {
                    var _S831 : vec3<f32> = refractedHalf(_S820, dir_13, _S685.smooth_n, _S687.x, _S687.y);
                    throughput_6 = _S831;
                }
                else
                {
                    throughput_6 = _S829;
                }
                var _S832 : bool = lobe_index_0 == u32(0);
                if(_S832)
                {
                    _S781 = true;
                }
                else
                {
                    _S781 = lobe_index_0 == u32(6);
                }
                if(_S781)
                {
                    var _S833 : vec3<f32> = sampledHalf(_S820, _S685.smooth_n, _S684.material, surface_5.random_state, _S826);
                    throughput_7 = _S833;
                }
                else
                {
                    throughput_7 = throughput_6;
                }
                var _S834 : vec3<f32> = ((-(_S820)));
                var _S835 : f32 = _S687.x;
                var _S836 : f32 = _S687.y;
                var _S837 : BSDFLobes = bsdfLobes(_S820, _S834, _S822, throughput_7, _S684.material, _S835, _S836, _S826, _S828);
                var lobe_terms_1 : BSDFLobes = _S837;
                var _S838 : f32 = translucentShare(_S684.material);
                lobe_terms_1.translucent_share = _S838;
                switch(lobe_index_0)
                {
                case u32(0):
                    {
                        var _S839 : f32 = diffusePDF(_S823, 0.0f, abs(_S686), _S825, lobe_terms_1, _S835, _S836);
                        var _S840 : vec3<f32> = diffuseBSDF(dir_13, _S822, _S825, _S684.material, lobe_terms_1);
                        density_5 = _S839;
                        chain_throughput_1 = _S840;
                    }
                case u32(1):
                    {
                        var _S841 : f32 = refractPDF(_S823, dot(dir_13, throughput_7), abs(_S686), _S825, lobe_terms_1, _S835, _S836);
                        var _S842 : vec3<f32> = refractBSDF(dir_13, _S822, _S825, _S684.material, lobe_terms_1);
                        density_5 = _S841;
                        chain_throughput_1 = _S842;
                    }
                case u32(4):
                    {
                        var _S843 : f32 = sheenVelvetPDF(_S823, 0.0f, abs(_S686), _S825, lobe_terms_1, _S835, _S836);
                        var _S844 : vec3<f32> = sheenVelvetBSDF(dir_13, _S822, _S825, _S684.material, lobe_terms_1);
                        density_5 = _S843;
                        chain_throughput_1 = _S844;
                    }
                default :
                    {
                        var _S845 : f32 = reflectPDF(_S823, 0.0f, abs(_S686), _S825, lobe_terms_1, _S835, _S836);
                        var _S846 : vec3<f32> = reflectBSDF(dir_13, _S822, _S825, _S684.material, lobe_terms_1);
                        density_5 = _S845;
                        chain_throughput_1 = _S846;
                    }
                }
                var _S847 : bool = density_5 > 0.0f;
                if(_S847)
                {
                    var _S848 : SampleBSDF = SampleBSDF_x24init_0(dir_13, chain_throughput_1, surface_5.random_state, _S830, lobe_index_0, density_5);
                    lobe_2 = _S848;
                }
            }
            var _S849 : bool = lobe_index_0 == u32(0);
            if(_S849)
            {
                _S781 = true;
            }
            else
            {
                _S781 = lobe_index_0 == u32(4);
            }
            if(_S781)
            {
                _S782 = true;
            }
            else
            {
                _S782 = lobe_index_0 == u32(6);
            }
            var _S850 : bool = !_S782;
            if(_S850)
            {
                var _S851 : bool = (_S684.material.roughness) == 0.0f;
                if(_S851)
                {
                    _S783 = true;
                }
                else
                {
                    var _S852 : bool = lobe_index_0 == u32(1);
                    if(_S852)
                    {
                        _S783 = (_S687.x) == (_S687.y);
                    }
                    else
                    {
                        _S783 = false;
                    }
                }
            }
            else
            {
                _S783 = false;
            }
            var _S853 : bool = lobe_index_0 == u32(1);
            if(_S853)
            {
                straight_0 = (_S684.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            var _S854 : bool = isTranslucent_0(_S684.material);
            if(_S854)
            {
                _S784 = _S849;
            }
            else
            {
                _S784 = false;
            }
            if(_S784)
            {
                _S785 = (dot(dir_13, surface_5.geometry_n)) < 0.0f;
            }
            else
            {
                _S785 = false;
            }
            if(_S690)
            {
                _S786 = !_S783;
            }
            else
            {
                _S786 = false;
            }
            if(_S786)
            {
                _S787 = !wrong_side_0;
            }
            else
            {
                _S787 = false;
            }
            var _S855 : bool;
            if(_S787)
            {
                var _S856 : f32 = lobe_2.pdf;
                var _S857 : vec3<f32> = ray_2.origin;
                var _S858 : vec3<f32> = select(_S685.smooth_n, _S641, _S692);
                var _S859 : vec3<f32> = ray_2.origin;
                var _S860 : Surface = surface_5;
                var _S861 : vec3<f32> = (vec3<f32>(0) - _S685.smooth_n);
                var _S862 : vec3<f32> = select(_S685.smooth_n, _S861, _S785);
                var _S863 : NEEVertex = NEEVertex_x24init_0(false, _S856, _S857, _S858, _S859 + vec3<f32>(_S860.geometry_offset) * _S862);
                nee_vertex_0 = _S863;
            }
            else
            {
                var _S864 : bool = lobe_index_0 != u32(1);
                if(_S864)
                {
                    _S855 = true;
                }
                else
                {
                    _S855 = (_S687.x) != (_S687.y);
                }
                if(_S855)
                {
                    nee_vertex_0.none = true;
                }
            }
            var _S865 : bool = (lobe_2.pdf) > 0.0f;
            if(_S865)
            {
                if(_S782)
                {
                    _S855 = true;
                }
                else
                {
                    _S855 = (lobe_2.pdf * prev_0.cos / (hit_1.distance * hit_1.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S855 = false;
            }
            var _S866 : bool = (lobe_2.pdf) > 0.0f;
            var _S867 : bool;
            if(_S866)
            {
                if(_S782)
                {
                    _S867 = true;
                }
                else
                {
                    _S867 = (_S684.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S867 = false;
            }
            var _S868 : bool;
            if(_S717)
            {
                var _S869 : bool = !_S855;
                if(_S869)
                {
                    return _S642;
                }
                var _S870 : bool = _S646 != u32(1);
                if(_S870)
                {
                    _S868 = _S646 != u32(2);
                }
                else
                {
                    _S868 = false;
                }
                if(_S868)
                {
                    if(_S725)
                    {
                        is_inside_5 = _S654;
                    }
                    else
                    {
                        is_inside_5 = false;
                    }
                    if(is_inside_5)
                    {
                        var _S871 : f32 = lobe_2.pdf;
                        var _S872 : f32 = select(0.0f, _S871, _S690);
                        var _S873 : f32 = escapeWeight_0(_S872, r_2.dir);
                        density_5 = _S873;
                    }
                    else
                    {
                        density_5 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_4 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf)) * r_2.radiance * vec3<f32>(density_5) / vec3<f32>(r_2.jac), density_3 * lobe_2.pdf / r_2.jac);
                }
                var _S874 : vec3<f32> = throughput_4 * vec3<f32>(lobe_2.pdf);
                var _S875 : f32 = density_3 * lobe_2.pdf;
                throughput_6 = _S874;
                density_5 = _S875;
            }
            else
            {
                throughput_6 = throughput_4;
                density_5 = density_3;
            }
            if(replay_0)
            {
                _S868 = b_2 <= _S658;
            }
            else
            {
                _S868 = false;
            }
            var _S876 : bool;
            if(_S868)
            {
                _S876 = _S683;
            }
            else
            {
                _S876 = false;
            }
            var _S877 : bool;
            if(_S876)
            {
                _S877 = _S855;
            }
            else
            {
                _S877 = false;
            }
            var _S878 : bool;
            if(_S877)
            {
                _S878 = true;
            }
            else
            {
                if(_S743)
                {
                    _S878 = !_S867;
                }
                else
                {
                    _S878 = false;
                }
            }
            if(_S878)
            {
                return _S642;
            }
            if(_S743)
            {
                var _S879 : vec3<f32> = throughput_6 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf));
                var _S880 : f32 = lobe_2.pdf;
                throughput_7 = _S879;
                survival_probability_0 = _S880;
            }
            else
            {
                var _S881 : vec3<f32> = throughput_6 * max(lobe_2.throughput, _S641);
                throughput_7 = _S881;
                survival_probability_0 = density_5;
            }
            var _S882 : bool;
            if(_S695)
            {
                _S882 = !_S707;
            }
            else
            {
                _S882 = false;
            }
            var _S883 : bool;
            if(_S882)
            {
                _S883 = _S683;
            }
            else
            {
                _S883 = false;
            }
            var _S884 : bool;
            if(_S883)
            {
                _S884 = _S855;
            }
            else
            {
                _S884 = false;
            }
            if(_S884)
            {
                chain_0 = here_0;
                var _S885 : u32 = (insertBits((chain_0.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S886 : u32 = select(u32(0), u32(1), _S690);
                var _S887 : u32 = (insertBits((_S885), (_S886), (u32(21)), (u32(1))));
                chain_0.path = _S887;
                var _S888 : f32 = chain_0.jac * lobe_2.pdf;
                chain_0.jac = _S888;
                chain_0.dir = dir_13;
                chain_throughput_1 = throughput_7;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            var _S889 : Vertex = Vertex_x24init_0(_S867, lobe_index_0, lobe_2.pdf, abs(dot(surface_5.geometry_n, dir_13)), is_inside_5);
            prev_0 = _S889;
            var _S890 : f32 = lobe_2.pdf;
            var _S891 : bool;
            if(_S853)
            {
                _S891 = (_S687.x) == (_S687.y);
            }
            else
            {
                _S891 = false;
            }
            var _S892 : f32 = select(_S890, sky_pdf_0, _S891);
            var _S893 : bool;
            if(refracted_4)
            {
                _S893 = !_S785;
            }
            else
            {
                _S893 = false;
            }
            var is_inside_6 : bool;
            if(_S893)
            {
                var _S894 : bool = !is_inside_5;
                is_inside_6 = _S894;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_2.unit_direction = dir_13;
            var _S895 : Surface = surface_5;
            var _S896 : f32 = select(_S895.geometry_offset, 0.0f, straight_0);
            var _S897 : vec3<f32> = (vec3<f32>(0) - _S685.smooth_n);
            var _S898 : bool = is_inside_6 != _S785;
            var _S899 : vec3<f32> = select(_S685.smooth_n, _S897, _S898);
            var _S900 : vec3<f32> = ray_2.origin + vec3<f32>(_S896) * _S899;
            ray_2.origin = _S900;
            chain_throughput_0 = chain_throughput_1;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_6;
            throughput_2 = throughput_7;
            density_5 = survival_probability_0;
            sky_pdf_0 = _S892;
        }
        else
        {
            prev_0.rough = false;
            prev_0.pdf = 0.0f;
            straight_0 = false;
            throughput_2 = throughput_4;
            density_5 = density_3;
            sky_pdf_0 = 0.0f;
        }
        var _S901 : u32 = (uniforms_uint.max_bounces);
        var _S902 : bool = b_2 >= _S901;
        if(_S902)
        {
            if(_S690)
            {
                _S743 = true;
            }
            else
            {
                _S743 = !scatter_0;
            }
            if(_S743)
            {
                wrong_side_0 = true;
            }
            else
            {
                var _S903 : u32 = (uniforms_uint.max_bounces);
                wrong_side_0 = b_2 > _S903;
            }
            _S743 = wrong_side_0;
        }
        else
        {
            _S743 = false;
        }
        if(replay_0)
        {
            wrong_side_0 = _S743;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S642;
        }
        if(_S695)
        {
            if(_S666)
            {
                var _S904 : vec3<f32> = throughput_2 * emission_1;
                var candidate_5 : Reservoir = chain_0;
                var _S905 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
                var _S906 : bool = _S905 == u32(1);
                if(_S906)
                {
                    var _S907 : vec3<f32> = safeDivide(_S904, chain_throughput_0);
                    candidate_5.radiance = _S907;
                }
                var _S908 : Reservoir = withEnd(candidate_5, u32(2), b_2, _S904);
                offer(&((*sel_1)), _S908, _S904 * vec3<f32>(scale_1) / vec3<f32>(density_5));
            }
            if(_S666)
            {
                refracted_4 = true;
            }
            else
            {
                refracted_4 = scatter_0;
            }
            if(refracted_4)
            {
                var _S909 : f32 = survivalProbability(throughput_2, density_5);
                survival_probability_0 = _S909;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            var _S910 : u32 = stream(r_2.seed, b_2 + u32(128));
            var _S911 : Random = pcg(_S910);
            var _S912 : bool = survival_probability_0 < (_S911.value);
            if(_S912)
            {
                _S744 = true;
            }
            else
            {
                _S744 = _S743;
            }
            if(_S744)
            {
                break;
            }
            var _S913 : f32 = density_5 * survival_probability_0;
            density_2 = _S913;
        }
        else
        {
            density_2 = density_5;
        }
        var _S914 : Ray = ray_2;
        var _S915 : f32 = distance(reconnection_0, ray_2.origin) * 1.0010000467300415f;
        if(replay_0)
        {
            refracted_4 = _S718;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            _S744 = _S645 == u32(1);
        }
        else
        {
            _S744 = false;
        }
        var _S916 : f32 = select(4.294967296e+09f, _S915, _S744);
        var _S917 : Hit;
        if(straight_0)
        {
            _S917 = hit_1;
        }
        else
        {
            _S917 = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        }
        var _S918 : Hit = (traverseInstanceBVH((_S914), (_S672), (_S916), (_S917)));
        hit_1 = _S918;
        if(replay_0)
        {
            _S781 = _S718;
        }
        else
        {
            _S781 = false;
        }
        if(_S781)
        {
            _S782 = _S645 == u32(1);
        }
        else
        {
            _S782 = false;
        }
        if(_S782)
        {
            _S783 = (hit_1.instance_index) == (_S659.instance_index);
        }
        else
        {
            _S783 = false;
        }
        if(_S783)
        {
            _S784 = (hit_1.triangle_index) == (_S659.triangle_index);
        }
        else
        {
            _S784 = false;
        }
        if(_S784)
        {
            hit_1.uv = _S659.uv;
            var _S919 : f32 = distance(reconnection_0, ray_2.origin);
            hit_1.distance = _S919;
        }
        if(replay_0)
        {
            _S785 = _S718;
        }
        else
        {
            _S785 = false;
        }
        if(_S785)
        {
            _S786 = _S645 == u32(3);
        }
        else
        {
            _S786 = false;
        }
        if(_S786)
        {
            _S787 = (hit_1.instance_index) != u32(4294967295);
        }
        else
        {
            _S787 = false;
        }
        if(_S787)
        {
            return _S642;
        }
        var _S920 : bool = (hit_1.instance_index) == u32(4294967295);
        if(_S920)
        {
            var _S921 : bool = !nee_vertex_0.none;
            var _S922 : f32 = select(0.0f, sky_pdf_0, _S921);
            var _S923 : f32 = escapeWeight_0(_S922, ray_2.unit_direction);
            var _S924 : vec3<f32> = environment_0(ray_2.unit_direction);
            var _S925 : vec3<f32> = throughput_2 * _S924;
            if(replay_0)
            {
                if(_S718)
                {
                    is_inside_5 = _S645 == u32(3);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(_S925 * vec3<f32>(_S923) / vec3<f32>(r_2.jac), density_2 / r_2.jac);
                }
                if(_S657)
                {
                    is_inside_5 = _S654;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = b_2 == _S643;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !prev_0.rough;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(_S925 * vec3<f32>(_S923), 1.0f);
                }
                return _S642;
            }
            var candidate_6 : Reservoir = chain_0;
            var _S926 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
            var _S927 : bool = _S926 == u32(1);
            if(_S927)
            {
                var _S928 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
                var _S929 : bool = _S928 == b_2;
                var _S930 : f32 = select(_S923, 1.0f, _S929);
                var _S931 : vec3<f32> = safeDivide(_S925 * vec3<f32>(_S930), chain_throughput_0);
                candidate_6.radiance = _S931;
            }
            else
            {
                var _S932 : bool = prev_0.rough;
                if(_S932)
                {
                    var _S933 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                    var _S934 : u32 = (insertBits((_S933), (u32(3)), (u32(10)), (u32(2))));
                    var _S935 : u32 = (insertBits((_S934), (prev_0.lobe), (u32(15)), (u32(3))));
                    var _S936 : bool = prev_0.inside;
                    var _S937 : u32 = select(u32(0), u32(1), _S936);
                    var _S938 : u32 = (insertBits((_S935), (_S937), (u32(22)), (u32(1))));
                    candidate_6.path = _S938;
                    candidate_6.jac = prev_0.pdf;
                    candidate_6.dir = ray_2.unit_direction;
                }
            }
            var _S939 : vec3<f32> = _S925 * vec3<f32>(_S923);
            var _S940 : Reservoir = withEnd(candidate_6, u32(3), b_2, _S939);
            offer(&((*sel_1)), _S940, _S939 * vec3<f32>(scale_1) / vec3<f32>(density_2));
            break;
        }
        var _S941 : vec3<f32> = ray_2.origin + vec3<f32>(hit_1.distance) * ray_2.unit_direction;
        ray_2.origin = _S941;
        var _S942 : u32 = b_2 + u32(1);
        b_2 = _S942;
    }
    return _S642;
}

fn shift_0( dom_1 : Domain,  r_3 : Reservoir) -> Shift
{
    var _S943 : vec3<f32> = vec3<f32>(0.0f);
    var _S944 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S943, 0.0f, vec4<u32>(u32(0)), _S943, _S943), 0.0f, _S943, u32(0));
    var sel_2 : Selection = _S944;
    var _S945 : bool = (r_3.w) <= 0.0f;
    if(_S945)
    {
        return Shift_x24init_0(_S943, 0.0f);
    }
    var _S946 : Shift = walk_0(dom_1, r_3, true, 0.0f, &(sel_2));
    return _S946;
}

fn partner_0( p_5 : vec2<i32>,  t_1 : u32) -> vec2<i32>
{
    var sizes_0 : array<i32, i32(3)> = array<i32, i32(3)>( i32(254), i32(230), i32(210) );
    var _S947 : u32 = (uniforms_uint.frame);
    var _S948 : u32 = hash(_S947 * u32(3) + t_1);
    var _S949 : vec2<i32> = vec2<i32>(i32(1));
    var _S950 : vec2<i32> = vec2<i32>(i32(-1));
    var _S951 : vec2<bool> = vec2<bool>(((_S948 & (u32(1)))) != u32(0), ((_S948 & (u32(2)))) != u32(0));
    var _S952 : vec2<i32> = select(_S949, _S950, _S951);
    var _S953 : bool = ((_S948 & (u32(4)))) != u32(0);
    var _S954 : vec2<i32> = vec2<i32>(i32((((_S948 >> (u32(8)))) & (u32(255)))), i32((((_S948 >> (u32(16)))) & (u32(255)))));
    var _S955 : vec2<i32> = p_5.yx;
    var _S956 : vec2<i32> = select(p_5, _S955, _S953);
    var _S957 : vec2<i32> = vec2<i32>(sizes_0[t_1]);
    var _S958 : vec2<i32> = _S956 % _S957;
    var _S959 : vec2<i32> = _S957 - _S958;
    var _S960 : vec2<bool> = _S952 < vec2<i32>(i32(0));
    var _S961 : vec2<i32> = select(_S958, _S959, _S960);
    var _S962 : vec2<i32> = (_S961 + _S954) % _S957;
    var _S963 : vec4<i32> = (textureLoad(pairing, (_S962), (t_1), 0));
    var _S964 : vec2<i32> = _S963.xy * _S952;
    var _S965 : vec2<i32> = _S964.yx;
    var _S966 : vec2<i32> = select(_S964, _S965, _S953);
    return p_5 + _S966;
}

struct ShiftJob
{
     dom : Domain,
     r : Reservoir,
};

fn spatialJob_0( p_6 : vec2<i32>,  t_2 : u32,  job_0 : ptr<function, ShiftJob>) -> bool
{
    var _S967 : bool = t_2 > u32(2);
    var _S968 : bool;
    if(_S967)
    {
        _S968 = true;
    }
    else
    {
        var _S969 : vec2<u32> = (uniforms_uint.render_size);
        _S968 = (any((p_6 >= vec2<i32>(_S969))));
    }
    if(_S968)
    {
        return false;
    }
    var _S970 : Reservoir = (loadReservoir(reservoir_temp, (p_6)));
    (*job_0).r = _S970;
    var _S971 : bool = ((*job_0).r.w) > 0.0f;
    if(_S971)
    {
        var _S972 : vec2<i32> = partner_0(p_6, t_2);
        var _S973 : Domain = (*job_0).dom;
        var _S974 : bool = (storedDomain(reservoir_temp, (_S972), &(_S973)));
        (*job_0).dom = _S973;
        _S968 = _S974;
    }
    else
    {
        _S968 = false;
    }
    return _S968;
}

fn Domain_x24init_0( x0_0 : vec3<f32>,  x1_0 : vec3<f32>,  hit_2 : Hit) -> Domain
{
    var _S975 : Domain;
    _S975.x0 = x0_0;
    _S975.x1 = x1_0;
    _S975.hit = hit_2;
    return _S975;
}

fn ShiftJob_x24init_0( dom_2 : Domain,  r_4 : Reservoir) -> ShiftJob
{
    var _S976 : ShiftJob;
    _S976.dom = dom_2;
    _S976.r = r_4;
    return _S976;
}

fn shiftBin_0( r_5 : Reservoir) -> u32
{
    var _S977 : u32 = (extractBits((r_5.path), (u32(10)), (u32(2))));
    var _S978 : bool = _S977 == u32(2);
    var _S979 : bool;
    if(_S978)
    {
        var _S980 : u32 = (extractBits((r_5.path), (u32(12)), (u32(3))));
        _S979 = _S980 == u32(4);
    }
    else
    {
        _S979 = false;
    }
    var _S981 : u32 = select(_S977, u32(4), _S979);
    var _S982 : u32 = (extractBits((r_5.path), (u32(5)), (u32(5))));
    var _S983 : u32 = (extractBits((r_5.path), (u32(0)), (u32(5))));
    var _S984 : u32 = _S983 + u32(1);
    var _S985 : bool = _S977 == u32(0);
    var _S986 : u32 = select(_S982, _S984, _S985);
    return _S981 * u32(8) + clamp(_S986, u32(1), u32(8)) - u32(1);
}

fn spatialBins_0( p_7 : vec2<i32>,  _S987 : ptr<function, array<u32, i32(3)>>)
{
    var _S988 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_0 : array<u32, i32(3)>;
    bins_0[i32(0)] = u32(40);
    bins_0[i32(1)] = u32(40);
    bins_0[i32(2)] = u32(40);
    var t_3 : u32 = u32(0);
    loop
    {
        var _S989 : u32 = (uniforms_uint.restir_neighbours);
        if(t_3 < _S989)
        {
        }
        else
        {
            break;
        }
        var _S990 : vec3<f32> = vec3<f32>(0.0f);
        var _S991 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S990, _S990, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S990, 0.0f, vec4<u32>(u32(0)), _S990, _S990));
        var job_1 : ShiftJob = _S991;
        var _S992 : bool = spatialJob_0(p_7, t_3, &(job_1));
        if(_S992)
        {
            var _S993 : u32 = shiftBin_0(job_1.r);
            bins_0[t_3] = _S993;
        }
        var t_4 : u32 = t_3 + u32(1);
        t_3 = t_4;
    }
    (*_S987) = bins_0;
    return;
}

fn passWalk_0( dom_3 : Domain,  r_6 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_3 : ptr<function, Selection>) -> Shift
{
    var _S994 : Shift = walk_0(dom_3, r_6, replay_1, scale_2, &((*sel_3)));
    return _S994;
}

fn passShift_0( dom_4 : Domain,  r_7 : Reservoir) -> Shift
{
    var _S995 : vec3<f32> = vec3<f32>(0.0f);
    var _S996 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S995, 0.0f, vec4<u32>(u32(0)), _S995, _S995), 0.0f, _S995, u32(0));
    var sel_4 : Selection = _S996;
    var _S997 : bool = (r_7.w) <= 0.0f;
    if(_S997)
    {
        return Shift_x24init_0(_S995, 0.0f);
    }
    var _S998 : Shift = passWalk_0(dom_4, r_7, true, 0.0f, &(sel_4));
    return _S998;
}

fn sameDomain_0( a_6 : Domain,  b_3 : Domain) -> bool
{
    var _S999 : bool = (all(((a_6.x0) == (b_3.x0))));
    var _S1000 : bool;
    if(_S999)
    {
        _S1000 = (a_6.hit.instance_index) == (b_3.hit.instance_index);
    }
    else
    {
        _S1000 = false;
    }
    if(_S1000)
    {
        _S1000 = (a_6.hit.triangle_index) == (b_3.hit.triangle_index);
    }
    else
    {
        _S1000 = false;
    }
    if(_S1000)
    {
        _S1000 = (all(((a_6.hit.uv) == (b_3.hit.uv))));
    }
    else
    {
        _S1000 = false;
    }
    return _S1000;
}

fn temporalJob_0( p_8 : vec2<i32>,  q_0 : vec2<i32>,  t_5 : u32,  job_2 : ptr<function, ShiftJob>,  target_0 : bool) -> bool
{
    var _S1001 : bool = t_5 > u32(1);
    var _S1002 : bool;
    if(_S1001)
    {
        _S1002 = true;
    }
    else
    {
        var _S1003 : vec2<u32> = (uniforms_uint.render_size);
        _S1002 = (any((p_8 >= vec2<i32>(_S1003))));
    }
    if(_S1002)
    {
        _S1002 = true;
    }
    else
    {
        var _S1004 : bool = ((false));
        _S1002 = _S1004;
    }
    if(_S1002)
    {
        _S1002 = true;
    }
    else
    {
        _S1002 = (q_0.x) < i32(0);
    }
    if(_S1002)
    {
        return false;
    }
    var _S1005 : bool = t_5 == u32(0);
    if(_S1005)
    {
        var _S1006 : Reservoir = (loadReservoir(reservoir_prev, (q_0)));
        (*job_2).r = _S1006;
        var _S1007 : bool = ((*job_2).r.w) > 0.0f;
        if(_S1007)
        {
            var _S1008 : bool = !target_0;
            if(_S1008)
            {
                _S1002 = true;
            }
            else
            {
                var _S1009 : Domain = (*job_2).dom;
                var _S1010 : bool = (storedDomain(reservoir_initial, (p_8), &(_S1009)));
                (*job_2).dom = _S1009;
                _S1002 = _S1010;
            }
        }
        else
        {
            _S1002 = false;
        }
        return _S1002;
    }
    var _S1011 : Reservoir = (loadReservoir(reservoir_initial, (p_8)));
    (*job_2).r = _S1011;
    var _S1012 : bool = !target_0;
    if(_S1012)
    {
        var _S1013 : bool = ((false));
        _S1002 = _S1013;
    }
    else
    {
        _S1002 = false;
    }
    if(_S1002)
    {
        return ((*job_2).r.w) > 0.0f;
    }
    var _S1014 : Domain = (previousDomain((q_0)));
    (*job_2).dom = _S1014;
    var _S1015 : vec3<f32> = vec3<f32>(0.0f);
    var _S1016 : Domain = Domain_x24init_0(_S1015, _S1015, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var own_0 : Domain = _S1016;
    var _S1017 : bool = ((*job_2).r.w) > 0.0f;
    if(_S1017)
    {
        var _S1018 : bool = ((false));
        if(_S1018)
        {
            _S1002 = true;
        }
        else
        {
            var _S1019 : bool = (storedDomain(reservoir_initial, (p_8), &(own_0)));
            if(_S1019)
            {
                var _S1020 : bool = sameDomain_0((*job_2).dom, own_0);
                _S1002 = _S1020;
            }
            else
            {
                _S1002 = false;
            }
            _S1002 = !_S1002;
        }
    }
    else
    {
        _S1002 = false;
    }
    return _S1002;
}

fn temporalShiftAt_0( p_9 : vec2<i32>,  q_1 : vec2<i32>,  t_6 : u32) -> Shift
{
    var _S1021 : vec3<f32> = vec3<f32>(0.0f);
    var _S1022 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1021, _S1021, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1021, 0.0f, vec4<u32>(u32(0)), _S1021, _S1021));
    var job_3 : ShiftJob = _S1022;
    var _S1023 : bool = temporalJob_0(p_9, q_1, t_6, &(job_3), true);
    var _S1024 : bool = !_S1023;
    if(_S1024)
    {
        return Shift_x24init_0(_S1021, 0.0f);
    }
    var _S1025 : Shift = passShift_0(job_3.dom, job_3.r);
    return _S1025;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_0 : u32) -> u32
{
    var _S1026 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_0 : u32 = u32(0);
    var group_0 : u32 = _S1026;
    var start_4 : u32 = u32(0);
    loop
    {
        if(bin_0 < u32(40))
        {
        }
        else
        {
            break;
        }
        var _S1027 : u32 = (queued_shifts[(u32(3) + bin_0)]);
        var _S1028 : u32 = (_S1027 + u32(63)) / u32(64);
        var _S1029 : bool = group_0 < _S1028;
        if(_S1029)
        {
            var _S1030 : u32 = group_0 * u32(64) + local_invocation_index_0;
            var _S1031 : bool = _S1030 < _S1027;
            if(_S1031)
            {
                var _S1032 : u32 = (queued_shifts[(u32(83) + start_4 + _S1030)]);
                return _S1032;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1028;
        var start_5 : u32 = start_4 + _S1027;
        var bin_1 : u32 = bin_0 + u32(1);
        bin_0 = bin_1;
        group_0 = group_1;
        start_4 = start_5;
    }
    return u32(4294967295);
}

var<workgroup> bin_jobs_0 : array<atomic<u32>, i32(40)>;

var<workgroup> bin_offsets_0 : array<u32, i32(40)>;

fn queueShifts_0( p_10 : vec2<i32>,  bins_1 : array<u32, i32(3)>,  global_invocation_id_0 : vec3<u32>,  local_invocation_index_1 : u32)
{
    var _S1033 : array<u32, i32(3)> = array<u32, i32(3)>(u32(0), u32(0), u32(0));
    var slots_0 : array<u32, i32(3)>;
    slots_0[i32(0)] = u32(0);
    slots_0[i32(1)] = u32(0);
    slots_0[i32(2)] = u32(0);
    var t_7 : u32 = u32(0);
    loop
    {
        if(t_7 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1034 : u32 = t_7;
        var _S1035 : bool = (bins_1[t_7]) < u32(40);
        if(_S1035)
        {
            var _S1036 : u32 = atomicAdd(&(bin_jobs_0[bins_1[_S1034]]), u32(1));
            slots_0[t_7] = _S1036;
        }
        var t_8 : u32 = t_7 + u32(1);
        t_7 = t_8;
    }
    workgroupBarrier();
    var _S1037 : bool = local_invocation_index_1 < u32(40);
    var bin_2 : u32;
    var groups_0 : u32;
    if(_S1037)
    {
        var _S1038 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_1]));
        var _S1039 : bool = _S1038 > u32(0);
        if(_S1039)
        {
            bin_2 = u32(0);
            groups_0 = u32(0);
            loop
            {
                if(bin_2 < local_invocation_index_1)
                {
                }
                else
                {
                    break;
                }
                var _S1040 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
                var start_6 : u32 = groups_0 + _S1040;
                var bin_3 : u32 = bin_2 + u32(1);
                bin_2 = bin_3;
                groups_0 = start_6;
            }
            var _S1041 : u32 = (atomicAdd(&shift_queue.cursors[(local_invocation_index_1)], (_S1038)));
            bin_offsets_0[local_invocation_index_1] = groups_0 + _S1041;
        }
    }
    workgroupBarrier();
    t_7 = u32(0);
    loop
    {
        if(t_7 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1042 : u32 = t_7;
        var _S1043 : bool = (bins_1[t_7]) < u32(40);
        if(_S1043)
        {
            shift_queue.jobs[(bin_offsets_0[bins_1[_S1042]] + slots_0[t_7])] = ((((u32(p_10.x) | (((u32(p_10.y) << (u32(14))))))) | (((t_7 << (u32(28)))))));
        }
        var t_9 : u32 = t_7 + u32(1);
        t_7 = t_9;
    }
    var _S1044 : bool = (all(((global_invocation_id_0.xy) == vec2<u32>(u32(0)))));
    if(_S1044)
    {
        bin_2 = u32(0);
        groups_0 = u32(0);
        loop
        {
            if(bin_2 < u32(40))
            {
            }
            else
            {
                break;
            }
            var _S1045 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
            var groups_1 : u32 = groups_0 + (_S1045 + u32(63)) / u32(64);
            var bin_4 : u32 = bin_2 + u32(1);
            bin_2 = bin_4;
            groups_0 = groups_1;
        }
        shift_queue.dispatch = array<u32, 3>((min(groups_0, u32(65535))), ((groups_0 + u32(65534)) / u32(65535)), (u32(1)));
    }
    return;
}

fn previousValid_0( q_2 : vec2<i32>) -> bool
{
    var _S1046 : bool = (all((q_2 >= vec2<i32>(i32(0)))));
    var _S1047 : bool;
    if(_S1046)
    {
        var _S1048 : vec2<u32> = (uniforms_uint.render_size);
        _S1047 = (all((q_2 < vec2<i32>(_S1048))));
    }
    else
    {
        _S1047 = false;
    }
    if(_S1047)
    {
        var _S1049 : vec4<u32> = (textureLoad(reservoir_prev, (q_2), (u32(0)), 0));
        _S1047 = (bitcast<f32>((_S1049.w))) > 0.0f;
    }
    else
    {
        _S1047 = false;
    }
    return _S1047;
}

fn project_0( view_2 : mat3x3<f32>,  camera_0 : vec3<f32>,  position_0 : vec3<f32>) -> vec2<f32>
{
    var _S1050 : vec3<f32> = (((view_2) * (position_0 - camera_0)));
    var _S1051 : vec2<f32> = vec2<f32>(0.5f);
    var _S1052 : vec2<f32> = _S1050.xy / vec2<f32>(_S1050.z) * _S1051 + _S1051;
    var _S1053 : vec2<f32> = vec2<f32>(_S1052.x, 1.0f - _S1052.y);
    var _S1054 : vec2<u32> = (uniforms_uint.render_size);
    return _S1053 * vec2<f32>(_S1054);
}

fn pixelOf_0( position_1 : vec3<f32>,  previous_0 : bool) -> vec2<f32>
{
    var _S1055 : mat3x3<f32>;
    if(previous_0)
    {
        var _S1056 : mat3x3<f32> = (uniforms_float.prev_view_matrix);
        _S1055 = _S1056;
    }
    else
    {
        var _S1057 : mat3x3<f32> = (uniforms_float.view_matrix);
        _S1055 = _S1057;
    }
    var _S1058 : vec3<f32> = (uniforms_float.camera_position);
    var _S1059 : vec3<f32> = (uniforms_float.prev_camera_position);
    var _S1060 : vec2<f32> = project_0(_S1055, select(_S1058, _S1059, previous_0), position_1);
    return _S1060;
}

fn temporalNeighbor_0( p_11 : vec2<i32>,  dom_5 : Domain,  seed_2 : u32) -> vec2<i32>
{
    var _S1061 : bool = previousValid_0(p_11);
    var _S1062 : bool;
    if(_S1061)
    {
        var _S1063 : Domain = (previousDomain((p_11)));
        var _S1064 : bool = sameDomain_0(_S1063, dom_5);
        _S1062 = _S1064;
    }
    else
    {
        _S1062 = false;
    }
    if(_S1062)
    {
        return p_11;
    }
    var _S1065 : bool = (dom_5.hit.instance_index) == u32(4294967295);
    if(_S1065)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1066 : vec2<f32> = pixelOf_0(dom_5.x1, true);
    var _S1067 : vec2<i32> = vec2<i32>(floor(_S1066));
    var _S1068 : bool = previousValid_0(_S1067);
    var _S1069 : bool = !_S1068;
    if(_S1069)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1070 : vec4<u32> = (textureLoad(reservoir_prev, (_S1067), (u32(0)), 0));
    var _S1071 : Domain = (previousDomain((_S1067)));
    var _S1072 : bool = (_S1071.hit.instance_index) == (dom_5.hit.instance_index);
    if(_S1072)
    {
        var _S1073 : f32 = distance(_S1071.x1, dom_5.x1);
        var _S1074 : f32 = dom_5.hit.distance * 8.0f;
        var _S1075 : vec2<u32> = (uniforms_uint.render_size);
        _S1062 = _S1073 <= (_S1074 / f32(_S1075.x));
    }
    else
    {
        _S1062 = false;
    }
    if(_S1062)
    {
        return _S1067;
    }
    var _S1076 : vec2<f32> = vec2<f32>(p_11 + _S1067) + vec2<f32>(1.0f);
    var _S1077 : vec2<f32> = pixelOf_0(_S1071.x1, false);
    var _S1078 : vec2<i32> = vec2<i32>(floor(_S1076 - _S1077));
    var _S1079 : vec2<i32> = vec2<i32>(i32(-1));
    var _S1080 : bool = previousValid_0(_S1078);
    var _S1081 : vec2<i32> = select(_S1079, _S1078, _S1080);
    return _S1081;
}

fn sampleNeighbor_0( p_12 : vec2<i32>,  seed_3 : u32) -> vec2<i32>
{
    var _S1082 : bool = ((false));
    if(_S1082)
    {
        var _S1083 : vec2<i32> = vec2<i32>(i32(-1));
        var _S1084 : bool = previousValid_0(p_12);
        var _S1085 : vec2<i32> = select(_S1083, p_12, _S1084);
        return _S1085;
    }
    var _S1086 : vec3<f32> = vec3<f32>(0.0f);
    var _S1087 : Domain = Domain_x24init_0(_S1086, _S1086, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_6 : Domain = _S1087;
    var _S1088 : vec2<u32> = (uniforms_uint.render_size);
    var _S1089 : bool = (any((p_12 >= vec2<i32>(_S1088))));
    var _S1090 : bool;
    if(_S1089)
    {
        _S1090 = true;
    }
    else
    {
        var _S1091 : bool = (storedDomain(reservoir_initial, (p_12), &(dom_6)));
        _S1090 = !_S1091;
    }
    if(_S1090)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1092 : vec2<i32> = temporalNeighbor_0(p_12, dom_6, seed_3);
    return _S1092;
}

fn storedNeighbor_0( p_13 : vec2<i32>) -> vec2<i32>
{
    var _S1093 : Reservoir = (loadReservoir(reservoir_initial, (p_13)));
    var _S1094 : vec2<i32> = sampleNeighbor_0(p_13, _S1093.seed);
    return _S1094;
}

fn temporalBins_0( p_14 : vec2<i32>,  _S1095 : ptr<function, array<u32, i32(3)>>)
{
    var _S1096 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_2 : array<u32, i32(3)>;
    bins_2[i32(0)] = u32(40);
    bins_2[i32(1)] = u32(40);
    bins_2[i32(2)] = u32(40);
    var _S1097 : vec2<i32> = storedNeighbor_0(p_14);
    var t_10 : u32 = u32(0);
    loop
    {
        if(t_10 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S1098 : vec3<f32> = vec3<f32>(0.0f);
        var _S1099 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1098, _S1098, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1098, 0.0f, vec4<u32>(u32(0)), _S1098, _S1098));
        var job_4 : ShiftJob = _S1099;
        var _S1100 : bool = temporalJob_0(p_14, _S1097, t_10, &(job_4), false);
        if(_S1100)
        {
            var _S1101 : u32 = shiftBin_0(job_4.r);
            bins_2[t_10] = _S1101;
        }
        var t_11 : u32 = t_10 + u32(1);
        t_10 = t_11;
    }
    (*_S1095) = bins_2;
    return;
}

fn countShifts_0( bins_3 : array<u32, i32(3)>,  local_invocation_index_2 : u32)
{
    var t_12 : u32 = u32(0);
    loop
    {
        if(t_12 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1102 : u32 = t_12;
        var _S1103 : bool = (bins_3[t_12]) < u32(40);
        if(_S1103)
        {
            var _S1104 : u32 = atomicAdd(&(bin_jobs_0[bins_3[_S1102]]), u32(1));
        }
        var t_13 : u32 = t_12 + u32(1);
        t_12 = t_13;
    }
    workgroupBarrier();
    var _S1105 : bool = local_invocation_index_2 < u32(40);
    if(_S1105)
    {
        var _S1106 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_2]));
        var _S1107 : bool = _S1106 > u32(0);
        if(_S1107)
        {
            var _S1108 : u32 = (atomicAdd(&shift_queue.counts[(local_invocation_index_2)], (_S1106)));
        }
    }
    return;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_1 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var seed_4 : u32;
    var _S1109 : vec2<u32> = global_invocation_id_1.xy;
    var _S1110 : vec2<i32> = vec2<i32>(_S1109 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
    var i_8 : u32 = local_invocation_index_3;
    loop
    {
        if(i_8 < u32(576))
        {
        }
        else
        {
            break;
        }
        var _S1111 : vec2<i32> = _S1110 + vec2<i32>(i32(i_8 % u32(24)), i32(i_8 / u32(24)));
        var _S1112 : bool = (all((_S1111 >= vec2<i32>(i32(0)))));
        var _S1113 : bool;
        if(_S1112)
        {
            var _S1114 : vec2<u32> = (uniforms_uint.render_size);
            _S1113 = (all((_S1111 < vec2<i32>(_S1114))));
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            var _S1115 : vec4<u32> = (textureLoad(reservoir_prev, (_S1111), (u32(0)), 0));
            var _S1116 : u32 = _S1115.x;
            var _S1117 : bool = (bitcast<f32>((_S1115.z))) > 0.0f;
            var _S1118 : u32 = select(u32(0), _S1116, _S1117);
            seed_4 = _S1118;
        }
        else
        {
            seed_4 = u32(0);
        }
        duplication_seeds_0[i_8] = seed_4;
        var i_9 : u32 = i_8 + u32(64);
        i_8 = i_9;
    }
    workgroupBarrier();
    var _S1119 : u32 = local_invocation_id_0.y;
    var _S1120 : u32 = local_invocation_id_0.x;
    var _S1121 : u32 = duplication_seeds_0[(_S1119 + u32(8)) * u32(24) + _S1120 + u32(8)];
    seed_4 = u32(0);
    var count_1 : u32 = u32(0);
    loop
    {
        if(seed_4 < u32(17))
        {
        }
        else
        {
            break;
        }
        var x_1 : u32 = u32(0);
        loop
        {
            if(x_1 < u32(17))
            {
            }
            else
            {
                break;
            }
            var _S1122 : bool = (duplication_seeds_0[(_S1119 + seed_4) * u32(24) + _S1120 + x_1]) == _S1121;
            var _S1123 : u32 = select(u32(0), u32(1), _S1122);
            var count_2 : u32 = count_1 + _S1123;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_0 : u32 = seed_4 + u32(1);
        seed_4 = y_0;
    }
    var _S1124 : f32 = f32(count_1 - u32(1)) / 288.0f;
    var _S1125 : bool = _S1121 != u32(0);
    var _S1126 : f32 = select(0.0f, _S1124, _S1125);
    textureStore(duplication_out, (vec2<i32>(_S1109)), 0, (vec4<u32>((bitcast<u32>((_S1126))), u32(0), u32(0), u32(0))));
    return;
}

fn offerShifted( sel_5 : ptr<function, Selection>,  r_8 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_8;
    var _S1127 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1127;
    var _S1128 : f32 = r_8.jac * shifted_0.jac;
    candidate_7.jac = _S1128;
    offer(&((*sel_5)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_8.w));
    return;
}

fn finalize( sel_6 : Selection,  c_2 : f32) -> Reservoir
{
    var r_9 : Reservoir = sel_6.r;
    var _S1129 : f32 = rgb_to_greyscale(r_9.f);
    var _S1130 : f32 = sel_6.w_sum / _S1129;
    var _S1131 : bool = _S1129 > 0.0f;
    var _S1132 : f32 = select(0.0f, _S1130, _S1131);
    r_9.w = _S1132;
    r_9.c = c_2;
    return r_9;
}

fn restir_spatial_0( global_invocation_id_2 : vec3<u32>)
{
    var _S1133 : vec2<u32> = global_invocation_id_2.xy;
    var _S1134 : vec2<i32> = vec2<i32>(_S1133);
    var _S1135 : vec3<f32> = vec3<f32>(0.0f);
    var _S1136 : Domain = Domain_x24init_0(_S1135, _S1135, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_7 : Domain = _S1136;
    var _S1137 : bool = (currentDomain((_S1134), &(dom_7)));
    var _S1138 : bool = !_S1137;
    if(_S1138)
    {
        storeReservoir(reservoir_prev_out, (_S1134), (Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1135, 0.0f, vec4<u32>(u32(0)), _S1135, _S1135)), (dom_7.hit));
        var _S1139 : vec2<f32> = vec2<f32>(_S1133);
        var _S1140 : vec2<u32> = (uniforms_uint.render_size);
        var _S1141 : vec2<f32> = _S1139 / vec2<f32>(_S1140.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1142 : vec3<f32> = vec3<f32>(_S1141, 1.0f);
        var _S1143 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1144 : vec3<f32> = (normalize(((((_S1143) * (_S1142))))));
        var _S1145 : vec3<f32> = environment_0(_S1144);
        textureStore(compute_out, (_S1134), (u32(0)), (vec4<f32>(_S1145, 1.0f)));
        var _S1146 : u32 = (uniforms_uint.is_temporal);
        var _S1147 : bool = _S1146 == u32(1);
        if(_S1147)
        {
            textureStore(compute_out, (_S1134), (u32(1)), (vec4<f32>(0.0f)));
        }
        return;
    }
    var _S1148 : Reservoir = (loadReservoir(reservoir_temp, (_S1134)));
    var partners_0 : array<vec2<i32>, i32(3)>;
    var t_14 : u32 = u32(0);
    var domains_0 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1148.c;
    loop
    {
        var _S1149 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1149)
        {
        }
        else
        {
            break;
        }
        var _S1150 : vec2<i32> = partner_0(_S1134, t_14);
        partners_0[t_14] = _S1150;
        var neighbor_0 : Domain = _S1136;
        var _S1151 : bool = (currentDomain((_S1150), &(neighbor_0)));
        if(_S1151)
        {
            var domains_1 : u32 = (domains_0 | (((u32(1) << (t_14)))));
            var count_4 : f32 = count_3 + 1.0f;
            var _S1152 : vec4<u32> = (textureLoad(reservoir_temp, (_S1150), (u32(0)), 0));
            var c_sum_1 : f32 = c_sum_0 + (bitcast<f32>((_S1152.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    var _S1153 : f32 = _S1148.c / max(count_3, 1.0f);
    var _S1154 : f32 = rgb_to_greyscale(_S1148.f);
    var _S1155 : bool = count_3 == 0.0f;
    var _S1156 : f32 = select(0.0f, 1.0f, _S1155);
    var _S1157 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1135, 0.0f, vec4<u32>(u32(0)), _S1135, _S1135), 0.0f, _S1135, u32(0));
    var sel_7 : Selection = _S1157;
    var _S1158 : u32 = (uniforms_uint.frame);
    var _S1159 : u32 = hash(_S1158);
    var _S1160 : u32 = global_invocation_id_2.x;
    var _S1161 : vec2<u32> = (uniforms_uint.render_size);
    var _S1162 : u32 = stream(_S1159, _S1160 + _S1161.x * global_invocation_id_2.y);
    var _S1163 : u32 = stream(_S1162, u32(195));
    sel_7.random_state = _S1163;
    t_14 = u32(0);
    var canonical_mis_0 : f32 = _S1156;
    loop
    {
        var _S1164 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1164)
        {
        }
        else
        {
            break;
        }
        var _S1165 : vec2<i32> = partners_0[t_14];
        var _S1166 : bool = ((((domains_0 >> (t_14))) & (u32(1)))) != u32(0);
        if(_S1166)
        {
            var _S1167 : Reservoir = (loadReservoir(reservoir_temp, (_S1165)));
            var _S1168 : vec4<u32> = (textureLoad(shift_data, (_S1165), (t_14), 0));
            var _S1169 : vec4<f32> = (bitcast<vec4<f32>>((_S1168)));
            var _S1170 : vec4<u32> = (textureLoad(shift_data, (_S1134), (t_14), 0));
            var _S1171 : vec4<f32> = (bitcast<vec4<f32>>((_S1170)));
            var _S1172 : f32 = (_S1167.c + _S1153) / c_sum_0;
            var _S1173 : bool = _S1154 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1173)
            {
                var _S1174 : f32 = _S1172 * _S1153 * _S1154;
                var _S1175 : f32 = _S1153 * _S1154;
                var _S1176 : f32 = rgb_to_greyscale(_S1171.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1174 / (_S1175 + _S1167.c * _S1176);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1177 : f32 = rgb_to_greyscale(_S1167.f);
            var _S1178 : vec3<f32> = _S1169.xyz;
            var _S1179 : Shift = Shift_x24init_0(_S1178, _S1169.w);
            var _S1180 : f32 = _S1172 * _S1167.c * _S1177;
            var _S1181 : f32 = _S1167.c * _S1177;
            var _S1182 : f32 = rgb_to_greyscale(_S1178);
            offerShifted(&(sel_7), _S1167, _S1179, _S1180 / (_S1181 + _S1153 * _S1182));
            canonical_mis_0 = canonical_mis_1;
        }
        var t_16 : u32 = t_14 + u32(1);
        t_14 = t_16;
    }
    offerShifted(&(sel_7), _S1148, Shift_x24init_0(_S1148.f, 1.0f), canonical_mis_0);
    var _S1183 : Reservoir = finalize(sel_7, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1134), (_S1183), (dom_7.hit));
    textureStore(reservoir_prev_out, (_S1134), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_7.hit.uv))), u32(0), u32(0))));
    var _S1184 : Surface = (surfaceAt((dom_7.hit), (dom_7.x1), (sel_7.random_state)));
    var _S1185 : vec3<f32> = (normalize((dom_7.x0 - dom_7.x1)));
    var _S1186 : f32 = (sign((dot(_S1185, _S1184.smooth_n))));
    var _S1187 : vec3<f32> = _S1184.material.emissive * vec3<f32>(max(_S1186, 0.0f));
    var _S1188 : vec3<f32> = select(_S1187, _S1135, _S1184.skip);
    var _S1189 : vec3<f32> = clamp(sel_7.color + _S1188, _S1135, vec3<f32>(65519.0f));
    textureStore(compute_out, (_S1134), (u32(0)), (vec4<f32>(_S1189, 1.0f)));
    var _S1190 : u32 = (uniforms_uint.is_temporal);
    var _S1191 : bool = _S1190 == u32(1);
    if(_S1191)
    {
        textureStore(compute_out, (_S1134), (u32(1)), (vec4<f32>(dom_7.x1, f32(dom_7.hit.instance_index))));
    }
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1192 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    var _S1193 : bool = _S1192 != u32(4294967295);
    if(_S1193)
    {
        var _S1194 : vec2<i32> = vec2<i32>((vec2<u32>(_S1192, (_S1192 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1195 : vec3<f32> = vec3<f32>(0.0f);
        var _S1196 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1195, _S1195, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1195, 0.0f, vec4<u32>(u32(0)), _S1195, _S1195));
        var shift_job_0 : ShiftJob = _S1196;
        var _S1197 : u32 = (_S1192 >> (u32(28)));
        var _S1198 : bool = spatialJob_0(_S1194, _S1197, &(shift_job_0));
        var _S1199 : Shift = shift_0(shift_job_0.dom, shift_job_0.r);
        textureStore(shift_data_out, (_S1194), (_S1197), (vec4<u32>((bitcast<vec3<u32>>((_S1199.f))), (bitcast<u32>((_S1199.jac))))));
    }
    return;
}

fn restir_prepass_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1200 : vec2<i32> = vec2<i32>(global_invocation_id_3.xy);
    var _S1201 : array<u32, i32(3)>;
    spatialBins_0(_S1200, &(_S1201));
    var _S1202 : array<u32, i32(3)> = _S1201;
    var t_17 : u32 = u32(0);
    loop
    {
        if(t_17 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1203 : bool = (_S1202[t_17]) == u32(40);
        if(_S1203)
        {
            textureStore(shift_data_out, (_S1200), (t_17), (vec4<u32>(u32(0))));
        }
        var t_18 : u32 = t_17 + u32(1);
        t_17 = t_18;
    }
    queueShifts_0(_S1200, _S1202, global_invocation_id_3, local_invocation_index_5);
    return;
}

fn restir_count_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1204 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_4.xy), &(_S1204));
    countShifts_0(_S1204, local_invocation_index_6);
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1205 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    var _S1206 : bool = _S1205 != u32(4294967295);
    if(_S1206)
    {
        var _S1207 : vec2<i32> = vec2<i32>((vec2<u32>(_S1205, (_S1205 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1208 : vec2<i32> = storedNeighbor_0(_S1207);
        var _S1209 : u32 = (_S1205 >> (u32(28)));
        var _S1210 : Shift = temporalShiftAt_0(_S1207, _S1208, _S1209);
        textureStore(temporal_shifts_out, (_S1207), (_S1209), (vec4<u32>((bitcast<vec3<u32>>((_S1210.f))), (bitcast<u32>((_S1210.jac))))));
    }
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1211 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1212 : array<u32, i32(3)>;
    temporalBins_0(_S1211, &(_S1212));
    var _S1213 : array<u32, i32(3)> = _S1212;
    var t_19 : u32 = u32(0);
    loop
    {
        if(t_19 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S1214 : bool = (_S1213[t_19]) == u32(40);
        if(_S1214)
        {
            textureStore(temporal_shifts_out, (_S1211), (t_19), (vec4<u32>(u32(0))));
        }
        var t_20 : u32 = t_19 + u32(1);
        t_19 = t_20;
    }
    queueShifts_0(_S1211, _S1213, global_invocation_id_5, local_invocation_index_8);
    return;
}

fn restir_temporal_count_0( global_invocation_id_6 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1215 : vec2<i32> = vec2<i32>(global_invocation_id_6.xy);
    var _S1216 : array<u32, i32(3)>;
    temporalBins_0(_S1215, &(_S1216));
    countShifts_0(_S1216, local_invocation_index_9);
    return;
}

fn restir_temporal_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1217 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1218 : vec3<f32> = vec3<f32>(0.0f);
    var _S1219 : Domain = Domain_x24init_0(_S1218, _S1218, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_8 : Domain = _S1219;
    var _S1220 : bool = (currentDomain((_S1217), &(dom_8)));
    var _S1221 : bool = !_S1220;
    if(_S1221)
    {
        storeReservoir(reservoir_temp_out, (_S1217), (Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1218, 0.0f, vec4<u32>(u32(0)), _S1218, _S1218)), (dom_8.hit));
        return;
    }
    var _S1222 : Reservoir = (loadReservoir(reservoir_initial, (_S1217)));
    var _S1223 : vec2<i32> = temporalNeighbor_0(_S1217, dom_8, _S1222.seed);
    var _S1224 : bool = (_S1223.x) >= i32(0);
    var r_10 : Reservoir;
    if(_S1224)
    {
        var _S1225 : Reservoir = (loadReservoir(reservoir_prev, (_S1223)));
        var _S1226 : f32 = min(_S1225.c, 20.0f);
        var _S1227 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1228 : bool = _S1227 == u32(1);
        var c_t_0 : f32;
        if(_S1228)
        {
            var _S1229 : vec4<u32> = (textureLoad(duplication, (_S1223), 0, 0));
            var _S1230 : f32 = (bitcast<f32>((_S1229.x)));
            var _S1231 : f32 = (mix((20.0f), (1.0f), (pow(_S1230, 0.10000000149011612f))));
            var _S1232 : f32 = min(_S1225.c, _S1231);
            c_t_0 = _S1232;
        }
        else
        {
            c_t_0 = _S1226;
        }
        var _S1233 : vec4<u32> = (textureLoad(temporal_shifts, (_S1217), (u32(0)), 0));
        var _S1234 : vec4<f32> = (bitcast<vec4<f32>>((_S1233)));
        var _S1235 : vec4<f32> = vec4<f32>(_S1222.f, 1.0f);
        var _S1236 : Domain = (previousDomain((_S1223)));
        var _S1237 : bool = sameDomain_0(_S1236, dom_8);
        var _S1238 : bool = !_S1237;
        var to_previous_0 : vec4<f32>;
        if(_S1238)
        {
            var _S1239 : vec4<u32> = (textureLoad(temporal_shifts, (_S1217), (u32(1)), 0));
            var _S1240 : vec4<f32> = (bitcast<vec4<f32>>((_S1239)));
            to_previous_0 = _S1240;
        }
        else
        {
            to_previous_0 = _S1235;
        }
        var _S1241 : f32 = rgb_to_greyscale(_S1222.f);
        var _S1242 : f32 = rgb_to_greyscale(_S1225.f);
        var _S1243 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1218, 0.0f, vec4<u32>(u32(0)), _S1218, _S1218), 0.0f, _S1218, u32(0));
        var sel_8 : Selection = _S1243;
        var _S1244 : u32 = (uniforms_uint.frame);
        var _S1245 : u32 = hash(_S1244);
        var _S1246 : u32 = global_invocation_id_7.x;
        var _S1247 : vec2<u32> = (uniforms_uint.render_size);
        var _S1248 : u32 = stream(_S1245, _S1246 + _S1247.x * global_invocation_id_7.y);
        var _S1249 : u32 = stream(_S1248, u32(194));
        sel_8.random_state = _S1249;
        var _S1250 : f32 = _S1222.c * _S1241;
        var _S1251 : f32 = rgb_to_greyscale(to_previous_0.xyz);
        var _S1252 : f32 = _S1250 / (_S1250 + c_t_0 * _S1251);
        var _S1253 : f32 = c_t_0 * _S1242;
        var _S1254 : vec3<f32> = _S1234.xyz;
        var _S1255 : f32 = rgb_to_greyscale(_S1254);
        var _S1256 : f32 = _S1253 / (_S1253 + _S1222.c * _S1255);
        var _S1257 : vec2<f32> = vec2<f32>(_S1252, _S1256);
        offerShifted(&(sel_8), _S1222, Shift_x24init_0(_S1222.f, 1.0f), _S1252);
        offerShifted(&(sel_8), _S1225, Shift_x24init_0(_S1254, _S1234.w), _S1256);
        var _S1258 : Reservoir = finalize(sel_8, _S1222.c + c_t_0);
        r_10 = _S1258;
    }
    else
    {
        r_10 = _S1222;
    }
    storeReservoir(reservoir_temp_out, (_S1217), (r_10), (dom_8.hit));
    return;
}

fn restir_initial_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1259 : vec2<i32> = vec2<i32>(global_invocation_id_8.xy);
    var _S1260 : vec3<f32> = vec3<f32>(0.0f);
    var _S1261 : Domain = Domain_x24init_0(_S1260, _S1260, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_9 : Domain = _S1261;
    var _S1262 : bool = (currentDomain((_S1259), &(dom_9)));
    var _S1263 : bool = !_S1262;
    if(_S1263)
    {
        storeReservoir(reservoir_initial_out, (_S1259), (Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1260, 0.0f, vec4<u32>(u32(0)), _S1260, _S1260)), (dom_9.hit));
        return;
    }
    var _S1264 : u32 = (uniforms_uint.frame);
    var _S1265 : u32 = hash(_S1264);
    var _S1266 : u32 = global_invocation_id_8.x;
    var _S1267 : vec2<u32> = (uniforms_uint.render_size);
    var _S1268 : u32 = stream(_S1265, _S1266 + _S1267.x * global_invocation_id_8.y);
    var _S1269 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1260, 0.0f, vec4<u32>(u32(0)), _S1260, _S1260);
    var _S1270 : Selection = Selection_x24init_0(_S1269, 0.0f, _S1260, u32(0));
    var initial_0 : Selection = _S1270;
    var _S1271 : u32 = stream(_S1268, u32(193));
    initial_0.random_state = _S1271;
    var i_10 : u32 = u32(0);
    loop
    {
        var _S1272 : u32 = (uniforms_uint.samples);
        if(i_10 < _S1272)
        {
        }
        else
        {
            break;
        }
        var r_11 : Reservoir = _S1269;
        var _S1273 : u32 = stream(_S1268, i_10);
        r_11.seed = _S1273;
        var _S1274 : u32 = (uniforms_uint.samples);
        var _S1275 : Shift = walk_0(dom_9, r_11, false, 1.0f / f32(_S1274), &(initial_0));
        var i_11 : u32 = i_10 + u32(1);
        i_10 = i_11;
    }
    var _S1276 : Reservoir = finalize(initial_0, 1.0f);
    storeReservoir(reservoir_initial_out, (_S1259), (_S1276), (dom_9.hit));
    return;
}

fn normal_distribution( state_3 : u32) -> Random
{
    var _S1277 : Random = pcg(state_3);
    var _S1278 : Random = pcg(_S1277.state);
    var _S1279 : f32 = 6.28318548202514648f * _S1277.value;
    var _S1280 : f32 = sqrt(-2.0f * clamp(log(_S1278.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1278.state, _S1280 * cos(_S1279));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_4 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1281 : RandomSphere;
    _S1281.state = state_4;
    _S1281.value = value_1;
    return _S1281;
}

fn random_sphere( state_5 : u32) -> RandomSphere
{
    var _S1282 : Random = normal_distribution(state_5);
    var _S1283 : Random = normal_distribution(_S1282.state);
    var _S1284 : Random = normal_distribution(_S1283.state);
    var _S1285 : vec3<f32> = (normalize((vec3<f32>(_S1282.value, _S1283.value, _S1284.value))));
    return RandomSphere_x24init_0(_S1284.state, _S1285);
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_10 : vec3<f32>) -> mat3x3<f32>
{
    var _S1286 : vec3<f32> = p1_0 - p0_0;
    var _S1287 : vec3<f32> = p2_0 - p0_0;
    var _S1288 : vec2<f32> = uv1_0 - uv0_0;
    var _S1289 : vec2<f32> = uv2_0 - uv0_0;
    var _S1290 : f32 = _S1288.x;
    var _S1291 : f32 = _S1289.y;
    var _S1292 : f32 = _S1288.y;
    var _S1293 : f32 = _S1289.x;
    var _S1294 : f32 = _S1290 * _S1291 - _S1292 * _S1293;
    var _S1295 : f32 = 1.0f / _S1294;
    var _S1296 : vec3<f32> = vec3<f32>(_S1295);
    var t_21 : vec3<f32> = (_S1286 * vec3<f32>(_S1291) - _S1287 * vec3<f32>(_S1292)) * _S1296;
    var _S1297 : vec3<f32> = (_S1287 * vec3<f32>(_S1290) - _S1286 * vec3<f32>(_S1293)) * _S1296;
    var _S1298 : vec3<f32> = t_21 - n_10 * vec3<f32>(dot(n_10, t_21));
    var _S1299 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_10);
    var _S1300 : bool = (dot(_S1298, _S1298)) > 0.0f;
    var _S1301 : vec3<f32> = select(_S1299, _S1298, _S1300);
    var _S1302 : vec3<f32> = (normalize((_S1301)));
    var _S1303 : bool = (dot(cross(n_10, _S1302), _S1297)) > 0.0f;
    var t_22 : vec3<f32>;
    if(_S1303)
    {
        var _S1304 : vec3<f32> = ((-(_S1302)));
        t_22 = _S1304;
    }
    else
    {
        t_22 = _S1302;
    }
    var _S1305 : vec3<f32> = cross(n_10, t_22);
    return mat3x3<f32>(t_22, _S1305, n_10);
}

fn tangentToWorldNormalMap( v_5 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_5)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_4 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1306 : vec3<f32> = t1_0 - t0_0;
    var _S1307 : vec3<f32> = t2_2 - t0_0;
    var _S1308 : vec3<f32> = t2_2 - t1_0;
    var _S1309 : f32 = min(length(_S1306), min(length(_S1307), length(_S1308)));
    var _S1310 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1311 : vec3<f32> = (normalize((n0_0)));
    var _S1312 : f32 = dot(geometry_n_4, _S1311);
    var _S1313 : vec3<f32> = (normalize((n1_0)));
    var _S1314 : f32 = dot(geometry_n_4, _S1313);
    var _S1315 : vec3<f32> = (normalize((n2_0)));
    var _S1316 : vec3<f32> = acos(min(abs(vec3<f32>(_S1312, _S1314, dot(geometry_n_4, _S1315))), vec3<f32>(1.0f)));
    var _S1317 : vec3<f32> = clamp(tan(_S1316), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1310 * _S1317, uvw_0), 0.0f, _S1309 * 0.125f);
}

fn straightThrough( material_20 : Material) -> vec3<f32>
{
    return vec3<f32>((material_20.transmission * (1.0f - material_20.metallic))) * sqrt(material_20.albedo);
}

fn occluderTransmittance( toward_1 : vec3<f32>,  n_11 : vec3<f32>,  material_21 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var _S1318 : vec3<f32>;
    if((material_21.ior) == 1.0f)
    {
        var _S1319 : vec3<f32> = straightThrough(material_21);
        _S1318 = _S1319;
    }
    else
    {
        _S1318 = vec3<f32>(0.0f);
    }
    return _S1318 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn walk_hook( dom_10 : Domain,  r_12 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_9 : ptr<function, Selection>) -> Shift
{
    var _S1320 : Shift = walk_0(dom_10, r_12, replay_2, scale_3, &((*sel_9)));
    return _S1320;
}

fn restir_initial_hook( global_invocation_id_9 : vec3<u32>)
{
    restir_initial_0(global_invocation_id_9);
    return;
}

fn restir_temporal_hook( global_invocation_id_10 : vec3<u32>)
{
    restir_temporal_0(global_invocation_id_10);
    return;
}

fn restir_temporal_count_hook( global_invocation_id_11 : vec3<u32>,  local_invocation_index_10 : u32)
{
    restir_temporal_count_0(global_invocation_id_11, local_invocation_index_10);
    return;
}

fn restir_temporal_prepass_hook( global_invocation_id_12 : vec3<u32>,  local_invocation_index_11 : u32)
{
    restir_temporal_prepass_0(global_invocation_id_12, local_invocation_index_11);
    return;
}

fn restir_temporal_shift_hook( workgroup_id_3 : vec3<u32>,  local_invocation_index_12 : u32)
{
    restir_temporal_shift_0(workgroup_id_3, local_invocation_index_12);
    return;
}

fn restir_count_hook( global_invocation_id_13 : vec3<u32>,  local_invocation_index_13 : u32)
{
    restir_count_0(global_invocation_id_13, local_invocation_index_13);
    return;
}

fn restir_prepass_hook( global_invocation_id_14 : vec3<u32>,  local_invocation_index_14 : u32)
{
    restir_prepass_0(global_invocation_id_14, local_invocation_index_14);
    return;
}

fn restir_shift_hook( workgroup_id_4 : vec3<u32>,  local_invocation_index_15 : u32)
{
    restir_shift_0(workgroup_id_4, local_invocation_index_15);
    return;
}

fn restir_spatial_hook( global_invocation_id_15 : vec3<u32>)
{
    restir_spatial_0(global_invocation_id_15);
    return;
}

fn restir_duplicates_hook( global_invocation_id_16 : vec3<u32>,  local_invocation_id_1 : vec3<u32>,  local_invocation_index_16 : u32)
{
    restir_duplicates_0(global_invocation_id_16, local_invocation_id_1, local_invocation_index_16);
    return;
}

