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
     glow : vec3<f32>,
     sums : bool,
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

fn Selection_x24init_0( r_0 : Reservoir,  w_sum_0 : f32,  color_0 : vec3<f32>,  random_state_0 : u32,  glow_0 : vec3<f32>,  sums_0 : bool) -> Selection
{
    var _S2 : Selection;
    _S2.r = r_0;
    _S2.w_sum = w_sum_0;
    _S2.color = color_0;
    _S2.random_state = random_state_0;
    _S2.glow = glow_0;
    _S2.sums = sums_0;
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

fn Material_x24init_0( albedo_0 : vec3<f32>,  emissive_0 : vec3<f32>,  roughness_0 : f32,  metallic_0 : f32,  transmission_0 : f32,  ior_0 : f32,  absorption_0 : vec3<f32>,  specular_tint_0 : vec3<f32>,  specular_level_0 : f32,  translucent_0 : vec3<f32>,  sheen_0 : vec3<f32>,  sheen_roughness_0 : f32,  anisotropy_0 : f32,  anisotropic_rotation_0 : f32,  tangent_0 : vec3<f32>,  velvet_0 : f32,  dispersion_0 : f32,  coat_0 : f32,  coat_roughness_0 : f32,  coat_ior_0 : f32,  coat_tint_0 : vec3<f32>,  coat_normal_0 : vec3<f32>) -> Material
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
    _S8.dispersion = dispersion_0;
    _S8.coat = coat_0;
    _S8.coat_roughness = coat_roughness_0;
    _S8.coat_ior = coat_ior_0;
    _S8.coat_tint = coat_tint_0;
    _S8.coat_normal = coat_normal_0;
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

fn noiseOffset( k_0 : u32,  size_0 : u32) -> vec2<u32>
{
    var _S10 : vec2<u32> = vec2<u32>(u32(16));
    return ((((vec2<u32>(k_0 * u32(3242174889), k_0 * u32(2447445414)) >> (_S10))) * vec2<u32>(size_0)) >> (_S10));
}

fn noiseAddress( origin_2 : u32,  bounce_0 : u32) -> u32
{
    var _S11 : vec2<u32> = vec2<u32>((origin_2 & (u32(2047))), (((origin_2 >> (u32(11)))) & (u32(2047))));
    var _S12 : u32 = u32(64) + bounce_0 * u32(17);
    var _S13 : u32 = (fkBlueNoiseSize());
    var _S14 : vec2<u32> = noiseOffset(_S12, _S13);
    var _S15 : vec2<u32> = ((_S11 + _S14) & (vec2<u32>(u32(2047))));
    return ((((_S15.x) | ((((_S15.y) << (u32(11))))))) | (((((origin_2 >> (u32(22)))) << (u32(22))))));
}

fn facingSign( transmission_1 : f32,  face_0 : vec3<f32>,  direction_0 : vec3<f32>) -> f32
{
    var _S16 : bool = transmission_1 > 0.0f;
    var _S17 : bool;
    if(_S16)
    {
        _S17 = true;
    }
    else
    {
        _S17 = (dot(face_0, direction_0)) < 0.0f;
    }
    var _S18 : f32 = select(-1.0f, 1.0f, _S17);
    return _S18;
}

fn facingRay_0( surface_0 : Surface,  dir_1 : vec3<f32>) -> Surface
{
    var _S19 : f32 = facingSign(surface_0.material.transmission, surface_0.geometry_n, dir_1);
    var _S20 : vec3<f32> = vec3<f32>(_S19);
    return Surface_x24init_0(surface_0.smooth_n * _S20, surface_0.geometry_n * _S20, surface_0.geometry_offset, surface_0.material, surface_0.skip, surface_0.random_state);
}

var<private> SPECTRAL_PRIMARIES_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f );
fn upsample( rgb_0 : vec3<f32>,  wavelength_0 : f32) -> f32
{
    var _S21 : f32 = clamp((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S22 : u32 = min(u32(_S21), u32(79));
    var _S23 : u32 = u32(3) * _S22;
    var _S24 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S23], SPECTRAL_PRIMARIES_0[_S23 + u32(1)], SPECTRAL_PRIMARIES_0[_S23 + u32(2)]);
    var _S25 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S23 + u32(3)], SPECTRAL_PRIMARIES_0[_S23 + u32(4)], SPECTRAL_PRIMARIES_0[_S23 + u32(5)]);
    return dot(rgb_0, _S24 + (_S25 - _S24) * vec3<f32>((_S21 - f32(_S22))));
}

fn beerLambert( distance_1 : f32,  absorption_1 : vec3<f32>) -> vec3<f32>
{
    var _S26 : vec3<f32> = max(absorption_1, vec3<f32>(0.0000152587890625f));
    return exp(vec3<f32>(distance_1) * log(_S26));
}

fn dispersive( material_1 : Material) -> bool
{
    var _S27 : bool = (material_1.dispersion) > 0.0f;
    var _S28 : bool;
    if(_S27)
    {
        _S28 = (material_1.ior) != 1.0f;
    }
    else
    {
        _S28 = false;
    }
    return _S28;
}

fn hash( x_0 : u32) -> u32
{
    var _S29 : u32 = x_0 * u32(747796405) + u32(2891336453);
    var _S30 : u32 = ((((_S29 >> ((((_S29 >> (u32(28)))) + u32(4))))) ^ (_S29))) * u32(277803737);
    return (((_S30 >> (u32(22)))) ^ (_S30));
}

fn stream( seed_1 : u32,  index_0 : u32) -> u32
{
    var _S31 : u32 = hash(index_0);
    var _S32 : u32 = hash((seed_1 ^ (_S31)));
    return _S32;
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S33 : Random;
    _S33.state = state_0;
    _S33.value = value_0;
    return _S33;
}

fn pcg( state_1 : u32) -> Random
{
    var _S34 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S35 : u32 = hash(state_1);
    return Random_x24init_0(_S34, f32(_S35) / 4.294967296e+09f);
}

var<private> WAVELENGTH_CDF_0 : array<f32, i32(81)> = array<f32, i32(81)>( 0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996238946914673f, 0.99997591972351074f, 0.9999845027923584f, 0.99998998641967773f, 0.99999326467514038f, 0.99999552965164185f, 0.99999749660491943f, 0.99999898672103882f, 1.0f );
fn sampleWavelength( u_0 : f32) -> vec2<f32>
{
    var low_0 : u32 = u32(0);
    var high_0 : u32 = u32(79);
    loop
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        var _S36 : u32 = (low_0 + high_0 + u32(1)) / u32(2);
        var _S37 : bool = (WAVELENGTH_CDF_0[_S36]) <= u_0;
        if(_S37)
        {
            low_0 = _S36;
        }
        else
        {
            var _S38 : u32 = _S36 - u32(1);
            high_0 = _S38;
        }
    }
    var _S39 : u32 = low_0;
    var _S40 : f32 = WAVELENGTH_CDF_0[low_0 + u32(1)] - WAVELENGTH_CDF_0[low_0];
    return vec2<f32>(0.37999999523162842f + 0.00499999988824129f * (f32(low_0) + (u_0 - WAVELENGTH_CDF_0[_S39]) / _S40), _S40 / 0.00499999988824129f);
}

var<private> WAVELENGTH_WEIGHTS_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f );
fn wavelengthWeights( wavelength_1 : f32) -> vec3<f32>
{
    var _S41 : f32 = clamp((wavelength_1 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S42 : u32 = min(u32(_S41), u32(79));
    var _S43 : u32 = u32(3) * _S42;
    var _S44 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S43], WAVELENGTH_WEIGHTS_0[_S43 + u32(1)], WAVELENGTH_WEIGHTS_0[_S43 + u32(2)]);
    var _S45 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S43 + u32(3)], WAVELENGTH_WEIGHTS_0[_S43 + u32(4)], WAVELENGTH_WEIGHTS_0[_S43 + u32(5)]);
    return _S44 + (_S45 - _S44) * vec3<f32>((_S41 - f32(_S42)));
}

fn atWavelength( material_2 : Material,  wavelength_2 : f32) -> Material
{
    var at_0 : Material = material_2;
    var _S46 : f32 = upsample(material_2.albedo, wavelength_2);
    var _S47 : vec3<f32> = vec3<f32>(_S46);
    at_0.albedo = _S47;
    var _S48 : f32 = upsample(material_2.emissive, wavelength_2);
    var _S49 : vec3<f32> = vec3<f32>(_S48);
    at_0.emissive = _S49;
    var _S50 : f32 = upsample(material_2.absorption, wavelength_2);
    var _S51 : vec3<f32> = vec3<f32>(_S50);
    at_0.absorption = _S51;
    var _S52 : f32 = upsample(material_2.specular_tint, wavelength_2);
    var _S53 : vec3<f32> = vec3<f32>(_S52);
    at_0.specular_tint = _S53;
    var _S54 : f32 = upsample(material_2.translucent, wavelength_2);
    var _S55 : vec3<f32> = vec3<f32>(_S54);
    at_0.translucent = _S55;
    var _S56 : f32 = upsample(material_2.sheen, wavelength_2);
    var _S57 : vec3<f32> = vec3<f32>(_S56);
    at_0.sheen = _S57;
    var _S58 : f32 = upsample(material_2.coat_tint, wavelength_2);
    var _S59 : vec3<f32> = vec3<f32>(_S58);
    at_0.coat_tint = _S59;
    return at_0;
}

fn pathMaterial( material_3 : Material,  wavelength_3 : f32) -> Material
{
    var _S60 : Material;
    if(wavelength_3 > 0.0f)
    {
        var _S61 : Material = atWavelength(material_3, wavelength_3);
        _S60 = _S61;
    }
    else
    {
        _S60 = material_3;
    }
    return _S60;
}

fn dispersedIor( ior_1 : f32,  dispersion_1 : f32,  wavelength_4 : f32) -> f32
{
    var _S62 : f32 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    var _S63 : f32 = _S62 * (1.0f / (wavelength_4 * wavelength_4) - 2.89662933349609375f);
    var _S64 : bool = dispersion_1 > 0.0f;
    var _S65 : f32 = select(0.0f, _S63, _S64);
    return ior_1 + _S65;
}

fn vertexEta( material_4 : Material,  n_dot_v_0 : f32) -> vec2<f32>
{
    var _S66 : bool = n_dot_v_0 < 0.0f;
    var _S67 : f32 = select(1.0f, material_4.ior, _S66);
    var _S68 : f32 = select(material_4.ior, 1.0f, _S66);
    return vec2<f32>(_S67, _S68);
}

fn wavelengthEta( material_5 : Material,  n_dot_v_1 : f32,  wavelength_5 : f32) -> vec2<f32>
{
    var refractive_0 : Material = material_5;
    var _S69 : f32 = dispersedIor(material_5.ior, material_5.dispersion, wavelength_5);
    var _S70 : bool = wavelength_5 > 0.0f;
    var _S71 : f32 = select(material_5.ior, _S69, _S70);
    refractive_0.ior = _S71;
    var _S72 : vec2<f32> = vertexEta(refractive_0, n_dot_v_1);
    return _S72;
}

struct Facets
{
     h : vec3<f32>,
     coat_h : vec3<f32>,
};

struct AnisotropicFrame
{
     tangent : vec3<f32>,
     alphas : vec2<f32>,
};

fn AnisotropicFrame_x24init_0( tangent_1 : vec3<f32>,  alphas_0 : vec2<f32>) -> AnisotropicFrame
{
    var _S73 : AnisotropicFrame;
    _S73.tangent = tangent_1;
    _S73.alphas = alphas_0;
    return _S73;
}

fn tangentToWorld( v_0 : vec3<f32>,  n_0 : vec3<f32>) -> vec3<f32>
{
    const a_0 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S74 : bool = (abs(dot(n_0, a_0))) > 0.9999847412109375f;
    var a_1 : vec3<f32>;
    if(_S74)
    {
        const _S75 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_1 = _S75;
    }
    else
    {
        a_1 = a_0;
    }
    var _S76 : vec3<f32> = (normalize((cross(n_0, a_1))));
    var _S77 : vec3<f32> = cross(n_0, _S76);
    return vec3<f32>(v_0.x) * _S76 + vec3<f32>(v_0.y) * n_0 + vec3<f32>(v_0.z) * _S77;
}

fn anisotropicFrame( material_6 : Material,  n_i_0 : vec3<f32>) -> AnisotropicFrame
{
    var _S78 : f32 = material_6.roughness;
    var _S79 : f32 = _S78 * _S78;
    var _S80 : bool = (material_6.anisotropy) == 0.0f;
    var _S81 : bool;
    if(_S80)
    {
        _S81 = true;
    }
    else
    {
        _S81 = !(_S79 > 0.0f);
    }
    if(_S81)
    {
        return AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f));
    }
    var _S82 : vec3<f32> = material_6.tangent - n_i_0 * vec3<f32>(dot(n_i_0, material_6.tangent));
    var _S83 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_i_0);
    var _S84 : bool = (dot(_S82, _S82)) > 0.0f;
    var _S85 : vec3<f32> = select(_S83, _S82, _S84);
    var _S86 : vec3<f32> = (normalize((_S85)));
    var _S87 : f32 = 6.28318548202514648f * material_6.anisotropic_rotation;
    var _S88 : f32 = sqrt(1.0f - 0.89999997615814209f * abs(material_6.anisotropy));
    var _S89 : f32 = 1.0f / _S88;
    var _S90 : bool = (material_6.anisotropy) < 0.0f;
    var _S91 : f32 = select(_S88, _S89, _S90);
    return AnisotropicFrame_x24init_0(_S86 * vec3<f32>(cos(_S87)) + cross(n_i_0, _S86) * vec3<f32>(sin(_S87)), vec2<f32>(_S79 / _S91, _S79 * _S91));
}

fn noiseTexel_0( address_0 : u32,  variable_0 : u32) -> u32
{
    var _S92 : u32 = (address_0 >> (u32(22)));
    var _S93 : u32 = _S92 / u32(32);
    var _S94 : u32 = (fkBlueNoiseSize());
    var _S95 : vec2<u32> = vec2<u32>((address_0 & (u32(2047))), (((address_0 >> (u32(11)))) & (u32(2047))));
    var _S96 : vec2<u32> = noiseOffset((variable_0 & (u32(2147483647))), _S94);
    var _S97 : vec2<u32> = _S95 + _S96;
    var _S98 : vec2<u32> = noiseOffset(u32(4096) + _S93, _S94);
    var _S99 : vec2<u32> = ((_S97 + _S98) & (vec2<u32>((_S94 - u32(1)))));
    var _S100 : u32 = (fkBlueNoise((_S99.x), (_S99.y), ((_S92 + (((_S93 * u32(2654435769)) >> (u32(27))))) % u32(32))));
    return _S100;
}

fn noiseRotation_0( address_1 : u32,  variable_1 : u32) -> u32
{
    var _S101 : u32 = stream(((address_1 >> (u32(22)))) / u32(32), (variable_1 & (u32(2147483647))));
    return _S101;
}

fn noiseValue_0( rotated_0 : u32) -> f32
{
    return (f32((rotated_0 & (u32(65535)))) + 0.5f) / 6.5536e+04f;
}

fn drawPair( address_2 : u32,  variable_2 : u32) -> vec2<f32>
{
    var _S102 : u32 = noiseTexel_0(address_2, variable_2);
    var _S103 : bool = _S102 == u32(4294967295);
    if(_S103)
    {
        var _S104 : u32 = stream(address_2, variable_2);
        var _S105 : Random = pcg(_S104);
        var _S106 : Random = pcg(_S105.state);
        return vec2<f32>(_S105.value, _S106.value);
    }
    var _S107 : u32 = noiseRotation_0(address_2, variable_2);
    var _S108 : f32 = noiseValue_0(_S102 + _S107);
    var _S109 : f32 = noiseValue_0(((_S102 >> (u32(16)))) + ((_S107 >> (u32(16)))));
    return vec2<f32>(_S108, _S109);
}

fn anisotropicLocal( w_1 : vec3<f32>,  t_0 : vec3<f32>,  n_1 : vec3<f32>) -> vec3<f32>
{
    return vec3<f32>(dot(w_1, t_0), dot(w_1, cross(n_1, t_0)), dot(w_1, n_1));
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_0 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S110 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z))));
    var _S111 : f32 = _S110.x;
    var _S112 : f32 = _S110.y;
    var _S113 : f32 = _S111 * _S111 + _S112 * _S112;
    const _S114 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S115 : vec3<f32> = vec3<f32>(- _S112, _S111, 0.0f);
    var _S116 : f32 = (inverseSqrt((_S113)));
    var _S117 : vec3<f32> = _S115 * vec3<f32>(_S116);
    var _S118 : bool = _S113 > 0.0f;
    var _S119 : vec3<f32> = select(_S114, _S117, _S118);
    var _S120 : vec3<f32> = cross(_S110, _S119);
    var _S121 : f32 = sqrt(U1_0);
    var _S122 : f32 = 6.28318548202514648f * U2_0;
    var _S123 : f32 = _S121 * cos(_S122);
    var t2_0 : f32 = _S121 * sin(_S122);
    var _S124 : f32 = 0.5f * (1.0f + _S110.z);
    var t2_1 : f32 = (1.0f - _S124) * sqrt(max(0.0f, 1.0f - _S123 * _S123)) + _S124 * t2_0;
    var _S125 : vec3<f32> = vec3<f32>(_S123) * _S119 + vec3<f32>(t2_1) * _S120;
    var _S126 : f32 = ((_S123));
    var _S127 : f32 = ((_S123));
    var _S128 : vec3<f32> = _S125 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S126 * _S127 - t2_1 * t2_1))) * _S110;
    var _S129 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * _S128.x, alpha_0 * _S128.y, max(0.0f, _S128.z)))));
    return _S129;
}

fn worldToTangent( v_1 : vec3<f32>,  n_2 : vec3<f32>) -> vec3<f32>
{
    const a_2 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S130 : bool = (abs(dot(n_2, a_2))) > 0.9999847412109375f;
    var a_3 : vec3<f32>;
    if(_S130)
    {
        const _S131 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_3 = _S131;
    }
    else
    {
        a_3 = a_2;
    }
    var _S132 : vec3<f32> = (normalize((cross(n_2, a_3))));
    var _S133 : vec3<f32> = cross(n_2, _S132);
    return vec3<f32>(dot(v_1, _S132), dot(v_1, n_2), dot(v_1, _S133));
}

fn sampleHalfVector( v_2 : vec3<f32>,  n_i_1 : vec3<f32>,  alpha_1 : f32,  frame_0 : AnisotropicFrame,  random_state_2 : ptr<function, u32>,  first_0 : u32) -> vec3<f32>
{
    var _S134 : vec2<f32> = drawPair((*random_state_2), first_0);
    var _S135 : f32 = frame_0.alphas.x;
    var _S136 : bool = _S135 > 0.0f;
    if(_S136)
    {
        var _S137 : vec3<f32> = anisotropicLocal(v_2, frame_0.tangent, n_i_1);
        var _S138 : f32 = frame_0.alphas.y;
        var _S139 : vec3<f32> = (normalize((vec3<f32>(_S135 * _S137.x, _S138 * _S137.y, _S137.z))));
        var _S140 : vec3<f32> = sampleGGXVNDF(_S139, 1.0f, _S134.x, _S134.y);
        var _S141 : vec3<f32> = (normalize((vec3<f32>(_S135 * _S140.x, _S138 * _S140.y, _S140.z))));
        return vec3<f32>(_S141.x) * frame_0.tangent + vec3<f32>(_S141.y) * cross(n_i_1, frame_0.tangent) + vec3<f32>(_S141.z) * n_i_1;
    }
    var _S142 : vec3<f32> = worldToTangent(v_2, n_i_1);
    var _S143 : vec3<f32> = sampleGGXVNDF(_S142.xzy, alpha_1, _S134.x, _S134.y);
    var _S144 : vec3<f32> = _S143.xzy;
    var _S145 : vec3<f32> = tangentToWorld(_S144, n_i_1);
    return _S145;
}

struct CoatFrame
{
     normal : vec3<f32>,
     alpha : f32,
     ior : f32,
};

fn CoatFrame_x24init_0( normal_0 : vec3<f32>,  alpha_2 : f32,  ior_2 : f32) -> CoatFrame
{
    var _S146 : CoatFrame;
    _S146.normal = normal_0;
    _S146.alpha = alpha_2;
    _S146.ior = ior_2;
    return _S146;
}

fn coatFrame( material_7 : Material,  n_3 : vec3<f32>) -> CoatFrame
{
    var _S147 : CoatFrame = CoatFrame_x24init_0(vec3<f32>(0.0f), 0.0f, 0.0f);
    var _S148 : bool = (material_7.coat) > 0.0f;
    var frame_1 : CoatFrame;
    if(_S148)
    {
        var _S149 : vec3<f32> = material_7.coat_normal;
        var _S150 : bool = (dot(_S149, _S149)) > 0.0f;
        var _S151 : vec3<f32> = (normalize((material_7.coat_normal)));
        var _S152 : vec3<f32> = select(n_3, _S151, _S150);
        var _S153 : f32 = (sign((dot(_S152, n_3))));
        var _S154 : f32 = material_7.coat_roughness;
        var _S155 : CoatFrame = CoatFrame_x24init_0(_S152 * vec3<f32>(_S153), _S154 * _S154, max(material_7.coat_ior, 1.00999999046325684f));
        frame_1 = _S155;
    }
    else
    {
        frame_1 = _S147;
    }
    return frame_1;
}

fn coatHalf( v_3 : vec3<f32>,  coat_frame_0 : CoatFrame,  random_state_3 : u32) -> vec3<f32>
{
    var _S156 : bool = !((dot(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S156)
    {
        return vec3<f32>(0.0f);
    }
    var state_2 : u32 = random_state_3;
    var _S157 : vec3<f32> = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f)), &(state_2), u32(1));
    return _S157;
}

fn Facets_x24init_0( h_0 : vec3<f32>,  coat_h_0 : vec3<f32>) -> Facets
{
    var _S158 : Facets;
    _S158.h = h_0;
    _S158.coat_h = coat_h_0;
    return _S158;
}

fn drawFacets( in_dir_0 : vec3<f32>,  n_4 : vec3<f32>,  material_8 : Material,  random_state_4 : u32) -> Facets
{
    var _S159 : vec3<f32> = ((-(in_dir_0)));
    var _S160 : f32 = (sign((dot(n_4, _S159))));
    var _S161 : vec3<f32> = n_4 * vec3<f32>(_S160);
    var state_3 : u32 = random_state_4;
    var _S162 : f32 = material_8.roughness;
    var _S163 : f32 = _S162 * _S162;
    var _S164 : AnisotropicFrame = anisotropicFrame(material_8, _S161);
    var _S165 : vec3<f32> = sampleHalfVector(_S159, _S161, _S163, _S164, &(state_3), u32(0));
    var _S166 : CoatFrame = coatFrame(material_8, _S161);
    var _S167 : vec3<f32> = coatHalf(_S159, _S166, random_state_4);
    return Facets_x24init_0(_S165, _S167);
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S168 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S169 : f32 = eta_i_0 / eta_o_0 * _S168;
    var _S170 : bool = _S169 < 1.0f;
    var kr_0 : f32;
    if(_S170)
    {
        var _S171 : f32 = sqrt(max(0.0f, 1.0f - _S169 * _S169));
        var _S172 : bool = eta_i_0 == eta_o_0;
        var _S173 : f32 = select(_S171, cos_theta_0, _S172);
        var _S174 : f32 = eta_o_0 * cos_theta_0;
        var _S175 : f32 = eta_i_0 * _S173;
        var _S176 : f32 = (_S174 - _S175) / (_S174 + _S175);
        var _S177 : f32 = eta_i_0 * cos_theta_0;
        var _S178 : f32 = eta_o_0 * _S173;
        var _S179 : f32 = (_S177 - _S178) / (_S177 + _S178);
        var _S180 : f32 = (_S176 * _S176 + _S179 * _S179) / 2.0f;
        kr_0 = _S180;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

fn rgb_to_greyscale( rgb_1 : vec3<f32>) -> f32
{
    return dot(rgb_1, vec3<f32>(0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

fn neeDecision( material_9 : Material,  n_dot_v_2 : f32,  eta_i_1 : f32,  eta_o_1 : f32) -> bool
{
    var _S181 : f32 = fresnel(abs(n_dot_v_2), eta_i_1, eta_o_1);
    var _S182 : vec3<f32> = (mix((vec3<f32>(_S181)), (material_9.albedo), (material_9.metallic)));
    var _S183 : f32 = rgb_to_greyscale(_S182);
    var _S184 : f32 = max((1.0f - _S183) * (1.0f - material_9.metallic) * (1.0f - material_9.transmission), 0.0f);
    var _S185 : bool = _S184 > 0.03999999910593033f;
    var _S186 : bool;
    if(_S185)
    {
        _S186 = true;
    }
    else
    {
        _S186 = (material_9.roughness) > 0.20000000298023224f;
    }
    return _S186;
}

fn isTranslucent_0( material_10 : Material) -> bool
{
    var _S187 : f32 = rgb_to_greyscale(material_10.translucent);
    return _S187 > 0.0f;
}

fn emitted_0( emissive_1 : vec3<f32>,  dir_2 : vec3<f32>,  n_5 : vec3<f32>) -> vec3<f32>
{
    var _S188 : f32 = (sign((dot((vec3<f32>(0) - dir_2), n_5))));
    var _S189 : vec3<f32> = emissive_1 * vec3<f32>(max(_S188, 0.0f));
    var _S190 : bool = ((false));
    var _S191 : vec3<f32> = select(_S189, emissive_1, _S190);
    return _S191;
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
    var _S192 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S193 : bool = cos_a_0 > cos_b_0;
    var _S194 : f32 = select(_S192, 1.0f, _S193);
    return _S194;
}

fn importance( node_0 : LightBounds,  p_0 : vec3<f32>,  normal_1 : vec3<f32>) -> f32
{
    var _S195 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S196 : vec3<f32> = node_0.high - node_0.low;
    var _S197 : vec3<f32> = p_0 - _S195;
    var _S198 : vec3<f32> = (normalize((_S197)));
    var _S199 : f32 = dot(_S197, _S197);
    var _S200 : f32 = dot(_S196, _S196) / 4.0f;
    var _S201 : f32 = abs(dot(node_0.w, _S198));
    var _S202 : f32 = sine(node_0.cos_theta_o);
    var _S203 : f32 = sqrt(max(1.0f - _S200 / _S199, 0.0f));
    var _S204 : bool = _S199 < _S200;
    var _S205 : f32 = select(_S203, -1.0f, _S204);
    var _S206 : f32 = sine(_S205);
    var _S207 : f32 = sine(_S201);
    var _S208 : f32 = cosSubClamped(_S207, _S201, _S202, node_0.cos_theta_o);
    var _S209 : f32 = sine(_S201);
    var _S210 : f32 = _S209 * node_0.cos_theta_o - _S201 * _S202;
    var _S211 : bool = _S201 > (node_0.cos_theta_o);
    var _S212 : f32 = select(_S210, 0.0f, _S211);
    var _S213 : f32 = cosSubClamped(_S212, _S208, _S206, _S205);
    var _S214 : bool = _S213 <= 0.0f;
    if(_S214)
    {
        return 0.0f;
    }
    var _S215 : f32 = - dot(_S198, normal_1);
    var _S216 : f32 = node_0.phi * _S213 / max(_S199, length(_S196) / 2.0f);
    var _S217 : f32 = sine(_S215);
    var _S218 : f32 = cosSubClamped(_S217, _S215, _S206, _S205);
    var _S219 : bool = (dot(normal_1, normal_1)) == 0.0f;
    var _S220 : f32 = select(_S218, 1.0f, _S219);
    return max(_S216 * _S220, 0.0f);
}

fn childShare( first_1 : LightBounds,  second_0 : LightBounds,  p_1 : vec3<f32>,  normal_2 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S221 : f32 = importance(first_1, p_1, normal_2);
    var _S222 : f32 = importance(second_0, p_1, normal_2);
    var _S223 : vec2<f32> = vec2<f32>(_S221, _S222);
    var _S224 : f32 = _S223[child_0] / (_S221 + _S222);
    var _S225 : bool = (_S223[child_0]) > 0.0f;
    var _S226 : f32 = select(0.0f, _S224, _S225);
    return _S226;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_0 : f32,  p_2 : vec3<f32>) -> f32
{
    var _S227 : vec3<f32> = center_0 - p_2;
    var _S228 : f32 = radius_0 * radius_0 / dot(_S227, _S227);
    var _S229 : bool = _S228 >= 1.0f;
    if(_S229)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S228)) / (6.28318548202514648f * _S228);
}

fn solidAngle( probability_0 : f32,  normal_3 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    return 2.0f * probability_0 * pow(length(toward_0), 3.0f) / abs(dot(normal_3, toward_0));
}

fn lightPdf_0( origin_3 : vec3<f32>,  smooth_n_2 : vec3<f32>,  start_1 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S230 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S231 : vec2<u32> = _S230.xy;
    var n_6 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S231;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S232 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
        if((_S232.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S233 : u32 = (access_light_tree(3u + 4u * (n_6)).w);
        var _S234 : u32 = n_6 + u32(1);
        var _S235 : LightBounds = (lightBounds((_S234)));
        var _S236 : LightBounds = (lightBounds((_S233)));
        var _S237 : u32 = trail_0.x;
        var _S238 : u32 = (_S237 & (u32(1)));
        var _S239 : f32 = childShare(_S235, _S236, origin_3, smooth_n_2, _S238);
        var probability_2 : f32 = probability_1 * _S239;
        var _S240 : bool = _S238 == u32(1);
        var _S241 : u32 = select(_S234, _S233, _S240);
        var _S242 : u32 = trail_0.y;
        var _S243 : vec2<u32> = vec2<u32>((((_S237 >> (u32(1)))) | (((_S242 << (u32(31)))))), (_S242 >> (u32(1))));
        n_6 = _S241;
        trail_0 = _S243;
        probability_1 = probability_2;
    }
    var _S244 : bool = (((_S230).z == (n_6)));
    var _S245 : bool = !_S244;
    var _S246 : bool;
    if(_S245)
    {
        _S246 = true;
    }
    else
    {
        var _S247 : LightBounds = (lightBounds((n_6)));
        var _S248 : f32 = importance(_S247, origin_3, smooth_n_2);
        _S246 = !(_S248 > 0.0f);
    }
    if(_S246)
    {
        _S246 = true;
    }
    else
    {
        var _S249 : bool = (dot(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S249)
        {
            _S246 = !((dot(smooth_n_2, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S246 = false;
        }
    }
    if(_S246)
    {
        return 0.0f;
    }
    var _S250 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
    var _S251 : bool = (_S250.x) == u32(2);
    if(_S251)
    {
        var _S252 : Light = (lights[(_S250.y)]);
        var _S253 : f32 = sphereDensity(_S252.position, _S252.variance, start_1);
        return probability_1 * _S253;
    }
    var _S254 : u32 = _S250.y;
    var _S255 : u32 = ((instance_uint[(_S254) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
    var _S256 : mat3x3<f32> = (worldTriangle((_S254), (_S255 + _S250.z)));
    var _S257 : f32 = solidAngle(probability_1, cross(_S256[i32(1)] - _S256[i32(0)], _S256[i32(2)] - _S256[i32(0)]), light_point_0 - start_1);
    return _S257;
}

fn powerHeuristic( a_4 : f32,  b_0 : f32) -> f32
{
    var _S258 : f32 = 1.0f / (1.0f + b_0 / a_4 * (b_0 / a_4));
    var _S259 : bool = b_0 > 0.0f;
    var _S260 : f32 = select(1.0f, _S258, _S259);
    return _S260;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_0 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S261 : u32 = (lightSlot((hit_0)));
    var _S262 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S261, light_point_1);
    var _S263 : f32 = powerHeuristic(vertex_0.pdf, _S262);
    return _S263;
}

fn pathColor( f_2 : vec3<f32>,  weight_0 : vec3<f32>,  wavelength_6 : f32) -> vec3<f32>
{
    var _S264 : f32 = upsample(f_2, wavelength_6);
    var _S265 : vec3<f32> = weight_0 * vec3<f32>(_S264);
    var _S266 : bool = wavelength_6 > 0.0f;
    var _S267 : vec3<f32> = select(f_2, _S265, _S266);
    return _S267;
}

struct TreeSample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     density : f32,
     random_state : u32,
};

fn TreeSample_x24init_0( dir_3 : vec3<f32>,  radiance_1 : vec3<f32>,  density_0 : f32,  random_state_5 : u32) -> TreeSample
{
    var _S268 : TreeSample;
    _S268.dir = dir_3;
    _S268.radiance = radiance_1;
    _S268.density = density_0;
    _S268.random_state = random_state_5;
    return _S268;
}

fn draw( address_3 : u32,  variable_3 : u32) -> Random
{
    var _S269 : u32 = noiseTexel_0(address_3, variable_3);
    var _S270 : bool = ((variable_3 & (u32(2147483648)))) != u32(0);
    var _S271 : bool = _S269 == u32(4294967295);
    if(_S271)
    {
        var _S272 : u32 = stream(address_3, (variable_3 & (u32(2147483647))));
        var _S273 : Random = pcg(_S272);
        if(_S270)
        {
            var _S274 : Random = pcg(_S273.state);
            return Random_x24init_0(address_3, _S274.value);
        }
        return Random_x24init_0(address_3, _S273.value);
    }
    var _S275 : u32 = select(u32(0), u32(16), _S270);
    var _S276 : u32 = (_S269 >> (_S275));
    var _S277 : u32 = noiseRotation_0(address_3, variable_3);
    var _S278 : f32 = noiseValue_0(_S276 + ((_S277 >> (_S275))));
    return Random_x24init_0(address_3, _S278);
}

fn pickChild( first_2 : LightBounds,  second_1 : LightBounds,  p_3 : vec3<f32>,  normal_4 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S279 : f32 = importance(first_2, p_3, normal_4);
    var _S280 : f32 = importance(second_1, p_3, normal_4);
    var _S281 : vec2<f32> = vec2<f32>(_S279, _S280);
    var _S282 : bool = _S279 == 0.0f;
    var _S283 : bool;
    if(_S282)
    {
        _S283 = _S280 == 0.0f;
    }
    else
    {
        _S283 = false;
    }
    if(_S283)
    {
        return u32(2);
    }
    var _S284 : f32 = _S279 + _S280;
    var _S285 : bool = _S280 > 0.0f;
    if(_S285)
    {
        _S283 = ((*pick_0) * _S284) >= _S279;
    }
    else
    {
        _S283 = false;
    }
    var _S286 : u32 = select(u32(0), u32(1), _S283);
    var _S287 : f32 = min(((*pick_0) * _S284 - f32(_S286) * _S279) / _S281[_S286], 0.99999994039535522f);
    (*pick_0) = _S287;
    var _S288 : f32 = (*probability_3) * (_S281[_S286] / _S284);
    (*probability_3) = _S288;
    return _S286;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_4 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S289 : vec3<f32> = center_1 - p_4;
    var _S290 : f32 = radius_1 * radius_1 / dot(_S289, _S289);
    var _S291 : f32 = u1_0 * _S290 / (1.0f + sqrt(max(1.0f - _S290, 0.0f)));
    var _S292 : f32 = 2.0f * u1_0;
    var _S293 : bool = _S290 >= 1.0f;
    var _S294 : f32 = select(_S291, _S292, _S293);
    var _S295 : f32 = sqrt(max(_S294 * (2.0f - _S294), 0.0f));
    var _S296 : f32 = 6.28318548202514648f * u2_0;
    var _S297 : vec3<f32> = vec3<f32>(_S295 * cos(_S296), 1.0f - _S294, _S295 * sin(_S296));
    var _S298 : vec3<f32> = (normalize((_S289)));
    var _S299 : vec3<f32> = tangentToWorld(_S297, _S298);
    return _S299;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S300 : vec3<f32> = center_2 - ray_0.origin;
    var _S301 : f32 = dot(_S300, ray_0.unit_direction);
    var _S302 : f32 = dot(_S300, _S300) - _S301 * _S301;
    var _S303 : f32 = radius_3 * radius_3;
    var _S304 : bool = _S302 > _S303;
    if(_S304)
    {
        return 4.294967296e+09f;
    }
    var _S305 : f32 = sqrt(_S303 - _S302);
    var _S306 : f32 = _S301 - _S305;
    var _S307 : f32 = _S301 + _S305;
    var _S308 : bool = _S306 > 0.0000152587890625f;
    var _S309 : bool;
    if(_S308)
    {
        _S309 = _S306 < max_len_0;
    }
    else
    {
        _S309 = false;
    }
    if(_S309)
    {
        return _S306;
    }
    var _S310 : bool = _S307 > 0.0000152587890625f;
    if(_S310)
    {
        _S309 = _S307 < max_len_0;
    }
    else
    {
        _S309 = false;
    }
    if(_S309)
    {
        return _S307;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_4 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_offset_1 : f32,  light_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S311 : vec3<f32> = (normalize((light_dir_0)));
    var _S312 : bool = (dot(smooth_n_3, _S311)) < 0.0f;
    if(_S312)
    {
        return vec3<f32>(0.0f);
    }
    var _S313 : vec3<f32> = origin_4 + vec3<f32>(geometry_offset_1) * smooth_n_3;
    var _S314 : Ray = Ray_x24init_0(_S313, _S311);
    var _S315 : f32 = shadowLength(light_dir_0);
    var _S316 : vec3<f32> = (shadowTransmittance((_S314), (_S315)));
    return _S316;
}

fn sampleLightTree_0( origin_5 : vec3<f32>,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  geometry_offset_2 : f32,  sided_0 : bool,  init_random_state_0 : u32) -> TreeSample
{
    var _S317 : Random = draw(init_random_state_0, u32(4));
    var _S318 : vec2<f32> = drawPair(init_random_state_0, u32(5));
    var _S319 : vec3<f32> = vec3<f32>(0.0f);
    var _S320 : TreeSample = TreeSample_x24init_0(_S319, _S319, 0.0f, init_random_state_0);
    var sample_0 : TreeSample = _S320;
    var _S321 : vec3<f32> = select(smooth_n_4, _S319, sided_0);
    var _S322 : vec3<f32> = vec3<f32>(geometry_offset_2);
    var _S323 : vec3<f32> = origin_5 + _S322 * smooth_n_4;
    var pick_1 : f32 = _S317.value;
    var probability_4 : f32 = 1.0f;
    var n_7 : u32 = u32(0);
    loop
    {
        var _S324 : vec4<u32> = (access_light_tree(4u + 4u * (n_7)));
        if((_S324.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S325 : u32 = (access_light_tree(3u + 4u * (n_7)).w);
        var _S326 : u32 = n_7 + u32(1);
        var _S327 : LightBounds = (lightBounds((_S326)));
        var _S328 : LightBounds = (lightBounds((_S325)));
        var _S329 : u32 = pickChild(_S327, _S328, origin_5, _S321, &(pick_1), &(probability_4));
        var _S330 : bool = _S329 > u32(1);
        if(_S330)
        {
            return sample_0;
        }
        var _S331 : bool = _S329 == u32(1);
        var _S332 : u32 = select(_S326, _S325, _S331);
        n_7 = _S332;
    }
    var _S333 : bool = n_7 == u32(0);
    var _S334 : bool;
    if(_S333)
    {
        var _S335 : LightBounds = (lightBounds((u32(0))));
        var _S336 : f32 = importance(_S335, origin_5, _S321);
        _S334 = !(_S336 > 0.0f);
    }
    else
    {
        _S334 = false;
    }
    if(_S334)
    {
        return sample_0;
    }
    var _S337 : vec4<u32> = (access_light_tree(4u + 4u * (n_7)));
    var _S338 : bool = (_S337.x) == u32(2);
    var start_2 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    if(_S338)
    {
        var _S339 : Light = (lights[(_S337.y)]);
        if(sided_0)
        {
            var _S340 : f32 = (sign((dot(geometry_n_1, _S339.position - origin_5))));
            var lift_n_1 : vec3<f32> = smooth_n_4 * vec3<f32>(_S340);
            var _S341 : vec3<f32> = origin_5 + _S322 * lift_n_1;
            start_2 = _S341;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S323;
            lift_n_0 = smooth_n_4;
        }
        var _S342 : bool = (_S339.variance) == 0.0f;
        if(_S342)
        {
            var _S343 : vec3<f32> = _S339.position - start_2;
            var _S344 : vec3<f32> = (normalize((_S343)));
            sample_0.dir = _S344;
            var _S345 : vec3<f32> = _S339.color * vec3<f32>(_S339.intensity) / vec3<f32>((dot(_S343, _S343) * probability_4));
            sample_0.radiance = _S345;
            shadow_1 = _S343;
        }
        else
        {
            var _S346 : vec3<f32> = sampleSphere(_S339.position, _S339.variance, start_2, _S318.x, _S318.y);
            sample_0.dir = _S346;
            var _S347 : f32 = sphereDensity(_S339.position, _S339.variance, start_2);
            var _S348 : f32 = probability_4 * _S347;
            sample_0.density = _S348;
            var _S349 : vec3<f32> = pointLightRadiance(_S339.color, _S339.intensity, _S339.variance);
            var _S350 : vec3<f32> = _S349 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S350;
            var _S351 : f32 = raySphere_0(_S339.position, _S339.variance, Ray_x24init_0(start_2, sample_0.dir), 4.294967296e+09f);
            var _S352 : vec3<f32> = sample_0.dir * vec3<f32>(_S351);
            shadow_1 = _S352;
        }
    }
    else
    {
        var _S353 : u32 = _S337.y;
        var _S354 : u32 = ((instance_uint[(_S353) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S355 : u32 = _S354 + _S337.z;
        var _S356 : mat3x3<f32> = (worldTriangle((_S353), (_S355)));
        var _S357 : f32 = sqrt(_S318.x);
        var _S358 : f32 = _S318.y;
        var _S359 : vec2<f32> = vec2<f32>(_S357 * (1.0f - _S358), _S357 * _S358);
        var _S360 : vec3<f32> = (((_S356) * (vec3<f32>(1.0f - _S357, _S359))));
        if(sided_0)
        {
            var _S361 : f32 = (sign((dot(geometry_n_1, _S360 - origin_5))));
            var lift_n_2 : vec3<f32> = smooth_n_4 * vec3<f32>(_S361);
            var _S362 : vec3<f32> = origin_5 + _S322 * lift_n_2;
            start_2 = _S362;
            lift_n_0 = lift_n_2;
        }
        else
        {
            var _S363 : bool = !((dot(smooth_n_4, _S360 - origin_5)) > 0.0f);
            if(_S363)
            {
                return sample_0;
            }
            start_2 = _S323;
            lift_n_0 = smooth_n_4;
        }
        var _S364 : Surface = (surfaceAt((Hit_x24init_0(_S359, _S353, _S355, u32(0), 0.0f)), (_S360), (init_random_state_0)));
        sample_0.random_state = _S364.random_state;
        var _S365 : vec3<f32> = _S360 - start_2;
        var _S366 : vec3<f32> = (normalize((_S365)));
        sample_0.dir = _S366;
        var _S367 : f32 = solidAngle(probability_4, cross(_S356[i32(1)] - _S356[i32(0)], _S356[i32(2)] - _S356[i32(0)]), _S365);
        sample_0.density = _S367;
        var _S368 : vec3<f32> = emitted_0(_S364.material.emissive, sample_0.dir, _S364.smooth_n);
        var _S369 : vec3<f32> = select(_S368, _S319, _S364.skip);
        var _S370 : vec3<f32> = _S369 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S370;
        shadow_1 = _S365;
    }
    var _S371 : vec3<f32> = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_2, shadow_1);
    var _S372 : vec3<f32> = sample_0.radiance * _S371;
    var _S373 : bool = (all((_S371 == _S319)));
    var _S374 : vec3<f32> = select(_S372, _S319, _S373);
    sample_0.radiance = _S374;
    return sample_0;
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_1 : f32) -> SheenProfile
{
    var _S375 : SheenProfile;
    _S375.on = on_0;
    _S375.albedo = albedo_1;
    return _S375;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_4 : vec3<f32>,  n_i_2 : vec3<f32>,  material_11 : Material) -> SheenProfile
{
    var _S376 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S377 : f32 = rgb_to_greyscale(material_11.sheen);
    var _S378 : bool = _S377 > 0.0f;
    var profile_0 : SheenProfile;
    if(_S378)
    {
        var _S379 : f32 = clamp(sqrt(max(dot(n_i_2, v_4), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S380 : u32 = min(u32(_S379), u32(22));
        var _S381 : f32 = sqrt(0.05000000074505806f);
        var _S382 : f32 = sqrt(0.00999999977648258f);
        var _S383 : bool = (material_11.velvet) > 0.0f;
        var _S384 : f32 = select(_S381, _S382, _S383);
        var _S385 : f32 = (clamp(sqrt(max(material_11.sheen_roughness, 0.0f)), _S384, 1.0f) - _S384) / (1.0f - _S384) * 23.0f;
        var _S386 : u32 = min(u32(_S385), u32(22));
        var _S387 : u32 = _S380 * u32(24) + _S386;
        var _S388 : f32 = _S379 - f32(_S380);
        var _S389 : f32 = _S385 - f32(_S386);
        if(_S383)
        {
            var _S390 : u32 = _S387 + u32(24);
            var _S391 : f32 = VELVET_ALBEDO_0[_S387] + (VELVET_ALBEDO_0[_S390] - VELVET_ALBEDO_0[_S387]) * _S388;
            var _S392 : u32 = _S387 + u32(1);
            var _S393 : f32 = VELVET_ALBEDO_0[_S392] + (VELVET_ALBEDO_0[_S390 + u32(1)] - VELVET_ALBEDO_0[_S392]) * _S388;
            var _S394 : SheenProfile = SheenProfile_x24init_0(true, _S391 + (_S393 - _S391) * _S389);
            profile_0 = _S394;
        }
        else
        {
            var _S395 : u32 = _S387 + u32(24);
            var _S396 : f32 = SHEEN_ALBEDO_0[_S387] + (SHEEN_ALBEDO_0[_S395] - SHEEN_ALBEDO_0[_S387]) * _S388;
            var _S397 : u32 = _S387 + u32(1);
            var _S398 : f32 = SHEEN_ALBEDO_0[_S397] + (SHEEN_ALBEDO_0[_S395 + u32(1)] - SHEEN_ALBEDO_0[_S397]) * _S388;
            var _S399 : SheenProfile = SheenProfile_x24init_0(true, exp(_S396 + (_S398 - _S396) * _S389));
            profile_0 = _S399;
        }
    }
    else
    {
        profile_0 = _S376;
    }
    return profile_0;
}

fn coatSeries( coat_frame_1 : CoatFrame,  material_12 : Material) -> vec3<f32>
{
    var _S400 : vec3<f32> = vec3<f32>(0.0f);
    var _S401 : bool = (coat_frame_1.ior) > 0.0f;
    var series_0 : vec3<f32>;
    if(_S401)
    {
        var _S402 : f32 = coat_frame_1.ior * coat_frame_1.ior;
        var _S403 : f32 = _S402 * _S402;
        var _S404 : f32 = coat_frame_1.ior - 1.0f;
        var _S405 : f32 = coat_frame_1.ior + 1.0f;
        var _S406 : f32 = _S402 - 1.0f;
        var _S407 : f32 = _S402 + 1.0f;
        var _S408 : f32 = _S403 - 1.0f;
        var _S409 : f32 = _S407 * _S408;
        var _S410 : f32 = 0.5f + _S404 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S405 * _S405) + _S402 * _S406 * _S406 / (_S407 * _S407 * _S407) * log(_S404 / _S405) - 2.0f * _S402 * coat_frame_1.ior * (_S402 + 2.0f * coat_frame_1.ior - 1.0f) / _S409 + 8.0f * _S403 * (_S403 + 1.0f) / (_S409 * _S408) * log(coat_frame_1.ior);
        var _S411 : f32 = 1.0f - (1.0f - _S410) / _S402;
        var _S412 : vec3<f32> = material_12.coat_tint;
        var _S413 : vec3<f32> = _S412 * _S412 * vec3<f32>((1.0f - _S411)) / (vec3<f32>(1.0f) - material_12.albedo * vec3<f32>(_S411));
        series_0 = _S413;
    }
    else
    {
        series_0 = _S400;
    }
    return series_0;
}

fn reflectedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S414 : vec3<f32> = ((-(in_dir_1)));
    var _S415 : vec3<f32> = (normalize((_S414 + out_dir_0)));
    return _S415;
}

struct Weights
{
     v_dot_h : f32,
     refracted : vec3<f32>,
     F : vec3<f32>,
     reflect_weight : f32,
     diffuse_weight : vec3<f32>,
     refract_weight : vec3<f32>,
     p_diffuse : f32,
     p_reflect : f32,
     p_refract : f32,
     p_sheen_velvet : f32,
     p_toon : f32,
     sheen : vec3<f32>,
     toon : vec3<f32>,
     coat : vec3<f32>,
     p_coat : f32,
};

fn smithG1( alpha_3 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S416 : f32 = alpha_3 * alpha_3;
    var _S417 : f32 = 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S416 + (1.0f - _S416) * n_dot_x_0 * n_dot_x_0));
    var _S418 : bool = alpha_3 > 0.0f;
    var _S419 : f32 = select(1.0f, _S417, _S418);
    return _S419;
}

fn coatFresnel( in_dir_2 : vec3<f32>,  v_5 : vec3<f32>,  coat_h_1 : vec3<f32>,  coat_frame_2 : CoatFrame,  eta_i_2 : f32,  behind_0 : bool) -> f32
{
    var _S420 : f32 = dot(coat_frame_2.normal, reflect(in_dir_2, coat_h_1));
    var _S421 : f32 = abs(dot(v_5, coat_h_1));
    var _S422 : f32 = eta_i_2 / coat_frame_2.ior * sqrt(max(1.0f - _S421 * _S421, 0.0f));
    var _S423 : f32 = sqrt(max(1.0f - _S422 * _S422, 0.0f));
    var _S424 : f32 = select(_S421, _S423, behind_0);
    var _S425 : f32 = select(1.0f, coat_frame_2.ior, behind_0);
    var _S426 : f32 = select(coat_frame_2.ior, 1.0f, behind_0);
    var _S427 : f32 = fresnel(_S424, _S425, _S426);
    var _S428 : f32 = smithG1(coat_frame_2.alpha, _S420);
    var _S429 : f32 = _S427 * _S428;
    var _S430 : bool = _S420 > 0.0f;
    var _S431 : f32 = select(0.0f, _S429, _S430);
    return _S431;
}

fn Weights_x24init_0( v_dot_h_0 : f32,  refracted_0 : vec3<f32>,  F_0 : vec3<f32>,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  p_sheen_velvet_0 : f32,  p_toon_0 : f32,  sheen_1 : vec3<f32>,  toon_0 : vec3<f32>,  coat_1 : vec3<f32>,  p_coat_0 : f32) -> Weights
{
    var _S432 : Weights;
    _S432.v_dot_h = v_dot_h_0;
    _S432.refracted = refracted_0;
    _S432.F = F_0;
    _S432.reflect_weight = reflect_weight_0;
    _S432.diffuse_weight = diffuse_weight_0;
    _S432.refract_weight = refract_weight_0;
    _S432.p_diffuse = p_diffuse_0;
    _S432.p_reflect = p_reflect_0;
    _S432.p_refract = p_refract_0;
    _S432.p_sheen_velvet = p_sheen_velvet_0;
    _S432.p_toon = p_toon_0;
    _S432.sheen = sheen_1;
    _S432.toon = toon_0;
    _S432.coat = coat_1;
    _S432.p_coat = p_coat_0;
    return _S432;
}

fn lobeWeights( in_dir_3 : vec3<f32>,  v_6 : vec3<f32>,  n_i_3 : vec3<f32>,  h_1 : vec3<f32>,  coat_h_2 : vec3<f32>,  ggx_n_0 : vec3<f32>,  coat_n_0 : vec3<f32>,  frame_2 : AnisotropicFrame,  sheen_profile_0 : SheenProfile,  coat_frame_3 : CoatFrame,  coat_series_0 : vec3<f32>,  material_13 : Material,  eta_i_3 : f32,  eta_o_2 : f32) -> Weights
{
    var _S433 : f32 = min(sqrt(material_13.specular_level) * abs(eta_i_3 - eta_o_2) / (eta_i_3 + eta_o_2), 0.9999847412109375f);
    var _S434 : f32 = _S433 * _S433;
    var _S435 : f32 = (1.0f + _S433) / (1.0f - _S433);
    var _S436 : vec3<f32> = vec3<f32>(1.0f);
    var _S437 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_2 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S438 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S439 : vec3<f32> = vec3<f32>(1.0f) - material_13.sheen * vec3<f32>(_S438);
        var _S440 : f32 = rgb_to_greyscale(material_13.sheen);
        var _S441 : f32 = _S440 * _S438;
        var _S442 : vec3<f32> = material_13.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S439;
        sheen_component_0 = _S441;
        sheen_2 = _S442;
    }
    else
    {
        scale_0 = _S436;
        sheen_component_0 = 0.0f;
        sheen_2 = _S437;
    }
    var _S443 : bool = (material_13.metallic) > 0.0f;
    var rebounce_0 : vec3<f32>;
    if(_S443)
    {
        var _S444 : f32 = frame_2.alphas.x;
        var _S445 : f32 = sqrt(min(_S444, frame_2.alphas.y));
        var _S446 : bool = _S444 > 0.0f;
        var _S447 : f32 = select(material_13.roughness, _S445, _S446);
        var _S448 : f32 = _S447 * _S447;
        var _S449 : f32 = pow(_S448, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S448) / (1.0f + 1.28094995021820068f * _S448);
        var _S450 : bool = _S448 > 0.0f;
        var _S451 : f32 = select(0.0f, _S449, _S450);
        var _S452 : f32 = clamp(dot(n_i_3, v_6), 0.0f, 1.0f);
        var _S453 : f32 = _S448 * _S447;
        var _S454 : f32 = min(1.00064504146575928f - _S447 * (0.00375499995425344f + _S452 * (-0.04133399948477745f + _S452 * (-0.90938502550125122f + _S452 * 0.35275399684906006f))) - _S448 * (0.27602800726890564f + _S452 * (1.27023398876190186f + _S452 * 0.04740000143647194f)) - _S453 * (0.31452900171279907f - _S452 * 0.34830701351165771f) + _S453 * _S447 * 0.27229699492454529f, 1.0f);
        var _S455 : vec3<f32> = vec3<f32>(1.0f);
        var _S456 : vec3<f32> = min(_S455 / (_S455 - material_13.albedo * vec3<f32>(_S451)), vec3<f32>((1.0f / max(_S454, 0.0000152587890625f))));
        rebounce_0 = _S456;
    }
    else
    {
        rebounce_0 = _S436;
    }
    var _S457 : f32 = dot(h_1, v_6);
    var _S458 : f32 = eta_i_3 / eta_o_2;
    var _S459 : vec3<f32> = (normalize((refract(in_dir_3, h_1, _S458))));
    var _S460 : f32 = abs(_S457);
    var _S461 : bool = eta_i_3 > eta_o_2;
    var _S462 : f32 = select(1.0f, _S435, _S461);
    var _S463 : f32 = select(_S435, 1.0f, _S461);
    var _S464 : f32 = fresnel(_S460, _S462, _S463);
    var _S465 : f32 = eta_i_3 * eta_i_3;
    var _S466 : f32 = eta_o_2 * eta_o_2;
    var _S467 : bool = (_S465 * (1.0f - _S457 * _S457)) >= _S466;
    var _S468 : vec3<f32> = material_13.specular_tint * vec3<f32>(_S434);
    var _S469 : vec3<f32> = vec3<f32>(1.0f);
    var _S470 : vec3<f32> = _S469 - _S468;
    var _S471 : vec3<f32> = vec3<f32>((1.0f - _S434));
    var _S472 : vec3<f32> = _S468 + _S470 * vec3<f32>((_S464 - _S434)) / _S471;
    var _S473 : vec3<f32> = select(_S472, _S436, _S467);
    var _S474 : bool = (dot(coat_h_2, coat_h_2)) > 0.0f;
    var coat_2 : vec3<f32>;
    var up_0 : vec3<f32>;
    var through_0 : vec3<f32>;
    if(_S474)
    {
        var _S475 : f32 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_3, _S461);
        var _S476 : f32 = material_13.coat * _S475;
        var _S477 : vec3<f32> = material_13.coat_tint;
        var _S478 : vec3<f32> = _S477 * _S477;
        var _S479 : vec3<f32> = select(_S436, _S478, _S461);
        var _S480 : vec3<f32> = vec3<f32>(_S476) * _S479;
        var _S481 : f32 = 1.0f - _S475;
        var _S482 : bool = !_S461;
        var _S483 : vec3<f32> = select(_S436, coat_series_0, _S482);
        var _S484 : vec3<f32> = vec3<f32>(_S481);
        var _S485 : vec3<f32> = (mix((_S436), (_S484 * _S483), (material_13.coat)));
        var _S486 : vec3<f32> = (mix((_S436), (_S484 * material_13.coat_tint), (material_13.coat)));
        coat_2 = _S480;
        up_0 = _S485;
        through_0 = _S486;
    }
    else
    {
        coat_2 = _S437;
        up_0 = _S436;
        through_0 = _S436;
    }
    var _S487 : vec3<f32> = scale_0 * coat_2;
    var _S488 : f32 = rgb_to_greyscale(_S487);
    var _S489 : vec3<f32> = material_13.albedo * rebounce_0;
    var _S490 : vec3<f32> = (mix((_S473), (_S489), (material_13.metallic)));
    var F_1 : vec3<f32> = _S490 * scale_0 * up_0;
    var _S491 : f32 = rgb_to_greyscale(F_1);
    var _S492 : f32 = 1.0f - material_13.metallic;
    var _S493 : vec3<f32> = _S469 - _S473;
    var _S494 : vec3<f32> = vec3<f32>(((1.0f - material_13.transmission) * _S492));
    var _S495 : vec3<f32> = _S494 * _S493 * scale_0 * up_0;
    var _S496 : vec3<f32> = vec3<f32>((material_13.transmission * _S492));
    var _S497 : vec3<f32> = _S496 * _S493 * scale_0 * through_0;
    var _S498 : f32 = max(_S491, 0.0f);
    var _S499 : f32 = rgb_to_greyscale(_S495);
    var _S500 : f32 = max(_S499, 0.0f);
    var _S501 : f32 = rgb_to_greyscale(_S497);
    var _S502 : f32 = (sign((length(_S459))));
    var _S503 : f32 = max(_S501 * _S502, 0.0f);
    var _S504 : f32 = _S498 + _S500 + _S503 + _S488;
    var _S505 : f32 = min(sheen_component_0, 1.0f);
    var _S506 : bool = sheen_component_0 > 0.0f;
    var _S507 : bool;
    if(_S506)
    {
        _S507 = !(_S504 > 0.0f);
    }
    else
    {
        _S507 = false;
    }
    var _S508 : f32 = select(_S505, 1.0f, _S507);
    var _S509 : f32 = (1.0f - _S508) / max(_S504, 0.0000152587890625f);
    var _S510 : f32 = _S500 * _S509;
    var _S511 : f32 = _S498 * _S509;
    var _S512 : f32 = _S503 * _S509;
    var _S513 : Weights = Weights_x24init_0(_S457, _S459, F_1, 1.0f, _S495, _S497, _S510, _S511, _S512, _S508, 0.0f * _S509, sheen_2, _S437, _S487, _S488 * _S509);
    var _S514 : bool = (any((ggx_n_0 != h_1)));
    var leaving_0 : Weights;
    if(_S514)
    {
        var _S515 : f32 = dot(ggx_n_0, v_6);
        var _S516 : f32 = eta_i_3 / eta_o_2;
        var _S517 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S516))));
        var _S518 : f32 = abs(_S515);
        var _S519 : f32 = select(1.0f, _S435, _S461);
        var _S520 : f32 = select(_S435, 1.0f, _S461);
        var _S521 : f32 = fresnel(_S518, _S519, _S520);
        var _S522 : bool = (_S465 * (1.0f - _S515 * _S515)) >= _S466;
        var _S523 : vec3<f32> = _S468 + _S470 * vec3<f32>((_S521 - _S434)) / _S471;
        var _S524 : vec3<f32> = select(_S523, _S436, _S522);
        if(_S474)
        {
            var _S525 : f32 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_3, _S461);
            var _S526 : f32 = material_13.coat * _S525;
            var _S527 : vec3<f32> = material_13.coat_tint;
            var _S528 : vec3<f32> = _S527 * _S527;
            var _S529 : vec3<f32> = select(_S436, _S528, _S461);
            var _S530 : vec3<f32> = vec3<f32>(_S526) * _S529;
            var _S531 : f32 = 1.0f - _S525;
            var _S532 : bool = !_S461;
            var _S533 : vec3<f32> = select(_S436, coat_series_0, _S532);
            var _S534 : vec3<f32> = vec3<f32>(_S531);
            var _S535 : vec3<f32> = (mix((_S436), (_S534 * _S533), (material_13.coat)));
            var _S536 : vec3<f32> = (mix((_S436), (_S534 * material_13.coat_tint), (material_13.coat)));
            coat_2 = _S530;
            up_0 = _S535;
            through_0 = _S536;
        }
        else
        {
            coat_2 = _S437;
            up_0 = _S436;
            through_0 = _S436;
        }
        var _S537 : vec3<f32> = scale_0 * coat_2;
        var _S538 : f32 = rgb_to_greyscale(_S537);
        var _S539 : vec3<f32> = (mix((_S524), (_S489), (material_13.metallic)));
        var F_2 : vec3<f32> = _S539 * scale_0 * up_0;
        var _S540 : f32 = rgb_to_greyscale(F_2);
        var _S541 : vec3<f32> = _S469 - _S524;
        var _S542 : vec3<f32> = _S494 * _S541 * scale_0 * up_0;
        var _S543 : vec3<f32> = _S496 * _S541 * scale_0 * through_0;
        var _S544 : f32 = max(_S540, 0.0f);
        var _S545 : f32 = rgb_to_greyscale(_S542);
        var _S546 : f32 = max(_S545, 0.0f);
        var _S547 : f32 = rgb_to_greyscale(_S543);
        var _S548 : f32 = (sign((length(_S517))));
        var _S549 : f32 = max(_S547 * _S548, 0.0f);
        var _S550 : f32 = _S544 + _S546 + _S549 + _S538;
        if(_S506)
        {
            _S507 = !(_S550 > 0.0f);
        }
        else
        {
            _S507 = false;
        }
        var _S551 : f32 = select(_S505, 1.0f, _S507);
        var _S552 : f32 = (1.0f - _S551) / max(_S550, 0.0000152587890625f);
        var _S553 : f32 = _S546 * _S552;
        var _S554 : f32 = _S544 * _S552;
        var _S555 : f32 = _S549 * _S552;
        var _S556 : Weights = Weights_x24init_0(_S515, _S517, F_2, 1.0f, _S542, _S543, _S553, _S554, _S555, _S551, 0.0f * _S552, sheen_2, _S437, _S537, _S538 * _S552);
        leaving_0 = _S556;
    }
    else
    {
        leaving_0 = _S513;
    }
    var _S557 : bool = (any((coat_n_0 != coat_h_2)));
    var coated_0 : Weights;
    if(_S557)
    {
        var _S558 : f32 = eta_i_3 / eta_o_2;
        var _S559 : vec3<f32> = (normalize((refract(in_dir_3, h_1, _S558))));
        var _S560 : f32 = select(1.0f, _S435, _S461);
        var _S561 : f32 = select(_S435, 1.0f, _S461);
        var _S562 : f32 = fresnel(_S460, _S560, _S561);
        var _S563 : vec3<f32> = _S468 + _S470 * vec3<f32>((_S562 - _S434)) / _S471;
        var _S564 : vec3<f32> = select(_S563, _S436, _S467);
        var _S565 : bool = (dot(coat_n_0, coat_n_0)) > 0.0f;
        if(_S565)
        {
            var _S566 : f32 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_3, _S461);
            var _S567 : f32 = material_13.coat * _S566;
            var _S568 : vec3<f32> = material_13.coat_tint;
            var _S569 : vec3<f32> = _S568 * _S568;
            var _S570 : vec3<f32> = select(_S436, _S569, _S461);
            var _S571 : vec3<f32> = vec3<f32>(_S567) * _S570;
            var _S572 : f32 = 1.0f - _S566;
            var _S573 : bool = !_S461;
            var _S574 : vec3<f32> = select(_S436, coat_series_0, _S573);
            var _S575 : vec3<f32> = vec3<f32>(_S572);
            var _S576 : vec3<f32> = (mix((_S436), (_S575 * _S574), (material_13.coat)));
            var _S577 : vec3<f32> = (mix((_S436), (_S575 * material_13.coat_tint), (material_13.coat)));
            coat_2 = _S571;
            up_0 = _S576;
            through_0 = _S577;
        }
        else
        {
            coat_2 = _S437;
            up_0 = _S436;
            through_0 = _S436;
        }
        var _S578 : vec3<f32> = scale_0 * coat_2;
        var _S579 : f32 = rgb_to_greyscale(_S578);
        var _S580 : vec3<f32> = (mix((_S564), (_S489), (material_13.metallic)));
        var F_3 : vec3<f32> = _S580 * scale_0 * up_0;
        var _S581 : f32 = rgb_to_greyscale(F_3);
        var _S582 : vec3<f32> = _S469 - _S564;
        var _S583 : vec3<f32> = _S494 * _S582 * scale_0 * up_0;
        var _S584 : vec3<f32> = _S496 * _S582 * scale_0 * through_0;
        var _S585 : f32 = max(_S581, 0.0f);
        var _S586 : f32 = rgb_to_greyscale(_S583);
        var _S587 : f32 = max(_S586, 0.0f);
        var _S588 : f32 = rgb_to_greyscale(_S584);
        var _S589 : f32 = (sign((length(_S559))));
        var _S590 : f32 = max(_S588 * _S589, 0.0f);
        var _S591 : f32 = _S585 + _S587 + _S590 + _S579;
        if(_S506)
        {
            _S507 = !(_S591 > 0.0f);
        }
        else
        {
            _S507 = false;
        }
        var _S592 : f32 = select(_S505, 1.0f, _S507);
        var _S593 : f32 = (1.0f - _S592) / max(_S591, 0.0000152587890625f);
        var _S594 : f32 = _S587 * _S593;
        var _S595 : f32 = _S585 * _S593;
        var _S596 : f32 = _S590 * _S593;
        var _S597 : Weights = Weights_x24init_0(_S457, _S559, F_3, 1.0f, _S583, _S584, _S594, _S595, _S596, _S592, 0.0f * _S593, sheen_2, _S437, _S578, _S579 * _S593);
        coated_0 = _S597;
    }
    else
    {
        coated_0 = _S513;
    }
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S513.diffuse_weight, leaving_0.refract_weight, _S513.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S513.p_sheen_velvet, _S513.p_toon, sheen_2, _S437, coated_0.coat, coated_0.p_coat);
}

fn translucentShare( material_14 : Material) -> f32
{
    var _S598 : f32 = rgb_to_greyscale(material_14.translucent);
    var _S599 : f32 = rgb_to_greyscale(material_14.albedo);
    var _S600 : f32 = _S598 / (_S599 + _S598);
    var _S601 : bool = _S598 > 0.0f;
    var _S602 : f32 = select(0.0f, _S600, _S601);
    return _S602;
}

fn diffusePDF( n_i_dot_l_0 : f32,  n_i_dot_v_0 : f32,  material_15 : Material,  w_2 : Weights) -> f32
{
    var _S603 : f32 = translucentShare(material_15);
    var _S604 : f32 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S605 : f32 = w_2.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S606 : f32 = 1.0f - _S603;
    var _S607 : bool = n_i_dot_l_0 < 0.0f;
    var _S608 : f32 = select(_S606, _S603, _S607);
    var _S609 : f32 = _S605 * _S608;
    var _S610 : bool = _S603 > 0.0f;
    var _S611 : f32 = select(_S604, _S609, _S610);
    var _S612 : bool = n_i_dot_v_0 > 0.0f;
    var _S613 : f32 = select(0.0f, _S611, _S612);
    return _S613;
}

fn diffuseBSDF( l_0 : vec3<f32>,  n_i_4 : vec3<f32>,  material_16 : Material,  w_3 : Weights) -> vec3<f32>
{
    var _S614 : f32 = translucentShare(material_16);
    var _S615 : bool = (dot(n_i_4, l_0)) < 0.0f;
    var _S616 : vec3<f32> = select(material_16.albedo, material_16.translucent, _S615);
    var _S617 : f32 = 1.0f - _S614;
    var _S618 : f32 = select(_S617, _S614, _S615);
    var _S619 : vec3<f32> = _S616 / vec3<f32>(_S618);
    var _S620 : bool = _S614 > 0.0f;
    var _S621 : vec3<f32> = select(material_16.albedo, _S619, _S620);
    return w_3.diffuse_weight * _S621 / vec3<f32>(w_3.p_diffuse);
}

fn trowbridgeReitz( alpha_4 : f32,  n_dot_h_0 : f32) -> f32
{
    var _S622 : f32 = alpha_4 * alpha_4;
    var _S623 : f32 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S622 * n_dot_h_0 * n_dot_h_0;
    return _S622 / max(3.14159274101257324f * _S623 * _S623, 1.17549435082228751e-38f);
}

fn anisotropicG1( w_4 : vec3<f32>,  alphas_1 : vec2<f32>) -> f32
{
    var _S624 : f32 = max(w_4.z, 0.0f);
    return 2.0f * _S624 / (_S624 + length(vec3<f32>(alphas_1.x * w_4.x, alphas_1.y * w_4.y, _S624)));
}

fn anisotropicD( h_2 : vec3<f32>,  alphas_2 : vec2<f32>) -> f32
{
    var _S625 : f32 = alphas_2.x;
    var _S626 : f32 = h_2.x / _S625;
    var _S627 : f32 = alphas_2.y;
    var _S628 : f32 = h_2.y / _S627;
    var _S629 : f32 = h_2.z;
    var _S630 : f32 = _S626 * _S626 + _S628 * _S628 + _S629 * _S629;
    return 1.0f / max(3.14159274101257324f * _S625 * _S627 * _S630 * _S630, 1.17549435082228751e-38f);
}

fn vndfPDF( v_7 : vec3<f32>,  h_3 : vec3<f32>,  n_i_5 : vec3<f32>,  n_i_dot_v_1 : f32,  alpha_5 : f32,  frame_3 : AnisotropicFrame,  v_dot_h_1 : f32) -> f32
{
    var _S631 : f32 = dot(n_i_5, h_3);
    var _S632 : f32 = smithG1(alpha_5, n_i_dot_v_1);
    var _S633 : f32 = _S632 * v_dot_h_1;
    var _S634 : f32 = trowbridgeReitz(alpha_5, _S631);
    var _S635 : f32 = _S633 * _S634 / n_i_dot_v_1;
    var _S636 : bool = alpha_5 > 0.0f;
    var _S637 : bool;
    if(_S636)
    {
        _S637 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S637 = false;
    }
    if(_S637)
    {
        _S637 = _S631 > 0.0f;
    }
    else
    {
        _S637 = false;
    }
    if(_S637)
    {
        _S637 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S637 = false;
    }
    var _S638 : f32 = select(0.0f, _S635, _S637);
    var _S639 : bool = (frame_3.alphas.x) > 0.0f;
    var pdf_h_0 : f32;
    if(_S639)
    {
        var _S640 : vec3<f32> = anisotropicLocal(v_7, frame_3.tangent, n_i_5);
        var _S641 : f32 = anisotropicG1(_S640, frame_3.alphas);
        var _S642 : vec3<f32> = anisotropicLocal(h_3, frame_3.tangent, n_i_5);
        var _S643 : f32 = anisotropicD(_S642, frame_3.alphas);
        var _S644 : f32 = _S641 * _S643;
        var _S645 : f32 = _S644 * v_dot_h_1 / n_i_dot_v_1;
        var _S646 : bool = v_dot_h_1 > 0.0f;
        if(_S646)
        {
            _S637 = _S631 > 0.0f;
        }
        else
        {
            _S637 = false;
        }
        if(_S637)
        {
            _S637 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S637 = false;
        }
        var _S647 : f32 = select(0.0f, _S645, _S637);
        pdf_h_0 = _S647;
    }
    else
    {
        pdf_h_0 = _S638;
    }
    return pdf_h_0;
}

fn refractPDF( l_dot_h_0 : f32,  pdf_h_1 : f32,  w_5 : Weights,  eta_i_4 : f32,  eta_o_3 : f32) -> f32
{
    var _S648 : f32 = eta_i_4 * w_5.v_dot_h + eta_o_3 * l_dot_h_0;
    var _S649 : f32 = w_5.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * abs(l_dot_h_0) / (_S648 * _S648);
    var _S650 : bool = eta_i_4 != eta_o_3;
    var _S651 : bool;
    if(_S650)
    {
        _S651 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S651 = false;
    }
    var _S652 : f32 = select(0.0f, _S649, _S651);
    return _S652;
}

fn maskingG1( l_1 : vec3<f32>,  n_i_6 : vec3<f32>,  side_0 : f32,  alpha_6 : f32,  frame_4 : AnisotropicFrame) -> f32
{
    var _S653 : f32 = smithG1(alpha_6, max(side_0 * dot(n_i_6, l_1), 0.0f));
    var _S654 : bool = (frame_4.alphas.x) > 0.0f;
    var G1_l_0 : f32;
    if(_S654)
    {
        var _S655 : vec3<f32> = anisotropicLocal(l_1, frame_4.tangent, n_i_6 * vec3<f32>(side_0));
        var _S656 : f32 = anisotropicG1(_S655, frame_4.alphas);
        G1_l_0 = _S656;
    }
    else
    {
        G1_l_0 = _S653;
    }
    return G1_l_0;
}

fn refractBSDF( G1_l_1 : f32,  material_17 : Material,  w_6 : Weights) -> vec3<f32>
{
    var _S657 : bool = (material_17.ior) == 1.0f;
    var _S658 : f32 = select(G1_l_1, 1.0f, _S657);
    return w_6.refract_weight * vec3<f32>(_S658) * material_17.albedo / vec3<f32>(w_6.p_refract);
}

fn reflectPDF( pdf_h_2 : f32,  w_7 : Weights) -> f32
{
    var _S659 : f32 = w_7.p_reflect * pdf_h_2 / (4.0f * w_7.v_dot_h);
    var _S660 : bool = pdf_h_2 > 0.0f;
    var _S661 : f32 = select(0.0f, _S659, _S660);
    return _S661;
}

fn reflectBSDF( G1_l_2 : f32,  w_8 : Weights) -> vec3<f32>
{
    return vec3<f32>((w_8.reflect_weight * G1_l_2)) * w_8.F / vec3<f32>(w_8.p_reflect);
}

fn sheenVelvetPDF( n_i_dot_l_1 : f32,  n_i_dot_v_2 : f32,  w_9 : Weights) -> f32
{
    var _S662 : f32 = w_9.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S663 : bool = n_i_dot_l_1 > 0.0f;
    var _S664 : bool;
    if(_S663)
    {
        _S664 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S664 = false;
    }
    var _S665 : f32 = select(0.0f, _S662, _S664);
    return _S665;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  v_8 : vec3<f32>,  n_i_7 : vec3<f32>,  material_18 : Material,  w_10 : Weights) -> vec3<f32>
{
    var _S666 : vec3<f32> = (normalize((l_2 + v_8)));
    var _S667 : f32 = dot(n_i_7, _S666);
    var _S668 : f32 = max(dot(n_i_7, l_2), 0.0f);
    var _S669 : f32 = max(dot(n_i_7, v_8), 0.0f);
    var _S670 : f32 = 1.0f / max(material_18.sheen_roughness, 0.05000000074505806f);
    var _S671 : f32 = 1.0f - _S667 * _S667;
    var _S672 : f32 = (2.0f + _S670) * pow(max(_S671, 0.0f), 0.5f * _S670) * 0.5f * 0.31830987334251404f / max(4.0f * (_S668 + _S669 - _S668 * _S669), 0.0000152587890625f);
    var _S673 : bool = (material_18.velvet) > 0.0f;
    var f_3 : f32;
    if(_S673)
    {
        var _S674 : f32 = max(material_18.sheen_roughness, 0.00999999977648258f);
        var _S675 : f32 = _S674 * _S674;
        var _S676 : f32 = max(_S671, 0.0000152587890625f);
        var _S677 : f32 = exp(- _S667 * _S667 / (_S676 * _S675)) / (3.14159274101257324f * _S675 * _S676 * _S676) * min(1.0f, 2.0f * _S667 * min(_S668, _S669) / max(abs(dot(_S666, v_8)), 0.0000152587890625f)) / max(4.0f * _S668 * _S669, 0.0000152587890625f);
        f_3 = _S677;
    }
    else
    {
        f_3 = _S672;
    }
    return w_10.sheen * vec3<f32>((f_3 * _S668 * 2.0f * 3.14159274101257324f / w_10.p_sheen_velvet));
}

fn coatPDF( v_9 : vec3<f32>,  coat_h_3 : vec3<f32>,  coat_frame_4 : CoatFrame,  w_11 : Weights) -> f32
{
    var _S678 : f32 = dot(coat_frame_4.normal, v_9);
    var _S679 : f32 = smithG1(coat_frame_4.alpha, _S678);
    var _S680 : f32 = trowbridgeReitz(coat_frame_4.alpha, dot(coat_frame_4.normal, coat_h_3));
    var _S681 : f32 = _S679 * _S680 / (4.0f * _S678);
    var _S682 : bool = (coat_frame_4.alpha) > 0.0f;
    var _S683 : f32 = select(0.0f, _S681, _S682);
    return w_11.p_coat * _S683;
}

fn coatBSDF( w_12 : Weights) -> vec3<f32>
{
    return w_12.coat / vec3<f32>(w_12.p_coat);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_1 : vec3<f32>,  n_8 : vec3<f32>,  material_19 : Material,  eta_i_5 : f32,  eta_o_4 : f32,  refracted_1 : bool,  facets_0 : Facets,  throughputs_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_0 : ptr<function, array<f32, i32(6)>>)
{
    var _S684 : vec3<f32> = ((-(in_dir_4)));
    var _S685 : f32 = dot(n_8, _S684);
    var _S686 : f32 = (sign((_S685)));
    var _S687 : vec3<f32> = n_8 * vec3<f32>(_S686);
    var _S688 : f32 = dot(_S687, out_dir_1);
    var _S689 : f32 = material_19.roughness;
    var _S690 : f32 = _S689 * _S689;
    var _S691 : AnisotropicFrame = anisotropicFrame(material_19, _S687);
    var _S692 : SheenProfile = sheenProfile(_S684, _S687, material_19);
    var _S693 : CoatFrame = coatFrame(material_19, _S687);
    var _S694 : vec3<f32> = coatSeries(_S693, material_19);
    var _S695 : f32 = rgb_to_greyscale(material_19.translucent);
    var _S696 : bool = _S695 > 0.0f;
    var _S697 : bool = (dot(n_8, out_dir_1) * _S685) < 0.0f;
    var _S698 : vec3<f32> = facets_0.coat_h;
    var _S699 : bool = (dot(_S698, _S698)) > 0.0f;
    var _S700 : bool;
    if(_S696)
    {
        _S700 = _S697;
    }
    else
    {
        _S700 = false;
    }
    var _S701 : bool = _S700 == refracted_1;
    var _S702 : bool = !refracted_1;
    if(_S702)
    {
        _S700 = _S699;
    }
    else
    {
        _S700 = false;
    }
    var _S703 : vec3<f32> = ((-(vec3<f32>(eta_i_5) * _S684 + vec3<f32>(eta_o_4) * out_dir_1)));
    var _S704 : vec3<f32> = (normalize((_S703)));
    var _S705 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_1);
    var _S706 : f32 = (sign((dot(_S704, _S687))));
    var _S707 : vec3<f32> = _S704 * vec3<f32>(_S706);
    var _S708 : vec3<f32> = select(_S705, _S707, refracted_1);
    var _S709 : vec3<f32> = vec3<f32>(0.0f);
    var _S710 : vec3<f32> = select(_S709, _S705, _S700);
    var _S711 : Weights = lobeWeights(in_dir_4, _S684, _S687, facets_0.h, facets_0.coat_h, _S708, _S710, _S691, _S692, _S693, _S694, material_19, eta_i_5, eta_o_4);
    var _S712 : f32 = abs(_S685);
    var _S713 : f32 = diffusePDF(_S688, _S712, material_19, _S711);
    var _S714 : f32 = select(0.0f, _S713, _S701);
    (*pdfs_0)[i32(0)] = _S714;
    var _S715 : vec3<f32> = diffuseBSDF(out_dir_1, _S687, material_19, _S711);
    var _S716 : vec3<f32> = select(_S709, _S715, _S701);
    (*throughputs_0)[i32(0)] = _S716;
    var _S717 : f32 = vndfPDF(_S684, _S708, _S687, _S712, _S690, _S691, _S711.v_dot_h);
    var _S718 : f32 = refractPDF(dot(out_dir_1, _S708), _S717, _S711, eta_i_5, eta_o_4);
    var _S719 : f32 = select(0.0f, _S718, refracted_1);
    (*pdfs_0)[i32(1)] = _S719;
    var _S720 : f32 = maskingG1(out_dir_1, _S687, -1.0f, _S690, _S691);
    var _S721 : vec3<f32> = refractBSDF(_S720, material_19, _S711);
    var _S722 : vec3<f32> = select(_S709, _S721, refracted_1);
    (*throughputs_0)[i32(1)] = _S722;
    var _S723 : f32 = reflectPDF(_S717, _S711);
    var _S724 : f32 = select(0.0f, _S723, _S702);
    (*pdfs_0)[i32(2)] = _S724;
    var _S725 : f32 = maskingG1(out_dir_1, _S687, 1.0f, _S690, _S691);
    var _S726 : vec3<f32> = reflectBSDF(_S725, _S711);
    var _S727 : vec3<f32> = select(_S709, _S726, _S702);
    (*throughputs_0)[i32(2)] = _S727;
    var _S728 : f32 = sheenVelvetPDF(_S688, _S712, _S711);
    var _S729 : f32 = select(0.0f, _S728, _S702);
    (*pdfs_0)[i32(3)] = _S729;
    var _S730 : vec3<f32> = sheenVelvetBSDF(out_dir_1, _S684, _S687, material_19, _S711);
    var _S731 : vec3<f32> = select(_S709, _S730, _S702);
    (*throughputs_0)[i32(3)] = _S731;
    (*pdfs_0)[i32(4)] = 0.0f;
    (*throughputs_0)[i32(4)] = _S709;
    var _S732 : f32 = coatPDF(_S684, _S710, _S693, _S711);
    var _S733 : f32 = select(0.0f, _S732, _S700);
    (*pdfs_0)[i32(5)] = _S733;
    var _S734 : vec3<f32> = coatBSDF(_S711);
    var _S735 : vec3<f32> = select(_S709, _S734, _S700);
    (*throughputs_0)[i32(5)] = _S735;
    return;
}

fn lightBSDF_0( in_dir_5 : vec3<f32>,  light_0 : TreeSample,  smooth_n_5 : vec3<f32>,  geometry_n_2 : vec3<f32>,  material_20 : Material,  eta_i_6 : f32,  eta_o_5 : f32,  competing_0 : bool,  facets_1 : Facets) -> vec3<f32>
{
    var _S736 : bool = (dot(geometry_n_2, (vec3<f32>(0) - in_dir_5)) * dot(geometry_n_2, light_0.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(6)>;
    var pdfs_1 : array<f32, i32(6)>;
    BSDF(in_dir_5, light_0.dir, smooth_n_5, material_20, eta_i_6, eta_o_5, _S736, facets_1, &(throughputs_1), &(pdfs_1));
    var _S737 : bool;
    if(competing_0)
    {
        _S737 = (light_0.density) != 0.0f;
    }
    else
    {
        _S737 = false;
    }
    var _S738 : vec3<f32> = vec3<f32>(0.0f);
    var i_0 : u32 = u32(0);
    var f_4 : vec3<f32> = _S738;
    loop
    {
        if(i_0 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S739 : bool = (pdfs_1[i_0]) > 0.0f;
        if(_S739)
        {
            var f_5 : vec3<f32>;
            if(_S737)
            {
                var _S740 : f32 = pdfs_1[i_0] / light_0.density;
                var f_6 : vec3<f32> = f_4 + throughputs_1[i_0] * vec3<f32>(pdfs_1[i_0]) / vec3<f32>((light_0.density * (1.0f + _S740 * _S740)));
                f_5 = f_6;
            }
            else
            {
                var f_7 : vec3<f32> = f_4 + throughputs_1[i_0] * vec3<f32>(pdfs_1[i_0]);
                f_5 = f_7;
            }
            f_4 = f_5;
        }
        var i_1 : u32 = i_0 + u32(1);
        i_0 = i_1;
    }
    var _S741 : vec3<f32> = f_4 * light_0.radiance;
    var _S742 : vec3<f32> = _S741 * vec3<f32>(light_0.density);
    var _S743 : vec3<f32> = select(_S741, _S742, _S737);
    return _S743;
}

fn skyFrame_0( dir_4 : vec3<f32>) -> vec3<f32>
{
    var _S744 : vec3<f32> = vec3<f32>(- dir_4.x, dir_4.z, dir_4.y);
    var _S745 : bool = ((false));
    var _S746 : vec3<f32> = select(dir_4, _S744, _S745);
    return _S746;
}

fn environmentPdf_0( dir_5 : vec3<f32>) -> f32
{
    var _S747 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S748 : vec2<u32> = _S747 - vec2<u32>(u32(1), u32(0));
    var _S749 : vec3<f32> = skyFrame_0(dir_5);
    var _S750 : vec2<f32> = vec2<f32>(atan2(- _S749.z, - _S749.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S749.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S751 : vec2<u32> = min(vec2<u32>(_S750 * vec2<f32>(_S748)), _S748 - vec2<u32>(u32(1)));
    var _S752 : vec4<f32> = (textureLoad(environment_cdf, (_S751), 0));
    var _S753 : f32 = _S752.y;
    var _S754 : u32 = _S748.x;
    var _S755 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S754, _S751.y)), 0));
    var _S756 : f32 = _S753 * _S755.y;
    return _S756 * f32(_S754 * _S748.y) / (19.73921012878417969f * length(_S749.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_2 : bool,  dir_6 : vec3<f32>,  geometry_n_3 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_2) != ((dot(dir_6, geometry_n_3)) > 0.0f);
}

fn skyLobes_0( in_dir_6 : vec3<f32>,  dir_7 : vec3<f32>,  surface_1 : Surface,  material_21 : Material,  eta_0 : vec2<f32>,  is_inside_1 : bool,  facets_2 : Facets,  pdf_2 : f32,  terms_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_2 : ptr<function, array<f32, i32(6)>>) -> vec3<f32>
{
    var _S757 : bool = wrongSide_0(is_inside_1, false, dir_7, surface_1.geometry_n);
    BSDF(in_dir_6, dir_7, surface_1.smooth_n, material_21, eta_0.x, eta_0.y, _S757, facets_2, &((*terms_0)), &((*pdfs_2)));
    var _S758 : vec3<f32> = vec3<f32>(0.0f);
    var i_2 : u32 = u32(0);
    var f_8 : vec3<f32> = _S758;
    loop
    {
        if(i_2 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S759 : bool = ((*pdfs_2)[i_2]) > 0.0f;
        if(_S759)
        {
            var _S760 : vec3<f32> = (*terms_0)[i_2] * vec3<f32>((*pdfs_2)[i_2]) / vec3<f32>(((*pdfs_2)[i_2] + pdf_2));
            (*terms_0)[i_2] = _S760;
            var f_9 : vec3<f32> = f_8 + (*terms_0)[i_2];
            f_8 = f_9;
        }
        var i_3 : u32 = i_2 + u32(1);
        i_2 = i_3;
    }
    return f_8;
}

fn skyBSDF( in_dir_7 : vec3<f32>,  dir_8 : vec3<f32>,  surface_2 : Surface,  material_22 : Material,  eta_1 : vec2<f32>,  is_inside_2 : bool,  facets_3 : Facets,  pdf_3 : f32) -> vec3<f32>
{
    var terms_1 : array<vec3<f32>, i32(6)>;
    var pdfs_3 : array<f32, i32(6)>;
    var _S761 : vec3<f32> = skyLobes_0(in_dir_7, dir_8, surface_2, material_22, eta_1, is_inside_2, facets_3, pdf_3, &(terms_1), &(pdfs_3));
    return _S761;
}

struct SkySample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     color : vec3<f32>,
     random_state : u32,
};

fn searchCDF_0( start_3 : vec2<u32>,  step_0 : vec2<u32>,  count_0 : u32,  u_1 : f32) -> u32
{
    var _S762 : u32 = count_0 - u32(1);
    var low_1 : u32 = u32(0);
    var high_1 : u32 = _S762;
    loop
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        var _S763 : u32 = (low_1 + high_1) / u32(2);
        var _S764 : vec4<f32> = (textureLoad(environment_cdf, (start_3 + step_0 * vec2<u32>(_S763)), 0));
        var _S765 : bool = (_S764.x) > u_1;
        if(_S765)
        {
            high_1 = _S763;
        }
        else
        {
            var _S766 : u32 = _S763 + u32(1);
            low_1 = _S766;
        }
    }
    return low_1;
}

fn SkySample_x24init_0( dir_9 : vec3<f32>,  radiance_2 : vec3<f32>,  color_2 : vec3<f32>,  random_state_6 : u32) -> SkySample
{
    var _S767 : SkySample;
    _S767.dir = dir_9;
    _S767.radiance = radiance_2;
    _S767.color = color_2;
    _S767.random_state = random_state_6;
    return _S767;
}

fn skyRadiance_0( origin_6 : vec3<f32>,  surface_3 : Surface,  is_inside_3 : bool,  dir_10 : vec3<f32>) -> vec3<f32>
{
    var _S768 : bool = wrongSide_0(is_inside_3, false, dir_10, surface_3.geometry_n);
    var _S769 : bool = is_inside_3 != _S768;
    var _S770 : vec3<f32> = (vec3<f32>(0) - surface_3.smooth_n);
    var _S771 : vec3<f32> = select(surface_3.smooth_n, _S770, _S769);
    var _S772 : Ray = Ray_x24init_0(origin_6 + vec3<f32>(surface_3.geometry_offset) * _S771, dir_10);
    var _S773 : vec3<f32> = (env_map_sample((dir_10)));
    var _S774 : vec3<f32> = (shadowTransmittance((_S772), (4.294967296e+09f)));
    return _S773 * _S774;
}

fn sampleSky_0( ray_1 : Ray,  surface_4 : Surface,  wavelength_7 : f32,  eta_2 : vec2<f32>,  is_inside_4 : bool,  init_random_state_1 : u32,  facets_4 : Facets) -> SkySample
{
    var _S775 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S776 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S777 : vec2<u32> = _S775 - _S776;
    var _S778 : vec2<f32> = drawPair(init_random_state_1, u32(6));
    var _S779 : vec2<f32> = drawPair(init_random_state_1, u32(7));
    var _S780 : u32 = _S777.x;
    var _S781 : u32 = searchCDF_0(vec2<u32>(_S780, u32(0)), vec2<u32>(u32(0), u32(1)), _S777.y, _S778.x);
    var _S782 : u32 = searchCDF_0(vec2<u32>(u32(0), _S781), _S776, _S780, _S778.y);
    var _S783 : vec2<f32> = (vec2<f32>(f32(_S782), f32(_S781)) + _S779) / vec2<f32>(_S777) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S784 : f32 = _S783.y;
    var _S785 : f32 = sin(_S784);
    var _S786 : f32 = _S783.x;
    var _S787 : vec3<f32> = skyFrame_0(vec3<f32>(_S785 * cos(_S786), cos(_S784), _S785 * sin(_S786)));
    var _S788 : f32 = environmentPdf_0(_S787);
    var _S789 : Material = pathMaterial(surface_4.material, wavelength_7);
    var terms_2 : array<vec3<f32>, i32(6)>;
    var pdfs_4 : array<f32, i32(6)>;
    var _S790 : vec3<f32> = skyLobes_0(ray_1.unit_direction, _S787, surface_4, _S789, eta_2, is_inside_4, facets_4, _S788, &(terms_2), &(pdfs_4));
    var _S791 : bool = !(_S788 > 0.0f);
    var _S792 : bool;
    if(_S791)
    {
        _S792 = true;
    }
    else
    {
        _S792 = (all((_S790 == vec3<f32>(0.0f))));
    }
    if(_S792)
    {
        var _S793 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S787, _S793, _S793, init_random_state_1);
    }
    var _S794 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_4, is_inside_4, _S787);
    return SkySample_x24init_0(_S787, _S794, _S790 * _S794, init_random_state_1);
}

fn safeDivide( a_5 : vec3<f32>,  b_1 : vec3<f32>) -> vec3<f32>
{
    var _S795 : vec3<f32> = a_5 / b_1;
    var _S796 : vec3<f32> = vec3<f32>(0.0f);
    var _S797 : vec3<bool> = b_1 == _S796;
    var _S798 : vec3<f32> = select(_S795, _S796, _S797);
    return _S798;
}

fn withEnd( r_1 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_10 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_1;
    var _S799 : u32 = (insertBits((r_1.path), (end_0), (u32(0)), (u32(5))));
    var _S800 : u32 = (insertBits((_S799), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S800;
    candidate_0.f = f_10;
    return candidate_0;
}

fn resamplingTarget( f_11 : vec3<f32>) -> f32
{
    var _S801 : f32 = rgb_to_greyscale(abs(f_11));
    return _S801;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_1 : vec3<f32>)
{
    var _S802 : f32 = resamplingTarget(weight_1);
    var _S803 : bool = _S802 > 0.0f;
    var _S804 : bool;
    if(_S803)
    {
        _S804 = _S802 < 3.00000000549775576e+38f;
    }
    else
    {
        _S804 = false;
    }
    var _S805 : bool = !_S804;
    if(_S805)
    {
        return;
    }
    var _S806 : f32 = (*sel_0).w_sum + _S802;
    (*sel_0).w_sum = _S806;
    var _S807 : vec3<f32> = (*sel_0).color + weight_1;
    (*sel_0).color = _S807;
    var _S808 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S808.state;
    var _S809 : bool = (_S808.value * (*sel_0).w_sum) <= _S802;
    if(_S809)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn environmentMapped_0() -> bool
{
    var _S810 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S810 > vec2<u32>(u32(1)))));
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

fn SampleBSDF_x24init_0( unit_direction_1 : vec3<f32>,  throughput_0 : vec3<f32>,  random_state_7 : u32,  refracted_3 : bool,  lobe_1 : u32,  pdf_4 : f32) -> SampleBSDF
{
    var _S811 : SampleBSDF;
    _S811.unit_direction = unit_direction_1;
    _S811.throughput = throughput_0;
    _S811.random_state = random_state_7;
    _S811.refracted = refracted_3;
    _S811.lobe = lobe_1;
    _S811.pdf = pdf_4;
    return _S811;
}

fn sheenVelvetSample( v_10 : vec3<f32>,  n_i_8 : vec3<f32>,  n_i_dot_v_3 : f32,  material_23 : Material,  w_13 : Weights,  random_state_8 : u32) -> SampleBSDF
{
    var _S812 : vec2<f32> = drawPair(random_state_8, u32(3));
    var _S813 : f32 = _S812.x;
    var _S814 : f32 = sqrt(max(0.0f, 1.0f - _S813 * _S813));
    var _S815 : f32 = 6.28318548202514648f * _S812.y;
    var _S816 : vec3<f32> = tangentToWorld(vec3<f32>(_S814 * cos(_S815), _S813, _S814 * sin(_S815)), n_i_8);
    var _S817 : vec3<f32> = sheenVelvetBSDF(_S816, v_10, n_i_8, material_23, w_13);
    var _S818 : f32 = sheenVelvetPDF(_S813, n_i_dot_v_3, w_13);
    return SampleBSDF_x24init_0(_S816, _S817, random_state_8, false, u32(4), _S818);
}

fn coatSample( in_dir_8 : vec3<f32>,  v_11 : vec3<f32>,  coat_h_4 : vec3<f32>,  coat_frame_5 : CoatFrame,  w_14 : Weights,  random_state_9 : u32) -> SampleBSDF
{
    var _S819 : vec3<f32> = (normalize((reflect(in_dir_8, coat_h_4))));
    var _S820 : vec3<f32> = coatBSDF(w_14);
    var _S821 : f32 = coatPDF(v_11, coat_h_4, coat_frame_5, w_14);
    return SampleBSDF_x24init_0(_S819, _S820, random_state_9, false, u32(5), _S821);
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S822 : f32 = sqrt(random_1_0);
    var _S823 : f32 = 6.28318548202514648f * random_2_0;
    var _S824 : f32 = _S822 * cos(_S823);
    var _S825 : f32 = _S822 * sin(_S823);
    var _S826 : f32 = sqrt(max(0.0f, 1.0f - _S824 * _S824 - _S825 * _S825));
    return vec3<f32>(_S824, _S826, _S825);
}

fn diffuseSample( u_2 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_4 : f32,  material_24 : Material,  w_15 : Weights,  random_state_10 : u32) -> SampleBSDF
{
    var _S827 : vec2<f32> = drawPair(random_state_10, u32(3));
    var _S828 : vec3<f32> = sampleCosWeightedHemisphere(_S827.x, _S827.y);
    var _S829 : f32 = translucentShare(material_24);
    var _S830 : bool = u_2 < (w_15.p_diffuse * _S829);
    var _S831 : f32 = _S828.y;
    var _S832 : f32 = - _S831;
    var _S833 : f32 = select(_S831, _S832, _S830);
    var _S834 : vec3<f32> = tangentToWorld(vec3<f32>(_S828.x, _S833, _S828.z), n_i_9);
    var _S835 : vec3<f32> = diffuseBSDF(_S834, n_i_9, material_24, w_15);
    var _S836 : f32 = diffusePDF(_S833, n_i_dot_v_4, material_24, w_15);
    return SampleBSDF_x24init_0(_S834, _S835, random_state_10, _S830, u32(0), _S836);
}

fn refractSample( ggx_n_1 : vec3<f32>,  n_i_10 : vec3<f32>,  alpha_7 : f32,  frame_5 : AnisotropicFrame,  material_25 : Material,  w_16 : Weights,  pdf_h_3 : f32,  eta_i_7 : f32,  eta_o_6 : f32,  random_state_11 : u32) -> SampleBSDF
{
    var _S837 : f32 = maskingG1(w_16.refracted, n_i_10, -1.0f, alpha_7, frame_5);
    var _S838 : vec3<f32> = refractBSDF(_S837, material_25, w_16);
    var _S839 : f32 = refractPDF(dot(w_16.refracted, ggx_n_1), pdf_h_3, w_16, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_16.refracted, _S838, random_state_11, true, u32(1), _S839);
}

fn reflectSample( in_dir_9 : vec3<f32>,  ggx_n_2 : vec3<f32>,  n_i_11 : vec3<f32>,  alpha_8 : f32,  frame_6 : AnisotropicFrame,  w_17 : Weights,  pdf_h_4 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S840 : vec3<f32> = (normalize((reflect(in_dir_9, ggx_n_2))));
    var _S841 : f32 = maskingG1(_S840, n_i_11, 1.0f, alpha_8, frame_6);
    var _S842 : vec3<f32> = reflectBSDF(_S841, w_17);
    var _S843 : f32 = reflectPDF(pdf_h_4, w_17);
    return SampleBSDF_x24init_0(_S840, _S842, random_state_12, false, u32(2), _S843);
}

fn sampleBSDF( in_dir_10 : vec3<f32>,  n_9 : vec3<f32>,  material_26 : Material,  eta_i_8 : f32,  eta_o_7 : f32,  facets_5 : Facets,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var _S844 : vec3<f32> = ((-(in_dir_10)));
    var _S845 : f32 = dot(n_9, _S844);
    var _S846 : f32 = (sign((_S845)));
    var n_i_12 : vec3<f32> = n_9 * vec3<f32>(_S846);
    var _S847 : f32 = abs(_S845);
    var _S848 : f32 = material_26.roughness;
    var _S849 : f32 = _S848 * _S848;
    var _S850 : AnisotropicFrame = anisotropicFrame(material_26, n_i_12);
    var _S851 : SheenProfile = sheenProfile(_S844, n_i_12, material_26);
    var _S852 : CoatFrame = coatFrame(material_26, n_i_12);
    var _S853 : vec3<f32> = coatSeries(_S852, material_26);
    var _S854 : Weights = lobeWeights(in_dir_10, _S844, n_i_12, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S850, _S851, _S852, _S853, material_26, eta_i_8, eta_o_7);
    var _S855 : Random = draw(random_init_0, u32(2));
    var _S856 : bool = (_S855.value) < (_S854.p_sheen_velvet);
    if(_S856)
    {
        var _S857 : SampleBSDF = sheenVelvetSample(_S844, n_i_12, _S847, material_26, _S854, _S855.state);
        return _S857;
    }
    var _S858 : f32 = _S855.value - _S854.p_sheen_velvet;
    var _S859 : bool = _S858 < (_S854.p_coat);
    if(_S859)
    {
        var _S860 : SampleBSDF = coatSample(in_dir_10, _S844, facets_5.coat_h, _S852, _S854, _S855.state);
        return _S860;
    }
    var _S861 : f32 = _S858 - _S854.p_coat;
    var _S862 : bool = _S861 < (_S854.p_diffuse);
    if(_S862)
    {
        var _S863 : SampleBSDF = diffuseSample(_S861, n_i_12, _S847, material_26, _S854, _S855.state);
        return _S863;
    }
    var _S864 : f32 = vndfPDF(_S844, facets_5.h, n_i_12, _S847, _S849, _S850, _S854.v_dot_h);
    var _S865 : bool = _S861 < (_S854.p_diffuse + _S854.p_refract);
    if(_S865)
    {
        var _S866 : SampleBSDF = refractSample(facets_5.h, n_i_12, _S849, _S850, material_26, _S854, _S864, eta_i_8, eta_o_7, _S855.state);
        return _S866;
    }
    var _S867 : SampleBSDF = reflectSample(in_dir_10, facets_5.h, n_i_12, _S849, _S850, _S854, _S864, _S855.state);
    return _S867;
}

fn refractedHalf( in_dir_11 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_10 : vec3<f32>,  eta_i_9 : f32,  eta_o_8 : f32) -> vec3<f32>
{
    var _S868 : vec3<f32> = ((-(in_dir_11)));
    var _S869 : vec3<f32> = ((-(vec3<f32>(eta_i_9) * _S868 + vec3<f32>(eta_o_8) * out_dir_2)));
    var _S870 : vec3<f32> = (normalize((_S869)));
    var _S871 : f32 = (sign((dot(n_10, _S868))));
    var _S872 : f32 = (sign((dot(_S869, n_10 * vec3<f32>(_S871)))));
    return _S870 * vec3<f32>(_S872);
}

fn escapeWeight_0( pdf_5 : f32,  dir_11 : vec3<f32>) -> f32
{
    var _S873 : bool = pdf_5 <= 0.0f;
    var _S874 : bool;
    if(_S873)
    {
        _S874 = true;
    }
    else
    {
        var _S875 : bool = environmentMapped_0();
        _S874 = !_S875;
    }
    if(_S874)
    {
        return 1.0f;
    }
    var _S876 : f32 = environmentPdf_0(dir_11);
    return pdf_5 / (pdf_5 + _S876);
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S877 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S877.x, max(_S877.y, _S877.z)), 0.0f, 1.0f);
}

fn environment_0( dir_12 : vec3<f32>) -> vec3<f32>
{
    var _S878 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S879 : bool = (all((_S878 > vec2<u32>(u32(1)))));
    if(_S879)
    {
        var _S880 : vec3<f32> = (env_map_sample((dir_12)));
        return _S880;
    }
    var _S881 : vec3<f32> = (uniforms_float.ambient);
    return _S881;
}

fn escape_0( r_2 : Reservoir,  replay_0 : bool,  stop_0 : u32,  rc_1 : u32,  end_1 : u32,  end_type_1 : u32,  scale_1 : f32,  strata_0 : u32,  chain_0 : Reservoir,  chain_throughput_0 : vec3<f32>,  b_2 : u32,  ray_2 : Ray,  throughput_2 : vec3<f32>,  density_2 : f32,  prev_0 : Vertex,  nee_vertex_0 : NEEVertex,  sky_pdf_0 : f32,  spectral_weight_0 : vec3<f32>,  wavelength_8 : f32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S882 : Shift = Shift_x24init_0(vec3<f32>(0.0f), 0.0f);
    var _S883 : bool = !nee_vertex_0.none;
    var _S884 : f32 = select(0.0f, sky_pdf_0, _S883);
    var _S885 : f32 = escapeWeight_0(_S884, ray_2.unit_direction);
    var _S886 : vec3<f32> = environment_0(ray_2.unit_direction);
    var _S887 : vec3<f32> = pathColor(throughput_2 * _S886, spectral_weight_0, wavelength_8);
    if(replay_0)
    {
        var _S888 : bool = b_2 == stop_0;
        var _S889 : bool;
        if(_S888)
        {
            _S889 = rc_1 == u32(3);
        }
        else
        {
            _S889 = false;
        }
        if(_S889)
        {
            return Shift_x24init_0(_S887 * vec3<f32>(_S885) / vec3<f32>(r_2.jac), density_2 / r_2.jac);
        }
        var _S890 : bool = rc_1 == u32(0);
        if(_S890)
        {
            _S889 = end_type_1 == u32(3);
        }
        else
        {
            _S889 = false;
        }
        if(_S889)
        {
            _S889 = b_2 == end_1;
        }
        else
        {
            _S889 = false;
        }
        if(_S889)
        {
            _S889 = !prev_0.rough;
        }
        else
        {
            _S889 = false;
        }
        if(_S889)
        {
            return Shift_x24init_0(_S887 * vec3<f32>(_S885), 1.0f);
        }
        return _S882;
    }
    var candidate_2 : Reservoir = chain_0;
    var _S891 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
    var _S892 : bool = _S891 == u32(1);
    if(_S892)
    {
        var _S893 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
        var _S894 : bool = _S893 == b_2;
        var _S895 : f32 = select(_S885, 1.0f, _S894);
        var _S896 : vec3<f32> = safeDivide(_S887 * vec3<f32>(_S895), chain_throughput_0);
        candidate_2.radiance = _S896;
    }
    else
    {
        if(prev_0.rough)
        {
            var _S897 : u32 = (insertBits((strata_0), (b_2 + u32(1)), (u32(5)), (u32(5))));
            var _S898 : u32 = (insertBits((_S897), (u32(3)), (u32(10)), (u32(2))));
            var _S899 : u32 = (insertBits((_S898), (prev_0.lobe), (u32(15)), (u32(3))));
            var _S900 : u32 = select(u32(0), u32(1), prev_0.inside);
            var _S901 : u32 = (insertBits((_S899), (_S900), (u32(22)), (u32(1))));
            candidate_2.path = _S901;
            candidate_2.jac = prev_0.pdf;
            candidate_2.dir = ray_2.unit_direction;
        }
    }
    var _S902 : vec3<f32> = _S887 * vec3<f32>(_S885);
    var _S903 : Reservoir = withEnd(candidate_2, u32(3), b_2, _S902);
    offer(&((*sel_1)), _S903, _S902 * vec3<f32>(scale_1) / vec3<f32>(density_2));
    return _S882;
}

fn walk_0( dom_0 : Domain,  r_3 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_2 : ptr<function, Selection>) -> Shift
{
    var _S904 : vec3<f32> = vec3<f32>(0.0f);
    var _S905 : Shift = Shift_x24init_0(_S904, 0.0f);
    var _S906 : u32 = (extractBits((r_3.path), (u32(0)), (u32(5))));
    var _S907 : u32 = (extractBits((r_3.path), (u32(5)), (u32(5))));
    var _S908 : u32 = (extractBits((r_3.path), (u32(10)), (u32(2))));
    var _S909 : u32 = (extractBits((r_3.path), (u32(12)), (u32(3))));
    var is_inside_5 : bool;
    if(replay_1)
    {
        var _S910 : bool = _S909 >= u32(3);
        var _S911 : u32 = select(u32(0), u32(1), _S910);
        var _S912 : u32 = _S906 + _S911;
        var _S913 : u32 = (uniforms_uint.max_bounces);
        is_inside_5 = _S912 > _S913;
    }
    else
    {
        is_inside_5 = false;
    }
    if(is_inside_5)
    {
        return _S905;
    }
    var _S914 : u32 = _S907 - u32(1);
    var _S915 : bool = _S909 == u32(3);
    var _S916 : u32 = select(u32(0), u32(1), _S915);
    var _S917 : u32 = _S906 + _S916;
    var _S918 : bool = _S908 == u32(0);
    var _S919 : u32 = select(_S914, _S917, _S918);
    var _S920 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((r_3.rc.zw))), r_3.rc.x, r_3.rc.y, u32(0), 0.0f);
    var _S921 : vec3<f32> = (normalize((dom_0.x1 - dom_0.x0)));
    var _S922 : Ray = Ray_x24init_0(dom_0.x1, _S921);
    var ray_3 : Ray = _S922;
    var hit_1 : Hit = dom_0.hit;
    var _S923 : vec3<f32> = vec3<f32>(1.0f);
    var _S924 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S904, _S904, _S904);
    var nee_vertex_1 : NEEVertex = _S924;
    var _S925 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_1 : Vertex = _S925;
    var _S926 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S904, 0.0f, vec4<u32>(u32(0)), _S904, _S904);
    var chain_1 : Reservoir = _S926;
    chain_1.seed = r_3.seed;
    var _S927 : u32 = (extractBits((r_3.path), (u32(24)), (u32(8))));
    var _S928 : u32 = (insertBits((u32(0)), (_S927), (u32(24)), (u32(8))));
    chain_1.path = _S928;
    is_inside_5 = false;
    var wavelength_9 : f32 = 0.0f;
    var threshold_0 : f32 = 0.0f;
    var spectral_weight_1 : vec3<f32> = _S923;
    var chain_throughput_1 : vec3<f32> = _S904;
    var reconnection_0 : vec3<f32> = _S904;
    var b_3 : u32 = u32(0);
    var throughput_3 : vec3<f32> = _S923;
    var scatter_in_0 : vec3<f32> = _S904;
    var extinction_in_0 : vec3<f32> = _S904;
    var density_3 : f32 = 1.0f;
    var sky_pdf_1 : f32 = 0.0f;
    loop
    {
        var _S929 : bool = (hit_1.is_point_light) == u32(1);
        var _S930 : bool;
        if(replay_1)
        {
            _S930 = _S908 == u32(1);
        }
        else
        {
            _S930 = false;
        }
        var _S931 : bool;
        if(_S930)
        {
            _S931 = b_3 == _S907;
        }
        else
        {
            _S931 = false;
        }
        var _S932 : bool;
        if(_S931)
        {
            var _S933 : bool = (hit_1.instance_index) != (_S920.instance_index);
            if(_S933)
            {
                _S932 = true;
            }
            else
            {
                _S932 = (hit_1.triangle_index) != (_S920.triangle_index);
            }
        }
        else
        {
            _S932 = false;
        }
        if(_S932)
        {
            return _S905;
        }
        var _S934 : Surface = Surface_x24init_0(_S904, _S904, 0.0f, Material_x24init_0(_S904, _S904, 0.0f, 0.0f, 0.0f, 0.0f, _S904, _S923, 1.0f, _S904, _S904, 0.5f, 0.0f, 0.0f, _S904, 0.0f, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S923, _S904), false, u32(0));
        var _S935 : bool = !_S929;
        var scatter_0 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_4 : vec3<f32>;
        var surface_5 : Surface;
        if(_S935)
        {
            var _S936 : u32 = noiseAddress(r_3.seed, b_3);
            var _S937 : Surface = (surfaceAt((hit_1), (ray_3.origin), (_S936)));
            var surface_6 : Surface = facingRay_0(_S937, ray_3.unit_direction);
            if(is_inside_5)
            {
                var _S938 : f32 = hit_1.distance;
                var _S939 : f32 = upsample(surface_6.material.absorption, wavelength_9);
                var _S940 : vec3<f32> = vec3<f32>(_S939);
                var _S941 : bool = wavelength_9 > 0.0f;
                var _S942 : vec3<f32> = select(surface_6.material.absorption, _S940, _S941);
                var _S943 : vec3<f32> = beerLambert(_S938, _S942);
                var _S944 : vec3<f32> = throughput_3 * _S943;
                front_n_0 = _S944;
            }
            else
            {
                front_n_0 = throughput_3;
            }
            var _S945 : bool = !surface_6.skip;
            var geometry_density_1 : f32 = abs(dot(surface_6.geometry_n, ray_3.unit_direction)) / (hit_1.distance * hit_1.distance);
            var _S946 : bool = b_3 == u32(0);
            if(_S946)
            {
                var _S947 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S947;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S948 : vec3<f32> = front_n_0;
            var _S949 : f32 = geometry_density_0;
            scatter_0 = _S945;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S949;
            surface_5 = surface_6;
            front_n_0 = _S937.smooth_n;
            throughput_4 = _S948;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            surface_5 = _S934;
            front_n_0 = _S904;
            throughput_4 = throughput_3;
        }
        var _S950 : bool;
        if(scatter_0)
        {
            _S950 = prev_1.rough;
        }
        else
        {
            _S950 = false;
        }
        var _S951 : bool;
        if(_S950)
        {
            _S951 = (prev_1.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S951 = false;
        }
        var _S952 : Surface = surface_5;
        var _S953 : f32 = dot(surface_5.smooth_n, (vec3<f32>(0) - ray_3.unit_direction));
        var _S954 : bool = ((true));
        var _S955 : bool;
        if(_S954)
        {
            _S955 = wavelength_9 == 0.0f;
        }
        else
        {
            _S955 = false;
        }
        var _S956 : bool;
        if(_S955)
        {
            _S956 = scatter_0;
        }
        else
        {
            _S956 = false;
        }
        var _S957 : bool;
        if(_S956)
        {
            var _S958 : bool = dispersive(surface_5.material);
            _S957 = _S958;
        }
        else
        {
            _S957 = false;
        }
        var throughput_5 : vec3<f32>;
        if(_S957)
        {
            var _S959 : u32 = stream(r_3.seed, u32(512));
            var _S960 : Random = pcg(_S959);
            var _S961 : u32 = (extractBits((r_3.path), (u32(25)), (u32(7))));
            var _S962 : f32 = (f32(_S961) + _S960.value) / 128.0f;
            var _S963 : u32 = (extractBits((r_3.path), (u32(24)), (u32(1))));
            var _S964 : bool = _S963 == u32(1);
            var _S965 : f32 = select(_S960.value, _S962, _S964);
            var _S966 : vec2<f32> = sampleWavelength(_S965);
            var wavelength_10 : f32 = _S966.x;
            var _S967 : vec3<f32> = wavelengthWeights(wavelength_10);
            var _S968 : vec3<f32> = _S967 / vec3<f32>(_S966.y);
            var _S969 : f32 = upsample(throughput_4, wavelength_10);
            var _S970 : vec3<f32> = vec3<f32>(_S969);
            var _S971 : f32 = upsample(scatter_in_0, wavelength_10);
            var _S972 : vec3<f32> = vec3<f32>(_S971);
            var _S973 : f32 = upsample(extinction_in_0, wavelength_10);
            var _S974 : vec3<f32> = vec3<f32>(_S973);
            wavelength_9 = wavelength_10;
            spectral_weight_1 = _S968;
            throughput_5 = _S970;
            scatter_in_0 = _S972;
            extinction_in_0 = _S974;
        }
        else
        {
            throughput_5 = throughput_4;
        }
        var _S975 : Material = pathMaterial(surface_5.material, wavelength_9);
        var _S976 : vec2<f32> = wavelengthEta(_S975, _S953, wavelength_9);
        var _S977 : Surface = surface_5;
        var _S978 : Facets = drawFacets(ray_3.unit_direction, _S952.smooth_n, _S975, surface_5.random_state);
        var _S979 : bool;
        if(scatter_0)
        {
            var _S980 : u32 = (uniforms_uint.max_bounces);
            var _S981 : bool = b_3 >= _S980;
            if(_S981)
            {
                _S979 = true;
            }
            else
            {
                var _S982 : bool = neeDecision(_S975, _S953, _S976.x, _S976.y);
                _S979 = _S982;
            }
        }
        else
        {
            _S979 = false;
        }
        var _S983 : bool = isTranslucent_0(_S975);
        var _S984 : vec3<f32> = emitted_0(_S975.emissive, ray_3.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S929)
        {
            var _S985 : vec3<f32> = (calculatePointLightContrib((hit_1.instance_index)));
            emission_0 = _S985;
        }
        else
        {
            emission_0 = _S984;
        }
        var _S986 : bool = !replay_1;
        var _S987 : bool;
        if(_S986)
        {
            _S987 = true;
        }
        else
        {
            _S987 = b_3 >= _S919;
        }
        var _S988 : bool;
        if(_S987)
        {
            var _S989 : f32 = rgb_to_greyscale(emission_0);
            _S988 = _S989 > 0.0f;
        }
        else
        {
            _S988 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S988)
        {
            var _S990 : f32 = emissionWeight_0(nee_vertex_1, hit_1, ray_3.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S990);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S991 : bool;
        if(replay_1)
        {
            _S991 = _S908 == u32(1);
        }
        else
        {
            _S991 = false;
        }
        var _S992 : bool;
        if(_S991)
        {
            _S992 = b_3 > _S907;
        }
        else
        {
            _S992 = false;
        }
        var _S993 : bool;
        if(_S992)
        {
            _S993 = b_3 == _S906;
        }
        else
        {
            _S993 = false;
        }
        var _S994 : bool;
        if(_S993)
        {
            var _S995 : bool = _S909 == u32(1);
            if(_S995)
            {
                _S994 = true;
            }
            else
            {
                _S994 = _S909 == u32(2);
            }
        }
        else
        {
            _S994 = false;
        }
        if(_S994)
        {
            var _S996 : bool = _S929 != (_S909 == u32(2));
            if(_S996)
            {
                return _S905;
            }
            var _S997 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S997 / vec3<f32>(r_3.jac), density_3 / r_3.jac);
        }
        var _S998 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
        var _S999 : bool = _S998 == u32(1);
        var here_0 : Reservoir = chain_1;
        var _S1000 : u32 = (insertBits((_S928), (b_3), (u32(5)), (u32(5))));
        var _S1001 : u32 = (insertBits((_S1000), (u32(1)), (u32(10)), (u32(2))));
        var _S1002 : u32 = (insertBits((_S1001), (prev_1.lobe), (u32(15)), (u32(3))));
        var _S1003 : bool = prev_1.inside;
        var _S1004 : u32 = select(u32(0), u32(1), _S1003);
        var _S1005 : u32 = (insertBits((_S1002), (_S1004), (u32(22)), (u32(1))));
        here_0.path = _S1005;
        var _S1006 : u32 = here_0.path;
        var _S1007 : bool = wavelength_9 > 0.0f;
        var _S1008 : u32 = select(u32(0), u32(1), _S1007);
        var _S1009 : u32 = (insertBits((_S1006), (_S1008), (u32(23)), (u32(1))));
        here_0.path = _S1009;
        var _S1010 : f32 = prev_1.pdf * geometry_density_0;
        here_0.jac = _S1010;
        var _S1011 : vec4<u32> = vec4<u32>(hit_1.instance_index, hit_1.triangle_index, (bitcast<vec2<u32>>((hit_1.uv))));
        here_0.rc = _S1011;
        var _S1012 : bool;
        if(replay_1)
        {
            _S1012 = _S908 == u32(1);
        }
        else
        {
            _S1012 = false;
        }
        var _S1013 : bool;
        if(_S1012)
        {
            _S1013 = b_3 == _S907;
        }
        else
        {
            _S1013 = false;
        }
        var _S1014 : bool = b_3 == _S919;
        var _S1015 : bool;
        if(_S1014)
        {
            var _S1016 : bool = !scatter_0;
            if(_S1016)
            {
                _S1015 = true;
            }
            else
            {
                var _S1017 : bool = _S908 != u32(1);
                if(_S1017)
                {
                    _S1015 = _S908 != u32(3);
                }
                else
                {
                    _S1015 = false;
                }
            }
        }
        else
        {
            _S1015 = false;
        }
        var _S1018 : bool;
        if(_S1015)
        {
            _S1018 = _S908 == u32(2);
        }
        else
        {
            _S1018 = false;
        }
        var _S1019 : bool;
        if(_S1018)
        {
            _S1019 = !_S951;
        }
        else
        {
            _S1019 = false;
        }
        var _S1020 : bool;
        if(_S1019)
        {
            _S1020 = _S909 != u32(4);
        }
        else
        {
            _S1020 = false;
        }
        var _S1021 : bool = _S907 == _S906;
        var _S1022 : bool;
        if(_S1021)
        {
            _S1022 = _S909 == u32(0);
        }
        else
        {
            _S1022 = false;
        }
        var _S1023 : bool;
        if(_S1022)
        {
            _S1023 = (hit_1.instance_index) == (_S920.instance_index);
        }
        else
        {
            _S1023 = false;
        }
        var _S1024 : bool;
        if(_S1023)
        {
            _S1024 = (hit_1.triangle_index) == (_S920.triangle_index);
        }
        else
        {
            _S1024 = false;
        }
        var _S1025 : bool;
        if(_S1024)
        {
            _S1025 = _S951;
        }
        else
        {
            _S1025 = false;
        }
        var _S1026 : bool = select(_S1020, _S1025, _S1013);
        var _S1027 : bool;
        if(_S979)
        {
            _S1027 = select(scatter_0, _S1026, replay_1);
        }
        else
        {
            _S1027 = false;
        }
        var _S1028 : TreeSample = TreeSample_x24init_0(_S904, _S904, 0.0f, u32(0));
        var lit_0 : vec3<f32>;
        var light_1 : TreeSample;
        if(_S1027)
        {
            var _S1029 : Surface = surface_5;
            var _S1030 : u32 = noiseAddress(r_3.seed, b_3);
            var _S1031 : TreeSample = sampleLightTree_0(ray_3.origin, _S952.smooth_n, surface_5.geometry_n, surface_5.geometry_offset, _S983, _S1030);
            var _S1032 : bool = (any(((_S1031.radiance) != _S904)));
            if(_S1032)
            {
                var _S1033 : f32 = _S976.x;
                var _S1034 : f32 = _S976.y;
                var _S1035 : u32 = (uniforms_uint.max_bounces);
                var _S1036 : vec3<f32> = lightBSDF_0(ray_3.unit_direction, _S1031, _S952.smooth_n, _S1029.geometry_n, _S975, _S1033, _S1034, b_3 < _S1035, _S978);
                lit_0 = _S1036;
            }
            else
            {
                lit_0 = _S904;
            }
            light_1 = _S1031;
        }
        else
        {
            light_1 = _S1028;
            lit_0 = _S904;
        }
        var _S1037 : bool;
        var wrong_side_0 : bool;
        var refracted_4 : bool;
        var _S1038 : bool;
        var _S1039 : bool;
        var density_4 : f32;
        var throughput_6 : vec3<f32>;
        if(_S1013)
        {
            var _S1040 : bool = !_S951;
            if(_S1040)
            {
                return _S905;
            }
            var _S1041 : u32 = (extractBits((r_3.path), (u32(23)), (u32(1))));
            var _S1042 : bool = _S1007 != (_S1041 == u32(1));
            if(_S1042)
            {
                return _S905;
            }
            var throughput_7 : vec3<f32> = throughput_5 * vec3<f32>(geometry_density_0);
            var density_5 : f32 = density_3 * geometry_density_0;
            if(_S1021)
            {
                _S1037 = _S909 == u32(1);
            }
            else
            {
                _S1037 = false;
            }
            if(_S1037)
            {
                var _S1043 : vec3<f32> = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1043 / vec3<f32>(r_3.jac), density_5 / r_3.jac);
            }
            if(_S1021)
            {
                wrong_side_0 = _S909 == u32(0);
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S1044 : bool = !_S979;
                if(_S1044)
                {
                    is_inside_5 = true;
                }
                else
                {
                    var _S1045 : f32 = rgb_to_greyscale(light_1.radiance);
                    is_inside_5 = !(_S1045 > 0.0f);
                }
                if(is_inside_5)
                {
                    return _S905;
                }
                var _S1046 : vec3<f32> = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1046 / vec3<f32>(r_3.jac), density_5 / r_3.jac);
            }
            if(_S1021)
            {
                refracted_4 = _S909 == u32(4);
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                var _S1047 : bool = !_S979;
                if(_S1047)
                {
                    return _S905;
                }
                var _S1048 : f32 = environmentPdf_0(r_3.dir);
                var _S1049 : vec3<f32> = skyBSDF(ray_3.unit_direction, r_3.dir, surface_5, _S975, _S976, is_inside_5, _S978, _S1048);
                var _S1050 : vec3<f32> = pathColor(throughput_7 * _S1049 * r_3.radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1050 / vec3<f32>(r_3.jac), density_5 / r_3.jac);
            }
            var _S1051 : u32 = (extractBits((r_3.path), (u32(21)), (u32(1))));
            var _S1052 : bool = _S979 != (_S1051 == u32(1));
            if(_S1052)
            {
                return _S905;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1037 = _S1014;
            }
            else
            {
                _S1037 = false;
            }
            if(_S1037)
            {
                var _S1053 : bool = !scatter_0;
                if(_S1053)
                {
                    wrong_side_0 = true;
                }
                else
                {
                    var _S1054 : bool = _S908 != u32(1);
                    if(_S1054)
                    {
                        wrong_side_0 = _S908 != u32(3);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                }
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S1055 : bool = _S908 == u32(2);
                if(_S1055)
                {
                    _S930 = _S979;
                }
                else
                {
                    _S930 = false;
                }
                if(_S930)
                {
                    _S930 = !_S951;
                }
                else
                {
                    _S930 = false;
                }
                if(_S930)
                {
                    _S930 = _S909 == u32(4);
                }
                else
                {
                    _S930 = false;
                }
                if(_S930)
                {
                    var _S1056 : u32 = noiseAddress(r_3.seed, b_3);
                    var _S1057 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S976, is_inside_5, _S1056, _S978);
                    var _S1058 : vec3<f32> = pathColor(throughput_5 * _S1057.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1058, 1.0f);
                }
                if(_S1055)
                {
                    is_inside_5 = _S979;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S951;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1059 : f32 = rgb_to_greyscale(light_1.radiance);
                    var _S1060 : bool = !(_S1059 > 0.0f);
                    if(_S1060)
                    {
                        return _S905;
                    }
                    var _S1061 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1061, 1.0f);
                }
                if(_S918)
                {
                    is_inside_5 = _S909 == u32(2);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = _S929;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1062 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1062, 1.0f);
                }
                if(_S918)
                {
                    is_inside_5 = _S909 == u32(1);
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
                    is_inside_5 = !_S951;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1063 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1063, 1.0f);
                }
                return _S905;
            }
            else
            {
                if(_S986)
                {
                    refracted_4 = scatter_0;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    var _S1064 : bool = b_3 > u32(0);
                    if(_S1064)
                    {
                        var candidate_3 : Reservoir = chain_1;
                        if(_S999)
                        {
                            var _S1065 : vec3<f32> = safeDivide(throughput_5 * emission_1, chain_throughput_1);
                            candidate_3.radiance = _S1065;
                        }
                        else
                        {
                            if(_S951)
                            {
                                candidate_3 = here_0;
                            }
                        }
                        var _S1066 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                        var _S1067 : Reservoir = withEnd(candidate_3, u32(1), b_3, _S1066);
                        offer(&((*sel_2)), _S1067, _S1066 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S979)
                    {
                        var _S1068 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                        var candidate_4 : Reservoir = chain_1;
                        if(_S999)
                        {
                            var _S1069 : vec3<f32> = safeDivide(_S1068, chain_throughput_1);
                            candidate_4.radiance = _S1069;
                        }
                        else
                        {
                            if(_S951)
                            {
                                candidate_4 = here_0;
                                var _S1070 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S1070;
                                candidate_4.dir = light_1.dir;
                                candidate_4.radiance = light_1.radiance;
                            }
                            else
                            {
                                var _S1071 : u32 = (insertBits((_S928), (b_3 + u32(1)), (u32(5)), (u32(5))));
                                var _S1072 : u32 = (insertBits((_S1071), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S1072;
                            }
                        }
                        var _S1073 : Reservoir = withEnd(candidate_4, u32(0), b_3, _S1068);
                        offer(&((*sel_2)), _S1073, _S1068 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S979)
                    {
                        var _S1074 : bool = environmentMapped_0();
                        _S1038 = _S1074;
                    }
                    else
                    {
                        _S1038 = false;
                    }
                    if(_S1038)
                    {
                        var _S1075 : u32 = (uniforms_uint.max_bounces);
                        _S1039 = b_3 < _S1075;
                    }
                    else
                    {
                        _S1039 = false;
                    }
                    if(_S1039)
                    {
                        var _S1076 : u32 = noiseAddress(r_3.seed, b_3);
                        var _S1077 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S976, is_inside_5, _S1076, _S978);
                        var _S1078 : vec3<f32> = pathColor(throughput_5 * _S1077.color, spectral_weight_1, wavelength_9);
                        var candidate_5 : Reservoir = chain_1;
                        if(_S999)
                        {
                            var _S1079 : vec3<f32> = safeDivide(_S1078, chain_throughput_1);
                            candidate_5.radiance = _S1079;
                        }
                        else
                        {
                            if(_S951)
                            {
                                candidate_5 = here_0;
                                var _S1080 : u32 = (insertBits((candidate_5.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_5.path = _S1080;
                                candidate_5.dir = _S1077.dir;
                                candidate_5.radiance = _S1077.radiance;
                            }
                            else
                            {
                                var _S1081 : u32 = (insertBits((_S928), (b_3 + u32(1)), (u32(5)), (u32(5))));
                                var _S1082 : u32 = (insertBits((_S1081), (u32(2)), (u32(10)), (u32(2))));
                                candidate_5.path = _S1082;
                            }
                        }
                        var _S1083 : Reservoir = withEnd(candidate_5, u32(4), b_3, _S1078);
                        offer(&((*sel_2)), _S1083, _S1078 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_3;
        }
        var _S1084 : bool;
        var _S1085 : bool;
        var straight_0 : bool;
        var _S1086 : bool;
        var _S1087 : bool;
        var density_6 : f32;
        var survival_probability_0 : f32;
        if(scatter_0)
        {
            if(replay_1)
            {
                _S1037 = _S1014;
            }
            else
            {
                _S1037 = false;
            }
            var _S1088 : u32 = (extractBits((r_3.path), (u32(15)), (u32(3))));
            var _S1089 : u32 = (extractBits((r_3.path), (u32(18)), (u32(3))));
            var _S1090 : u32 = select(_S1088, _S1089, _S1013);
            var refracted_5 : bool = _S1090 == u32(1);
            var _S1091 : SampleBSDF = SampleBSDF_x24init_0(_S904, _S904, u32(0), false, u32(0), 0.0f);
            var lobe_2 : SampleBSDF = _S1091;
            var dir_13 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            var lobe_index_0 : u32;
            if(_S1037)
            {
                var _S1092 : u32 = (extractBits((r_3.path), (u32(22)), (u32(1))));
                var _S1093 : bool = is_inside_5 != (_S1092 == u32(1));
                if(_S1093)
                {
                    return _S905;
                }
                var _S1094 : bool = _S908 == u32(1);
                if(_S1094)
                {
                    var _S1095 : vec3<f32> = (hitPosition((_S920)));
                    dir_13 = _S1095;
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
                    var _S1096 : bool = isTranslucent_0(_S975);
                    if(_S1096)
                    {
                        wrong_side_0 = _S1090 == u32(0);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1097 : vec3<f32> = dir_13 - ray_3.origin;
                        var _S1098 : vec3<f32> = select(r_3.dir, _S1097, _S1094);
                        refracted_4 = (dot(_S952.smooth_n, _S1098) * _S953) < 0.0f;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                }
                if(_S1094)
                {
                    var _S1099 : vec3<f32> = ray_3.origin;
                    var _S1100 : Surface = surface_5;
                    var _S1101 : vec3<f32> = (vec3<f32>(0) - _S952.smooth_n);
                    var _S1102 : bool = is_inside_5 != refracted_4;
                    var _S1103 : vec3<f32> = select(_S952.smooth_n, _S1101, _S1102);
                    var _S1104 : vec3<f32> = (normalize((dir_13 - (_S1099 + vec3<f32>(_S1100.geometry_offset) * _S1103))));
                    reconnection_1 = _S1104;
                }
                else
                {
                    reconnection_1 = r_3.dir;
                }
                var _S1105 : bool = wrongSide_0(is_inside_5, refracted_4, reconnection_1, surface_5.geometry_n);
                if(_S1105)
                {
                    return _S905;
                }
                var _S1106 : vec3<f32> = dir_13;
                dir_13 = reconnection_1;
                lobe_index_0 = _S1090;
                wrong_side_0 = false;
                reconnection_1 = _S1106;
            }
            else
            {
                var _S1107 : bool = !_S1013;
                if(_S1107)
                {
                    var _S1108 : f32 = _S976.x;
                    var _S1109 : f32 = _S976.y;
                    var _S1110 : vec2<f32> = vec2<f32>(0.0f);
                    var _S1111 : SampleBSDF = sampleBSDF(ray_3.unit_direction, _S952.smooth_n, _S975, _S1108, _S1109, _S978, _S977.random_state, _S1110);
                    var bsdf_sampled_0 : SampleBSDF = _S1111;
                    var _S1112 : Surface = surface_5;
                    var wrong_side_1 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_5.geometry_n);
                    if(wrong_side_1)
                    {
                        wrong_side_0 = (_S975.transmission) > 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1113 : Facets = drawFacets(bsdf_sampled_0.unit_direction, _S1112.geometry_n, _S975, bsdf_sampled_0.random_state);
                        var _S1114 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, _S1112.geometry_n, _S975, _S1108, _S1109, _S1113, bsdf_sampled_0.random_state, _S1110);
                        bsdf_sampled_0.unit_direction = _S1114.unit_direction;
                        bsdf_sampled_0.refracted = _S1114.refracted;
                        bsdf_sampled_0.throughput = _S1114.throughput;
                        bsdf_sampled_0.lobe = _S1114.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            var _S1115 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, _S1112.geometry_n))) * _S1112.geometry_n;
                            bsdf_sampled_0.unit_direction = _S1115;
                        }
                    }
                    var _S1116 : u32 = bsdf_sampled_0.lobe;
                    var _S1117 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S1118 : bool = bsdf_sampled_0.refracted;
                    lobe_2 = bsdf_sampled_0;
                    var _S1119 : f32 = bsdf_sampled_0.pdf;
                    var _S1120 : f32 = select(_S1119, 0.0f, wrong_side_1);
                    lobe_2.pdf = _S1120;
                    dir_13 = _S1117;
                    lobe_index_0 = _S1116;
                    wrong_side_0 = wrong_side_1;
                    refracted_4 = _S1118;
                }
                else
                {
                    dir_13 = r_3.dir;
                    lobe_index_0 = _S1090;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S1037)
            {
                _S1038 = true;
            }
            else
            {
                _S1038 = _S1013;
            }
            var throughput_8 : vec3<f32>;
            var throughput_9 : vec3<f32>;
            if(_S1038)
            {
                var _S1121 : vec3<f32> = ray_3.unit_direction;
                var _S1122 : vec3<f32> = ((-(_S1121)));
                var _S1123 : f32 = (sign((_S953)));
                var _S1124 : vec3<f32> = _S952.smooth_n * vec3<f32>(_S1123);
                var _S1125 : f32 = dot(_S1124, dir_13);
                var _S1126 : f32 = _S975.roughness;
                var _S1127 : f32 = _S1126 * _S1126;
                var _S1128 : AnisotropicFrame = anisotropicFrame(_S975, _S1124);
                var _S1129 : SheenProfile = sheenProfile(_S1122, _S1124, _S975);
                var _S1130 : CoatFrame = coatFrame(_S975, _S1124);
                var _S1131 : vec3<f32> = coatSeries(_S1130, _S975);
                var _S1132 : vec3<f32> = reflectedHalf(_S1121, dir_13);
                var _S1133 : bool = lobe_index_0 == u32(1);
                if(_S1133)
                {
                    var _S1134 : vec3<f32> = refractedHalf(_S1121, dir_13, _S952.smooth_n, _S976.x, _S976.y);
                    throughput_8 = _S1134;
                }
                else
                {
                    throughput_8 = _S1132;
                }
                var _S1135 : vec3<f32> = _S978.coat_h;
                var _S1136 : bool = (dot(_S1135, _S1135)) > 0.0f;
                var _S1137 : vec3<f32> = select(_S904, _S1132, _S1136);
                var _S1138 : f32 = _S976.x;
                var _S1139 : f32 = _S976.y;
                var _S1140 : Weights = lobeWeights(_S1121, _S1122, _S1124, _S978.h, _S978.coat_h, throughput_8, _S1137, _S1128, _S1129, _S1130, _S1131, _S975, _S1138, _S1139);
                var _S1141 : f32 = abs(_S953);
                var _S1142 : f32 = vndfPDF(_S1122, throughput_8, _S1124, _S1141, _S1127, _S1128, _S1140.v_dot_h);
                switch(lobe_index_0)
                {
                case u32(0):
                    {
                        var _S1143 : f32 = diffusePDF(_S1125, _S1141, _S975, _S1140);
                        var _S1144 : vec3<f32> = diffuseBSDF(dir_13, _S1124, _S975, _S1140);
                        density_6 = _S1143;
                        throughput_9 = _S1144;
                    }
                case u32(1):
                    {
                        var _S1145 : f32 = refractPDF(dot(dir_13, throughput_8), _S1142, _S1140, _S1138, _S1139);
                        var _S1146 : f32 = maskingG1(dir_13, _S1124, -1.0f, _S1127, _S1128);
                        var _S1147 : vec3<f32> = refractBSDF(_S1146, _S975, _S1140);
                        density_6 = _S1145;
                        throughput_9 = _S1147;
                    }
                case u32(4):
                    {
                        var _S1148 : f32 = sheenVelvetPDF(_S1125, _S1141, _S1140);
                        var _S1149 : vec3<f32> = sheenVelvetBSDF(dir_13, _S1122, _S1124, _S975, _S1140);
                        density_6 = _S1148;
                        throughput_9 = _S1149;
                    }
                case u32(5):
                    {
                        var _S1150 : f32 = coatPDF(_S1122, _S1137, _S1130, _S1140);
                        var _S1151 : vec3<f32> = coatBSDF(_S1140);
                        density_6 = _S1150;
                        throughput_9 = _S1151;
                    }
                default :
                    {
                        var _S1152 : f32 = reflectPDF(_S1142, _S1140);
                        var _S1153 : f32 = maskingG1(dir_13, _S1124, 1.0f, _S1127, _S1128);
                        var _S1154 : vec3<f32> = reflectBSDF(_S1153, _S1140);
                        density_6 = _S1152;
                        throughput_9 = _S1154;
                    }
                }
                var _S1155 : bool = density_6 > 0.0f;
                if(_S1155)
                {
                    var _S1156 : SampleBSDF = SampleBSDF_x24init_0(dir_13, throughput_9, _S977.random_state, _S1133, lobe_index_0, density_6);
                    lobe_2 = _S1156;
                }
            }
            var _S1157 : bool = lobe_index_0 == u32(0);
            if(_S1157)
            {
                _S1039 = true;
            }
            else
            {
                _S1039 = lobe_index_0 == u32(4);
            }
            if(_S1039)
            {
                _S1084 = true;
            }
            else
            {
                _S1084 = lobe_index_0 == u32(6);
            }
            var _S1158 : bool = lobe_index_0 == u32(5);
            var _S1159 : f32 = select(_S975.roughness, _S975.coat_roughness, _S1158);
            var _S1160 : bool = !_S1084;
            if(_S1160)
            {
                var _S1161 : bool = _S1159 == 0.0f;
                if(_S1161)
                {
                    _S1085 = true;
                }
                else
                {
                    var _S1162 : bool = lobe_index_0 == u32(1);
                    if(_S1162)
                    {
                        _S1085 = (_S976.x) == (_S976.y);
                    }
                    else
                    {
                        _S1085 = false;
                    }
                }
            }
            else
            {
                _S1085 = false;
            }
            var _S1163 : bool = lobe_index_0 == u32(1);
            if(_S1163)
            {
                straight_0 = (_S975.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            var _S1164 : bool = isTranslucent_0(_S975);
            if(_S1164)
            {
                _S1086 = _S1157;
            }
            else
            {
                _S1086 = false;
            }
            if(_S1086)
            {
                _S1087 = (dot(dir_13, surface_5.geometry_n)) < 0.0f;
            }
            else
            {
                _S1087 = false;
            }
            var _S1165 : bool;
            if(_S979)
            {
                _S1165 = !_S1085;
            }
            else
            {
                _S1165 = false;
            }
            var _S1166 : bool;
            if(_S1165)
            {
                _S1166 = !wrong_side_0;
            }
            else
            {
                _S1166 = false;
            }
            var _S1167 : bool;
            if(_S1166)
            {
                var _S1168 : f32 = lobe_2.pdf;
                var _S1169 : vec3<f32> = ray_3.origin;
                var _S1170 : vec3<f32> = select(_S952.smooth_n, _S904, _S983);
                var _S1171 : vec3<f32> = ray_3.origin;
                var _S1172 : Surface = surface_5;
                var _S1173 : vec3<f32> = (vec3<f32>(0) - _S952.smooth_n);
                var _S1174 : vec3<f32> = select(_S952.smooth_n, _S1173, _S1087);
                var _S1175 : NEEVertex = NEEVertex_x24init_0(false, _S1168, _S1169, _S1170, _S1171 + vec3<f32>(_S1172.geometry_offset) * _S1174);
                nee_vertex_1 = _S1175;
            }
            else
            {
                var _S1176 : bool = lobe_index_0 != u32(1);
                if(_S1176)
                {
                    _S1167 = true;
                }
                else
                {
                    _S1167 = (_S976.x) != (_S976.y);
                }
                if(_S1167)
                {
                    nee_vertex_1.none = true;
                }
            }
            var _S1177 : bool = (lobe_2.pdf) > 0.0f;
            if(_S1177)
            {
                if(_S1084)
                {
                    _S1167 = true;
                }
                else
                {
                    _S1167 = (lobe_2.pdf * prev_1.cos / (hit_1.distance * hit_1.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1167 = false;
            }
            var _S1178 : bool = (lobe_2.pdf) > 0.0f;
            var _S1179 : bool;
            if(_S1178)
            {
                if(_S1084)
                {
                    _S1179 = true;
                }
                else
                {
                    _S1179 = _S1159 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1179 = false;
            }
            var _S1180 : bool;
            if(_S1013)
            {
                var _S1181 : bool = !_S1167;
                if(_S1181)
                {
                    return _S905;
                }
                var _S1182 : bool = _S909 != u32(1);
                if(_S1182)
                {
                    _S1180 = _S909 != u32(2);
                }
                else
                {
                    _S1180 = false;
                }
                if(_S1180)
                {
                    var _S1183 : f32 = lobe_2.pdf;
                    var _S1184 : f32 = select(0.0f, _S1183, _S979);
                    var _S1185 : f32 = escapeWeight_0(_S1184, r_3.dir);
                    if(_S1021)
                    {
                        is_inside_5 = _S915;
                    }
                    else
                    {
                        is_inside_5 = false;
                    }
                    var _S1186 : f32 = select(1.0f, _S1185, is_inside_5);
                    return Shift_x24init_0(throughput_6 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf)) * r_3.radiance * vec3<f32>(_S1186) / vec3<f32>(r_3.jac), density_4 * lobe_2.pdf / r_3.jac);
                }
                var _S1187 : vec3<f32> = throughput_6 * vec3<f32>(lobe_2.pdf);
                var _S1188 : f32 = density_4 * lobe_2.pdf;
                throughput_8 = _S1187;
                density_6 = _S1188;
            }
            else
            {
                throughput_8 = throughput_6;
                density_6 = density_4;
            }
            if(replay_1)
            {
                _S1180 = b_3 <= _S919;
            }
            else
            {
                _S1180 = false;
            }
            var _S1189 : bool;
            if(_S1180)
            {
                _S1189 = _S951;
            }
            else
            {
                _S1189 = false;
            }
            var _S1190 : bool;
            if(_S1189)
            {
                _S1190 = _S1167;
            }
            else
            {
                _S1190 = false;
            }
            var _S1191 : bool;
            if(_S1190)
            {
                _S1191 = true;
            }
            else
            {
                if(_S1037)
                {
                    _S1191 = !_S1179;
                }
                else
                {
                    _S1191 = false;
                }
            }
            if(_S1191)
            {
                return _S905;
            }
            if(_S1037)
            {
                var _S1192 : vec3<f32> = throughput_8 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf));
                var _S1193 : f32 = lobe_2.pdf;
                throughput_9 = _S1192;
                survival_probability_0 = _S1193;
            }
            else
            {
                var _S1194 : vec3<f32> = throughput_8 * max(lobe_2.throughput, _S904);
                throughput_9 = _S1194;
                survival_probability_0 = density_6;
            }
            var _S1195 : bool;
            if(_S986)
            {
                _S1195 = !_S999;
            }
            else
            {
                _S1195 = false;
            }
            var _S1196 : bool;
            if(_S1195)
            {
                _S1196 = _S951;
            }
            else
            {
                _S1196 = false;
            }
            var _S1197 : bool;
            if(_S1196)
            {
                _S1197 = _S1167;
            }
            else
            {
                _S1197 = false;
            }
            var chain_throughput_2 : vec3<f32>;
            if(_S1197)
            {
                chain_1 = here_0;
                var _S1198 : u32 = (insertBits((chain_1.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S1199 : u32 = select(u32(0), u32(1), _S979);
                var _S1200 : u32 = (insertBits((_S1198), (_S1199), (u32(21)), (u32(1))));
                chain_1.path = _S1200;
                var _S1201 : f32 = chain_1.jac * lobe_2.pdf;
                chain_1.jac = _S1201;
                chain_1.dir = dir_13;
                chain_throughput_2 = throughput_9;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            var _S1202 : Vertex = Vertex_x24init_0(_S1179, lobe_index_0, lobe_2.pdf, abs(dot(surface_5.geometry_n, dir_13)), is_inside_5);
            prev_1 = _S1202;
            var _S1203 : f32 = lobe_2.pdf;
            var _S1204 : bool;
            if(_S1163)
            {
                _S1204 = (_S976.x) == (_S976.y);
            }
            else
            {
                _S1204 = false;
            }
            var _S1205 : f32 = select(_S1203, sky_pdf_1, _S1204);
            var _S1206 : bool;
            if(refracted_4)
            {
                _S1206 = !_S1087;
            }
            else
            {
                _S1206 = false;
            }
            var is_inside_6 : bool;
            if(_S1206)
            {
                var _S1207 : bool = !is_inside_5;
                is_inside_6 = _S1207;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_3.unit_direction = dir_13;
            var _S1208 : Surface = surface_5;
            var _S1209 : f32 = select(_S1208.geometry_offset, 0.0f, straight_0);
            var _S1210 : vec3<f32> = (vec3<f32>(0) - _S952.smooth_n);
            var _S1211 : bool = is_inside_6 != _S1087;
            var _S1212 : vec3<f32> = select(_S952.smooth_n, _S1210, _S1211);
            var _S1213 : vec3<f32> = ray_3.origin + vec3<f32>(_S1209) * _S1212;
            ray_3.origin = _S1213;
            chain_throughput_1 = chain_throughput_2;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_6;
            throughput_3 = throughput_9;
            density_6 = survival_probability_0;
            sky_pdf_1 = _S1205;
        }
        else
        {
            prev_1.rough = false;
            prev_1.pdf = 0.0f;
            straight_0 = false;
            throughput_3 = throughput_6;
            density_6 = density_4;
            sky_pdf_1 = 0.0f;
        }
        if(_S986)
        {
            if(_S929)
            {
                var _S1214 : vec3<f32> = pathColor(throughput_3 * emission_1, spectral_weight_1, wavelength_9);
                var candidate_6 : Reservoir = chain_1;
                var _S1215 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
                var _S1216 : bool = _S1215 == u32(1);
                if(_S1216)
                {
                    var _S1217 : vec3<f32> = safeDivide(_S1214, chain_throughput_1);
                    candidate_6.radiance = _S1217;
                }
                var _S1218 : Reservoir = withEnd(candidate_6, u32(2), b_3, _S1214);
                offer(&((*sel_2)), _S1218, _S1214 * vec3<f32>(scale_2) / vec3<f32>(density_6));
            }
            if(_S929)
            {
                _S1037 = true;
            }
            else
            {
                _S1037 = scatter_0;
            }
            if(_S1037)
            {
                var _S1219 : f32 = survivalProbability(abs(throughput_3), density_6);
                survival_probability_0 = _S1219;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            var _S1220 : u32 = (uniforms_uint.max_bounces);
            var _S1221 : bool = b_3 >= _S1220;
            if(_S1221)
            {
                wrong_side_0 = true;
            }
            else
            {
                var _S1222 : bool = survival_probability_0 < 1.0f;
                if(_S1222)
                {
                    var _S1223 : u32 = noiseAddress(r_3.seed, b_3);
                    var _S1224 : Random = draw(_S1223, u32(8));
                    wrong_side_0 = survival_probability_0 < (_S1224.value);
                }
                else
                {
                    wrong_side_0 = false;
                }
            }
            if(wrong_side_0)
            {
                break;
            }
            var _S1225 : f32 = density_6 * survival_probability_0;
            density_3 = _S1225;
        }
        else
        {
            density_3 = density_6;
        }
        var _S1226 : Ray = ray_3;
        var _S1227 : f32 = distance(reconnection_0, ray_3.origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1037 = _S1014;
        }
        else
        {
            _S1037 = false;
        }
        if(_S1037)
        {
            wrong_side_0 = _S908 == u32(1);
        }
        else
        {
            wrong_side_0 = false;
        }
        var _S1228 : f32 = select(4.294967296e+09f, _S1227, wrong_side_0);
        var _S1229 : Hit;
        if(straight_0)
        {
            _S1229 = hit_1;
        }
        else
        {
            _S1229 = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        }
        var _S1230 : Hit = (traverseInstanceBVH((_S1226), (_S935), (_S1228), (_S1229)));
        hit_1 = _S1230;
        if(replay_1)
        {
            refracted_4 = _S1014;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            _S1038 = _S908 == u32(1);
        }
        else
        {
            _S1038 = false;
        }
        if(_S1038)
        {
            _S1039 = (hit_1.instance_index) == (_S920.instance_index);
        }
        else
        {
            _S1039 = false;
        }
        if(_S1039)
        {
            _S1084 = (hit_1.triangle_index) == (_S920.triangle_index);
        }
        else
        {
            _S1084 = false;
        }
        if(_S1084)
        {
            hit_1.uv = _S920.uv;
            var _S1231 : f32 = distance(reconnection_0, ray_3.origin);
            hit_1.distance = _S1231;
        }
        if(replay_1)
        {
            _S1085 = _S1014;
        }
        else
        {
            _S1085 = false;
        }
        if(_S1085)
        {
            _S1086 = _S908 == u32(3);
        }
        else
        {
            _S1086 = false;
        }
        if(_S1086)
        {
            _S1087 = (hit_1.instance_index) != u32(4294967295);
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            return _S905;
        }
        var _S1232 : bool = (hit_1.instance_index) == u32(4294967295);
        if(_S1232)
        {
            var _S1233 : Shift = escape_0(r_3, replay_1, _S919, _S908, _S906, _S909, scale_2, _S928, chain_1, chain_throughput_1, b_3, ray_3, throughput_3, density_3, prev_1, nee_vertex_1, sky_pdf_1, spectral_weight_1, wavelength_9, &((*sel_2)));
            return _S1233;
        }
        var _S1234 : Hit = hit_1;
        var _S1235 : vec3<f32> = ray_3.origin + vec3<f32>(_S1234.distance) * ray_3.unit_direction;
        ray_3.origin = _S1235;
        var _S1236 : u32 = b_3 + u32(1);
        b_3 = _S1236;
    }
    return _S905;
}

fn shift_0( dom_1 : Domain,  r_4 : Reservoir) -> Shift
{
    var _S1237 : vec3<f32> = vec3<f32>(0.0f);
    var _S1238 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1237, 0.0f, vec4<u32>(u32(0)), _S1237, _S1237), 0.0f, _S1237, u32(0), _S1237, false);
    var sel_3 : Selection = _S1238;
    var _S1239 : bool = (r_4.w) <= 0.0f;
    if(_S1239)
    {
        return Shift_x24init_0(_S1237, 0.0f);
    }
    var _S1240 : Shift = walk_0(dom_1, r_4, true, 0.0f, &(sel_3));
    return _S1240;
}

fn partner_0( p_5 : vec2<i32>,  t_1 : u32) -> vec2<i32>
{
    var sizes_0 : array<i32, i32(3)> = array<i32, i32(3)>( i32(254), i32(230), i32(210) );
    var _S1241 : u32 = (uniforms_uint.frame);
    var _S1242 : u32 = hash(_S1241 * u32(3) + t_1);
    var _S1243 : vec2<i32> = vec2<i32>(i32(1));
    var _S1244 : vec2<i32> = vec2<i32>(i32(-1));
    var _S1245 : vec2<bool> = vec2<bool>(((_S1242 & (u32(1)))) != u32(0), ((_S1242 & (u32(2)))) != u32(0));
    var _S1246 : vec2<i32> = select(_S1243, _S1244, _S1245);
    var _S1247 : bool = ((_S1242 & (u32(4)))) != u32(0);
    var _S1248 : vec2<i32> = vec2<i32>(i32((((_S1242 >> (u32(8)))) & (u32(255)))), i32((((_S1242 >> (u32(16)))) & (u32(255)))));
    var _S1249 : vec2<i32> = p_5.yx;
    var _S1250 : vec2<i32> = select(p_5, _S1249, _S1247);
    var _S1251 : vec2<i32> = vec2<i32>(sizes_0[t_1]);
    var _S1252 : vec2<i32> = _S1250 % _S1251;
    var _S1253 : vec2<i32> = _S1251 - _S1252;
    var _S1254 : vec2<bool> = _S1246 < vec2<i32>(i32(0));
    var _S1255 : vec2<i32> = select(_S1252, _S1253, _S1254);
    var _S1256 : vec2<i32> = (_S1255 + _S1248) % _S1251;
    var _S1257 : vec4<i32> = (textureLoad(pairing, (_S1256), (t_1), 0));
    var _S1258 : vec2<i32> = _S1257.xy * _S1246;
    var _S1259 : vec2<i32> = _S1258.yx;
    var _S1260 : vec2<i32> = select(_S1258, _S1259, _S1247);
    return p_5 + _S1260;
}

struct ShiftJob
{
     dom : Domain,
     r : Reservoir,
};

fn spatialJob_0( p_6 : vec2<i32>,  t_2 : u32,  job_0 : ptr<function, ShiftJob>) -> bool
{
    var _S1261 : bool = t_2 > u32(2);
    var _S1262 : bool;
    if(_S1261)
    {
        _S1262 = true;
    }
    else
    {
        var _S1263 : vec2<u32> = (uniforms_uint.render_size);
        _S1262 = (any((p_6 >= vec2<i32>(_S1263))));
    }
    if(_S1262)
    {
        return false;
    }
    var _S1264 : Reservoir = (loadReservoir(reservoir_temp, (p_6)));
    (*job_0).r = _S1264;
    var _S1265 : bool = ((*job_0).r.w) > 0.0f;
    if(_S1265)
    {
        var _S1266 : vec2<i32> = partner_0(p_6, t_2);
        var _S1267 : Domain = (*job_0).dom;
        var _S1268 : bool = (storedDomain(reservoir_temp, (_S1266), &(_S1267)));
        (*job_0).dom = _S1267;
        _S1262 = _S1268;
    }
    else
    {
        _S1262 = false;
    }
    return _S1262;
}

fn Domain_x24init_0( x0_0 : vec3<f32>,  x1_0 : vec3<f32>,  hit_2 : Hit) -> Domain
{
    var _S1269 : Domain;
    _S1269.x0 = x0_0;
    _S1269.x1 = x1_0;
    _S1269.hit = hit_2;
    return _S1269;
}

fn ShiftJob_x24init_0( dom_2 : Domain,  r_5 : Reservoir) -> ShiftJob
{
    var _S1270 : ShiftJob;
    _S1270.dom = dom_2;
    _S1270.r = r_5;
    return _S1270;
}

fn shiftBin_0( r_6 : Reservoir) -> u32
{
    var _S1271 : u32 = (extractBits((r_6.path), (u32(10)), (u32(2))));
    var _S1272 : bool = _S1271 == u32(2);
    var _S1273 : bool;
    if(_S1272)
    {
        var _S1274 : u32 = (extractBits((r_6.path), (u32(12)), (u32(3))));
        _S1273 = _S1274 == u32(4);
    }
    else
    {
        _S1273 = false;
    }
    var _S1275 : u32 = select(_S1271, u32(4), _S1273);
    var _S1276 : u32 = (extractBits((r_6.path), (u32(5)), (u32(5))));
    var _S1277 : u32 = (extractBits((r_6.path), (u32(0)), (u32(5))));
    var _S1278 : u32 = _S1277 + u32(1);
    var _S1279 : bool = _S1271 == u32(0);
    var _S1280 : u32 = select(_S1276, _S1278, _S1279);
    return _S1275 * u32(8) + clamp(_S1280, u32(1), u32(8)) - u32(1);
}

fn spatialBins_0( p_7 : vec2<i32>,  _S1281 : ptr<function, array<u32, i32(3)>>)
{
    var _S1282 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_0 : array<u32, i32(3)>;
    bins_0[i32(0)] = u32(40);
    bins_0[i32(1)] = u32(40);
    bins_0[i32(2)] = u32(40);
    var t_3 : u32 = u32(0);
    loop
    {
        var _S1283 : u32 = (uniforms_uint.restir_neighbours);
        if(t_3 < _S1283)
        {
        }
        else
        {
            break;
        }
        var _S1284 : vec3<f32> = vec3<f32>(0.0f);
        var _S1285 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1284, _S1284, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1284, 0.0f, vec4<u32>(u32(0)), _S1284, _S1284));
        var job_1 : ShiftJob = _S1285;
        var _S1286 : bool = spatialJob_0(p_7, t_3, &(job_1));
        if(_S1286)
        {
            var _S1287 : u32 = shiftBin_0(job_1.r);
            bins_0[t_3] = _S1287;
        }
        var t_4 : u32 = t_3 + u32(1);
        t_3 = t_4;
    }
    (*_S1281) = bins_0;
    return;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_0 : u32) -> u32
{
    var _S1288 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_0 : u32 = u32(0);
    var group_0 : u32 = _S1288;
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
        var _S1289 : u32 = (queued_shifts[(u32(3) + bin_0)]);
        var _S1290 : u32 = (_S1289 + u32(63)) / u32(64);
        var _S1291 : bool = group_0 < _S1290;
        if(_S1291)
        {
            var _S1292 : u32 = group_0 * u32(64) + local_invocation_index_0;
            var _S1293 : bool = _S1292 < _S1289;
            if(_S1293)
            {
                var _S1294 : u32 = (queued_shifts[(u32(83) + start_4 + _S1292)]);
                return _S1294;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1290;
        var start_5 : u32 = start_4 + _S1289;
        var bin_1 : u32 = bin_0 + u32(1);
        bin_0 = bin_1;
        group_0 = group_1;
        start_4 = start_5;
    }
    return u32(4294967295);
}

var<workgroup> bin_jobs_0 : array<atomic<u32>, i32(40)>;

var<workgroup> bin_offsets_0 : array<u32, i32(40)>;

fn queueShifts_0( p_8 : vec2<i32>,  bins_1 : array<u32, i32(3)>,  global_invocation_id_0 : vec3<u32>,  local_invocation_index_1 : u32)
{
    var _S1295 : array<u32, i32(3)> = array<u32, i32(3)>(u32(0), u32(0), u32(0));
    var slots_0 : array<u32, i32(3)>;
    slots_0[i32(0)] = u32(0);
    slots_0[i32(1)] = u32(0);
    slots_0[i32(2)] = u32(0);
    var t_5 : u32 = u32(0);
    loop
    {
        if(t_5 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1296 : u32 = t_5;
        var _S1297 : bool = (bins_1[t_5]) < u32(40);
        if(_S1297)
        {
            var _S1298 : u32 = atomicAdd(&(bin_jobs_0[bins_1[_S1296]]), u32(1));
            slots_0[t_5] = _S1298;
        }
        var t_6 : u32 = t_5 + u32(1);
        t_5 = t_6;
    }
    workgroupBarrier();
    var _S1299 : bool = local_invocation_index_1 < u32(40);
    var bin_2 : u32;
    var groups_0 : u32;
    if(_S1299)
    {
        var _S1300 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_1]));
        var _S1301 : bool = _S1300 > u32(0);
        if(_S1301)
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
                var _S1302 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
                var start_6 : u32 = groups_0 + _S1302;
                var bin_3 : u32 = bin_2 + u32(1);
                bin_2 = bin_3;
                groups_0 = start_6;
            }
            var _S1303 : u32 = (atomicAdd(&shift_queue.cursors[(local_invocation_index_1)], (_S1300)));
            bin_offsets_0[local_invocation_index_1] = groups_0 + _S1303;
        }
    }
    workgroupBarrier();
    t_5 = u32(0);
    loop
    {
        if(t_5 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1304 : u32 = t_5;
        var _S1305 : bool = (bins_1[t_5]) < u32(40);
        if(_S1305)
        {
            shift_queue.jobs[(bin_offsets_0[bins_1[_S1304]] + slots_0[t_5])] = ((((u32(p_8.x) | (((u32(p_8.y) << (u32(14))))))) | (((t_5 << (u32(28)))))));
        }
        var t_7 : u32 = t_5 + u32(1);
        t_5 = t_7;
    }
    var _S1306 : bool = (all(((global_invocation_id_0.xy) == vec2<u32>(u32(0)))));
    if(_S1306)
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
            var _S1307 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
            var groups_1 : u32 = groups_0 + (_S1307 + u32(63)) / u32(64);
            var bin_4 : u32 = bin_2 + u32(1);
            bin_2 = bin_4;
            groups_0 = groups_1;
        }
        shift_queue.dispatch = array<u32, 3>((min(groups_0, u32(65535))), ((groups_0 + u32(65534)) / u32(65535)), (u32(1)));
    }
    return;
}

fn previousValid_0( q_0 : vec2<i32>) -> bool
{
    var _S1308 : bool = (all((q_0 >= vec2<i32>(i32(0)))));
    var _S1309 : bool;
    if(_S1308)
    {
        var _S1310 : vec2<u32> = (uniforms_uint.render_size);
        _S1309 = (all((q_0 < vec2<i32>(_S1310))));
    }
    else
    {
        _S1309 = false;
    }
    if(_S1309)
    {
        var _S1311 : vec4<u32> = (textureLoad(reservoir_prev, (q_0), (u32(0)), 0));
        _S1309 = (bitcast<f32>((_S1311.w))) > 0.0f;
    }
    else
    {
        _S1309 = false;
    }
    return _S1309;
}

fn sameDomain_0( a_6 : Domain,  b_4 : Domain) -> bool
{
    var _S1312 : bool = (all(((a_6.x0) == (b_4.x0))));
    var _S1313 : bool;
    if(_S1312)
    {
        _S1313 = (a_6.hit.instance_index) == (b_4.hit.instance_index);
    }
    else
    {
        _S1313 = false;
    }
    if(_S1313)
    {
        _S1313 = (a_6.hit.triangle_index) == (b_4.hit.triangle_index);
    }
    else
    {
        _S1313 = false;
    }
    if(_S1313)
    {
        _S1313 = (all(((a_6.hit.uv) == (b_4.hit.uv))));
    }
    else
    {
        _S1313 = false;
    }
    return _S1313;
}

fn project_0( view_0 : mat3x3<f32>,  camera_0 : vec3<f32>,  position_0 : vec3<f32>) -> vec2<f32>
{
    var _S1314 : vec3<f32> = (((view_0) * (position_0 - camera_0)));
    var _S1315 : vec2<f32> = vec2<f32>(0.5f);
    var _S1316 : vec2<f32> = _S1314.xy / vec2<f32>(_S1314.z) * _S1315 + _S1315;
    var _S1317 : vec2<f32> = vec2<f32>(_S1316.x, 1.0f - _S1316.y);
    var _S1318 : vec2<u32> = (uniforms_uint.render_size);
    return _S1317 * vec2<f32>(_S1318);
}

fn pixelOf_0( position_1 : vec3<f32>,  previous_0 : bool) -> vec2<f32>
{
    var _S1319 : mat3x3<f32>;
    if(previous_0)
    {
        var _S1320 : mat3x3<f32> = (uniforms_float.prev_view_matrix);
        _S1319 = _S1320;
    }
    else
    {
        var _S1321 : mat3x3<f32> = (uniforms_float.view_matrix);
        _S1319 = _S1321;
    }
    var _S1322 : vec3<f32> = (uniforms_float.camera_position);
    var _S1323 : vec3<f32> = (uniforms_float.prev_camera_position);
    var _S1324 : vec2<f32> = project_0(_S1319, select(_S1322, _S1323, previous_0), position_1);
    return _S1324;
}

fn temporalNeighbor_0( p_9 : vec2<i32>,  dom_3 : Domain,  seed_2 : u32) -> vec2<i32>
{
    var _S1325 : bool = previousValid_0(p_9);
    var _S1326 : bool;
    if(_S1325)
    {
        var _S1327 : Domain = (previousDomain((p_9)));
        var _S1328 : bool = sameDomain_0(_S1327, dom_3);
        _S1326 = _S1328;
    }
    else
    {
        _S1326 = false;
    }
    if(_S1326)
    {
        return p_9;
    }
    var _S1329 : bool = (dom_3.hit.instance_index) == u32(4294967295);
    if(_S1329)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1330 : vec2<f32> = pixelOf_0(dom_3.x1, true);
    var _S1331 : vec2<i32> = vec2<i32>(floor(_S1330));
    var _S1332 : bool = previousValid_0(_S1331);
    var _S1333 : bool = !_S1332;
    if(_S1333)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1334 : vec4<u32> = (textureLoad(reservoir_prev, (_S1331), (u32(0)), 0));
    var _S1335 : Domain = (previousDomain((_S1331)));
    var _S1336 : bool = (_S1335.hit.instance_index) == (dom_3.hit.instance_index);
    if(_S1336)
    {
        var _S1337 : f32 = distance(_S1335.x1, dom_3.x1);
        var _S1338 : f32 = dom_3.hit.distance * 8.0f;
        var _S1339 : vec2<u32> = (uniforms_uint.render_size);
        _S1326 = _S1337 <= (_S1338 / f32(_S1339.x));
    }
    else
    {
        _S1326 = false;
    }
    if(_S1326)
    {
        return _S1331;
    }
    var _S1340 : vec2<f32> = vec2<f32>(p_9 + _S1331) + vec2<f32>(1.0f);
    var _S1341 : vec2<f32> = pixelOf_0(_S1335.x1, false);
    var _S1342 : vec2<i32> = vec2<i32>(floor(_S1340 - _S1341));
    var _S1343 : vec2<i32> = vec2<i32>(i32(-1));
    var _S1344 : bool = previousValid_0(_S1342);
    var _S1345 : vec2<i32> = select(_S1343, _S1342, _S1344);
    return _S1345;
}

fn sampleNeighbor_0( p_10 : vec2<i32>,  seed_3 : u32) -> vec2<i32>
{
    var _S1346 : bool = ((false));
    if(_S1346)
    {
        var _S1347 : vec2<i32> = vec2<i32>(i32(-1));
        var _S1348 : bool = previousValid_0(p_10);
        var _S1349 : vec2<i32> = select(_S1347, p_10, _S1348);
        return _S1349;
    }
    var _S1350 : vec3<f32> = vec3<f32>(0.0f);
    var _S1351 : Domain = Domain_x24init_0(_S1350, _S1350, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_4 : Domain = _S1351;
    var _S1352 : vec2<u32> = (uniforms_uint.render_size);
    var _S1353 : bool = (any((p_10 >= vec2<i32>(_S1352))));
    var _S1354 : bool;
    if(_S1353)
    {
        _S1354 = true;
    }
    else
    {
        var _S1355 : bool = (storedDomain(reservoir_initial, (p_10), &(dom_4)));
        _S1354 = !_S1355;
    }
    if(_S1354)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1356 : vec2<i32> = temporalNeighbor_0(p_10, dom_4, seed_3);
    return _S1356;
}

fn storedNeighbor_0( p_11 : vec2<i32>) -> vec2<i32>
{
    var _S1357 : Reservoir = (loadReservoir(reservoir_initial, (p_11)));
    var _S1358 : vec2<i32> = sampleNeighbor_0(p_11, _S1357.seed);
    return _S1358;
}

fn temporalJob_0( p_12 : vec2<i32>,  q_1 : vec2<i32>,  t_8 : u32,  job_2 : ptr<function, ShiftJob>,  target_0 : bool) -> bool
{
    var _S1359 : bool = t_8 > u32(1);
    var _S1360 : bool;
    if(_S1359)
    {
        _S1360 = true;
    }
    else
    {
        var _S1361 : vec2<u32> = (uniforms_uint.render_size);
        _S1360 = (any((p_12 >= vec2<i32>(_S1361))));
    }
    if(_S1360)
    {
        _S1360 = true;
    }
    else
    {
        var _S1362 : bool = ((false));
        _S1360 = _S1362;
    }
    if(_S1360)
    {
        _S1360 = true;
    }
    else
    {
        _S1360 = (q_1.x) < i32(0);
    }
    if(_S1360)
    {
        return false;
    }
    var _S1363 : bool = t_8 == u32(0);
    if(_S1363)
    {
        var _S1364 : Reservoir = (loadReservoir(reservoir_prev, (q_1)));
        (*job_2).r = _S1364;
        var _S1365 : bool = ((*job_2).r.w) > 0.0f;
        if(_S1365)
        {
            var _S1366 : bool = !target_0;
            if(_S1366)
            {
                _S1360 = true;
            }
            else
            {
                var _S1367 : Domain = (*job_2).dom;
                var _S1368 : bool = (storedDomain(reservoir_initial, (p_12), &(_S1367)));
                (*job_2).dom = _S1367;
                _S1360 = _S1368;
            }
        }
        else
        {
            _S1360 = false;
        }
        return _S1360;
    }
    var _S1369 : Reservoir = (loadReservoir(reservoir_initial, (p_12)));
    (*job_2).r = _S1369;
    var _S1370 : bool = !target_0;
    if(_S1370)
    {
        var _S1371 : bool = ((false));
        _S1360 = _S1371;
    }
    else
    {
        _S1360 = false;
    }
    if(_S1360)
    {
        return ((*job_2).r.w) > 0.0f;
    }
    var _S1372 : Domain = (previousDomain((q_1)));
    (*job_2).dom = _S1372;
    var _S1373 : vec3<f32> = vec3<f32>(0.0f);
    var _S1374 : Domain = Domain_x24init_0(_S1373, _S1373, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var own_0 : Domain = _S1374;
    var _S1375 : bool = ((*job_2).r.w) > 0.0f;
    if(_S1375)
    {
        var _S1376 : bool = ((false));
        if(_S1376)
        {
            _S1360 = true;
        }
        else
        {
            var _S1377 : bool = (storedDomain(reservoir_initial, (p_12), &(own_0)));
            if(_S1377)
            {
                var _S1378 : bool = sameDomain_0((*job_2).dom, own_0);
                _S1360 = _S1378;
            }
            else
            {
                _S1360 = false;
            }
            _S1360 = !_S1360;
        }
    }
    else
    {
        _S1360 = false;
    }
    return _S1360;
}

fn temporalBins_0( p_13 : vec2<i32>,  _S1379 : ptr<function, array<u32, i32(3)>>)
{
    var _S1380 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_2 : array<u32, i32(3)>;
    bins_2[i32(0)] = u32(40);
    bins_2[i32(1)] = u32(40);
    bins_2[i32(2)] = u32(40);
    var _S1381 : vec2<i32> = storedNeighbor_0(p_13);
    var t_9 : u32 = u32(0);
    loop
    {
        if(t_9 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S1382 : vec3<f32> = vec3<f32>(0.0f);
        var _S1383 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1382, _S1382, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1382, 0.0f, vec4<u32>(u32(0)), _S1382, _S1382));
        var job_3 : ShiftJob = _S1383;
        var _S1384 : bool = temporalJob_0(p_13, _S1381, t_9, &(job_3), false);
        if(_S1384)
        {
            var _S1385 : u32 = shiftBin_0(job_3.r);
            bins_2[t_9] = _S1385;
        }
        var t_10 : u32 = t_9 + u32(1);
        t_9 = t_10;
    }
    (*_S1379) = bins_2;
    return;
}

fn countShifts_0( bins_3 : array<u32, i32(3)>,  local_invocation_index_2 : u32)
{
    var t_11 : u32 = u32(0);
    loop
    {
        if(t_11 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1386 : u32 = t_11;
        var _S1387 : bool = (bins_3[t_11]) < u32(40);
        if(_S1387)
        {
            var _S1388 : u32 = atomicAdd(&(bin_jobs_0[bins_3[_S1386]]), u32(1));
        }
        var t_12 : u32 = t_11 + u32(1);
        t_11 = t_12;
    }
    workgroupBarrier();
    var _S1389 : bool = local_invocation_index_2 < u32(40);
    if(_S1389)
    {
        var _S1390 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_2]));
        var _S1391 : bool = _S1390 > u32(0);
        if(_S1391)
        {
            var _S1392 : u32 = (atomicAdd(&shift_queue.counts[(local_invocation_index_2)], (_S1390)));
        }
    }
    return;
}

fn passWalk_0( dom_5 : Domain,  r_7 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_4 : ptr<function, Selection>) -> Shift
{
    var _S1393 : Shift = walk_0(dom_5, r_7, replay_2, scale_3, &((*sel_4)));
    return _S1393;
}

fn passShift_0( dom_6 : Domain,  r_8 : Reservoir) -> Shift
{
    var _S1394 : vec3<f32> = vec3<f32>(0.0f);
    var _S1395 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1394, 0.0f, vec4<u32>(u32(0)), _S1394, _S1394), 0.0f, _S1394, u32(0), _S1394, false);
    var sel_5 : Selection = _S1395;
    var _S1396 : bool = (r_8.w) <= 0.0f;
    if(_S1396)
    {
        return Shift_x24init_0(_S1394, 0.0f);
    }
    var _S1397 : Shift = passWalk_0(dom_6, r_8, true, 0.0f, &(sel_5));
    return _S1397;
}

fn temporalShiftAt_0( p_14 : vec2<i32>,  q_2 : vec2<i32>,  t_13 : u32) -> Shift
{
    var _S1398 : vec3<f32> = vec3<f32>(0.0f);
    var _S1399 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1398, _S1398, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1398, 0.0f, vec4<u32>(u32(0)), _S1398, _S1398));
    var job_4 : ShiftJob = _S1399;
    var _S1400 : bool = temporalJob_0(p_14, q_2, t_13, &(job_4), true);
    var _S1401 : bool = !_S1400;
    if(_S1401)
    {
        return Shift_x24init_0(_S1398, 0.0f);
    }
    var _S1402 : Shift = passShift_0(job_4.dom, job_4.r);
    return _S1402;
}

fn seedDomain_0( p_15 : vec2<i32>,  seed_4 : u32,  dom_7 : ptr<function, Domain>) -> bool
{
    return true;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_1 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var seed_5 : u32;
    var _S1403 : vec2<u32> = global_invocation_id_1.xy;
    var _S1404 : vec2<i32> = vec2<i32>(_S1403 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
    var i_4 : u32 = local_invocation_index_3;
    loop
    {
        if(i_4 < u32(576))
        {
        }
        else
        {
            break;
        }
        var _S1405 : vec2<i32> = _S1404 + vec2<i32>(i32(i_4 % u32(24)), i32(i_4 / u32(24)));
        var _S1406 : bool = (all((_S1405 >= vec2<i32>(i32(0)))));
        var _S1407 : bool;
        if(_S1406)
        {
            var _S1408 : vec2<u32> = (uniforms_uint.render_size);
            _S1407 = (all((_S1405 < vec2<i32>(_S1408))));
        }
        else
        {
            _S1407 = false;
        }
        if(_S1407)
        {
            var _S1409 : vec4<u32> = (textureLoad(reservoir_prev, (_S1405), (u32(0)), 0));
            var _S1410 : u32 = _S1409.x;
            var _S1411 : bool = (bitcast<f32>((_S1409.z))) > 0.0f;
            var _S1412 : u32 = select(u32(0), _S1410, _S1411);
            seed_5 = _S1412;
        }
        else
        {
            seed_5 = u32(0);
        }
        duplication_seeds_0[i_4] = seed_5;
        var i_5 : u32 = i_4 + u32(64);
        i_4 = i_5;
    }
    workgroupBarrier();
    var _S1413 : u32 = local_invocation_id_0.y;
    var _S1414 : u32 = local_invocation_id_0.x;
    var _S1415 : u32 = duplication_seeds_0[(_S1413 + u32(8)) * u32(24) + _S1414 + u32(8)];
    seed_5 = u32(0);
    var count_1 : u32 = u32(0);
    loop
    {
        if(seed_5 < u32(17))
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
            var _S1416 : bool = (duplication_seeds_0[(_S1413 + seed_5) * u32(24) + _S1414 + x_1]) == _S1415;
            var _S1417 : u32 = select(u32(0), u32(1), _S1416);
            var count_2 : u32 = count_1 + _S1417;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_0 : u32 = seed_5 + u32(1);
        seed_5 = y_0;
    }
    var _S1418 : f32 = f32(count_1 - u32(1)) / 288.0f;
    var _S1419 : bool = _S1415 != u32(0);
    var _S1420 : f32 = select(0.0f, _S1418, _S1419);
    textureStore(duplication_out, (vec2<i32>(_S1403)), 0, (vec4<u32>((bitcast<u32>((_S1420))), u32(0), u32(0), u32(0))));
    return;
}

fn offerShifted( sel_6 : ptr<function, Selection>,  r_9 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_9;
    var _S1421 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1421;
    var _S1422 : f32 = r_9.jac * shifted_0.jac;
    candidate_7.jac = _S1422;
    offer(&((*sel_6)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_9.w));
    return;
}

fn finalize( sel_7 : Selection,  c_2 : f32) -> Reservoir
{
    var r_10 : Reservoir = sel_7.r;
    var _S1423 : f32 = resamplingTarget(r_10.f);
    var _S1424 : f32 = sel_7.w_sum / _S1423;
    var _S1425 : bool = _S1423 > 0.0f;
    var _S1426 : f32 = select(0.0f, _S1424, _S1425);
    r_10.w = _S1426;
    r_10.c = c_2;
    return r_10;
}

fn restir_spatial_0( global_invocation_id_2 : vec3<u32>)
{
    var _S1427 : vec2<u32> = global_invocation_id_2.xy;
    var _S1428 : vec2<i32> = vec2<i32>(_S1427);
    var _S1429 : vec3<f32> = vec3<f32>(0.0f);
    var _S1430 : Domain = Domain_x24init_0(_S1429, _S1429, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_8 : Domain = _S1430;
    var _S1431 : bool = (currentDomain((_S1428), &(dom_8)));
    var _S1432 : bool = !_S1431;
    if(_S1432)
    {
        var _S1433 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1429, 0.0f, vec4<u32>(u32(0)), _S1429, _S1429);
        storeReservoir(reservoir_prev_out, (_S1428), (_S1433), (dom_8.hit));
        var _S1434 : vec2<f32> = vec2<f32>(_S1427);
        var _S1435 : vec2<u32> = (uniforms_uint.render_size);
        var _S1436 : vec2<f32> = _S1434 / vec2<f32>(_S1435.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1437 : vec3<f32> = vec3<f32>(_S1436, 1.0f);
        var _S1438 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1439 : vec3<f32> = (normalize(((((_S1438) * (_S1437))))));
        var _S1440 : vec3<f32> = environment_0(_S1439);
        textureStore(compute_out, (_S1428), (u32(0)), (vec4<f32>(_S1440, 1.0f)));
        var _S1441 : u32 = (uniforms_uint.is_temporal);
        var _S1442 : bool = _S1441 == u32(1);
        if(_S1442)
        {
            textureStore(compute_out, (_S1428), (u32(1)), (vec4<f32>(0.0f)));
        }
        return;
    }
    var _S1443 : Reservoir = (loadReservoir(reservoir_temp, (_S1428)));
    var t_14 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1443.c;
    loop
    {
        var _S1444 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1444)
        {
        }
        else
        {
            break;
        }
        var _S1445 : vec2<i32> = partner_0(_S1428, t_14);
        var neighbor_0 : Domain = _S1430;
        var _S1446 : bool = (currentDomain((_S1445), &(neighbor_0)));
        if(_S1446)
        {
            var count_4 : f32 = count_3 + 1.0f;
            var _S1447 : vec4<u32> = (textureLoad(reservoir_temp, (_S1445), (u32(0)), 0));
            var c_sum_1 : f32 = c_sum_0 + (bitcast<f32>((_S1447.w)));
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    var _S1448 : f32 = _S1443.c / max(count_3, 1.0f);
    var _S1449 : f32 = resamplingTarget(_S1443.f);
    var _S1450 : bool = count_3 == 0.0f;
    var _S1451 : f32 = select(0.0f, 1.0f, _S1450);
    var _S1452 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1429, 0.0f, vec4<u32>(u32(0)), _S1429, _S1429), 0.0f, _S1429, u32(0), _S1429, false);
    var sel_8 : Selection = _S1452;
    var _S1453 : u32 = (uniforms_uint.frame);
    var _S1454 : u32 = hash(_S1453);
    var _S1455 : u32 = global_invocation_id_2.x;
    var _S1456 : vec2<u32> = (uniforms_uint.render_size);
    var _S1457 : u32 = stream(_S1454, _S1455 + _S1456.x * global_invocation_id_2.y);
    var _S1458 : u32 = stream(_S1457, u32(195));
    sel_8.random_state = _S1458;
    t_14 = u32(0);
    var canonical_mis_0 : f32 = _S1451;
    loop
    {
        var _S1459 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1459)
        {
        }
        else
        {
            break;
        }
        var _S1460 : vec2<i32> = partner_0(_S1428, t_14);
        var neighbor_dom_0 : Domain = _S1430;
        var _S1461 : bool = (currentDomain((_S1460), &(neighbor_dom_0)));
        if(_S1461)
        {
            var _S1462 : Reservoir = (loadReservoir(reservoir_temp, (_S1460)));
            var _S1463 : vec4<u32> = (textureLoad(shift_data, (_S1460), (t_14), 0));
            var _S1464 : vec4<f32> = (bitcast<vec4<f32>>((_S1463)));
            var _S1465 : vec4<u32> = (textureLoad(shift_data, (_S1428), (t_14), 0));
            var _S1466 : vec4<f32> = (bitcast<vec4<f32>>((_S1465)));
            var _S1467 : f32 = (_S1462.c + _S1448) / c_sum_0;
            var _S1468 : bool = _S1449 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1468)
            {
                var _S1469 : f32 = _S1467 * _S1448 * _S1449;
                var _S1470 : f32 = _S1448 * _S1449;
                var _S1471 : f32 = resamplingTarget(_S1466.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1469 / (_S1470 + _S1462.c * _S1471);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1472 : f32 = resamplingTarget(_S1462.f);
            var _S1473 : vec3<f32> = _S1464.xyz;
            var _S1474 : Shift = Shift_x24init_0(_S1473, _S1464.w);
            var _S1475 : f32 = _S1467 * _S1462.c * _S1472;
            var _S1476 : f32 = _S1462.c * _S1472;
            var _S1477 : f32 = resamplingTarget(_S1473);
            offerShifted(&(sel_8), _S1462, _S1474, _S1475 / (_S1476 + _S1448 * _S1477));
            canonical_mis_0 = canonical_mis_1;
        }
        var t_16 : u32 = t_14 + u32(1);
        t_14 = t_16;
    }
    offerShifted(&(sel_8), _S1443, Shift_x24init_0(_S1443.f, 1.0f), canonical_mis_0);
    var _S1478 : Reservoir = finalize(sel_8, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1428), (_S1478), (dom_8.hit));
    textureStore(reservoir_prev_out, (_S1428), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_8.hit.uv))), u32(0), u32(0))));
    var _S1479 : Surface = (surfaceAt((dom_8.hit), (dom_8.x1), (sel_8.random_state)));
    var _S1480 : vec3<f32> = (normalize((dom_8.x0 - dom_8.x1)));
    var _S1481 : f32 = (sign((dot(_S1480, _S1479.smooth_n))));
    var _S1482 : vec3<f32> = _S1479.material.emissive * vec3<f32>(max(_S1481, 0.0f));
    var _S1483 : vec3<f32> = select(_S1482, _S1429, _S1479.skip);
    var _S1484 : vec3<f32> = clamp(sel_8.color + _S1483, vec3<f32>(-65519.0f), vec3<f32>(65519.0f));
    textureStore(compute_out, (_S1428), (u32(0)), (vec4<f32>(_S1484, 1.0f)));
    var _S1485 : u32 = (uniforms_uint.is_temporal);
    var _S1486 : bool = _S1485 == u32(1);
    if(_S1486)
    {
        textureStore(compute_out, (_S1428), (u32(1)), (vec4<f32>(dom_8.x1, f32(dom_8.hit.instance_index))));
    }
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1487 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    var _S1488 : bool = _S1487 != u32(4294967295);
    if(_S1488)
    {
        var _S1489 : vec2<i32> = vec2<i32>((vec2<u32>(_S1487, (_S1487 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1490 : vec3<f32> = vec3<f32>(0.0f);
        var _S1491 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1490, _S1490, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1490, 0.0f, vec4<u32>(u32(0)), _S1490, _S1490));
        var shift_job_0 : ShiftJob = _S1491;
        var _S1492 : u32 = (_S1487 >> (u32(28)));
        var _S1493 : bool = spatialJob_0(_S1489, _S1492, &(shift_job_0));
        var _S1494 : Shift = shift_0(shift_job_0.dom, shift_job_0.r);
        textureStore(shift_data_out, (_S1489), (_S1492), (vec4<u32>((bitcast<vec3<u32>>((_S1494.f))), (bitcast<u32>((_S1494.jac))))));
    }
    return;
}

fn restir_prepass_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1495 : vec2<i32> = vec2<i32>(global_invocation_id_3.xy);
    var _S1496 : array<u32, i32(3)>;
    spatialBins_0(_S1495, &(_S1496));
    var _S1497 : array<u32, i32(3)> = _S1496;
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
        var _S1498 : bool = (_S1497[t_17]) == u32(40);
        if(_S1498)
        {
            textureStore(shift_data_out, (_S1495), (t_17), (vec4<u32>(u32(0))));
        }
        var t_18 : u32 = t_17 + u32(1);
        t_17 = t_18;
    }
    queueShifts_0(_S1495, _S1497, global_invocation_id_3, local_invocation_index_5);
    return;
}

fn restir_count_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1499 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_4.xy), &(_S1499));
    countShifts_0(_S1499, local_invocation_index_6);
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1500 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    var _S1501 : bool = _S1500 != u32(4294967295);
    if(_S1501)
    {
        var _S1502 : vec2<i32> = vec2<i32>((vec2<u32>(_S1500, (_S1500 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1503 : vec2<i32> = storedNeighbor_0(_S1502);
        var _S1504 : u32 = (_S1500 >> (u32(28)));
        var _S1505 : Shift = temporalShiftAt_0(_S1502, _S1503, _S1504);
        textureStore(temporal_shifts_out, (_S1502), (_S1504), (vec4<u32>((bitcast<vec3<u32>>((_S1505.f))), (bitcast<u32>((_S1505.jac))))));
    }
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1506 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1507 : array<u32, i32(3)>;
    temporalBins_0(_S1506, &(_S1507));
    var _S1508 : array<u32, i32(3)> = _S1507;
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
        var _S1509 : bool = (_S1508[t_19]) == u32(40);
        if(_S1509)
        {
            textureStore(temporal_shifts_out, (_S1506), (t_19), (vec4<u32>(u32(0))));
        }
        var t_20 : u32 = t_19 + u32(1);
        t_19 = t_20;
    }
    queueShifts_0(_S1506, _S1508, global_invocation_id_5, local_invocation_index_8);
    return;
}

fn restir_temporal_count_0( global_invocation_id_6 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1510 : vec2<i32> = vec2<i32>(global_invocation_id_6.xy);
    var _S1511 : array<u32, i32(3)>;
    temporalBins_0(_S1510, &(_S1511));
    countShifts_0(_S1511, local_invocation_index_9);
    return;
}

fn restir_temporal_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1512 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1513 : vec3<f32> = vec3<f32>(0.0f);
    var _S1514 : Domain = Domain_x24init_0(_S1513, _S1513, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_9 : Domain = _S1514;
    var _S1515 : bool = (currentDomain((_S1512), &(dom_9)));
    var _S1516 : bool = !_S1515;
    if(_S1516)
    {
        var _S1517 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1513, 0.0f, vec4<u32>(u32(0)), _S1513, _S1513);
        storeReservoir(reservoir_temp_out, (_S1512), (_S1517), (dom_9.hit));
        return;
    }
    var _S1518 : Reservoir = (loadReservoir(reservoir_initial, (_S1512)));
    var _S1519 : bool = ((true));
    var _S1520 : bool = ((false));
    var _S1521 : bool;
    if(_S1520)
    {
        _S1521 = true;
    }
    else
    {
        _S1521 = !_S1519;
    }
    var _S1522 : vec2<i32>;
    if(_S1521)
    {
        var _S1523 : vec2<i32> = sampleNeighbor_0(_S1512, _S1518.seed);
        _S1522 = _S1523;
    }
    else
    {
        var _S1524 : vec2<i32> = storedNeighbor_0(_S1512);
        _S1522 = _S1524;
    }
    var _S1525 : bool = (_S1522.x) >= i32(0);
    var r_11 : Reservoir;
    if(_S1525)
    {
        var _S1526 : Reservoir = (loadReservoir(reservoir_prev, (_S1522)));
        var _S1527 : vec4<u32> = (textureLoad(duplication, (_S1522), 0, 0));
        var _S1528 : f32 = (bitcast<f32>((_S1527.x)));
        var _S1529 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1530 : bool = _S1529 == u32(1);
        var _S1531 : f32 = select(0.0f, _S1528, _S1530);
        var _S1532 : f32 = (mix((20.0f), (1.0f), (pow(_S1531, 0.10000000149011612f))));
        var _S1533 : f32 = min(_S1526.c, _S1532);
        var _S1534 : bool = ((false));
        var _S1535 : vec4<f32> = vec4<f32>(_S1526.f, 1.0f);
        var _S1536 : bool = !_S1534;
        if(_S1536)
        {
            _S1521 = _S1519;
        }
        else
        {
            _S1521 = false;
        }
        var to_current_0 : vec4<f32>;
        if(_S1521)
        {
            var _S1537 : vec4<u32> = (textureLoad(temporal_shifts, (_S1512), (u32(0)), 0));
            var _S1538 : vec4<f32> = (bitcast<vec4<f32>>((_S1537)));
            to_current_0 = _S1538;
        }
        else
        {
            if(_S1536)
            {
                var _S1539 : Shift = temporalShiftAt_0(_S1512, _S1522, u32(0));
                var _S1540 : vec4<f32> = vec4<f32>(_S1539.f, _S1539.jac);
                to_current_0 = _S1540;
            }
            else
            {
                to_current_0 = _S1535;
            }
        }
        var own_1 : Domain = _S1514;
        if(_S1534)
        {
            _S1521 = true;
        }
        else
        {
            var _S1541 : bool = ((false));
            var _S1542 : bool = !_S1541;
            if(_S1542)
            {
                _S1521 = (_S1518.w) > 0.0f;
            }
            else
            {
                _S1521 = false;
            }
            if(_S1521)
            {
                var _S1543 : bool = (storedDomain(reservoir_initial, (_S1512), &(own_1)));
                _S1521 = _S1543;
            }
            else
            {
                _S1521 = false;
            }
            if(_S1521)
            {
                var _S1544 : Domain = (previousDomain((_S1522)));
                var _S1545 : bool = sameDomain_0(_S1544, own_1);
                _S1521 = _S1545;
            }
            else
            {
                _S1521 = false;
            }
        }
        var _S1546 : vec4<f32> = vec4<f32>(_S1518.f, 1.0f);
        var _S1547 : bool = !_S1521;
        if(_S1547)
        {
            _S1521 = _S1519;
        }
        else
        {
            _S1521 = false;
        }
        var to_previous_0 : vec4<f32>;
        if(_S1521)
        {
            var _S1548 : vec4<u32> = (textureLoad(temporal_shifts, (_S1512), (u32(1)), 0));
            var _S1549 : vec4<f32> = (bitcast<vec4<f32>>((_S1548)));
            to_previous_0 = _S1549;
        }
        else
        {
            if(_S1547)
            {
                var _S1550 : Shift = temporalShiftAt_0(_S1512, _S1522, u32(1));
                var _S1551 : vec4<f32> = vec4<f32>(_S1550.f, _S1550.jac);
                to_previous_0 = _S1551;
            }
            else
            {
                to_previous_0 = _S1546;
            }
        }
        var _S1552 : f32 = resamplingTarget(_S1518.f);
        var _S1553 : f32 = resamplingTarget(_S1526.f);
        var _S1554 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1513, 0.0f, vec4<u32>(u32(0)), _S1513, _S1513), 0.0f, _S1513, u32(0), _S1513, false);
        var sel_9 : Selection = _S1554;
        var _S1555 : u32 = (uniforms_uint.frame);
        var _S1556 : u32 = hash(_S1555);
        var _S1557 : u32 = global_invocation_id_7.x;
        var _S1558 : vec2<u32> = (uniforms_uint.render_size);
        var _S1559 : u32 = stream(_S1556, _S1557 + _S1558.x * global_invocation_id_7.y);
        var _S1560 : u32 = stream(_S1559, u32(194));
        sel_9.random_state = _S1560;
        var _S1561 : f32 = _S1518.c * _S1552;
        var _S1562 : f32 = resamplingTarget(to_previous_0.xyz);
        var _S1563 : f32 = _S1561 / (_S1561 + _S1533 * _S1562);
        var _S1564 : f32 = _S1533 * _S1553;
        var _S1565 : vec3<f32> = to_current_0.xyz;
        var _S1566 : f32 = resamplingTarget(_S1565);
        var _S1567 : f32 = _S1564 / (_S1564 + _S1518.c * _S1566);
        var _S1568 : vec2<f32> = vec2<f32>(_S1563, _S1567);
        offerShifted(&(sel_9), _S1518, Shift_x24init_0(_S1518.f, 1.0f), _S1563);
        offerShifted(&(sel_9), _S1526, Shift_x24init_0(_S1565, to_current_0.w), _S1567);
        var _S1569 : Reservoir = finalize(sel_9, _S1518.c + _S1533);
        r_11 = _S1569;
    }
    else
    {
        r_11 = _S1518;
    }
    storeReservoir(reservoir_temp_out, (_S1512), (r_11), (dom_9.hit));
    return;
}

fn noiseOrigin( p_16 : vec2<u32>,  k_1 : u32) -> u32
{
    var _S1570 : u32 = ((((p_16.x) >> (u32(11)))) | ((((((p_16.y) >> (u32(11)))) << (u32(4))))));
    var _S1571 : u32 = u32(8192) + ((k_1 >> (u32(10)))) + ((_S1570 << (u32(20))));
    var _S1572 : u32 = (fkBlueNoiseSize());
    var _S1573 : vec2<u32> = noiseOffset(_S1571, _S1572);
    var _S1574 : vec2<u32> = ((p_16 + _S1573) & (vec2<u32>(u32(2047))));
    return ((((_S1574.x) | ((((_S1574.y) << (u32(11))))))) | (((((k_1 & (u32(1023)))) << (u32(22))))));
}

fn restir_initial_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1575 : vec2<u32> = global_invocation_id_8.xy;
    var _S1576 : vec2<i32> = vec2<i32>(_S1575);
    var _S1577 : vec3<f32> = vec3<f32>(0.0f);
    var _S1578 : Domain = Domain_x24init_0(_S1577, _S1577, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_10 : Domain = _S1578;
    var _S1579 : bool = (currentDomain((_S1576), &(dom_10)));
    var _S1580 : bool = !_S1579;
    if(_S1580)
    {
        var _S1581 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1577, 0.0f, vec4<u32>(u32(0)), _S1577, _S1577);
        storeReservoir(reservoir_initial_out, (_S1576), (_S1581), (dom_10.hit));
        return;
    }
    var _S1582 : u32 = (uniforms_uint.frame);
    var _S1583 : u32 = hash(_S1582);
    var _S1584 : u32 = global_invocation_id_8.x;
    var _S1585 : vec2<u32> = (uniforms_uint.render_size);
    var _S1586 : u32 = global_invocation_id_8.y;
    var _S1587 : u32 = stream(_S1583, _S1584 + _S1585.x * _S1586);
    var _S1588 : vec2<u32> = (uniforms_uint.render_size);
    var _S1589 : u32 = stream(_S1584 + _S1588.x * _S1586, u32(512));
    var _S1590 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1577, 0.0f, vec4<u32>(u32(0)), _S1577, _S1577);
    var _S1591 : Selection = Selection_x24init_0(_S1590, 0.0f, _S1577, u32(0), _S1577, false);
    var initial_0 : Selection = _S1591;
    var _S1592 : u32 = stream(_S1587, u32(193));
    initial_0.random_state = _S1592;
    var _S1593 : bool = ((true));
    var _S1594 : bool = !_S1593;
    initial_0.sums = _S1594;
    var _S1595 : u32 = stream(_S1587, u32(0));
    initial_0.r.seed = _S1595;
    var _S1596 : Hit = dom_10.hit;
    var _S1597 : u32 = (uniforms_uint.samples);
    var _S1598 : f32 = 1.0f / f32(_S1597);
    var hit_3 : Hit = _S1596;
    var i_6 : u32 = u32(0);
    var seen_0 : vec3<f32> = _S1577;
    loop
    {
        var _S1599 : u32 = (uniforms_uint.samples);
        if(i_6 < _S1599)
        {
        }
        else
        {
            break;
        }
        var r_12 : Reservoir = _S1590;
        var _S1600 : u32 = (uniforms_uint.frame);
        var _S1601 : u32 = (uniforms_uint.samples);
        var _S1602 : u32 = _S1600 * _S1601 + i_6;
        var _S1603 : u32 = noiseOrigin(_S1575, _S1602);
        r_12.seed = _S1603;
        var _S1604 : u32 = (insertBits((u32(0)), (u32(1)), (u32(24)), (u32(1))));
        var _S1605 : u32 = (insertBits((_S1604), (((_S1589 + _S1602 * u32(2654435769)) >> (u32(25)))), (u32(25)), (u32(7))));
        r_12.path = _S1605;
        var path_1 : Domain = dom_10;
        var _S1606 : bool = seedDomain_0(_S1576, r_12.seed, &(path_1));
        var _S1607 : bool = !_S1606;
        if(_S1607)
        {
            var _S1608 : vec3<f32> = (vec3<f32>(0.0f));
            var seen_1 : vec3<f32> = seen_0 + _S1608;
            seen_0 = seen_1;
            var i_7 : u32 = i_6 + u32(1);
            i_6 = i_7;
            continue;
        }
        var _S1609 : Shift = passWalk_0(path_1, r_12, false, _S1598, &(initial_0));
        var _S1610 : bool = (initial_0.r.seed) == (r_12.seed);
        var hit_4 : Hit;
        if(_S1610)
        {
            var _S1611 : Hit = path_1.hit;
            hit_4 = _S1611;
        }
        else
        {
            hit_4 = hit_3;
        }
        hit_3 = hit_4;
        var i_7 : u32 = i_6 + u32(1);
        i_6 = i_7;
    }
    var _S1612 : u32 = (uniforms_uint.samples);
    var seen_2 : vec3<f32> = seen_0 + initial_0.glow / vec3<f32>(f32(_S1612));
    var _S1613 : vec3<f32> = seen_2 + initial_0.color;
    var _S1614 : bool = initial_0.sums;
    var _S1615 : vec3<f32> = select(seen_2, _S1613, _S1614);
    _ = (vec4<f32>(_S1615, 1.0f));
    var _S1616 : Reservoir = finalize(initial_0, 1.0f);
    storeReservoir(reservoir_initial_out, (_S1576), (_S1616), (hit_3));
    return;
}

fn normal_distribution( state_4 : u32) -> Random
{
    var _S1617 : Random = pcg(state_4);
    var _S1618 : Random = pcg(_S1617.state);
    var _S1619 : f32 = 6.28318548202514648f * _S1617.value;
    var _S1620 : f32 = sqrt(-2.0f * clamp(log(_S1618.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1618.state, _S1620 * cos(_S1619));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_5 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1621 : RandomSphere;
    _S1621.state = state_5;
    _S1621.value = value_1;
    return _S1621;
}

fn random_sphere( state_6 : u32) -> RandomSphere
{
    var _S1622 : Random = normal_distribution(state_6);
    var _S1623 : Random = normal_distribution(_S1622.state);
    var _S1624 : Random = normal_distribution(_S1623.state);
    var _S1625 : vec3<f32> = (normalize((vec3<f32>(_S1622.value, _S1623.value, _S1624.value))));
    return RandomSphere_x24init_0(_S1624.state, _S1625);
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_11 : vec3<f32>) -> mat3x3<f32>
{
    var _S1626 : vec3<f32> = p1_0 - p0_0;
    var _S1627 : vec3<f32> = p2_0 - p0_0;
    var _S1628 : vec2<f32> = uv1_0 - uv0_0;
    var _S1629 : vec2<f32> = uv2_0 - uv0_0;
    var _S1630 : f32 = _S1628.x;
    var _S1631 : f32 = _S1629.y;
    var _S1632 : f32 = _S1628.y;
    var _S1633 : f32 = _S1629.x;
    var _S1634 : f32 = _S1630 * _S1631 - _S1632 * _S1633;
    var _S1635 : f32 = 1.0f / _S1634;
    var _S1636 : vec3<f32> = vec3<f32>(_S1635);
    var t_21 : vec3<f32> = (_S1626 * vec3<f32>(_S1631) - _S1627 * vec3<f32>(_S1632)) * _S1636;
    var _S1637 : vec3<f32> = (_S1627 * vec3<f32>(_S1630) - _S1626 * vec3<f32>(_S1633)) * _S1636;
    var _S1638 : vec3<f32> = t_21 - n_11 * vec3<f32>(dot(n_11, t_21));
    var _S1639 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_11);
    var _S1640 : bool = (dot(_S1638, _S1638)) > 0.0f;
    var _S1641 : vec3<f32> = select(_S1639, _S1638, _S1640);
    var _S1642 : vec3<f32> = (normalize((_S1641)));
    var _S1643 : bool = (dot(cross(n_11, _S1642), _S1637)) > 0.0f;
    var t_22 : vec3<f32>;
    if(_S1643)
    {
        var _S1644 : vec3<f32> = ((-(_S1642)));
        t_22 = _S1644;
    }
    else
    {
        t_22 = _S1642;
    }
    var _S1645 : vec3<f32> = cross(n_11, t_22);
    return mat3x3<f32>(t_22, _S1645, n_11);
}

fn tangentToWorldNormalMap( v_12 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_12)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_4 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1646 : vec3<f32> = t1_0 - t0_0;
    var _S1647 : vec3<f32> = t2_2 - t0_0;
    var _S1648 : vec3<f32> = t2_2 - t1_0;
    var _S1649 : f32 = min(length(_S1646), min(length(_S1647), length(_S1648)));
    var _S1650 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1651 : vec3<f32> = (normalize((n0_0)));
    var _S1652 : f32 = dot(geometry_n_4, _S1651);
    var _S1653 : vec3<f32> = (normalize((n1_0)));
    var _S1654 : f32 = dot(geometry_n_4, _S1653);
    var _S1655 : vec3<f32> = (normalize((n2_0)));
    var _S1656 : vec3<f32> = acos(abs(vec3<f32>(_S1652, _S1654, dot(geometry_n_4, _S1655))));
    var _S1657 : vec3<f32> = clamp(tan(_S1656), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1650 * _S1657, uvw_0), 0.0f, _S1649 * 0.125f);
}

fn straightThrough( material_27 : Material) -> vec3<f32>
{
    return vec3<f32>((material_27.transmission * (1.0f - material_27.metallic))) * material_27.albedo;
}

fn occluderTransmittance( toward_1 : vec3<f32>,  n_12 : vec3<f32>,  material_28 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var through_1 : vec3<f32>;
    if((material_28.ior) == 1.0f)
    {
        var _S1658 : vec3<f32> = straightThrough(material_28);
        through_1 = _S1658;
    }
    else
    {
        through_1 = vec3<f32>(0.0f);
    }
    var _S1659 : CoatFrame = coatFrame(material_28, n_12);
    var _S1660 : bool = (_S1659.ior) > 0.0f;
    if(_S1660)
    {
        var _S1661 : f32 = fresnel(abs(dot(_S1659.normal, toward_1)), 1.0f, _S1659.ior);
        var _S1662 : vec3<f32> = (mix((vec3<f32>(1.0f)), (vec3<f32>((1.0f - _S1661)) * material_28.coat_tint), (material_28.coat)));
        var through_2 : vec3<f32> = through_1 * _S1662;
        through_1 = through_2;
    }
    return through_1 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn walk_hook( dom_11 : Domain,  r_13 : Reservoir,  replay_3 : bool,  scale_4 : f32,  sel_10 : ptr<function, Selection>) -> Shift
{
    var _S1663 : Shift = walk_0(dom_11, r_13, replay_3, scale_4, &((*sel_10)));
    return _S1663;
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

fn noiseWhite( x_3 : u32,  y_1 : u32,  t_23 : u32,  size_1 : u32) -> u32
{
    var ranks_0 : array<u32, i32(4)>;
    var i_8 : u32 = u32(0);
    loop
    {
        if(i_8 < u32(4))
        {
        }
        else
        {
            break;
        }
        var _S1664 : u32 = size_1 - u32(1);
        var _S1665 : u32 = ((x_3 + size_1 / u32(2)) & (_S1664));
        var _S1666 : bool = i_8 < u32(2);
        var _S1667 : u32 = select(_S1665, x_3, _S1666);
        var l_3 : u32 = _S1667;
        var r_14 : u32 = y_1;
        var k_2 : u32 = u32(0);
        loop
        {
            if(k_2 < u32(4))
            {
            }
            else
            {
                break;
            }
            var _S1668 : u32 = hash((((((r_14 ^ (((t_23 << (u32(16))))))) ^ (((k_2 << (u32(28))))))) ^ (((((i_8 & (u32(1)))) << (u32(31)))))));
            var _S1669 : u32 = (l_3 ^ (((_S1668 & (_S1664)))));
            var k_3 : u32 = k_2 + u32(1);
            l_3 = r_14;
            r_14 = _S1669;
            k_2 = k_3;
        }
        var _S1670 : u32 = l_3 + r_14 * size_1;
        var _S1671 : u32 = size_1 * size_1;
        var _S1672 : u32;
        if(_S1671 >= u32(65536))
        {
            var _S1673 : u32 = _S1670 / (_S1671 / u32(65536));
            _S1672 = _S1673;
        }
        else
        {
            var _S1674 : u32 = u32(65536) / _S1671;
            _S1672 = _S1670 * _S1674;
        }
        ranks_0[i_8] = _S1672;
        var i_9 : u32 = i_8 + u32(1);
        i_8 = i_9;
    }
    var _S1675 : bool = (ranks_0[i32(0)]) == u32(65535);
    var _S1676 : bool;
    if(_S1675)
    {
        _S1676 = (ranks_0[i32(1)]) == u32(65535);
    }
    else
    {
        _S1676 = false;
    }
    var _S1677 : bool = (ranks_0[i32(2)]) == u32(65535);
    var _S1678 : bool;
    if(_S1677)
    {
        _S1678 = (ranks_0[i32(3)]) == u32(65535);
    }
    else
    {
        _S1678 = false;
    }
    if(_S1676)
    {
        _S1676 = (ranks_0[i32(3)]) != u32(65535);
    }
    else
    {
        _S1676 = false;
    }
    if(_S1676)
    {
        _S1676 = true;
    }
    else
    {
        if(_S1678)
        {
            _S1676 = (ranks_0[i32(1)]) != u32(65535);
        }
        else
        {
            _S1676 = false;
        }
    }
    var _S1679 : u32 = ranks_0[i32(0)];
    var _S1680 : u32 = ranks_0[i32(1)];
    var _S1681 : u32 = ranks_0[i32(3)];
    var _S1682 : u32 = select(_S1680, _S1681, _S1676);
    return (_S1679 | (((_S1682 << (u32(16))))));
}

fn noiseBlock( sweep_0 : u32,  colour_0 : u32,  block_0 : u32,  size_2 : u32) -> vec3<u32>
{
    var _S1683 : u32 = hash(sweep_0 * u32(7919) + u32(1));
    var _S1684 : u32 = size_2 / u32(16);
    var _S1685 : u32 = block_0 % _S1684;
    var _S1686 : u32 = block_0 / _S1684;
    var _S1687 : u32 = _S1686 % _S1684;
    var _S1688 : u32 = block_0 / (_S1684 * _S1684);
    var _S1689 : vec3<u32> = vec3<u32>(_S1685, _S1687, _S1688);
    var _S1690 : vec3<u32> = vec3<u32>((colour_0 & (u32(1))), (((colour_0 >> (u32(1)))) & (u32(1))), (colour_0 >> (u32(2))));
    return _S1689 * vec3<u32>(u32(16)) + _S1690 * vec3<u32>(u32(8)) + vec3<u32>((_S1683 & (u32(7))), (((_S1683 >> (u32(3)))) & (u32(7))), (((_S1683 >> (u32(6)))) & (u32(7))));
}

