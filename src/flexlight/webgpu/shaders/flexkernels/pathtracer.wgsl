fn rgb_to_greyscale( rgb_0 : vec3<f32>) -> f32
{
    return dot(rgb_0, vec3<f32>(0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

fn hash( x_0 : u32) -> u32
{
    var _S1 : u32 = x_0 * u32(747796405) + u32(2891336453);
    var _S2 : u32 = ((((_S1 >> ((((_S1 >> (u32(28)))) + u32(4))))) ^ (_S1))) * u32(277803737);
    return (((_S2 >> (u32(22)))) ^ (_S2));
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S3 : Random;
    _S3.state = state_0;
    _S3.value = value_0;
    return _S3;
}

fn pcg( state_1 : u32) -> Random
{
    var _S4 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S5 : u32 = hash(state_1);
    return Random_x24init_0(_S4, f32(_S5) / 4.294967296e+09f);
}

fn normal_distribution( state_2 : u32) -> Random
{
    var _S6 : Random = pcg(state_2);
    var _S7 : Random = pcg(_S6.state);
    var _S8 : f32 = 6.28318548202514648f * _S6.value;
    var _S9 : f32 = sqrt(-2.0f * clamp(log(_S7.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S7.state, _S9 * cos(_S8));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_3 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S10 : RandomSphere;
    _S10.state = state_3;
    _S10.value = value_1;
    return _S10;
}

fn random_sphere( state_4 : u32) -> RandomSphere
{
    var _S11 : Random = normal_distribution(state_4);
    var _S12 : Random = normal_distribution(_S11.state);
    var _S13 : Random = normal_distribution(_S12.state);
    var _S14 : vec3<f32> = (normalize((vec3<f32>(_S11.value, _S12.value, _S13.value))));
    return RandomSphere_x24init_0(_S13.state, _S14);
}

fn trowbridgeReitz( alpha_0 : f32,  n_dot_h_0 : f32) -> f32
{
    var _S15 : f32 = alpha_0 * alpha_0;
    var _S16 : f32 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S15 * n_dot_h_0 * n_dot_h_0;
    return _S15 / max(3.14159274101257324f * _S16 * _S16, 1.17549435082228751e-38f);
}

fn smithG1( alpha_1 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S17 : f32 = alpha_1 * alpha_1;
    var _S18 : f32 = 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S17 + (1.0f - _S17) * n_dot_x_0 * n_dot_x_0));
    var _S19 : bool = alpha_1 > 0.0f;
    var _S20 : f32 = select(1.0f, _S18, _S19);
    return _S20;
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S21 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S22 : f32 = eta_i_0 / eta_o_0 * _S21;
    var _S23 : bool = _S22 < 1.0f;
    var kr_0 : f32;
    if(_S23)
    {
        var _S24 : f32 = sqrt(max(0.0f, 1.0f - _S22 * _S22));
        var _S25 : bool = eta_i_0 == eta_o_0;
        var _S26 : f32 = select(_S24, cos_theta_0, _S25);
        var _S27 : f32 = eta_o_0 * cos_theta_0;
        var _S28 : f32 = eta_i_0 * _S26;
        var _S29 : f32 = (_S27 - _S28) / (_S27 + _S28);
        var _S30 : f32 = eta_i_0 * cos_theta_0;
        var _S31 : f32 = eta_o_0 * _S26;
        var _S32 : f32 = (_S30 - _S31) / (_S30 + _S31);
        var _S33 : f32 = (_S29 * _S29 + _S32 * _S32) / 2.0f;
        kr_0 = _S33;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_2 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S34 : vec3<f32> = (normalize((vec3<f32>(alpha_2 * Ve_0.x, alpha_2 * Ve_0.y, Ve_0.z))));
    var _S35 : f32 = _S34.x;
    var _S36 : f32 = _S34.y;
    var _S37 : f32 = _S35 * _S35 + _S36 * _S36;
    const _S38 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S39 : vec3<f32> = vec3<f32>(- _S36, _S35, 0.0f);
    var _S40 : f32 = (inverseSqrt((_S37)));
    var _S41 : vec3<f32> = _S39 * vec3<f32>(_S40);
    var _S42 : bool = _S37 > 0.0f;
    var _S43 : vec3<f32> = select(_S38, _S41, _S42);
    var _S44 : vec3<f32> = cross(_S34, _S43);
    var _S45 : f32 = sqrt(U1_0);
    var _S46 : f32 = 6.28318548202514648f * U2_0;
    var _S47 : f32 = _S45 * cos(_S46);
    var t2_0 : f32 = _S45 * sin(_S46);
    var _S48 : f32 = 0.5f * (1.0f + _S34.z);
    var t2_1 : f32 = (1.0f - _S48) * sqrt(max(0.0f, 1.0f - _S47 * _S47)) + _S48 * t2_0;
    var _S49 : vec3<f32> = vec3<f32>(_S47) * _S43 + vec3<f32>(t2_1) * _S44;
    var _S50 : f32 = ((_S47));
    var _S51 : f32 = ((_S47));
    var _S52 : vec3<f32> = _S49 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S50 * _S51 - t2_1 * t2_1))) * _S34;
    var _S53 : vec3<f32> = (normalize((vec3<f32>(alpha_2 * _S52.x, alpha_2 * _S52.y, max(0.0f, _S52.z)))));
    return _S53;
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S54 : f32 = sqrt(random_1_0);
    var _S55 : f32 = 6.28318548202514648f * random_2_0;
    var _S56 : f32 = _S54 * cos(_S55);
    var _S57 : f32 = _S54 * sin(_S55);
    var _S58 : f32 = sqrt(max(0.0f, 1.0f - _S56 * _S56 - _S57 * _S57));
    return vec3<f32>(_S56, _S58, _S57);
}

fn tangentToWorld( v_0 : vec3<f32>,  n_0 : vec3<f32>) -> vec3<f32>
{
    const a_0 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S59 : bool = (abs(dot(n_0, a_0))) > 0.9999847412109375f;
    var a_1 : vec3<f32>;
    if(_S59)
    {
        const _S60 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_1 = _S60;
    }
    else
    {
        a_1 = a_0;
    }
    var _S61 : vec3<f32> = (normalize((cross(n_0, a_1))));
    var _S62 : vec3<f32> = cross(n_0, _S61);
    return vec3<f32>(v_0.x) * _S61 + vec3<f32>(v_0.y) * n_0 + vec3<f32>(v_0.z) * _S62;
}

fn worldToTangent( v_1 : vec3<f32>,  n_1 : vec3<f32>) -> vec3<f32>
{
    const a_2 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S63 : bool = (abs(dot(n_1, a_2))) > 0.9999847412109375f;
    var a_3 : vec3<f32>;
    if(_S63)
    {
        const _S64 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_3 = _S64;
    }
    else
    {
        a_3 = a_2;
    }
    var _S65 : vec3<f32> = (normalize((cross(n_1, a_3))));
    var _S66 : vec3<f32> = cross(n_1, _S65);
    return vec3<f32>(dot(v_1, _S65), dot(v_1, n_1), dot(v_1, _S66));
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_2 : vec3<f32>) -> mat3x3<f32>
{
    var _S67 : vec3<f32> = p1_0 - p0_0;
    var _S68 : vec3<f32> = p2_0 - p0_0;
    var _S69 : vec2<f32> = uv1_0 - uv0_0;
    var _S70 : vec2<f32> = uv2_0 - uv0_0;
    var _S71 : f32 = _S69.x;
    var _S72 : f32 = _S70.y;
    var _S73 : f32 = _S69.y;
    var _S74 : f32 = _S70.x;
    var _S75 : f32 = _S71 * _S72 - _S73 * _S74;
    var _S76 : f32 = 1.0f / _S75;
    var _S77 : vec3<f32> = vec3<f32>(_S76);
    var t_0 : vec3<f32> = (_S67 * vec3<f32>(_S72) - _S68 * vec3<f32>(_S73)) * _S77;
    var _S78 : vec3<f32> = (_S68 * vec3<f32>(_S71) - _S67 * vec3<f32>(_S74)) * _S77;
    var _S79 : vec3<f32> = t_0 - n_2 * vec3<f32>(dot(n_2, t_0));
    var _S80 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_2);
    var _S81 : bool = (dot(_S79, _S79)) > 0.0f;
    var _S82 : vec3<f32> = select(_S80, _S79, _S81);
    var _S83 : vec3<f32> = (normalize((_S82)));
    var _S84 : bool = (dot(cross(n_2, _S83), _S78)) > 0.0f;
    var t_1 : vec3<f32>;
    if(_S84)
    {
        var _S85 : vec3<f32> = ((-(_S83)));
        t_1 = _S85;
    }
    else
    {
        t_1 = _S83;
    }
    var _S86 : vec3<f32> = cross(n_2, t_1);
    return mat3x3<f32>(t_1, _S86, n_2);
}

fn tangentToWorldNormalMap( v_2 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_2)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_0 : vec3<f32>,  uvw_0 : vec3<f32>,  position_0 : vec3<f32>) -> f32
{
    var _S87 : vec3<f32> = t1_0 - t0_0;
    var _S88 : vec3<f32> = t2_2 - t0_0;
    var _S89 : vec3<f32> = t2_2 - t1_0;
    var _S90 : f32 = min(length(_S87), min(length(_S88), length(_S89)));
    var _S91 : vec3<f32> = vec3<f32>(distance(position_0, t0_0), distance(position_0, t1_0), distance(position_0, t2_2));
    var _S92 : vec3<f32> = (normalize((n0_0)));
    var _S93 : f32 = dot(geometry_n_0, _S92);
    var _S94 : vec3<f32> = (normalize((n1_0)));
    var _S95 : f32 = dot(geometry_n_0, _S94);
    var _S96 : vec3<f32> = (normalize((n2_0)));
    var _S97 : vec3<f32> = acos(min(abs(vec3<f32>(_S93, _S95, dot(geometry_n_0, _S96))), vec3<f32>(1.0f)));
    var _S98 : vec3<f32> = clamp(tan(_S97), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S91 * _S98, uvw_0), 0.0f, _S90 * 0.125f);
}

fn sampleHalfVector( v_3 : vec3<f32>,  n_i_0 : vec3<f32>,  alpha_3 : f32,  random_state_0 : ptr<function, u32>) -> vec3<f32>
{
    var _S99 : Random = pcg((*random_state_0));
    var _S100 : Random = pcg(_S99.state);
    (*random_state_0) = _S100.state;
    var _S101 : vec3<f32> = worldToTangent(v_3, n_i_0);
    var _S102 : vec3<f32> = sampleGGXVNDF(_S101.xzy, alpha_3, _S99.value, _S100.value);
    var _S103 : vec3<f32> = _S102.xzy;
    var _S104 : vec3<f32> = tangentToWorld(_S103, n_i_0);
    return _S104;
}

fn sampledHalf( in_dir_0 : vec3<f32>,  n_3 : vec3<f32>,  material_0 : Material,  random_state_1 : u32) -> vec3<f32>
{
    var state_5 : u32 = random_state_1;
    var _S105 : vec3<f32> = ((-(in_dir_0)));
    var _S106 : f32 = (sign((dot(n_3, _S105))));
    var _S107 : f32 = material_0.roughness;
    var _S108 : vec3<f32> = sampleHalfVector(_S105, n_3 * vec3<f32>(_S106), _S107 * _S107, &(state_5));
    return _S108;
}

fn refractedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>,  n_4 : vec3<f32>,  eta_i_1 : f32,  eta_o_1 : f32) -> vec3<f32>
{
    var _S109 : vec3<f32> = ((-(in_dir_1)));
    var _S110 : vec3<f32> = ((-(vec3<f32>(eta_i_1) * _S109 + vec3<f32>(eta_o_1) * out_dir_0)));
    var _S111 : vec3<f32> = (normalize((_S110)));
    var _S112 : f32 = (sign((dot(n_4, _S109))));
    var _S113 : f32 = (sign((dot(_S110, n_4 * vec3<f32>(_S112)))));
    return _S111 * vec3<f32>(_S113);
}

fn reflectedHalf( in_dir_2 : vec3<f32>,  out_dir_1 : vec3<f32>) -> vec3<f32>
{
    var _S114 : vec3<f32> = ((-(in_dir_2)));
    var _S115 : vec3<f32> = (normalize((_S114 + out_dir_1)));
    return _S115;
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
};

fn BSDFLobes_x24init_0( v_dot_h_0 : f32,  n_dot_h_1 : f32,  refracted_0 : vec3<f32>,  F_0 : vec3<f32>,  F_greyscale_0 : f32,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  translucent_share_0 : f32) -> BSDFLobes
{
    var _S116 : BSDFLobes;
    _S116.v_dot_h = v_dot_h_0;
    _S116.n_dot_h = n_dot_h_1;
    _S116.refracted = refracted_0;
    _S116.F = F_0;
    _S116.F_greyscale = F_greyscale_0;
    _S116.reflect_weight = reflect_weight_0;
    _S116.diffuse_weight = diffuse_weight_0;
    _S116.refract_weight = refract_weight_0;
    _S116.p_diffuse = p_diffuse_0;
    _S116.p_reflect = p_reflect_0;
    _S116.p_refract = p_refract_0;
    _S116.translucent_share = translucent_share_0;
    return _S116;
}

fn bsdfLobes( in_dir_3 : vec3<f32>,  v_4 : vec3<f32>,  n_i_1 : vec3<f32>,  ggx_n_0 : vec3<f32>,  material_1 : Material,  eta_i_2 : f32,  eta_o_2 : f32) -> BSDFLobes
{
    var _S117 : f32 = dot(ggx_n_0, v_4);
    var _S118 : f32 = dot(n_i_1, ggx_n_0);
    var _S119 : f32 = eta_i_2 / eta_o_2;
    var _S120 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S119))));
    var _S121 : f32 = min(sqrt(material_1.specular_level) * abs(eta_i_2 - eta_o_2) / (eta_i_2 + eta_o_2), 0.9999847412109375f);
    var _S122 : f32 = _S121 * _S121;
    var _S123 : f32 = (1.0f + _S121) / (1.0f - _S121);
    var _S124 : f32 = abs(_S117);
    var _S125 : bool = eta_i_2 > eta_o_2;
    var _S126 : f32 = select(1.0f, _S123, _S125);
    var _S127 : f32 = select(_S123, 1.0f, _S125);
    var _S128 : f32 = fresnel(_S124, _S126, _S127);
    var _S129 : bool = (eta_i_2 * eta_i_2 * (1.0f - _S117 * _S117)) >= (eta_o_2 * eta_o_2);
    var _S130 : vec3<f32> = material_1.specular_tint * vec3<f32>(_S122);
    var _S131 : vec3<f32> = vec3<f32>(1.0f);
    var _S132 : vec3<f32> = _S130 + (_S131 - _S130) * vec3<f32>((_S128 - _S122)) / vec3<f32>((1.0f - _S122));
    var _S133 : vec3<f32> = vec3<f32>(1.0f);
    var _S134 : vec3<f32> = select(_S132, _S133, _S129);
    var F_1 : vec3<f32> = (mix((_S134), (material_1.albedo), (material_1.metallic)));
    var _S135 : f32 = rgb_to_greyscale(F_1);
    var _S136 : vec3<f32> = reflect(in_dir_3, ggx_n_0);
    var _S137 : f32 = material_1.roughness;
    var _S138 : f32 = smithG1(_S137 * _S137, max(dot(n_i_1, _S136), 0.0f));
    var _S139 : f32 = 1.0f - material_1.metallic;
    var _S140 : vec3<f32> = vec3<f32>(((1.0f - material_1.transmission) * _S139)) * (_S131 - _S134 * vec3<f32>(_S138));
    var _S141 : vec3<f32> = vec3<f32>((material_1.transmission * _S139)) * (_S131 - _S134);
    var _S142 : f32 = max(_S135, 0.0f);
    var _S143 : f32 = rgb_to_greyscale(_S140);
    var _S144 : f32 = max(_S143, 0.0f);
    var _S145 : f32 = rgb_to_greyscale(_S141);
    var _S146 : f32 = (sign((length(_S120))));
    var _S147 : f32 = max(_S145 * _S146, 0.0f);
    var _S148 : f32 = _S142 + _S144 + _S147;
    var _S149 : f32 = 1.0f / max(_S148, 0.0000152587890625f);
    var _S150 : f32 = _S144 * _S149;
    var _S151 : f32 = _S142 * _S149;
    var _S152 : f32 = _S147 * _S149;
    return BSDFLobes_x24init_0(_S117, _S118, _S120, F_1, _S135, 1.0f, _S140, _S141, _S150, _S151, _S152, 0.0f);
}

fn translucentShare( material_2 : Material) -> f32
{
    var _S153 : f32 = rgb_to_greyscale(material_2.translucent);
    var _S154 : f32 = rgb_to_greyscale(material_2.albedo);
    var _S155 : f32 = _S153 / (_S154 + _S153);
    var _S156 : bool = _S153 > 0.0f;
    var _S157 : f32 = select(0.0f, _S155, _S156);
    return _S157;
}

fn diffusePDF( n_i_dot_l_0 : f32,  l_dot_h_0 : f32,  n_i_dot_v_0 : f32,  alpha_4 : f32,  lobes_0 : BSDFLobes,  eta_i_3 : f32,  eta_o_3 : f32) -> f32
{
    var _S158 : f32 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S159 : f32 = lobes_0.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S160 : f32 = 1.0f - lobes_0.translucent_share;
    var _S161 : bool = n_i_dot_l_0 < 0.0f;
    var _S162 : f32 = select(_S160, lobes_0.translucent_share, _S161);
    var _S163 : f32 = _S159 * _S162;
    var _S164 : bool = (lobes_0.translucent_share) > 0.0f;
    var _S165 : f32 = select(_S158, _S163, _S164);
    var _S166 : bool = n_i_dot_v_0 > 0.0f;
    var _S167 : f32 = select(0.0f, _S165, _S166);
    return _S167;
}

fn diffuseBSDF( l_0 : vec3<f32>,  n_i_2 : vec3<f32>,  alpha_5 : f32,  material_3 : Material,  lobes_1 : BSDFLobes) -> vec3<f32>
{
    var _S168 : bool = (dot(n_i_2, l_0)) < 0.0f;
    var _S169 : vec3<f32> = select(material_3.albedo, material_3.translucent, _S168);
    var _S170 : f32 = 1.0f - lobes_1.translucent_share;
    var _S171 : f32 = select(_S170, lobes_1.translucent_share, _S168);
    var _S172 : vec3<f32> = _S169 / vec3<f32>(_S171);
    var _S173 : bool = (lobes_1.translucent_share) > 0.0f;
    var _S174 : vec3<f32> = select(material_3.albedo, _S172, _S173);
    return lobes_1.diffuse_weight * _S174 / vec3<f32>(lobes_1.p_diffuse);
}

fn vndfPDF( n_i_dot_v_1 : f32,  alpha_6 : f32,  lobes_2 : BSDFLobes) -> f32
{
    var _S175 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S176 : f32 = _S175 * lobes_2.v_dot_h;
    var _S177 : f32 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    var _S178 : f32 = _S176 * _S177 / n_i_dot_v_1;
    var _S179 : bool = alpha_6 > 0.0f;
    var _S180 : bool;
    if(_S179)
    {
        _S180 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S180 = false;
    }
    if(_S180)
    {
        _S180 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S180 = false;
    }
    if(_S180)
    {
        _S180 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S180 = false;
    }
    var _S181 : f32 = select(0.0f, _S178, _S180);
    return _S181;
}

fn refractPDF( n_i_dot_l_1 : f32,  l_dot_h_1 : f32,  n_i_dot_v_2 : f32,  alpha_7 : f32,  lobes_3 : BSDFLobes,  eta_i_4 : f32,  eta_o_4 : f32) -> f32
{
    var _S182 : f32 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    var _S183 : f32 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    var _S184 : f32 = lobes_3.p_refract * _S182 * eta_o_4 * eta_o_4 * abs(l_dot_h_1) / (_S183 * _S183);
    var _S185 : bool = eta_i_4 != eta_o_4;
    var _S186 : bool;
    if(_S185)
    {
        _S186 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S186 = false;
    }
    var _S187 : f32 = select(0.0f, _S184, _S186);
    return _S187;
}

fn refractBSDF( l_1 : vec3<f32>,  n_i_3 : vec3<f32>,  alpha_8 : f32,  material_4 : Material,  lobes_4 : BSDFLobes) -> vec3<f32>
{
    var _S188 : f32 = - dot(n_i_3, l_1);
    var _S189 : f32 = smithG1(alpha_8, max(_S188, 0.0f));
    return lobes_4.refract_weight * vec3<f32>(_S189) * sqrt(material_4.albedo) / vec3<f32>(lobes_4.p_refract);
}

fn reflectPDF( n_i_dot_l_2 : f32,  l_dot_h_2 : f32,  n_i_dot_v_3 : f32,  alpha_9 : f32,  lobes_5 : BSDFLobes,  eta_i_5 : f32,  eta_o_5 : f32) -> f32
{
    var _S190 : f32 = vndfPDF(n_i_dot_v_3, alpha_9, lobes_5);
    var _S191 : f32 = lobes_5.p_reflect * _S190 / (4.0f * lobes_5.v_dot_h);
    var _S192 : bool = _S190 > 0.0f;
    var _S193 : f32 = select(0.0f, _S191, _S192);
    return _S193;
}

fn reflectBSDF( l_2 : vec3<f32>,  n_i_4 : vec3<f32>,  alpha_10 : f32,  material_5 : Material,  lobes_6 : BSDFLobes) -> vec3<f32>
{
    var _S194 : f32 = dot(n_i_4, l_2);
    var _S195 : f32 = smithG1(alpha_10, max(_S194, 0.0f));
    return vec3<f32>((lobes_6.reflect_weight * _S195)) * lobes_6.F / vec3<f32>(lobes_6.p_reflect);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_5 : vec3<f32>,  material_6 : Material,  eta_i_6 : f32,  eta_o_6 : f32,  refracted_1 : bool,  random_state_2 : u32,  throughputs_0 : ptr<function, array<vec3<f32>, i32(3)>>,  pdfs_0 : ptr<function, array<f32, i32(3)>>) -> vec3<f32>
{
    var ggx_n_1 : vec3<f32>;
    var _S196 : vec3<f32> = ((-(in_dir_4)));
    var _S197 : f32 = dot(n_5, _S196);
    var _S198 : f32 = (sign((_S197)));
    var _S199 : vec3<f32> = n_5 * vec3<f32>(_S198);
    var _S200 : f32 = dot(_S199, out_dir_2);
    var _S201 : f32 = material_6.roughness;
    var _S202 : f32 = _S201 * _S201;
    var _S203 : f32 = rgb_to_greyscale(material_6.translucent);
    var _S204 : bool = _S203 > 0.0f;
    var _S205 : bool = (dot(n_5, out_dir_2) * _S197) < 0.0f;
    var i_0 : u32 = u32(0);
    loop
    {
        if(i_0 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S206 : vec3<f32> = vec3<f32>(0.0f);
        (*throughputs_0)[i_0] = _S206;
        (*pdfs_0)[i_0] = 0.0f;
        var i_1 : u32 = i_0 + u32(1);
        i_0 = i_1;
    }
    var _S207 : vec3<f32> = vec3<f32>(0.0f);
    var _S208 : BSDFLobes = BSDFLobes_x24init_0(0.0f, 0.0f, _S207, _S207, 0.0f, 0.0f, _S207, _S207, 0.0f, 0.0f, 0.0f, 0.0f);
    var lobe_terms_0 : BSDFLobes = _S208;
    var half_of_0 : u32 = u32(4294967295);
    var ggx_n_2 : vec3<f32> = _S207;
    i_0 = u32(0);
    loop
    {
        if(i_0 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S209 : bool = i_0 == u32(0);
        var _S210 : bool;
        if(_S209)
        {
            _S210 = _S204;
        }
        else
        {
            _S210 = false;
        }
        var _S211 : bool;
        if(_S210)
        {
            _S211 = _S205;
        }
        else
        {
            _S211 = i_0 == u32(1);
        }
        var _S212 : bool = _S211 != refracted_1;
        if(_S212)
        {
            ggx_n_1 = ggx_n_2;
            var i_2 : u32 = i_0 + u32(1);
            ggx_n_2 = ggx_n_1;
            i_0 = i_2;
            continue;
        }
        var _S213 : bool = i_0 != half_of_0;
        var half_of_1 : u32;
        if(_S213)
        {
            if(_S209)
            {
                var _S214 : vec3<f32> = sampledHalf(in_dir_4, n_5, material_6, random_state_2);
                ggx_n_1 = _S214;
            }
            else
            {
                var _S215 : bool = i_0 == u32(1);
                if(_S215)
                {
                    var _S216 : vec3<f32> = refractedHalf(in_dir_4, out_dir_2, n_5, eta_i_6, eta_o_6);
                    ggx_n_1 = _S216;
                }
                else
                {
                    var _S217 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S217;
                }
            }
            var _S218 : vec3<f32> = ((-(in_dir_4)));
            var _S219 : BSDFLobes = bsdfLobes(in_dir_4, _S218, _S199, ggx_n_1, material_6, eta_i_6, eta_o_6);
            lobe_terms_0 = _S219;
            var _S220 : f32 = translucentShare(material_6);
            lobe_terms_0.translucent_share = _S220;
            half_of_1 = i_0;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(i_0)
        {
        case u32(0):
            {
                var _S221 : f32 = diffusePDF(_S200, 0.0f, abs(_S197), _S202, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[i32(0)] = _S221;
                var _S222 : vec3<f32> = diffuseBSDF(out_dir_2, _S199, _S202, material_6, lobe_terms_0);
                (*throughputs_0)[i32(0)] = _S222;
            }
        case u32(1):
            {
                var _S223 : f32 = refractPDF(_S200, dot(out_dir_2, ggx_n_1), abs(_S197), _S202, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[i32(1)] = _S223;
                var _S224 : vec3<f32> = refractBSDF(out_dir_2, _S199, _S202, material_6, lobe_terms_0);
                (*throughputs_0)[i32(1)] = _S224;
            }
        default :
            {
                var _S225 : f32 = reflectPDF(_S200, 0.0f, abs(_S197), _S202, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[i32(2)] = _S225;
                var _S226 : vec3<f32> = reflectBSDF(out_dir_2, _S199, _S202, material_6, lobe_terms_0);
                (*throughputs_0)[i32(2)] = _S226;
            }
        }
        half_of_0 = half_of_1;
        var i_2 : u32 = i_0 + u32(1);
        ggx_n_2 = ggx_n_1;
        i_0 = i_2;
    }
    i_0 = u32(0);
    ggx_n_1 = _S207;
    loop
    {
        if(i_0 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S227 : bool = ((*pdfs_0)[i_0]) > 0.0f;
        if(_S227)
        {
            var f_0 : vec3<f32> = ggx_n_1 + (*throughputs_0)[i_0] * vec3<f32>((*pdfs_0)[i_0]);
            ggx_n_1 = f_0;
        }
        var i_3 : u32 = i_0 + u32(1);
        i_0 = i_3;
    }
    return ggx_n_1;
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

fn SampleBSDF_x24init_0( unit_direction_0 : vec3<f32>,  throughput_0 : vec3<f32>,  random_state_3 : u32,  refracted_2 : bool,  lobe_0 : u32,  pdf_0 : f32) -> SampleBSDF
{
    var _S228 : SampleBSDF;
    _S228.unit_direction = unit_direction_0;
    _S228.throughput = throughput_0;
    _S228.random_state = random_state_3;
    _S228.refracted = refracted_2;
    _S228.lobe = lobe_0;
    _S228.pdf = pdf_0;
    return _S228;
}

fn diffuseSample( u_0 : f32,  n_i_5 : vec3<f32>,  n_i_dot_v_4 : f32,  alpha_11 : f32,  material_7 : Material,  lobes_7 : BSDFLobes,  eta_i_7 : f32,  eta_o_7 : f32,  random_state_4 : u32) -> SampleBSDF
{
    var _S229 : vec3<f32> = vec3<f32>(1.0f);
    var _S230 : SampleBSDF = SampleBSDF_x24init_0(_S229, _S229, u32(0), false, u32(0), 0.0f);
    var sample_0 : SampleBSDF = _S230;
    var _S231 : Random = pcg(random_state_4);
    var _S232 : Random = pcg(_S231.state);
    sample_0.random_state = _S232.state;
    var _S233 : vec3<f32> = sampleCosWeightedHemisphere(_S231.value, _S232.value);
    var _S234 : bool = u_0 < (lobes_7.p_diffuse * lobes_7.translucent_share);
    var _S235 : f32 = _S233.y;
    var _S236 : f32 = - _S235;
    var _S237 : f32 = select(_S235, _S236, _S234);
    var _S238 : vec3<f32> = tangentToWorld(vec3<f32>(_S233.x, _S237, _S233.z), n_i_5);
    sample_0.unit_direction = _S238;
    sample_0.refracted = _S234;
    sample_0.lobe = u32(0);
    var _S239 : vec3<f32> = diffuseBSDF(sample_0.unit_direction, n_i_5, alpha_11, material_7, lobes_7);
    sample_0.throughput = _S239;
    var _S240 : f32 = diffusePDF(_S237, 0.0f, n_i_dot_v_4, alpha_11, lobes_7, eta_i_7, eta_o_7);
    sample_0.pdf = _S240;
    return sample_0;
}

fn refractSample( ggx_n_3 : vec3<f32>,  n_i_6 : vec3<f32>,  n_i_dot_v_5 : f32,  alpha_12 : f32,  material_8 : Material,  lobes_8 : BSDFLobes,  eta_i_8 : f32,  eta_o_8 : f32,  random_state_5 : u32) -> SampleBSDF
{
    var _S241 : vec3<f32> = vec3<f32>(1.0f);
    var _S242 : SampleBSDF = SampleBSDF_x24init_0(_S241, _S241, u32(0), false, u32(0), 0.0f);
    var sample_1 : SampleBSDF = _S242;
    sample_1.unit_direction = lobes_8.refracted;
    sample_1.random_state = random_state_5;
    sample_1.refracted = true;
    sample_1.lobe = u32(1);
    var _S243 : vec3<f32> = refractBSDF(sample_1.unit_direction, n_i_6, alpha_12, material_8, lobes_8);
    sample_1.throughput = _S243;
    var _S244 : f32 = refractPDF(0.0f, dot(sample_1.unit_direction, ggx_n_3), n_i_dot_v_5, alpha_12, lobes_8, eta_i_8, eta_o_8);
    sample_1.pdf = _S244;
    return sample_1;
}

fn reflectSample( in_dir_5 : vec3<f32>,  ggx_n_4 : vec3<f32>,  n_i_7 : vec3<f32>,  n_i_dot_v_6 : f32,  alpha_13 : f32,  material_9 : Material,  lobes_9 : BSDFLobes,  eta_i_9 : f32,  eta_o_9 : f32,  random_state_6 : u32) -> SampleBSDF
{
    var _S245 : vec3<f32> = vec3<f32>(1.0f);
    var _S246 : SampleBSDF = SampleBSDF_x24init_0(_S245, _S245, u32(0), false, u32(0), 0.0f);
    var sample_2 : SampleBSDF = _S246;
    var _S247 : vec3<f32> = (normalize((reflect(in_dir_5, ggx_n_4))));
    sample_2.unit_direction = _S247;
    sample_2.random_state = random_state_6;
    sample_2.lobe = u32(2);
    var _S248 : vec3<f32> = reflectBSDF(sample_2.unit_direction, n_i_7, alpha_13, material_9, lobes_9);
    sample_2.throughput = _S248;
    var _S249 : f32 = reflectPDF(0.0f, 0.0f, n_i_dot_v_6, alpha_13, lobes_9, eta_i_9, eta_o_9);
    sample_2.pdf = _S249;
    return sample_2;
}

fn sampleBSDF( in_dir_6 : vec3<f32>,  n_6 : vec3<f32>,  material_10 : Material,  eta_i_10 : f32,  eta_o_10 : f32,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var random_state_7 : u32 = random_init_0;
    var _S250 : vec3<f32> = ((-(in_dir_6)));
    var _S251 : f32 = dot(n_6, _S250);
    var _S252 : f32 = (sign((_S251)));
    var n_i_8 : vec3<f32> = n_6 * vec3<f32>(_S252);
    var _S253 : f32 = abs(_S251);
    var _S254 : f32 = material_10.roughness;
    var _S255 : f32 = _S254 * _S254;
    var _S256 : vec3<f32> = sampleHalfVector(_S250, n_i_8, _S255, &(random_state_7));
    var _S257 : BSDFLobes = bsdfLobes(in_dir_6, _S250, n_i_8, _S256, material_10, eta_i_10, eta_o_10);
    var lobes_10 : BSDFLobes = _S257;
    var _S258 : f32 = translucentShare(material_10);
    lobes_10.translucent_share = _S258;
    var _S259 : Random = pcg(random_state_7);
    random_state_7 = _S259.state;
    var _S260 : bool = (_S259.value) < (lobes_10.p_diffuse);
    if(_S260)
    {
        var _S261 : SampleBSDF = diffuseSample(_S259.value, n_i_8, _S253, _S255, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
        return _S261;
    }
    var _S262 : bool = (_S259.value) < (lobes_10.p_diffuse + lobes_10.p_refract);
    if(_S262)
    {
        var _S263 : SampleBSDF = refractSample(_S256, n_i_8, _S253, _S255, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
        return _S263;
    }
    var _S264 : SampleBSDF = reflectSample(in_dir_6, _S256, n_i_8, _S253, _S255, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
    return _S264;
}

fn pointLightRadiance( color_0 : vec3<f32>,  intensity_0 : f32,  radius_0 : f32) -> vec3<f32>
{
    return color_0 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_0 * radius_0));
}

fn beerLambert( distance_0 : f32,  absorption_0 : vec3<f32>) -> vec3<f32>
{
    var _S265 : vec3<f32> = max(absorption_0, vec3<f32>(0.0000152587890625f));
    return exp(vec3<f32>(distance_0) * log(_S265));
}

fn neeDecision( material_11 : Material,  n_dot_v_0 : f32,  eta_i_11 : f32,  eta_o_11 : f32) -> bool
{
    var _S266 : f32 = fresnel(abs(n_dot_v_0), eta_i_11, eta_o_11);
    var _S267 : vec3<f32> = (mix((vec3<f32>(_S266)), (material_11.albedo), (material_11.metallic)));
    var _S268 : f32 = rgb_to_greyscale(_S267);
    var _S269 : f32 = max((1.0f - _S268) * (1.0f - material_11.metallic) * (1.0f - material_11.transmission), 0.0f);
    var _S270 : bool = _S269 > 0.03999999910593033f;
    var _S271 : bool;
    if(_S270)
    {
        _S271 = true;
    }
    else
    {
        _S271 = (material_11.roughness) > 0.10000000149011612f;
    }
    return _S271;
}

fn straightThrough( material_12 : Material) -> vec3<f32>
{
    return vec3<f32>((material_12.transmission * (1.0f - material_12.metallic))) * sqrt(material_12.albedo);
}

fn shadowLift( light_n_0 : vec3<f32>,  light_offset_0 : f32,  start_0 : vec3<f32>,  end_0 : vec3<f32>) -> vec3<f32>
{
    var _S272 : f32 = (sign((dot(light_n_0, start_0 - end_0))));
    return light_n_0 * vec3<f32>((_S272 * light_offset_0));
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn occluderTransmittance( toward_0 : vec3<f32>,  n_7 : vec3<f32>,  material_13 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var _S273 : vec3<f32>;
    if((material_13.ior) == 1.0f)
    {
        var _S274 : vec3<f32> = straightThrough(material_13);
        _S273 = _S274;
    }
    else
    {
        _S273 = vec3<f32>(0.0f);
    }
    return _S273 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn stream( seed_0 : u32,  index_0 : u32) -> u32
{
    var _S275 : u32 = hash(index_0);
    var _S276 : u32 = hash((seed_0 ^ (_S275)));
    return _S276;
}

fn safeDivide( a_4 : vec3<f32>,  b_0 : vec3<f32>) -> vec3<f32>
{
    var _S277 : vec3<f32> = a_4 / b_0;
    var _S278 : vec3<f32> = vec3<f32>(0.0f);
    var _S279 : vec3<bool> = b_0 == _S278;
    var _S280 : vec3<f32> = select(_S277, _S278, _S279);
    return _S280;
}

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

fn offer( sel_0 : ptr<function, Selection>,  candidate_0 : Reservoir,  weight_0 : vec3<f32>)
{
    var _S281 : f32 = rgb_to_greyscale(weight_0);
    var _S282 : bool = _S281 > 0.0f;
    var _S283 : bool;
    if(_S282)
    {
        _S283 = _S281 < 3.00000000549775576e+38f;
    }
    else
    {
        _S283 = false;
    }
    var _S284 : bool = !_S283;
    if(_S284)
    {
        return;
    }
    var _S285 : f32 = (*sel_0).w_sum + _S281;
    (*sel_0).w_sum = _S285;
    var _S286 : vec3<f32> = (*sel_0).color + weight_0;
    (*sel_0).color = _S286;
    var _S287 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S287.state;
    var _S288 : bool = (_S287.value * (*sel_0).w_sum) <= _S281;
    if(_S288)
    {
        (*sel_0).r = candidate_0;
    }
    return;
}

struct Shift
{
     f : vec3<f32>,
     jac : f32,
};

fn offerShifted( sel_1 : ptr<function, Selection>,  r_0 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_1 : Reservoir = r_0;
    var _S289 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_1.f = _S289;
    var _S290 : f32 = r_0.jac * shifted_0.jac;
    candidate_1.jac = _S290;
    offer(&((*sel_1)), candidate_1, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_0.w));
    return;
}

fn finalize( sel_2 : Selection,  c_0 : f32) -> Reservoir
{
    var r_1 : Reservoir = sel_2.r;
    var _S291 : f32 = rgb_to_greyscale(r_1.f);
    var _S292 : f32 = sel_2.w_sum / _S291;
    var _S293 : bool = _S291 > 0.0f;
    var _S294 : f32 = select(0.0f, _S292, _S293);
    r_1.w = _S294;
    r_1.c = c_0;
    return r_1;
}

fn withEnd( r_2 : Reservoir,  end_type_0 : u32,  end_1 : u32,  f_1 : vec3<f32>) -> Reservoir
{
    var candidate_2 : Reservoir = r_2;
    var _S295 : u32 = (insertBits((r_2.path), (end_1), (u32(0)), (u32(5))));
    var _S296 : u32 = (insertBits((_S295), (end_type_0), (u32(12)), (u32(3))));
    candidate_2.path = _S296;
    candidate_2.f = f_1;
    return candidate_2;
}

fn facingSign( transmission_0 : f32,  face_0 : vec3<f32>,  direction_0 : vec3<f32>) -> f32
{
    var _S297 : bool = transmission_0 > 0.0f;
    var _S298 : bool;
    if(_S297)
    {
        _S298 = true;
    }
    else
    {
        _S298 = (dot(face_0, direction_0)) < 0.0f;
    }
    var _S299 : f32;
    if(_S298)
    {
        _S299 = 1.0f;
    }
    else
    {
        _S299 = -1.0f;
    }
    return _S299;
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_0 : f32) -> f32
{
    var _S300 : vec3<f32> = throughput_1 / vec3<f32>(density_0);
    return clamp(max(_S300.x, max(_S300.y, _S300.z)), 0.0f, 1.0f);
}

fn cosSubClamped( sin_a_0 : f32,  cos_a_0 : f32,  sin_b_0 : f32,  cos_b_0 : f32) -> f32
{
    var _S301 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S302 : bool = cos_a_0 > cos_b_0;
    var _S303 : f32 = select(_S301, 1.0f, _S302);
    return _S303;
}

fn sine( c_1 : f32) -> f32
{
    return sqrt(max(1.0f - c_1 * c_1, 0.0f));
}

struct LightBounds
{
     low : vec3<f32>,
     high : vec3<f32>,
     w : vec3<f32>,
     phi : f32,
     cos_theta_o : f32,
};

fn importance( node_0 : LightBounds,  p_0 : vec3<f32>,  normal_0 : vec3<f32>) -> f32
{
    var _S304 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S305 : vec3<f32> = node_0.high - node_0.low;
    var _S306 : vec3<f32> = p_0 - _S304;
    var _S307 : vec3<f32> = (normalize((_S306)));
    var _S308 : f32 = dot(_S306, _S306);
    var _S309 : f32 = dot(_S305, _S305) / 4.0f;
    var _S310 : f32 = abs(dot(node_0.w, _S307));
    var _S311 : f32 = sine(node_0.cos_theta_o);
    var _S312 : f32 = sqrt(max(1.0f - _S309 / _S308, 0.0f));
    var _S313 : bool = _S308 < _S309;
    var _S314 : f32 = select(_S312, -1.0f, _S313);
    var _S315 : f32 = sine(_S314);
    var _S316 : f32 = sine(_S310);
    var _S317 : f32 = cosSubClamped(_S316, _S310, _S311, node_0.cos_theta_o);
    var _S318 : f32 = sine(_S310);
    var _S319 : f32 = _S318 * node_0.cos_theta_o - _S310 * _S311;
    var _S320 : bool = _S310 > (node_0.cos_theta_o);
    var _S321 : f32 = select(_S319, 0.0f, _S320);
    var _S322 : f32 = cosSubClamped(_S321, _S317, _S315, _S314);
    var _S323 : bool = _S322 <= 0.0f;
    if(_S323)
    {
        return 0.0f;
    }
    var _S324 : f32 = - dot(_S307, normal_0);
    var _S325 : f32 = node_0.phi * _S322 / max(_S308, length(_S305) / 2.0f);
    var _S326 : f32 = sine(_S324);
    var _S327 : f32 = cosSubClamped(_S326, _S324, _S315, _S314);
    var _S328 : bool = (dot(normal_0, normal_0)) == 0.0f;
    var _S329 : f32 = select(_S327, 1.0f, _S328);
    return max(_S325 * _S329, 0.0f);
}

fn solidAngle( probability_0 : f32,  normal_1 : vec3<f32>,  toward_1 : vec3<f32>) -> f32
{
    return 2.0f * probability_0 * pow(length(toward_1), 3.0f) / abs(dot(normal_1, toward_1));
}

fn pickChild( first_0 : LightBounds,  second_0 : LightBounds,  p_1 : vec3<f32>,  normal_2 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_1 : ptr<function, f32>) -> u32
{
    var _S330 : f32 = importance(first_0, p_1, normal_2);
    var _S331 : f32 = importance(second_0, p_1, normal_2);
    var _S332 : vec2<f32> = vec2<f32>(_S330, _S331);
    var _S333 : bool = _S330 == 0.0f;
    var _S334 : bool;
    if(_S333)
    {
        _S334 = _S331 == 0.0f;
    }
    else
    {
        _S334 = false;
    }
    if(_S334)
    {
        return u32(2);
    }
    var _S335 : f32 = _S330 + _S331;
    var _S336 : bool = _S331 > 0.0f;
    if(_S336)
    {
        _S334 = ((*pick_0) * _S335) >= _S330;
    }
    else
    {
        _S334 = false;
    }
    var _S337 : u32 = select(u32(0), u32(1), _S334);
    var _S338 : f32 = min(((*pick_0) * _S335 - f32(_S337) * _S330) / _S332[_S337], 0.99999994039535522f);
    (*pick_0) = _S338;
    var _S339 : f32 = (*probability_1) * (_S332[_S337] / _S335);
    (*probability_1) = _S339;
    return _S337;
}

fn childShare( first_1 : LightBounds,  second_1 : LightBounds,  p_2 : vec3<f32>,  normal_3 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S340 : f32 = importance(first_1, p_2, normal_3);
    var _S341 : f32 = importance(second_1, p_2, normal_3);
    var _S342 : vec2<f32> = vec2<f32>(_S340, _S341);
    var _S343 : f32 = _S342[child_0] / (_S340 + _S341);
    var _S344 : bool = (_S342[child_0]) > 0.0f;
    var _S345 : f32 = select(0.0f, _S343, _S344);
    return _S345;
}

fn powerHeuristic( a_5 : f32,  b_1 : f32) -> f32
{
    var _S346 : f32 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    var _S347 : bool = b_1 > 0.0f;
    var _S348 : f32 = select(1.0f, _S346, _S347);
    return _S348;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_1 : f32,  p_3 : vec3<f32>) -> f32
{
    var _S349 : vec3<f32> = center_0 - p_3;
    var _S350 : f32 = radius_1 * radius_1 / dot(_S349, _S349);
    var _S351 : bool = _S350 >= 1.0f;
    if(_S351)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S350)) / (6.28318548202514648f * _S350);
}

fn sampleSphere( center_1 : vec3<f32>,  radius_2 : f32,  p_4 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S352 : vec3<f32> = center_1 - p_4;
    var _S353 : f32 = radius_2 * radius_2 / dot(_S352, _S352);
    var _S354 : f32 = u1_0 * _S353 / (1.0f + sqrt(max(1.0f - _S353, 0.0f)));
    var _S355 : f32 = 2.0f * u1_0;
    var _S356 : bool = _S353 >= 1.0f;
    var _S357 : f32 = select(_S354, _S355, _S356);
    var _S358 : f32 = sqrt(max(_S357 * (2.0f - _S357), 0.0f));
    var _S359 : f32 = 6.28318548202514648f * u2_0;
    var _S360 : vec3<f32> = vec3<f32>(_S358 * cos(_S359), 1.0f - _S357, _S358 * sin(_S359));
    var _S361 : vec3<f32> = (normalize((_S352)));
    var _S362 : vec3<f32> = tangentToWorld(_S360, _S361);
    return _S362;
}

