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

fn Material_x24init_0( albedo_0 : vec3<f32>,  emissive_0 : vec3<f32>,  roughness_0 : f32,  metallic_0 : f32,  transmission_0 : f32,  ior_0 : f32,  absorption_0 : vec3<f32>,  specular_tint_0 : vec3<f32>,  specular_level_0 : f32,  translucent_0 : vec3<f32>,  sheen_0 : vec3<f32>,  sheen_roughness_0 : f32,  anisotropy_0 : f32,  anisotropic_rotation_0 : f32,  tangent_0 : vec3<f32>,  velvet_0 : f32,  dispersion_0 : f32) -> Material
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

fn dispersive( material_1 : Material) -> bool
{
    var _S20 : bool = (material_1.dispersion) > 0.0f;
    var _S21 : bool;
    if(_S20)
    {
        _S21 = (material_1.ior) != 1.0f;
    }
    else
    {
        _S21 = false;
    }
    return _S21;
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S22 : Random;
    _S22.state = state_0;
    _S22.value = value_0;
    return _S22;
}

fn pcg( state_1 : u32) -> Random
{
    var _S23 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S24 : u32 = hash(state_1);
    return Random_x24init_0(_S23, f32(_S24) / 4.294967296e+09f);
}

var<private> WAVELENGTH_CDF_0 : array<f32, i32(81)> = array<f32, i32(81)>( 0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996000528335571f, 0.99997997283935547f, 0.99998998641967773f, 0.99998998641967773f, 0.99998998641967773f, 1.0f, 1.0f, 1.0f, 1.0f );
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
        var _S25 : u32 = (low_0 + high_0 + u32(1)) / u32(2);
        var _S26 : bool = (WAVELENGTH_CDF_0[_S25]) <= u_0;
        if(_S26)
        {
            low_0 = _S25;
        }
        else
        {
            var _S27 : u32 = _S25 - u32(1);
            high_0 = _S27;
        }
    }
    var _S28 : u32 = low_0;
    var _S29 : f32 = WAVELENGTH_CDF_0[low_0 + u32(1)] - WAVELENGTH_CDF_0[low_0];
    return vec2<f32>(0.37999999523162842f + 0.00499999988824129f * (f32(low_0) + (u_0 - WAVELENGTH_CDF_0[_S28]) / _S29), _S29 / 0.00499999988824129f);
}

var<private> WAVELENGTH_WEIGHTS_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f );
fn wavelengthWeights( wavelength_0 : f32) -> vec3<f32>
{
    var _S30 : f32 = clamp((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S31 : u32 = min(u32(_S30), u32(79));
    var _S32 : u32 = u32(3) * _S31;
    var _S33 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S32], WAVELENGTH_WEIGHTS_0[_S32 + u32(1)], WAVELENGTH_WEIGHTS_0[_S32 + u32(2)]);
    var _S34 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S32 + u32(3)], WAVELENGTH_WEIGHTS_0[_S32 + u32(4)], WAVELENGTH_WEIGHTS_0[_S32 + u32(5)]);
    return _S33 + (_S34 - _S33) * vec3<f32>((_S30 - f32(_S31)));
}

fn dispersedIor( ior_1 : f32,  dispersion_1 : f32,  wavelength_1 : f32) -> f32
{
    var _S35 : f32 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    var _S36 : f32 = _S35 * (1.0f / (wavelength_1 * wavelength_1) - 2.89662933349609375f);
    var _S37 : bool = dispersion_1 > 0.0f;
    var _S38 : f32 = select(0.0f, _S36, _S37);
    return ior_1 + _S38;
}

fn vertexEta( material_2 : Material,  n_dot_v_0 : f32) -> vec2<f32>
{
    var _S39 : bool = n_dot_v_0 < 0.0f;
    var _S40 : f32 = select(1.0f, material_2.ior, _S39);
    var _S41 : f32 = select(material_2.ior, 1.0f, _S39);
    return vec2<f32>(_S40, _S41);
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S42 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S43 : f32 = eta_i_0 / eta_o_0 * _S42;
    var _S44 : bool = _S43 < 1.0f;
    var kr_0 : f32;
    if(_S44)
    {
        var _S45 : f32 = sqrt(max(0.0f, 1.0f - _S43 * _S43));
        var _S46 : bool = eta_i_0 == eta_o_0;
        var _S47 : f32 = select(_S45, cos_theta_0, _S46);
        var _S48 : f32 = eta_o_0 * cos_theta_0;
        var _S49 : f32 = eta_i_0 * _S47;
        var _S50 : f32 = (_S48 - _S49) / (_S48 + _S49);
        var _S51 : f32 = eta_i_0 * cos_theta_0;
        var _S52 : f32 = eta_o_0 * _S47;
        var _S53 : f32 = (_S51 - _S52) / (_S51 + _S52);
        var _S54 : f32 = (_S50 * _S50 + _S53 * _S53) / 2.0f;
        kr_0 = _S54;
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

fn neeDecision( material_3 : Material,  n_dot_v_1 : f32,  eta_i_1 : f32,  eta_o_1 : f32) -> bool
{
    var _S55 : f32 = fresnel(abs(n_dot_v_1), eta_i_1, eta_o_1);
    var _S56 : vec3<f32> = (mix((vec3<f32>(_S55)), (material_3.albedo), (material_3.metallic)));
    var _S57 : f32 = rgb_to_greyscale(_S56);
    var _S58 : f32 = max((1.0f - _S57) * (1.0f - material_3.metallic) * (1.0f - material_3.transmission), 0.0f);
    var _S59 : bool = _S58 > 0.03999999910593033f;
    var _S60 : bool;
    if(_S59)
    {
        _S60 = true;
    }
    else
    {
        _S60 = (material_3.roughness) > 0.10000000149011612f;
    }
    return _S60;
}

fn isTranslucent_0( material_4 : Material) -> bool
{
    var _S61 : f32 = rgb_to_greyscale(material_4.translucent);
    return _S61 > 0.0f;
}

fn emitted_0( emissive_1 : vec3<f32>,  dir_2 : vec3<f32>,  n_0 : vec3<f32>) -> vec3<f32>
{
    var _S62 : f32 = (sign((dot((vec3<f32>(0) - dir_2), n_0))));
    var _S63 : vec3<f32> = emissive_1 * vec3<f32>(max(_S62, 0.0f));
    var _S64 : bool = ((false));
    var _S65 : vec3<f32> = select(_S63, emissive_1, _S64);
    return _S65;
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
    var _S66 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S67 : bool = cos_a_0 > cos_b_0;
    var _S68 : f32 = select(_S66, 1.0f, _S67);
    return _S68;
}

fn importance( node_0 : LightBounds,  p_0 : vec3<f32>,  normal_0 : vec3<f32>) -> f32
{
    var _S69 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S70 : vec3<f32> = node_0.high - node_0.low;
    var _S71 : vec3<f32> = p_0 - _S69;
    var _S72 : vec3<f32> = (normalize((_S71)));
    var _S73 : f32 = dot(_S71, _S71);
    var _S74 : f32 = dot(_S70, _S70) / 4.0f;
    var _S75 : f32 = abs(dot(node_0.w, _S72));
    var _S76 : f32 = sine(node_0.cos_theta_o);
    var _S77 : f32 = sqrt(max(1.0f - _S74 / _S73, 0.0f));
    var _S78 : bool = _S73 < _S74;
    var _S79 : f32 = select(_S77, -1.0f, _S78);
    var _S80 : f32 = sine(_S79);
    var _S81 : f32 = sine(_S75);
    var _S82 : f32 = cosSubClamped(_S81, _S75, _S76, node_0.cos_theta_o);
    var _S83 : f32 = sine(_S75);
    var _S84 : f32 = _S83 * node_0.cos_theta_o - _S75 * _S76;
    var _S85 : bool = _S75 > (node_0.cos_theta_o);
    var _S86 : f32 = select(_S84, 0.0f, _S85);
    var _S87 : f32 = cosSubClamped(_S86, _S82, _S80, _S79);
    var _S88 : bool = _S87 <= 0.0f;
    if(_S88)
    {
        return 0.0f;
    }
    var _S89 : f32 = - dot(_S72, normal_0);
    var _S90 : f32 = node_0.phi * _S87 / max(_S73, length(_S70) / 2.0f);
    var _S91 : f32 = sine(_S89);
    var _S92 : f32 = cosSubClamped(_S91, _S89, _S80, _S79);
    var _S93 : bool = (dot(normal_0, normal_0)) == 0.0f;
    var _S94 : f32 = select(_S92, 1.0f, _S93);
    return max(_S90 * _S94, 0.0f);
}

fn childShare( first_0 : LightBounds,  second_0 : LightBounds,  p_1 : vec3<f32>,  normal_1 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S95 : f32 = importance(first_0, p_1, normal_1);
    var _S96 : f32 = importance(second_0, p_1, normal_1);
    var _S97 : vec2<f32> = vec2<f32>(_S95, _S96);
    var _S98 : f32 = _S97[child_0] / (_S95 + _S96);
    var _S99 : bool = (_S97[child_0]) > 0.0f;
    var _S100 : f32 = select(0.0f, _S98, _S99);
    return _S100;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_0 : f32,  p_2 : vec3<f32>) -> f32
{
    var _S101 : vec3<f32> = center_0 - p_2;
    var _S102 : f32 = radius_0 * radius_0 / dot(_S101, _S101);
    var _S103 : bool = _S102 >= 1.0f;
    if(_S103)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S102)) / (6.28318548202514648f * _S102);
}

fn solidAngle( probability_0 : f32,  normal_2 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    return 2.0f * probability_0 * pow(length(toward_0), 3.0f) / abs(dot(normal_2, toward_0));
}

fn lightPdf_0( origin_2 : vec3<f32>,  smooth_n_2 : vec3<f32>,  start_1 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S104 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S105 : vec2<u32> = _S104.xy;
    var n_1 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S105;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S106 : vec4<u32> = (access_light_tree(4u + 4u * (n_1)));
        if((_S106.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S107 : u32 = (access_light_tree(3u + 4u * (n_1)).w);
        var _S108 : u32 = n_1 + u32(1);
        var _S109 : LightBounds = (lightBounds((_S108)));
        var _S110 : LightBounds = (lightBounds((_S107)));
        var _S111 : u32 = trail_0.x;
        var _S112 : u32 = (_S111 & (u32(1)));
        var _S113 : f32 = childShare(_S109, _S110, origin_2, smooth_n_2, _S112);
        var probability_2 : f32 = probability_1 * _S113;
        var _S114 : bool = _S112 == u32(1);
        var _S115 : u32 = select(_S108, _S107, _S114);
        var _S116 : u32 = trail_0.y;
        var _S117 : vec2<u32> = vec2<u32>((((_S111 >> (u32(1)))) | (((_S116 << (u32(31)))))), (_S116 >> (u32(1))));
        n_1 = _S115;
        trail_0 = _S117;
        probability_1 = probability_2;
    }
    var _S118 : bool = (((_S104).z == (n_1)));
    var _S119 : bool = !_S118;
    var _S120 : bool;
    if(_S119)
    {
        _S120 = true;
    }
    else
    {
        var _S121 : LightBounds = (lightBounds((n_1)));
        var _S122 : f32 = importance(_S121, origin_2, smooth_n_2);
        _S120 = !(_S122 > 0.0f);
    }
    if(_S120)
    {
        _S120 = true;
    }
    else
    {
        var _S123 : bool = (dot(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S123)
        {
            _S120 = !((dot(smooth_n_2, light_point_0 - origin_2)) > 0.0f);
        }
        else
        {
            _S120 = false;
        }
    }
    if(_S120)
    {
        return 0.0f;
    }
    var _S124 : vec4<u32> = (access_light_tree(4u + 4u * (n_1)));
    var _S125 : bool = (_S124.x) == u32(2);
    if(_S125)
    {
        var _S126 : Light = (lights[(_S124.y)]);
        var _S127 : f32 = sphereDensity(_S126.position, _S126.variance, start_1);
        return probability_1 * _S127;
    }
    var _S128 : u32 = _S124.y;
    var _S129 : u32 = ((instance_uint[(_S128) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
    var _S130 : mat3x3<f32> = (worldTriangle((_S128), (_S129 + _S124.z)));
    var _S131 : f32 = solidAngle(probability_1, cross(_S130[i32(1)] - _S130[i32(0)], _S130[i32(2)] - _S130[i32(0)]), light_point_0 - start_1);
    return _S131;
}

fn powerHeuristic( a_0 : f32,  b_0 : f32) -> f32
{
    var _S132 : f32 = 1.0f / (1.0f + b_0 / a_0 * (b_0 / a_0));
    var _S133 : bool = b_0 > 0.0f;
    var _S134 : f32 = select(1.0f, _S132, _S133);
    return _S134;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_0 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S135 : u32 = (lightSlot((hit_0)));
    var _S136 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S135, light_point_1);
    var _S137 : f32 = powerHeuristic(vertex_0.pdf, _S136);
    return _S137;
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
    var _S138 : TreeSample;
    _S138.dir = dir_3;
    _S138.radiance = radiance_1;
    _S138.density = density_0;
    _S138.random_state = random_state_2;
    return _S138;
}

fn pickChild( first_1 : LightBounds,  second_1 : LightBounds,  p_3 : vec3<f32>,  normal_3 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S139 : f32 = importance(first_1, p_3, normal_3);
    var _S140 : f32 = importance(second_1, p_3, normal_3);
    var _S141 : vec2<f32> = vec2<f32>(_S139, _S140);
    var _S142 : bool = _S139 == 0.0f;
    var _S143 : bool;
    if(_S142)
    {
        _S143 = _S140 == 0.0f;
    }
    else
    {
        _S143 = false;
    }
    if(_S143)
    {
        return u32(2);
    }
    var _S144 : f32 = _S139 + _S140;
    var _S145 : bool = _S140 > 0.0f;
    if(_S145)
    {
        _S143 = ((*pick_0) * _S144) >= _S139;
    }
    else
    {
        _S143 = false;
    }
    var _S146 : u32 = select(u32(0), u32(1), _S143);
    var _S147 : f32 = min(((*pick_0) * _S144 - f32(_S146) * _S139) / _S141[_S146], 0.99999994039535522f);
    (*pick_0) = _S147;
    var _S148 : f32 = (*probability_3) * (_S141[_S146] / _S144);
    (*probability_3) = _S148;
    return _S146;
}

fn tangentToWorld( v_0 : vec3<f32>,  n_2 : vec3<f32>) -> vec3<f32>
{
    const a_1 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S149 : bool = (abs(dot(n_2, a_1))) > 0.9999847412109375f;
    var a_2 : vec3<f32>;
    if(_S149)
    {
        const _S150 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_2 = _S150;
    }
    else
    {
        a_2 = a_1;
    }
    var _S151 : vec3<f32> = (normalize((cross(n_2, a_2))));
    var _S152 : vec3<f32> = cross(n_2, _S151);
    return vec3<f32>(v_0.x) * _S151 + vec3<f32>(v_0.y) * n_2 + vec3<f32>(v_0.z) * _S152;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_4 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S153 : vec3<f32> = center_1 - p_4;
    var _S154 : f32 = radius_1 * radius_1 / dot(_S153, _S153);
    var _S155 : f32 = u1_0 * _S154 / (1.0f + sqrt(max(1.0f - _S154, 0.0f)));
    var _S156 : f32 = 2.0f * u1_0;
    var _S157 : bool = _S154 >= 1.0f;
    var _S158 : f32 = select(_S155, _S156, _S157);
    var _S159 : f32 = sqrt(max(_S158 * (2.0f - _S158), 0.0f));
    var _S160 : f32 = 6.28318548202514648f * u2_0;
    var _S161 : vec3<f32> = vec3<f32>(_S159 * cos(_S160), 1.0f - _S158, _S159 * sin(_S160));
    var _S162 : vec3<f32> = (normalize((_S153)));
    var _S163 : vec3<f32> = tangentToWorld(_S161, _S162);
    return _S163;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S164 : vec3<f32> = center_2 - ray_0.origin;
    var _S165 : f32 = dot(_S164, ray_0.unit_direction);
    var _S166 : f32 = dot(_S164, _S164) - _S165 * _S165;
    var _S167 : f32 = radius_3 * radius_3;
    var _S168 : bool = _S166 > _S167;
    if(_S168)
    {
        return 4.294967296e+09f;
    }
    var _S169 : f32 = sqrt(_S167 - _S166);
    var _S170 : f32 = _S165 - _S169;
    var _S171 : f32 = _S165 + _S169;
    var _S172 : bool = _S170 > 0.0000152587890625f;
    var _S173 : bool;
    if(_S172)
    {
        _S173 = _S170 < max_len_0;
    }
    else
    {
        _S173 = false;
    }
    if(_S173)
    {
        return _S170;
    }
    var _S174 : bool = _S171 > 0.0000152587890625f;
    if(_S174)
    {
        _S173 = _S171 < max_len_0;
    }
    else
    {
        _S173 = false;
    }
    if(_S173)
    {
        return _S171;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_3 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_offset_1 : f32,  light_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S175 : vec3<f32> = (normalize((light_dir_0)));
    var _S176 : bool = (dot(smooth_n_3, _S175)) < 0.0f;
    if(_S176)
    {
        return vec3<f32>(0.0f);
    }
    var _S177 : vec3<f32> = origin_3 + vec3<f32>(geometry_offset_1) * smooth_n_3;
    var _S178 : Ray = Ray_x24init_0(_S177, _S175);
    var _S179 : f32 = shadowLength(light_dir_0);
    var _S180 : vec3<f32> = (shadowTransmittance((_S178), (_S179)));
    return _S180;
}

fn sampleLightTree_0( origin_4 : vec3<f32>,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  geometry_offset_2 : f32,  sided_0 : bool,  init_random_state_0 : u32) -> TreeSample
{
    var _S181 : Random = pcg(init_random_state_0);
    var _S182 : Random = pcg(_S181.state);
    var _S183 : Random = pcg(_S182.state);
    var _S184 : vec3<f32> = vec3<f32>(0.0f);
    var _S185 : TreeSample = TreeSample_x24init_0(_S184, _S184, 0.0f, _S183.state);
    var sample_0 : TreeSample = _S185;
    var _S186 : vec3<f32> = select(smooth_n_4, _S184, sided_0);
    var _S187 : vec3<f32> = vec3<f32>(geometry_offset_2);
    var _S188 : vec3<f32> = origin_4 + _S187 * smooth_n_4;
    var pick_1 : f32 = _S181.value;
    var probability_4 : f32 = 1.0f;
    var n_3 : u32 = u32(0);
    loop
    {
        var _S189 : vec4<u32> = (access_light_tree(4u + 4u * (n_3)));
        if((_S189.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S190 : u32 = (access_light_tree(3u + 4u * (n_3)).w);
        var _S191 : u32 = n_3 + u32(1);
        var _S192 : LightBounds = (lightBounds((_S191)));
        var _S193 : LightBounds = (lightBounds((_S190)));
        var _S194 : u32 = pickChild(_S192, _S193, origin_4, _S186, &(pick_1), &(probability_4));
        var _S195 : bool = _S194 > u32(1);
        if(_S195)
        {
            return sample_0;
        }
        var _S196 : bool = _S194 == u32(1);
        var _S197 : u32 = select(_S191, _S190, _S196);
        n_3 = _S197;
    }
    var _S198 : bool = n_3 == u32(0);
    var _S199 : bool;
    if(_S198)
    {
        var _S200 : LightBounds = (lightBounds((u32(0))));
        var _S201 : f32 = importance(_S200, origin_4, _S186);
        _S199 = !(_S201 > 0.0f);
    }
    else
    {
        _S199 = false;
    }
    if(_S199)
    {
        return sample_0;
    }
    var _S202 : vec4<u32> = (access_light_tree(4u + 4u * (n_3)));
    var _S203 : bool = (_S202.x) == u32(2);
    var start_2 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    if(_S203)
    {
        var _S204 : Light = (lights[(_S202.y)]);
        if(sided_0)
        {
            var _S205 : f32 = (sign((dot(geometry_n_1, _S204.position - origin_4))));
            var lift_n_1 : vec3<f32> = smooth_n_4 * vec3<f32>(_S205);
            var _S206 : vec3<f32> = origin_4 + _S187 * lift_n_1;
            start_2 = _S206;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S188;
            lift_n_0 = smooth_n_4;
        }
        var _S207 : bool = (_S204.variance) == 0.0f;
        if(_S207)
        {
            var _S208 : vec3<f32> = _S204.position - start_2;
            var _S209 : vec3<f32> = (normalize((_S208)));
            sample_0.dir = _S209;
            var _S210 : vec3<f32> = _S204.color * vec3<f32>(_S204.intensity) / vec3<f32>((dot(_S208, _S208) * probability_4));
            sample_0.radiance = _S210;
            shadow_1 = _S208;
        }
        else
        {
            var _S211 : vec3<f32> = sampleSphere(_S204.position, _S204.variance, start_2, _S182.value, _S183.value);
            sample_0.dir = _S211;
            var _S212 : f32 = sphereDensity(_S204.position, _S204.variance, start_2);
            var _S213 : f32 = probability_4 * _S212;
            sample_0.density = _S213;
            var _S214 : vec3<f32> = pointLightRadiance(_S204.color, _S204.intensity, _S204.variance);
            var _S215 : vec3<f32> = _S214 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S215;
            var _S216 : f32 = raySphere_0(_S204.position, _S204.variance, Ray_x24init_0(start_2, sample_0.dir), 4.294967296e+09f);
            var _S217 : vec3<f32> = sample_0.dir * vec3<f32>(_S216);
            shadow_1 = _S217;
        }
    }
    else
    {
        var _S218 : u32 = _S202.y;
        var _S219 : u32 = ((instance_uint[(_S218) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S220 : u32 = _S219 + _S202.z;
        var _S221 : mat3x3<f32> = (worldTriangle((_S218), (_S220)));
        var _S222 : f32 = sqrt(_S182.value);
        var _S223 : vec2<f32> = vec2<f32>(_S222 * (1.0f - _S183.value), _S222 * _S183.value);
        var _S224 : vec3<f32> = (((_S221) * (vec3<f32>(1.0f - _S222, _S223))));
        if(sided_0)
        {
            var _S225 : f32 = (sign((dot(geometry_n_1, _S224 - origin_4))));
            var lift_n_2 : vec3<f32> = smooth_n_4 * vec3<f32>(_S225);
            var _S226 : vec3<f32> = origin_4 + _S187 * lift_n_2;
            start_2 = _S226;
            lift_n_0 = lift_n_2;
        }
        else
        {
            var _S227 : bool = !((dot(smooth_n_4, _S224 - origin_4)) > 0.0f);
            if(_S227)
            {
                return sample_0;
            }
            start_2 = _S188;
            lift_n_0 = smooth_n_4;
        }
        var _S228 : Surface = (surfaceAt((Hit_x24init_0(_S223, _S218, _S220, u32(0), 0.0f)), (_S224), (_S183.state)));
        sample_0.random_state = _S228.random_state;
        var _S229 : vec3<f32> = _S224 - start_2;
        var _S230 : vec3<f32> = (normalize((_S229)));
        sample_0.dir = _S230;
        var _S231 : f32 = solidAngle(probability_4, cross(_S221[i32(1)] - _S221[i32(0)], _S221[i32(2)] - _S221[i32(0)]), _S229);
        sample_0.density = _S231;
        var _S232 : vec3<f32> = emitted_0(_S228.material.emissive, sample_0.dir, _S228.smooth_n);
        var _S233 : vec3<f32> = select(_S232, _S184, _S228.skip);
        var _S234 : vec3<f32> = _S233 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S234;
        shadow_1 = _S229;
    }
    var _S235 : vec3<f32> = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_2, shadow_1);
    var _S236 : vec3<f32> = sample_0.radiance * _S235;
    var _S237 : bool = (all((_S235 == _S184)));
    var _S238 : vec3<f32> = select(_S236, _S184, _S237);
    sample_0.radiance = _S238;
    return sample_0;
}

struct AnisotropicFrame
{
     tangent : vec3<f32>,
     alphas : vec2<f32>,
};

fn AnisotropicFrame_x24init_0( tangent_1 : vec3<f32>,  alphas_0 : vec2<f32>) -> AnisotropicFrame
{
    var _S239 : AnisotropicFrame;
    _S239.tangent = tangent_1;
    _S239.alphas = alphas_0;
    return _S239;
}

fn anisotropicFrame( material_5 : Material,  n_i_0 : vec3<f32>) -> AnisotropicFrame
{
    var _S240 : f32 = material_5.roughness;
    var _S241 : f32 = _S240 * _S240;
    var _S242 : bool = (material_5.anisotropy) == 0.0f;
    var _S243 : bool;
    if(_S242)
    {
        _S243 = true;
    }
    else
    {
        _S243 = !(_S241 > 0.0f);
    }
    if(_S243)
    {
        return AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f));
    }
    var _S244 : vec3<f32> = material_5.tangent - n_i_0 * vec3<f32>(dot(n_i_0, material_5.tangent));
    var _S245 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_i_0);
    var _S246 : bool = (dot(_S244, _S244)) > 0.0f;
    var _S247 : vec3<f32> = select(_S245, _S244, _S246);
    var _S248 : vec3<f32> = (normalize((_S247)));
    var _S249 : f32 = 6.28318548202514648f * material_5.anisotropic_rotation;
    var _S250 : f32 = sqrt(1.0f - 0.89999997615814209f * abs(material_5.anisotropy));
    var _S251 : f32 = 1.0f / _S250;
    var _S252 : bool = (material_5.anisotropy) < 0.0f;
    var _S253 : f32 = select(_S250, _S251, _S252);
    return AnisotropicFrame_x24init_0(_S248 * vec3<f32>(cos(_S249)) + cross(n_i_0, _S248) * vec3<f32>(sin(_S249)), vec2<f32>(_S241 / _S253, _S241 * _S253));
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_1 : f32) -> SheenProfile
{
    var _S254 : SheenProfile;
    _S254.on = on_0;
    _S254.albedo = albedo_1;
    return _S254;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_1 : vec3<f32>,  n_i_1 : vec3<f32>,  material_6 : Material) -> SheenProfile
{
    var _S255 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S256 : f32 = rgb_to_greyscale(material_6.sheen);
    var _S257 : bool = _S256 > 0.0f;
    var profile_0 : SheenProfile;
    if(_S257)
    {
        var _S258 : f32 = clamp(sqrt(max(dot(n_i_1, v_1), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S259 : u32 = min(u32(_S258), u32(22));
        var _S260 : f32 = sqrt(0.05000000074505806f);
        var _S261 : f32 = sqrt(0.00999999977648258f);
        var _S262 : bool = (material_6.velvet) > 0.0f;
        var _S263 : f32 = select(_S260, _S261, _S262);
        var _S264 : f32 = (clamp(sqrt(max(material_6.sheen_roughness, 0.0f)), _S263, 1.0f) - _S263) / (1.0f - _S263) * 23.0f;
        var _S265 : u32 = min(u32(_S264), u32(22));
        var _S266 : u32 = _S259 * u32(24) + _S265;
        var _S267 : f32 = _S258 - f32(_S259);
        var _S268 : f32 = _S264 - f32(_S265);
        if(_S262)
        {
            var _S269 : u32 = _S266 + u32(24);
            var _S270 : f32 = VELVET_ALBEDO_0[_S266] + (VELVET_ALBEDO_0[_S269] - VELVET_ALBEDO_0[_S266]) * _S267;
            var _S271 : u32 = _S266 + u32(1);
            var _S272 : f32 = VELVET_ALBEDO_0[_S271] + (VELVET_ALBEDO_0[_S269 + u32(1)] - VELVET_ALBEDO_0[_S271]) * _S267;
            var _S273 : SheenProfile = SheenProfile_x24init_0(true, _S270 + (_S272 - _S270) * _S268);
            profile_0 = _S273;
        }
        else
        {
            var _S274 : u32 = _S266 + u32(24);
            var _S275 : f32 = SHEEN_ALBEDO_0[_S266] + (SHEEN_ALBEDO_0[_S274] - SHEEN_ALBEDO_0[_S266]) * _S267;
            var _S276 : u32 = _S266 + u32(1);
            var _S277 : f32 = SHEEN_ALBEDO_0[_S276] + (SHEEN_ALBEDO_0[_S274 + u32(1)] - SHEEN_ALBEDO_0[_S276]) * _S267;
            var _S278 : SheenProfile = SheenProfile_x24init_0(true, exp(_S275 + (_S277 - _S275) * _S268));
            profile_0 = _S278;
        }
    }
    else
    {
        profile_0 = _S255;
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
    var _S279 : BSDFLobes;
    _S279.v_dot_h = v_dot_h_0;
    _S279.n_dot_h = n_dot_h_0;
    _S279.refracted = refracted_0;
    _S279.F = F_0;
    _S279.F_greyscale = F_greyscale_0;
    _S279.reflect_weight = reflect_weight_0;
    _S279.diffuse_weight = diffuse_weight_0;
    _S279.refract_weight = refract_weight_0;
    _S279.p_diffuse = p_diffuse_0;
    _S279.p_reflect = p_reflect_0;
    _S279.p_refract = p_refract_0;
    _S279.translucent_share = translucent_share_0;
    _S279.sheen = sheen_1;
    _S279.p_sheen_velvet = p_sheen_velvet_0;
    _S279.view = view_0;
    _S279.tangent = tangent_2;
    _S279.alphas = alphas_1;
    _S279.visible = visible_0;
    return _S279;
}

fn anisotropicLocal( w_1 : vec3<f32>,  t_0 : vec3<f32>,  n_4 : vec3<f32>) -> vec3<f32>
{
    return vec3<f32>(dot(w_1, t_0), dot(w_1, cross(n_4, t_0)), dot(w_1, n_4));
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_0 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S280 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z))));
    var _S281 : f32 = _S280.x;
    var _S282 : f32 = _S280.y;
    var _S283 : f32 = _S281 * _S281 + _S282 * _S282;
    const _S284 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S285 : vec3<f32> = vec3<f32>(- _S282, _S281, 0.0f);
    var _S286 : f32 = (inverseSqrt((_S283)));
    var _S287 : vec3<f32> = _S285 * vec3<f32>(_S286);
    var _S288 : bool = _S283 > 0.0f;
    var _S289 : vec3<f32> = select(_S284, _S287, _S288);
    var _S290 : vec3<f32> = cross(_S280, _S289);
    var _S291 : f32 = sqrt(U1_0);
    var _S292 : f32 = 6.28318548202514648f * U2_0;
    var _S293 : f32 = _S291 * cos(_S292);
    var t2_0 : f32 = _S291 * sin(_S292);
    var _S294 : f32 = 0.5f * (1.0f + _S280.z);
    var t2_1 : f32 = (1.0f - _S294) * sqrt(max(0.0f, 1.0f - _S293 * _S293)) + _S294 * t2_0;
    var _S295 : vec3<f32> = vec3<f32>(_S293) * _S289 + vec3<f32>(t2_1) * _S290;
    var _S296 : f32 = ((_S293));
    var _S297 : f32 = ((_S293));
    var _S298 : vec3<f32> = _S295 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S296 * _S297 - t2_1 * t2_1))) * _S280;
    var _S299 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * _S298.x, alpha_0 * _S298.y, max(0.0f, _S298.z)))));
    return _S299;
}

fn worldToTangent( v_2 : vec3<f32>,  n_5 : vec3<f32>) -> vec3<f32>
{
    const a_3 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S300 : bool = (abs(dot(n_5, a_3))) > 0.9999847412109375f;
    var a_4 : vec3<f32>;
    if(_S300)
    {
        const _S301 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_4 = _S301;
    }
    else
    {
        a_4 = a_3;
    }
    var _S302 : vec3<f32> = (normalize((cross(n_5, a_4))));
    var _S303 : vec3<f32> = cross(n_5, _S302);
    return vec3<f32>(dot(v_2, _S302), dot(v_2, n_5), dot(v_2, _S303));
}

fn sampleHalfVector( v_3 : vec3<f32>,  n_i_2 : vec3<f32>,  alpha_1 : f32,  frame_0 : AnisotropicFrame,  random_state_3 : ptr<function, u32>) -> vec3<f32>
{
    var _S304 : Random = pcg((*random_state_3));
    var _S305 : Random = pcg(_S304.state);
    (*random_state_3) = _S305.state;
    var _S306 : f32 = frame_0.alphas.x;
    var _S307 : bool = _S306 > 0.0f;
    if(_S307)
    {
        var _S308 : vec3<f32> = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        var _S309 : f32 = frame_0.alphas.y;
        var _S310 : vec3<f32> = (normalize((vec3<f32>(_S306 * _S308.x, _S309 * _S308.y, _S308.z))));
        var _S311 : vec3<f32> = sampleGGXVNDF(_S310, 1.0f, _S304.value, _S305.value);
        var _S312 : vec3<f32> = (normalize((vec3<f32>(_S306 * _S311.x, _S309 * _S311.y, _S311.z))));
        return vec3<f32>(_S312.x) * frame_0.tangent + vec3<f32>(_S312.y) * cross(n_i_2, frame_0.tangent) + vec3<f32>(_S312.z) * n_i_2;
    }
    var _S313 : vec3<f32> = worldToTangent(v_3, n_i_2);
    var _S314 : vec3<f32> = sampleGGXVNDF(_S313.xzy, alpha_1, _S304.value, _S305.value);
    var _S315 : vec3<f32> = _S314.xzy;
    var _S316 : vec3<f32> = tangentToWorld(_S315, n_i_2);
    return _S316;
}

fn sampledHalf( in_dir_0 : vec3<f32>,  n_6 : vec3<f32>,  material_7 : Material,  random_state_4 : u32,  frame_1 : AnisotropicFrame) -> vec3<f32>
{
    var state_2 : u32 = random_state_4;
    var _S317 : vec3<f32> = ((-(in_dir_0)));
    var _S318 : f32 = (sign((dot(n_6, _S317))));
    var _S319 : f32 = material_7.roughness;
    var _S320 : vec3<f32> = sampleHalfVector(_S317, n_6 * vec3<f32>(_S318), _S319 * _S319, frame_1, &(state_2));
    return _S320;
}

fn refractedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>,  n_7 : vec3<f32>,  eta_i_2 : f32,  eta_o_2 : f32) -> vec3<f32>
{
    var _S321 : vec3<f32> = ((-(in_dir_1)));
    var _S322 : vec3<f32> = ((-(vec3<f32>(eta_i_2) * _S321 + vec3<f32>(eta_o_2) * out_dir_0)));
    var _S323 : vec3<f32> = (normalize((_S322)));
    var _S324 : f32 = (sign((dot(n_7, _S321))));
    var _S325 : f32 = (sign((dot(_S322, n_7 * vec3<f32>(_S324)))));
    return _S323 * vec3<f32>(_S325);
}

fn reflectedHalf( in_dir_2 : vec3<f32>,  out_dir_1 : vec3<f32>) -> vec3<f32>
{
    var _S326 : vec3<f32> = ((-(in_dir_2)));
    var _S327 : vec3<f32> = (normalize((_S326 + out_dir_1)));
    return _S327;
}

fn smithG1( alpha_2 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S328 : f32 = alpha_2 * alpha_2;
    var _S329 : f32 = 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S328 + (1.0f - _S328) * n_dot_x_0 * n_dot_x_0));
    var _S330 : bool = alpha_2 > 0.0f;
    var _S331 : f32 = select(1.0f, _S329, _S330);
    return _S331;
}

fn anisotropicG1( w_2 : vec3<f32>,  alphas_2 : vec2<f32>) -> f32
{
    var _S332 : f32 = max(w_2.z, 0.0f);
    return 2.0f * _S332 / (_S332 + length(vec3<f32>(alphas_2.x * w_2.x, alphas_2.y * w_2.y, _S332)));
}

fn anisotropicD( h_0 : vec3<f32>,  alphas_3 : vec2<f32>) -> f32
{
    var _S333 : f32 = alphas_3.x;
    var _S334 : f32 = h_0.x / _S333;
    var _S335 : f32 = alphas_3.y;
    var _S336 : f32 = h_0.y / _S335;
    var _S337 : f32 = h_0.z;
    var _S338 : f32 = _S334 * _S334 + _S336 * _S336 + _S337 * _S337;
    return 1.0f / max(3.14159274101257324f * _S333 * _S335 * _S338 * _S338, 1.17549435082228751e-38f);
}

fn bsdfLobes( in_dir_3 : vec3<f32>,  v_4 : vec3<f32>,  n_i_3 : vec3<f32>,  ggx_n_0 : vec3<f32>,  material_8 : Material,  eta_i_3 : f32,  eta_o_3 : f32,  frame_2 : AnisotropicFrame,  sheen_profile_0 : SheenProfile) -> BSDFLobes
{
    var _S339 : f32 = dot(ggx_n_0, v_4);
    var _S340 : f32 = dot(n_i_3, ggx_n_0);
    var _S341 : f32 = eta_i_3 / eta_o_3;
    var _S342 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S341))));
    var _S343 : f32 = min(sqrt(material_8.specular_level) * abs(eta_i_3 - eta_o_3) / (eta_i_3 + eta_o_3), 0.9999847412109375f);
    var _S344 : f32 = _S343 * _S343;
    var _S345 : f32 = (1.0f + _S343) / (1.0f - _S343);
    var _S346 : f32 = abs(_S339);
    var _S347 : bool = eta_i_3 > eta_o_3;
    var _S348 : f32 = select(1.0f, _S345, _S347);
    var _S349 : f32 = select(_S345, 1.0f, _S347);
    var _S350 : f32 = fresnel(_S346, _S348, _S349);
    var _S351 : bool = (eta_i_3 * eta_i_3 * (1.0f - _S339 * _S339)) >= (eta_o_3 * eta_o_3);
    var _S352 : vec3<f32> = material_8.specular_tint * vec3<f32>(_S344);
    var _S353 : vec3<f32> = vec3<f32>(1.0f);
    var _S354 : vec3<f32> = _S352 + (_S353 - _S352) * vec3<f32>((_S350 - _S344)) / vec3<f32>((1.0f - _S344));
    var _S355 : vec3<f32> = vec3<f32>(1.0f);
    var _S356 : vec3<f32> = select(_S354, _S355, _S351);
    var _S357 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_2 : vec3<f32>;
    var view_1 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S358 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S359 : vec3<f32> = _S353 - material_8.sheen * vec3<f32>(_S358);
        var _S360 : f32 = rgb_to_greyscale(material_8.sheen);
        var _S361 : f32 = _S360 * _S358;
        var _S362 : vec3<f32> = material_8.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S359;
        sheen_component_0 = _S361;
        sheen_2 = _S362;
        view_1 = v_4;
    }
    else
    {
        scale_0 = _S355;
        sheen_component_0 = 0.0f;
        sheen_2 = _S357;
        view_1 = _S357;
    }
    var _S363 : f32 = frame_2.alphas.x;
    var _S364 : f32 = sqrt(min(_S363, frame_2.alphas.y));
    var _S365 : bool = _S363 > 0.0f;
    var _S366 : f32 = select(material_8.roughness, _S364, _S365);
    var _S367 : f32 = _S366 * _S366;
    var _S368 : f32 = pow(_S367, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S367) / (1.0f + 1.28094995021820068f * _S367);
    var _S369 : bool = _S367 > 0.0f;
    var _S370 : f32 = select(0.0f, _S368, _S369);
    var _S371 : f32 = clamp(dot(n_i_3, v_4), 0.0f, 1.0f);
    var _S372 : f32 = _S367 * _S366;
    var _S373 : f32 = min(1.00064504146575928f - _S366 * (0.00375499995425344f + _S371 * (-0.04133399948477745f + _S371 * (-0.90938502550125122f + _S371 * 0.35275399684906006f))) - _S367 * (0.27602800726890564f + _S371 * (1.27023398876190186f + _S371 * 0.04740000143647194f)) - _S372 * (0.31452900171279907f - _S371 * 0.34830701351165771f) + _S372 * _S366 * 0.27229699492454529f, 1.0f);
    var _S374 : vec3<f32> = min(_S353 / (_S353 - material_8.albedo * vec3<f32>(_S370)), vec3<f32>((1.0f / max(_S373, 0.0000152587890625f))));
    var _S375 : vec3<f32> = (mix((_S356), (material_8.albedo * _S374), (material_8.metallic)));
    var F_1 : vec3<f32> = _S375 * scale_0;
    var _S376 : f32 = rgb_to_greyscale(F_1);
    var _S377 : vec3<f32> = reflect(in_dir_3, ggx_n_0);
    var _S378 : f32 = smithG1(material_8.roughness * material_8.roughness, max(dot(n_i_3, _S377), 0.0f));
    var G1_l_0 : f32;
    if(_S365)
    {
        var _S379 : vec3<f32> = anisotropicLocal(_S377, frame_2.tangent, n_i_3);
        var _S380 : f32 = anisotropicG1(_S379, frame_2.alphas);
        G1_l_0 = _S380;
    }
    else
    {
        G1_l_0 = _S378;
    }
    var _S381 : f32 = 1.0f - material_8.metallic;
    var _S382 : vec3<f32> = vec3<f32>(((1.0f - material_8.transmission) * _S381)) * (_S353 - _S356 * vec3<f32>(G1_l_0)) * scale_0;
    var _S383 : vec3<f32> = vec3<f32>((material_8.transmission * _S381)) * (_S353 - _S356) * scale_0;
    var _S384 : f32 = max(_S376, 0.0f);
    var _S385 : f32 = rgb_to_greyscale(_S382);
    var _S386 : f32 = max(_S385, 0.0f);
    var _S387 : f32 = rgb_to_greyscale(_S383);
    var _S388 : f32 = (sign((length(_S342))));
    var _S389 : f32 = max(_S387 * _S388, 0.0f);
    var _S390 : f32 = _S384 + _S386 + _S389;
    var _S391 : f32 = min(sheen_component_0, 1.0f);
    var _S392 : bool = sheen_component_0 > 0.0f;
    var _S393 : bool;
    if(_S392)
    {
        _S393 = !(_S390 > 0.0f);
    }
    else
    {
        _S393 = false;
    }
    var _S394 : f32 = select(_S391, 1.0f, _S393);
    var _S395 : f32 = (1.0f - _S394) / max(_S390, 0.0000152587890625f);
    var _S396 : f32 = _S386 * _S395;
    var _S397 : f32 = _S384 * _S395;
    var _S398 : f32 = _S389 * _S395;
    var visible_1 : f32;
    if(_S365)
    {
        var _S399 : vec3<f32> = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        var _S400 : f32 = anisotropicG1(_S399, frame_2.alphas);
        var _S401 : vec3<f32> = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        var _S402 : f32 = anisotropicD(_S401, frame_2.alphas);
        var _S403 : f32 = _S400 * _S402;
        visible_1 = _S403;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S339, _S340, _S342, F_1, _S376, 1.0f, _S382, _S383, _S396, _S397, _S398, 0.0f, sheen_2, _S394, view_1, frame_2.tangent, frame_2.alphas, visible_1);
}

fn translucentShare( material_9 : Material) -> f32
{
    var _S404 : f32 = rgb_to_greyscale(material_9.translucent);
    var _S405 : f32 = rgb_to_greyscale(material_9.albedo);
    var _S406 : f32 = _S404 / (_S405 + _S404);
    var _S407 : bool = _S404 > 0.0f;
    var _S408 : f32 = select(0.0f, _S406, _S407);
    return _S408;
}

fn diffusePDF( n_i_dot_l_0 : f32,  l_dot_h_0 : f32,  n_i_dot_v_0 : f32,  alpha_3 : f32,  lobes_0 : BSDFLobes,  eta_i_4 : f32,  eta_o_4 : f32) -> f32
{
    var _S409 : f32 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S410 : f32 = lobes_0.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S411 : f32 = 1.0f - lobes_0.translucent_share;
    var _S412 : bool = n_i_dot_l_0 < 0.0f;
    var _S413 : f32 = select(_S411, lobes_0.translucent_share, _S412);
    var _S414 : f32 = _S410 * _S413;
    var _S415 : bool = (lobes_0.translucent_share) > 0.0f;
    var _S416 : f32 = select(_S409, _S414, _S415);
    var _S417 : bool = n_i_dot_v_0 > 0.0f;
    var _S418 : f32 = select(0.0f, _S416, _S417);
    return _S418;
}

fn diffuseBSDF( l_0 : vec3<f32>,  n_i_4 : vec3<f32>,  alpha_4 : f32,  material_10 : Material,  lobes_1 : BSDFLobes) -> vec3<f32>
{
    var _S419 : bool = (dot(n_i_4, l_0)) < 0.0f;
    var _S420 : vec3<f32> = select(material_10.albedo, material_10.translucent, _S419);
    var _S421 : f32 = 1.0f - lobes_1.translucent_share;
    var _S422 : f32 = select(_S421, lobes_1.translucent_share, _S419);
    var _S423 : vec3<f32> = _S420 / vec3<f32>(_S422);
    var _S424 : bool = (lobes_1.translucent_share) > 0.0f;
    var _S425 : vec3<f32> = select(material_10.albedo, _S423, _S424);
    return lobes_1.diffuse_weight * _S425 / vec3<f32>(lobes_1.p_diffuse);
}

fn trowbridgeReitz( alpha_5 : f32,  n_dot_h_1 : f32) -> f32
{
    var _S426 : f32 = alpha_5 * alpha_5;
    var _S427 : f32 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S426 * n_dot_h_1 * n_dot_h_1;
    return _S426 / max(3.14159274101257324f * _S427 * _S427, 1.17549435082228751e-38f);
}

fn vndfPDF( n_i_dot_v_1 : f32,  alpha_6 : f32,  lobes_2 : BSDFLobes) -> f32
{
    var _S428 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S429 : f32 = _S428 * lobes_2.v_dot_h;
    var _S430 : f32 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    var _S431 : f32 = _S429 * _S430 / n_i_dot_v_1;
    var _S432 : bool = alpha_6 > 0.0f;
    var _S433 : bool;
    if(_S432)
    {
        _S433 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S433 = false;
    }
    if(_S433)
    {
        _S433 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S433 = false;
    }
    if(_S433)
    {
        _S433 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S433 = false;
    }
    var _S434 : f32 = select(0.0f, _S431, _S433);
    var _S435 : bool = (lobes_2.alphas.x) > 0.0f;
    var pdf_h_0 : f32;
    if(_S435)
    {
        var _S436 : f32 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        var _S437 : bool = (lobes_2.v_dot_h) > 0.0f;
        if(_S437)
        {
            _S433 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S433 = false;
        }
        if(_S433)
        {
            _S433 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S433 = false;
        }
        var _S438 : f32 = select(0.0f, _S436, _S433);
        pdf_h_0 = _S438;
    }
    else
    {
        pdf_h_0 = _S434;
    }
    return pdf_h_0;
}

fn refractPDF( n_i_dot_l_1 : f32,  l_dot_h_1 : f32,  n_i_dot_v_2 : f32,  alpha_7 : f32,  lobes_3 : BSDFLobes,  eta_i_5 : f32,  eta_o_5 : f32) -> f32
{
    var _S439 : f32 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    var _S440 : f32 = eta_i_5 * lobes_3.v_dot_h + eta_o_5 * l_dot_h_1;
    var _S441 : f32 = lobes_3.p_refract * _S439 * eta_o_5 * eta_o_5 * abs(l_dot_h_1) / (_S440 * _S440);
    var _S442 : bool = eta_i_5 != eta_o_5;
    var _S443 : bool;
    if(_S442)
    {
        _S443 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S443 = false;
    }
    var _S444 : f32 = select(0.0f, _S441, _S443);
    return _S444;
}

fn refractBSDF( l_1 : vec3<f32>,  n_i_5 : vec3<f32>,  alpha_8 : f32,  material_11 : Material,  lobes_4 : BSDFLobes) -> vec3<f32>
{
    var _S445 : f32 = - dot(n_i_5, l_1);
    var _S446 : f32 = smithG1(alpha_8, max(_S445, 0.0f));
    var _S447 : bool = (lobes_4.alphas.x) > 0.0f;
    var G1_l_1 : f32;
    if(_S447)
    {
        var _S448 : vec3<f32> = ((-(n_i_5)));
        var _S449 : vec3<f32> = anisotropicLocal(l_1, lobes_4.tangent, _S448);
        var _S450 : f32 = anisotropicG1(_S449, lobes_4.alphas);
        G1_l_1 = _S450;
    }
    else
    {
        G1_l_1 = _S446;
    }
    return lobes_4.refract_weight * vec3<f32>(G1_l_1) * sqrt(material_11.albedo) / vec3<f32>(lobes_4.p_refract);
}

fn sheenVelvetPDF( n_i_dot_l_2 : f32,  l_dot_h_2 : f32,  n_i_dot_v_3 : f32,  alpha_9 : f32,  lobes_5 : BSDFLobes,  eta_i_6 : f32,  eta_o_6 : f32) -> f32
{
    var _S451 : f32 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S452 : bool = n_i_dot_l_2 > 0.0f;
    var _S453 : bool;
    if(_S452)
    {
        _S453 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S453 = false;
    }
    var _S454 : f32 = select(0.0f, _S451, _S453);
    return _S454;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  n_i_6 : vec3<f32>,  alpha_10 : f32,  material_12 : Material,  lobes_6 : BSDFLobes) -> vec3<f32>
{
    var _S455 : vec3<f32> = (normalize((l_2 + lobes_6.view)));
    var _S456 : f32 = dot(n_i_6, _S455);
    var _S457 : f32 = max(dot(n_i_6, l_2), 0.0f);
    var _S458 : f32 = max(dot(n_i_6, lobes_6.view), 0.0f);
    var _S459 : f32 = 1.0f / max(material_12.sheen_roughness, 0.05000000074505806f);
    var _S460 : f32 = 1.0f - _S456 * _S456;
    var _S461 : f32 = (2.0f + _S459) * pow(max(_S460, 0.0f), 0.5f * _S459) * 0.5f * 0.31830987334251404f / max(4.0f * (_S457 + _S458 - _S457 * _S458), 0.0000152587890625f);
    var _S462 : bool = (material_12.velvet) > 0.0f;
    var f_2 : f32;
    if(_S462)
    {
        var _S463 : f32 = max(material_12.sheen_roughness, 0.00999999977648258f);
        var _S464 : f32 = _S463 * _S463;
        var _S465 : f32 = max(_S460, 0.0000152587890625f);
        var _S466 : f32 = exp(- _S456 * _S456 / (_S465 * _S464)) / (3.14159274101257324f * _S464 * _S465 * _S465) * min(1.0f, 2.0f * _S456 * min(_S457, _S458) / max(abs(dot(_S455, lobes_6.view)), 0.0000152587890625f)) / max(4.0f * _S457 * _S458, 0.0000152587890625f);
        f_2 = _S466;
    }
    else
    {
        f_2 = _S461;
    }
    return lobes_6.sheen * vec3<f32>((f_2 * _S457 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet));
}

fn reflectPDF( n_i_dot_l_3 : f32,  l_dot_h_3 : f32,  n_i_dot_v_4 : f32,  alpha_11 : f32,  lobes_7 : BSDFLobes,  eta_i_7 : f32,  eta_o_7 : f32) -> f32
{
    var _S467 : f32 = vndfPDF(n_i_dot_v_4, alpha_11, lobes_7);
    var _S468 : f32 = lobes_7.p_reflect * _S467 / (4.0f * lobes_7.v_dot_h);
    var _S469 : bool = _S467 > 0.0f;
    var _S470 : f32 = select(0.0f, _S468, _S469);
    return _S470;
}

fn reflectBSDF( l_3 : vec3<f32>,  n_i_7 : vec3<f32>,  alpha_12 : f32,  material_13 : Material,  lobes_8 : BSDFLobes) -> vec3<f32>
{
    var _S471 : f32 = dot(n_i_7, l_3);
    var _S472 : f32 = smithG1(alpha_12, max(_S471, 0.0f));
    var _S473 : bool = (lobes_8.alphas.x) > 0.0f;
    var G1_l_2 : f32;
    if(_S473)
    {
        var _S474 : vec3<f32> = anisotropicLocal(l_3, lobes_8.tangent, n_i_7);
        var _S475 : f32 = anisotropicG1(_S474, lobes_8.alphas);
        G1_l_2 = _S475;
    }
    else
    {
        G1_l_2 = _S472;
    }
    return vec3<f32>((lobes_8.reflect_weight * G1_l_2)) * lobes_8.F / vec3<f32>(lobes_8.p_reflect);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_8 : vec3<f32>,  material_14 : Material,  eta_i_8 : f32,  eta_o_8 : f32,  refracted_1 : bool,  random_state_5 : u32,  throughputs_0 : ptr<function, array<vec3<f32>, i32(5)>>,  pdfs_0 : ptr<function, array<f32, i32(5)>>) -> vec3<f32>
{
    var ggx_n_1 : vec3<f32>;
    var _S476 : vec3<f32> = ((-(in_dir_4)));
    var _S477 : f32 = dot(n_8, _S476);
    var _S478 : f32 = (sign((_S477)));
    var _S479 : vec3<f32> = n_8 * vec3<f32>(_S478);
    var _S480 : AnisotropicFrame = anisotropicFrame(material_14, _S479);
    var _S481 : f32 = dot(_S479, out_dir_2);
    var _S482 : f32 = material_14.roughness;
    var _S483 : f32 = _S482 * _S482;
    var _S484 : SheenProfile = sheenProfile(_S476, _S479, material_14);
    var _S485 : f32 = rgb_to_greyscale(material_14.translucent);
    var _S486 : bool = _S485 > 0.0f;
    var _S487 : bool = (dot(n_8, out_dir_2) * _S477) < 0.0f;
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
        var _S488 : vec3<f32> = vec3<f32>(0.0f);
        (*throughputs_0)[i_0] = _S488;
        (*pdfs_0)[i_0] = 0.0f;
        var i_1 : u32 = i_0 + u32(1);
        i_0 = i_1;
    }
    var _S489 : vec3<f32> = vec3<f32>(0.0f);
    var _S490 : BSDFLobes = BSDFLobes_x24init_0(0.0f, 0.0f, _S489, _S489, 0.0f, 0.0f, _S489, _S489, 0.0f, 0.0f, 0.0f, 0.0f, _S489, 0.0f, _S489, _S489, vec2<f32>(0.0f), 0.0f);
    var lobe_terms_0 : BSDFLobes = _S490;
    var half_of_0 : u32 = u32(4294967295);
    var ggx_n_2 : vec3<f32> = _S489;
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
        var _S491 : u32;
        if(i_0 == u32(3))
        {
            _S491 = u32(4);
        }
        else
        {
            if(i_0 == u32(4))
            {
                _S491 = u32(6);
            }
            else
            {
                _S491 = i_0;
            }
        }
        var _S492 : bool = _S491 == u32(0);
        var _S493 : bool;
        if(_S492)
        {
            _S493 = _S486;
        }
        else
        {
            _S493 = false;
        }
        var _S494 : bool;
        if(_S493)
        {
            _S494 = _S487;
        }
        else
        {
            _S494 = _S491 == u32(1);
        }
        var _S495 : bool = _S494 != refracted_1;
        if(_S495)
        {
            ggx_n_1 = ggx_n_2;
            var i_2 : u32 = i_0 + u32(1);
            ggx_n_2 = ggx_n_1;
            i_0 = i_2;
            continue;
        }
        var _S496 : u32;
        if(_S491 == u32(6))
        {
            _S496 = u32(0);
        }
        else
        {
            if(_S491 == u32(4))
            {
                _S496 = u32(2);
            }
            else
            {
                _S496 = _S491;
            }
        }
        var _S497 : bool = _S496 != half_of_0;
        var half_of_1 : u32;
        if(_S497)
        {
            var _S498 : bool = _S496 == u32(0);
            if(_S498)
            {
                var _S499 : vec3<f32> = sampledHalf(in_dir_4, n_8, material_14, random_state_5, _S480);
                ggx_n_1 = _S499;
            }
            else
            {
                var _S500 : bool = _S496 == u32(1);
                if(_S500)
                {
                    var _S501 : vec3<f32> = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_8, eta_o_8);
                    ggx_n_1 = _S501;
                }
                else
                {
                    var _S502 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S502;
                }
            }
            var _S503 : vec3<f32> = ((-(in_dir_4)));
            var _S504 : BSDFLobes = bsdfLobes(in_dir_4, _S503, _S479, ggx_n_1, material_14, eta_i_8, eta_o_8, _S480, _S484);
            lobe_terms_0 = _S504;
            var _S505 : f32 = translucentShare(material_14);
            lobe_terms_0.translucent_share = _S505;
            half_of_1 = _S496;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S491)
        {
        case u32(0):
            {
                var _S506 : f32 = diffusePDF(_S481, 0.0f, abs(_S477), _S483, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(0)] = _S506;
                var _S507 : vec3<f32> = diffuseBSDF(out_dir_2, _S479, _S483, material_14, lobe_terms_0);
                (*throughputs_0)[i32(0)] = _S507;
            }
        case u32(1):
            {
                var _S508 : f32 = refractPDF(_S481, dot(out_dir_2, ggx_n_1), abs(_S477), _S483, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(1)] = _S508;
                var _S509 : vec3<f32> = refractBSDF(out_dir_2, _S479, _S483, material_14, lobe_terms_0);
                (*throughputs_0)[i32(1)] = _S509;
            }
        case u32(4):
            {
                var _S510 : f32 = sheenVelvetPDF(_S481, 0.0f, abs(_S477), _S483, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(3)] = _S510;
                var _S511 : vec3<f32> = sheenVelvetBSDF(out_dir_2, _S479, _S483, material_14, lobe_terms_0);
                (*throughputs_0)[i32(3)] = _S511;
            }
        default :
            {
                var _S512 : f32 = reflectPDF(_S481, 0.0f, abs(_S477), _S483, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[i32(2)] = _S512;
                var _S513 : vec3<f32> = reflectBSDF(out_dir_2, _S479, _S483, material_14, lobe_terms_0);
                (*throughputs_0)[i32(2)] = _S513;
            }
        }
        half_of_0 = half_of_1;
        var i_2 : u32 = i_0 + u32(1);
        ggx_n_2 = ggx_n_1;
        i_0 = i_2;
    }
    i_0 = u32(0);
    ggx_n_1 = _S489;
    loop
    {
        if(i_0 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S514 : bool = ((*pdfs_0)[i_0]) > 0.0f;
        if(_S514)
        {
            var f_3 : vec3<f32> = ggx_n_1 + (*throughputs_0)[i_0] * vec3<f32>((*pdfs_0)[i_0]);
            ggx_n_1 = f_3;
        }
        var i_3 : u32 = i_0 + u32(1);
        i_0 = i_3;
    }
    return ggx_n_1;
}

fn lightBSDF_0( in_dir_5 : vec3<f32>,  light_0 : TreeSample,  smooth_n_5 : vec3<f32>,  geometry_n_2 : vec3<f32>,  material_15 : Material,  eta_i_9 : f32,  eta_o_9 : f32,  competing_0 : bool,  random_state_6 : u32) -> vec3<f32>
{
    var _S515 : bool = (dot(geometry_n_2, (vec3<f32>(0) - in_dir_5)) * dot(geometry_n_2, light_0.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(5)>;
    var pdfs_1 : array<f32, i32(5)>;
    var _S516 : vec3<f32> = BSDF(in_dir_5, light_0.dir, smooth_n_5, material_15, eta_i_9, eta_o_9, _S515, random_state_6, &(throughputs_1), &(pdfs_1));
    var _S517 : bool = !competing_0;
    var _S518 : bool;
    if(_S517)
    {
        _S518 = true;
    }
    else
    {
        _S518 = (light_0.density) == 0.0f;
    }
    if(_S518)
    {
        return _S516 * light_0.radiance;
    }
    var _S519 : vec3<f32> = vec3<f32>(0.0f);
    var i_4 : u32 = u32(0);
    var weighted_0 : vec3<f32> = _S519;
    loop
    {
        if(i_4 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S520 : bool = (pdfs_1[i_4]) > 0.0f;
        if(_S520)
        {
            var _S521 : f32 = pdfs_1[i_4] / light_0.density;
            var weighted_1 : vec3<f32> = weighted_0 + throughputs_1[i_4] * vec3<f32>(pdfs_1[i_4]) / vec3<f32>((light_0.density * (1.0f + _S521 * _S521)));
            weighted_0 = weighted_1;
        }
        var i_5 : u32 = i_4 + u32(1);
        i_4 = i_5;
    }
    return weighted_0 * light_0.radiance * vec3<f32>(light_0.density);
}

fn skyFrame_0( dir_4 : vec3<f32>) -> vec3<f32>
{
    var _S522 : vec3<f32> = vec3<f32>(- dir_4.x, dir_4.z, dir_4.y);
    var _S523 : bool = ((false));
    var _S524 : vec3<f32> = select(dir_4, _S522, _S523);
    return _S524;
}

fn environmentPdf_0( dir_5 : vec3<f32>) -> f32
{
    var _S525 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S526 : vec2<u32> = _S525 - vec2<u32>(u32(1), u32(0));
    var _S527 : vec3<f32> = skyFrame_0(dir_5);
    var _S528 : vec2<f32> = vec2<f32>(atan2(- _S527.z, - _S527.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S527.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S529 : vec2<u32> = min(vec2<u32>(_S528 * vec2<f32>(_S526)), _S526 - vec2<u32>(u32(1)));
    var _S530 : vec4<f32> = (textureLoad(environment_cdf, (_S529), 0));
    var _S531 : f32 = _S530.y;
    var _S532 : u32 = _S526.x;
    var _S533 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S532, _S529.y)), 0));
    var _S534 : f32 = _S531 * _S533.y;
    return _S534 * f32(_S532 * _S526.y) / (19.73921012878417969f * length(_S527.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_2 : bool,  dir_6 : vec3<f32>,  geometry_n_3 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_2) != ((dot(dir_6, geometry_n_3)) > 0.0f);
}

fn skyLobes_0( in_dir_6 : vec3<f32>,  dir_7 : vec3<f32>,  surface_1 : Surface,  eta_0 : vec2<f32>,  is_inside_1 : bool,  pdf_2 : f32,  random_state_7 : u32,  terms_0 : ptr<function, array<vec3<f32>, i32(5)>>,  pdfs_2 : ptr<function, array<f32, i32(5)>>) -> vec3<f32>
{
    var _S535 : bool = wrongSide_0(is_inside_1, false, dir_7, surface_1.geometry_n);
    var _S536 : vec3<f32> = BSDF(in_dir_6, dir_7, surface_1.smooth_n, surface_1.material, eta_0.x, eta_0.y, _S535, random_state_7, &((*terms_0)), &((*pdfs_2)));
    var _S537 : vec3<f32> = vec3<f32>(0.0f);
    var i_6 : u32 = u32(0);
    var f_4 : vec3<f32> = _S537;
    loop
    {
        if(i_6 < u32(5))
        {
        }
        else
        {
            break;
        }
        var _S538 : bool = ((*pdfs_2)[i_6]) > 0.0f;
        if(_S538)
        {
            var _S539 : vec3<f32> = (*terms_0)[i_6] * vec3<f32>((*pdfs_2)[i_6]) / vec3<f32>(((*pdfs_2)[i_6] + pdf_2));
            (*terms_0)[i_6] = _S539;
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
    var _S540 : vec3<f32> = skyLobes_0(in_dir_7, dir_8, surface_2, eta_1, is_inside_2, pdf_3, random_state_8, &(terms_1), &(pdfs_3));
    return _S540;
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
    var _S541 : u32 = count_0 - u32(1);
    var low_1 : u32 = u32(0);
    var high_1 : u32 = _S541;
    loop
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        var _S542 : u32 = (low_1 + high_1) / u32(2);
        var _S543 : vec4<f32> = (textureLoad(environment_cdf, (start_3 + step_0 * vec2<u32>(_S542)), 0));
        var _S544 : bool = (_S543.x) > u_1;
        if(_S544)
        {
            high_1 = _S542;
        }
        else
        {
            var _S545 : u32 = _S542 + u32(1);
            low_1 = _S545;
        }
    }
    return low_1;
}

fn SkySample_x24init_0( dir_9 : vec3<f32>,  radiance_2 : vec3<f32>,  color_2 : vec3<f32>,  random_state_9 : u32) -> SkySample
{
    var _S546 : SkySample;
    _S546.dir = dir_9;
    _S546.radiance = radiance_2;
    _S546.color = color_2;
    _S546.random_state = random_state_9;
    return _S546;
}

fn skyRadiance_0( origin_5 : vec3<f32>,  surface_3 : Surface,  is_inside_3 : bool,  dir_10 : vec3<f32>) -> vec3<f32>
{
    var _S547 : bool = wrongSide_0(is_inside_3, false, dir_10, surface_3.geometry_n);
    var _S548 : bool = is_inside_3 != _S547;
    var _S549 : vec3<f32> = (vec3<f32>(0) - surface_3.smooth_n);
    var _S550 : vec3<f32> = select(surface_3.smooth_n, _S549, _S548);
    var _S551 : Ray = Ray_x24init_0(origin_5 + vec3<f32>(surface_3.geometry_offset) * _S550, dir_10);
    var _S552 : vec3<f32> = (env_map_sample((dir_10)));
    var _S553 : vec3<f32> = (shadowTransmittance((_S551), (4.294967296e+09f)));
    return _S552 * _S553;
}

fn sampleSky_0( ray_1 : Ray,  surface_4 : Surface,  eta_2 : vec2<f32>,  is_inside_4 : bool,  init_random_state_1 : u32,  lobe_state_0 : u32) -> SkySample
{
    var _S554 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S555 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S556 : vec2<u32> = _S554 - _S555;
    var _S557 : Random = pcg(init_random_state_1);
    var _S558 : Random = pcg(_S557.state);
    var _S559 : Random = pcg(_S558.state);
    var _S560 : Random = pcg(_S559.state);
    var _S561 : u32 = _S556.x;
    var _S562 : u32 = searchCDF_0(vec2<u32>(_S561, u32(0)), vec2<u32>(u32(0), u32(1)), _S556.y, _S557.value);
    var _S563 : u32 = searchCDF_0(vec2<u32>(u32(0), _S562), _S555, _S561, _S558.value);
    var _S564 : vec2<f32> = (vec2<f32>(f32(_S563), f32(_S562)) + vec2<f32>(_S559.value, _S560.value)) / vec2<f32>(_S556) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S565 : f32 = _S564.y;
    var _S566 : f32 = sin(_S565);
    var _S567 : f32 = _S564.x;
    var _S568 : vec3<f32> = skyFrame_0(vec3<f32>(_S566 * cos(_S567), cos(_S565), _S566 * sin(_S567)));
    var _S569 : f32 = environmentPdf_0(_S568);
    var _S570 : vec3<f32> = skyBSDF(ray_1.unit_direction, _S568, surface_4, eta_2, is_inside_4, _S569, lobe_state_0);
    var _S571 : bool = !(_S569 > 0.0f);
    var _S572 : bool;
    if(_S571)
    {
        _S572 = true;
    }
    else
    {
        _S572 = (all((_S570 == vec3<f32>(0.0f))));
    }
    if(_S572)
    {
        var _S573 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S568, _S573, _S573, _S560.state);
    }
    var _S574 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_4, is_inside_4, _S568);
    return SkySample_x24init_0(_S568, _S574, _S570 * _S574, _S560.state);
}

fn safeDivide( a_5 : vec3<f32>,  b_1 : vec3<f32>) -> vec3<f32>
{
    var _S575 : vec3<f32> = a_5 / b_1;
    var _S576 : vec3<f32> = vec3<f32>(0.0f);
    var _S577 : vec3<bool> = b_1 == _S576;
    var _S578 : vec3<f32> = select(_S575, _S576, _S577);
    return _S578;
}

fn withEnd( r_1 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_6 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_1;
    var _S579 : u32 = (insertBits((r_1.path), (end_0), (u32(0)), (u32(5))));
    var _S580 : u32 = (insertBits((_S579), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S580;
    candidate_0.f = f_6;
    return candidate_0;
}

fn resamplingTarget( f_7 : vec3<f32>) -> f32
{
    var _S581 : f32 = rgb_to_greyscale(abs(f_7));
    return _S581;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_0 : vec3<f32>)
{
    var _S582 : f32 = resamplingTarget(weight_0);
    var _S583 : bool = _S582 > 0.0f;
    var _S584 : bool;
    if(_S583)
    {
        _S584 = _S582 < 3.00000000549775576e+38f;
    }
    else
    {
        _S584 = false;
    }
    var _S585 : bool = !_S584;
    if(_S585)
    {
        return;
    }
    var _S586 : f32 = (*sel_0).w_sum + _S582;
    (*sel_0).w_sum = _S586;
    var _S587 : vec3<f32> = (*sel_0).color + weight_0;
    (*sel_0).color = _S587;
    var _S588 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S588.state;
    var _S589 : bool = (_S588.value * (*sel_0).w_sum) <= _S582;
    if(_S589)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn environmentMapped_0() -> bool
{
    var _S590 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S590 > vec2<u32>(u32(1)))));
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
    var _S591 : SampleBSDF;
    _S591.unit_direction = unit_direction_1;
    _S591.throughput = throughput_0;
    _S591.random_state = random_state_10;
    _S591.refracted = refracted_3;
    _S591.lobe = lobe_1;
    _S591.pdf = pdf_4;
    return _S591;
}

fn sheenVelvetSample( n_i_8 : vec3<f32>,  n_i_dot_v_5 : f32,  alpha_13 : f32,  material_16 : Material,  lobes_9 : BSDFLobes,  eta_i_10 : f32,  eta_o_10 : f32,  random_state_11 : u32) -> SampleBSDF
{
    var _S592 : vec3<f32> = vec3<f32>(1.0f);
    var _S593 : SampleBSDF = SampleBSDF_x24init_0(_S592, _S592, u32(0), false, u32(0), 0.0f);
    var sample_1 : SampleBSDF = _S593;
    var _S594 : Random = pcg(random_state_11);
    var _S595 : Random = pcg(_S594.state);
    sample_1.random_state = _S595.state;
    var _S596 : f32 = _S594.value;
    var _S597 : f32 = sqrt(max(0.0f, 1.0f - _S596 * _S596));
    var _S598 : f32 = 6.28318548202514648f * _S595.value;
    var _S599 : vec3<f32> = tangentToWorld(vec3<f32>(_S597 * cos(_S598), _S594.value, _S597 * sin(_S598)), n_i_8);
    sample_1.unit_direction = _S599;
    sample_1.lobe = u32(4);
    var _S600 : vec3<f32> = sheenVelvetBSDF(sample_1.unit_direction, n_i_8, alpha_13, material_16, lobes_9);
    sample_1.throughput = _S600;
    var _S601 : f32 = sheenVelvetPDF(_S594.value, 0.0f, n_i_dot_v_5, alpha_13, lobes_9, eta_i_10, eta_o_10);
    sample_1.pdf = _S601;
    return sample_1;
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S602 : f32 = sqrt(random_1_0);
    var _S603 : f32 = 6.28318548202514648f * random_2_0;
    var _S604 : f32 = _S602 * cos(_S603);
    var _S605 : f32 = _S602 * sin(_S603);
    var _S606 : f32 = sqrt(max(0.0f, 1.0f - _S604 * _S604 - _S605 * _S605));
    return vec3<f32>(_S604, _S606, _S605);
}

fn diffuseSample( u_2 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_6 : f32,  alpha_14 : f32,  material_17 : Material,  lobes_10 : BSDFLobes,  eta_i_11 : f32,  eta_o_11 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S607 : vec3<f32> = vec3<f32>(1.0f);
    var _S608 : SampleBSDF = SampleBSDF_x24init_0(_S607, _S607, u32(0), false, u32(0), 0.0f);
    var sample_2 : SampleBSDF = _S608;
    var _S609 : Random = pcg(random_state_12);
    var _S610 : Random = pcg(_S609.state);
    sample_2.random_state = _S610.state;
    var _S611 : vec3<f32> = sampleCosWeightedHemisphere(_S609.value, _S610.value);
    var _S612 : bool = u_2 < (lobes_10.p_diffuse * lobes_10.translucent_share);
    var _S613 : f32 = _S611.y;
    var _S614 : f32 = - _S613;
    var _S615 : f32 = select(_S613, _S614, _S612);
    var _S616 : vec3<f32> = tangentToWorld(vec3<f32>(_S611.x, _S615, _S611.z), n_i_9);
    sample_2.unit_direction = _S616;
    sample_2.refracted = _S612;
    sample_2.lobe = u32(0);
    var _S617 : vec3<f32> = diffuseBSDF(sample_2.unit_direction, n_i_9, alpha_14, material_17, lobes_10);
    sample_2.throughput = _S617;
    var _S618 : f32 = diffusePDF(_S615, 0.0f, n_i_dot_v_6, alpha_14, lobes_10, eta_i_11, eta_o_11);
    sample_2.pdf = _S618;
    return sample_2;
}

fn refractSample( ggx_n_3 : vec3<f32>,  n_i_10 : vec3<f32>,  n_i_dot_v_7 : f32,  alpha_15 : f32,  material_18 : Material,  lobes_11 : BSDFLobes,  eta_i_12 : f32,  eta_o_12 : f32,  random_state_13 : u32) -> SampleBSDF
{
    var _S619 : vec3<f32> = vec3<f32>(1.0f);
    var _S620 : SampleBSDF = SampleBSDF_x24init_0(_S619, _S619, u32(0), false, u32(0), 0.0f);
    var sample_3 : SampleBSDF = _S620;
    sample_3.unit_direction = lobes_11.refracted;
    sample_3.random_state = random_state_13;
    sample_3.refracted = true;
    sample_3.lobe = u32(1);
    var _S621 : vec3<f32> = refractBSDF(sample_3.unit_direction, n_i_10, alpha_15, material_18, lobes_11);
    sample_3.throughput = _S621;
    var _S622 : f32 = refractPDF(0.0f, dot(sample_3.unit_direction, ggx_n_3), n_i_dot_v_7, alpha_15, lobes_11, eta_i_12, eta_o_12);
    sample_3.pdf = _S622;
    return sample_3;
}

fn reflectSample( in_dir_8 : vec3<f32>,  ggx_n_4 : vec3<f32>,  n_i_11 : vec3<f32>,  n_i_dot_v_8 : f32,  alpha_16 : f32,  material_19 : Material,  lobes_12 : BSDFLobes,  eta_i_13 : f32,  eta_o_13 : f32,  random_state_14 : u32) -> SampleBSDF
{
    var _S623 : vec3<f32> = vec3<f32>(1.0f);
    var _S624 : SampleBSDF = SampleBSDF_x24init_0(_S623, _S623, u32(0), false, u32(0), 0.0f);
    var sample_4 : SampleBSDF = _S624;
    var _S625 : vec3<f32> = (normalize((reflect(in_dir_8, ggx_n_4))));
    sample_4.unit_direction = _S625;
    sample_4.random_state = random_state_14;
    sample_4.lobe = u32(2);
    var _S626 : vec3<f32> = reflectBSDF(sample_4.unit_direction, n_i_11, alpha_16, material_19, lobes_12);
    sample_4.throughput = _S626;
    var _S627 : f32 = reflectPDF(0.0f, 0.0f, n_i_dot_v_8, alpha_16, lobes_12, eta_i_13, eta_o_13);
    sample_4.pdf = _S627;
    return sample_4;
}

fn sampleBSDF( in_dir_9 : vec3<f32>,  n_9 : vec3<f32>,  material_20 : Material,  eta_i_14 : f32,  eta_o_14 : f32,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var random_state_15 : u32 = random_init_0;
    var _S628 : vec3<f32> = ((-(in_dir_9)));
    var _S629 : f32 = dot(n_9, _S628);
    var _S630 : f32 = (sign((_S629)));
    var n_i_12 : vec3<f32> = n_9 * vec3<f32>(_S630);
    var _S631 : f32 = abs(_S629);
    var _S632 : f32 = material_20.roughness;
    var _S633 : f32 = _S632 * _S632;
    var _S634 : AnisotropicFrame = anisotropicFrame(material_20, n_i_12);
    var _S635 : SheenProfile = sheenProfile(_S628, n_i_12, material_20);
    var _S636 : vec3<f32> = sampleHalfVector(_S628, n_i_12, _S633, _S634, &(random_state_15));
    var _S637 : BSDFLobes = bsdfLobes(in_dir_9, _S628, n_i_12, _S636, material_20, eta_i_14, eta_o_14, _S634, _S635);
    var lobes_13 : BSDFLobes = _S637;
    var _S638 : f32 = translucentShare(material_20);
    lobes_13.translucent_share = _S638;
    var _S639 : Random = pcg(random_state_15);
    random_state_15 = _S639.state;
    var _S640 : bool = (_S639.value) < (lobes_13.p_sheen_velvet);
    if(_S640)
    {
        var _S641 : SampleBSDF = sheenVelvetSample(n_i_12, _S631, _S633, material_20, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S641;
    }
    var _S642 : f32 = _S639.value - lobes_13.p_sheen_velvet;
    var _S643 : bool = _S642 < (lobes_13.p_diffuse);
    if(_S643)
    {
        var _S644 : SampleBSDF = diffuseSample(_S642, n_i_12, _S631, _S633, material_20, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S644;
    }
    var _S645 : bool = _S642 < (lobes_13.p_diffuse + lobes_13.p_refract);
    if(_S645)
    {
        var _S646 : SampleBSDF = refractSample(_S636, n_i_12, _S631, _S633, material_20, lobes_13, eta_i_14, eta_o_14, random_state_15);
        return _S646;
    }
    var _S647 : SampleBSDF = reflectSample(in_dir_9, _S636, n_i_12, _S631, _S633, material_20, lobes_13, eta_i_14, eta_o_14, random_state_15);
    return _S647;
}

fn escapeWeight_0( pdf_5 : f32,  dir_11 : vec3<f32>) -> f32
{
    var _S648 : bool = pdf_5 <= 0.0f;
    var _S649 : bool;
    if(_S648)
    {
        _S649 = true;
    }
    else
    {
        var _S650 : bool = environmentMapped_0();
        _S649 = !_S650;
    }
    if(_S649)
    {
        return 1.0f;
    }
    var _S651 : f32 = environmentPdf_0(dir_11);
    return pdf_5 / (pdf_5 + _S651);
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S652 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S652.x, max(_S652.y, _S652.z)), 0.0f, 1.0f);
}

fn environment_0( dir_12 : vec3<f32>) -> vec3<f32>
{
    var _S653 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S654 : bool = (all((_S653 > vec2<u32>(u32(1)))));
    if(_S654)
    {
        var _S655 : vec3<f32> = (env_map_sample((dir_12)));
        return _S655;
    }
    var _S656 : vec3<f32> = (uniforms_float.ambient);
    return _S656;
}

fn walk_0( dom_0 : Domain,  r_2 : Reservoir,  replay_0 : bool,  scale_1 : f32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S657 : vec3<f32> = vec3<f32>(0.0f);
    var _S658 : Shift = Shift_x24init_0(_S657, 0.0f);
    var _S659 : u32 = (extractBits((r_2.path), (u32(0)), (u32(5))));
    var _S660 : u32 = (extractBits((r_2.path), (u32(5)), (u32(5))));
    var _S661 : u32 = (extractBits((r_2.path), (u32(10)), (u32(2))));
    var _S662 : u32 = (extractBits((r_2.path), (u32(12)), (u32(3))));
    var is_inside_5 : bool;
    if(replay_0)
    {
        var _S663 : bool = _S662 >= u32(3);
        var _S664 : u32 = select(u32(0), u32(1), _S663);
        var _S665 : u32 = _S659 + _S664;
        var _S666 : u32 = (uniforms_uint.max_bounces);
        is_inside_5 = _S665 > _S666;
    }
    else
    {
        is_inside_5 = false;
    }
    if(is_inside_5)
    {
        return _S658;
    }
    var _S667 : u32 = _S660 - u32(1);
    var _S668 : bool = _S662 == u32(3);
    var _S669 : u32 = select(u32(0), u32(1), _S668);
    var _S670 : u32 = _S659 + _S669;
    var _S671 : bool = _S661 == u32(0);
    var _S672 : u32 = select(_S667, _S670, _S671);
    var _S673 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((r_2.rc.zw))), r_2.rc.x, r_2.rc.y, u32(0), 0.0f);
    var _S674 : vec3<f32> = (normalize((dom_0.x1 - dom_0.x0)));
    var _S675 : Ray = Ray_x24init_0(dom_0.x1, _S674);
    var ray_2 : Ray = _S675;
    var hit_1 : Hit = dom_0.hit;
    var _S676 : vec3<f32> = vec3<f32>(1.0f);
    var _S677 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S657, _S657, _S657);
    var nee_vertex_0 : NEEVertex = _S677;
    var _S678 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_0 : Vertex = _S678;
    var _S679 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S657, 0.0f, vec4<u32>(u32(0)), _S657, _S657);
    var chain_0 : Reservoir = _S679;
    chain_0.seed = r_2.seed;
    is_inside_5 = false;
    var threshold_0 : f32 = 0.0f;
    var wavelength_2 : f32 = 0.0f;
    var chain_throughput_0 : vec3<f32> = _S657;
    var reconnection_0 : vec3<f32> = _S657;
    var b_2 : u32 = u32(0);
    var throughput_2 : vec3<f32> = _S676;
    var density_2 : f32 = 1.0f;
    var sky_pdf_0 : f32 = 0.0f;
    loop
    {
        var _S680 : bool = (hit_1.is_point_light) == u32(1);
        var _S681 : bool;
        if(replay_0)
        {
            _S681 = _S661 == u32(1);
        }
        else
        {
            _S681 = false;
        }
        var _S682 : bool;
        if(_S681)
        {
            _S682 = b_2 == _S660;
        }
        else
        {
            _S682 = false;
        }
        var _S683 : bool;
        if(_S682)
        {
            var _S684 : bool = (hit_1.instance_index) != (_S673.instance_index);
            if(_S684)
            {
                _S683 = true;
            }
            else
            {
                _S683 = (hit_1.triangle_index) != (_S673.triangle_index);
            }
        }
        else
        {
            _S683 = false;
        }
        if(_S683)
        {
            return _S658;
        }
        var _S685 : Surface = Surface_x24init_0(_S657, _S657, 0.0f, Material_x24init_0(_S657, _S657, 0.0f, 0.0f, 0.0f, 0.0f, _S657, _S676, 1.0f, _S657, _S657, 0.5f, 0.0f, 0.0f, _S657, 0.0f, 0.0f), false, u32(0));
        var _S686 : bool = !_S680;
        var scatter_0 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_3 : vec3<f32>;
        var surface_5 : Surface;
        if(_S686)
        {
            var _S687 : u32 = stream(r_2.seed, b_2);
            var _S688 : Surface = (surfaceAt((hit_1), (ray_2.origin), (_S687)));
            var surface_6 : Surface = facingRay_0(_S688, ray_2.unit_direction);
            if(is_inside_5)
            {
                var _S689 : vec3<f32> = beerLambert(hit_1.distance, surface_6.material.absorption);
                var _S690 : vec3<f32> = throughput_2 * _S689;
                front_n_0 = _S690;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            var _S691 : bool = !surface_6.skip;
            var geometry_density_1 : f32 = abs(dot(surface_6.geometry_n, ray_2.unit_direction)) / (hit_1.distance * hit_1.distance);
            var _S692 : bool = b_2 == u32(0);
            if(_S692)
            {
                var _S693 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S693;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S694 : vec3<f32> = front_n_0;
            var _S695 : f32 = geometry_density_0;
            scatter_0 = _S691;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S695;
            surface_5 = surface_6;
            front_n_0 = _S688.smooth_n;
            throughput_3 = _S694;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            surface_5 = _S685;
            front_n_0 = _S657;
            throughput_3 = throughput_2;
        }
        var _S696 : bool;
        if(scatter_0)
        {
            _S696 = prev_0.rough;
        }
        else
        {
            _S696 = false;
        }
        var _S697 : bool;
        if(_S696)
        {
            _S697 = (prev_0.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S697 = false;
        }
        var _S698 : Surface = surface_5;
        var _S699 : Surface = surface_5;
        var _S700 : f32 = dot(surface_5.smooth_n, (vec3<f32>(0) - ray_2.unit_direction));
        var _S701 : bool = ((true));
        var _S702 : bool;
        if(_S701)
        {
            _S702 = wavelength_2 == 0.0f;
        }
        else
        {
            _S702 = false;
        }
        var _S703 : bool;
        if(_S702)
        {
            _S703 = scatter_0;
        }
        else
        {
            _S703 = false;
        }
        var _S704 : bool;
        if(_S703)
        {
            var _S705 : bool = dispersive(_S698.material);
            _S704 = _S705;
        }
        else
        {
            _S704 = false;
        }
        var throughput_4 : vec3<f32>;
        if(_S704)
        {
            var _S706 : u32 = stream(r_2.seed, u32(512));
            var _S707 : Random = pcg(_S706);
            var _S708 : vec2<f32> = sampleWavelength(_S707.value);
            var _S709 : f32 = _S708.x;
            var _S710 : vec3<f32> = wavelengthWeights(_S709);
            var _S711 : vec3<f32> = throughput_3 * (_S710 / vec3<f32>(_S708.y));
            wavelength_2 = _S709;
            throughput_4 = _S711;
        }
        else
        {
            throughput_4 = throughput_3;
        }
        var refractive_0 : Material = _S698.material;
        var _S712 : f32 = dispersedIor(_S698.material.ior, _S698.material.dispersion, wavelength_2);
        var _S713 : bool = wavelength_2 > 0.0f;
        var _S714 : f32 = select(_S698.material.ior, _S712, _S713);
        refractive_0.ior = _S714;
        var _S715 : vec2<f32> = vertexEta(refractive_0, _S700);
        var _S716 : bool;
        if(scatter_0)
        {
            var _S717 : u32 = (uniforms_uint.max_bounces);
            var _S718 : bool = b_2 >= _S717;
            if(_S718)
            {
                _S716 = true;
            }
            else
            {
                var _S719 : bool = neeDecision(_S698.material, _S700, _S715.x, _S715.y);
                _S716 = _S719;
            }
        }
        else
        {
            _S716 = false;
        }
        var _S720 : bool = isTranslucent_0(_S698.material);
        var _S721 : vec3<f32> = emitted_0(_S698.material.emissive, ray_2.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S680)
        {
            var _S722 : vec3<f32> = (calculatePointLightContrib((hit_1.instance_index)));
            emission_0 = _S722;
        }
        else
        {
            emission_0 = _S721;
        }
        var _S723 : bool = !replay_0;
        var _S724 : bool;
        if(_S723)
        {
            _S724 = true;
        }
        else
        {
            _S724 = b_2 >= _S672;
        }
        var _S725 : bool;
        if(_S724)
        {
            var _S726 : f32 = rgb_to_greyscale(emission_0);
            _S725 = _S726 > 0.0f;
        }
        else
        {
            _S725 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S725)
        {
            var _S727 : f32 = emissionWeight_0(nee_vertex_0, hit_1, ray_2.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S727);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S728 : bool;
        if(replay_0)
        {
            _S728 = _S661 == u32(1);
        }
        else
        {
            _S728 = false;
        }
        var _S729 : bool;
        if(_S728)
        {
            _S729 = b_2 > _S660;
        }
        else
        {
            _S729 = false;
        }
        var _S730 : bool;
        if(_S729)
        {
            _S730 = b_2 == _S659;
        }
        else
        {
            _S730 = false;
        }
        var _S731 : bool;
        if(_S730)
        {
            var _S732 : bool = _S662 == u32(1);
            if(_S732)
            {
                _S731 = true;
            }
            else
            {
                _S731 = _S662 == u32(2);
            }
        }
        else
        {
            _S731 = false;
        }
        if(_S731)
        {
            var _S733 : bool = _S680 != (_S662 == u32(2));
            if(_S733)
            {
                return _S658;
            }
            return Shift_x24init_0(throughput_4 * emission_1 / vec3<f32>(r_2.jac), density_2 / r_2.jac);
        }
        var _S734 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
        var _S735 : bool = _S734 == u32(1);
        var here_0 : Reservoir = chain_0;
        var _S736 : u32 = (insertBits((u32(0)), (b_2), (u32(5)), (u32(5))));
        var _S737 : u32 = (insertBits((_S736), (u32(1)), (u32(10)), (u32(2))));
        var _S738 : u32 = (insertBits((_S737), (prev_0.lobe), (u32(15)), (u32(3))));
        var _S739 : bool = prev_0.inside;
        var _S740 : u32 = select(u32(0), u32(1), _S739);
        var _S741 : u32 = (insertBits((_S738), (_S740), (u32(22)), (u32(1))));
        here_0.path = _S741;
        var _S742 : u32 = here_0.path;
        var _S743 : u32 = select(u32(0), u32(1), _S713);
        var _S744 : u32 = (insertBits((_S742), (_S743), (u32(23)), (u32(1))));
        here_0.path = _S744;
        var _S745 : f32 = prev_0.pdf * geometry_density_0;
        here_0.jac = _S745;
        var _S746 : vec4<u32> = vec4<u32>(hit_1.instance_index, hit_1.triangle_index, (bitcast<vec2<u32>>((hit_1.uv))));
        here_0.rc = _S746;
        var _S747 : bool;
        if(replay_0)
        {
            _S747 = _S661 == u32(1);
        }
        else
        {
            _S747 = false;
        }
        var _S748 : bool;
        if(_S747)
        {
            _S748 = b_2 == _S660;
        }
        else
        {
            _S748 = false;
        }
        var _S749 : bool = b_2 == _S672;
        var _S750 : bool;
        if(_S749)
        {
            var _S751 : bool = !scatter_0;
            if(_S751)
            {
                _S750 = true;
            }
            else
            {
                var _S752 : bool = _S661 != u32(1);
                if(_S752)
                {
                    _S750 = _S661 != u32(3);
                }
                else
                {
                    _S750 = false;
                }
            }
        }
        else
        {
            _S750 = false;
        }
        var _S753 : bool;
        if(_S750)
        {
            _S753 = _S661 == u32(2);
        }
        else
        {
            _S753 = false;
        }
        var _S754 : bool;
        if(_S753)
        {
            _S754 = !_S697;
        }
        else
        {
            _S754 = false;
        }
        var _S755 : bool;
        if(_S754)
        {
            _S755 = _S662 != u32(4);
        }
        else
        {
            _S755 = false;
        }
        var _S756 : bool = _S660 == _S659;
        var _S757 : bool;
        if(_S756)
        {
            _S757 = _S662 == u32(0);
        }
        else
        {
            _S757 = false;
        }
        var _S758 : bool;
        if(_S757)
        {
            _S758 = (hit_1.instance_index) == (_S673.instance_index);
        }
        else
        {
            _S758 = false;
        }
        var _S759 : bool;
        if(_S758)
        {
            _S759 = (hit_1.triangle_index) == (_S673.triangle_index);
        }
        else
        {
            _S759 = false;
        }
        var _S760 : bool;
        if(_S759)
        {
            _S760 = _S697;
        }
        else
        {
            _S760 = false;
        }
        var _S761 : bool = select(_S755, _S760, _S748);
        var _S762 : bool;
        if(_S716)
        {
            _S762 = select(scatter_0, _S761, replay_0);
        }
        else
        {
            _S762 = false;
        }
        var _S763 : TreeSample = TreeSample_x24init_0(_S657, _S657, 0.0f, u32(0));
        var lit_0 : vec3<f32>;
        var light_1 : TreeSample;
        if(_S762)
        {
            var _S764 : Surface = surface_5;
            var _S765 : bool = isTranslucent_0(_S698.material);
            var _S766 : u32 = stream(r_2.seed, b_2 + u32(64));
            var _S767 : TreeSample = sampleLightTree_0(ray_2.origin, _S699.smooth_n, surface_5.geometry_n, surface_5.geometry_offset, _S765, _S766);
            var _S768 : bool = (any(((_S767.radiance) != _S657)));
            if(_S768)
            {
                var _S769 : f32 = _S715.x;
                var _S770 : f32 = _S715.y;
                var _S771 : u32 = (uniforms_uint.max_bounces);
                var _S772 : vec3<f32> = lightBSDF_0(ray_2.unit_direction, _S767, _S699.smooth_n, _S764.geometry_n, _S698.material, _S769, _S770, b_2 < _S771, surface_5.random_state);
                lit_0 = _S772;
            }
            else
            {
                lit_0 = _S657;
            }
            light_1 = _S767;
        }
        else
        {
            light_1 = _S763;
            lit_0 = _S657;
        }
        var _S773 : bool;
        var wrong_side_0 : bool;
        var refracted_4 : bool;
        var _S774 : bool;
        var _S775 : bool;
        var density_3 : f32;
        var throughput_5 : vec3<f32>;
        if(_S748)
        {
            var _S776 : bool = !_S697;
            if(_S776)
            {
                return _S658;
            }
            var _S777 : u32 = (extractBits((r_2.path), (u32(23)), (u32(1))));
            var _S778 : bool = _S713 != (_S777 == u32(1));
            if(_S778)
            {
                return _S658;
            }
            var throughput_6 : vec3<f32> = throughput_4 * vec3<f32>(geometry_density_0);
            var density_4 : f32 = density_2 * geometry_density_0;
            if(_S756)
            {
                _S773 = _S662 == u32(1);
            }
            else
            {
                _S773 = false;
            }
            if(_S773)
            {
                return Shift_x24init_0(throughput_6 * emission_1 / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            if(_S756)
            {
                wrong_side_0 = _S662 == u32(0);
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S779 : bool = !_S716;
                if(_S779)
                {
                    is_inside_5 = true;
                }
                else
                {
                    var _S780 : f32 = rgb_to_greyscale(light_1.radiance);
                    is_inside_5 = !(_S780 > 0.0f);
                }
                if(is_inside_5)
                {
                    return _S658;
                }
                return Shift_x24init_0(throughput_6 * lit_0 / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            if(_S756)
            {
                refracted_4 = _S662 == u32(4);
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                var _S781 : bool = !_S716;
                if(_S781)
                {
                    return _S658;
                }
                var _S782 : f32 = environmentPdf_0(r_2.dir);
                var _S783 : vec3<f32> = skyBSDF(ray_2.unit_direction, r_2.dir, surface_5, _S715, is_inside_5, _S782, surface_5.random_state);
                return Shift_x24init_0(throughput_6 * _S783 * r_2.radiance / vec3<f32>(r_2.jac), density_4 / r_2.jac);
            }
            var _S784 : u32 = (extractBits((r_2.path), (u32(21)), (u32(1))));
            var _S785 : bool = _S716 != (_S784 == u32(1));
            if(_S785)
            {
                return _S658;
            }
            throughput_5 = throughput_6;
            density_3 = density_4;
        }
        else
        {
            if(replay_0)
            {
                _S773 = _S749;
            }
            else
            {
                _S773 = false;
            }
            if(_S773)
            {
                var _S786 : bool = !scatter_0;
                if(_S786)
                {
                    wrong_side_0 = true;
                }
                else
                {
                    var _S787 : bool = _S661 != u32(1);
                    if(_S787)
                    {
                        wrong_side_0 = _S661 != u32(3);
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
                var _S788 : bool = _S661 == u32(2);
                if(_S788)
                {
                    _S681 = _S716;
                }
                else
                {
                    _S681 = false;
                }
                if(_S681)
                {
                    _S681 = !_S697;
                }
                else
                {
                    _S681 = false;
                }
                if(_S681)
                {
                    _S681 = _S662 == u32(4);
                }
                else
                {
                    _S681 = false;
                }
                if(_S681)
                {
                    var _S789 : u32 = stream(r_2.seed, b_2 + u32(256));
                    var _S790 : SkySample = sampleSky_0(ray_2, surface_5, _S715, is_inside_5, _S789, surface_5.random_state);
                    return Shift_x24init_0(throughput_4 * _S790.color, 1.0f);
                }
                if(_S788)
                {
                    is_inside_5 = _S716;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S697;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S791 : f32 = rgb_to_greyscale(light_1.radiance);
                    var _S792 : bool = !(_S791 > 0.0f);
                    if(_S792)
                    {
                        return _S658;
                    }
                    return Shift_x24init_0(throughput_4 * lit_0, 1.0f);
                }
                if(_S671)
                {
                    is_inside_5 = _S662 == u32(2);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = _S680;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(throughput_4 * emission_1, 1.0f);
                }
                if(_S671)
                {
                    is_inside_5 = _S662 == u32(1);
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
                    is_inside_5 = !_S697;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(throughput_4 * emission_1, 1.0f);
                }
                return _S658;
            }
            else
            {
                if(_S723)
                {
                    refracted_4 = scatter_0;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    var _S793 : bool = b_2 > u32(0);
                    if(_S793)
                    {
                        var candidate_2 : Reservoir = chain_0;
                        if(_S735)
                        {
                            var _S794 : vec3<f32> = safeDivide(throughput_4 * emission_1, chain_throughput_0);
                            candidate_2.radiance = _S794;
                        }
                        else
                        {
                            if(_S697)
                            {
                                candidate_2 = here_0;
                            }
                        }
                        var _S795 : vec3<f32> = throughput_4 * emission_1;
                        var _S796 : Reservoir = withEnd(candidate_2, u32(1), b_2, _S795);
                        offer(&((*sel_1)), _S796, _S795 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                    if(_S716)
                    {
                        var _S797 : vec3<f32> = throughput_4 * lit_0;
                        var candidate_3 : Reservoir = chain_0;
                        if(_S735)
                        {
                            var _S798 : vec3<f32> = safeDivide(_S797, chain_throughput_0);
                            candidate_3.radiance = _S798;
                        }
                        else
                        {
                            if(_S697)
                            {
                                candidate_3 = here_0;
                                var _S799 : u32 = (insertBits((candidate_3.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_3.path = _S799;
                                candidate_3.dir = light_1.dir;
                                candidate_3.radiance = light_1.radiance;
                            }
                            else
                            {
                                var _S800 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                                var _S801 : u32 = (insertBits((_S800), (u32(2)), (u32(10)), (u32(2))));
                                candidate_3.path = _S801;
                            }
                        }
                        var _S802 : Reservoir = withEnd(candidate_3, u32(0), b_2, _S797);
                        offer(&((*sel_1)), _S802, _S797 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                    if(_S716)
                    {
                        var _S803 : bool = environmentMapped_0();
                        _S774 = _S803;
                    }
                    else
                    {
                        _S774 = false;
                    }
                    if(_S774)
                    {
                        var _S804 : u32 = (uniforms_uint.max_bounces);
                        _S775 = b_2 < _S804;
                    }
                    else
                    {
                        _S775 = false;
                    }
                    if(_S775)
                    {
                        var _S805 : u32 = stream(r_2.seed, b_2 + u32(256));
                        var _S806 : SkySample = sampleSky_0(ray_2, surface_5, _S715, is_inside_5, _S805, surface_5.random_state);
                        var _S807 : vec3<f32> = throughput_4 * _S806.color;
                        var candidate_4 : Reservoir = chain_0;
                        if(_S735)
                        {
                            var _S808 : vec3<f32> = safeDivide(_S807, chain_throughput_0);
                            candidate_4.radiance = _S808;
                        }
                        else
                        {
                            if(_S697)
                            {
                                candidate_4 = here_0;
                                var _S809 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S809;
                                candidate_4.dir = _S806.dir;
                                candidate_4.radiance = _S806.radiance;
                            }
                            else
                            {
                                var _S810 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                                var _S811 : u32 = (insertBits((_S810), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S811;
                            }
                        }
                        var _S812 : Reservoir = withEnd(candidate_4, u32(4), b_2, _S807);
                        offer(&((*sel_1)), _S812, _S807 * vec3<f32>(scale_1) / vec3<f32>(density_2));
                    }
                }
            }
            throughput_5 = throughput_4;
            density_3 = density_2;
        }
        var _S813 : bool;
        var _S814 : bool;
        var straight_0 : bool;
        var _S815 : bool;
        var _S816 : bool;
        var density_5 : f32;
        var survival_probability_0 : f32;
        if(scatter_0)
        {
            if(replay_0)
            {
                _S773 = _S749;
            }
            else
            {
                _S773 = false;
            }
            var _S817 : u32 = (extractBits((r_2.path), (u32(15)), (u32(3))));
            var _S818 : u32 = (extractBits((r_2.path), (u32(18)), (u32(3))));
            var _S819 : u32 = select(_S817, _S818, _S748);
            var refracted_5 : bool = _S819 == u32(1);
            var _S820 : SampleBSDF = SampleBSDF_x24init_0(_S657, _S657, u32(0), false, u32(0), 0.0f);
            var lobe_2 : SampleBSDF = _S820;
            var dir_13 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            var lobe_index_0 : u32;
            if(_S773)
            {
                var _S821 : u32 = (extractBits((r_2.path), (u32(22)), (u32(1))));
                var _S822 : bool = is_inside_5 != (_S821 == u32(1));
                if(_S822)
                {
                    return _S658;
                }
                var _S823 : bool = _S661 == u32(1);
                if(_S823)
                {
                    var _S824 : vec3<f32> = (hitPosition((_S673)));
                    dir_13 = _S824;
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
                    var _S825 : bool = isTranslucent_0(_S698.material);
                    if(_S825)
                    {
                        wrong_side_0 = _S819 == u32(0);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S826 : vec3<f32> = dir_13 - ray_2.origin;
                        var _S827 : vec3<f32> = select(r_2.dir, _S826, _S823);
                        refracted_4 = (dot(_S699.smooth_n, _S827) * _S700) < 0.0f;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                }
                if(_S823)
                {
                    var _S828 : vec3<f32> = ray_2.origin;
                    var _S829 : Surface = surface_5;
                    var _S830 : vec3<f32> = (vec3<f32>(0) - _S699.smooth_n);
                    var _S831 : bool = is_inside_5 != refracted_4;
                    var _S832 : vec3<f32> = select(_S699.smooth_n, _S830, _S831);
                    var _S833 : vec3<f32> = (normalize((dir_13 - (_S828 + vec3<f32>(_S829.geometry_offset) * _S832))));
                    reconnection_1 = _S833;
                }
                else
                {
                    reconnection_1 = r_2.dir;
                }
                var _S834 : bool = wrongSide_0(is_inside_5, refracted_4, reconnection_1, surface_5.geometry_n);
                if(_S834)
                {
                    return _S658;
                }
                var _S835 : vec3<f32> = dir_13;
                dir_13 = reconnection_1;
                lobe_index_0 = _S819;
                wrong_side_0 = false;
                reconnection_1 = _S835;
            }
            else
            {
                var _S836 : bool = !_S748;
                if(_S836)
                {
                    var _S837 : f32 = _S715.x;
                    var _S838 : f32 = _S715.y;
                    var _S839 : vec2<f32> = vec2<f32>(0.0f);
                    var _S840 : SampleBSDF = sampleBSDF(ray_2.unit_direction, _S699.smooth_n, _S698.material, _S837, _S838, surface_5.random_state, _S839);
                    var bsdf_sampled_0 : SampleBSDF = _S840;
                    var _S841 : Surface = surface_5;
                    var wrong_side_1 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_5.geometry_n);
                    if(wrong_side_1)
                    {
                        wrong_side_0 = (_S698.material.transmission) > 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S842 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, _S841.geometry_n, _S698.material, _S837, _S838, bsdf_sampled_0.random_state, _S839);
                        bsdf_sampled_0.unit_direction = _S842.unit_direction;
                        bsdf_sampled_0.refracted = _S842.refracted;
                        bsdf_sampled_0.throughput = _S842.throughput;
                        bsdf_sampled_0.lobe = _S842.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            var _S843 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, _S841.geometry_n))) * _S841.geometry_n;
                            bsdf_sampled_0.unit_direction = _S843;
                        }
                    }
                    var _S844 : u32 = bsdf_sampled_0.lobe;
                    var _S845 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S846 : bool = bsdf_sampled_0.refracted;
                    lobe_2 = bsdf_sampled_0;
                    var _S847 : f32 = bsdf_sampled_0.pdf;
                    var _S848 : f32 = select(_S847, 0.0f, wrong_side_1);
                    lobe_2.pdf = _S848;
                    dir_13 = _S845;
                    lobe_index_0 = _S844;
                    wrong_side_0 = wrong_side_1;
                    refracted_4 = _S846;
                }
                else
                {
                    dir_13 = r_2.dir;
                    lobe_index_0 = _S819;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S773)
            {
                _S774 = true;
            }
            else
            {
                _S774 = _S748;
            }
            var throughput_7 : vec3<f32>;
            var throughput_8 : vec3<f32>;
            var chain_throughput_1 : vec3<f32>;
            if(_S774)
            {
                var _S849 : vec3<f32> = ray_2.unit_direction;
                var _S850 : f32 = (sign((_S700)));
                var _S851 : vec3<f32> = _S699.smooth_n * vec3<f32>(_S850);
                var _S852 : f32 = dot(_S851, dir_13);
                var _S853 : f32 = _S698.material.roughness;
                var _S854 : f32 = _S853 * _S853;
                var _S855 : AnisotropicFrame = anisotropicFrame(_S698.material, _S851);
                var _S856 : vec3<f32> = ((-(_S849)));
                var _S857 : SheenProfile = sheenProfile(_S856, _S851, _S698.material);
                var _S858 : vec3<f32> = reflectedHalf(_S849, dir_13);
                var _S859 : bool = lobe_index_0 == u32(1);
                if(_S859)
                {
                    var _S860 : vec3<f32> = refractedHalf(_S849, dir_13, _S699.smooth_n, _S715.x, _S715.y);
                    throughput_7 = _S860;
                }
                else
                {
                    throughput_7 = _S858;
                }
                var _S861 : bool = lobe_index_0 == u32(0);
                if(_S861)
                {
                    _S775 = true;
                }
                else
                {
                    _S775 = lobe_index_0 == u32(6);
                }
                if(_S775)
                {
                    var _S862 : vec3<f32> = sampledHalf(_S849, _S699.smooth_n, _S698.material, surface_5.random_state, _S855);
                    throughput_8 = _S862;
                }
                else
                {
                    throughput_8 = throughput_7;
                }
                var _S863 : vec3<f32> = ((-(_S849)));
                var _S864 : f32 = _S715.x;
                var _S865 : f32 = _S715.y;
                var _S866 : BSDFLobes = bsdfLobes(_S849, _S863, _S851, throughput_8, _S698.material, _S864, _S865, _S855, _S857);
                var lobe_terms_1 : BSDFLobes = _S866;
                var _S867 : f32 = translucentShare(_S698.material);
                lobe_terms_1.translucent_share = _S867;
                switch(lobe_index_0)
                {
                case u32(0):
                    {
                        var _S868 : f32 = diffusePDF(_S852, 0.0f, abs(_S700), _S854, lobe_terms_1, _S864, _S865);
                        var _S869 : vec3<f32> = diffuseBSDF(dir_13, _S851, _S854, _S698.material, lobe_terms_1);
                        density_5 = _S868;
                        chain_throughput_1 = _S869;
                    }
                case u32(1):
                    {
                        var _S870 : f32 = refractPDF(_S852, dot(dir_13, throughput_8), abs(_S700), _S854, lobe_terms_1, _S864, _S865);
                        var _S871 : vec3<f32> = refractBSDF(dir_13, _S851, _S854, _S698.material, lobe_terms_1);
                        density_5 = _S870;
                        chain_throughput_1 = _S871;
                    }
                case u32(4):
                    {
                        var _S872 : f32 = sheenVelvetPDF(_S852, 0.0f, abs(_S700), _S854, lobe_terms_1, _S864, _S865);
                        var _S873 : vec3<f32> = sheenVelvetBSDF(dir_13, _S851, _S854, _S698.material, lobe_terms_1);
                        density_5 = _S872;
                        chain_throughput_1 = _S873;
                    }
                default :
                    {
                        var _S874 : f32 = reflectPDF(_S852, 0.0f, abs(_S700), _S854, lobe_terms_1, _S864, _S865);
                        var _S875 : vec3<f32> = reflectBSDF(dir_13, _S851, _S854, _S698.material, lobe_terms_1);
                        density_5 = _S874;
                        chain_throughput_1 = _S875;
                    }
                }
                var _S876 : bool = density_5 > 0.0f;
                if(_S876)
                {
                    var _S877 : SampleBSDF = SampleBSDF_x24init_0(dir_13, chain_throughput_1, surface_5.random_state, _S859, lobe_index_0, density_5);
                    lobe_2 = _S877;
                }
            }
            var _S878 : bool = lobe_index_0 == u32(0);
            if(_S878)
            {
                _S775 = true;
            }
            else
            {
                _S775 = lobe_index_0 == u32(4);
            }
            if(_S775)
            {
                _S813 = true;
            }
            else
            {
                _S813 = lobe_index_0 == u32(6);
            }
            var _S879 : bool = !_S813;
            if(_S879)
            {
                var _S880 : bool = (_S698.material.roughness) == 0.0f;
                if(_S880)
                {
                    _S814 = true;
                }
                else
                {
                    var _S881 : bool = lobe_index_0 == u32(1);
                    if(_S881)
                    {
                        _S814 = (_S715.x) == (_S715.y);
                    }
                    else
                    {
                        _S814 = false;
                    }
                }
            }
            else
            {
                _S814 = false;
            }
            var _S882 : bool = lobe_index_0 == u32(1);
            if(_S882)
            {
                straight_0 = (_S698.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            var _S883 : bool = isTranslucent_0(_S698.material);
            if(_S883)
            {
                _S815 = _S878;
            }
            else
            {
                _S815 = false;
            }
            if(_S815)
            {
                _S816 = (dot(dir_13, surface_5.geometry_n)) < 0.0f;
            }
            else
            {
                _S816 = false;
            }
            var _S884 : bool;
            if(_S716)
            {
                _S884 = !_S814;
            }
            else
            {
                _S884 = false;
            }
            var _S885 : bool;
            if(_S884)
            {
                _S885 = !wrong_side_0;
            }
            else
            {
                _S885 = false;
            }
            var _S886 : bool;
            if(_S885)
            {
                var _S887 : f32 = lobe_2.pdf;
                var _S888 : vec3<f32> = ray_2.origin;
                var _S889 : vec3<f32> = select(_S699.smooth_n, _S657, _S720);
                var _S890 : vec3<f32> = ray_2.origin;
                var _S891 : Surface = surface_5;
                var _S892 : vec3<f32> = (vec3<f32>(0) - _S699.smooth_n);
                var _S893 : vec3<f32> = select(_S699.smooth_n, _S892, _S816);
                var _S894 : NEEVertex = NEEVertex_x24init_0(false, _S887, _S888, _S889, _S890 + vec3<f32>(_S891.geometry_offset) * _S893);
                nee_vertex_0 = _S894;
            }
            else
            {
                var _S895 : bool = lobe_index_0 != u32(1);
                if(_S895)
                {
                    _S886 = true;
                }
                else
                {
                    _S886 = (_S715.x) != (_S715.y);
                }
                if(_S886)
                {
                    nee_vertex_0.none = true;
                }
            }
            var _S896 : bool = (lobe_2.pdf) > 0.0f;
            if(_S896)
            {
                if(_S813)
                {
                    _S886 = true;
                }
                else
                {
                    _S886 = (lobe_2.pdf * prev_0.cos / (hit_1.distance * hit_1.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S886 = false;
            }
            var _S897 : bool = (lobe_2.pdf) > 0.0f;
            var _S898 : bool;
            if(_S897)
            {
                if(_S813)
                {
                    _S898 = true;
                }
                else
                {
                    _S898 = (_S698.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S898 = false;
            }
            var _S899 : bool;
            if(_S748)
            {
                var _S900 : bool = !_S886;
                if(_S900)
                {
                    return _S658;
                }
                var _S901 : bool = _S662 != u32(1);
                if(_S901)
                {
                    _S899 = _S662 != u32(2);
                }
                else
                {
                    _S899 = false;
                }
                if(_S899)
                {
                    var _S902 : f32 = lobe_2.pdf;
                    var _S903 : f32 = select(0.0f, _S902, _S716);
                    var _S904 : f32 = escapeWeight_0(_S903, r_2.dir);
                    if(_S756)
                    {
                        is_inside_5 = _S668;
                    }
                    else
                    {
                        is_inside_5 = false;
                    }
                    var _S905 : f32 = select(1.0f, _S904, is_inside_5);
                    return Shift_x24init_0(throughput_5 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf)) * r_2.radiance * vec3<f32>(_S905) / vec3<f32>(r_2.jac), density_3 * lobe_2.pdf / r_2.jac);
                }
                var _S906 : vec3<f32> = throughput_5 * vec3<f32>(lobe_2.pdf);
                var _S907 : f32 = density_3 * lobe_2.pdf;
                throughput_7 = _S906;
                density_5 = _S907;
            }
            else
            {
                throughput_7 = throughput_5;
                density_5 = density_3;
            }
            if(replay_0)
            {
                _S899 = b_2 <= _S672;
            }
            else
            {
                _S899 = false;
            }
            var _S908 : bool;
            if(_S899)
            {
                _S908 = _S697;
            }
            else
            {
                _S908 = false;
            }
            var _S909 : bool;
            if(_S908)
            {
                _S909 = _S886;
            }
            else
            {
                _S909 = false;
            }
            var _S910 : bool;
            if(_S909)
            {
                _S910 = true;
            }
            else
            {
                if(_S773)
                {
                    _S910 = !_S898;
                }
                else
                {
                    _S910 = false;
                }
            }
            if(_S910)
            {
                return _S658;
            }
            if(_S773)
            {
                var _S911 : vec3<f32> = throughput_7 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf));
                var _S912 : f32 = lobe_2.pdf;
                throughput_8 = _S911;
                survival_probability_0 = _S912;
            }
            else
            {
                var _S913 : vec3<f32> = throughput_7 * max(lobe_2.throughput, _S657);
                throughput_8 = _S913;
                survival_probability_0 = density_5;
            }
            var _S914 : bool;
            if(_S723)
            {
                _S914 = !_S735;
            }
            else
            {
                _S914 = false;
            }
            var _S915 : bool;
            if(_S914)
            {
                _S915 = _S697;
            }
            else
            {
                _S915 = false;
            }
            var _S916 : bool;
            if(_S915)
            {
                _S916 = _S886;
            }
            else
            {
                _S916 = false;
            }
            if(_S916)
            {
                chain_0 = here_0;
                var _S917 : u32 = (insertBits((chain_0.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S918 : u32 = select(u32(0), u32(1), _S716);
                var _S919 : u32 = (insertBits((_S917), (_S918), (u32(21)), (u32(1))));
                chain_0.path = _S919;
                var _S920 : f32 = chain_0.jac * lobe_2.pdf;
                chain_0.jac = _S920;
                chain_0.dir = dir_13;
                chain_throughput_1 = throughput_8;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            var _S921 : Vertex = Vertex_x24init_0(_S898, lobe_index_0, lobe_2.pdf, abs(dot(surface_5.geometry_n, dir_13)), is_inside_5);
            prev_0 = _S921;
            var _S922 : f32 = lobe_2.pdf;
            var _S923 : bool;
            if(_S882)
            {
                _S923 = (_S715.x) == (_S715.y);
            }
            else
            {
                _S923 = false;
            }
            var _S924 : f32 = select(_S922, sky_pdf_0, _S923);
            var _S925 : bool;
            if(refracted_4)
            {
                _S925 = !_S816;
            }
            else
            {
                _S925 = false;
            }
            var is_inside_6 : bool;
            if(_S925)
            {
                var _S926 : bool = !is_inside_5;
                is_inside_6 = _S926;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_2.unit_direction = dir_13;
            var _S927 : Surface = surface_5;
            var _S928 : f32 = select(_S927.geometry_offset, 0.0f, straight_0);
            var _S929 : vec3<f32> = (vec3<f32>(0) - _S699.smooth_n);
            var _S930 : bool = is_inside_6 != _S816;
            var _S931 : vec3<f32> = select(_S699.smooth_n, _S929, _S930);
            var _S932 : vec3<f32> = ray_2.origin + vec3<f32>(_S928) * _S931;
            ray_2.origin = _S932;
            chain_throughput_0 = chain_throughput_1;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_6;
            throughput_2 = throughput_8;
            density_5 = survival_probability_0;
            sky_pdf_0 = _S924;
        }
        else
        {
            prev_0.rough = false;
            prev_0.pdf = 0.0f;
            straight_0 = false;
            throughput_2 = throughput_5;
            density_5 = density_3;
            sky_pdf_0 = 0.0f;
        }
        if(_S723)
        {
            if(_S680)
            {
                var _S933 : vec3<f32> = throughput_2 * emission_1;
                var candidate_5 : Reservoir = chain_0;
                var _S934 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
                var _S935 : bool = _S934 == u32(1);
                if(_S935)
                {
                    var _S936 : vec3<f32> = safeDivide(_S933, chain_throughput_0);
                    candidate_5.radiance = _S936;
                }
                var _S937 : Reservoir = withEnd(candidate_5, u32(2), b_2, _S933);
                offer(&((*sel_1)), _S937, _S933 * vec3<f32>(scale_1) / vec3<f32>(density_5));
            }
            if(_S680)
            {
                _S773 = true;
            }
            else
            {
                _S773 = scatter_0;
            }
            if(_S773)
            {
                var _S938 : f32 = survivalProbability(abs(throughput_2), density_5);
                survival_probability_0 = _S938;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            var _S939 : u32 = stream(r_2.seed, b_2 + u32(128));
            var _S940 : Random = pcg(_S939);
            var _S941 : bool = survival_probability_0 < (_S940.value);
            if(_S941)
            {
                wrong_side_0 = true;
            }
            else
            {
                var _S942 : u32 = (uniforms_uint.max_bounces);
                wrong_side_0 = b_2 >= _S942;
            }
            if(wrong_side_0)
            {
                break;
            }
            var _S943 : f32 = density_5 * survival_probability_0;
            density_2 = _S943;
        }
        else
        {
            density_2 = density_5;
        }
        var _S944 : Ray = ray_2;
        var _S945 : f32 = distance(reconnection_0, ray_2.origin) * 1.0010000467300415f;
        if(replay_0)
        {
            _S773 = _S749;
        }
        else
        {
            _S773 = false;
        }
        if(_S773)
        {
            wrong_side_0 = _S661 == u32(1);
        }
        else
        {
            wrong_side_0 = false;
        }
        var _S946 : f32 = select(4.294967296e+09f, _S945, wrong_side_0);
        var _S947 : Hit;
        if(straight_0)
        {
            _S947 = hit_1;
        }
        else
        {
            _S947 = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        }
        var _S948 : Hit = (traverseInstanceBVH((_S944), (_S686), (_S946), (_S947)));
        hit_1 = _S948;
        if(replay_0)
        {
            refracted_4 = _S749;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            _S774 = _S661 == u32(1);
        }
        else
        {
            _S774 = false;
        }
        if(_S774)
        {
            _S775 = (hit_1.instance_index) == (_S673.instance_index);
        }
        else
        {
            _S775 = false;
        }
        if(_S775)
        {
            _S813 = (hit_1.triangle_index) == (_S673.triangle_index);
        }
        else
        {
            _S813 = false;
        }
        if(_S813)
        {
            hit_1.uv = _S673.uv;
            var _S949 : f32 = distance(reconnection_0, ray_2.origin);
            hit_1.distance = _S949;
        }
        if(replay_0)
        {
            _S814 = _S749;
        }
        else
        {
            _S814 = false;
        }
        if(_S814)
        {
            _S815 = _S661 == u32(3);
        }
        else
        {
            _S815 = false;
        }
        if(_S815)
        {
            _S816 = (hit_1.instance_index) != u32(4294967295);
        }
        else
        {
            _S816 = false;
        }
        if(_S816)
        {
            return _S658;
        }
        var _S950 : bool = (hit_1.instance_index) == u32(4294967295);
        if(_S950)
        {
            var _S951 : bool = !nee_vertex_0.none;
            var _S952 : f32 = select(0.0f, sky_pdf_0, _S951);
            var _S953 : f32 = escapeWeight_0(_S952, ray_2.unit_direction);
            var _S954 : vec3<f32> = environment_0(ray_2.unit_direction);
            var _S955 : vec3<f32> = throughput_2 * _S954;
            if(replay_0)
            {
                if(_S749)
                {
                    is_inside_5 = _S661 == u32(3);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    return Shift_x24init_0(_S955 * vec3<f32>(_S953) / vec3<f32>(r_2.jac), density_2 / r_2.jac);
                }
                if(_S671)
                {
                    is_inside_5 = _S668;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = b_2 == _S659;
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
                    return Shift_x24init_0(_S955 * vec3<f32>(_S953), 1.0f);
                }
                return _S658;
            }
            var candidate_6 : Reservoir = chain_0;
            var _S956 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
            var _S957 : bool = _S956 == u32(1);
            if(_S957)
            {
                var _S958 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
                var _S959 : bool = _S958 == b_2;
                var _S960 : f32 = select(_S953, 1.0f, _S959);
                var _S961 : vec3<f32> = safeDivide(_S955 * vec3<f32>(_S960), chain_throughput_0);
                candidate_6.radiance = _S961;
            }
            else
            {
                var _S962 : bool = prev_0.rough;
                if(_S962)
                {
                    var _S963 : u32 = (insertBits((u32(0)), (b_2 + u32(1)), (u32(5)), (u32(5))));
                    var _S964 : u32 = (insertBits((_S963), (u32(3)), (u32(10)), (u32(2))));
                    var _S965 : u32 = (insertBits((_S964), (prev_0.lobe), (u32(15)), (u32(3))));
                    var _S966 : bool = prev_0.inside;
                    var _S967 : u32 = select(u32(0), u32(1), _S966);
                    var _S968 : u32 = (insertBits((_S965), (_S967), (u32(22)), (u32(1))));
                    candidate_6.path = _S968;
                    candidate_6.jac = prev_0.pdf;
                    candidate_6.dir = ray_2.unit_direction;
                }
            }
            var _S969 : vec3<f32> = _S955 * vec3<f32>(_S953);
            var _S970 : Reservoir = withEnd(candidate_6, u32(3), b_2, _S969);
            offer(&((*sel_1)), _S970, _S969 * vec3<f32>(scale_1) / vec3<f32>(density_2));
            break;
        }
        var _S971 : vec3<f32> = ray_2.origin + vec3<f32>(hit_1.distance) * ray_2.unit_direction;
        ray_2.origin = _S971;
        var _S972 : u32 = b_2 + u32(1);
        b_2 = _S972;
    }
    return _S658;
}

fn shift_0( dom_1 : Domain,  r_3 : Reservoir) -> Shift
{
    var _S973 : vec3<f32> = vec3<f32>(0.0f);
    var _S974 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S973, 0.0f, vec4<u32>(u32(0)), _S973, _S973), 0.0f, _S973, u32(0));
    var sel_2 : Selection = _S974;
    var _S975 : bool = (r_3.w) <= 0.0f;
    if(_S975)
    {
        return Shift_x24init_0(_S973, 0.0f);
    }
    var _S976 : Shift = walk_0(dom_1, r_3, true, 0.0f, &(sel_2));
    return _S976;
}

fn partner_0( p_5 : vec2<i32>,  t_1 : u32) -> vec2<i32>
{
    var sizes_0 : array<i32, i32(3)> = array<i32, i32(3)>( i32(254), i32(230), i32(210) );
    var _S977 : u32 = (uniforms_uint.frame);
    var _S978 : u32 = hash(_S977 * u32(3) + t_1);
    var _S979 : vec2<i32> = vec2<i32>(i32(1));
    var _S980 : vec2<i32> = vec2<i32>(i32(-1));
    var _S981 : vec2<bool> = vec2<bool>(((_S978 & (u32(1)))) != u32(0), ((_S978 & (u32(2)))) != u32(0));
    var _S982 : vec2<i32> = select(_S979, _S980, _S981);
    var _S983 : bool = ((_S978 & (u32(4)))) != u32(0);
    var _S984 : vec2<i32> = vec2<i32>(i32((((_S978 >> (u32(8)))) & (u32(255)))), i32((((_S978 >> (u32(16)))) & (u32(255)))));
    var _S985 : vec2<i32> = p_5.yx;
    var _S986 : vec2<i32> = select(p_5, _S985, _S983);
    var _S987 : vec2<i32> = vec2<i32>(sizes_0[t_1]);
    var _S988 : vec2<i32> = _S986 % _S987;
    var _S989 : vec2<i32> = _S987 - _S988;
    var _S990 : vec2<bool> = _S982 < vec2<i32>(i32(0));
    var _S991 : vec2<i32> = select(_S988, _S989, _S990);
    var _S992 : vec2<i32> = (_S991 + _S984) % _S987;
    var _S993 : vec4<i32> = (textureLoad(pairing, (_S992), (t_1), 0));
    var _S994 : vec2<i32> = _S993.xy * _S982;
    var _S995 : vec2<i32> = _S994.yx;
    var _S996 : vec2<i32> = select(_S994, _S995, _S983);
    return p_5 + _S996;
}

struct ShiftJob
{
     dom : Domain,
     r : Reservoir,
};

fn spatialJob_0( p_6 : vec2<i32>,  t_2 : u32,  job_0 : ptr<function, ShiftJob>) -> bool
{
    var _S997 : bool = t_2 > u32(2);
    var _S998 : bool;
    if(_S997)
    {
        _S998 = true;
    }
    else
    {
        var _S999 : vec2<u32> = (uniforms_uint.render_size);
        _S998 = (any((p_6 >= vec2<i32>(_S999))));
    }
    if(_S998)
    {
        return false;
    }
    var _S1000 : Reservoir = (loadReservoir(reservoir_temp, (p_6)));
    (*job_0).r = _S1000;
    var _S1001 : bool = ((*job_0).r.w) > 0.0f;
    if(_S1001)
    {
        var _S1002 : vec2<i32> = partner_0(p_6, t_2);
        var _S1003 : Domain = (*job_0).dom;
        var _S1004 : bool = (storedDomain(reservoir_temp, (_S1002), &(_S1003)));
        (*job_0).dom = _S1003;
        _S998 = _S1004;
    }
    else
    {
        _S998 = false;
    }
    return _S998;
}

fn Domain_x24init_0( x0_0 : vec3<f32>,  x1_0 : vec3<f32>,  hit_2 : Hit) -> Domain
{
    var _S1005 : Domain;
    _S1005.x0 = x0_0;
    _S1005.x1 = x1_0;
    _S1005.hit = hit_2;
    return _S1005;
}

fn ShiftJob_x24init_0( dom_2 : Domain,  r_4 : Reservoir) -> ShiftJob
{
    var _S1006 : ShiftJob;
    _S1006.dom = dom_2;
    _S1006.r = r_4;
    return _S1006;
}

fn shiftBin_0( r_5 : Reservoir) -> u32
{
    var _S1007 : u32 = (extractBits((r_5.path), (u32(10)), (u32(2))));
    var _S1008 : bool = _S1007 == u32(2);
    var _S1009 : bool;
    if(_S1008)
    {
        var _S1010 : u32 = (extractBits((r_5.path), (u32(12)), (u32(3))));
        _S1009 = _S1010 == u32(4);
    }
    else
    {
        _S1009 = false;
    }
    var _S1011 : u32 = select(_S1007, u32(4), _S1009);
    var _S1012 : u32 = (extractBits((r_5.path), (u32(5)), (u32(5))));
    var _S1013 : u32 = (extractBits((r_5.path), (u32(0)), (u32(5))));
    var _S1014 : u32 = _S1013 + u32(1);
    var _S1015 : bool = _S1007 == u32(0);
    var _S1016 : u32 = select(_S1012, _S1014, _S1015);
    return _S1011 * u32(8) + clamp(_S1016, u32(1), u32(8)) - u32(1);
}

fn spatialBins_0( p_7 : vec2<i32>,  _S1017 : ptr<function, array<u32, i32(3)>>)
{
    var _S1018 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_0 : array<u32, i32(3)>;
    bins_0[i32(0)] = u32(40);
    bins_0[i32(1)] = u32(40);
    bins_0[i32(2)] = u32(40);
    var t_3 : u32 = u32(0);
    loop
    {
        var _S1019 : u32 = (uniforms_uint.restir_neighbours);
        if(t_3 < _S1019)
        {
        }
        else
        {
            break;
        }
        var _S1020 : vec3<f32> = vec3<f32>(0.0f);
        var _S1021 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1020, _S1020, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1020, 0.0f, vec4<u32>(u32(0)), _S1020, _S1020));
        var job_1 : ShiftJob = _S1021;
        var _S1022 : bool = spatialJob_0(p_7, t_3, &(job_1));
        if(_S1022)
        {
            var _S1023 : u32 = shiftBin_0(job_1.r);
            bins_0[t_3] = _S1023;
        }
        var t_4 : u32 = t_3 + u32(1);
        t_3 = t_4;
    }
    (*_S1017) = bins_0;
    return;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_0 : u32) -> u32
{
    var _S1024 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_0 : u32 = u32(0);
    var group_0 : u32 = _S1024;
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
        var _S1025 : u32 = (queued_shifts[(u32(3) + bin_0)]);
        var _S1026 : u32 = (_S1025 + u32(63)) / u32(64);
        var _S1027 : bool = group_0 < _S1026;
        if(_S1027)
        {
            var _S1028 : u32 = group_0 * u32(64) + local_invocation_index_0;
            var _S1029 : bool = _S1028 < _S1025;
            if(_S1029)
            {
                var _S1030 : u32 = (queued_shifts[(u32(83) + start_4 + _S1028)]);
                return _S1030;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1026;
        var start_5 : u32 = start_4 + _S1025;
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
    var _S1031 : array<u32, i32(3)> = array<u32, i32(3)>(u32(0), u32(0), u32(0));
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
        var _S1032 : u32 = t_5;
        var _S1033 : bool = (bins_1[t_5]) < u32(40);
        if(_S1033)
        {
            var _S1034 : u32 = atomicAdd(&(bin_jobs_0[bins_1[_S1032]]), u32(1));
            slots_0[t_5] = _S1034;
        }
        var t_6 : u32 = t_5 + u32(1);
        t_5 = t_6;
    }
    workgroupBarrier();
    var _S1035 : bool = local_invocation_index_1 < u32(40);
    var bin_2 : u32;
    var groups_0 : u32;
    if(_S1035)
    {
        var _S1036 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_1]));
        var _S1037 : bool = _S1036 > u32(0);
        if(_S1037)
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
                var _S1038 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
                var start_6 : u32 = groups_0 + _S1038;
                var bin_3 : u32 = bin_2 + u32(1);
                bin_2 = bin_3;
                groups_0 = start_6;
            }
            var _S1039 : u32 = (atomicAdd(&shift_queue.cursors[(local_invocation_index_1)], (_S1036)));
            bin_offsets_0[local_invocation_index_1] = groups_0 + _S1039;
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
        var _S1040 : u32 = t_5;
        var _S1041 : bool = (bins_1[t_5]) < u32(40);
        if(_S1041)
        {
            shift_queue.jobs[(bin_offsets_0[bins_1[_S1040]] + slots_0[t_5])] = ((((u32(p_8.x) | (((u32(p_8.y) << (u32(14))))))) | (((t_5 << (u32(28)))))));
        }
        var t_7 : u32 = t_5 + u32(1);
        t_5 = t_7;
    }
    var _S1042 : bool = (all(((global_invocation_id_0.xy) == vec2<u32>(u32(0)))));
    if(_S1042)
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
            var _S1043 : u32 = (atomicLoad(&shift_queue.counts[(bin_2)]));
            var groups_1 : u32 = groups_0 + (_S1043 + u32(63)) / u32(64);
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
    var _S1044 : bool = (all((q_0 >= vec2<i32>(i32(0)))));
    var _S1045 : bool;
    if(_S1044)
    {
        var _S1046 : vec2<u32> = (uniforms_uint.render_size);
        _S1045 = (all((q_0 < vec2<i32>(_S1046))));
    }
    else
    {
        _S1045 = false;
    }
    if(_S1045)
    {
        var _S1047 : vec4<u32> = (textureLoad(reservoir_prev, (q_0), (u32(0)), 0));
        _S1045 = (bitcast<f32>((_S1047.w))) > 0.0f;
    }
    else
    {
        _S1045 = false;
    }
    return _S1045;
}

fn sameDomain_0( a_6 : Domain,  b_3 : Domain) -> bool
{
    var _S1048 : bool = (all(((a_6.x0) == (b_3.x0))));
    var _S1049 : bool;
    if(_S1048)
    {
        _S1049 = (a_6.hit.instance_index) == (b_3.hit.instance_index);
    }
    else
    {
        _S1049 = false;
    }
    if(_S1049)
    {
        _S1049 = (a_6.hit.triangle_index) == (b_3.hit.triangle_index);
    }
    else
    {
        _S1049 = false;
    }
    if(_S1049)
    {
        _S1049 = (all(((a_6.hit.uv) == (b_3.hit.uv))));
    }
    else
    {
        _S1049 = false;
    }
    return _S1049;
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

fn temporalNeighbor_0( p_9 : vec2<i32>,  dom_3 : Domain,  seed_2 : u32) -> vec2<i32>
{
    var _S1061 : bool = previousValid_0(p_9);
    var _S1062 : bool;
    if(_S1061)
    {
        var _S1063 : Domain = (previousDomain((p_9)));
        var _S1064 : bool = sameDomain_0(_S1063, dom_3);
        _S1062 = _S1064;
    }
    else
    {
        _S1062 = false;
    }
    if(_S1062)
    {
        return p_9;
    }
    var _S1065 : bool = (dom_3.hit.instance_index) == u32(4294967295);
    if(_S1065)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1066 : vec2<f32> = pixelOf_0(dom_3.x1, true);
    var _S1067 : vec2<i32> = vec2<i32>(floor(_S1066));
    var _S1068 : bool = previousValid_0(_S1067);
    var _S1069 : bool = !_S1068;
    if(_S1069)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1070 : vec4<u32> = (textureLoad(reservoir_prev, (_S1067), (u32(0)), 0));
    var _S1071 : Domain = (previousDomain((_S1067)));
    var _S1072 : bool = (_S1071.hit.instance_index) == (dom_3.hit.instance_index);
    if(_S1072)
    {
        var _S1073 : f32 = distance(_S1071.x1, dom_3.x1);
        var _S1074 : f32 = dom_3.hit.distance * 8.0f;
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
    var _S1076 : vec2<f32> = vec2<f32>(p_9 + _S1067) + vec2<f32>(1.0f);
    var _S1077 : vec2<f32> = pixelOf_0(_S1071.x1, false);
    var _S1078 : vec2<i32> = vec2<i32>(floor(_S1076 - _S1077));
    var _S1079 : vec2<i32> = vec2<i32>(i32(-1));
    var _S1080 : bool = previousValid_0(_S1078);
    var _S1081 : vec2<i32> = select(_S1079, _S1078, _S1080);
    return _S1081;
}

fn sampleNeighbor_0( p_10 : vec2<i32>,  seed_3 : u32) -> vec2<i32>
{
    var _S1082 : bool = ((false));
    if(_S1082)
    {
        var _S1083 : vec2<i32> = vec2<i32>(i32(-1));
        var _S1084 : bool = previousValid_0(p_10);
        var _S1085 : vec2<i32> = select(_S1083, p_10, _S1084);
        return _S1085;
    }
    var _S1086 : vec3<f32> = vec3<f32>(0.0f);
    var _S1087 : Domain = Domain_x24init_0(_S1086, _S1086, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_4 : Domain = _S1087;
    var _S1088 : vec2<u32> = (uniforms_uint.render_size);
    var _S1089 : bool = (any((p_10 >= vec2<i32>(_S1088))));
    var _S1090 : bool;
    if(_S1089)
    {
        _S1090 = true;
    }
    else
    {
        var _S1091 : bool = (storedDomain(reservoir_initial, (p_10), &(dom_4)));
        _S1090 = !_S1091;
    }
    if(_S1090)
    {
        return vec2<i32>(i32(-1));
    }
    var _S1092 : vec2<i32> = temporalNeighbor_0(p_10, dom_4, seed_3);
    return _S1092;
}

fn storedNeighbor_0( p_11 : vec2<i32>) -> vec2<i32>
{
    var _S1093 : Reservoir = (loadReservoir(reservoir_initial, (p_11)));
    var _S1094 : vec2<i32> = sampleNeighbor_0(p_11, _S1093.seed);
    return _S1094;
}

fn temporalJob_0( p_12 : vec2<i32>,  q_1 : vec2<i32>,  t_8 : u32,  job_2 : ptr<function, ShiftJob>,  target_0 : bool) -> bool
{
    var _S1095 : bool = t_8 > u32(1);
    var _S1096 : bool;
    if(_S1095)
    {
        _S1096 = true;
    }
    else
    {
        var _S1097 : vec2<u32> = (uniforms_uint.render_size);
        _S1096 = (any((p_12 >= vec2<i32>(_S1097))));
    }
    if(_S1096)
    {
        _S1096 = true;
    }
    else
    {
        var _S1098 : bool = ((false));
        _S1096 = _S1098;
    }
    if(_S1096)
    {
        _S1096 = true;
    }
    else
    {
        _S1096 = (q_1.x) < i32(0);
    }
    if(_S1096)
    {
        return false;
    }
    var _S1099 : bool = t_8 == u32(0);
    if(_S1099)
    {
        var _S1100 : Reservoir = (loadReservoir(reservoir_prev, (q_1)));
        (*job_2).r = _S1100;
        var _S1101 : bool = ((*job_2).r.w) > 0.0f;
        if(_S1101)
        {
            var _S1102 : bool = !target_0;
            if(_S1102)
            {
                _S1096 = true;
            }
            else
            {
                var _S1103 : Domain = (*job_2).dom;
                var _S1104 : bool = (storedDomain(reservoir_initial, (p_12), &(_S1103)));
                (*job_2).dom = _S1103;
                _S1096 = _S1104;
            }
        }
        else
        {
            _S1096 = false;
        }
        return _S1096;
    }
    var _S1105 : Reservoir = (loadReservoir(reservoir_initial, (p_12)));
    (*job_2).r = _S1105;
    var _S1106 : bool = !target_0;
    if(_S1106)
    {
        var _S1107 : bool = ((false));
        _S1096 = _S1107;
    }
    else
    {
        _S1096 = false;
    }
    if(_S1096)
    {
        return ((*job_2).r.w) > 0.0f;
    }
    var _S1108 : Domain = (previousDomain((q_1)));
    (*job_2).dom = _S1108;
    var _S1109 : vec3<f32> = vec3<f32>(0.0f);
    var _S1110 : Domain = Domain_x24init_0(_S1109, _S1109, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var own_0 : Domain = _S1110;
    var _S1111 : bool = ((*job_2).r.w) > 0.0f;
    if(_S1111)
    {
        var _S1112 : bool = ((false));
        if(_S1112)
        {
            _S1096 = true;
        }
        else
        {
            var _S1113 : bool = (storedDomain(reservoir_initial, (p_12), &(own_0)));
            if(_S1113)
            {
                var _S1114 : bool = sameDomain_0((*job_2).dom, own_0);
                _S1096 = _S1114;
            }
            else
            {
                _S1096 = false;
            }
            _S1096 = !_S1096;
        }
    }
    else
    {
        _S1096 = false;
    }
    return _S1096;
}

fn temporalBins_0( p_13 : vec2<i32>,  _S1115 : ptr<function, array<u32, i32(3)>>)
{
    var _S1116 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_2 : array<u32, i32(3)>;
    bins_2[i32(0)] = u32(40);
    bins_2[i32(1)] = u32(40);
    bins_2[i32(2)] = u32(40);
    var _S1117 : vec2<i32> = storedNeighbor_0(p_13);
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
        var _S1118 : vec3<f32> = vec3<f32>(0.0f);
        var _S1119 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1118, _S1118, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1118, 0.0f, vec4<u32>(u32(0)), _S1118, _S1118));
        var job_3 : ShiftJob = _S1119;
        var _S1120 : bool = temporalJob_0(p_13, _S1117, t_9, &(job_3), false);
        if(_S1120)
        {
            var _S1121 : u32 = shiftBin_0(job_3.r);
            bins_2[t_9] = _S1121;
        }
        var t_10 : u32 = t_9 + u32(1);
        t_9 = t_10;
    }
    (*_S1115) = bins_2;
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
        var _S1122 : u32 = t_11;
        var _S1123 : bool = (bins_3[t_11]) < u32(40);
        if(_S1123)
        {
            var _S1124 : u32 = atomicAdd(&(bin_jobs_0[bins_3[_S1122]]), u32(1));
        }
        var t_12 : u32 = t_11 + u32(1);
        t_11 = t_12;
    }
    workgroupBarrier();
    var _S1125 : bool = local_invocation_index_2 < u32(40);
    if(_S1125)
    {
        var _S1126 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_2]));
        var _S1127 : bool = _S1126 > u32(0);
        if(_S1127)
        {
            var _S1128 : u32 = (atomicAdd(&shift_queue.counts[(local_invocation_index_2)], (_S1126)));
        }
    }
    return;
}

fn passWalk_0( dom_5 : Domain,  r_6 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_3 : ptr<function, Selection>) -> Shift
{
    var _S1129 : Shift = walk_0(dom_5, r_6, replay_1, scale_2, &((*sel_3)));
    return _S1129;
}

fn passShift_0( dom_6 : Domain,  r_7 : Reservoir) -> Shift
{
    var _S1130 : vec3<f32> = vec3<f32>(0.0f);
    var _S1131 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1130, 0.0f, vec4<u32>(u32(0)), _S1130, _S1130), 0.0f, _S1130, u32(0));
    var sel_4 : Selection = _S1131;
    var _S1132 : bool = (r_7.w) <= 0.0f;
    if(_S1132)
    {
        return Shift_x24init_0(_S1130, 0.0f);
    }
    var _S1133 : Shift = passWalk_0(dom_6, r_7, true, 0.0f, &(sel_4));
    return _S1133;
}

fn temporalShiftAt_0( p_14 : vec2<i32>,  q_2 : vec2<i32>,  t_13 : u32) -> Shift
{
    var _S1134 : vec3<f32> = vec3<f32>(0.0f);
    var _S1135 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1134, _S1134, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1134, 0.0f, vec4<u32>(u32(0)), _S1134, _S1134));
    var job_4 : ShiftJob = _S1135;
    var _S1136 : bool = temporalJob_0(p_14, q_2, t_13, &(job_4), true);
    var _S1137 : bool = !_S1136;
    if(_S1137)
    {
        return Shift_x24init_0(_S1134, 0.0f);
    }
    var _S1138 : Shift = passShift_0(job_4.dom, job_4.r);
    return _S1138;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_1 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var seed_4 : u32;
    var _S1139 : vec2<u32> = global_invocation_id_1.xy;
    var _S1140 : vec2<i32> = vec2<i32>(_S1139 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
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
        var _S1141 : vec2<i32> = _S1140 + vec2<i32>(i32(i_8 % u32(24)), i32(i_8 / u32(24)));
        var _S1142 : bool = (all((_S1141 >= vec2<i32>(i32(0)))));
        var _S1143 : bool;
        if(_S1142)
        {
            var _S1144 : vec2<u32> = (uniforms_uint.render_size);
            _S1143 = (all((_S1141 < vec2<i32>(_S1144))));
        }
        else
        {
            _S1143 = false;
        }
        if(_S1143)
        {
            var _S1145 : vec4<u32> = (textureLoad(reservoir_prev, (_S1141), (u32(0)), 0));
            var _S1146 : u32 = _S1145.x;
            var _S1147 : bool = (bitcast<f32>((_S1145.z))) > 0.0f;
            var _S1148 : u32 = select(u32(0), _S1146, _S1147);
            seed_4 = _S1148;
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
    var _S1149 : u32 = local_invocation_id_0.y;
    var _S1150 : u32 = local_invocation_id_0.x;
    var _S1151 : u32 = duplication_seeds_0[(_S1149 + u32(8)) * u32(24) + _S1150 + u32(8)];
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
            var _S1152 : bool = (duplication_seeds_0[(_S1149 + seed_4) * u32(24) + _S1150 + x_1]) == _S1151;
            var _S1153 : u32 = select(u32(0), u32(1), _S1152);
            var count_2 : u32 = count_1 + _S1153;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_0 : u32 = seed_4 + u32(1);
        seed_4 = y_0;
    }
    var _S1154 : f32 = f32(count_1 - u32(1)) / 288.0f;
    var _S1155 : bool = _S1151 != u32(0);
    var _S1156 : f32 = select(0.0f, _S1154, _S1155);
    textureStore(duplication_out, (vec2<i32>(_S1139)), 0, (vec4<u32>((bitcast<u32>((_S1156))), u32(0), u32(0), u32(0))));
    return;
}

fn offerShifted( sel_5 : ptr<function, Selection>,  r_8 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_8;
    var _S1157 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1157;
    var _S1158 : f32 = r_8.jac * shifted_0.jac;
    candidate_7.jac = _S1158;
    offer(&((*sel_5)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_8.w));
    return;
}

fn finalize( sel_6 : Selection,  c_2 : f32) -> Reservoir
{
    var r_9 : Reservoir = sel_6.r;
    var _S1159 : f32 = resamplingTarget(r_9.f);
    var _S1160 : f32 = sel_6.w_sum / _S1159;
    var _S1161 : bool = _S1159 > 0.0f;
    var _S1162 : f32 = select(0.0f, _S1160, _S1161);
    r_9.w = _S1162;
    r_9.c = c_2;
    return r_9;
}

fn restir_spatial_0( global_invocation_id_2 : vec3<u32>)
{
    var _S1163 : vec2<u32> = global_invocation_id_2.xy;
    var _S1164 : vec2<i32> = vec2<i32>(_S1163);
    var _S1165 : vec3<f32> = vec3<f32>(0.0f);
    var _S1166 : Domain = Domain_x24init_0(_S1165, _S1165, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_7 : Domain = _S1166;
    var _S1167 : bool = (currentDomain((_S1164), &(dom_7)));
    var _S1168 : bool = !_S1167;
    if(_S1168)
    {
        var _S1169 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1165, 0.0f, vec4<u32>(u32(0)), _S1165, _S1165);
        storeReservoir(reservoir_prev_out, (_S1164), (_S1169), (dom_7.hit));
        var _S1170 : vec2<f32> = vec2<f32>(_S1163);
        var _S1171 : vec2<u32> = (uniforms_uint.render_size);
        var _S1172 : vec2<f32> = _S1170 / vec2<f32>(_S1171.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1173 : vec3<f32> = vec3<f32>(_S1172, 1.0f);
        var _S1174 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1175 : vec3<f32> = (normalize(((((_S1174) * (_S1173))))));
        var _S1176 : vec3<f32> = environment_0(_S1175);
        textureStore(compute_out, (_S1164), (u32(0)), (vec4<f32>(_S1176, 1.0f)));
        var _S1177 : u32 = (uniforms_uint.is_temporal);
        var _S1178 : bool = _S1177 == u32(1);
        if(_S1178)
        {
            textureStore(compute_out, (_S1164), (u32(1)), (vec4<f32>(0.0f)));
        }
        return;
    }
    var _S1179 : Reservoir = (loadReservoir(reservoir_temp, (_S1164)));
    var t_14 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1179.c;
    loop
    {
        var _S1180 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1180)
        {
        }
        else
        {
            break;
        }
        var _S1181 : vec2<i32> = partner_0(_S1164, t_14);
        var neighbor_0 : Domain = _S1166;
        var _S1182 : bool = (currentDomain((_S1181), &(neighbor_0)));
        if(_S1182)
        {
            var count_4 : f32 = count_3 + 1.0f;
            var _S1183 : vec4<u32> = (textureLoad(reservoir_temp, (_S1181), (u32(0)), 0));
            var c_sum_1 : f32 = c_sum_0 + (bitcast<f32>((_S1183.w)));
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    var _S1184 : f32 = _S1179.c / max(count_3, 1.0f);
    var _S1185 : f32 = resamplingTarget(_S1179.f);
    var _S1186 : bool = count_3 == 0.0f;
    var _S1187 : f32 = select(0.0f, 1.0f, _S1186);
    var _S1188 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1165, 0.0f, vec4<u32>(u32(0)), _S1165, _S1165), 0.0f, _S1165, u32(0));
    var sel_7 : Selection = _S1188;
    var _S1189 : u32 = (uniforms_uint.frame);
    var _S1190 : u32 = hash(_S1189);
    var _S1191 : u32 = global_invocation_id_2.x;
    var _S1192 : vec2<u32> = (uniforms_uint.render_size);
    var _S1193 : u32 = stream(_S1190, _S1191 + _S1192.x * global_invocation_id_2.y);
    var _S1194 : u32 = stream(_S1193, u32(195));
    sel_7.random_state = _S1194;
    t_14 = u32(0);
    var canonical_mis_0 : f32 = _S1187;
    loop
    {
        var _S1195 : u32 = (uniforms_uint.restir_neighbours);
        if(t_14 < _S1195)
        {
        }
        else
        {
            break;
        }
        var _S1196 : vec2<i32> = partner_0(_S1164, t_14);
        var neighbor_dom_0 : Domain = _S1166;
        var _S1197 : bool = (currentDomain((_S1196), &(neighbor_dom_0)));
        if(_S1197)
        {
            var _S1198 : Reservoir = (loadReservoir(reservoir_temp, (_S1196)));
            var _S1199 : vec4<u32> = (textureLoad(shift_data, (_S1196), (t_14), 0));
            var _S1200 : vec4<f32> = (bitcast<vec4<f32>>((_S1199)));
            var _S1201 : vec4<u32> = (textureLoad(shift_data, (_S1164), (t_14), 0));
            var _S1202 : vec4<f32> = (bitcast<vec4<f32>>((_S1201)));
            var _S1203 : f32 = (_S1198.c + _S1184) / c_sum_0;
            var _S1204 : bool = _S1185 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1204)
            {
                var _S1205 : f32 = _S1203 * _S1184 * _S1185;
                var _S1206 : f32 = _S1184 * _S1185;
                var _S1207 : f32 = resamplingTarget(_S1202.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1205 / (_S1206 + _S1198.c * _S1207);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1208 : f32 = resamplingTarget(_S1198.f);
            var _S1209 : vec3<f32> = _S1200.xyz;
            var _S1210 : Shift = Shift_x24init_0(_S1209, _S1200.w);
            var _S1211 : f32 = _S1203 * _S1198.c * _S1208;
            var _S1212 : f32 = _S1198.c * _S1208;
            var _S1213 : f32 = resamplingTarget(_S1209);
            offerShifted(&(sel_7), _S1198, _S1210, _S1211 / (_S1212 + _S1184 * _S1213));
            canonical_mis_0 = canonical_mis_1;
        }
        var t_16 : u32 = t_14 + u32(1);
        t_14 = t_16;
    }
    offerShifted(&(sel_7), _S1179, Shift_x24init_0(_S1179.f, 1.0f), canonical_mis_0);
    var _S1214 : Reservoir = finalize(sel_7, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1164), (_S1214), (dom_7.hit));
    textureStore(reservoir_prev_out, (_S1164), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_7.hit.uv))), u32(0), u32(0))));
    var _S1215 : Surface = (surfaceAt((dom_7.hit), (dom_7.x1), (sel_7.random_state)));
    var _S1216 : vec3<f32> = (normalize((dom_7.x0 - dom_7.x1)));
    var _S1217 : f32 = (sign((dot(_S1216, _S1215.smooth_n))));
    var _S1218 : vec3<f32> = _S1215.material.emissive * vec3<f32>(max(_S1217, 0.0f));
    var _S1219 : vec3<f32> = select(_S1218, _S1165, _S1215.skip);
    var _S1220 : vec3<f32> = clamp(sel_7.color + _S1219, vec3<f32>(-65519.0f), vec3<f32>(65519.0f));
    textureStore(compute_out, (_S1164), (u32(0)), (vec4<f32>(_S1220, 1.0f)));
    var _S1221 : u32 = (uniforms_uint.is_temporal);
    var _S1222 : bool = _S1221 == u32(1);
    if(_S1222)
    {
        textureStore(compute_out, (_S1164), (u32(1)), (vec4<f32>(dom_7.x1, f32(dom_7.hit.instance_index))));
    }
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1223 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    var _S1224 : bool = _S1223 != u32(4294967295);
    if(_S1224)
    {
        var _S1225 : vec2<i32> = vec2<i32>((vec2<u32>(_S1223, (_S1223 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1226 : vec3<f32> = vec3<f32>(0.0f);
        var _S1227 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1226, _S1226, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1226, 0.0f, vec4<u32>(u32(0)), _S1226, _S1226));
        var shift_job_0 : ShiftJob = _S1227;
        var _S1228 : u32 = (_S1223 >> (u32(28)));
        var _S1229 : bool = spatialJob_0(_S1225, _S1228, &(shift_job_0));
        var _S1230 : Shift = shift_0(shift_job_0.dom, shift_job_0.r);
        textureStore(shift_data_out, (_S1225), (_S1228), (vec4<u32>((bitcast<vec3<u32>>((_S1230.f))), (bitcast<u32>((_S1230.jac))))));
    }
    return;
}

fn restir_prepass_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1231 : vec2<i32> = vec2<i32>(global_invocation_id_3.xy);
    var _S1232 : array<u32, i32(3)>;
    spatialBins_0(_S1231, &(_S1232));
    var _S1233 : array<u32, i32(3)> = _S1232;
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
        var _S1234 : bool = (_S1233[t_17]) == u32(40);
        if(_S1234)
        {
            textureStore(shift_data_out, (_S1231), (t_17), (vec4<u32>(u32(0))));
        }
        var t_18 : u32 = t_17 + u32(1);
        t_17 = t_18;
    }
    queueShifts_0(_S1231, _S1233, global_invocation_id_3, local_invocation_index_5);
    return;
}

fn restir_count_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1235 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_4.xy), &(_S1235));
    countShifts_0(_S1235, local_invocation_index_6);
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1236 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    var _S1237 : bool = _S1236 != u32(4294967295);
    if(_S1237)
    {
        var _S1238 : vec2<i32> = vec2<i32>((vec2<u32>(_S1236, (_S1236 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1239 : vec2<i32> = storedNeighbor_0(_S1238);
        var _S1240 : u32 = (_S1236 >> (u32(28)));
        var _S1241 : Shift = temporalShiftAt_0(_S1238, _S1239, _S1240);
        textureStore(temporal_shifts_out, (_S1238), (_S1240), (vec4<u32>((bitcast<vec3<u32>>((_S1241.f))), (bitcast<u32>((_S1241.jac))))));
    }
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1242 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1243 : array<u32, i32(3)>;
    temporalBins_0(_S1242, &(_S1243));
    var _S1244 : array<u32, i32(3)> = _S1243;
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
        var _S1245 : bool = (_S1244[t_19]) == u32(40);
        if(_S1245)
        {
            textureStore(temporal_shifts_out, (_S1242), (t_19), (vec4<u32>(u32(0))));
        }
        var t_20 : u32 = t_19 + u32(1);
        t_19 = t_20;
    }
    queueShifts_0(_S1242, _S1244, global_invocation_id_5, local_invocation_index_8);
    return;
}

fn restir_temporal_count_0( global_invocation_id_6 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1246 : vec2<i32> = vec2<i32>(global_invocation_id_6.xy);
    var _S1247 : array<u32, i32(3)>;
    temporalBins_0(_S1246, &(_S1247));
    countShifts_0(_S1247, local_invocation_index_9);
    return;
}

fn restir_temporal_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1248 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1249 : vec3<f32> = vec3<f32>(0.0f);
    var _S1250 : Domain = Domain_x24init_0(_S1249, _S1249, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_8 : Domain = _S1250;
    var _S1251 : bool = (currentDomain((_S1248), &(dom_8)));
    var _S1252 : bool = !_S1251;
    if(_S1252)
    {
        var _S1253 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1249, 0.0f, vec4<u32>(u32(0)), _S1249, _S1249);
        storeReservoir(reservoir_temp_out, (_S1248), (_S1253), (dom_8.hit));
        return;
    }
    var _S1254 : Reservoir = (loadReservoir(reservoir_initial, (_S1248)));
    var _S1255 : bool = ((true));
    var _S1256 : bool = ((false));
    var _S1257 : bool;
    if(_S1256)
    {
        _S1257 = true;
    }
    else
    {
        _S1257 = !_S1255;
    }
    var _S1258 : vec2<i32>;
    if(_S1257)
    {
        var _S1259 : vec2<i32> = sampleNeighbor_0(_S1248, _S1254.seed);
        _S1258 = _S1259;
    }
    else
    {
        var _S1260 : vec2<i32> = storedNeighbor_0(_S1248);
        _S1258 = _S1260;
    }
    var _S1261 : bool = (_S1258.x) >= i32(0);
    var r_10 : Reservoir;
    if(_S1261)
    {
        var _S1262 : Reservoir = (loadReservoir(reservoir_prev, (_S1258)));
        var _S1263 : vec4<u32> = (textureLoad(duplication, (_S1258), 0, 0));
        var _S1264 : f32 = (bitcast<f32>((_S1263.x)));
        var _S1265 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1266 : bool = _S1265 == u32(1);
        var _S1267 : f32 = select(0.0f, _S1264, _S1266);
        var _S1268 : f32 = (mix((20.0f), (1.0f), (pow(_S1267, 0.10000000149011612f))));
        var _S1269 : f32 = min(_S1262.c, _S1268);
        var _S1270 : bool = ((false));
        var _S1271 : vec4<f32> = vec4<f32>(_S1262.f, 1.0f);
        var _S1272 : bool = !_S1270;
        if(_S1272)
        {
            _S1257 = _S1255;
        }
        else
        {
            _S1257 = false;
        }
        var to_current_0 : vec4<f32>;
        if(_S1257)
        {
            var _S1273 : vec4<u32> = (textureLoad(temporal_shifts, (_S1248), (u32(0)), 0));
            var _S1274 : vec4<f32> = (bitcast<vec4<f32>>((_S1273)));
            to_current_0 = _S1274;
        }
        else
        {
            if(_S1272)
            {
                var _S1275 : Shift = temporalShiftAt_0(_S1248, _S1258, u32(0));
                var _S1276 : vec4<f32> = vec4<f32>(_S1275.f, _S1275.jac);
                to_current_0 = _S1276;
            }
            else
            {
                to_current_0 = _S1271;
            }
        }
        var own_1 : Domain = _S1250;
        if(_S1270)
        {
            _S1257 = true;
        }
        else
        {
            var _S1277 : bool = ((false));
            var _S1278 : bool = !_S1277;
            if(_S1278)
            {
                _S1257 = (_S1254.w) > 0.0f;
            }
            else
            {
                _S1257 = false;
            }
            if(_S1257)
            {
                var _S1279 : bool = (storedDomain(reservoir_initial, (_S1248), &(own_1)));
                _S1257 = _S1279;
            }
            else
            {
                _S1257 = false;
            }
            if(_S1257)
            {
                var _S1280 : Domain = (previousDomain((_S1258)));
                var _S1281 : bool = sameDomain_0(_S1280, own_1);
                _S1257 = _S1281;
            }
            else
            {
                _S1257 = false;
            }
        }
        var _S1282 : vec4<f32> = vec4<f32>(_S1254.f, 1.0f);
        var _S1283 : bool = !_S1257;
        if(_S1283)
        {
            _S1257 = _S1255;
        }
        else
        {
            _S1257 = false;
        }
        var to_previous_0 : vec4<f32>;
        if(_S1257)
        {
            var _S1284 : vec4<u32> = (textureLoad(temporal_shifts, (_S1248), (u32(1)), 0));
            var _S1285 : vec4<f32> = (bitcast<vec4<f32>>((_S1284)));
            to_previous_0 = _S1285;
        }
        else
        {
            if(_S1283)
            {
                var _S1286 : Shift = temporalShiftAt_0(_S1248, _S1258, u32(1));
                var _S1287 : vec4<f32> = vec4<f32>(_S1286.f, _S1286.jac);
                to_previous_0 = _S1287;
            }
            else
            {
                to_previous_0 = _S1282;
            }
        }
        var _S1288 : f32 = resamplingTarget(_S1254.f);
        var _S1289 : f32 = resamplingTarget(_S1262.f);
        var _S1290 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1249, 0.0f, vec4<u32>(u32(0)), _S1249, _S1249), 0.0f, _S1249, u32(0));
        var sel_8 : Selection = _S1290;
        var _S1291 : u32 = (uniforms_uint.frame);
        var _S1292 : u32 = hash(_S1291);
        var _S1293 : u32 = global_invocation_id_7.x;
        var _S1294 : vec2<u32> = (uniforms_uint.render_size);
        var _S1295 : u32 = stream(_S1292, _S1293 + _S1294.x * global_invocation_id_7.y);
        var _S1296 : u32 = stream(_S1295, u32(194));
        sel_8.random_state = _S1296;
        var _S1297 : f32 = _S1254.c * _S1288;
        var _S1298 : f32 = resamplingTarget(to_previous_0.xyz);
        var _S1299 : f32 = _S1297 / (_S1297 + _S1269 * _S1298);
        var _S1300 : f32 = _S1269 * _S1289;
        var _S1301 : vec3<f32> = to_current_0.xyz;
        var _S1302 : f32 = resamplingTarget(_S1301);
        var _S1303 : f32 = _S1300 / (_S1300 + _S1254.c * _S1302);
        var _S1304 : vec2<f32> = vec2<f32>(_S1299, _S1303);
        offerShifted(&(sel_8), _S1254, Shift_x24init_0(_S1254.f, 1.0f), _S1299);
        offerShifted(&(sel_8), _S1262, Shift_x24init_0(_S1301, to_current_0.w), _S1303);
        var _S1305 : Reservoir = finalize(sel_8, _S1254.c + _S1269);
        r_10 = _S1305;
    }
    else
    {
        r_10 = _S1254;
    }
    storeReservoir(reservoir_temp_out, (_S1248), (r_10), (dom_8.hit));
    return;
}

fn restir_initial_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1306 : vec2<i32> = vec2<i32>(global_invocation_id_8.xy);
    var _S1307 : vec3<f32> = vec3<f32>(0.0f);
    var _S1308 : Domain = Domain_x24init_0(_S1307, _S1307, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_9 : Domain = _S1308;
    var _S1309 : bool = (currentDomain((_S1306), &(dom_9)));
    var _S1310 : bool = !_S1309;
    if(_S1310)
    {
        storeReservoir(reservoir_initial_out, (_S1306), (Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1307, 0.0f, vec4<u32>(u32(0)), _S1307, _S1307)), (dom_9.hit));
        return;
    }
    var _S1311 : u32 = (uniforms_uint.frame);
    var _S1312 : u32 = hash(_S1311);
    var _S1313 : u32 = global_invocation_id_8.x;
    var _S1314 : vec2<u32> = (uniforms_uint.render_size);
    var _S1315 : u32 = stream(_S1312, _S1313 + _S1314.x * global_invocation_id_8.y);
    var _S1316 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1307, 0.0f, vec4<u32>(u32(0)), _S1307, _S1307);
    var _S1317 : Selection = Selection_x24init_0(_S1316, 0.0f, _S1307, u32(0));
    var initial_0 : Selection = _S1317;
    var _S1318 : u32 = stream(_S1315, u32(193));
    initial_0.random_state = _S1318;
    var i_10 : u32 = u32(0);
    loop
    {
        var _S1319 : u32 = (uniforms_uint.samples);
        if(i_10 < _S1319)
        {
        }
        else
        {
            break;
        }
        var r_11 : Reservoir = _S1316;
        var _S1320 : u32 = stream(_S1315, i_10);
        r_11.seed = _S1320;
        var _S1321 : u32 = (uniforms_uint.samples);
        var _S1322 : Shift = walk_0(dom_9, r_11, false, 1.0f / f32(_S1321), &(initial_0));
        var i_11 : u32 = i_10 + u32(1);
        i_10 = i_11;
    }
    var _S1323 : Reservoir = finalize(initial_0, 1.0f);
    storeReservoir(reservoir_initial_out, (_S1306), (_S1323), (dom_9.hit));
    return;
}

fn normal_distribution( state_3 : u32) -> Random
{
    var _S1324 : Random = pcg(state_3);
    var _S1325 : Random = pcg(_S1324.state);
    var _S1326 : f32 = 6.28318548202514648f * _S1324.value;
    var _S1327 : f32 = sqrt(-2.0f * clamp(log(_S1325.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1325.state, _S1327 * cos(_S1326));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_4 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1328 : RandomSphere;
    _S1328.state = state_4;
    _S1328.value = value_1;
    return _S1328;
}

fn random_sphere( state_5 : u32) -> RandomSphere
{
    var _S1329 : Random = normal_distribution(state_5);
    var _S1330 : Random = normal_distribution(_S1329.state);
    var _S1331 : Random = normal_distribution(_S1330.state);
    var _S1332 : vec3<f32> = (normalize((vec3<f32>(_S1329.value, _S1330.value, _S1331.value))));
    return RandomSphere_x24init_0(_S1331.state, _S1332);
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_10 : vec3<f32>) -> mat3x3<f32>
{
    var _S1333 : vec3<f32> = p1_0 - p0_0;
    var _S1334 : vec3<f32> = p2_0 - p0_0;
    var _S1335 : vec2<f32> = uv1_0 - uv0_0;
    var _S1336 : vec2<f32> = uv2_0 - uv0_0;
    var _S1337 : f32 = _S1335.x;
    var _S1338 : f32 = _S1336.y;
    var _S1339 : f32 = _S1335.y;
    var _S1340 : f32 = _S1336.x;
    var _S1341 : f32 = _S1337 * _S1338 - _S1339 * _S1340;
    var _S1342 : f32 = 1.0f / _S1341;
    var _S1343 : vec3<f32> = vec3<f32>(_S1342);
    var t_21 : vec3<f32> = (_S1333 * vec3<f32>(_S1338) - _S1334 * vec3<f32>(_S1339)) * _S1343;
    var _S1344 : vec3<f32> = (_S1334 * vec3<f32>(_S1337) - _S1333 * vec3<f32>(_S1340)) * _S1343;
    var _S1345 : vec3<f32> = t_21 - n_10 * vec3<f32>(dot(n_10, t_21));
    var _S1346 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_10);
    var _S1347 : bool = (dot(_S1345, _S1345)) > 0.0f;
    var _S1348 : vec3<f32> = select(_S1346, _S1345, _S1347);
    var _S1349 : vec3<f32> = (normalize((_S1348)));
    var _S1350 : bool = (dot(cross(n_10, _S1349), _S1344)) > 0.0f;
    var t_22 : vec3<f32>;
    if(_S1350)
    {
        var _S1351 : vec3<f32> = ((-(_S1349)));
        t_22 = _S1351;
    }
    else
    {
        t_22 = _S1349;
    }
    var _S1352 : vec3<f32> = cross(n_10, t_22);
    return mat3x3<f32>(t_22, _S1352, n_10);
}

fn tangentToWorldNormalMap( v_5 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_5)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_4 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1353 : vec3<f32> = t1_0 - t0_0;
    var _S1354 : vec3<f32> = t2_2 - t0_0;
    var _S1355 : vec3<f32> = t2_2 - t1_0;
    var _S1356 : f32 = min(length(_S1353), min(length(_S1354), length(_S1355)));
    var _S1357 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1358 : vec3<f32> = (normalize((n0_0)));
    var _S1359 : f32 = dot(geometry_n_4, _S1358);
    var _S1360 : vec3<f32> = (normalize((n1_0)));
    var _S1361 : f32 = dot(geometry_n_4, _S1360);
    var _S1362 : vec3<f32> = (normalize((n2_0)));
    var _S1363 : vec3<f32> = acos(abs(vec3<f32>(_S1359, _S1361, dot(geometry_n_4, _S1362))));
    var _S1364 : vec3<f32> = clamp(tan(_S1363), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1357 * _S1364, uvw_0), 0.0f, _S1356 * 0.125f);
}

fn straightThrough( material_21 : Material) -> vec3<f32>
{
    return vec3<f32>((material_21.transmission * (1.0f - material_21.metallic))) * sqrt(material_21.albedo);
}

fn occluderTransmittance( toward_1 : vec3<f32>,  n_11 : vec3<f32>,  material_22 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var _S1365 : vec3<f32>;
    if((material_22.ior) == 1.0f)
    {
        var _S1366 : vec3<f32> = straightThrough(material_22);
        _S1365 = _S1366;
    }
    else
    {
        _S1365 = vec3<f32>(0.0f);
    }
    return _S1365 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn walk_hook( dom_10 : Domain,  r_12 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_9 : ptr<function, Selection>) -> Shift
{
    var _S1367 : Shift = walk_0(dom_10, r_12, replay_2, scale_3, &((*sel_9)));
    return _S1367;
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

