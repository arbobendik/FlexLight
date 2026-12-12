fn previousSeed_0( q_0 : vec2<i32>) -> u32
{
    var _S1 : bool = (all((q_0 >= vec2<i32>(i32(0)))));
    var _S2 : bool;
    if(_S1)
    {
        var _S3 : vec2<u32> = (uniforms_uint.render_size);
        _S2 = (all((q_0 < vec2<i32>(_S3))));
    }
    else
    {
        _S2 = false;
    }
    var seed_0 : u32;
    if(_S2)
    {
        var _S4 : vec4<u32> = (textureLoad(reservoir_prev, (q_0), (u32(0)), 0));
        var _S5 : u32 = _S4.x;
        var _S6 : bool = (bitcast<f32>((_S4.z))) > 0.0f;
        var _S7 : u32 = select(u32(0), _S5, _S6);
        seed_0 = _S7;
    }
    else
    {
        seed_0 = u32(0);
    }
    return seed_0;
}

fn shiftBinPath_0( path_0 : u32) -> u32
{
    var _S8 : u32 = (extractBits((path_0), (u32(10)), (u32(2))));
    var _S9 : bool = _S8 == u32(2);
    var _S10 : bool;
    if(_S9)
    {
        var _S11 : u32 = (extractBits((path_0), (u32(12)), (u32(3))));
        _S10 = _S11 == u32(4);
    }
    else
    {
        _S10 = false;
    }
    var _S12 : u32 = select(_S8, u32(4), _S10);
    var _S13 : u32 = (extractBits((path_0), (u32(5)), (u32(5))));
    var _S14 : u32 = (extractBits((path_0), (u32(0)), (u32(5))));
    var _S15 : u32 = _S14 + u32(1);
    var _S16 : bool = _S8 == u32(0);
    var _S17 : u32 = select(_S13, _S15, _S16);
    return _S12 * u32(8) + clamp(_S17, u32(1), u32(8)) - u32(1);
}

fn hash( x_0 : u32) -> u32
{
    var _S18 : u32 = x_0 * u32(747796405) + u32(2891336453);
    var _S19 : u32 = ((((_S18 >> ((((_S18 >> (u32(28)))) + u32(4))))) ^ (_S18))) * u32(277803737);
    return (((_S19 >> (u32(22)))) ^ (_S19));
}

fn partner_0( p_0 : vec2<i32>,  t_0 : u32) -> vec2<i32>
{
    var sizes_0 : array<i32, i32(3)> = array<i32, i32(3)>( i32(254), i32(230), i32(210) );
    var _S20 : u32 = (uniforms_uint.frame);
    var _S21 : u32 = hash(_S20 * u32(3) + t_0);
    var _S22 : vec2<i32> = vec2<i32>(i32(1));
    var _S23 : vec2<i32> = vec2<i32>(i32(-1));
    var _S24 : vec2<bool> = vec2<bool>(((_S21 & (u32(1)))) != u32(0), ((_S21 & (u32(2)))) != u32(0));
    var _S25 : vec2<i32> = select(_S22, _S23, _S24);
    var _S26 : bool = ((_S21 & (u32(4)))) != u32(0);
    var _S27 : vec2<i32> = vec2<i32>(i32((((_S21 >> (u32(8)))) & (u32(255)))), i32((((_S21 >> (u32(16)))) & (u32(255)))));
    var _S28 : vec2<i32> = p_0.yx;
    var _S29 : vec2<i32> = select(p_0, _S28, _S26);
    var _S30 : vec2<i32> = vec2<i32>(sizes_0[t_0]);
    var _S31 : vec2<i32> = _S29 % _S30;
    var _S32 : vec2<i32> = _S30 - _S31;
    var _S33 : vec2<bool> = _S25 < vec2<i32>(i32(0));
    var _S34 : vec2<i32> = select(_S31, _S32, _S33);
    var _S35 : vec2<i32> = (_S34 + _S27) % _S30;
    var _S36 : vec4<i32> = (textureLoad(pairing, (_S35), (t_0), 0));
    var _S37 : vec2<i32> = _S36.xy * _S25;
    var _S38 : vec2<i32> = _S37.yx;
    var _S39 : vec2<i32> = select(_S37, _S38, _S26);
    return p_0 + _S39;
}

fn spatialBins_0( p_1 : vec2<i32>,  _S40 : ptr<function, array<u32, i32(3)>>)
{
    var _S41 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_0 : array<u32, i32(3)>;
    bins_0[i32(0)] = u32(40);
    bins_0[i32(1)] = u32(40);
    bins_0[i32(2)] = u32(40);
    var _S42 : vec2<u32> = (uniforms_uint.render_size);
    var _S43 : vec2<i32> = vec2<i32>(_S42);
    var _S44 : bool = (any((p_1 >= _S43)));
    if(_S44)
    {
        (*_S40) = bins_0;
        return;
    }
    var _S45 : vec4<u32> = (textureLoad(reservoir_temp, (p_1), (u32(0)), 0));
    var _S46 : bool = !((bitcast<f32>((_S45.z))) > 0.0f);
    if(_S46)
    {
        (*_S40) = bins_0;
        return;
    }
    var _S47 : u32 = shiftBinPath_0(_S45.y);
    var _S48 : u32 = (uniforms_uint.restir_neighbours);
    var _S49 : u32 = min(_S48, u32(3));
    var t_1 : u32 = u32(0);
    loop
    {
        if(t_1 < _S49)
        {
        }
        else
        {
            break;
        }
        var _S50 : vec2<i32> = partner_0(p_1, t_1);
        var _S51 : bool = (all((_S50 >= vec2<i32>(i32(0)))));
        var _S52 : bool;
        if(_S51)
        {
            _S52 = (all((_S50 < _S43)));
        }
        else
        {
            _S52 = false;
        }
        if(_S52)
        {
            bins_0[t_1] = _S47;
        }
        var t_2 : u32 = t_1 + u32(1);
        t_1 = t_2;
    }
    (*_S40) = bins_0;
    return;
}

var<workgroup> bin_jobs_0 : array<atomic<u32>, i32(40)>;

var<workgroup> bin_offsets_0 : array<u32, i32(40)>;

fn queueShifts_0( p_2 : vec2<i32>,  bins_1 : array<u32, i32(3)>,  global_invocation_id_0 : vec3<u32>,  local_invocation_index_0 : u32)
{
    var _S53 : array<u32, i32(3)> = array<u32, i32(3)>(u32(0), u32(0), u32(0));
    var slots_0 : array<u32, i32(3)>;
    slots_0[i32(0)] = u32(0);
    slots_0[i32(1)] = u32(0);
    slots_0[i32(2)] = u32(0);
    var t_3 : u32 = u32(0);
    loop
    {
        if(t_3 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S54 : u32 = t_3;
        var _S55 : bool = (bins_1[t_3]) < u32(40);
        if(_S55)
        {
            var _S56 : u32 = atomicAdd(&(bin_jobs_0[bins_1[_S54]]), u32(1));
            slots_0[t_3] = _S56;
        }
        var t_4 : u32 = t_3 + u32(1);
        t_3 = t_4;
    }
    workgroupBarrier();
    var _S57 : bool = local_invocation_index_0 < u32(40);
    var bin_0 : u32;
    var groups_0 : u32;
    if(_S57)
    {
        var _S58 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_0]));
        var _S59 : bool = _S58 > u32(0);
        if(_S59)
        {
            bin_0 = u32(0);
            groups_0 = u32(0);
            loop
            {
                if(bin_0 < local_invocation_index_0)
                {
                }
                else
                {
                    break;
                }
                var _S60 : u32 = (atomicLoad(&shift_queue.counts[(bin_0)]));
                var start_0 : u32 = groups_0 + _S60;
                var bin_1 : u32 = bin_0 + u32(1);
                bin_0 = bin_1;
                groups_0 = start_0;
            }
            var _S61 : u32 = (atomicAdd(&shift_queue.cursors[(local_invocation_index_0)], (_S58)));
            bin_offsets_0[local_invocation_index_0] = groups_0 + _S61;
        }
    }
    workgroupBarrier();
    t_3 = u32(0);
    loop
    {
        if(t_3 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S62 : u32 = t_3;
        var _S63 : bool = (bins_1[t_3]) < u32(40);
        if(_S63)
        {
            shift_queue.jobs[(bin_offsets_0[bins_1[_S62]] + slots_0[t_3])] = ((((u32(p_2.x) | (((u32(p_2.y) << (u32(14))))))) | (((t_3 << (u32(28)))))));
        }
        var t_5 : u32 = t_3 + u32(1);
        t_3 = t_5;
    }
    var _S64 : bool = (all(((global_invocation_id_0.xy) == vec2<u32>(u32(0)))));
    if(_S64)
    {
        bin_0 = u32(0);
        groups_0 = u32(0);
        loop
        {
            if(bin_0 < u32(40))
            {
            }
            else
            {
                break;
            }
            var _S65 : u32 = (atomicLoad(&shift_queue.counts[(bin_0)]));
            var groups_1 : u32 = groups_0 + (_S65 + u32(63)) / u32(64);
            var bin_2 : u32 = bin_0 + u32(1);
            bin_0 = bin_2;
            groups_0 = groups_1;
        }
        shift_queue.dispatch = array<u32, 3>((min(groups_0, u32(65535))), ((groups_0 + u32(65534)) / u32(65535)), (u32(1)));
    }
    return;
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
     bounces : u32,
};

fn previousValid_0( q_1 : vec2<i32>) -> bool
{
    var _S66 : bool = (all((q_1 >= vec2<i32>(i32(0)))));
    var _S67 : bool;
    if(_S66)
    {
        var _S68 : vec2<u32> = (uniforms_uint.render_size);
        _S67 = (all((q_1 < vec2<i32>(_S68))));
    }
    else
    {
        _S67 = false;
    }
    if(_S67)
    {
        var _S69 : vec4<u32> = (textureLoad(reservoir_prev, (q_1), (u32(0)), 0));
        _S67 = (bitcast<f32>((_S69.w))) > 0.0f;
    }
    else
    {
        _S67 = false;
    }
    return _S67;
}

struct Domain
{
     x0 : vec3<f32>,
     x1 : vec3<f32>,
     hit : Hit,
     width : f32,
     spread : f32,
     raster : vec2<f32>,
};

fn Hit_x24init_0( uv_0 : vec2<f32>,  instance_index_0 : u32,  triangle_index_0 : u32,  is_point_light_0 : u32,  distance_0 : f32) -> Hit
{
    var _S70 : Hit;
    _S70.uv = uv_0;
    _S70.instance_index = instance_index_0;
    _S70.triangle_index = triangle_index_0;
    _S70.is_point_light = is_point_light_0;
    _S70.distance = distance_0;
    return _S70;
}

fn Domain_x24init_0( x0_0 : vec3<f32>,  x1_0 : vec3<f32>,  hit_0 : Hit,  width_0 : f32,  spread_0 : f32,  raster_0 : vec2<f32>) -> Domain
{
    var _S71 : Domain;
    _S71.x0 = x0_0;
    _S71.x1 = x1_0;
    _S71.hit = hit_0;
    _S71.width = width_0;
    _S71.spread = spread_0;
    _S71.raster = raster_0;
    return _S71;
}

fn sameDomain_0( a_0 : Domain,  b_0 : Domain) -> bool
{
    var _S72 : bool = (all(((a_0.x0) == (b_0.x0))));
    var _S73 : bool;
    if(_S72)
    {
        _S73 = (a_0.hit.instance_index) == (b_0.hit.instance_index);
    }
    else
    {
        _S73 = false;
    }
    if(_S73)
    {
        _S73 = (a_0.hit.triangle_index) == (b_0.hit.triangle_index);
    }
    else
    {
        _S73 = false;
    }
    if(_S73)
    {
        _S73 = (all(((a_0.hit.uv) == (b_0.hit.uv))));
    }
    else
    {
        _S73 = false;
    }
    return _S73;
}

fn project_0( view_0 : mat3x3<f32>,  camera_0 : vec3<f32>,  position_0 : vec3<f32>) -> vec2<f32>
{
    var _S74 : vec3<f32> = (((view_0) * (position_0 - camera_0)));
    var _S75 : vec2<f32> = vec2<f32>(0.5f);
    var _S76 : vec2<f32> = _S74.xy / vec2<f32>(_S74.z) * _S75 + _S75;
    var _S77 : vec2<f32> = vec2<f32>(_S76.x, 1.0f - _S76.y);
    var _S78 : vec2<u32> = (uniforms_uint.render_size);
    return _S77 * vec2<f32>(_S78);
}

fn pixelOf_0( position_1 : vec3<f32>,  previous_0 : bool) -> vec2<f32>
{
    if(previous_0)
    {
        var _S79 : mat3x3<f32> = (uniforms_float.prev_view_matrix);
        var _S80 : vec3<f32> = (uniforms_float.prev_camera_position);
        var _S81 : vec2<f32> = project_0(_S79, _S80, position_1);
        return _S81;
    }
    var _S82 : mat3x3<f32> = (uniforms_float.view_matrix);
    var _S83 : vec3<f32> = (uniforms_float.camera_position);
    var _S84 : vec2<f32> = project_0(_S82, _S83, position_1);
    return _S84;
}

fn temporalNeighbor_0( p_3 : vec2<i32>,  dom_0 : Domain,  seed_1 : u32) -> vec2<i32>
{
    var _S85 : bool = previousValid_0(p_3);
    var _S86 : bool;
    if(_S85)
    {
        var _S87 : Domain = (previousDomain((p_3)));
        var _S88 : bool = sameDomain_0(_S87, dom_0);
        _S86 = _S88;
    }
    else
    {
        _S86 = false;
    }
    if(_S86)
    {
        return p_3;
    }
    var _S89 : bool = (dom_0.hit.instance_index) == u32(4294967295);
    if(_S89)
    {
        return vec2<i32>(i32(-1));
    }
    var _S90 : vec2<f32> = pixelOf_0(dom_0.x1, true);
    var _S91 : vec2<i32> = vec2<i32>(floor(_S90));
    var _S92 : bool = previousValid_0(_S91);
    var _S93 : bool = !_S92;
    if(_S93)
    {
        return vec2<i32>(i32(-1));
    }
    var _S94 : vec4<u32> = (textureLoad(reservoir_prev, (_S91), (u32(0)), 0));
    var _S95 : Domain = (previousDomain((_S91)));
    var _S96 : bool = (_S95.hit.instance_index) == (dom_0.hit.instance_index);
    if(_S96)
    {
        var _S97 : f32 = distance(_S95.x1, dom_0.x1);
        var _S98 : f32 = dom_0.hit.distance * 8.0f;
        var _S99 : vec2<u32> = (uniforms_uint.render_size);
        _S86 = _S97 <= (_S98 / f32(_S99.x));
    }
    else
    {
        _S86 = false;
    }
    if(_S86)
    {
        return _S91;
    }
    var _S100 : vec2<f32> = vec2<f32>(p_3 + _S91) + vec2<f32>(1.0f);
    var _S101 : vec2<f32> = pixelOf_0(_S95.x1, false);
    var _S102 : vec2<i32> = vec2<i32>(floor(_S100 - _S101));
    var _S103 : vec2<i32> = vec2<i32>(i32(-1));
    var _S104 : bool = previousValid_0(_S102);
    var _S105 : vec2<i32> = select(_S103, _S102, _S104);
    return _S105;
}

fn sampleNeighbor_0( p_4 : vec2<i32>,  seed_2 : u32) -> vec2<i32>
{
    var _S106 : bool = ((false));
    if(_S106)
    {
        var _S107 : vec2<i32> = vec2<i32>(i32(-1));
        var _S108 : bool = previousValid_0(p_4);
        var _S109 : vec2<i32> = select(_S107, p_4, _S108);
        return _S109;
    }
    var _S110 : vec3<f32> = vec3<f32>(0.0f);
    var _S111 : vec2<f32> = vec2<f32>(0.0f);
    var _S112 : Domain = Domain_x24init_0(_S110, _S110, Hit_x24init_0(_S111, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S111);
    var dom_1 : Domain = _S112;
    var _S113 : vec2<u32> = (uniforms_uint.render_size);
    var _S114 : bool = (any((p_4 >= vec2<i32>(_S113))));
    var _S115 : bool;
    if(_S114)
    {
        _S115 = true;
    }
    else
    {
        var _S116 : bool = (storedDomain(reservoir_initial, (p_4), &(dom_1)));
        _S115 = !_S116;
    }
    if(_S115)
    {
        return vec2<i32>(i32(-1));
    }
    var _S117 : vec2<i32> = temporalNeighbor_0(p_4, dom_1, seed_2);
    return _S117;
}

fn storedNeighbor_0( p_5 : vec2<i32>) -> vec2<i32>
{
    var _S118 : Reservoir = (loadReservoir(reservoir_initial, (p_5)));
    var _S119 : vec2<i32> = sampleNeighbor_0(p_5, _S118.seed);
    return _S119;
}

struct ShiftJob
{
     dom : Domain,
     r : Reservoir,
};

fn Reservoir_x24init_0( seed_3 : u32,  path_1 : u32,  w_0 : f32,  c_0 : f32,  f_0 : vec3<f32>,  jac_0 : f32,  rc_0 : vec4<u32>,  dir_0 : vec3<f32>,  radiance_0 : vec3<f32>,  bounces_0 : u32) -> Reservoir
{
    var _S120 : Reservoir;
    _S120.seed = seed_3;
    _S120.path = path_1;
    _S120.w = w_0;
    _S120.c = c_0;
    _S120.f = f_0;
    _S120.jac = jac_0;
    _S120.rc = rc_0;
    _S120.dir = dir_0;
    _S120.radiance = radiance_0;
    _S120.bounces = bounces_0;
    return _S120;
}

fn ShiftJob_x24init_0( dom_2 : Domain,  r_0 : Reservoir) -> ShiftJob
{
    var _S121 : ShiftJob;
    _S121.dom = dom_2;
    _S121.r = r_0;
    return _S121;
}

fn temporalJob_0( p_6 : vec2<i32>,  q_2 : vec2<i32>,  t_6 : u32,  job_0 : ptr<function, ShiftJob>,  target_0 : bool) -> bool
{
    var _S122 : bool = t_6 > u32(1);
    var _S123 : bool;
    if(_S122)
    {
        _S123 = true;
    }
    else
    {
        var _S124 : vec2<u32> = (uniforms_uint.render_size);
        _S123 = (any((p_6 >= vec2<i32>(_S124))));
    }
    if(_S123)
    {
        _S123 = true;
    }
    else
    {
        var _S125 : bool = ((false));
        _S123 = _S125;
    }
    if(_S123)
    {
        _S123 = true;
    }
    else
    {
        _S123 = (q_2.x) < i32(0);
    }
    if(_S123)
    {
        return false;
    }
    var _S126 : bool = t_6 == u32(0);
    if(_S126)
    {
        var _S127 : bool = !target_0;
        if(_S127)
        {
            var _S128 : vec4<u32> = (textureLoad(reservoir_prev, (q_2), (u32(0)), 0));
            var _S129 : u32 = _S128.y;
            (*job_0).r.path = _S129;
            var _S130 : f32 = (bitcast<f32>((_S128.z)));
            (*job_0).r.w = _S130;
            return ((*job_0).r.w) > 0.0f;
        }
        var _S131 : Reservoir = (loadReservoir(reservoir_prev, (q_2)));
        (*job_0).r = _S131;
        var _S132 : bool = ((*job_0).r.w) > 0.0f;
        if(_S132)
        {
            var _S133 : Domain = (*job_0).dom;
            var _S134 : bool = (storedDomain(reservoir_initial, (p_6), &(_S133)));
            (*job_0).dom = _S133;
            _S123 = _S134;
        }
        else
        {
            _S123 = false;
        }
        return _S123;
    }
    var _S135 : Reservoir = (loadReservoir(reservoir_initial, (p_6)));
    (*job_0).r = _S135;
    var _S136 : bool = !target_0;
    if(_S136)
    {
        var _S137 : bool = ((false));
        _S123 = _S137;
    }
    else
    {
        _S123 = false;
    }
    if(_S123)
    {
        return ((*job_0).r.w) > 0.0f;
    }
    var _S138 : Domain = (previousDomain((q_2)));
    (*job_0).dom = _S138;
    var _S139 : vec3<f32> = vec3<f32>(0.0f);
    var _S140 : vec2<f32> = vec2<f32>(0.0f);
    var _S141 : Domain = Domain_x24init_0(_S139, _S139, Hit_x24init_0(_S140, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S140);
    var own_0 : Domain = _S141;
    var _S142 : bool = ((*job_0).r.w) > 0.0f;
    if(_S142)
    {
        var _S143 : bool = ((false));
        if(_S143)
        {
            _S123 = true;
        }
        else
        {
            var _S144 : bool = (storedDomain(reservoir_initial, (p_6), &(own_0)));
            if(_S144)
            {
                var _S145 : bool = sameDomain_0((*job_0).dom, own_0);
                _S123 = _S145;
            }
            else
            {
                _S123 = false;
            }
            _S123 = !_S123;
        }
    }
    else
    {
        _S123 = false;
    }
    return _S123;
}

fn shiftBin_0( r_1 : Reservoir) -> u32
{
    var _S146 : u32 = shiftBinPath_0(r_1.path);
    return _S146;
}

fn temporalBins_0( p_7 : vec2<i32>,  _S147 : ptr<function, array<u32, i32(3)>>)
{
    var _S148 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_2 : array<u32, i32(3)>;
    bins_2[i32(0)] = u32(40);
    bins_2[i32(1)] = u32(40);
    bins_2[i32(2)] = u32(40);
    var _S149 : vec2<i32> = storedNeighbor_0(p_7);
    var t_7 : u32 = u32(0);
    loop
    {
        if(t_7 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S150 : vec3<f32> = vec3<f32>(0.0f);
        var _S151 : vec2<f32> = vec2<f32>(0.0f);
        var _S152 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S150, _S150, Hit_x24init_0(_S151, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S151), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S150, 0.0f, vec4<u32>(u32(0)), _S150, _S150, u32(0)));
        var job_1 : ShiftJob = _S152;
        var _S153 : bool = temporalJob_0(p_7, _S149, t_7, &(job_1), false);
        if(_S153)
        {
            var _S154 : u32 = shiftBin_0(job_1.r);
            bins_2[t_7] = _S154;
        }
        var t_8 : u32 = t_7 + u32(1);
        t_7 = t_8;
    }
    (*_S147) = bins_2;
    return;
}

fn countShifts_0( bins_3 : array<u32, i32(3)>,  local_invocation_index_1 : u32)
{
    var t_9 : u32 = u32(0);
    loop
    {
        if(t_9 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S155 : u32 = t_9;
        var _S156 : bool = (bins_3[t_9]) < u32(40);
        if(_S156)
        {
            var _S157 : u32 = atomicAdd(&(bin_jobs_0[bins_3[_S155]]), u32(1));
        }
        var t_10 : u32 = t_9 + u32(1);
        t_9 = t_10;
    }
    workgroupBarrier();
    var _S158 : bool = local_invocation_index_1 < u32(40);
    if(_S158)
    {
        var _S159 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_1]));
        var _S160 : bool = _S159 > u32(0);
        if(_S160)
        {
            var _S161 : u32 = (atomicAdd(&shift_queue.counts[(local_invocation_index_1)], (_S159)));
        }
    }
    return;
}

fn spatialJob_0( p_8 : vec2<i32>,  t_11 : u32,  job_2 : ptr<function, ShiftJob>,  target_1 : bool) -> bool
{
    var _S162 : bool = t_11 > u32(2);
    var _S163 : bool;
    if(_S162)
    {
        _S163 = true;
    }
    else
    {
        var _S164 : vec2<u32> = (uniforms_uint.render_size);
        _S163 = (any((p_8 >= vec2<i32>(_S164))));
    }
    if(_S163)
    {
        return false;
    }
    var _S165 : vec4<u32> = (textureLoad(reservoir_temp, (p_8), (u32(0)), 0));
    var _S166 : vec2<i32> = partner_0(p_8, t_11);
    var _S167 : bool = !target_1;
    if(_S167)
    {
        var _S168 : u32 = _S165.y;
        (*job_2).r.path = _S168;
        var _S169 : f32 = (bitcast<f32>((_S165.z)));
        (*job_2).r.w = _S169;
        var _S170 : bool = ((*job_2).r.w) > 0.0f;
        if(_S170)
        {
            _S163 = (all((_S166 >= vec2<i32>(i32(0)))));
        }
        else
        {
            _S163 = false;
        }
        if(_S163)
        {
            var _S171 : vec2<u32> = (uniforms_uint.render_size);
            _S163 = (all((_S166 < vec2<i32>(_S171))));
        }
        else
        {
            _S163 = false;
        }
        return _S163;
    }
    var _S172 : bool = !((bitcast<f32>((_S165.z))) > 0.0f);
    if(_S172)
    {
        _S163 = true;
    }
    else
    {
        var _S173 : u32 = _S165.x;
        var _S174 : Domain = (*job_2).dom;
        var _S175 : bool = (storedDomain(reservoir_temp, (_S166), &(_S174)));
        (*job_2).dom = _S174;
        _S163 = !_S175;
    }
    if(_S163)
    {
        return false;
    }
    var _S176 : Reservoir = (loadReservoir(reservoir_temp, (p_8)));
    (*job_2).r = _S176;
    return true;
}

struct Shift
{
     f : vec3<f32>,
     jac : f32,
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

fn Selection_x24init_0( r_2 : Reservoir,  w_sum_0 : f32,  color_0 : vec3<f32>,  random_state_0 : u32,  glow_0 : vec3<f32>,  sums_0 : bool) -> Selection
{
    var _S177 : Selection;
    _S177.r = r_2;
    _S177.w_sum = w_sum_0;
    _S177.color = color_0;
    _S177.random_state = random_state_0;
    _S177.glow = glow_0;
    _S177.sums = sums_0;
    return _S177;
}

fn Shift_x24init_0( f_1 : vec3<f32>,  jac_1 : f32) -> Shift
{
    var _S178 : Shift;
    _S178.f = f_1;
    _S178.jac = jac_1;
    return _S178;
}

struct NEEVertex
{
     none : bool,
     pdf : f32,
     origin : vec3<f32>,
     smooth_n : vec3<f32>,
     start : vec3<f32>,
};

struct Vertex
{
     rough : bool,
     lobe : u32,
     pdf : f32,
     cos : f32,
     inside : bool,
};

fn Ray_x24init_0( origin_0 : vec3<f32>,  unit_direction_0 : vec3<f32>) -> Ray
{
    var _S179 : Ray;
    _S179.origin = origin_0;
    _S179.unit_direction = unit_direction_0;
    return _S179;
}

fn NEEVertex_x24init_0( none_0 : bool,  pdf_0 : f32,  origin_1 : vec3<f32>,  smooth_n_0 : vec3<f32>,  start_1 : vec3<f32>) -> NEEVertex
{
    var _S180 : NEEVertex;
    _S180.none = none_0;
    _S180.pdf = pdf_0;
    _S180.origin = origin_1;
    _S180.smooth_n = smooth_n_0;
    _S180.start = start_1;
    return _S180;
}

fn Vertex_x24init_0( rough_0 : bool,  lobe_0 : u32,  pdf_1 : f32,  cos_0 : f32,  inside_0 : bool) -> Vertex
{
    var _S181 : Vertex;
    _S181.rough = rough_0;
    _S181.lobe = lobe_0;
    _S181.pdf = pdf_1;
    _S181.cos = cos_0;
    _S181.inside = inside_0;
    return _S181;
}

fn HookScene_bounceLimits_0() -> u32
{
    return u32(528349151);
}

struct Medium
{
     scatter : vec3<f32>,
     extinction : vec3<f32>,
     g : f32,
};

fn noiseOffset( k_0 : u32,  size_0 : u32) -> vec2<u32>
{
    var _S182 : vec2<u32> = vec2<u32>(u32(16));
    return ((((vec2<u32>(k_0 * u32(3242174889), k_0 * u32(2447445414)) >> (_S182))) * vec2<u32>(size_0)) >> (_S182));
}

fn noiseAddress( origin_2 : u32,  bounce_0 : u32) -> u32
{
    var _S183 : vec2<u32> = vec2<u32>((origin_2 & (u32(2047))), (((origin_2 >> (u32(11)))) & (u32(2047))));
    var _S184 : u32 = u32(64) + bounce_0 * u32(17);
    var _S185 : u32 = (fkBlueNoiseSize());
    var _S186 : vec2<u32> = noiseOffset(_S184, _S185);
    var _S187 : vec2<u32> = ((_S183 + _S186) & (vec2<u32>(u32(2047))));
    return ((((_S187.x) | ((((_S187.y) << (u32(11))))))) | (((((origin_2 >> (u32(22)))) << (u32(22))))));
}

fn arrivesBehind_0( dir_1 : vec3<f32>,  n_0 : vec3<f32>) -> bool
{
    return (dot(dir_1, n_0)) > 0.0f;
}

fn facingSign( transmission_0 : f32,  face_0 : vec3<f32>,  direction_0 : vec3<f32>) -> f32
{
    var _S188 : bool = transmission_0 > 0.0f;
    var _S189 : bool;
    if(_S188)
    {
        _S189 = true;
    }
    else
    {
        _S189 = (dot(face_0, direction_0)) < 0.0f;
    }
    var _S190 : f32 = select(-1.0f, 1.0f, _S189);
    return _S190;
}

fn facingRay_0( surface_0 : Surface,  dir_2 : vec3<f32>) -> Surface
{
    var _S191 : f32 = facingSign(surface_0.material.transmission, surface_0.geometry_n, dir_2);
    var faced_0 : Surface = surface_0;
    var _S192 : vec3<f32> = vec3<f32>(_S191);
    var _S193 : vec3<f32> = surface_0.smooth_n * _S192;
    faced_0.smooth_n = _S193;
    var _S194 : vec3<f32> = surface_0.geometry_n * _S192;
    faced_0.geometry_n = _S194;
    return faced_0;
}

var<private> SPECTRAL_PRIMARIES_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f );
fn upsample( rgb_0 : vec3<f32>,  wavelength_0 : f32) -> f32
{
    var _S195 : f32 = clamp((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S196 : u32 = min(u32(_S195), u32(79));
    var _S197 : u32 = u32(3) * _S196;
    var _S198 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S197], SPECTRAL_PRIMARIES_0[_S197 + u32(1)], SPECTRAL_PRIMARIES_0[_S197 + u32(2)]);
    var _S199 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S197 + u32(3)], SPECTRAL_PRIMARIES_0[_S197 + u32(4)], SPECTRAL_PRIMARIES_0[_S197 + u32(5)]);
    return dot(rgb_0, _S198 + (_S199 - _S198) * vec3<f32>((_S195 - f32(_S196))));
}

fn beerLambert( distance_1 : f32,  absorption_0 : vec3<f32>) -> vec3<f32>
{
    var _S200 : vec3<f32> = max(absorption_0, vec3<f32>(0.0000152587890625f));
    return exp(vec3<f32>(distance_1) * log(_S200));
}

fn dispersive( material_0 : Material) -> bool
{
    var _S201 : bool = (material_0.dispersion) > 0.0f;
    var _S202 : bool;
    if(_S201)
    {
        _S202 = (material_0.ior) != 1.0f;
    }
    else
    {
        _S202 = false;
    }
    return _S202;
}

fn stream( seed_4 : u32,  index_0 : u32) -> u32
{
    var _S203 : u32 = hash(index_0);
    var _S204 : u32 = hash((seed_4 ^ (_S203)));
    return _S204;
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S205 : Random;
    _S205.state = state_0;
    _S205.value = value_0;
    return _S205;
}

fn pcg( state_1 : u32) -> Random
{
    var _S206 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S207 : u32 = hash(state_1);
    return Random_x24init_0(_S206, f32(_S207) / 4.294967296e+09f);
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
        var _S208 : u32 = (low_0 + high_0 + u32(1)) / u32(2);
        var _S209 : bool = (WAVELENGTH_CDF_0[_S208]) <= u_0;
        if(_S209)
        {
            low_0 = _S208;
        }
        else
        {
            var _S210 : u32 = _S208 - u32(1);
            high_0 = _S210;
        }
    }
    var _S211 : u32 = low_0;
    var _S212 : f32 = WAVELENGTH_CDF_0[low_0 + u32(1)] - WAVELENGTH_CDF_0[low_0];
    return vec2<f32>(0.37999999523162842f + 0.00499999988824129f * (f32(low_0) + (u_0 - WAVELENGTH_CDF_0[_S211]) / _S212), _S212 / 0.00499999988824129f);
}

var<private> WAVELENGTH_WEIGHTS_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f );
fn wavelengthWeights( wavelength_1 : f32) -> vec3<f32>
{
    var _S213 : f32 = clamp((wavelength_1 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S214 : u32 = min(u32(_S213), u32(79));
    var _S215 : u32 = u32(3) * _S214;
    var _S216 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S215], WAVELENGTH_WEIGHTS_0[_S215 + u32(1)], WAVELENGTH_WEIGHTS_0[_S215 + u32(2)]);
    var _S217 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S215 + u32(3)], WAVELENGTH_WEIGHTS_0[_S215 + u32(4)], WAVELENGTH_WEIGHTS_0[_S215 + u32(5)]);
    return _S216 + (_S217 - _S216) * vec3<f32>((_S213 - f32(_S214)));
}

fn atWavelength( material_1 : Material,  wavelength_2 : f32) -> Material
{
    var at_0 : Material = material_1;
    var _S218 : f32 = upsample(material_1.albedo, wavelength_2);
    var _S219 : vec3<f32> = vec3<f32>(_S218);
    at_0.albedo = _S219;
    var _S220 : f32 = upsample(material_1.emissive, wavelength_2);
    var _S221 : vec3<f32> = vec3<f32>(_S220);
    at_0.emissive = _S221;
    var _S222 : f32 = upsample(material_1.absorption, wavelength_2);
    var _S223 : vec3<f32> = vec3<f32>(_S222);
    at_0.absorption = _S223;
    var _S224 : f32 = upsample(material_1.specular_tint, wavelength_2);
    var _S225 : vec3<f32> = vec3<f32>(_S224);
    at_0.specular_tint = _S225;
    var _S226 : f32 = upsample(material_1.translucent, wavelength_2);
    var _S227 : vec3<f32> = vec3<f32>(_S226);
    at_0.translucent = _S227;
    var _S228 : f32 = upsample(material_1.sheen, wavelength_2);
    var _S229 : vec3<f32> = vec3<f32>(_S228);
    at_0.sheen = _S229;
    var _S230 : f32 = upsample(material_1.coat_tint, wavelength_2);
    var _S231 : vec3<f32> = vec3<f32>(_S230);
    at_0.coat_tint = _S231;
    return at_0;
}

fn pathMaterial( material_2 : Material,  wavelength_3 : f32) -> Material
{
    var _S232 : bool = wavelength_3 > 0.0f;
    var at_1 : Material;
    if(_S232)
    {
        var _S233 : Material = atWavelength(material_2, wavelength_3);
        at_1 = _S233;
    }
    else
    {
        at_1 = material_2;
    }
    return at_1;
}

fn rgb_to_greyscale( rgb_1 : vec3<f32>) -> f32
{
    return dot(rgb_1, vec3<f32>(0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

fn isTranslucent_0( material_3 : Material) -> bool
{
    var _S234 : f32 = rgb_to_greyscale(material_3.translucent);
    return _S234 > 0.0f;
}

fn dispersedIor( ior_0 : f32,  dispersion_0 : f32,  wavelength_4 : f32) -> f32
{
    var _S235 : bool = !(dispersion_0 > 0.0f);
    if(_S235)
    {
        return ior_0;
    }
    var _S236 : f32 = (ior_0 - 1.0f) * dispersion_0 / 1.90962409973144531f;
    return ior_0 + _S236 * (1.0f / (wavelength_4 * wavelength_4) - 2.89662933349609375f);
}

fn vertexEta( material_4 : Material,  n_dot_v_0 : f32) -> vec2<f32>
{
    var _S237 : bool = n_dot_v_0 < 0.0f;
    var _S238 : f32 = select(1.0f, material_4.ior, _S237);
    var _S239 : f32 = select(material_4.ior, 1.0f, _S237);
    return vec2<f32>(_S238, _S239);
}

fn wavelengthEta( material_5 : Material,  n_dot_v_1 : f32,  wavelength_5 : f32) -> vec2<f32>
{
    var refractive_0 : Material = material_5;
    var _S240 : bool = wavelength_5 > 0.0f;
    if(_S240)
    {
        var _S241 : f32 = dispersedIor(material_5.ior, material_5.dispersion, wavelength_5);
        refractive_0.ior = _S241;
    }
    var _S242 : vec2<f32> = vertexEta(refractive_0, n_dot_v_1);
    return _S242;
}

struct Facets
{
     h : vec3<f32>,
     coat_h : vec3<f32>,
};

fn Facets_x24init_0( h_0 : vec3<f32>,  coat_h_0 : vec3<f32>) -> Facets
{
    var _S243 : Facets;
    _S243.h = h_0;
    _S243.coat_h = coat_h_0;
    return _S243;
}

struct AnisotropicFrame
{
     tangent : vec3<f32>,
     alphas : vec2<f32>,
};

fn AnisotropicFrame_x24init_0( tangent_0 : vec3<f32>,  alphas_0 : vec2<f32>) -> AnisotropicFrame
{
    var _S244 : AnisotropicFrame;
    _S244.tangent = tangent_0;
    _S244.alphas = alphas_0;
    return _S244;
}

fn tangentToWorld( v_0 : vec3<f32>,  n_1 : vec3<f32>) -> vec3<f32>
{
    const a_1 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S245 : bool = (abs(dot(n_1, a_1))) > 0.9999847412109375f;
    var a_2 : vec3<f32>;
    if(_S245)
    {
        const _S246 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_2 = _S246;
    }
    else
    {
        a_2 = a_1;
    }
    var _S247 : vec3<f32> = (normalize((cross(n_1, a_2))));
    var _S248 : vec3<f32> = cross(n_1, _S247);
    return vec3<f32>(v_0.x) * _S247 + vec3<f32>(v_0.y) * n_1 + vec3<f32>(v_0.z) * _S248;
}

fn anisotropicFrame( material_6 : Material,  n_i_0 : vec3<f32>) -> AnisotropicFrame
{
    var _S249 : vec3<f32>;
    var _S250 : f32 = material_6.roughness;
    var _S251 : f32 = _S250 * _S250;
    var _S252 : bool = ((ANISOTROPY));
    var _S253 : bool = !_S252;
    var _S254 : bool;
    if(_S253)
    {
        _S254 = true;
    }
    else
    {
        _S254 = (material_6.anisotropy) == 0.0f;
    }
    if(_S254)
    {
        _S254 = true;
    }
    else
    {
        _S254 = !(_S251 > 0.0f);
    }
    if(_S254)
    {
        return AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f));
    }
    loop
    {
        var _S255 : vec3<f32> = material_6.tangent - n_i_0 * vec3<f32>(dot(n_i_0, material_6.tangent));
        var _S256 : bool = (dot(_S255, _S255)) > 0.0f;
        if(_S256)
        {
            var _S257 : vec3<f32> = (normalize((_S255)));
            _S249 = _S257;
            break;
        }
        var _S258 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_i_0);
        var _S259 : vec3<f32> = (normalize((_S258)));
        _S249 = _S259;
        break;
    }
    var _S260 : f32 = 6.28318548202514648f * material_6.anisotropic_rotation;
    var _S261 : f32 = sqrt(1.0f - 0.89999997615814209f * abs(material_6.anisotropy));
    var _S262 : f32 = 1.0f / _S261;
    var _S263 : bool = (material_6.anisotropy) < 0.0f;
    var _S264 : f32 = select(_S261, _S262, _S263);
    return AnisotropicFrame_x24init_0(_S249 * vec3<f32>(cos(_S260)) + cross(n_i_0, _S249) * vec3<f32>(sin(_S260)), vec2<f32>(_S251 / _S264, _S251 * _S264));
}

fn noiseTexel_0( address_0 : u32,  variable_0 : u32) -> u32
{
    var _S265 : u32 = (address_0 >> (u32(22)));
    var _S266 : u32 = _S265 / u32(32);
    var _S267 : u32 = (fkBlueNoiseSize());
    var _S268 : u32 = (variable_0 & (u32(2147483647)));
    var _S269 : u32 = stream(_S266, _S268);
    var _S270 : vec2<u32> = vec2<u32>((address_0 & (u32(2047))), (((address_0 >> (u32(11)))) & (u32(2047))));
    var _S271 : vec2<u32> = noiseOffset(_S268, _S267);
    var _S272 : vec2<u32> = _S270 + _S271;
    var _S273 : vec2<u32> = noiseOffset(u32(4096) + _S266, _S267);
    var _S274 : vec2<u32> = ((_S272 + _S273 + vec2<u32>(_S269, (_S269 >> (u32(16))))) & (vec2<u32>((_S267 - u32(1)))));
    var _S275 : u32 = (fkBlueNoise((_S274.x), (_S274.y), ((_S265 + (((_S266 * u32(2654435769)) >> (u32(27))))) % u32(32))));
    return _S275;
}

fn noiseValue_0( rank_0 : u32) -> f32
{
    return (f32((rank_0 & (u32(65535)))) + 0.5f) / 6.5536e+04f;
}

fn drawPair( address_1 : u32,  variable_1 : u32) -> vec2<f32>
{
    var _S276 : u32 = noiseTexel_0(address_1, variable_1);
    var _S277 : bool = _S276 == u32(4294967295);
    if(_S277)
    {
        var _S278 : u32 = stream(address_1, variable_1);
        var _S279 : Random = pcg(_S278);
        var _S280 : Random = pcg(_S279.state);
        return vec2<f32>(_S279.value, _S280.value);
    }
    var _S281 : f32 = noiseValue_0(_S276);
    var _S282 : f32 = noiseValue_0((_S276 >> (u32(16))));
    return vec2<f32>(_S281, _S282);
}

fn anisotropicLocal( w_1 : vec3<f32>,  t_12 : vec3<f32>,  n_2 : vec3<f32>) -> vec3<f32>
{
    return vec3<f32>(dot(w_1, t_12), dot(w_1, cross(n_2, t_12)), dot(w_1, n_2));
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_0 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S283 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z))));
    var _S284 : f32 = _S283.x;
    var _S285 : f32 = _S283.y;
    var _S286 : f32 = _S284 * _S284 + _S285 * _S285;
    const _S287 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S288 : vec3<f32> = vec3<f32>(- _S285, _S284, 0.0f);
    var _S289 : f32 = (inverseSqrt((_S286)));
    var _S290 : vec3<f32> = _S288 * vec3<f32>(_S289);
    var _S291 : bool = _S286 > 0.0f;
    var _S292 : vec3<f32> = select(_S287, _S290, _S291);
    var _S293 : vec3<f32> = cross(_S283, _S292);
    var _S294 : f32 = sqrt(U1_0);
    var _S295 : f32 = 6.28318548202514648f * U2_0;
    var _S296 : f32 = _S294 * cos(_S295);
    var t2_0 : f32 = _S294 * sin(_S295);
    var _S297 : f32 = 0.5f * (1.0f + _S283.z);
    var t2_1 : f32 = (1.0f - _S297) * sqrt(max(0.0f, 1.0f - _S296 * _S296)) + _S297 * t2_0;
    var _S298 : vec3<f32> = vec3<f32>(_S296) * _S292 + vec3<f32>(t2_1) * _S293;
    var _S299 : f32 = ((_S296));
    var _S300 : f32 = ((_S296));
    var _S301 : vec3<f32> = _S298 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S299 * _S300 - t2_1 * t2_1))) * _S283;
    var _S302 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * _S301.x, alpha_0 * _S301.y, max(0.0f, _S301.z)))));
    return _S302;
}

fn sampleHalfVector( v_1 : vec3<f32>,  n_i_1 : vec3<f32>,  alpha_1 : f32,  frame_0 : AnisotropicFrame,  random_state_1 : ptr<function, u32>,  first_0 : u32) -> vec3<f32>
{
    var _S303 : vec2<f32> = drawPair((*random_state_1), first_0);
    var _S304 : bool = !((frame_0.alphas.x) > 0.0f);
    var tangent_1 : vec3<f32>;
    var alphas_1 : vec2<f32>;
    if(_S304)
    {
        const a_3 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
        var _S305 : bool = (abs(dot(n_i_1, a_3))) > 0.9999847412109375f;
        if(_S305)
        {
            const _S306 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
            tangent_1 = _S306;
        }
        else
        {
            tangent_1 = a_3;
        }
        var _S307 : vec3<f32> = (normalize((cross(n_i_1, tangent_1))));
        var _S308 : vec2<f32> = vec2<f32>(alpha_1);
        tangent_1 = _S307;
        alphas_1 = _S308;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    var _S309 : vec3<f32> = anisotropicLocal(v_1, tangent_1, n_i_1);
    var _S310 : f32 = alphas_1.x;
    var _S311 : f32 = alphas_1.y;
    var _S312 : vec3<f32> = sampleGGXVNDF(vec3<f32>(_S310 * _S309.x, _S311 * _S309.y, _S309.z), 1.0f, _S303.x, _S303.y);
    var _S313 : vec3<f32> = (normalize((vec3<f32>(_S310 * _S312.x, _S311 * _S312.y, _S312.z))));
    return vec3<f32>(_S313.x) * tangent_1 + vec3<f32>(_S313.y) * cross(n_i_1, tangent_1) + vec3<f32>(_S313.z) * n_i_1;
}

struct CoatFrame
{
     normal : vec3<f32>,
     alpha : f32,
     ior : f32,
};

fn CoatFrame_x24init_0( normal_0 : vec3<f32>,  alpha_2 : f32,  ior_1 : f32) -> CoatFrame
{
    var _S314 : CoatFrame;
    _S314.normal = normal_0;
    _S314.alpha = alpha_2;
    _S314.ior = ior_1;
    return _S314;
}

fn coatFrame( material_7 : Material,  n_3 : vec3<f32>) -> CoatFrame
{
    var _S315 : CoatFrame = CoatFrame_x24init_0(vec3<f32>(0.0f), 0.0f, 0.0f);
    var _S316 : bool = (material_7.coat) > 0.0f;
    var frame_1 : CoatFrame;
    if(_S316)
    {
        var _S317 : vec3<f32> = material_7.coat_normal;
        var _S318 : bool = (dot(_S317, _S317)) > 0.0f;
        var n_c_0 : vec3<f32>;
        if(_S318)
        {
            var _S319 : vec3<f32> = (normalize((material_7.coat_normal)));
            n_c_0 = _S319;
        }
        else
        {
            n_c_0 = n_3;
        }
        var _S320 : f32 = (sign((dot(n_c_0, n_3))));
        var _S321 : f32 = material_7.coat_roughness;
        var _S322 : CoatFrame = CoatFrame_x24init_0(n_c_0 * vec3<f32>(_S320), _S321 * _S321, max(material_7.coat_ior, 1.00999999046325684f));
        frame_1 = _S322;
    }
    else
    {
        frame_1 = _S315;
    }
    return frame_1;
}

fn coatHalf( v_2 : vec3<f32>,  coat_frame_0 : CoatFrame,  random_state_2 : u32) -> vec3<f32>
{
    var _S323 : bool = !((dot(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S323)
    {
        return vec3<f32>(0.0f);
    }
    var state_2 : u32 = random_state_2;
    var _S324 : vec3<f32> = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f)), &(state_2), u32(1));
    return _S324;
}

fn drawFacets( in_dir_0 : vec3<f32>,  n_4 : vec3<f32>,  material_8 : Material,  random_state_3 : u32) -> Facets
{
    var _S325 : vec3<f32> = ((-(in_dir_0)));
    var _S326 : f32 = (sign((dot(n_4, _S325))));
    var _S327 : vec3<f32> = n_4 * vec3<f32>(_S326);
    var state_3 : u32 = random_state_3;
    var _S328 : f32 = material_8.roughness;
    var _S329 : f32 = _S328 * _S328;
    var _S330 : AnisotropicFrame = anisotropicFrame(material_8, _S327);
    var _S331 : vec3<f32> = sampleHalfVector(_S325, _S327, _S329, _S330, &(state_3), u32(0));
    var _S332 : CoatFrame = coatFrame(material_8, _S327);
    var _S333 : vec3<f32> = coatHalf(_S325, _S332, random_state_3);
    return Facets_x24init_0(_S331, _S333);
}

fn withinLimits( counts_0 : u32,  limits_0 : u32) -> bool
{
    return (((((limits_0 | (u32(545392672)))) - ((counts_0 & (u32(3749574623))))) & (u32(545392672)))) == u32(545392672);
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S334 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S335 : f32 = eta_i_0 / eta_o_0 * _S334;
    var _S336 : bool = _S335 < 1.0f;
    var kr_0 : f32;
    if(_S336)
    {
        var _S337 : f32 = sqrt(max(0.0f, 1.0f - _S335 * _S335));
        var _S338 : bool = eta_i_0 == eta_o_0;
        var _S339 : f32 = select(_S337, cos_theta_0, _S338);
        var _S340 : f32 = eta_o_0 * cos_theta_0;
        var _S341 : f32 = eta_i_0 * _S339;
        var _S342 : f32 = (_S340 - _S341) / (_S340 + _S341);
        var _S343 : f32 = eta_i_0 * cos_theta_0;
        var _S344 : f32 = eta_o_0 * _S339;
        var _S345 : f32 = (_S343 - _S344) / (_S343 + _S344);
        var _S346 : f32 = (_S342 * _S342 + _S345 * _S345) / 2.0f;
        kr_0 = _S346;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

fn neeDecision( material_9 : Material,  n_dot_v_2 : f32,  eta_i_1 : f32,  eta_o_1 : f32) -> bool
{
    var _S347 : f32 = fresnel(abs(n_dot_v_2), eta_i_1, eta_o_1);
    var _S348 : vec3<f32> = (mix((vec3<f32>(_S347)), (material_9.albedo), (material_9.metallic)));
    var _S349 : f32 = rgb_to_greyscale(_S348);
    var _S350 : f32 = max((1.0f - _S349) * (1.0f - material_9.metallic) * (1.0f - material_9.transmission), 0.0f);
    var _S351 : bool = _S350 > 0.03999999910593033f;
    var _S352 : bool;
    if(_S351)
    {
        _S352 = true;
    }
    else
    {
        _S352 = (material_9.roughness) > 0.10000000149011612f;
    }
    return _S352;
}

fn emitted_0( emissive_0 : vec3<f32>,  dir_3 : vec3<f32>,  n_5 : vec3<f32>) -> vec3<f32>
{
    var _S353 : f32 = (sign((dot((vec3<f32>(0) - dir_3), n_5))));
    var _S354 : vec3<f32> = emissive_0 * vec3<f32>(max(_S353, 0.0f));
    var _S355 : bool = ((false));
    var _S356 : vec3<f32> = select(_S354, emissive_0, _S355);
    return _S356;
}

fn arrivalLobe_0( b_1 : u32,  prev_lobe_0 : u32) -> u32
{
    var _S357 : bool = b_1 > u32(0);
    var _S358 : u32 = select(u32(3), prev_lobe_0, _S357);
    return _S358;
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
    var _S359 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S360 : bool = cos_a_0 > cos_b_0;
    var _S361 : f32 = select(_S359, 1.0f, _S360);
    return _S361;
}

fn importance( node_0 : LightBounds,  p_9 : vec3<f32>,  normal_1 : vec3<f32>) -> f32
{
    var _S362 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S363 : vec3<f32> = node_0.high - node_0.low;
    var _S364 : vec3<f32> = p_9 - _S362;
    var _S365 : vec3<f32> = (normalize((_S364)));
    var _S366 : f32 = dot(_S364, _S364);
    var _S367 : f32 = dot(_S363, _S363) / 4.0f;
    var _S368 : f32 = abs(dot(node_0.w, _S365));
    var _S369 : f32 = sine(node_0.cos_theta_o);
    var _S370 : f32 = sqrt(max(1.0f - _S367 / _S366, 0.0f));
    var _S371 : bool = _S366 < _S367;
    var _S372 : f32 = select(_S370, -1.0f, _S371);
    var _S373 : f32 = sine(_S372);
    var _S374 : f32 = sine(_S368);
    var _S375 : f32 = cosSubClamped(_S374, _S368, _S369, node_0.cos_theta_o);
    var _S376 : f32 = sine(_S368);
    var _S377 : f32 = _S376 * node_0.cos_theta_o - _S368 * _S369;
    var _S378 : bool = _S368 > (node_0.cos_theta_o);
    var _S379 : f32 = select(_S377, 0.0f, _S378);
    var _S380 : f32 = cosSubClamped(_S379, _S375, _S373, _S372);
    var _S381 : bool = _S380 <= 0.0f;
    if(_S381)
    {
        return 0.0f;
    }
    var _S382 : f32 = - dot(_S365, normal_1);
    var _S383 : f32 = node_0.phi * _S380 / max(_S366, _S367);
    var _S384 : f32 = sine(_S382);
    var _S385 : f32 = cosSubClamped(_S384, _S382, _S373, _S372);
    var _S386 : bool = (dot(normal_1, normal_1)) == 0.0f;
    var _S387 : f32 = select(_S385, 1.0f, _S386);
    return max(_S383 * _S387, 0.0f);
}

fn childShare( first_1 : LightBounds,  second_0 : LightBounds,  p_10 : vec3<f32>,  normal_2 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S388 : f32 = importance(first_1, p_10, normal_2);
    var _S389 : f32 = importance(second_0, p_10, normal_2);
    var _S390 : vec2<f32> = vec2<f32>(_S388, _S389);
    var _S391 : f32 = _S390[child_0] / (_S388 + _S389);
    var _S392 : bool = (_S390[child_0]) > 0.0f;
    var _S393 : f32 = select(0.0f, _S391, _S392);
    return _S393;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_0 : f32,  p_11 : vec3<f32>) -> f32
{
    var _S394 : vec3<f32> = center_0 - p_11;
    var _S395 : f32 = radius_0 * radius_0 / dot(_S394, _S394);
    var _S396 : bool = _S395 >= 1.0f;
    if(_S396)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S395)) / (6.28318548202514648f * _S395);
}

fn softDisk( c_2 : vec3<f32>,  r_3 : f32,  p_12 : vec3<f32>) -> mat3x3<f32>
{
    var _S397 : vec3<f32> = (normalize((c_2 - p_12)));
    var _S398 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), _S397);
    var _S399 : vec3<f32> = vec3<f32>(r_3);
    var _S400 : vec3<f32> = c_2 + _S399 * _S398;
    var _S401 : vec3<f32> = tangentToWorld(vec3<f32>(0.0f, 0.0f, 1.0f), _S397);
    return mat3x3<f32>(c_2, _S400, c_2 + _S399 * _S401);
}

fn lightShape_0( leaf_0 : vec4<u32>,  triangle_index_1 : u32,  shape_0 : u32,  p_13 : vec3<f32>) -> mat3x3<f32>
{
    var _S402 : bool = shape_0 == u32(3);
    if(_S402)
    {
        var _S403 : Light = (lights[(leaf_0.y)]);
        var _S404 : mat3x3<f32> = softDisk(_S403.position, _S403.variance, p_13);
        return _S404;
    }
    var _S405 : mat3x3<f32> = (worldTriangle((leaf_0.y), (triangle_index_1)));
    return _S405;
}

fn solidAngle( probability_0 : f32,  normal_3 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    var _S406 : f32 = dot(toward_0, toward_0);
    return 2.0f * probability_0 * _S406 * sqrt(_S406) / abs(dot(normal_3, toward_0));
}

fn lightPdf_0( origin_3 : vec3<f32>,  smooth_n_1 : vec3<f32>,  start_2 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S407 : bool = j_0 == u32(4294967295);
    if(_S407)
    {
        return 0.0f;
    }
    var _S408 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S409 : vec2<u32> = _S408.xy;
    var n_6 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S409;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S410 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
        if((_S410.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S411 : u32 = (access_light_tree(3u + 4u * (n_6)).w);
        var _S412 : u32 = n_6 + u32(1);
        var _S413 : LightBounds = (lightBounds((_S412)));
        var _S414 : LightBounds = (lightBounds((_S411)));
        var _S415 : u32 = trail_0.x;
        var _S416 : u32 = (_S415 & (u32(1)));
        var _S417 : f32 = childShare(_S413, _S414, origin_3, smooth_n_1, _S416);
        var probability_2 : f32 = probability_1 * _S417;
        var _S418 : bool = _S416 == u32(1);
        var _S419 : u32 = select(_S412, _S411, _S418);
        var _S420 : u32 = trail_0.y;
        var _S421 : vec2<u32> = vec2<u32>((((_S415 >> (u32(1)))) | (((_S420 << (u32(31)))))), (_S420 >> (u32(1))));
        n_6 = _S419;
        trail_0 = _S421;
        probability_1 = probability_2;
    }
    var _S422 : bool = (((_S408).z == (n_6)));
    var _S423 : bool = !_S422;
    var _S424 : bool;
    if(_S423)
    {
        _S424 = true;
    }
    else
    {
        var _S425 : LightBounds = (lightBounds((n_6)));
        var _S426 : f32 = importance(_S425, origin_3, smooth_n_1);
        _S424 = !(_S426 > 0.0f);
    }
    if(_S424)
    {
        _S424 = true;
    }
    else
    {
        var _S427 : bool = (dot(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S427)
        {
            _S424 = !((dot(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S424 = false;
        }
    }
    if(_S424)
    {
        return 0.0f;
    }
    var _S428 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
    var _S429 : bool = ((true));
    if(_S429)
    {
        _S424 = (_S428.x) == u32(2);
    }
    else
    {
        _S424 = false;
    }
    var _S430 : u32 = _S428.w;
    var _S431 : bool = ((true));
    var _S432 : u32 = select(u32(0), _S430, _S431);
    var _S433 : bool;
    if(_S424)
    {
        _S433 = _S432 == u32(0);
    }
    else
    {
        _S433 = false;
    }
    if(_S433)
    {
        var _S434 : Light = (lights[(_S428.y)]);
        var _S435 : f32 = sphereDensity(_S434.position, _S434.variance, start_2);
        return probability_1 * _S435;
    }
    var _S436 : bool = !_S424;
    var triangle_index_2 : u32;
    if(_S436)
    {
        var _S437 : u32 = ((instance_uint[(_S428.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S438 : u32 = _S437 + _S428.z;
        triangle_index_2 = _S438;
    }
    else
    {
        triangle_index_2 = u32(4294967295);
    }
    var _S439 : mat3x3<f32> = lightShape_0(_S428, triangle_index_2, _S432, start_2);
    var _S440 : vec3<f32> = cross(_S439[i32(1)] - _S439[i32(0)], _S439[i32(2)] - _S439[i32(0)]);
    var _S441 : bool = _S432 == u32(1);
    var _S442 : f32 = select(1.0f, 8.0f, _S441);
    var _S443 : bool = _S432 >= u32(2);
    var _S444 : f32 = select(_S442, 6.28318548202514648f, _S443);
    var _S445 : f32 = solidAngle(probability_1, _S440 * vec3<f32>(_S444), light_point_0 - start_2);
    return _S445;
}

fn powerHeuristic( a_4 : f32,  b_2 : f32) -> f32
{
    var _S446 : f32 = 1.0f / (1.0f + b_2 / a_4 * (b_2 / a_4));
    var _S447 : bool = b_2 > 0.0f;
    var _S448 : f32 = select(1.0f, _S446, _S447);
    return _S448;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_1 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S449 : u32 = (lightSlot((hit_1)));
    var _S450 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S449, light_point_1);
    var _S451 : f32 = powerHeuristic(vertex_0.pdf, _S450);
    return _S451;
}

fn pathColor( f_2 : vec3<f32>,  weight_0 : vec3<f32>,  wavelength_6 : f32) -> vec3<f32>
{
    var _S452 : bool = wavelength_6 > 0.0f;
    if(_S452)
    {
        var _S453 : f32 = upsample(f_2, wavelength_6);
        return weight_0 * vec3<f32>(_S453);
    }
    return f_2;
}

struct TreeSample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     density : f32,
     random_state : u32,
};

fn TreeSample_x24init_0( dir_4 : vec3<f32>,  radiance_1 : vec3<f32>,  density_0 : f32,  random_state_4 : u32) -> TreeSample
{
    var _S454 : TreeSample;
    _S454.dir = dir_4;
    _S454.radiance = radiance_1;
    _S454.density = density_0;
    _S454.random_state = random_state_4;
    return _S454;
}

struct ShadowContext
{
     extinction_behind : vec3<f32>,
     extinction_front : vec3<f32>,
     fillings : vec2<u32>,
     side : vec3<f32>,
     depth : u32,
     lobe : u32,
     surface : bool,
     length : f32,
     width : f32,
     own : Hit,
     fiber : bool,
};

fn ShadowContext_x24init_0( extinction_behind_0 : vec3<f32>,  extinction_front_0 : vec3<f32>,  fillings_0 : vec2<u32>,  side_0 : vec3<f32>,  depth_0 : u32,  lobe_1 : u32,  surface_1 : bool,  length_0 : f32,  width_1 : f32,  own_1 : Hit,  fiber_0 : bool) -> ShadowContext
{
    var _S455 : ShadowContext;
    _S455.extinction_behind = extinction_behind_0;
    _S455.extinction_front = extinction_front_0;
    _S455.fillings = fillings_0;
    _S455.side = side_0;
    _S455.depth = depth_0;
    _S455.lobe = lobe_1;
    _S455.surface = surface_1;
    _S455.length = length_0;
    _S455.width = width_1;
    _S455.own = own_1;
    _S455.fiber = fiber_0;
    return _S455;
}

fn shadowContext_0( surface_2 : Surface,  turned_0 : bool,  extinction_0 : vec3<f32>,  filling_0 : u32,  dir_5 : vec3<f32>,  depth_1 : u32,  lobe_2 : u32,  length_1 : f32,  width_2 : f32,  own_2 : Hit,  fiber_1 : bool,  outside_0 : Medium) -> ShadowContext
{
    var _S456 : ShadowContext = ShadowContext_x24init_0(extinction_0, extinction_0, vec2<u32>(filling_0), surface_2.geometry_n, depth_1, lobe_2, true, length_1, width_2, own_2, fiber_1);
    return _S456;
}

fn draw( address_2 : u32,  variable_2 : u32) -> Random
{
    var _S457 : u32 = noiseTexel_0(address_2, variable_2);
    var _S458 : bool = ((variable_2 & (u32(2147483648)))) != u32(0);
    var _S459 : bool = _S457 == u32(4294967295);
    if(_S459)
    {
        var _S460 : u32 = stream(address_2, (variable_2 & (u32(2147483647))));
        var _S461 : Random = pcg(_S460);
        if(_S458)
        {
            var _S462 : Random = pcg(_S461.state);
            return Random_x24init_0(address_2, _S462.value);
        }
        return Random_x24init_0(address_2, _S461.value);
    }
    var _S463 : u32 = select(u32(0), u32(16), _S458);
    var _S464 : f32 = noiseValue_0((_S457 >> (_S463)));
    return Random_x24init_0(address_2, _S464);
}

fn pickChild( first_2 : LightBounds,  second_1 : LightBounds,  p_14 : vec3<f32>,  normal_4 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S465 : f32 = importance(first_2, p_14, normal_4);
    var _S466 : f32 = importance(second_1, p_14, normal_4);
    var _S467 : vec2<f32> = vec2<f32>(_S465, _S466);
    var _S468 : bool = _S465 == 0.0f;
    var _S469 : bool;
    if(_S468)
    {
        _S469 = _S466 == 0.0f;
    }
    else
    {
        _S469 = false;
    }
    if(_S469)
    {
        return u32(2);
    }
    var _S470 : f32 = _S465 + _S466;
    var _S471 : bool = _S466 > 0.0f;
    if(_S471)
    {
        _S469 = ((*pick_0) * _S470) >= _S465;
    }
    else
    {
        _S469 = false;
    }
    var _S472 : u32 = select(u32(0), u32(1), _S469);
    var _S473 : f32 = min(((*pick_0) * _S470 - f32(_S472) * _S465) / _S467[_S472], 0.99999994039535522f);
    (*pick_0) = _S473;
    var _S474 : f32 = (*probability_3) * (_S467[_S472] / _S470);
    (*probability_3) = _S474;
    return _S472;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_15 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S475 : vec3<f32> = center_1 - p_15;
    var _S476 : f32 = radius_1 * radius_1 / dot(_S475, _S475);
    var _S477 : f32 = u1_0 * _S476 / (1.0f + sqrt(max(1.0f - _S476, 0.0f)));
    var _S478 : f32 = 2.0f * u1_0;
    var _S479 : bool = _S476 >= 1.0f;
    var _S480 : f32 = select(_S477, _S478, _S479);
    var _S481 : f32 = sqrt(max(_S480 * (2.0f - _S480), 0.0f));
    var _S482 : f32 = 6.28318548202514648f * u2_0;
    var _S483 : vec3<f32> = vec3<f32>(_S481 * cos(_S482), 1.0f - _S480, _S481 * sin(_S482));
    var _S484 : vec3<f32> = (normalize((_S475)));
    var _S485 : vec3<f32> = tangentToWorld(_S483, _S484);
    return _S485;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S486 : vec3<f32> = center_2 - ray_0.origin;
    var _S487 : f32 = dot(_S486, ray_0.unit_direction);
    var _S488 : vec3<f32> = _S486 - vec3<f32>(_S487) * ray_0.unit_direction;
    var _S489 : f32 = dot(_S488, _S488);
    var _S490 : f32 = radius_3 * radius_3;
    var _S491 : bool = _S489 > _S490;
    if(_S491)
    {
        return 4.294967296e+09f;
    }
    var _S492 : f32 = sqrt(_S490 - _S489);
    var _S493 : f32 = _S487 - _S492;
    var _S494 : f32 = _S487 + _S492;
    var _S495 : bool = _S493 > 0.0000152587890625f;
    var _S496 : bool;
    if(_S495)
    {
        _S496 = _S493 < max_len_0;
    }
    else
    {
        _S496 = false;
    }
    if(_S496)
    {
        return _S493;
    }
    var _S497 : bool = _S494 > 0.0000152587890625f;
    if(_S497)
    {
        _S496 = _S494 < max_len_0;
    }
    else
    {
        _S496 = false;
    }
    if(_S496)
    {
        return _S494;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_4 : vec3<f32>,  smooth_n_2 : vec3<f32>,  geometry_offset_0 : f32,  light_dir_0 : vec3<f32>,  context_0 : ShadowContext,  random_state_5 : u32,  light_0 : Hit) -> vec3<f32>
{
    var _S498 : vec3<f32> = (normalize((light_dir_0)));
    var _S499 : bool = (dot(smooth_n_2, _S498)) < 0.0f;
    if(_S499)
    {
        return vec3<f32>(0.0f);
    }
    var _S500 : vec3<f32> = vec3<f32>(geometry_offset_0) * smooth_n_2;
    var _S501 : vec3<f32> = origin_4 + _S500;
    var _S502 : Ray = Ray_x24init_0(_S501, _S498);
    var _S503 : bool = (dot(context_0.side, light_dir_0 + _S500)) > 0.0f;
    var left_0 : Hit;
    if(context_0.fiber)
    {
        left_0 = context_0.own;
    }
    else
    {
        var _S504 : Hit = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        left_0 = _S504;
    }
    var _S505 : f32 = shadowLength(light_dir_0);
    var _S506 : vec3<f32> = select(context_0.extinction_behind, context_0.extinction_front, _S503);
    var _S507 : u32 = context_0.fillings.x;
    var _S508 : u32 = context_0.fillings.y;
    var _S509 : u32 = select(_S507, _S508, _S503);
    var _S510 : bool;
    if(context_0.surface)
    {
        _S510 = !context_0.fiber;
    }
    else
    {
        _S510 = false;
    }
    var _S511 : vec3<f32> = (shadowTransmittance((_S502), (_S505)));
    return _S511;
}

fn sampleLightTree_0( origin_5 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_n_0 : vec3<f32>,  geometry_offset_1 : f32,  sided_0 : bool,  init_random_state_0 : u32,  context_1 : ShadowContext) -> TreeSample
{
    var _S512 : Random = draw(init_random_state_0, u32(4));
    var _S513 : vec3<f32> = vec3<f32>(0.0f);
    var _S514 : TreeSample = TreeSample_x24init_0(_S513, _S513, 0.0f, init_random_state_0);
    var sample_0 : TreeSample = _S514;
    var _S515 : vec3<f32> = select(smooth_n_3, _S513, sided_0);
    var _S516 : vec3<f32> = vec3<f32>(geometry_offset_1);
    var _S517 : vec3<f32> = origin_5 + _S516 * smooth_n_3;
    var pick_1 : f32 = _S512.value;
    var probability_4 : f32 = 1.0f;
    var n_7 : u32 = u32(0);
    loop
    {
        var _S518 : vec4<u32> = (access_light_tree(4u + 4u * (n_7)));
        if((_S518.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S519 : u32 = (access_light_tree(3u + 4u * (n_7)).w);
        var _S520 : u32 = n_7 + u32(1);
        var _S521 : LightBounds = (lightBounds((_S520)));
        var _S522 : LightBounds = (lightBounds((_S519)));
        var _S523 : u32 = pickChild(_S521, _S522, origin_5, _S515, &(pick_1), &(probability_4));
        var _S524 : bool = _S523 > u32(1);
        if(_S524)
        {
            return sample_0;
        }
        var _S525 : bool = _S523 == u32(1);
        var _S526 : u32 = select(_S520, _S519, _S525);
        n_7 = _S526;
    }
    var _S527 : bool = n_7 == u32(0);
    var _S528 : bool;
    if(_S527)
    {
        var _S529 : LightBounds = (lightBounds((u32(0))));
        var _S530 : f32 = importance(_S529, origin_5, _S515);
        _S528 = !(_S530 > 0.0f);
    }
    else
    {
        _S528 = false;
    }
    if(_S528)
    {
        return sample_0;
    }
    var _S531 : vec4<u32> = (access_light_tree(4u + 4u * (n_7)));
    var _S532 : bool = ((true));
    if(_S532)
    {
        _S528 = (_S531.x) == u32(2);
    }
    else
    {
        _S528 = false;
    }
    var _S533 : u32 = _S531.w;
    var _S534 : bool = ((true));
    var _S535 : u32 = select(u32(0), _S533, _S534);
    var _S536 : vec2<f32> = vec2<f32>(0.0f);
    var _S537 : Hit = Hit_x24init_0(_S536, u32(4294967295), u32(0), u32(0), 0.0f);
    var _S538 : bool;
    if(_S528)
    {
        _S538 = _S535 == u32(0);
    }
    else
    {
        _S538 = false;
    }
    var start_3 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    var emitter_point_0 : vec3<f32>;
    var emitter_0 : Hit;
    if(_S538)
    {
        var _S539 : u32 = _S531.y;
        var _S540 : Light = (lights[(_S539)]);
        if(sided_0)
        {
            var _S541 : f32 = (sign((dot(geometry_n_0, _S540.position - origin_5))));
            var lift_n_1 : vec3<f32> = smooth_n_3 * vec3<f32>(_S541);
            var _S542 : vec3<f32> = origin_5 + _S516 * lift_n_1;
            start_3 = _S542;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_3 = _S517;
            lift_n_0 = smooth_n_3;
        }
        var _S543 : bool = (_S540.variance) == 0.0f;
        if(_S543)
        {
            var _S544 : vec3<f32> = _S540.position - start_3;
            var _S545 : vec3<f32> = (normalize((_S544)));
            sample_0.dir = _S545;
            var _S546 : vec3<f32> = _S540.color * vec3<f32>(_S540.intensity) / vec3<f32>((dot(_S544, _S544) * probability_4));
            sample_0.radiance = _S546;
            shadow_1 = _S544;
            emitter_0 = _S537;
            emitter_point_0 = _S513;
        }
        else
        {
            var _S547 : vec2<f32> = drawPair(init_random_state_0, u32(5));
            var _S548 : vec3<f32> = sampleSphere(_S540.position, _S540.variance, start_3, _S547.x, _S547.y);
            sample_0.dir = _S548;
            var _S549 : f32 = sphereDensity(_S540.position, _S540.variance, start_3);
            var _S550 : f32 = probability_4 * _S549;
            sample_0.density = _S550;
            var _S551 : vec3<f32> = pointLightRadiance(_S540.color, _S540.intensity, _S540.variance);
            var _S552 : vec3<f32> = _S551 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S552;
            var _S553 : f32 = raySphere_0(_S540.position, _S540.variance, Ray_x24init_0(start_3, sample_0.dir), 4.294967296e+09f);
            var shadow_2 : vec3<f32> = sample_0.dir * vec3<f32>(_S553);
            var _S554 : Hit = Hit_x24init_0(_S536, _S539, u32(0), u32(1), 0.0f);
            var _S555 : vec3<f32> = start_3 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S554;
            emitter_point_0 = _S555;
        }
    }
    else
    {
        var _S556 : bool = !_S528;
        var triangle_index_3 : u32;
        if(_S556)
        {
            var _S557 : u32 = ((instance_uint[(_S531.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
            var _S558 : u32 = _S557 + _S531.z;
            triangle_index_3 = _S558;
        }
        else
        {
            triangle_index_3 = u32(4294967295);
        }
        var _S559 : bool = _S535 == u32(3);
        if(_S559)
        {
            _S538 = sided_0;
        }
        else
        {
            _S538 = false;
        }
        if(_S538)
        {
            var _S560 : Light = (lights[(_S531.y)]);
            var _S561 : f32 = (sign((dot(geometry_n_0, _S560.position - origin_5))));
            var lift_n_2 : vec3<f32> = smooth_n_3 * vec3<f32>(_S561);
            var _S562 : vec3<f32> = origin_5 + _S516 * lift_n_2;
            start_3 = _S562;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_3 = _S517;
            lift_n_0 = smooth_n_3;
        }
        var _S563 : mat3x3<f32> = lightShape_0(_S531, triangle_index_3, _S535, start_3);
        var _S564 : vec2<f32> = drawPair(init_random_state_0, u32(5));
        var _S565 : f32 = sqrt(_S564.x);
        var _S566 : f32 = _S564.y;
        var _S567 : vec2<f32> = vec2<f32>(_S565 * (1.0f - _S566), _S565 * _S566);
        var _S568 : bool = _S535 == u32(1);
        var uv_1 : vec2<f32>;
        if(_S568)
        {
            var _S569 : vec2<f32> = vec2<f32>(2.0f) * _S564 - vec2<f32>(1.0f);
            uv_1 = _S569;
        }
        else
        {
            var _S570 : bool = _S535 >= u32(2);
            if(_S570)
            {
                var _S571 : f32 = 6.28318548202514648f * _S566;
                var _S572 : vec2<f32> = vec2<f32>(_S565) * vec2<f32>(cos(_S571), sin(_S571));
                uv_1 = _S572;
            }
            else
            {
                uv_1 = _S567;
            }
        }
        var _S573 : f32 = 1.0f - uv_1.x - uv_1.y;
        var _S574 : f32 = 1.0f - _S565;
        var _S575 : bool = _S535 == u32(0);
        var _S576 : f32 = select(_S573, _S574, _S575);
        var _S577 : vec3<f32> = (((_S563) * (vec3<f32>(_S576, uv_1))));
        var _S578 : vec3<f32> = cross(_S563[i32(1)] - _S563[i32(0)], _S563[i32(2)] - _S563[i32(0)]);
        if(_S528)
        {
            _S538 = !((dot(_S578, _S577 - origin_5)) > 0.0f);
        }
        else
        {
            _S538 = false;
        }
        if(_S538)
        {
            return sample_0;
        }
        if(sided_0)
        {
            var _S579 : f32 = (sign((dot(geometry_n_0, _S577 - origin_5))));
            var _S580 : vec3<f32> = smooth_n_3 * vec3<f32>(_S579);
            var _S581 : vec3<f32> = select(_S580, lift_n_0, _S559);
            var _S582 : vec3<f32> = origin_5 + _S516 * _S581;
            start_3 = _S582;
            lift_n_0 = _S581;
        }
        else
        {
            var _S583 : bool = !((dot(smooth_n_3, _S577 - origin_5)) > 0.0f);
            if(_S583)
            {
                return sample_0;
            }
        }
        var _S584 : Hit = Hit_x24init_0(uv_1, _S531.y, triangle_index_3, select(u32(0), u32(1), _S528), 0.0f);
        var _S585 : vec3<f32> = _S577 - start_3;
        var _S586 : vec3<f32> = (normalize((_S585)));
        sample_0.dir = _S586;
        var _S587 : f32 = probability_4;
        var _S588 : f32 = select(1.0f, 8.0f, _S568);
        var _S589 : bool = _S535 >= u32(2);
        var _S590 : f32 = select(_S588, 6.28318548202514648f, _S589);
        var _S591 : f32 = solidAngle(_S587, _S578 * vec3<f32>(_S590), _S585);
        sample_0.density = _S591;
        shadow_1 = _S585;
        emitter_0 = _S584;
        emitter_point_0 = _S577;
    }
    var _S592 : vec3<f32> = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_1, shadow_1, context_1, init_random_state_0, emitter_0);
    var _S593 : bool = (emitter_0.instance_index) != u32(4294967295);
    if(_S593)
    {
        var _S594 : bool = ((false));
        var _S595 : bool = !_S594;
        if(_S595)
        {
            _S528 = true;
        }
        else
        {
            _S528 = !(all((_S592 == _S513)));
        }
    }
    else
    {
        _S528 = false;
    }
    if(_S528)
    {
        var _S596 : Surface = (surfaceAt((emitter_0), (emitter_point_0), (init_random_state_0)));
        sample_0.random_state = _S596.random_state;
        var _S597 : vec3<f32> = emitted_0(_S596.material.emissive, sample_0.dir, _S596.smooth_n);
        var _S598 : vec3<f32> = select(_S597, _S513, _S596.skip);
        var _S599 : vec3<f32> = _S598 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S599;
    }
    var _S600 : vec3<f32> = sample_0.radiance * _S592;
    var _S601 : bool = (all((_S592 == _S513)));
    var _S602 : vec3<f32> = select(_S600, _S513, _S601);
    sample_0.radiance = _S602;
    return sample_0;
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

fn hairLight_0( surface_3 : Surface,  in_dir_1 : vec3<f32>,  light_1 : TreeSample,  competing_0 : bool) -> vec3<f32>
{
    var _S603 : vec3<f32> = vec3<f32>(0.0f);
    var _S604 : SampleBSDF = (SampleBSDF());
    var _S605 : vec3<f32> = _S604.throughput * vec3<f32>(_S604.pdf);
    var _S606 : f32 = light_1.density;
    var _S607 : f32 = 1.0f + _S604.pdf * _S604.pdf / (_S606 * _S606);
    var _S608 : bool;
    if(competing_0)
    {
        _S608 = (light_1.density) > 0.0f;
    }
    else
    {
        _S608 = false;
    }
    var _S609 : f32 = select(1.0f, _S607, _S608);
    return _S605 / vec3<f32>(_S609) * light_1.radiance;
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_0 : f32) -> SheenProfile
{
    var _S610 : SheenProfile;
    _S610.on = on_0;
    _S610.albedo = albedo_0;
    return _S610;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_3 : vec3<f32>,  n_i_2 : vec3<f32>,  material_10 : Material) -> SheenProfile
{
    var _S611 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S612 : bool = ((SHEEN));
    var _S613 : bool;
    if(_S612)
    {
        var _S614 : f32 = rgb_to_greyscale(material_10.sheen);
        _S613 = _S614 > 0.0f;
    }
    else
    {
        _S613 = false;
    }
    var profile_0 : SheenProfile;
    if(_S613)
    {
        var _S615 : f32 = clamp(sqrt(max(dot(n_i_2, v_3), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S616 : u32 = min(u32(_S615), u32(22));
        var _S617 : f32 = sqrt(0.05000000074505806f);
        var _S618 : f32 = sqrt(0.00999999977648258f);
        var _S619 : bool = (material_10.velvet) > 0.0f;
        var _S620 : f32 = select(_S617, _S618, _S619);
        var _S621 : f32 = (clamp(sqrt(max(material_10.sheen_roughness, 0.0f)), _S620, 1.0f) - _S620) / (1.0f - _S620) * 23.0f;
        var _S622 : u32 = min(u32(_S621), u32(22));
        var _S623 : u32 = _S616 * u32(24) + _S622;
        var _S624 : f32 = _S615 - f32(_S616);
        var _S625 : f32 = _S621 - f32(_S622);
        if(_S619)
        {
            var _S626 : u32 = _S623 + u32(24);
            var _S627 : f32 = VELVET_ALBEDO_0[_S623] + (VELVET_ALBEDO_0[_S626] - VELVET_ALBEDO_0[_S623]) * _S624;
            var _S628 : u32 = _S623 + u32(1);
            var _S629 : f32 = VELVET_ALBEDO_0[_S628] + (VELVET_ALBEDO_0[_S626 + u32(1)] - VELVET_ALBEDO_0[_S628]) * _S624;
            var _S630 : SheenProfile = SheenProfile_x24init_0(true, _S627 + (_S629 - _S627) * _S625);
            profile_0 = _S630;
        }
        else
        {
            var _S631 : u32 = _S623 + u32(24);
            var _S632 : f32 = SHEEN_ALBEDO_0[_S623] + (SHEEN_ALBEDO_0[_S631] - SHEEN_ALBEDO_0[_S623]) * _S624;
            var _S633 : u32 = _S623 + u32(1);
            var _S634 : f32 = SHEEN_ALBEDO_0[_S633] + (SHEEN_ALBEDO_0[_S631 + u32(1)] - SHEEN_ALBEDO_0[_S633]) * _S624;
            var _S635 : SheenProfile = SheenProfile_x24init_0(true, exp(_S632 + (_S634 - _S632) * _S625));
            profile_0 = _S635;
        }
    }
    else
    {
        profile_0 = _S611;
    }
    return profile_0;
}

fn coatSeries( coat_frame_1 : CoatFrame,  material_11 : Material) -> vec3<f32>
{
    var _S636 : vec3<f32> = vec3<f32>(0.0f);
    var _S637 : bool = (coat_frame_1.ior) > 0.0f;
    var series_0 : vec3<f32>;
    if(_S637)
    {
        var _S638 : f32 = coat_frame_1.ior * coat_frame_1.ior;
        var _S639 : f32 = _S638 * _S638;
        var _S640 : f32 = coat_frame_1.ior - 1.0f;
        var _S641 : f32 = coat_frame_1.ior + 1.0f;
        var _S642 : f32 = _S638 - 1.0f;
        var _S643 : f32 = _S638 + 1.0f;
        var _S644 : f32 = _S639 - 1.0f;
        var _S645 : f32 = _S643 * _S644;
        var _S646 : f32 = 0.5f + _S640 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S641 * _S641) + _S638 * _S642 * _S642 / (_S643 * _S643 * _S643) * log(_S640 / _S641) - 2.0f * _S638 * coat_frame_1.ior * (_S638 + 2.0f * coat_frame_1.ior - 1.0f) / _S645 + 8.0f * _S639 * (_S639 + 1.0f) / (_S645 * _S644) * log(coat_frame_1.ior);
        var _S647 : f32 = 1.0f - (1.0f - _S646) / _S638;
        var _S648 : vec3<f32> = vec3<f32>(1.0f);
        var _S649 : vec3<f32> = _S648 - material_11.albedo;
        var _S650 : vec3<f32> = clamp(material_11.albedo + _S649 / vec3<f32>(21.0f) - (_S648 - material_11.specular_tint) * (material_11.albedo + _S649 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S636, vec3<f32>(1.0f));
        var _S651 : vec3<f32> = (mix((material_11.albedo), (_S650), (material_11.metallic)));
        var _S652 : vec3<f32> = material_11.coat_tint;
        var _S653 : vec3<f32> = _S652 * _S652 * vec3<f32>((1.0f - _S647)) / (_S648 - _S651 * vec3<f32>(_S647));
        series_0 = _S653;
    }
    else
    {
        series_0 = _S636;
    }
    return series_0;
}

fn reflectedHalf( in_dir_2 : vec3<f32>,  out_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S654 : vec3<f32> = ((-(in_dir_2)));
    var _S655 : vec3<f32> = (normalize((_S654 + out_dir_0)));
    return _S655;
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
     translucent_share : f32,
};

fn anisotropicG1( w_2 : vec3<f32>,  alphas_2 : vec2<f32>) -> f32
{
    var _S656 : f32 = max(w_2.z, 0.0f);
    return 2.0f * _S656 / (_S656 + length(vec3<f32>(alphas_2.x * w_2.x, alphas_2.y * w_2.y, _S656)));
}

fn smithG1( alpha_3 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S657 : bool = !(alpha_3 > 0.0f);
    if(_S657)
    {
        return 1.0f;
    }
    var _S658 : f32 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S658 + (1.0f - _S658) * n_dot_x_0 * n_dot_x_0));
}

fn maskingG1( l_0 : vec3<f32>,  n_i_3 : vec3<f32>,  side_1 : f32,  alpha_4 : f32,  frame_2 : AnisotropicFrame) -> f32
{
    var _S659 : bool = (frame_2.alphas.x) > 0.0f;
    if(_S659)
    {
        var _S660 : vec3<f32> = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * vec3<f32>(side_1));
        var _S661 : f32 = anisotropicG1(_S660, frame_2.alphas);
        return _S661;
    }
    var _S662 : f32 = smithG1(alpha_4, max(side_1 * dot(n_i_3, l_0), 0.0f));
    return _S662;
}

struct HalfTerms_0
{
     v_dot_h_0 : f32,
     refracted_0 : vec3<f32>,
     F_dielectric_0 : vec3<f32>,
     G1_l_0 : f32,
};

fn HalfTerms_x24init_0( v_dot_h_1 : f32,  refracted_1 : vec3<f32>,  F_dielectric_1 : vec3<f32>,  G1_l_1 : f32) -> HalfTerms_0
{
    var _S663 : HalfTerms_0;
    _S663.v_dot_h_0 = v_dot_h_1;
    _S663.refracted_0 = refracted_1;
    _S663.F_dielectric_0 = F_dielectric_1;
    _S663.G1_l_0 = G1_l_1;
    return _S663;
}

struct CoatLayer_0
{
     coat_0 : vec3<f32>,
     up_0 : vec3<f32>,
     through_0 : vec3<f32>,
};

fn CoatLayer_x24init_0( coat_1 : vec3<f32>,  up_1 : vec3<f32>,  through_1 : vec3<f32>) -> CoatLayer_0
{
    var _S664 : CoatLayer_0;
    _S664.coat_0 = coat_1;
    _S664.up_0 = up_1;
    _S664.through_0 = through_1;
    return _S664;
}

fn coatFresnel( in_dir_3 : vec3<f32>,  v_4 : vec3<f32>,  coat_h_1 : vec3<f32>,  coat_frame_2 : CoatFrame,  eta_i_2 : f32,  behind_0 : bool) -> f32
{
    var _S665 : f32 = dot(coat_frame_2.normal, reflect(in_dir_3, coat_h_1));
    var _S666 : f32 = abs(dot(v_4, coat_h_1));
    var _S667 : f32 = eta_i_2 / coat_frame_2.ior * sqrt(max(1.0f - _S666 * _S666, 0.0f));
    var _S668 : f32 = sqrt(max(1.0f - _S667 * _S667, 0.0f));
    var _S669 : f32 = select(_S666, _S668, behind_0);
    var _S670 : f32 = select(1.0f, coat_frame_2.ior, behind_0);
    var _S671 : f32 = select(coat_frame_2.ior, 1.0f, behind_0);
    var _S672 : f32 = fresnel(_S669, _S670, _S671);
    var _S673 : f32 = smithG1(coat_frame_2.alpha, _S665);
    var _S674 : f32 = _S672 * _S673;
    var _S675 : bool = _S665 > 0.0f;
    var _S676 : f32 = select(0.0f, _S674, _S675);
    return _S676;
}

fn Weights_x24init_0( v_dot_h_2 : f32,  refracted_2 : vec3<f32>,  F_0 : vec3<f32>,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  p_sheen_velvet_0 : f32,  p_toon_0 : f32,  sheen_0 : vec3<f32>,  toon_0 : vec3<f32>,  coat_2 : vec3<f32>,  p_coat_0 : f32,  translucent_share_0 : f32) -> Weights
{
    var _S677 : Weights;
    _S677.v_dot_h = v_dot_h_2;
    _S677.refracted = refracted_2;
    _S677.F = F_0;
    _S677.reflect_weight = reflect_weight_0;
    _S677.diffuse_weight = diffuse_weight_0;
    _S677.refract_weight = refract_weight_0;
    _S677.p_diffuse = p_diffuse_0;
    _S677.p_reflect = p_reflect_0;
    _S677.p_refract = p_refract_0;
    _S677.p_sheen_velvet = p_sheen_velvet_0;
    _S677.p_toon = p_toon_0;
    _S677.sheen = sheen_0;
    _S677.toon = toon_0;
    _S677.coat = coat_2;
    _S677.p_coat = p_coat_0;
    _S677.translucent_share = translucent_share_0;
    return _S677;
}

fn translucentShare( material_12 : Material) -> f32
{
    var _S678 : f32 = rgb_to_greyscale(material_12.translucent);
    var _S679 : f32 = rgb_to_greyscale(material_12.albedo);
    var _S680 : f32 = _S678 / (_S679 + _S678);
    var _S681 : bool = ((TRANSLUCENT));
    var _S682 : bool;
    if(_S681)
    {
        _S682 = _S678 > 0.0f;
    }
    else
    {
        _S682 = false;
    }
    var _S683 : f32 = select(0.0f, _S680, _S682);
    return _S683;
}

fn lobeWeights( in_dir_4 : vec3<f32>,  v_5 : vec3<f32>,  n_i_4 : vec3<f32>,  h_1 : vec3<f32>,  coat_h_2 : vec3<f32>,  ggx_n_0 : vec3<f32>,  coat_n_0 : vec3<f32>,  frame_3 : AnisotropicFrame,  sheen_profile_0 : SheenProfile,  coat_frame_3 : CoatFrame,  coat_series_0 : vec3<f32>,  material_13 : Material,  eta_i_3 : f32,  eta_o_2 : f32) -> Weights
{
    var _S684 : f32 = min(sqrt(material_13.specular_level) * abs(eta_i_3 - eta_o_2) / (eta_i_3 + eta_o_2), 0.9999847412109375f);
    var _S685 : f32 = _S684 * _S684;
    var _S686 : f32 = (1.0f + _S684) / (1.0f - _S684);
    var _S687 : vec3<f32> = vec3<f32>(1.0f);
    var _S688 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_1 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S689 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S690 : vec3<f32> = vec3<f32>(1.0f) - material_13.sheen * vec3<f32>(_S689);
        var _S691 : f32 = rgb_to_greyscale(material_13.sheen);
        var _S692 : f32 = _S691 * _S689;
        var _S693 : vec3<f32> = material_13.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S690;
        sheen_component_0 = _S692;
        sheen_1 = _S693;
    }
    else
    {
        scale_0 = _S687;
        sheen_component_0 = 0.0f;
        sheen_1 = _S688;
    }
    var _S694 : bool = (material_13.metallic) > 0.0f;
    var rebounce_0 : vec3<f32>;
    if(_S694)
    {
        var _S695 : f32 = frame_3.alphas.x;
        var _S696 : f32 = sqrt(min(_S695, frame_3.alphas.y));
        var _S697 : bool = _S695 > 0.0f;
        var _S698 : f32 = select(material_13.roughness, _S696, _S697);
        var _S699 : f32 = _S698 * _S698;
        var _S700 : f32 = pow(_S699, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S699) / (1.0f + 1.28094995021820068f * _S699);
        var _S701 : bool = _S699 > 0.0f;
        var _S702 : f32 = select(0.0f, _S700, _S701);
        var _S703 : f32 = clamp(dot(n_i_4, v_5), 0.0f, 1.0f);
        var _S704 : f32 = _S699 * _S698;
        var _S705 : f32 = min(1.00064504146575928f - _S698 * (0.00375499995425344f + _S703 * (-0.04133399948477745f + _S703 * (-0.90938502550125122f + _S703 * 0.35275399684906006f))) - _S699 * (0.27602800726890564f + _S703 * (1.27023398876190186f + _S703 * 0.04740000143647194f)) - _S704 * (0.31452900171279907f - _S703 * 0.34830701351165771f) + _S704 * _S698 * 0.27229699492454529f, 1.0f);
        var _S706 : vec3<f32> = vec3<f32>(1.0f);
        var _S707 : vec3<f32> = _S706 - material_13.albedo;
        var _S708 : vec3<f32> = clamp(material_13.albedo + _S707 / vec3<f32>(21.0f) - (_S706 - material_13.specular_tint) * (material_13.albedo + _S707 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S688, _S687);
        var _S709 : vec3<f32> = min(_S706 / (_S706 - _S708 * vec3<f32>(_S702)), vec3<f32>((1.0f / max(_S705, 0.0000152587890625f))));
        rebounce_0 = _S709;
    }
    else
    {
        rebounce_0 = _S687;
    }
    var _S710 : f32 = dot(h_1, v_5);
    var _S711 : f32 = abs(_S710);
    var _S712 : bool = eta_i_3 > eta_o_2;
    var _S713 : f32 = select(1.0f, _S686, _S712);
    var _S714 : f32 = select(_S686, 1.0f, _S712);
    var _S715 : f32 = fresnel(_S711, _S713, _S714);
    var _S716 : f32 = eta_i_3 * eta_i_3;
    var _S717 : f32 = eta_o_2 * eta_o_2;
    var _S718 : bool = (_S716 * (1.0f - _S710 * _S710)) >= _S717;
    var _S719 : vec3<f32> = material_13.specular_tint * vec3<f32>(_S685);
    var _S720 : vec3<f32> = vec3<f32>(1.0f);
    var _S721 : vec3<f32> = _S720 - _S719;
    var _S722 : vec3<f32> = vec3<f32>((1.0f - _S685));
    var _S723 : vec3<f32> = _S719 + _S721 * vec3<f32>((_S715 - _S685)) / _S722;
    var _S724 : vec3<f32> = select(_S723, _S687, _S718);
    var _S725 : bool = (material_13.transmission) > 0.0f;
    var _S726 : bool;
    if(_S725)
    {
        _S726 = !_S718;
    }
    else
    {
        _S726 = false;
    }
    var refracted_3 : vec3<f32>;
    if(_S726)
    {
        var _S727 : f32 = eta_i_3 / eta_o_2;
        var _S728 : vec3<f32> = (normalize((refract(in_dir_4, h_1, _S727))));
        refracted_3 = _S728;
    }
    else
    {
        refracted_3 = _S688;
    }
    var _S729 : f32 = 1.0f - material_13.metallic;
    var _S730 : f32 = (1.0f - material_13.transmission) * _S729;
    var _S731 : bool = _S730 > 0.0f;
    var G1_l_2 : f32;
    if(_S731)
    {
        var _S732 : f32 = material_13.roughness;
        var _S733 : f32 = maskingG1(reflect(in_dir_4, h_1), n_i_4, 1.0f, _S732 * _S732, frame_3);
        G1_l_2 = _S733;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    var _S734 : HalfTerms_0 = HalfTerms_x24init_0(_S710, refracted_3, _S724, G1_l_2);
    var _S735 : CoatLayer_0 = CoatLayer_x24init_0(_S688, _S687, _S687);
    var _S736 : bool = (dot(coat_h_2, coat_h_2)) > 0.0f;
    var layer_0 : CoatLayer_0;
    if(_S736)
    {
        var _S737 : f32 = coatFresnel(in_dir_4, v_5, coat_h_2, coat_frame_3, eta_i_3, _S712);
        var _S738 : f32 = material_13.coat * _S737;
        var _S739 : vec3<f32> = material_13.coat_tint;
        var _S740 : vec3<f32> = _S739 * _S739;
        var _S741 : vec3<f32> = select(_S687, _S740, _S712);
        var _S742 : vec3<f32> = vec3<f32>(_S738) * _S741;
        var _S743 : f32 = 1.0f - _S737;
        var _S744 : bool = !_S712;
        var _S745 : vec3<f32> = select(_S687, coat_series_0, _S744);
        var _S746 : vec3<f32> = vec3<f32>(_S743);
        var _S747 : vec3<f32> = (mix((_S687), (_S746 * _S745), (material_13.coat)));
        var _S748 : vec3<f32> = (mix((_S687), (_S746 * material_13.coat_tint), (material_13.coat)));
        var _S749 : CoatLayer_0 = CoatLayer_x24init_0(_S742, _S747, _S748);
        layer_0 = _S749;
    }
    else
    {
        layer_0 = _S735;
    }
    var _S750 : vec3<f32> = scale_0 * layer_0.coat_0;
    var _S751 : f32 = rgb_to_greyscale(_S750);
    var F_metal_0 : vec3<f32>;
    if(_S694)
    {
        var _S752 : f32 = min(abs(_S734.v_dot_h_0), 1.0f);
        var _S753 : f32 = 1.0f - _S752;
        var _S754 : f32 = _S753 * _S753;
        var _S755 : vec3<f32> = _S720 - material_13.albedo;
        var _S756 : vec3<f32> = material_13.albedo + _S755 * vec3<f32>(0.46266436576843262f);
        var _S757 : vec3<f32> = vec3<f32>(_S754);
        var _S758 : vec3<f32> = clamp(material_13.albedo + _S755 * _S757 * _S757 * vec3<f32>(_S753) - (_S720 - material_13.specular_tint) * _S756 * vec3<f32>(_S752) * _S757 * _S757 * _S757 * vec3<f32>(17.65138435363769531f), _S688, _S687);
        F_metal_0 = _S758;
    }
    else
    {
        F_metal_0 = _S688;
    }
    var _S759 : vec3<f32> = (mix((_S734.F_dielectric_0), (F_metal_0 * rebounce_0), (material_13.metallic)));
    var _S760 : CoatLayer_0 = layer_0;
    var F_1 : vec3<f32> = _S759 * scale_0 * layer_0.up_0;
    var _S761 : f32 = rgb_to_greyscale(F_1);
    var _S762 : vec3<f32> = vec3<f32>(_S730);
    var _S763 : vec3<f32> = _S762 * (_S720 - _S734.F_dielectric_0 * vec3<f32>(_S734.G1_l_0)) * scale_0;
    var _S764 : vec3<f32> = _S763 * _S760.up_0;
    var _S765 : vec3<f32> = vec3<f32>((material_13.transmission * _S729));
    var _S766 : vec3<f32> = _S765 * (_S720 - _S734.F_dielectric_0) * scale_0;
    var _S767 : CoatLayer_0 = layer_0;
    var _S768 : vec3<f32> = _S766 * layer_0.through_0;
    var _S769 : f32 = max(_S761, 0.0f);
    var _S770 : f32 = rgb_to_greyscale(_S764);
    var _S771 : f32 = max(_S770, 0.0f);
    var _S772 : f32 = rgb_to_greyscale(_S768);
    var _S773 : f32 = length(_S734.refracted_0);
    var _S774 : f32 = (sign((_S773)));
    var _S775 : f32 = max(_S772 * _S774, 0.0f);
    var _S776 : f32 = _S769 + _S771 + _S775 + _S751;
    var _S777 : f32 = min(sheen_component_0, 1.0f);
    var _S778 : bool = sheen_component_0 > 0.0f;
    if(_S778)
    {
        _S726 = !(_S776 > 0.0f);
    }
    else
    {
        _S726 = false;
    }
    var _S779 : f32 = select(_S777, 1.0f, _S726);
    var _S780 : f32 = (1.0f - _S779) / max(_S776, 0.0000152587890625f);
    var _S781 : f32 = _S771 * _S780;
    var _S782 : f32 = _S769 * _S780;
    var _S783 : f32 = _S775 * _S780;
    var _S784 : Weights = Weights_x24init_0(_S734.v_dot_h_0, _S734.refracted_0, F_1, 1.0f, _S764, _S768, _S781, _S782, _S783, _S779, 0.0f * _S780, sheen_1, _S688, _S750, _S751 * _S780, 0.0f);
    var _S785 : bool = (any((ggx_n_0 != h_1)));
    var leaving_0 : Weights;
    if(_S785)
    {
        var _S786 : f32 = dot(ggx_n_0, v_5);
        var _S787 : f32 = abs(_S786);
        var _S788 : f32 = select(1.0f, _S686, _S712);
        var _S789 : f32 = select(_S686, 1.0f, _S712);
        var _S790 : f32 = fresnel(_S787, _S788, _S789);
        var _S791 : bool = (_S716 * (1.0f - _S786 * _S786)) >= _S717;
        var _S792 : vec3<f32> = _S719 + _S721 * vec3<f32>((_S790 - _S685)) / _S722;
        var _S793 : vec3<f32> = select(_S792, _S687, _S791);
        if(_S725)
        {
            _S726 = !_S791;
        }
        else
        {
            _S726 = false;
        }
        if(_S726)
        {
            var _S794 : f32 = eta_i_3 / eta_o_2;
            var _S795 : vec3<f32> = (normalize((refract(in_dir_4, ggx_n_0, _S794))));
            refracted_3 = _S795;
        }
        else
        {
            refracted_3 = _S688;
        }
        if(_S731)
        {
            var _S796 : f32 = material_13.roughness;
            var _S797 : f32 = maskingG1(reflect(in_dir_4, ggx_n_0), n_i_4, 1.0f, _S796 * _S796, frame_3);
            G1_l_2 = _S797;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        var _S798 : HalfTerms_0 = HalfTerms_x24init_0(_S786, refracted_3, _S793, G1_l_2);
        var _S799 : f32 = rgb_to_greyscale(_S750);
        if(_S694)
        {
            var _S800 : f32 = min(abs(_S798.v_dot_h_0), 1.0f);
            var _S801 : f32 = 1.0f - _S800;
            var _S802 : f32 = _S801 * _S801;
            var _S803 : vec3<f32> = _S720 - material_13.albedo;
            var _S804 : vec3<f32> = material_13.albedo + _S803 * vec3<f32>(0.46266436576843262f);
            var _S805 : vec3<f32> = vec3<f32>(_S802);
            var _S806 : vec3<f32> = clamp(material_13.albedo + _S803 * _S805 * _S805 * vec3<f32>(_S801) - (_S720 - material_13.specular_tint) * _S804 * vec3<f32>(_S800) * _S805 * _S805 * _S805 * vec3<f32>(17.65138435363769531f), _S688, _S687);
            F_metal_0 = _S806;
        }
        else
        {
            F_metal_0 = _S688;
        }
        var _S807 : vec3<f32> = (mix((_S798.F_dielectric_0), (F_metal_0 * rebounce_0), (material_13.metallic)));
        var F_2 : vec3<f32> = _S807 * scale_0 * _S760.up_0;
        var _S808 : f32 = rgb_to_greyscale(F_2);
        var _S809 : vec3<f32> = _S762 * (_S720 - _S798.F_dielectric_0 * vec3<f32>(_S798.G1_l_0)) * scale_0 * _S760.up_0;
        var _S810 : vec3<f32> = _S765 * (_S720 - _S798.F_dielectric_0) * scale_0 * _S767.through_0;
        var _S811 : f32 = max(_S808, 0.0f);
        var _S812 : f32 = rgb_to_greyscale(_S809);
        var _S813 : f32 = max(_S812, 0.0f);
        var _S814 : f32 = rgb_to_greyscale(_S810);
        var _S815 : f32 = (sign((length(_S798.refracted_0))));
        var _S816 : f32 = max(_S814 * _S815, 0.0f);
        var _S817 : f32 = _S811 + _S813 + _S816 + _S799;
        if(_S778)
        {
            _S726 = !(_S817 > 0.0f);
        }
        else
        {
            _S726 = false;
        }
        var _S818 : f32 = select(_S777, 1.0f, _S726);
        var _S819 : f32 = (1.0f - _S818) / max(_S817, 0.0000152587890625f);
        var _S820 : f32 = _S813 * _S819;
        var _S821 : f32 = _S811 * _S819;
        var _S822 : f32 = _S816 * _S819;
        var _S823 : Weights = Weights_x24init_0(_S798.v_dot_h_0, _S798.refracted_0, F_2, 1.0f, _S809, _S810, _S820, _S821, _S822, _S818, 0.0f * _S819, sheen_1, _S688, _S750, _S799 * _S819, 0.0f);
        leaving_0 = _S823;
    }
    else
    {
        leaving_0 = _S784;
    }
    var _S824 : bool = (any((coat_n_0 != coat_h_2)));
    if(_S824)
    {
        _S726 = (dot(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S726 = false;
    }
    var coated_0 : Weights;
    if(_S726)
    {
        var _S825 : bool = (dot(coat_n_0, coat_n_0)) > 0.0f;
        if(_S825)
        {
            var _S826 : f32 = coatFresnel(in_dir_4, v_5, coat_n_0, coat_frame_3, eta_i_3, _S712);
            var _S827 : f32 = material_13.coat * _S826;
            var _S828 : vec3<f32> = material_13.coat_tint;
            var _S829 : vec3<f32> = _S828 * _S828;
            var _S830 : vec3<f32> = select(_S687, _S829, _S712);
            var _S831 : vec3<f32> = vec3<f32>(_S827) * _S830;
            var _S832 : f32 = 1.0f - _S826;
            var _S833 : bool = !_S712;
            var _S834 : vec3<f32> = select(_S687, coat_series_0, _S833);
            var _S835 : vec3<f32> = vec3<f32>(_S832);
            var _S836 : vec3<f32> = (mix((_S687), (_S835 * _S834), (material_13.coat)));
            var _S837 : vec3<f32> = (mix((_S687), (_S835 * material_13.coat_tint), (material_13.coat)));
            var _S838 : CoatLayer_0 = CoatLayer_x24init_0(_S831, _S836, _S837);
            layer_0 = _S838;
        }
        else
        {
            layer_0 = _S735;
        }
        var _S839 : vec3<f32> = scale_0 * layer_0.coat_0;
        var _S840 : f32 = rgb_to_greyscale(_S839);
        if(_S694)
        {
            var _S841 : f32 = min(abs(_S734.v_dot_h_0), 1.0f);
            var _S842 : f32 = 1.0f - _S841;
            var _S843 : f32 = _S842 * _S842;
            var _S844 : vec3<f32> = _S720 - material_13.albedo;
            var _S845 : vec3<f32> = material_13.albedo + _S844 * vec3<f32>(0.46266436576843262f);
            var _S846 : vec3<f32> = vec3<f32>(_S843);
            var _S847 : vec3<f32> = clamp(material_13.albedo + _S844 * _S846 * _S846 * vec3<f32>(_S842) - (_S720 - material_13.specular_tint) * _S845 * vec3<f32>(_S841) * _S846 * _S846 * _S846 * vec3<f32>(17.65138435363769531f), _S688, _S687);
            F_metal_0 = _S847;
        }
        else
        {
            F_metal_0 = _S688;
        }
        var _S848 : vec3<f32> = (mix((_S734.F_dielectric_0), (F_metal_0 * rebounce_0), (material_13.metallic)));
        var _S849 : CoatLayer_0 = layer_0;
        var F_3 : vec3<f32> = _S848 * scale_0 * layer_0.up_0;
        var _S850 : f32 = rgb_to_greyscale(F_3);
        var _S851 : vec3<f32> = _S763 * _S849.up_0;
        var _S852 : vec3<f32> = _S766 * layer_0.through_0;
        var _S853 : f32 = max(_S850, 0.0f);
        var _S854 : f32 = rgb_to_greyscale(_S851);
        var _S855 : f32 = max(_S854, 0.0f);
        var _S856 : f32 = rgb_to_greyscale(_S852);
        var _S857 : f32 = (sign((_S773)));
        var _S858 : f32 = max(_S856 * _S857, 0.0f);
        var _S859 : f32 = _S853 + _S855 + _S858 + _S840;
        if(_S778)
        {
            _S726 = !(_S859 > 0.0f);
        }
        else
        {
            _S726 = false;
        }
        var _S860 : f32 = select(_S777, 1.0f, _S726);
        var _S861 : f32 = (1.0f - _S860) / max(_S859, 0.0000152587890625f);
        var _S862 : f32 = _S855 * _S861;
        var _S863 : f32 = _S853 * _S861;
        var _S864 : f32 = _S858 * _S861;
        var _S865 : Weights = Weights_x24init_0(_S734.v_dot_h_0, _S734.refracted_0, F_3, 1.0f, _S851, _S852, _S862, _S863, _S864, _S860, 0.0f * _S861, sheen_1, _S688, _S839, _S840 * _S861, 0.0f);
        coated_0 = _S865;
    }
    else
    {
        coated_0 = _S784;
    }
    var _S866 : f32 = translucentShare(material_13);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S784.diffuse_weight, leaving_0.refract_weight, _S784.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S784.p_sheen_velvet, _S784.p_toon, sheen_1, _S688, coated_0.coat, coated_0.p_coat, _S866);
}

fn diffusePDF( n_i_dot_l_0 : f32,  n_i_dot_v_0 : f32,  material_14 : Material,  w_3 : Weights) -> f32
{
    var _S867 : f32 = w_3.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S868 : f32 = w_3.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S869 : f32 = 1.0f - w_3.translucent_share;
    var _S870 : bool = n_i_dot_l_0 < 0.0f;
    var _S871 : f32 = select(_S869, w_3.translucent_share, _S870);
    var _S872 : f32 = _S868 * _S871;
    var _S873 : bool = (w_3.translucent_share) > 0.0f;
    var _S874 : f32 = select(_S867, _S872, _S873);
    var _S875 : bool = n_i_dot_v_0 > 0.0f;
    var _S876 : f32 = select(0.0f, _S874, _S875);
    return _S876;
}

fn diffuseBSDF( l_1 : vec3<f32>,  n_i_5 : vec3<f32>,  material_15 : Material,  w_4 : Weights) -> vec3<f32>
{
    var _S877 : bool = (dot(n_i_5, l_1)) < 0.0f;
    var _S878 : vec3<f32> = select(material_15.albedo, material_15.translucent, _S877);
    var _S879 : f32 = 1.0f - w_4.translucent_share;
    var _S880 : f32 = select(_S879, w_4.translucent_share, _S877);
    var _S881 : vec3<f32> = _S878 / vec3<f32>(_S880);
    var _S882 : bool = (w_4.translucent_share) > 0.0f;
    var _S883 : vec3<f32> = select(material_15.albedo, _S881, _S882);
    return w_4.diffuse_weight * _S883 / vec3<f32>(w_4.p_diffuse);
}

fn anisotropicD( h_2 : vec3<f32>,  alphas_3 : vec2<f32>) -> f32
{
    var _S884 : f32 = alphas_3.x;
    var _S885 : f32 = h_2.x / _S884;
    var _S886 : f32 = alphas_3.y;
    var _S887 : f32 = h_2.y / _S886;
    var _S888 : f32 = h_2.z;
    var _S889 : f32 = _S885 * _S885 + _S887 * _S887 + _S888 * _S888;
    return 1.0f / max(3.14159274101257324f * _S884 * _S886 * _S889 * _S889, 1.17549435082228751e-38f);
}

fn trowbridgeReitz( alpha_5 : f32,  n_dot_h_0 : f32) -> f32
{
    var _S890 : f32 = alpha_5 * alpha_5;
    var _S891 : f32 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S890 * n_dot_h_0 * n_dot_h_0;
    return _S890 / max(3.14159274101257324f * _S891 * _S891, 1.17549435082228751e-38f);
}

fn vndfPDF( v_6 : vec3<f32>,  h_3 : vec3<f32>,  n_i_6 : vec3<f32>,  n_i_dot_v_1 : f32,  alpha_6 : f32,  frame_4 : AnisotropicFrame,  v_dot_h_3 : f32) -> f32
{
    var _S892 : f32 = dot(n_i_6, h_3);
    var _S893 : bool = (frame_4.alphas.x) > 0.0f;
    var _S894 : bool;
    if(_S893)
    {
        var _S895 : vec3<f32> = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        var _S896 : f32 = anisotropicG1(_S895, frame_4.alphas);
        var _S897 : vec3<f32> = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        var _S898 : f32 = anisotropicD(_S897, frame_4.alphas);
        var _S899 : f32 = _S896 * _S898;
        var _S900 : f32 = _S899 * v_dot_h_3 / n_i_dot_v_1;
        var _S901 : bool = v_dot_h_3 > 0.0f;
        if(_S901)
        {
            _S894 = _S892 > 0.0f;
        }
        else
        {
            _S894 = false;
        }
        if(_S894)
        {
            _S894 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S894 = false;
        }
        var _S902 : f32 = select(0.0f, _S900, _S894);
        return _S902;
    }
    var _S903 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S904 : f32 = _S903 * v_dot_h_3;
    var _S905 : f32 = trowbridgeReitz(alpha_6, _S892);
    var _S906 : f32 = _S904 * _S905 / n_i_dot_v_1;
    var _S907 : bool = alpha_6 > 0.0f;
    if(_S907)
    {
        _S894 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S894 = false;
    }
    if(_S894)
    {
        _S894 = _S892 > 0.0f;
    }
    else
    {
        _S894 = false;
    }
    if(_S894)
    {
        _S894 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S894 = false;
    }
    var _S908 : f32 = select(0.0f, _S906, _S894);
    return _S908;
}

fn refractPDF( l_dot_h_0 : f32,  pdf_h_0 : f32,  w_5 : Weights,  eta_i_4 : f32,  eta_o_3 : f32) -> f32
{
    var _S909 : f32 = eta_i_4 * w_5.v_dot_h + eta_o_3 * l_dot_h_0;
    var _S910 : f32 = w_5.p_refract * pdf_h_0 * eta_o_3 * eta_o_3 * abs(l_dot_h_0) / (_S909 * _S909);
    var _S911 : bool = eta_i_4 != eta_o_3;
    var _S912 : bool;
    if(_S911)
    {
        _S912 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S912 = false;
    }
    var _S913 : f32 = select(0.0f, _S910, _S912);
    return _S913;
}

fn refractBSDF( G1_l_3 : f32,  material_16 : Material,  w_6 : Weights) -> vec3<f32>
{
    var _S914 : bool = (material_16.ior) == 1.0f;
    var _S915 : f32 = select(G1_l_3, 1.0f, _S914);
    return w_6.refract_weight * vec3<f32>(_S915) * sqrt(material_16.albedo) / vec3<f32>(w_6.p_refract);
}

fn reflectPDF( pdf_h_1 : f32,  w_7 : Weights) -> f32
{
    var _S916 : f32 = w_7.p_reflect * pdf_h_1 / (4.0f * w_7.v_dot_h);
    var _S917 : bool = pdf_h_1 > 0.0f;
    var _S918 : f32 = select(0.0f, _S916, _S917);
    return _S918;
}

fn reflectBSDF( G1_l_4 : f32,  w_8 : Weights) -> vec3<f32>
{
    var _S919 : vec3<f32> = vec3<f32>(0.0f);
    var _S920 : vec3<f32> = vec3<f32>((w_8.reflect_weight * G1_l_4)) * w_8.F / vec3<f32>(w_8.p_reflect);
    var _S921 : bool = (w_8.p_reflect) > 0.0f;
    var _S922 : vec3<f32> = select(_S919, _S920, _S921);
    return _S922;
}

fn sheenVelvetPDF( n_i_dot_l_1 : f32,  n_i_dot_v_2 : f32,  w_9 : Weights) -> f32
{
    var _S923 : f32 = w_9.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S924 : bool = n_i_dot_l_1 > 0.0f;
    var _S925 : bool;
    if(_S924)
    {
        _S925 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S925 = false;
    }
    var _S926 : f32 = select(0.0f, _S923, _S925);
    return _S926;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  v_7 : vec3<f32>,  h_4 : vec3<f32>,  n_i_7 : vec3<f32>,  material_17 : Material,  w_10 : Weights) -> vec3<f32>
{
    var _S927 : f32 = dot(n_i_7, h_4);
    var _S928 : f32 = max(dot(n_i_7, l_2), 0.0f);
    var _S929 : f32 = max(dot(n_i_7, v_7), 0.0f);
    var _S930 : bool = (material_17.velvet) > 0.0f;
    var f_3 : f32;
    if(_S930)
    {
        var _S931 : f32 = max(material_17.sheen_roughness, 0.00999999977648258f);
        var _S932 : f32 = _S931 * _S931;
        var _S933 : f32 = max(1.0f - _S927 * _S927, 0.0000152587890625f);
        var _S934 : f32 = exp(- _S927 * _S927 / (_S933 * _S932)) / (3.14159274101257324f * _S932 * _S933 * _S933) * min(1.0f, 2.0f * _S927 * min(_S928, _S929) / max(abs(dot(h_4, v_7)), 0.0000152587890625f)) / max(4.0f * _S928 * _S929, 0.0000152587890625f);
        f_3 = _S934;
    }
    else
    {
        var _S935 : f32 = 1.0f / max(material_17.sheen_roughness, 0.05000000074505806f);
        var _S936 : f32 = (2.0f + _S935) * pow(max(1.0f - _S927 * _S927, 0.0f), 0.5f * _S935) * 0.5f * 0.31830987334251404f / max(4.0f * (_S928 + _S929 - _S928 * _S929), 0.0000152587890625f);
        f_3 = _S936;
    }
    return w_10.sheen * vec3<f32>((f_3 * _S928 * 2.0f * 3.14159274101257324f / w_10.p_sheen_velvet));
}

fn coatPDF( v_8 : vec3<f32>,  coat_h_3 : vec3<f32>,  coat_frame_4 : CoatFrame,  w_11 : Weights) -> f32
{
    var _S937 : bool = !((coat_frame_4.alpha) > 0.0f);
    if(_S937)
    {
        return 0.0f;
    }
    var _S938 : f32 = dot(coat_frame_4.normal, v_8);
    var _S939 : f32 = smithG1(coat_frame_4.alpha, _S938);
    var _S940 : f32 = trowbridgeReitz(coat_frame_4.alpha, dot(coat_frame_4.normal, coat_h_3));
    return w_11.p_coat * (_S939 * _S940 / (4.0f * _S938));
}

fn coatBSDF( w_12 : Weights) -> vec3<f32>
{
    return w_12.coat / vec3<f32>(w_12.p_coat);
}

fn BSDF( in_dir_5 : vec3<f32>,  out_dir_1 : vec3<f32>,  n_8 : vec3<f32>,  material_18 : Material,  eta_i_5 : f32,  eta_o_4 : f32,  refracted_4 : bool,  facets_0 : Facets,  throughputs_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_0 : ptr<function, array<f32, i32(6)>>)
{
    var _S941 : vec3<f32> = ((-(in_dir_5)));
    var _S942 : f32 = dot(n_8, _S941);
    var _S943 : f32 = (sign((_S942)));
    var _S944 : vec3<f32> = n_8 * vec3<f32>(_S943);
    var _S945 : f32 = dot(_S944, out_dir_1);
    var _S946 : f32 = material_18.roughness;
    var _S947 : f32 = _S946 * _S946;
    var _S948 : AnisotropicFrame = anisotropicFrame(material_18, _S944);
    var _S949 : SheenProfile = sheenProfile(_S941, _S944, material_18);
    var _S950 : CoatFrame = coatFrame(material_18, _S944);
    var _S951 : vec3<f32> = coatSeries(_S950, material_18);
    var _S952 : bool = ((TRANSLUCENT));
    var _S953 : bool;
    if(_S952)
    {
        var _S954 : f32 = rgb_to_greyscale(material_18.translucent);
        _S953 = _S954 > 0.0f;
    }
    else
    {
        _S953 = false;
    }
    var _S955 : bool = (dot(n_8, out_dir_1) * _S942) < 0.0f;
    var _S956 : vec3<f32> = facets_0.coat_h;
    var _S957 : bool = (dot(_S956, _S956)) > 0.0f;
    if(_S953)
    {
        _S953 = _S955;
    }
    else
    {
        _S953 = false;
    }
    var _S958 : bool = _S953 == refracted_4;
    var _S959 : bool = !refracted_4;
    if(_S959)
    {
        _S953 = _S957;
    }
    else
    {
        _S953 = false;
    }
    var _S960 : vec3<f32> = vec3<f32>(0.0f);
    var ggx_n_1 : vec3<f32>;
    if(refracted_4)
    {
        var _S961 : vec3<f32> = ((-(vec3<f32>(eta_i_5) * _S941 + vec3<f32>(eta_o_4) * out_dir_1)));
        var _S962 : vec3<f32> = (normalize((_S961)));
        var _S963 : f32 = (sign((dot(_S962, _S944))));
        var _S964 : vec3<f32> = _S962 * vec3<f32>(_S963);
        ggx_n_1 = _S964;
    }
    else
    {
        var _S965 : vec3<f32> = reflectedHalf(in_dir_5, out_dir_1);
        ggx_n_1 = _S965;
    }
    var _S966 : vec3<f32> = select(_S960, ggx_n_1, _S953);
    var _S967 : Weights = lobeWeights(in_dir_5, _S941, _S944, facets_0.h, facets_0.coat_h, ggx_n_1, _S966, _S948, _S949, _S950, _S951, material_18, eta_i_5, eta_o_4);
    var _S968 : array<vec3<f32>, i32(6)> = array<vec3<f32>, i32(6)>(_S960, _S960, _S960, _S960, _S960, _S960);
    (*throughputs_0)[i32(0)] = _S960;
    (*throughputs_0)[i32(1)] = _S960;
    (*throughputs_0)[i32(2)] = _S960;
    (*throughputs_0)[i32(3)] = _S960;
    (*throughputs_0)[i32(4)] = _S960;
    (*throughputs_0)[i32(5)] = _S960;
    var _S969 : array<f32, i32(6)> = array<f32, i32(6)>(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    (*pdfs_0)[i32(0)] = 0.0f;
    (*pdfs_0)[i32(1)] = 0.0f;
    (*pdfs_0)[i32(2)] = 0.0f;
    (*pdfs_0)[i32(3)] = 0.0f;
    (*pdfs_0)[i32(4)] = 0.0f;
    (*pdfs_0)[i32(5)] = 0.0f;
    var _S970 : bool;
    if(_S958)
    {
        _S970 = (_S967.p_diffuse) > 0.0f;
    }
    else
    {
        _S970 = false;
    }
    if(_S970)
    {
        var _S971 : f32 = diffusePDF(_S945, abs(_S942), material_18, _S967);
        (*pdfs_0)[i32(0)] = _S971;
        var _S972 : vec3<f32> = diffuseBSDF(out_dir_1, _S944, material_18, _S967);
        (*throughputs_0)[i32(0)] = _S972;
    }
    var _S973 : f32 = select(_S967.p_reflect, _S967.p_refract, refracted_4);
    var _S974 : bool = _S973 > 0.0f;
    if(_S974)
    {
        var _S975 : f32 = vndfPDF(_S941, ggx_n_1, _S944, abs(_S942), _S947, _S948, _S967.v_dot_h);
        if(refracted_4)
        {
            var _S976 : f32 = refractPDF(dot(out_dir_1, ggx_n_1), _S975, _S967, eta_i_5, eta_o_4);
            (*pdfs_0)[i32(1)] = _S976;
            var _S977 : f32 = maskingG1(out_dir_1, _S944, -1.0f, _S947, _S948);
            var _S978 : vec3<f32> = refractBSDF(_S977, material_18, _S967);
            (*throughputs_0)[i32(1)] = _S978;
        }
        else
        {
            var _S979 : f32 = reflectPDF(_S975, _S967);
            (*pdfs_0)[i32(2)] = _S979;
            var _S980 : f32 = maskingG1(out_dir_1, _S944, 1.0f, _S947, _S948);
            var _S981 : vec3<f32> = reflectBSDF(_S980, _S967);
            (*throughputs_0)[i32(2)] = _S981;
        }
    }
    if(_S959)
    {
        _S970 = (_S967.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S970 = false;
    }
    if(_S970)
    {
        var _S982 : f32 = sheenVelvetPDF(_S945, abs(_S942), _S967);
        (*pdfs_0)[i32(3)] = _S982;
        var _S983 : vec3<f32> = sheenVelvetBSDF(out_dir_1, _S941, ggx_n_1, _S944, material_18, _S967);
        (*throughputs_0)[i32(3)] = _S983;
    }
    if(_S953)
    {
        _S953 = (_S967.p_coat) > 0.0f;
    }
    else
    {
        _S953 = false;
    }
    if(_S953)
    {
        var _S984 : f32 = coatPDF(_S941, _S966, _S950, _S967);
        (*pdfs_0)[i32(5)] = _S984;
        var _S985 : vec3<f32> = coatBSDF(_S967);
        (*throughputs_0)[i32(5)] = _S985;
    }
    return;
}

fn lightBSDF_0( in_dir_6 : vec3<f32>,  light_2 : TreeSample,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  material_19 : Material,  eta_i_6 : f32,  eta_o_5 : f32,  competing_1 : bool,  facets_1 : Facets) -> vec3<f32>
{
    var _S986 : bool = (dot(geometry_n_1, (vec3<f32>(0) - in_dir_6)) * dot(geometry_n_1, light_2.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(6)>;
    var pdfs_1 : array<f32, i32(6)>;
    BSDF(in_dir_6, light_2.dir, smooth_n_4, material_19, eta_i_6, eta_o_5, _S986, facets_1, &(throughputs_1), &(pdfs_1));
    var _S987 : bool;
    if(competing_1)
    {
        _S987 = (light_2.density) != 0.0f;
    }
    else
    {
        _S987 = false;
    }
    var _S988 : vec3<f32> = vec3<f32>(0.0f);
    var i_0 : u32 = u32(0);
    var f_4 : vec3<f32> = _S988;
    loop
    {
        if(i_0 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S989 : bool = (pdfs_1[i_0]) > 0.0f;
        if(_S989)
        {
            var f_5 : vec3<f32>;
            if(_S987)
            {
                var _S990 : f32 = pdfs_1[i_0] / light_2.density;
                var f_6 : vec3<f32> = f_4 + throughputs_1[i_0] * vec3<f32>(pdfs_1[i_0]) / vec3<f32>((light_2.density * (1.0f + _S990 * _S990)));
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
    var _S991 : vec3<f32> = f_4 * light_2.radiance;
    var _S992 : vec3<f32> = _S991 * vec3<f32>(light_2.density);
    var _S993 : vec3<f32> = select(_S991, _S992, _S987);
    return _S993;
}

fn skyFrame_0( dir_6 : vec3<f32>) -> vec3<f32>
{
    var _S994 : vec3<f32> = vec3<f32>(- dir_6.x, dir_6.z, dir_6.y);
    var _S995 : bool = ((false));
    var _S996 : vec3<f32> = select(dir_6, _S994, _S995);
    return _S996;
}

fn environmentPdf_0( dir_7 : vec3<f32>) -> f32
{
    var _S997 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S998 : vec2<u32> = _S997 - vec2<u32>(u32(1), u32(0));
    var _S999 : vec3<f32> = skyFrame_0(dir_7);
    var _S1000 : vec2<f32> = vec2<f32>(atan2(- _S999.z, - _S999.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S999.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S1001 : vec2<u32> = min(vec2<u32>(_S1000 * vec2<f32>(_S998)), _S998 - vec2<u32>(u32(1)));
    var _S1002 : vec4<f32> = (textureLoad(environment_cdf, (_S1001), 0));
    var _S1003 : f32 = _S1002.y;
    var _S1004 : u32 = _S998.x;
    var _S1005 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S1004, _S1001.y)), 0));
    var _S1006 : f32 = _S1003 * _S1005.y;
    return _S1006 * f32(_S1004 * _S998.y) / (19.73921012878417969f * length(_S999.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_5 : bool,  dir_8 : vec3<f32>,  geometry_n_2 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_5) != ((dot(dir_8, geometry_n_2)) > 0.0f);
}

fn skyLobes_0( in_dir_7 : vec3<f32>,  dir_9 : vec3<f32>,  surface_4 : Surface,  material_20 : Material,  eta_0 : vec2<f32>,  is_inside_1 : bool,  facets_2 : Facets,  pdf_2 : f32,  competing_2 : bool,  terms_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_2 : ptr<function, array<f32, i32(6)>>) -> vec3<f32>
{
    var _S1007 : bool = wrongSide_0(is_inside_1, false, dir_9, surface_4.geometry_n);
    BSDF(in_dir_7, dir_9, surface_4.smooth_n, material_20, eta_0.x, eta_0.y, _S1007, facets_2, &((*terms_0)), &((*pdfs_2)));
    var _S1008 : vec3<f32> = vec3<f32>(0.0f);
    var i_2 : u32 = u32(0);
    var f_8 : vec3<f32> = _S1008;
    loop
    {
        if(i_2 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S1009 : bool = ((*pdfs_2)[i_2]) > 0.0f;
        if(_S1009)
        {
            var _S1010 : vec3<f32> = (*terms_0)[i_2] * vec3<f32>((*pdfs_2)[i_2]);
            var _S1011 : f32 = (*pdfs_2)[i_2];
            var _S1012 : f32 = select(0.0f, _S1011, competing_2);
            var _S1013 : vec3<f32> = _S1010 / vec3<f32>((_S1012 + pdf_2));
            (*terms_0)[i_2] = _S1013;
            var f_9 : vec3<f32> = f_8 + (*terms_0)[i_2];
            f_8 = f_9;
        }
        var i_3 : u32 = i_2 + u32(1);
        i_2 = i_3;
    }
    return f_8;
}

fn skyColor_0( dir_10 : vec3<f32>,  terms_1 : array<vec3<f32>, i32(6)>,  pdfs_3 : array<f32, i32(6)>,  depth_2 : u32) -> vec3<f32>
{
    var _S1014 : vec3<f32> = vec3<f32>(0.0f);
    var shaded_0 : bool = false;
    var world_0 : vec3<f32> = _S1014;
    var i_4 : u32 = u32(0);
    var color_2 : vec3<f32> = _S1014;
    loop
    {
        if(i_4 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S1015 : bool = (pdfs_3[i_4]) > 0.0f;
        if(_S1015)
        {
            var _S1016 : bool = ((false));
            var _S1017 : bool;
            if(_S1016)
            {
                _S1017 = true;
            }
            else
            {
                _S1017 = !shaded_0;
            }
            var shaded_1 : bool;
            var world_1 : vec3<f32>;
            if(_S1017)
            {
                var _S1018 : bool = i_4 == u32(5);
                var _S1019 : u32 = select(i_4, u32(5), _S1018);
                var _S1020 : bool = i_4 == u32(4);
                var _S1021 : u32 = select(_S1019, u32(6), _S1020);
                var _S1022 : bool = i_4 == u32(3);
                var _S1023 : u32 = select(_S1021, u32(4), _S1022);
                var _S1024 : vec3<f32> = (env_map_sample((dir_10)));
                world_1 = _S1024;
                shaded_1 = true;
            }
            else
            {
                world_1 = world_0;
                shaded_1 = shaded_0;
            }
            var color_3 : vec3<f32> = color_2 + terms_1[i_4] * world_1;
            shaded_0 = shaded_1;
            world_0 = world_1;
            color_2 = color_3;
        }
        var i_5 : u32 = i_4 + u32(1);
        i_4 = i_5;
    }
    return color_2;
}

struct SkySample
{
     dir : vec3<f32>,
     radiance : vec3<f32>,
     color : vec3<f32>,
     random_state : u32,
};

fn searchCDF_0( start_4 : vec2<u32>,  step_0 : vec2<u32>,  count_0 : u32,  u_1 : f32) -> u32
{
    var _S1025 : u32 = count_0 - u32(1);
    var low_1 : u32 = u32(0);
    var high_1 : u32 = _S1025;
    loop
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        var _S1026 : u32 = (low_1 + high_1) / u32(2);
        var _S1027 : vec4<f32> = (textureLoad(environment_cdf, (start_4 + step_0 * vec2<u32>(_S1026)), 0));
        var _S1028 : bool = (_S1027.x) > u_1;
        if(_S1028)
        {
            high_1 = _S1026;
        }
        else
        {
            var _S1029 : u32 = _S1026 + u32(1);
            low_1 = _S1029;
        }
    }
    return low_1;
}

fn SkySample_x24init_0( dir_11 : vec3<f32>,  radiance_2 : vec3<f32>,  color_4 : vec3<f32>,  random_state_6 : u32) -> SkySample
{
    var _S1030 : SkySample;
    _S1030.dir = dir_11;
    _S1030.radiance = radiance_2;
    _S1030.color = color_4;
    _S1030.random_state = random_state_6;
    return _S1030;
}

fn skyRadiance_0( origin_6 : vec3<f32>,  surface_5 : Surface,  is_inside_2 : bool,  dir_12 : vec3<f32>,  context_2 : ShadowContext,  random_state_7 : u32) -> vec3<f32>
{
    var _S1031 : bool = wrongSide_0(is_inside_2, false, dir_12, surface_5.geometry_n);
    var _S1032 : bool = is_inside_2 != _S1031;
    var _S1033 : vec3<f32> = (vec3<f32>(0) - surface_5.smooth_n);
    var _S1034 : vec3<f32> = select(surface_5.smooth_n, _S1033, _S1032);
    var _S1035 : Ray = Ray_x24init_0(origin_6 + vec3<f32>(surface_5.geometry_offset) * _S1034, dir_12);
    var _S1036 : bool = (dot(context_2.side, dir_12)) > 0.0f;
    var _S1037 : bool = ((false));
    var world_2 : vec3<f32>;
    if(_S1037)
    {
        var _S1038 : vec3<f32> = vec3<f32>(1.0f);
        world_2 = _S1038;
    }
    else
    {
        var _S1039 : vec3<f32> = (env_map_sample((dir_12)));
        world_2 = _S1039;
    }
    var _S1040 : vec3<f32> = select(context_2.extinction_behind, context_2.extinction_front, _S1036);
    var _S1041 : u32 = context_2.fillings.x;
    var _S1042 : u32 = context_2.fillings.y;
    var _S1043 : u32 = select(_S1041, _S1042, _S1036);
    var _S1044 : bool;
    if(context_2.surface)
    {
        _S1044 = !context_2.fiber;
    }
    else
    {
        _S1044 = false;
    }
    var _S1045 : Hit = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
    var _S1046 : vec3<f32> = (shadowTransmittance((_S1035), (4.294967296e+09f)));
    return world_2 * _S1046;
}

fn sampleSky_0( ray_1 : Ray,  surface_6 : Surface,  wavelength_7 : f32,  eta_1 : vec2<f32>,  is_inside_3 : bool,  init_random_state_1 : u32,  facets_3 : Facets,  competing_3 : bool,  context_3 : ShadowContext) -> SkySample
{
    var _S1047 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S1048 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S1049 : vec2<u32> = _S1047 - _S1048;
    var _S1050 : vec2<f32> = drawPair(init_random_state_1, u32(6));
    var _S1051 : vec2<f32> = drawPair(init_random_state_1, u32(7));
    var _S1052 : u32 = _S1049.x;
    var _S1053 : u32 = searchCDF_0(vec2<u32>(_S1052, u32(0)), vec2<u32>(u32(0), u32(1)), _S1049.y, _S1050.x);
    var _S1054 : u32 = searchCDF_0(vec2<u32>(u32(0), _S1053), _S1048, _S1052, _S1050.y);
    var _S1055 : vec2<f32> = (vec2<f32>(f32(_S1054), f32(_S1053)) + _S1051) / vec2<f32>(_S1049) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S1056 : f32 = _S1055.y;
    var _S1057 : f32 = sin(_S1056);
    var _S1058 : f32 = _S1055.x;
    var _S1059 : vec3<f32> = skyFrame_0(vec3<f32>(_S1057 * cos(_S1058), cos(_S1056), _S1057 * sin(_S1058)));
    var _S1060 : f32 = environmentPdf_0(_S1059);
    var _S1061 : bool = !(_S1060 > 0.0f);
    if(_S1061)
    {
        var _S1062 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S1059, _S1062, _S1062, init_random_state_1);
    }
    var _S1063 : Material = pathMaterial(surface_6.material, wavelength_7);
    var terms_2 : array<vec3<f32>, i32(6)>;
    var pdfs_4 : array<f32, i32(6)>;
    var seen_0 : vec3<f32> = skyLobes_0(ray_1.unit_direction, _S1059, surface_6, _S1063, eta_1, is_inside_3, facets_3, _S1060, competing_3, &(terms_2), &(pdfs_4));
    var _S1064 : bool = ((false));
    var _S1065 : bool;
    if(_S1064)
    {
        _S1065 = !(all((seen_0 == vec3<f32>(0.0f))));
    }
    else
    {
        _S1065 = false;
    }
    var seen_1 : vec3<f32>;
    if(_S1065)
    {
        var _S1066 : vec3<f32> = skyColor_0(_S1059, terms_2, pdfs_4, context_3.depth + u32(1));
        seen_1 = _S1066;
    }
    else
    {
        seen_1 = seen_0;
    }
    var _S1067 : vec3<f32> = vec3<f32>(0.0f);
    var _S1068 : bool = (all((seen_1 == _S1067)));
    if(_S1068)
    {
        return SkySample_x24init_0(_S1059, _S1067, _S1067, init_random_state_1);
    }
    var _S1069 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_6, is_inside_3, _S1059, context_3, init_random_state_1);
    return SkySample_x24init_0(_S1059, _S1069, seen_1 * _S1069, init_random_state_1);
}

fn safeDivide( a_5 : vec3<f32>,  b_3 : vec3<f32>) -> vec3<f32>
{
    var _S1070 : vec3<f32> = a_5 / b_3;
    var _S1071 : vec3<f32> = vec3<f32>(0.0f);
    var _S1072 : vec3<bool> = b_3 == _S1071;
    var _S1073 : vec3<f32> = select(_S1070, _S1071, _S1072);
    return _S1073;
}

fn withEnd( r_4 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_10 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_4;
    var _S1074 : u32 = (insertBits((r_4.path), (end_0), (u32(0)), (u32(5))));
    var _S1075 : u32 = (insertBits((_S1074), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S1075;
    candidate_0.f = f_10;
    return candidate_0;
}

fn resamplingTarget( f_11 : vec3<f32>) -> f32
{
    var _S1076 : f32 = rgb_to_greyscale(abs(f_11));
    return _S1076;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_1 : vec3<f32>)
{
    var _S1077 : f32 = resamplingTarget(weight_1);
    var _S1078 : bool = _S1077 > 0.0f;
    var _S1079 : bool;
    if(_S1078)
    {
        _S1079 = _S1077 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1079 = false;
    }
    var _S1080 : bool = !_S1079;
    if(_S1080)
    {
        return;
    }
    var _S1081 : bool = (*sel_0).sums;
    if(_S1081)
    {
        var _S1082 : vec3<f32> = (*sel_0).color + weight_1;
        (*sel_0).color = _S1082;
        return;
    }
    var _S1083 : f32 = (*sel_0).w_sum + _S1077;
    (*sel_0).w_sum = _S1083;
    var _S1084 : vec3<f32> = (*sel_0).color + weight_1;
    (*sel_0).color = _S1084;
    var _S1085 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S1085.state;
    var _S1086 : bool = (_S1085.value * (*sel_0).w_sum) <= _S1077;
    if(_S1086)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn suffixBounces( counts_1 : u32,  before_0 : u32,  escaped_0 : bool) -> u32
{
    var _S1087 : u32 = (((counts_1 & (u32(545392672)))) >> (u32(5)));
    var _S1088 : u32 = select(u32(0), _S1087, escaped_0);
    var _S1089 : u32 = ((counts_1 & (u32(3749574623)))) - _S1088 - before_0;
    var _S1090 : u32 = (extractBits((before_0), (u32(24)), (u32(5))));
    var _S1091 : u32 = (insertBits((_S1089), (_S1090), (u32(24)), (u32(5))));
    return _S1091;
}

fn environmentMapped_0() -> bool
{
    var _S1092 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S1093 : vec2<u32> = vec2<u32>(u32(1));
    var _S1094 : bool = !(all((_S1092 > _S1093)));
    if(_S1094)
    {
        return false;
    }
    var _S1095 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S1095 > _S1093)));
}

fn SampleBSDF_x24init_0( unit_direction_1 : vec3<f32>,  throughput_0 : vec3<f32>,  random_state_8 : u32,  refracted_6 : bool,  lobe_3 : u32,  pdf_3 : f32) -> SampleBSDF
{
    var _S1096 : SampleBSDF;
    _S1096.unit_direction = unit_direction_1;
    _S1096.throughput = throughput_0;
    _S1096.random_state = random_state_8;
    _S1096.refracted = refracted_6;
    _S1096.lobe = lobe_3;
    _S1096.pdf = pdf_3;
    return _S1096;
}

fn sheenVelvetSample( v_9 : vec3<f32>,  n_i_8 : vec3<f32>,  n_i_dot_v_3 : f32,  material_21 : Material,  w_13 : Weights,  random_state_9 : u32) -> SampleBSDF
{
    var _S1097 : vec2<f32> = drawPair(random_state_9, u32(3));
    var _S1098 : f32 = _S1097.x;
    var _S1099 : f32 = sqrt(max(0.0f, 1.0f - _S1098 * _S1098));
    var _S1100 : f32 = 6.28318548202514648f * _S1097.y;
    var _S1101 : vec3<f32> = tangentToWorld(vec3<f32>(_S1099 * cos(_S1100), _S1098, _S1099 * sin(_S1100)), n_i_8);
    var _S1102 : vec3<f32> = (normalize((_S1101 + v_9)));
    var _S1103 : vec3<f32> = sheenVelvetBSDF(_S1101, v_9, _S1102, n_i_8, material_21, w_13);
    var _S1104 : f32 = sheenVelvetPDF(_S1098, n_i_dot_v_3, w_13);
    return SampleBSDF_x24init_0(_S1101, _S1103, random_state_9, false, u32(4), _S1104);
}

fn coatSample( in_dir_8 : vec3<f32>,  v_10 : vec3<f32>,  coat_h_4 : vec3<f32>,  coat_frame_5 : CoatFrame,  w_14 : Weights,  random_state_10 : u32) -> SampleBSDF
{
    var _S1105 : vec3<f32> = (normalize((reflect(in_dir_8, coat_h_4))));
    var _S1106 : vec3<f32> = coatBSDF(w_14);
    var _S1107 : f32 = coatPDF(v_10, coat_h_4, coat_frame_5, w_14);
    return SampleBSDF_x24init_0(_S1105, _S1106, random_state_10, false, u32(5), _S1107);
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S1108 : f32 = sqrt(random_1_0);
    var _S1109 : f32 = 6.28318548202514648f * random_2_0;
    var _S1110 : f32 = _S1108 * cos(_S1109);
    var _S1111 : f32 = _S1108 * sin(_S1109);
    var _S1112 : f32 = sqrt(max(0.0f, 1.0f - _S1110 * _S1110 - _S1111 * _S1111));
    return vec3<f32>(_S1110, _S1112, _S1111);
}

fn diffuseSample( u_2 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_4 : f32,  material_22 : Material,  w_15 : Weights,  random_state_11 : u32) -> SampleBSDF
{
    var _S1113 : vec2<f32> = drawPair(random_state_11, u32(3));
    var _S1114 : vec3<f32> = sampleCosWeightedHemisphere(_S1113.x, _S1113.y);
    var _S1115 : bool = u_2 < (w_15.p_diffuse * w_15.translucent_share);
    var _S1116 : f32 = _S1114.y;
    var _S1117 : f32 = - _S1116;
    var _S1118 : f32 = select(_S1116, _S1117, _S1115);
    var _S1119 : vec3<f32> = tangentToWorld(vec3<f32>(_S1114.x, _S1118, _S1114.z), n_i_9);
    var _S1120 : vec3<f32> = diffuseBSDF(_S1119, n_i_9, material_22, w_15);
    var _S1121 : f32 = diffusePDF(_S1118, n_i_dot_v_4, material_22, w_15);
    return SampleBSDF_x24init_0(_S1119, _S1120, random_state_11, _S1115, u32(0), _S1121);
}

fn refractSample( ggx_n_2 : vec3<f32>,  n_i_10 : vec3<f32>,  alpha_7 : f32,  frame_5 : AnisotropicFrame,  material_23 : Material,  w_16 : Weights,  pdf_h_2 : f32,  eta_i_7 : f32,  eta_o_6 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S1122 : f32 = maskingG1(w_16.refracted, n_i_10, -1.0f, alpha_7, frame_5);
    var _S1123 : vec3<f32> = refractBSDF(_S1122, material_23, w_16);
    var _S1124 : f32 = refractPDF(dot(w_16.refracted, ggx_n_2), pdf_h_2, w_16, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_16.refracted, _S1123, random_state_12, true, u32(1), _S1124);
}

fn reflectSample( in_dir_9 : vec3<f32>,  ggx_n_3 : vec3<f32>,  n_i_11 : vec3<f32>,  alpha_8 : f32,  frame_6 : AnisotropicFrame,  w_17 : Weights,  pdf_h_3 : f32,  random_state_13 : u32) -> SampleBSDF
{
    var _S1125 : vec3<f32> = (normalize((reflect(in_dir_9, ggx_n_3))));
    var _S1126 : f32 = maskingG1(_S1125, n_i_11, 1.0f, alpha_8, frame_6);
    var _S1127 : vec3<f32> = reflectBSDF(_S1126, w_17);
    var _S1128 : f32 = reflectPDF(pdf_h_3, w_17);
    return SampleBSDF_x24init_0(_S1125, _S1127, random_state_13, false, u32(2), _S1128);
}

fn sampleBSDF( in_dir_10 : vec3<f32>,  n_9 : vec3<f32>,  material_24 : Material,  eta_i_8 : f32,  eta_o_7 : f32,  facets_4 : Facets,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var _S1129 : vec3<f32> = ((-(in_dir_10)));
    var _S1130 : f32 = dot(n_9, _S1129);
    var _S1131 : f32 = (sign((_S1130)));
    var n_i_12 : vec3<f32> = n_9 * vec3<f32>(_S1131);
    var _S1132 : f32 = abs(_S1130);
    var _S1133 : f32 = material_24.roughness;
    var _S1134 : f32 = _S1133 * _S1133;
    var _S1135 : AnisotropicFrame = anisotropicFrame(material_24, n_i_12);
    var _S1136 : SheenProfile = sheenProfile(_S1129, n_i_12, material_24);
    var _S1137 : CoatFrame = coatFrame(material_24, n_i_12);
    var _S1138 : vec3<f32> = coatSeries(_S1137, material_24);
    var _S1139 : Weights = lobeWeights(in_dir_10, _S1129, n_i_12, facets_4.h, facets_4.coat_h, facets_4.h, facets_4.coat_h, _S1135, _S1136, _S1137, _S1138, material_24, eta_i_8, eta_o_7);
    var _S1140 : Random = draw(random_init_0, u32(2));
    var _S1141 : bool = (_S1140.value) < (_S1139.p_sheen_velvet);
    if(_S1141)
    {
        var _S1142 : SampleBSDF = sheenVelvetSample(_S1129, n_i_12, _S1132, material_24, _S1139, _S1140.state);
        return _S1142;
    }
    var _S1143 : f32 = _S1140.value - _S1139.p_sheen_velvet;
    var _S1144 : bool = _S1143 < (_S1139.p_coat);
    if(_S1144)
    {
        var _S1145 : SampleBSDF = coatSample(in_dir_10, _S1129, facets_4.coat_h, _S1137, _S1139, _S1140.state);
        return _S1145;
    }
    var _S1146 : f32 = _S1143 - _S1139.p_coat;
    var _S1147 : bool = _S1146 < (_S1139.p_diffuse);
    if(_S1147)
    {
        var _S1148 : SampleBSDF = diffuseSample(_S1146, n_i_12, _S1132, material_24, _S1139, _S1140.state);
        return _S1148;
    }
    var _S1149 : f32 = vndfPDF(_S1129, facets_4.h, n_i_12, _S1132, _S1134, _S1135, _S1139.v_dot_h);
    var _S1150 : bool = _S1146 < (_S1139.p_diffuse + _S1139.p_refract);
    if(_S1150)
    {
        var _S1151 : SampleBSDF = refractSample(facets_4.h, n_i_12, _S1134, _S1135, material_24, _S1139, _S1149, eta_i_8, eta_o_7, _S1140.state);
        return _S1151;
    }
    var _S1152 : SampleBSDF = reflectSample(in_dir_10, facets_4.h, n_i_12, _S1134, _S1135, _S1139, _S1149, _S1140.state);
    return _S1152;
}

fn refractedHalf( in_dir_11 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_10 : vec3<f32>,  eta_i_9 : f32,  eta_o_8 : f32) -> vec3<f32>
{
    var _S1153 : vec3<f32> = ((-(in_dir_11)));
    var _S1154 : vec3<f32> = ((-(vec3<f32>(eta_i_9) * _S1153 + vec3<f32>(eta_o_8) * out_dir_2)));
    var _S1155 : vec3<f32> = (normalize((_S1154)));
    var _S1156 : f32 = (sign((dot(n_10, _S1153))));
    var _S1157 : f32 = (sign((dot(_S1154, n_10 * vec3<f32>(_S1156)))));
    return _S1155 * vec3<f32>(_S1157);
}

fn escapeWeight_0( pdf_4 : f32,  dir_13 : vec3<f32>) -> f32
{
    var _S1158 : bool = pdf_4 <= 0.0f;
    var _S1159 : bool;
    if(_S1158)
    {
        _S1159 = true;
    }
    else
    {
        var _S1160 : bool = environmentMapped_0();
        _S1159 = !_S1160;
    }
    if(_S1159)
    {
        return 1.0f;
    }
    var _S1161 : f32 = environmentPdf_0(dir_13);
    return pdf_4 / (pdf_4 + _S1161);
}

fn suffixWithin( counts_2 : u32,  suffix_0 : u32,  limits_1 : u32) -> bool
{
    var _S1162 : u32 = (insertBits((suffix_0), (u32(0)), (u32(24)), (u32(5))));
    var _S1163 : u32 = ((limits_1 | (u32(545392672)))) - ((counts_2 & (u32(3749574623)))) - _S1162;
    var _S1164 : u32 = (extractBits((counts_2), (u32(24)), (u32(5))));
    var _S1165 : u32 = (extractBits((suffix_0), (u32(24)), (u32(5))));
    var _S1166 : bool = _S1164 == _S1165;
    var _S1167 : bool;
    if(_S1166)
    {
        _S1167 = ((_S1163 & (u32(545392672)))) == u32(545392672);
    }
    else
    {
        _S1167 = false;
    }
    return _S1167;
}

fn bounceKind( lobe_4 : u32,  through_2 : bool) -> u32
{
    var _S1168 : bool = lobe_4 == u32(0);
    var _S1169 : bool;
    if(_S1168)
    {
        _S1169 = true;
    }
    else
    {
        _S1169 = lobe_4 == u32(4);
    }
    if(_S1169)
    {
        _S1169 = true;
    }
    else
    {
        _S1169 = lobe_4 == u32(6);
    }
    var _S1170 : u32 = select(u32(6), u32(0), _S1169);
    var _S1171 : bool = lobe_4 == u32(1);
    if(_S1171)
    {
        _S1169 = true;
    }
    else
    {
        _S1169 = through_2;
    }
    var _S1172 : u32 = select(_S1170, u32(12), _S1169);
    return _S1172;
}

fn counted( counts_3 : u32,  kind_0 : u32) -> u32
{
    var _S1173 : u32 = (u32(1) << (kind_0));
    var _S1174 : u32 = (extractBits((counts_3), (kind_0), (u32(5))));
    var _S1175 : bool = _S1174 < u32(31);
    var _S1176 : u32 = select(u32(0), _S1173, _S1175);
    return counts_3 + _S1176;
}

fn taken( counts_4 : u32,  kind_1 : u32) -> u32
{
    var _S1177 : u32 = counted((counts_4 & (u32(3749574623))), kind_1);
    return (_S1177 | (((u32(32) << (kind_1)))));
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S1178 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S1178.x, max(_S1178.y, _S1178.z)), 0.0f, 1.0f);
}

fn environment_0( dir_14 : vec3<f32>,  depth_3 : u32,  lobe_5 : u32) -> vec3<f32>
{
    var _S1179 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S1180 : bool = (all((_S1179 > vec2<u32>(u32(1)))));
    if(_S1180)
    {
        var _S1181 : vec3<f32> = (env_map_sample((dir_14)));
        return _S1181;
    }
    var _S1182 : vec3<f32> = (uniforms_float.ambient);
    return _S1182;
}

fn escape_0( r_5 : Reservoir,  replay_0 : bool,  stop_0 : u32,  rc_1 : u32,  end_1 : u32,  end_type_1 : u32,  scale_1 : f32,  strata_0 : u32,  chain_0 : Reservoir,  chain_throughput_0 : vec3<f32>,  b_4 : u32,  ray_2 : Ray,  throughput_2 : vec3<f32>,  density_2 : f32,  prev_0 : Vertex,  nee_vertex_0 : NEEVertex,  sky_pdf_0 : f32,  spectral_weight_0 : vec3<f32>,  wavelength_8 : f32,  counts_5 : u32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S1183 : Shift = Shift_x24init_0(vec3<f32>(0.0f), 0.0f);
    var _S1184 : bool = !nee_vertex_0.none;
    var _S1185 : f32 = select(0.0f, sky_pdf_0, _S1184);
    var _S1186 : f32 = escapeWeight_0(_S1185, ray_2.unit_direction);
    var _S1187 : bool = ((false));
    var _S1188 : vec3<f32> = environment_0(ray_2.unit_direction, b_4, ((prev_0.lobe) | (select(u32(0), u32(8), _S1187))));
    var _S1189 : vec3<f32> = pathColor(throughput_2 * _S1188, spectral_weight_0, wavelength_8);
    if(replay_0)
    {
        var _S1190 : bool = b_4 == stop_0;
        var _S1191 : bool;
        if(_S1190)
        {
            _S1191 = rc_1 == u32(3);
        }
        else
        {
            _S1191 = false;
        }
        if(_S1191)
        {
            return Shift_x24init_0(_S1189 * vec3<f32>(_S1186) / vec3<f32>(r_5.jac), density_2 / r_5.jac);
        }
        var _S1192 : bool = rc_1 == u32(0);
        if(_S1192)
        {
            _S1191 = end_type_1 == u32(3);
        }
        else
        {
            _S1191 = false;
        }
        if(_S1191)
        {
            _S1191 = b_4 == end_1;
        }
        else
        {
            _S1191 = false;
        }
        if(_S1191)
        {
            _S1191 = !prev_0.rough;
        }
        else
        {
            _S1191 = false;
        }
        if(_S1191)
        {
            return Shift_x24init_0(_S1189 * vec3<f32>(_S1186), 1.0f);
        }
        return _S1183;
    }
    var candidate_2 : Reservoir = chain_0;
    var _S1193 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
    var _S1194 : bool = _S1193 == u32(1);
    if(_S1194)
    {
        var _S1195 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
        var _S1196 : bool = _S1195 == b_4;
        var _S1197 : f32 = select(_S1186, 1.0f, _S1196);
        var _S1198 : vec3<f32> = safeDivide(_S1189 * vec3<f32>(_S1197), chain_throughput_0);
        candidate_2.radiance = _S1198;
        var _S1199 : u32 = suffixBounces(counts_5, chain_0.bounces, true);
        candidate_2.bounces = _S1199;
    }
    else
    {
        if(prev_0.rough)
        {
            var _S1200 : u32 = (insertBits((strata_0), (b_4 + u32(1)), (u32(5)), (u32(5))));
            var _S1201 : u32 = (insertBits((_S1200), (u32(3)), (u32(10)), (u32(2))));
            var _S1202 : u32 = (insertBits((_S1201), (prev_0.lobe), (u32(15)), (u32(3))));
            var _S1203 : u32 = select(u32(0), u32(1), prev_0.inside);
            var _S1204 : u32 = (insertBits((_S1202), (_S1203), (u32(22)), (u32(1))));
            candidate_2.path = _S1204;
            candidate_2.jac = prev_0.pdf;
            candidate_2.dir = ray_2.unit_direction;
        }
    }
    var _S1205 : vec3<f32> = _S1189 * vec3<f32>(_S1186);
    var _S1206 : Reservoir = withEnd(candidate_2, u32(3), b_4, _S1205);
    offer(&((*sel_1)), _S1206, _S1205 * vec3<f32>(scale_1) / vec3<f32>(density_2));
    return _S1183;
}

fn walkPaths_0( first_3 : Domain,  first_r_0 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_2 : ptr<function, Selection>) -> Shift
{
    var _S1207 : vec3<f32> = vec3<f32>(0.0f);
    var _S1208 : Shift = Shift_x24init_0(_S1207, 0.0f);
    var _S1209 : u32 = (extractBits((first_r_0.path), (u32(0)), (u32(5))));
    var _S1210 : u32 = (extractBits((first_r_0.path), (u32(5)), (u32(5))));
    var _S1211 : u32 = (extractBits((first_r_0.path), (u32(10)), (u32(2))));
    var _S1212 : u32 = (extractBits((first_r_0.path), (u32(12)), (u32(3))));
    var _S1213 : u32 = _S1210 - u32(1);
    var _S1214 : bool = _S1212 == u32(3);
    var _S1215 : u32 = select(u32(0), u32(1), _S1214);
    var _S1216 : u32 = _S1209 + _S1215;
    var _S1217 : bool = _S1211 == u32(0);
    var _S1218 : u32 = select(_S1213, _S1216, _S1217);
    var _S1219 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((first_r_0.rc.zw))), first_r_0.rc.x, first_r_0.rc.y, u32(0), 0.0f);
    var _S1220 : vec3<f32> = (normalize((first_3.x1 - first_3.x0)));
    var _S1221 : Ray = Ray_x24init_0(first_3.x1, _S1220);
    var ray_3 : Ray = _S1221;
    var hit_2 : Hit = first_3.hit;
    var weight_2 : vec3<f32> = vec3<f32>(1.0f);
    var _S1222 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S1207, _S1207, _S1207);
    var nee_vertex_1 : NEEVertex = _S1222;
    var _S1223 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_1 : Vertex = _S1223;
    var _S1224 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1207, 0.0f, vec4<u32>(u32(0)), _S1207, _S1207, u32(0));
    var chain_1 : Reservoir = _S1224;
    chain_1.seed = first_r_0.seed;
    var _S1225 : u32 = (extractBits((first_r_0.path), (u32(24)), (u32(8))));
    var strata_1 : u32 = (insertBits((u32(0)), (_S1225), (u32(24)), (u32(8))));
    chain_1.path = strata_1;
    var _S1226 : u32 = (uniforms_uint.max_bounces);
    var _S1227 : bool = !(*sel_2).sums;
    var last_b_0 : u32;
    if(_S1227)
    {
        var _S1228 : u32 = min(_S1226, u32(30));
        last_b_0 = _S1228;
    }
    else
    {
        last_b_0 = _S1226;
    }
    var _S1229 : u32 = HookScene_bounceLimits_0();
    var _S1230 : u32 = (extractBits((_S1229), (u32(24)), (u32(5))));
    var _S1231 : bool = _S1230 > u32(0);
    var limits_2 : u32;
    if(_S1231)
    {
        var limits_3 : u32 = _S1229 - u32(16777216);
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1229;
    }
    var raster_1 : vec2<f32> = first_3.raster;
    var viewed_0 : bool = true;
    var b_5 : u32 = u32(0);
    var wavelength_9 : f32 = 0.0f;
    var throughput_3 : vec3<f32> = weight_2;
    var threshold_0 : f32 = 0.0f;
    var scatter_in_0 : vec3<f32> = _S1207;
    var extinction_in_0 : vec3<f32> = _S1207;
    var counts_6 : u32 = u32(0);
    var spectral_weight_1 : vec3<f32> = weight_2;
    var density_3 : f32 = 1.0f;
    var is_inside_4 : bool = false;
    var chain_throughput_1 : vec3<f32> = _S1207;
    var reconnection_0 : vec3<f32> = _S1207;
    var sky_pdf_1 : f32 = 0.0f;
    loop
    {
        var _S1232 : vec2<f32> = vec2<f32>(-1.0f);
        var _S1233 : bool = ((true));
        var _S1234 : bool;
        if(_S1233)
        {
            _S1234 = (hit_2.is_point_light) == u32(1);
        }
        else
        {
            _S1234 = false;
        }
        var _S1235 : bool;
        if(replay_1)
        {
            _S1235 = b_5 == _S1209;
        }
        else
        {
            _S1235 = false;
        }
        var _S1236 : bool;
        if(_S1235)
        {
            var _S1237 : bool = _S1212 == u32(1);
            if(_S1237)
            {
                _S1236 = true;
            }
            else
            {
                _S1236 = _S1212 == u32(2);
            }
            var _S1238 : u32 = select(u32(0), u32(1), _S1236);
            _S1236 = _S1209 > (last_b_0 + _S1238);
        }
        else
        {
            _S1236 = false;
        }
        if(_S1236)
        {
            return _S1208;
        }
        var _S1239 : bool;
        if(replay_1)
        {
            _S1239 = _S1211 == u32(1);
        }
        else
        {
            _S1239 = false;
        }
        var _S1240 : bool;
        if(_S1239)
        {
            _S1240 = b_5 == _S1210;
        }
        else
        {
            _S1240 = false;
        }
        var _S1241 : bool;
        if(_S1240)
        {
            var _S1242 : bool = (hit_2.instance_index) != (_S1219.instance_index);
            if(_S1242)
            {
                _S1241 = true;
            }
            else
            {
                _S1241 = (hit_2.triangle_index) != (_S1219.triangle_index);
            }
        }
        else
        {
            _S1241 = false;
        }
        if(_S1241)
        {
            return _S1208;
        }
        var _S1243 : Surface = (Surface());
        var _S1244 : bool = !_S1234;
        var scatter_0 : bool;
        var is_inside_5 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_4 : vec3<f32>;
        var surface_7 : Surface;
        if(_S1244)
        {
            var _S1245 : u32 = noiseAddress(first_r_0.seed, b_5);
            var _S1246 : Surface = (surfaceAt((hit_2), (ray_3.origin), (_S1245)));
            var _S1247 : bool = (_S1246.material.transmission) > 0.0f;
            if(_S1247)
            {
                var _S1248 : bool = arrivesBehind_0(ray_3.unit_direction, _S1246.geometry_n);
                scatter_0 = _S1248;
            }
            else
            {
                scatter_0 = false;
            }
            var surface_8 : Surface = facingRay_0(_S1246, ray_3.unit_direction);
            if(scatter_0)
            {
                var _S1249 : f32 = hit_2.distance;
                var _S1250 : f32 = upsample(surface_8.material.absorption, wavelength_9);
                var _S1251 : vec3<f32> = vec3<f32>(_S1250);
                var _S1252 : bool = wavelength_9 > 0.0f;
                var _S1253 : vec3<f32> = select(surface_8.material.absorption, _S1251, _S1252);
                var _S1254 : vec3<f32> = beerLambert(_S1249, _S1253);
                var _S1255 : vec3<f32> = throughput_3 * _S1254;
                front_n_0 = _S1255;
            }
            else
            {
                front_n_0 = throughput_3;
            }
            var _S1256 : bool = !surface_8.skip;
            var geometry_density_1 : f32 = abs(dot(surface_8.geometry_n, ray_3.unit_direction)) / (hit_2.distance * hit_2.distance);
            var _S1257 : bool = b_5 == u32(0);
            if(_S1257)
            {
                var _S1258 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1258;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S1259 : bool = scatter_0;
            var _S1260 : vec3<f32> = front_n_0;
            var _S1261 : f32 = geometry_density_0;
            scatter_0 = _S1256;
            geometry_density_0 = geometry_density_1;
            front_n_0 = _S1246.smooth_n;
            threshold_0 = _S1261;
            surface_7 = surface_8;
            throughput_4 = _S1260;
            is_inside_5 = _S1259;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            front_n_0 = _S1207;
            surface_7 = _S1243;
            throughput_4 = throughput_3;
            is_inside_5 = is_inside_4;
        }
        var _S1262 : bool;
        if(scatter_0)
        {
            _S1262 = prev_1.rough;
        }
        else
        {
            _S1262 = false;
        }
        var _S1263 : bool;
        if(_S1262)
        {
            _S1263 = (prev_1.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1263 = false;
        }
        var _S1264 : Surface = surface_7;
        var _S1265 : f32 = dot(surface_7.smooth_n, (vec3<f32>(0) - ray_3.unit_direction));
        var _S1266 : bool = ((true));
        var _S1267 : bool;
        if(_S1266)
        {
            _S1267 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1267 = false;
        }
        var _S1268 : bool;
        if(_S1267)
        {
            _S1268 = scatter_0;
        }
        else
        {
            _S1268 = false;
        }
        var _S1269 : bool;
        if(_S1268)
        {
            var _S1270 : bool = dispersive(surface_7.material);
            _S1269 = _S1270;
        }
        else
        {
            _S1269 = false;
        }
        var throughput_5 : vec3<f32>;
        if(_S1269)
        {
            var _S1271 : u32 = stream(first_r_0.seed, u32(512));
            var _S1272 : Random = pcg(_S1271);
            var _S1273 : u32 = (extractBits((first_r_0.path), (u32(25)), (u32(7))));
            var _S1274 : f32 = (f32(_S1273) + _S1272.value) / 128.0f;
            var _S1275 : u32 = (extractBits((first_r_0.path), (u32(24)), (u32(1))));
            var _S1276 : bool = _S1275 == u32(1);
            var _S1277 : f32 = select(_S1272.value, _S1274, _S1276);
            var _S1278 : vec2<f32> = sampleWavelength(_S1277);
            var wavelength_10 : f32 = _S1278.x;
            var _S1279 : vec3<f32> = wavelengthWeights(wavelength_10);
            var _S1280 : vec3<f32> = _S1279 / vec3<f32>(_S1278.y);
            var _S1281 : f32 = upsample(throughput_4, wavelength_10);
            var _S1282 : vec3<f32> = vec3<f32>(_S1281);
            var _S1283 : f32 = upsample(scatter_in_0, wavelength_10);
            var _S1284 : vec3<f32> = vec3<f32>(_S1283);
            var _S1285 : f32 = upsample(extinction_in_0, wavelength_10);
            var _S1286 : vec3<f32> = vec3<f32>(_S1285);
            wavelength_9 = wavelength_10;
            throughput_5 = _S1282;
            spectral_weight_1 = _S1280;
            extinction_in_0 = _S1286;
            scatter_in_0 = _S1284;
        }
        else
        {
            throughput_5 = throughput_4;
        }
        var material_25 : Material = pathMaterial(surface_7.material, wavelength_9);
        var _S1287 : bool = ((false));
        var _S1288 : bool;
        if(_S1287)
        {
            _S1288 = (dot(_S1207, _S1207)) > 0.0f;
        }
        else
        {
            _S1288 = false;
        }
        var _S1289 : bool;
        if(_S1288)
        {
            _S1289 = true;
        }
        else
        {
            var _S1290 : bool = isTranslucent_0(material_25);
            _S1289 = _S1290;
        }
        var _S1291 : bool;
        if(_S1289)
        {
            _S1291 = true;
        }
        else
        {
            var _S1292 : bool = (material_25.transmission) > 0.0f;
            if(_S1292)
            {
                var _S1293 : u32 = (1u);
                _S1291 = _S1293 == u32(1);
            }
            else
            {
                _S1291 = false;
            }
        }
        var _S1294 : vec2<f32> = wavelengthEta(material_25, _S1265, wavelength_9);
        var facets_5 : Facets;
        if(_S1288)
        {
            var _S1295 : Facets = Facets_x24init_0(_S1207, _S1207);
            facets_5 = _S1295;
        }
        else
        {
            var _S1296 : Facets = drawFacets(ray_3.unit_direction, _S1264.smooth_n, material_25, surface_7.random_state);
            facets_5 = _S1296;
        }
        var _S1297 : bool = b_5 <= last_b_0;
        var _S1298 : bool;
        if(_S1297)
        {
            var _S1299 : bool = withinLimits(counts_6, limits_2);
            _S1298 = _S1299;
        }
        else
        {
            _S1298 = false;
        }
        var _S1300 : bool = !_S1298;
        var _S1301 : bool;
        if(_S1300)
        {
            _S1301 = b_5 < u32(30);
        }
        else
        {
            _S1301 = false;
        }
        var _S1302 : bool;
        if(_S1301)
        {
            var _S1303 : u32 = (extractBits((counts_6), (u32(24)), (u32(5))));
            var _S1304 : u32 = (extractBits((limits_2), (u32(24)), (u32(5))));
            _S1302 = _S1303 <= _S1304;
        }
        else
        {
            _S1302 = false;
        }
        var nee_0 : bool;
        if(scatter_0)
        {
            nee_0 = _S1298;
        }
        else
        {
            nee_0 = false;
        }
        var nee_1 : bool;
        if(nee_0)
        {
            var _S1305 : bool = neeDecision(material_25, _S1265, _S1294.x, _S1294.y);
            nee_1 = _S1305;
        }
        else
        {
            nee_1 = nee_0;
        }
        var _S1306 : vec3<f32> = emitted_0(material_25.emissive, ray_3.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S1234)
        {
            var _S1307 : u32 = arrivalLobe_0(b_5, prev_1.lobe);
            var _S1308 : vec3<f32> = (calculatePointLightContrib((hit_2.instance_index)));
            emission_0 = _S1308;
        }
        else
        {
            emission_0 = _S1306;
        }
        var _S1309 : bool = !replay_1;
        var _S1310 : bool;
        if(_S1309)
        {
            _S1310 = true;
        }
        else
        {
            _S1310 = b_5 >= _S1218;
        }
        var _S1311 : bool;
        if(_S1310)
        {
            var _S1312 : f32 = rgb_to_greyscale(emission_0);
            _S1311 = _S1312 > 0.0f;
        }
        else
        {
            _S1311 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S1311)
        {
            var _S1313 : f32 = emissionWeight_0(nee_vertex_1, hit_2, ray_3.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S1313);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S1314 : bool;
        if(replay_1)
        {
            _S1314 = _S1211 == u32(1);
        }
        else
        {
            _S1314 = false;
        }
        var _S1315 : bool;
        if(_S1314)
        {
            _S1315 = b_5 > _S1210;
        }
        else
        {
            _S1315 = false;
        }
        var _S1316 : bool;
        if(_S1315)
        {
            _S1316 = b_5 == _S1209;
        }
        else
        {
            _S1316 = false;
        }
        var _S1317 : bool;
        if(_S1316)
        {
            var _S1318 : bool = _S1212 == u32(1);
            if(_S1318)
            {
                _S1317 = true;
            }
            else
            {
                _S1317 = _S1212 == u32(2);
            }
        }
        else
        {
            _S1317 = false;
        }
        if(_S1317)
        {
            var _S1319 : bool = _S1234 != (_S1212 == u32(2));
            if(_S1319)
            {
                return _S1208;
            }
            var _S1320 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1320 / vec3<f32>(first_r_0.jac), density_3 / first_r_0.jac);
        }
        var _S1321 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
        var _S1322 : bool = _S1321 == u32(1);
        var here_0 : Reservoir = chain_1;
        var _S1323 : u32 = (insertBits((strata_1), (b_5), (u32(5)), (u32(5))));
        var _S1324 : u32 = (insertBits((_S1323), (u32(1)), (u32(10)), (u32(2))));
        var _S1325 : u32 = (insertBits((_S1324), (prev_1.lobe), (u32(15)), (u32(3))));
        var _S1326 : bool = prev_1.inside;
        var _S1327 : u32 = select(u32(0), u32(1), _S1326);
        var _S1328 : u32 = (insertBits((_S1325), (_S1327), (u32(22)), (u32(1))));
        here_0.path = _S1328;
        var _S1329 : u32 = here_0.path;
        var _S1330 : bool = wavelength_9 > 0.0f;
        var _S1331 : u32 = select(u32(0), u32(1), _S1330);
        var _S1332 : u32 = (insertBits((_S1329), (_S1331), (u32(23)), (u32(1))));
        here_0.path = _S1332;
        var _S1333 : f32 = prev_1.pdf * geometry_density_0;
        here_0.jac = _S1333;
        var _S1334 : vec4<u32> = vec4<u32>(hit_2.instance_index, hit_2.triangle_index, (bitcast<vec2<u32>>((hit_2.uv))));
        here_0.rc = _S1334;
        var _S1335 : bool;
        if(replay_1)
        {
            _S1335 = _S1211 == u32(1);
        }
        else
        {
            _S1335 = false;
        }
        var _S1336 : bool;
        if(_S1335)
        {
            _S1336 = b_5 == _S1210;
        }
        else
        {
            _S1336 = false;
        }
        var _S1337 : bool = b_5 == _S1218;
        var _S1338 : bool;
        if(_S1337)
        {
            var _S1339 : bool = !scatter_0;
            if(_S1339)
            {
                _S1338 = true;
            }
            else
            {
                var _S1340 : bool = _S1211 != u32(1);
                if(_S1340)
                {
                    _S1338 = _S1211 != u32(3);
                }
                else
                {
                    _S1338 = false;
                }
            }
        }
        else
        {
            _S1338 = false;
        }
        var _S1341 : bool;
        if(_S1338)
        {
            _S1341 = _S1211 == u32(2);
        }
        else
        {
            _S1341 = false;
        }
        var _S1342 : bool;
        if(_S1341)
        {
            _S1342 = !_S1263;
        }
        else
        {
            _S1342 = false;
        }
        var _S1343 : bool;
        if(_S1342)
        {
            _S1343 = _S1212 != u32(4);
        }
        else
        {
            _S1343 = false;
        }
        var _S1344 : bool = _S1210 == _S1209;
        var _S1345 : bool;
        if(_S1344)
        {
            _S1345 = _S1212 == u32(0);
        }
        else
        {
            _S1345 = false;
        }
        var _S1346 : bool;
        if(_S1345)
        {
            _S1346 = (hit_2.instance_index) == (_S1219.instance_index);
        }
        else
        {
            _S1346 = false;
        }
        var _S1347 : bool;
        if(_S1346)
        {
            _S1347 = (hit_2.triangle_index) == (_S1219.triangle_index);
        }
        else
        {
            _S1347 = false;
        }
        var _S1348 : bool;
        if(_S1347)
        {
            _S1348 = _S1263;
        }
        else
        {
            _S1348 = false;
        }
        var _S1349 : bool = select(_S1343, _S1348, _S1336);
        var _S1350 : bool;
        if(nee_1)
        {
            _S1350 = select(scatter_0, _S1349, replay_1);
        }
        else
        {
            _S1350 = false;
        }
        var _S1351 : TreeSample = TreeSample_x24init_0(_S1207, _S1207, 0.0f, u32(0));
        var _S1352 : vec2<u32> = vec2<u32>(u32(0));
        var _S1353 : vec2<f32> = vec2<f32>(0.0f);
        var _S1354 : Hit = Hit_x24init_0(_S1353, u32(4294967295), u32(0), u32(0), 0.0f);
        var _S1355 : ShadowContext = ShadowContext_x24init_0(_S1207, _S1207, _S1352, _S1207, u32(0), u32(0), false, 0.0f, 0.0f, _S1354, false);
        var _S1356 : bool;
        if(nee_1)
        {
            _S1356 = _S1310;
        }
        else
        {
            _S1356 = false;
        }
        var context_4 : ShadowContext;
        if(_S1356)
        {
            var _S1357 : u32 = arrivalLobe_0(b_5, prev_1.lobe);
            var _S1358 : Medium = (Medium());
            var _S1359 : ShadowContext = shadowContext_0(surface_7, false, extinction_in_0, u32(4294967295), ray_3.unit_direction, b_5, _S1357, hit_2.distance, 0.0f, hit_2, _S1288, _S1358);
            context_4 = _S1359;
        }
        else
        {
            context_4 = _S1355;
        }
        var lit_0 : vec3<f32>;
        var light_3 : TreeSample;
        if(_S1350)
        {
            var _S1360 : vec3<f32> = select(_S1264.smooth_n, _S1207, _S1288);
            var _S1361 : Surface = surface_7;
            var _S1362 : u32 = noiseAddress(first_r_0.seed, b_5);
            var _S1363 : TreeSample = sampleLightTree_0(ray_3.origin, _S1360, surface_7.geometry_n, surface_7.geometry_offset, _S1291, _S1362, context_4);
            var _S1364 : bool = (any(((_S1363.radiance) != _S1207)));
            if(_S1364)
            {
                var _S1365 : bool = b_5 < last_b_0;
                if(_S1288)
                {
                    var _S1366 : vec3<f32> = hairLight_0(surface_7, ray_3.unit_direction, _S1363, _S1365);
                    lit_0 = _S1366;
                }
                else
                {
                    var _S1367 : vec3<f32> = lightBSDF_0(ray_3.unit_direction, _S1363, _S1264.smooth_n, _S1361.geometry_n, material_25, _S1294.x, _S1294.y, _S1365, facets_5);
                    lit_0 = _S1367;
                }
            }
            else
            {
                lit_0 = _S1207;
            }
            light_3 = _S1363;
        }
        else
        {
            light_3 = _S1351;
            lit_0 = _S1207;
        }
        var _S1368 : bool;
        var _S1369 : bool;
        var refracted_7 : bool;
        var wrong_side_0 : bool;
        var _S1370 : bool;
        var density_4 : f32;
        var throughput_6 : vec3<f32>;
        if(_S1336)
        {
            var _S1371 : bool = !_S1263;
            if(_S1371)
            {
                return _S1208;
            }
            var _S1372 : u32 = (extractBits((first_r_0.path), (u32(23)), (u32(1))));
            var _S1373 : bool = _S1330 != (_S1372 == u32(1));
            if(_S1373)
            {
                return _S1208;
            }
            var throughput_7 : vec3<f32> = throughput_5 * vec3<f32>(geometry_density_0);
            var density_5 : f32 = density_3 * geometry_density_0;
            if(_S1344)
            {
                _S1368 = _S1212 == u32(1);
            }
            else
            {
                _S1368 = false;
            }
            if(_S1368)
            {
                var _S1374 : vec3<f32> = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1374 / vec3<f32>(first_r_0.jac), density_5 / first_r_0.jac);
            }
            if(_S1344)
            {
                _S1369 = _S1212 == u32(0);
            }
            else
            {
                _S1369 = false;
            }
            if(_S1369)
            {
                var _S1375 : bool = !nee_1;
                if(_S1375)
                {
                    viewed_0 = true;
                }
                else
                {
                    var _S1376 : f32 = rgb_to_greyscale(light_3.radiance);
                    viewed_0 = !(_S1376 > 0.0f);
                }
                if(viewed_0)
                {
                    return _S1208;
                }
                var _S1377 : vec3<f32> = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1377 / vec3<f32>(first_r_0.jac), density_5 / first_r_0.jac);
            }
            if(_S1344)
            {
                refracted_7 = _S1212 == u32(4);
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                var _S1378 : bool = !nee_1;
                if(_S1378)
                {
                    return _S1208;
                }
                if(_S1288)
                {
                    var _S1379 : Facets = drawFacets(ray_3.unit_direction, _S1264.smooth_n, material_25, surface_7.random_state);
                    facets_5 = _S1379;
                }
                var _S1380 : bool = ((false));
                if(_S1380)
                {
                    var _S1381 : f32 = environmentPdf_0(first_r_0.dir);
                    var terms_3 : array<vec3<f32>, i32(6)>;
                    var pdfs_5 : array<f32, i32(6)>;
                    var _S1382 : vec3<f32> = skyLobes_0(ray_3.unit_direction, first_r_0.dir, surface_7, material_25, _S1294, is_inside_5, facets_5, _S1381, b_5 < last_b_0, &(terms_3), &(pdfs_5));
                    var _S1383 : vec3<f32> = skyColor_0(first_r_0.dir, terms_3, pdfs_5, b_5 + u32(1));
                    var _S1384 : vec3<f32> = pathColor(throughput_7 * (_S1383 * first_r_0.radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1384 / vec3<f32>(first_r_0.jac), density_5 / first_r_0.jac);
                }
                var _S1385 : f32 = environmentPdf_0(first_r_0.dir);
                var terms_4 : array<vec3<f32>, i32(6)>;
                var pdfs_6 : array<f32, i32(6)>;
                var _S1386 : vec3<f32> = skyLobes_0(ray_3.unit_direction, first_r_0.dir, surface_7, material_25, _S1294, is_inside_5, facets_5, _S1385, b_5 < last_b_0, &(terms_4), &(pdfs_6));
                var _S1387 : vec3<f32> = pathColor(throughput_7 * _S1386 * first_r_0.radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1387 / vec3<f32>(first_r_0.jac), density_5 / first_r_0.jac);
            }
            var _S1388 : u32 = (extractBits((first_r_0.path), (u32(21)), (u32(1))));
            var _S1389 : bool = nee_1 != (_S1388 == u32(1));
            if(_S1389)
            {
                return _S1208;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1368 = _S1337;
            }
            else
            {
                _S1368 = false;
            }
            if(_S1368)
            {
                var _S1390 : bool = !scatter_0;
                if(_S1390)
                {
                    _S1369 = true;
                }
                else
                {
                    var _S1391 : bool = _S1211 != u32(1);
                    if(_S1391)
                    {
                        _S1369 = _S1211 != u32(3);
                    }
                    else
                    {
                        _S1369 = false;
                    }
                }
            }
            else
            {
                _S1369 = false;
            }
            if(_S1369)
            {
                var _S1392 : bool = _S1211 == u32(2);
                if(_S1392)
                {
                    viewed_0 = nee_1;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = !_S1263;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = _S1212 == u32(4);
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    if(_S1288)
                    {
                        return _S1208;
                    }
                    var _S1393 : u32 = noiseAddress(first_r_0.seed, b_5);
                    var _S1394 : SkySample = sampleSky_0(ray_3, surface_7, wavelength_9, _S1294, is_inside_5, _S1393, facets_5, b_5 < last_b_0, context_4);
                    var _S1395 : vec3<f32> = pathColor(throughput_5 * _S1394.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1395, 1.0f);
                }
                if(_S1392)
                {
                    viewed_0 = nee_1;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = !_S1263;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    var _S1396 : f32 = rgb_to_greyscale(light_3.radiance);
                    var _S1397 : bool = !(_S1396 > 0.0f);
                    if(_S1397)
                    {
                        return _S1208;
                    }
                    var _S1398 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1398, 1.0f);
                }
                if(_S1217)
                {
                    viewed_0 = _S1212 == u32(2);
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = _S1234;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    var _S1399 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1399, 1.0f);
                }
                if(_S1217)
                {
                    viewed_0 = _S1212 == u32(1);
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = scatter_0;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    viewed_0 = !_S1263;
                }
                else
                {
                    viewed_0 = false;
                }
                if(viewed_0)
                {
                    var _S1400 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1400, 1.0f);
                }
                return _S1208;
            }
            else
            {
                if(_S1309)
                {
                    refracted_7 = scatter_0;
                }
                else
                {
                    refracted_7 = false;
                }
                if(refracted_7)
                {
                    var _S1401 : bool = b_5 > u32(0);
                    if(_S1401)
                    {
                        var candidate_3 : Reservoir = chain_1;
                        if(_S1322)
                        {
                            var _S1402 : vec3<f32> = safeDivide(throughput_5 * emission_1, chain_throughput_1);
                            candidate_3.radiance = _S1402;
                        }
                        else
                        {
                            if(_S1263)
                            {
                                candidate_3 = here_0;
                            }
                        }
                        var _S1403 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                        var _S1404 : Reservoir = withEnd(candidate_3, u32(1), b_5, _S1403);
                        offer(&((*sel_2)), _S1404, _S1403 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    else
                    {
                        var _S1405 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                        var _S1406 : vec3<f32> = (*sel_2).glow + _S1405;
                        (*sel_2).glow = _S1406;
                    }
                    if(nee_1)
                    {
                        var _S1407 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                        var candidate_4 : Reservoir = chain_1;
                        if(_S1322)
                        {
                            var _S1408 : vec3<f32> = safeDivide(_S1407, chain_throughput_1);
                            candidate_4.radiance = _S1408;
                            var _S1409 : u32 = suffixBounces(counts_6, chain_1.bounces, false);
                            candidate_4.bounces = _S1409;
                        }
                        else
                        {
                            if(_S1263)
                            {
                                candidate_4 = here_0;
                                var _S1410 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S1410;
                                candidate_4.dir = light_3.dir;
                                candidate_4.radiance = light_3.radiance;
                            }
                            else
                            {
                                var _S1411 : u32 = (insertBits((strata_1), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1412 : u32 = (insertBits((_S1411), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S1412;
                            }
                        }
                        var _S1413 : Reservoir = withEnd(candidate_4, u32(0), b_5, _S1407);
                        offer(&((*sel_2)), _S1413, _S1407 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(nee_1)
                    {
                        wrong_side_0 = !_S1288;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1414 : bool = environmentMapped_0();
                        _S1370 = _S1414;
                    }
                    else
                    {
                        _S1370 = false;
                    }
                    if(_S1370)
                    {
                        var _S1415 : u32 = noiseAddress(first_r_0.seed, b_5);
                        var _S1416 : SkySample = sampleSky_0(ray_3, surface_7, wavelength_9, _S1294, is_inside_5, _S1415, facets_5, b_5 < last_b_0, context_4);
                        var _S1417 : vec3<f32> = pathColor(throughput_5 * _S1416.color, spectral_weight_1, wavelength_9);
                        var candidate_5 : Reservoir = chain_1;
                        if(_S1322)
                        {
                            var _S1418 : vec3<f32> = safeDivide(_S1417, chain_throughput_1);
                            candidate_5.radiance = _S1418;
                            var _S1419 : u32 = suffixBounces(counts_6, chain_1.bounces, false);
                            candidate_5.bounces = _S1419;
                        }
                        else
                        {
                            if(_S1263)
                            {
                                candidate_5 = here_0;
                                var _S1420 : u32 = (insertBits((candidate_5.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_5.path = _S1420;
                                candidate_5.dir = _S1416.dir;
                                candidate_5.radiance = _S1416.radiance;
                            }
                            else
                            {
                                var _S1421 : u32 = (insertBits((strata_1), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1422 : u32 = (insertBits((_S1421), (u32(2)), (u32(10)), (u32(2))));
                                candidate_5.path = _S1422;
                            }
                        }
                        var _S1423 : Reservoir = withEnd(candidate_5, u32(4), b_5, _S1417);
                        offer(&((*sel_2)), _S1423, _S1417 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_3;
        }
        if(scatter_0)
        {
            if(_S1298)
            {
                _S1368 = true;
            }
            else
            {
                _S1368 = _S1302;
            }
        }
        else
        {
            _S1368 = false;
        }
        var counts_7 : u32;
        var last_0 : bool;
        var _S1424 : bool;
        var _S1425 : bool;
        var _S1426 : bool;
        var _S1427 : bool;
        var straight_0 : bool;
        var _S1428 : bool;
        var _S1429 : bool;
        var _S1430 : bool;
        var _S1431 : bool;
        var _S1432 : bool;
        var _S1433 : bool;
        var _S1434 : bool;
        var _S1435 : bool;
        var density_6 : f32;
        var survival_probability_0 : f32;
        if(_S1368)
        {
            if(replay_1)
            {
                _S1369 = _S1337;
            }
            else
            {
                _S1369 = false;
            }
            var _S1436 : u32 = (extractBits((first_r_0.path), (u32(15)), (u32(3))));
            var _S1437 : u32 = (extractBits((first_r_0.path), (u32(18)), (u32(3))));
            var _S1438 : u32 = select(_S1436, _S1437, _S1336);
            var refracted_8 : bool = _S1438 == u32(1);
            var _S1439 : SampleBSDF = SampleBSDF_x24init_0(_S1207, _S1207, u32(0), false, u32(0), 0.0f);
            var lobe_6 : SampleBSDF = _S1439;
            var lobe_index_0 : u32;
            var dir_15 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            if(_S1369)
            {
                var _S1440 : u32 = (extractBits((first_r_0.path), (u32(22)), (u32(1))));
                var _S1441 : bool = is_inside_5 != (_S1440 == u32(1));
                if(_S1441)
                {
                    return _S1208;
                }
                var _S1442 : bool = _S1211 == u32(1);
                if(_S1442)
                {
                    var _S1443 : vec3<f32> = (hitPosition((_S1219)));
                    dir_15 = _S1443;
                }
                else
                {
                    dir_15 = reconnection_0;
                }
                if(refracted_8)
                {
                    refracted_7 = true;
                }
                else
                {
                    var _S1444 : bool = isTranslucent_0(material_25);
                    if(_S1444)
                    {
                        refracted_7 = _S1438 == u32(0);
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        var _S1445 : vec3<f32> = dir_15 - ray_3.origin;
                        var _S1446 : vec3<f32> = select(first_r_0.dir, _S1445, _S1442);
                        wrong_side_0 = (dot(_S1264.smooth_n, _S1446) * _S1265) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1442)
                {
                    var _S1447 : vec3<f32> = ray_3.origin;
                    var _S1448 : Surface = surface_7;
                    var _S1449 : vec3<f32> = (vec3<f32>(0) - _S1264.smooth_n);
                    var _S1450 : bool = is_inside_5 != refracted_7;
                    var _S1451 : vec3<f32> = select(_S1264.smooth_n, _S1449, _S1450);
                    var _S1452 : vec3<f32> = (normalize((dir_15 - (_S1447 + vec3<f32>(_S1448.geometry_offset) * _S1451))));
                    reconnection_1 = _S1452;
                }
                else
                {
                    reconnection_1 = first_r_0.dir;
                }
                var _S1453 : bool = !_S1288;
                if(_S1453)
                {
                    var _S1454 : bool = wrongSide_0(is_inside_5, refracted_7, reconnection_1, surface_7.geometry_n);
                    wrong_side_0 = _S1454;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    return _S1208;
                }
                var _S1455 : vec3<f32> = dir_15;
                dir_15 = reconnection_1;
                lobe_index_0 = _S1438;
                wrong_side_0 = false;
                reconnection_1 = _S1455;
            }
            else
            {
                var _S1456 : bool = !_S1336;
                if(_S1456)
                {
                    var bsdf_sampled_0 : SampleBSDF;
                    if(_S1288)
                    {
                        var _S1457 : SampleBSDF = (SampleBSDF());
                        bsdf_sampled_0 = _S1457;
                    }
                    else
                    {
                        var _S1458 : SampleBSDF = sampleBSDF(ray_3.unit_direction, _S1264.smooth_n, material_25, _S1294.x, _S1294.y, facets_5, surface_7.random_state, _S1353);
                        bsdf_sampled_0 = _S1458;
                    }
                    if(_S1288)
                    {
                        refracted_7 = !((bsdf_sampled_0.pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        if(replay_1)
                        {
                            return _S1208;
                        }
                        break;
                    }
                    var _S1459 : bool = !_S1288;
                    if(_S1459)
                    {
                        var _S1460 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_7.geometry_n);
                        wrong_side_0 = _S1460;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1370 = (material_25.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1370 = false;
                    }
                    if(_S1370)
                    {
                        last_0 = (material_25.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        var _S1461 : f32 = _S1294.x;
                        var _S1462 : f32 = _S1294.y;
                        var _S1463 : Facets = drawFacets(bsdf_sampled_0.unit_direction, surface_7.geometry_n, material_25, bsdf_sampled_0.random_state);
                        var _S1464 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, surface_7.geometry_n, material_25, _S1461, _S1462, _S1463, bsdf_sampled_0.random_state, _S1353);
                        bsdf_sampled_0.unit_direction = _S1464.unit_direction;
                        bsdf_sampled_0.refracted = _S1464.refracted;
                        bsdf_sampled_0.throughput = _S1464.throughput;
                        bsdf_sampled_0.lobe = _S1464.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            var _S1465 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, surface_7.geometry_n))) * surface_7.geometry_n;
                            bsdf_sampled_0.unit_direction = _S1465;
                        }
                    }
                    var _S1466 : u32 = bsdf_sampled_0.lobe;
                    var _S1467 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S1468 : bool = bsdf_sampled_0.refracted;
                    lobe_6 = bsdf_sampled_0;
                    var _S1469 : f32 = bsdf_sampled_0.pdf;
                    var _S1470 : f32 = select(_S1469, 0.0f, wrong_side_0);
                    lobe_6.pdf = _S1470;
                    dir_15 = _S1467;
                    lobe_index_0 = _S1466;
                    refracted_7 = _S1468;
                }
                else
                {
                    dir_15 = first_r_0.dir;
                    lobe_index_0 = _S1438;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S1369)
            {
                _S1370 = true;
            }
            else
            {
                _S1370 = _S1336;
            }
            var throughput_8 : vec3<f32>;
            var throughput_9 : vec3<f32>;
            if(_S1370)
            {
                if(_S1288)
                {
                    var _S1471 : SampleBSDF = (SampleBSDF());
                    lobe_6 = _S1471;
                }
                else
                {
                    var _S1472 : vec3<f32> = ray_3.unit_direction;
                    var _S1473 : vec3<f32> = ((-(_S1472)));
                    var _S1474 : f32 = (sign((_S1265)));
                    var _S1475 : vec3<f32> = _S1264.smooth_n * vec3<f32>(_S1474);
                    var _S1476 : f32 = dot(_S1475, dir_15);
                    var _S1477 : f32 = material_25.roughness;
                    var _S1478 : f32 = _S1477 * _S1477;
                    var _S1479 : AnisotropicFrame = anisotropicFrame(material_25, _S1475);
                    var _S1480 : SheenProfile = sheenProfile(_S1473, _S1475, material_25);
                    var _S1481 : CoatFrame = coatFrame(material_25, _S1475);
                    var _S1482 : vec3<f32> = coatSeries(_S1481, material_25);
                    var _S1483 : vec3<f32> = reflectedHalf(_S1472, dir_15);
                    var _S1484 : bool = lobe_index_0 == u32(1);
                    if(_S1484)
                    {
                        var _S1485 : vec3<f32> = refractedHalf(_S1472, dir_15, _S1264.smooth_n, _S1294.x, _S1294.y);
                        throughput_8 = _S1485;
                    }
                    else
                    {
                        throughput_8 = _S1483;
                    }
                    var _S1486 : Facets = facets_5;
                    var _S1487 : vec3<f32> = facets_5.coat_h;
                    var _S1488 : bool = (dot(_S1487, _S1487)) > 0.0f;
                    var _S1489 : vec3<f32> = select(_S1207, _S1483, _S1488);
                    var _S1490 : f32 = _S1294.x;
                    var _S1491 : f32 = _S1294.y;
                    var _S1492 : Weights = lobeWeights(_S1472, _S1473, _S1475, facets_5.h, _S1486.coat_h, throughput_8, _S1489, _S1479, _S1480, _S1481, _S1482, material_25, _S1490, _S1491);
                    switch(lobe_index_0)
                    {
                    case u32(0):
                        {
                            var _S1493 : f32 = diffusePDF(_S1476, abs(_S1265), material_25, _S1492);
                            var _S1494 : vec3<f32> = diffuseBSDF(dir_15, _S1475, material_25, _S1492);
                            density_6 = _S1493;
                            throughput_9 = _S1494;
                        }
                    case u32(1):
                        {
                            var _S1495 : f32 = dot(dir_15, throughput_8);
                            var _S1496 : f32 = vndfPDF(_S1473, throughput_8, _S1475, abs(_S1265), _S1478, _S1479, _S1492.v_dot_h);
                            var _S1497 : f32 = refractPDF(_S1495, _S1496, _S1492, _S1490, _S1491);
                            var _S1498 : f32 = maskingG1(dir_15, _S1475, -1.0f, _S1478, _S1479);
                            var _S1499 : vec3<f32> = refractBSDF(_S1498, material_25, _S1492);
                            density_6 = _S1497;
                            throughput_9 = _S1499;
                        }
                    case u32(4):
                        {
                            var _S1500 : f32 = sheenVelvetPDF(_S1476, abs(_S1265), _S1492);
                            var _S1501 : vec3<f32> = sheenVelvetBSDF(dir_15, _S1473, _S1483, _S1475, material_25, _S1492);
                            density_6 = _S1500;
                            throughput_9 = _S1501;
                        }
                    case u32(5):
                        {
                            var _S1502 : f32 = coatPDF(_S1473, _S1489, _S1481, _S1492);
                            var _S1503 : vec3<f32> = coatBSDF(_S1492);
                            density_6 = _S1502;
                            throughput_9 = _S1503;
                        }
                    default :
                        {
                            var _S1504 : f32 = vndfPDF(_S1473, throughput_8, _S1475, abs(_S1265), _S1478, _S1479, _S1492.v_dot_h);
                            var _S1505 : f32 = reflectPDF(_S1504, _S1492);
                            var _S1506 : f32 = maskingG1(dir_15, _S1475, 1.0f, _S1478, _S1479);
                            var _S1507 : vec3<f32> = reflectBSDF(_S1506, _S1492);
                            density_6 = _S1505;
                            throughput_9 = _S1507;
                        }
                    }
                    var _S1508 : bool = density_6 > 0.0f;
                    if(_S1508)
                    {
                        var _S1509 : SampleBSDF = SampleBSDF_x24init_0(dir_15, throughput_9, surface_7.random_state, _S1484, lobe_index_0, density_6);
                        lobe_6 = _S1509;
                    }
                }
            }
            var _S1510 : bool = lobe_index_0 == u32(0);
            if(_S1510)
            {
                last_0 = true;
            }
            else
            {
                last_0 = lobe_index_0 == u32(4);
            }
            if(last_0)
            {
                _S1424 = true;
            }
            else
            {
                _S1424 = lobe_index_0 == u32(6);
            }
            var _S1511 : bool = lobe_index_0 == u32(5);
            var _S1512 : f32 = select(material_25.roughness, material_25.coat_roughness, _S1511);
            var _S1513 : bool = !_S1288;
            if(_S1513)
            {
                _S1425 = !_S1424;
            }
            else
            {
                _S1425 = false;
            }
            if(_S1425)
            {
                var _S1514 : bool = _S1512 == 0.0f;
                if(_S1514)
                {
                    _S1426 = true;
                }
                else
                {
                    var _S1515 : bool = lobe_index_0 == u32(1);
                    if(_S1515)
                    {
                        _S1426 = (_S1294.x) == (_S1294.y);
                    }
                    else
                    {
                        _S1426 = false;
                    }
                }
            }
            else
            {
                _S1426 = false;
            }
            if(_S1513)
            {
                _S1427 = lobe_index_0 == u32(1);
            }
            else
            {
                _S1427 = false;
            }
            if(_S1427)
            {
                straight_0 = (material_25.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1428 = _S1513;
            }
            else
            {
                _S1428 = false;
            }
            if(_S1428)
            {
                _S1429 = lobe_index_0 == u32(1);
            }
            else
            {
                _S1429 = false;
            }
            if(_S1429)
            {
                _S1430 = (_S1294.x) == (_S1294.y);
            }
            else
            {
                _S1430 = false;
            }
            if(_S1300)
            {
                _S1431 = !straight_0;
            }
            else
            {
                _S1431 = false;
            }
            if(_S1431)
            {
                if(replay_1)
                {
                    return _S1208;
                }
                break;
            }
            var _S1516 : bool = isTranslucent_0(material_25);
            if(_S1516)
            {
                _S1432 = _S1510;
            }
            else
            {
                _S1432 = false;
            }
            if(_S1432)
            {
                _S1433 = (dot(dir_15, surface_7.geometry_n)) < 0.0f;
            }
            else
            {
                _S1433 = false;
            }
            var _S1517 : bool = (lobe_6.pdf) > 0.0f;
            if(_S1517)
            {
                if(_S1424)
                {
                    _S1434 = true;
                }
                else
                {
                    _S1434 = (lobe_6.pdf * prev_1.cos / (hit_2.distance * hit_2.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1434 = false;
            }
            var _S1518 : bool = (lobe_6.pdf) > 0.0f;
            if(_S1518)
            {
                if(_S1424)
                {
                    _S1435 = true;
                }
                else
                {
                    _S1435 = _S1512 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1435 = false;
            }
            var _S1519 : bool = _S1212 == u32(1);
            var _S1520 : bool;
            if(_S1519)
            {
                _S1520 = true;
            }
            else
            {
                _S1520 = _S1212 == u32(2);
            }
            var _S1521 : bool = environmentMapped_0();
            var _S1522 : bool;
            if(nee_1)
            {
                _S1522 = !_S1426;
            }
            else
            {
                _S1522 = false;
            }
            var _S1523 : bool;
            if(_S1522)
            {
                _S1523 = !wrong_side_0;
            }
            else
            {
                _S1523 = false;
            }
            var _S1524 : bool;
            if(_S1523)
            {
                _S1524 = (lobe_6.pdf) > 0.0f;
            }
            else
            {
                _S1524 = false;
            }
            var _S1525 : bool;
            var _S1526 : bool;
            var _S1527 : bool;
            var _S1528 : bool;
            if(_S1524)
            {
                if(_S1336)
                {
                    _S1525 = _S1434;
                }
                else
                {
                    _S1525 = false;
                }
                if(_S1525)
                {
                    if(_S1520)
                    {
                        _S1526 = true;
                    }
                    else
                    {
                        if(_S1344)
                        {
                            _S1526 = _S1214;
                        }
                        else
                        {
                            _S1526 = false;
                        }
                        if(_S1526)
                        {
                            _S1527 = _S1521;
                        }
                        else
                        {
                            _S1527 = false;
                        }
                        _S1526 = _S1527;
                    }
                }
                else
                {
                    _S1526 = false;
                }
                if(_S1526)
                {
                    _S1527 = true;
                }
                else
                {
                    var _S1529 : bool = !_S1336;
                    if(_S1529)
                    {
                        _S1527 = b_5 < last_b_0;
                    }
                    else
                    {
                        _S1527 = false;
                    }
                    if(_S1527)
                    {
                        var _S1530 : bool = !_S1369;
                        if(_S1530)
                        {
                            _S1528 = true;
                        }
                        else
                        {
                            if(_S1435)
                            {
                                if(_S1520)
                                {
                                    _S1528 = true;
                                }
                                else
                                {
                                    var _S1531 : bool = _S1211 == u32(3);
                                    if(_S1531)
                                    {
                                        _S1528 = _S1521;
                                    }
                                    else
                                    {
                                        _S1528 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1528 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1528 = false;
                    }
                    _S1527 = _S1528;
                }
                _S1525 = _S1527;
            }
            else
            {
                _S1525 = false;
            }
            var _S1532 : f32 = lobe_6.pdf;
            if(nee_1)
            {
                _S1526 = !_S1426;
            }
            else
            {
                _S1526 = false;
            }
            if(_S1526)
            {
                _S1527 = !wrong_side_0;
            }
            else
            {
                _S1527 = false;
            }
            var _S1533 : bool;
            if(_S1527)
            {
                var _S1534 : vec3<f32> = (vec3<f32>(0) - _S1264.smooth_n);
                var _S1535 : vec3<f32> = select(_S1264.smooth_n, _S1534, _S1433);
                var _S1536 : vec3<f32> = ray_3.origin;
                var _S1537 : vec3<f32> = select(_S1264.smooth_n, _S1207, _S1291);
                var _S1538 : NEEVertex = NEEVertex_x24init_0(false, _S1532, _S1536, _S1537, ray_3.origin + vec3<f32>(surface_7.geometry_offset) * _S1535);
                nee_vertex_1 = _S1538;
            }
            else
            {
                if(_S1288)
                {
                    _S1528 = true;
                }
                else
                {
                    _S1528 = lobe_index_0 != u32(1);
                }
                if(_S1528)
                {
                    _S1533 = true;
                }
                else
                {
                    _S1533 = (_S1294.x) != (_S1294.y);
                }
                if(_S1533)
                {
                    nee_vertex_1.none = true;
                }
            }
            if(_S1336)
            {
                var _S1539 : bool = !_S1434;
                if(_S1539)
                {
                    return _S1208;
                }
                var _S1540 : bool = _S1212 != u32(1);
                if(_S1540)
                {
                    _S1528 = _S1212 != u32(2);
                }
                else
                {
                    _S1528 = false;
                }
                if(_S1528)
                {
                    if(_S1344)
                    {
                        viewed_0 = _S1214;
                    }
                    else
                    {
                        viewed_0 = false;
                    }
                    if(viewed_0)
                    {
                        var _S1541 : f32 = select(0.0f, _S1532, nee_1);
                        var _S1542 : f32 = escapeWeight_0(_S1541, first_r_0.dir);
                        density_6 = _S1542;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    var _S1543 : bool = _S1210 < _S1209;
                    if(_S1543)
                    {
                        var _S1544 : bool = suffixWithin(counts_6, first_r_0.bounces, limits_2);
                        viewed_0 = !_S1544;
                    }
                    else
                    {
                        viewed_0 = false;
                    }
                    if(viewed_0)
                    {
                        return _S1208;
                    }
                    return Shift_x24init_0(throughput_6 * (lobe_6.throughput * vec3<f32>(lobe_6.pdf)) * first_r_0.radiance * vec3<f32>(density_6) / vec3<f32>(first_r_0.jac), density_4 * lobe_6.pdf / first_r_0.jac);
                }
                var _S1545 : vec3<f32> = throughput_6 * vec3<f32>(lobe_6.pdf);
                var _S1546 : f32 = density_4 * lobe_6.pdf;
                throughput_8 = _S1545;
                density_6 = _S1546;
            }
            else
            {
                throughput_8 = throughput_6;
                density_6 = density_4;
            }
            if(replay_1)
            {
                _S1528 = b_5 <= _S1218;
            }
            else
            {
                _S1528 = false;
            }
            if(_S1528)
            {
                _S1533 = _S1263;
            }
            else
            {
                _S1533 = false;
            }
            var _S1547 : bool;
            if(_S1533)
            {
                _S1547 = _S1434;
            }
            else
            {
                _S1547 = false;
            }
            var _S1548 : bool;
            if(_S1547)
            {
                _S1548 = true;
            }
            else
            {
                if(_S1369)
                {
                    _S1548 = !_S1435;
                }
                else
                {
                    _S1548 = false;
                }
            }
            if(_S1548)
            {
                return _S1208;
            }
            if(_S1369)
            {
                var _S1549 : vec3<f32> = throughput_8 * (lobe_6.throughput * vec3<f32>(lobe_6.pdf));
                var _S1550 : f32 = lobe_6.pdf;
                throughput_9 = _S1549;
                survival_probability_0 = _S1550;
            }
            else
            {
                var _S1551 : vec3<f32> = throughput_8 * max(lobe_6.throughput, _S1207);
                throughput_9 = _S1551;
                survival_probability_0 = density_6;
            }
            var _S1552 : bool;
            if(_S1309)
            {
                _S1552 = !_S1322;
            }
            else
            {
                _S1552 = false;
            }
            var _S1553 : bool;
            if(_S1552)
            {
                _S1553 = _S1263;
            }
            else
            {
                _S1553 = false;
            }
            var _S1554 : bool;
            if(_S1553)
            {
                _S1554 = _S1434;
            }
            else
            {
                _S1554 = false;
            }
            var chain_throughput_2 : vec3<f32>;
            if(_S1554)
            {
                chain_1 = here_0;
                var _S1555 : u32 = (insertBits((chain_1.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S1556 : u32 = select(u32(0), u32(1), nee_1);
                var _S1557 : u32 = (insertBits((_S1555), (_S1556), (u32(21)), (u32(1))));
                chain_1.path = _S1557;
                var _S1558 : f32 = chain_1.jac * lobe_6.pdf;
                chain_1.jac = _S1558;
                chain_1.dir = dir_15;
                var _S1559 : u32 = (counts_6 & (u32(3749574623)));
                chain_1.bounces = _S1559;
                chain_throughput_2 = throughput_9;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            var _S1560 : Vertex = Vertex_x24init_0(_S1435, lobe_index_0, lobe_6.pdf, abs(dot(surface_7.geometry_n, dir_15)), is_inside_5);
            prev_1 = _S1560;
            var _S1561 : bool = !straight_0;
            if(_S1561)
            {
                var _S1562 : u32 = bounceKind(lobe_index_0, _S1433);
                var _S1563 : u32 = taken(counts_6, _S1562);
                counts_7 = _S1563;
            }
            else
            {
                counts_7 = counts_6;
            }
            var _S1564 : bool = lobe_index_0 == u32(1);
            var _S1565 : bool;
            if(_S1564)
            {
                _S1565 = (_S1294.x) == (_S1294.y);
            }
            else
            {
                _S1565 = false;
            }
            var sky_pdf_2 : f32 = select(_S1532, sky_pdf_1, _S1565);
            var _S1566 : f32 = select(sky_pdf_2, 0.0f, _S1288);
            var _S1567 : bool;
            if(refracted_7)
            {
                _S1567 = !_S1433;
            }
            else
            {
                _S1567 = false;
            }
            var is_inside_6 : bool;
            if(_S1567)
            {
                var _S1568 : bool = !is_inside_5;
                is_inside_6 = _S1568;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_3.unit_direction = dir_15;
            var _S1569 : Surface = surface_7;
            var _S1570 : f32 = select(_S1569.geometry_offset, 0.0f, straight_0);
            var _S1571 : vec3<f32> = (vec3<f32>(0) - _S1264.smooth_n);
            var _S1572 : bool = is_inside_6 != _S1433;
            var _S1573 : vec3<f32> = select(_S1264.smooth_n, _S1571, _S1572);
            var _S1574 : vec3<f32> = ray_3.origin + vec3<f32>(_S1570) * _S1573;
            ray_3.origin = _S1574;
            viewed_0 = _S1430;
            throughput_3 = throughput_9;
            chain_throughput_1 = chain_throughput_2;
            density_6 = survival_probability_0;
            reconnection_0 = reconnection_1;
            sky_pdf_1 = _S1566;
            is_inside_4 = is_inside_6;
        }
        else
        {
            prev_1.rough = false;
            prev_1.pdf = 0.0f;
            straight_0 = false;
            counts_7 = counts_6;
            throughput_3 = throughput_6;
            density_6 = density_4;
            sky_pdf_1 = 0.0f;
            is_inside_4 = is_inside_5;
        }
        var _S1575 : bool = !scatter_0;
        if(_S1575)
        {
            _S1369 = true;
        }
        else
        {
            _S1369 = straight_0;
        }
        if(_S1369)
        {
            refracted_7 = last_b_0 < u32(30);
        }
        else
        {
            refracted_7 = false;
        }
        if(refracted_7)
        {
            var last_b_1 : u32 = last_b_0 + u32(1);
            last_b_0 = last_b_1;
        }
        if(_S1575)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            var _S1576 : u32 = counted(counts_7, u32(24));
            counts_6 = _S1576;
        }
        else
        {
            counts_6 = counts_7;
        }
        var _S1577 : bool = b_5 >= last_b_0;
        if(_S1577)
        {
            if(nee_1)
            {
                _S1370 = true;
            }
            else
            {
                _S1370 = _S1575;
            }
        }
        else
        {
            _S1370 = false;
        }
        if(_S1300)
        {
            var _S1578 : bool = !_S1302;
            last_0 = _S1578;
        }
        else
        {
            last_0 = _S1370;
        }
        if(replay_1)
        {
            _S1424 = last_0;
        }
        else
        {
            _S1424 = false;
        }
        if(_S1424)
        {
            return _S1208;
        }
        if(_S1309)
        {
            if(_S1234)
            {
                var _S1579 : vec3<f32> = pathColor(throughput_3 * emission_1, spectral_weight_1, wavelength_9);
                var candidate_6 : Reservoir = chain_1;
                var _S1580 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
                var _S1581 : bool = _S1580 == u32(1);
                if(_S1581)
                {
                    var _S1582 : vec3<f32> = safeDivide(_S1579, chain_throughput_1);
                    candidate_6.radiance = _S1582;
                }
                var _S1583 : Reservoir = withEnd(candidate_6, u32(2), b_5, _S1579);
                offer(&((*sel_2)), _S1583, _S1579 * vec3<f32>(scale_2) / vec3<f32>(density_6));
            }
            if(_S1234)
            {
                _S1425 = true;
            }
            else
            {
                _S1425 = scatter_0;
            }
            if(_S1425)
            {
                var _S1584 : f32 = survivalProbability(abs(throughput_3), density_6);
                survival_probability_0 = _S1584;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            if(last_0)
            {
                _S1426 = true;
            }
            else
            {
                var _S1585 : bool = survival_probability_0 < 1.0f;
                if(_S1585)
                {
                    var _S1586 : u32 = noiseAddress(first_r_0.seed, b_5);
                    var _S1587 : Random = draw(_S1586, u32(8));
                    _S1426 = survival_probability_0 < (_S1587.value);
                }
                else
                {
                    _S1426 = false;
                }
            }
            if(_S1426)
            {
                break;
            }
            var _S1588 : f32 = density_6 * survival_probability_0;
            density_3 = _S1588;
        }
        else
        {
            density_3 = density_6;
        }
        if(straight_0)
        {
            _S1425 = true;
        }
        else
        {
            _S1425 = _S1288;
        }
        if(_S1425)
        {
            _S1426 = true;
        }
        else
        {
            _S1426 = _S1234;
        }
        var _S1589 : bool = !_S1426;
        if(_S1589)
        {
            hit_2 = _S1354;
        }
        var _S1590 : Ray = ray_3;
        var _S1591 : f32 = distance(reconnection_0, ray_3.origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1427 = _S1337;
        }
        else
        {
            _S1427 = false;
        }
        if(_S1427)
        {
            _S1428 = _S1211 == u32(1);
        }
        else
        {
            _S1428 = false;
        }
        var _S1592 : f32 = select(4.294967296e+09f, _S1591, _S1428);
        var _S1593 : Hit = (traverseInstanceBVH((_S1590), (_S1244), (_S1592), (hit_2)));
        hit_2 = _S1593;
        if(replay_1)
        {
            _S1429 = _S1337;
        }
        else
        {
            _S1429 = false;
        }
        if(_S1429)
        {
            _S1430 = _S1211 == u32(1);
        }
        else
        {
            _S1430 = false;
        }
        if(_S1430)
        {
            _S1431 = (hit_2.instance_index) == (_S1219.instance_index);
        }
        else
        {
            _S1431 = false;
        }
        if(_S1431)
        {
            _S1432 = (hit_2.triangle_index) == (_S1219.triangle_index);
        }
        else
        {
            _S1432 = false;
        }
        if(_S1432)
        {
            hit_2.uv = _S1219.uv;
            var _S1594 : f32 = distance(reconnection_0, ray_3.origin);
            hit_2.distance = _S1594;
        }
        if(replay_1)
        {
            _S1433 = _S1337;
        }
        else
        {
            _S1433 = false;
        }
        if(_S1433)
        {
            _S1434 = _S1211 == u32(3);
        }
        else
        {
            _S1434 = false;
        }
        if(_S1434)
        {
            _S1435 = (hit_2.instance_index) != u32(4294967295);
        }
        else
        {
            _S1435 = false;
        }
        if(_S1435)
        {
            return _S1208;
        }
        var _S1595 : bool = (hit_2.instance_index) == u32(4294967295);
        if(_S1595)
        {
            var _S1596 : bool = b_5 > last_b_0;
            if(_S1596)
            {
                viewed_0 = !straight_0;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                return _S1208;
            }
            var _S1597 : Shift = escape_0(first_r_0, replay_1, _S1218, _S1211, _S1209, _S1212, scale_2, strata_1, chain_1, chain_throughput_1, b_5, ray_3, throughput_3, density_3, prev_1, nee_vertex_1, sky_pdf_1, spectral_weight_1, wavelength_9, counts_6, &((*sel_2)));
            return _S1597;
        }
        var _S1598 : Hit = hit_2;
        var _S1599 : vec3<f32> = select(_S1207, _S1207, _S1577);
        var _S1600 : vec3<f32> = ray_3.origin + vec3<f32>(_S1598.distance) * ray_3.unit_direction;
        ray_3.origin = _S1600;
        var _S1601 : u32 = b_5 + u32(1);
        raster_1 = _S1232;
        b_5 = _S1601;
    }
    return _S1208;
}

fn passWalk_0( dom_3 : Domain,  r_6 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_3 : ptr<function, Selection>) -> Shift
{
    var _S1602 : Shift = walkPaths_0(dom_3, r_6, replay_2, scale_3, &((*sel_3)));
    return _S1602;
}

fn passShift_0( dom_4 : Domain,  r_7 : Reservoir) -> Shift
{
    var _S1603 : vec3<f32> = vec3<f32>(0.0f);
    var _S1604 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1603, 0.0f, vec4<u32>(u32(0)), _S1603, _S1603, u32(0)), 0.0f, _S1603, u32(0), _S1603, false);
    var sel_4 : Selection = _S1604;
    var _S1605 : bool = (r_7.w) <= 0.0f;
    if(_S1605)
    {
        return Shift_x24init_0(_S1603, 0.0f);
    }
    var _S1606 : Shift = passWalk_0(dom_4, r_7, true, 0.0f, &(sel_4));
    return _S1606;
}

fn temporalShiftAt_0( p_16 : vec2<i32>,  q_3 : vec2<i32>,  t_13 : u32) -> Shift
{
    var _S1607 : vec3<f32> = vec3<f32>(0.0f);
    var _S1608 : vec2<f32> = vec2<f32>(0.0f);
    var _S1609 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1607, _S1607, Hit_x24init_0(_S1608, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S1608), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1607, 0.0f, vec4<u32>(u32(0)), _S1607, _S1607, u32(0)));
    var job_3 : ShiftJob = _S1609;
    var _S1610 : bool = temporalJob_0(p_16, q_3, t_13, &(job_3), true);
    var _S1611 : bool = !_S1610;
    if(_S1611)
    {
        return Shift_x24init_0(_S1607, 0.0f);
    }
    var _S1612 : Shift = passShift_0(job_3.dom, job_3.r);
    return _S1612;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_2 : u32) -> u32
{
    var _S1613 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_3 : u32 = u32(0);
    var group_0 : u32 = _S1613;
    var start_5 : u32 = u32(0);
    loop
    {
        if(bin_3 < u32(40))
        {
        }
        else
        {
            break;
        }
        var _S1614 : u32 = (queued_shifts[(u32(3) + bin_3)]);
        var _S1615 : u32 = (_S1614 + u32(63)) / u32(64);
        var _S1616 : bool = group_0 < _S1615;
        if(_S1616)
        {
            var _S1617 : u32 = group_0 * u32(64) + local_invocation_index_2;
            var _S1618 : bool = _S1617 < _S1614;
            if(_S1618)
            {
                var _S1619 : u32 = (queued_shifts[(u32(83) + start_5 + _S1617)]);
                return _S1619;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1615;
        var start_6 : u32 = start_5 + _S1614;
        var bin_4 : u32 = bin_3 + u32(1);
        bin_3 = bin_4;
        group_0 = group_1;
        start_5 = start_6;
    }
    return u32(4294967295);
}

fn seedDomain_0( p_17 : vec2<i32>,  seed_5 : u32,  dom_5 : ptr<function, Domain>) -> bool
{
    return true;
}

fn storeImage_0( p_18 : vec2<i32>,  global_invocation_id_1 : vec3<u32>,  dom_6 : Domain,  hit_3 : bool,  color_5 : vec3<f32>,  sel_5 : Selection)
{
    var _S1620 : bool = !hit_3;
    if(_S1620)
    {
        var _S1621 : vec2<f32> = vec2<f32>(global_invocation_id_1.xy);
        var _S1622 : vec2<u32> = (uniforms_uint.render_size);
        var _S1623 : vec2<f32> = _S1621 / vec2<f32>(_S1622.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1624 : vec3<f32> = vec3<f32>(_S1623, 1.0f);
        var _S1625 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1626 : vec3<f32> = (normalize(((((_S1625) * (_S1624))))));
        var _S1627 : vec3<f32> = environment_0(_S1626, u32(0), u32(3));
        textureStore(compute_out, (p_18), (u32(0)), (vec4<f32>(_S1627, 1.0f)));
        var _S1628 : u32 = (uniforms_uint.is_temporal);
        var _S1629 : bool = _S1628 == u32(1);
        if(_S1629)
        {
            textureStore(compute_out, (p_18), (u32(1)), (vec4<f32>(0.0f)));
        }
    }
    else
    {
        var _S1630 : Surface = (surfaceAt((dom_6.hit), (dom_6.x1), (sel_5.random_state)));
        var _S1631 : vec3<f32> = (normalize((dom_6.x0 - dom_6.x1)));
        var _S1632 : f32 = (sign((dot(_S1631, _S1630.smooth_n))));
        var _S1633 : vec3<f32> = _S1630.material.emissive * vec3<f32>(max(_S1632, 0.0f));
        var _S1634 : vec3<f32> = vec3<f32>(0.0f);
        var _S1635 : bool;
        if(_S1630.skip)
        {
            _S1635 = true;
        }
        else
        {
            _S1635 = sel_5.sums;
        }
        var _S1636 : vec3<f32> = select(_S1633, _S1634, _S1635);
        var _S1637 : vec3<f32> = clamp(color_5 + _S1636, vec3<f32>(-65519.0f), vec3<f32>(65519.0f));
        textureStore(compute_out, (p_18), (u32(0)), (vec4<f32>(_S1637, 1.0f)));
        var _S1638 : u32 = (uniforms_uint.is_temporal);
        var _S1639 : bool = _S1638 == u32(1);
        if(_S1639)
        {
            textureStore(compute_out, (p_18), (u32(1)), (vec4<f32>(dom_6.x1, f32(dom_6.hit.instance_index))));
        }
    }
    return;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_2 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var _S1640 : vec2<u32> = global_invocation_id_2.xy;
    var _S1641 : vec2<i32> = vec2<i32>(_S1640 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
    var i_6 : u32 = local_invocation_index_3;
    loop
    {
        if(i_6 < u32(576))
        {
        }
        else
        {
            break;
        }
        var _S1642 : u32 = previousSeed_0(_S1641 + vec2<i32>(i32(i_6 % u32(24)), i32(i_6 / u32(24))));
        duplication_seeds_0[i_6] = _S1642;
        var i_7 : u32 = i_6 + u32(64);
        i_6 = i_7;
    }
    workgroupBarrier();
    var _S1643 : u32 = local_invocation_id_0.y;
    var _S1644 : u32 = local_invocation_id_0.x;
    var _S1645 : u32 = duplication_seeds_0[(_S1643 + u32(8)) * u32(24) + _S1644 + u32(8)];
    var _S1646 : bool = _S1645 == u32(0);
    if(_S1646)
    {
        textureStore(duplication_out, (vec2<i32>(_S1640)), 0, (vec4<u32>(u32(0))));
        return;
    }
    var y_0 : u32 = u32(0);
    var count_1 : u32 = u32(0);
    loop
    {
        if(y_0 < u32(17))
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
            var _S1647 : bool = (duplication_seeds_0[(_S1643 + y_0) * u32(24) + _S1644 + x_1]) == _S1645;
            var _S1648 : u32 = select(u32(0), u32(1), _S1647);
            var count_2 : u32 = count_1 + _S1648;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_1 : u32 = y_0 + u32(1);
        y_0 = y_1;
    }
    var _S1649 : f32 = f32(count_1 - u32(1)) / 288.0f;
    textureStore(duplication_out, (vec2<i32>(_S1640)), 0, (vec4<u32>((bitcast<u32>((_S1649))), u32(0), u32(0), u32(0))));
    return;
}

fn restir_prepass_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1650 : vec2<i32> = vec2<i32>(global_invocation_id_3.xy);
    var _S1651 : array<u32, i32(3)>;
    spatialBins_0(_S1650, &(_S1651));
    var _S1652 : array<u32, i32(3)> = _S1651;
    var t_14 : u32 = u32(0);
    loop
    {
        if(t_14 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S1653 : bool = (_S1652[t_14]) == u32(40);
        if(_S1653)
        {
            textureStore(shift_data_out, (_S1650), (t_14), (vec4<u32>(u32(0))));
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    queueShifts_0(_S1650, _S1652, global_invocation_id_3, local_invocation_index_4);
    return;
}

fn restir_count_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1654 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_4.xy), &(_S1654));
    countShifts_0(_S1654, local_invocation_index_5);
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1655 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1656 : array<u32, i32(3)>;
    temporalBins_0(_S1655, &(_S1656));
    var _S1657 : array<u32, i32(3)> = _S1656;
    var t_16 : u32 = u32(0);
    loop
    {
        if(t_16 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S1658 : bool = (_S1657[t_16]) == u32(40);
        if(_S1658)
        {
            textureStore(temporal_shifts_out, (_S1655), (t_16), (vec4<u32>(u32(0))));
        }
        var t_17 : u32 = t_16 + u32(1);
        t_16 = t_17;
    }
    queueShifts_0(_S1655, _S1657, global_invocation_id_5, local_invocation_index_6);
    return;
}

fn restir_temporal_count_0( global_invocation_id_6 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1659 : vec2<i32> = vec2<i32>(global_invocation_id_6.xy);
    var _S1660 : array<u32, i32(3)>;
    temporalBins_0(_S1659, &(_S1660));
    countShifts_0(_S1660, local_invocation_index_7);
    return;
}

fn offerShifted( sel_6 : ptr<function, Selection>,  r_8 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_8;
    var _S1661 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1661;
    var _S1662 : f32 = r_8.jac * shifted_0.jac;
    candidate_7.jac = _S1662;
    offer(&((*sel_6)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_8.w));
    return;
}

fn finalize( sel_7 : Selection,  c_3 : f32) -> Reservoir
{
    var r_9 : Reservoir = sel_7.r;
    var _S1663 : f32 = resamplingTarget(r_9.f);
    var _S1664 : f32 = sel_7.w_sum / _S1663;
    var _S1665 : bool = _S1663 > 0.0f;
    var _S1666 : f32 = select(0.0f, _S1664, _S1665);
    r_9.w = _S1666;
    r_9.c = c_3;
    return r_9;
}

fn restir_spatial_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1667 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1668 : vec3<f32> = vec3<f32>(0.0f);
    var _S1669 : vec2<f32> = vec2<f32>(0.0f);
    var _S1670 : Domain = Domain_x24init_0(_S1668, _S1668, Hit_x24init_0(_S1669, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S1669);
    var dom_7 : Domain = _S1670;
    var _S1671 : bool = (currentDomain((_S1667), &(dom_7)));
    var _S1672 : bool = !_S1671;
    if(_S1672)
    {
        var _S1673 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1668, 0.0f, vec4<u32>(u32(0)), _S1668, _S1668, u32(0));
        storeReservoir(reservoir_prev_out, (_S1667), (_S1673), (dom_7.hit));
        var _S1674 : Domain = dom_7;
        var _S1675 : Selection = Selection_x24init_0(_S1673, 0.0f, _S1668, u32(0), _S1668, false);
        storeImage_0(_S1667, global_invocation_id_7, _S1674, false, _S1668, _S1675);
        return;
    }
    var _S1676 : Reservoir = (loadReservoir(reservoir_temp, (_S1667)));
    var partners_0 : array<vec2<i32>, i32(3)>;
    var c_n_0 : array<f32, i32(3)>;
    var t_18 : u32 = u32(0);
    var domains_0 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1676.c;
    loop
    {
        var _S1677 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1677)
        {
        }
        else
        {
            break;
        }
        var _S1678 : vec2<i32> = partner_0(_S1667, t_18);
        partners_0[t_18] = _S1678;
        var neighbor_0 : Domain = _S1670;
        var _S1679 : bool = (currentDomain((_S1678), &(neighbor_0)));
        if(_S1679)
        {
            var domains_1 : u32 = (domains_0 | (((u32(1) << (t_18)))));
            var count_4 : f32 = count_3 + 1.0f;
            var _S1680 : vec4<u32> = (textureLoad(reservoir_temp, (_S1678), (u32(0)), 0));
            var _S1681 : f32 = (bitcast<f32>((_S1680.w)));
            c_n_0[t_18] = _S1681;
            var c_sum_1 : f32 = c_sum_0 + c_n_0[t_18];
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_19 : u32 = t_18 + u32(1);
        t_18 = t_19;
    }
    var _S1682 : f32 = _S1676.c / max(count_3, 1.0f);
    var _S1683 : f32 = resamplingTarget(_S1676.f);
    var _S1684 : bool = count_3 == 0.0f;
    var _S1685 : f32 = select(0.0f, 1.0f, _S1684);
    var _S1686 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1668, 0.0f, vec4<u32>(u32(0)), _S1668, _S1668, u32(0)), 0.0f, _S1668, u32(0), _S1668, false);
    var sel_8 : Selection = _S1686;
    var _S1687 : u32 = (uniforms_uint.frame);
    var _S1688 : u32 = hash(_S1687);
    var _S1689 : u32 = global_invocation_id_7.x;
    var _S1690 : vec2<u32> = (uniforms_uint.render_size);
    var _S1691 : u32 = stream(_S1688, _S1689 + _S1690.x * global_invocation_id_7.y);
    var _S1692 : u32 = stream(_S1691, u32(195));
    sel_8.random_state = _S1692;
    t_18 = u32(0);
    var canonical_mis_0 : f32 = _S1685;
    loop
    {
        var _S1693 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1693)
        {
        }
        else
        {
            break;
        }
        var _S1694 : vec2<i32> = partners_0[t_18];
        var _S1695 : bool = ((((domains_0 >> (t_18))) & (u32(1)))) != u32(0);
        if(_S1695)
        {
            var _S1696 : f32 = (c_n_0[t_18] + _S1682) / c_sum_0;
            var _S1697 : bool = _S1683 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1697)
            {
                var _S1698 : vec4<u32> = (textureLoad(shift_data, (_S1667), (t_18), 0));
                var _S1699 : vec4<f32> = (bitcast<vec4<f32>>((_S1698)));
                var _S1700 : f32 = _S1696 * _S1682 * _S1683;
                var _S1701 : f32 = _S1682 * _S1683;
                var _S1702 : f32 = resamplingTarget(_S1699.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1700 / (_S1701 + c_n_0[t_18] * _S1702);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1703 : vec4<u32> = (textureLoad(shift_data, (_S1694), (t_18), 0));
            var _S1704 : vec4<f32> = (bitcast<vec4<f32>>((_S1703)));
            var _S1705 : vec3<f32> = _S1704.xyz;
            var _S1706 : bool = (any((_S1705 != _S1668)));
            var _S1707 : bool;
            if(_S1706)
            {
                _S1707 = (c_n_0[t_18]) > 0.0f;
            }
            else
            {
                _S1707 = false;
            }
            if(_S1707)
            {
                var _S1708 : Reservoir = (loadReservoir(reservoir_temp, (_S1694)));
                var _S1709 : f32 = resamplingTarget(_S1708.f);
                var _S1710 : Shift = Shift_x24init_0(_S1705, _S1704.w);
                var _S1711 : f32 = _S1696 * c_n_0[t_18] * _S1709;
                var _S1712 : f32 = c_n_0[t_18] * _S1709;
                var _S1713 : f32 = resamplingTarget(_S1705);
                offerShifted(&(sel_8), _S1708, _S1710, _S1711 / (_S1712 + _S1682 * _S1713));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        var t_20 : u32 = t_18 + u32(1);
        t_18 = t_20;
    }
    offerShifted(&(sel_8), _S1676, Shift_x24init_0(_S1676.f, 1.0f), canonical_mis_0);
    var _S1714 : Reservoir = finalize(sel_8, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1667), (_S1714), (dom_7.hit));
    textureStore(reservoir_prev_out, (_S1667), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_7.hit.uv))), u32(0), u32(0))));
    storeImage_0(_S1667, global_invocation_id_7, dom_7, true, sel_8.color, sel_8);
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1715 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_8);
    var _S1716 : bool = _S1715 != u32(4294967295);
    if(_S1716)
    {
        var _S1717 : vec2<i32> = vec2<i32>((vec2<u32>(_S1715, (_S1715 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1718 : vec3<f32> = vec3<f32>(0.0f);
        var _S1719 : vec2<f32> = vec2<f32>(0.0f);
        var _S1720 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1718, _S1718, Hit_x24init_0(_S1719, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S1719), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1718, 0.0f, vec4<u32>(u32(0)), _S1718, _S1718, u32(0)));
        var shift_job_0 : ShiftJob = _S1720;
        var _S1721 : Shift = Shift_x24init_0(_S1718, 0.0f);
        var _S1722 : u32 = (_S1715 >> (u32(28)));
        var _S1723 : bool = spatialJob_0(_S1717, _S1722, &(shift_job_0), true);
        var shifted_1 : Shift;
        if(_S1723)
        {
            var _S1724 : Shift = passShift_0(shift_job_0.dom, shift_job_0.r);
            shifted_1 = _S1724;
        }
        else
        {
            shifted_1 = _S1721;
        }
        textureStore(shift_data_out, (_S1717), (_S1722), (vec4<u32>((bitcast<vec3<u32>>((shifted_1.f))), (bitcast<u32>((shifted_1.jac))))));
    }
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1725 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_9);
    var _S1726 : bool = _S1725 != u32(4294967295);
    if(_S1726)
    {
        var _S1727 : vec2<i32> = vec2<i32>((vec2<u32>(_S1725, (_S1725 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1728 : vec2<i32> = storedNeighbor_0(_S1727);
        var _S1729 : u32 = (_S1725 >> (u32(28)));
        var _S1730 : Shift = temporalShiftAt_0(_S1727, _S1728, _S1729);
        textureStore(temporal_shifts_out, (_S1727), (_S1729), (vec4<u32>((bitcast<vec3<u32>>((_S1730.f))), (bitcast<u32>((_S1730.jac))))));
    }
    return;
}

fn restir_temporal_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1731 : vec2<i32> = vec2<i32>(global_invocation_id_8.xy);
    var _S1732 : vec3<f32> = vec3<f32>(0.0f);
    var _S1733 : vec2<f32> = vec2<f32>(0.0f);
    var _S1734 : Domain = Domain_x24init_0(_S1732, _S1732, Hit_x24init_0(_S1733, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S1733);
    var dom_8 : Domain = _S1734;
    var _S1735 : bool = (currentDomain((_S1731), &(dom_8)));
    var _S1736 : bool = !_S1735;
    if(_S1736)
    {
        var _S1737 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1732, 0.0f, vec4<u32>(u32(0)), _S1732, _S1732, u32(0));
        storeReservoir(reservoir_temp_out, (_S1731), (_S1737), (dom_8.hit));
        return;
    }
    var _S1738 : Reservoir = (loadReservoir(reservoir_initial, (_S1731)));
    var _S1739 : bool = ((true));
    var _S1740 : bool = ((false));
    var _S1741 : bool;
    if(_S1740)
    {
        _S1741 = true;
    }
    else
    {
        _S1741 = !_S1739;
    }
    var q_4 : vec2<i32>;
    if(_S1741)
    {
        var _S1742 : vec2<i32> = sampleNeighbor_0(_S1731, _S1738.seed);
        q_4 = _S1742;
    }
    else
    {
        var _S1743 : vec2<i32> = storedNeighbor_0(_S1731);
        q_4 = _S1743;
    }
    var _S1744 : bool = (q_4.x) >= i32(0);
    var r_10 : Reservoir;
    if(_S1744)
    {
        var _S1745 : Reservoir = (loadReservoir(reservoir_prev, (q_4)));
        var _S1746 : f32 = min(_S1745.c, 20.0f);
        var _S1747 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1748 : bool = _S1747 == u32(1);
        var c_t_0 : f32;
        if(_S1748)
        {
            var _S1749 : vec4<u32> = (textureLoad(duplication, (q_4), 0, 0));
            var _S1750 : f32 = (bitcast<f32>((_S1749.x)));
            var _S1751 : f32 = (mix((20.0f), (1.0f), (pow(_S1750, 0.10000000149011612f))));
            var _S1752 : f32 = min(_S1745.c, _S1751);
            c_t_0 = _S1752;
        }
        else
        {
            c_t_0 = _S1746;
        }
        var _S1753 : bool = ((false));
        var _S1754 : vec4<f32> = vec4<f32>(_S1745.f, 1.0f);
        var _S1755 : bool = !_S1753;
        if(_S1755)
        {
            _S1741 = _S1739;
        }
        else
        {
            _S1741 = false;
        }
        var to_current_0 : vec4<f32>;
        if(_S1741)
        {
            var _S1756 : vec4<u32> = (textureLoad(temporal_shifts, (_S1731), (u32(0)), 0));
            var _S1757 : vec4<f32> = (bitcast<vec4<f32>>((_S1756)));
            to_current_0 = _S1757;
        }
        else
        {
            to_current_0 = _S1754;
        }
        var own_3 : Domain = _S1734;
        if(_S1753)
        {
            _S1741 = true;
        }
        else
        {
            var _S1758 : bool = ((false));
            var _S1759 : bool = !_S1758;
            if(_S1759)
            {
                _S1741 = (_S1738.w) > 0.0f;
            }
            else
            {
                _S1741 = false;
            }
            if(_S1741)
            {
                var _S1760 : bool = (storedDomain(reservoir_initial, (_S1731), &(own_3)));
                _S1741 = _S1760;
            }
            else
            {
                _S1741 = false;
            }
            if(_S1741)
            {
                var _S1761 : Domain = (previousDomain((q_4)));
                var _S1762 : bool = sameDomain_0(_S1761, own_3);
                _S1741 = _S1762;
            }
            else
            {
                _S1741 = false;
            }
        }
        var _S1763 : vec4<f32> = vec4<f32>(_S1738.f, 1.0f);
        var _S1764 : bool = !_S1741;
        if(_S1764)
        {
            _S1741 = _S1739;
        }
        else
        {
            _S1741 = false;
        }
        var to_previous_0 : vec4<f32>;
        if(_S1741)
        {
            var _S1765 : vec4<u32> = (textureLoad(temporal_shifts, (_S1731), (u32(1)), 0));
            var _S1766 : vec4<f32> = (bitcast<vec4<f32>>((_S1765)));
            to_previous_0 = _S1766;
        }
        else
        {
            to_previous_0 = _S1763;
        }
        var _S1767 : f32 = resamplingTarget(_S1738.f);
        var _S1768 : f32 = resamplingTarget(_S1745.f);
        var _S1769 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1732, 0.0f, vec4<u32>(u32(0)), _S1732, _S1732, u32(0)), 0.0f, _S1732, u32(0), _S1732, false);
        var sel_9 : Selection = _S1769;
        var _S1770 : u32 = (uniforms_uint.frame);
        var _S1771 : u32 = hash(_S1770);
        var _S1772 : u32 = global_invocation_id_8.x;
        var _S1773 : vec2<u32> = (uniforms_uint.render_size);
        var _S1774 : u32 = stream(_S1771, _S1772 + _S1773.x * global_invocation_id_8.y);
        var _S1775 : u32 = stream(_S1774, u32(194));
        sel_9.random_state = _S1775;
        var _S1776 : f32 = _S1738.c * _S1767;
        var _S1777 : f32 = resamplingTarget(to_previous_0.xyz);
        var _S1778 : f32 = _S1776 / (_S1776 + c_t_0 * _S1777);
        var _S1779 : f32 = c_t_0 * _S1768;
        var _S1780 : vec3<f32> = to_current_0.xyz;
        var _S1781 : f32 = resamplingTarget(_S1780);
        var _S1782 : f32 = _S1779 / (_S1779 + _S1738.c * _S1781);
        var _S1783 : vec2<f32> = vec2<f32>(_S1778, _S1782);
        offerShifted(&(sel_9), _S1738, Shift_x24init_0(_S1738.f, 1.0f), _S1778);
        offerShifted(&(sel_9), _S1745, Shift_x24init_0(_S1780, to_current_0.w), _S1782);
        var _S1784 : Reservoir = finalize(sel_9, _S1738.c + c_t_0);
        r_10 = _S1784;
    }
    else
    {
        r_10 = _S1738;
    }
    storeReservoir(reservoir_temp_out, (_S1731), (r_10), (dom_8.hit));
    return;
}

fn noiseOrigin( p_19 : vec2<u32>,  k_1 : u32) -> u32
{
    var _S1785 : u32 = ((((p_19.x) >> (u32(11)))) | ((((((p_19.y) >> (u32(11)))) << (u32(4))))));
    var _S1786 : u32 = u32(8192) + ((k_1 >> (u32(10)))) + ((_S1785 << (u32(20))));
    var _S1787 : u32 = (fkBlueNoiseSize());
    var _S1788 : vec2<u32> = noiseOffset(_S1786, _S1787);
    var _S1789 : vec2<u32> = ((p_19 + _S1788) & (vec2<u32>(u32(2047))));
    return ((((_S1789.x) | ((((_S1789.y) << (u32(11))))))) | (((((k_1 & (u32(1023)))) << (u32(22))))));
}

fn wavelengthStratum( pixel_0 : u32,  n_11 : u32) -> u32
{
    var _S1790 : u32 = stream(pixel_0, u32(512));
    return ((_S1790 + n_11 * u32(2654435769)) >> (u32(25)));
}

fn restir_initial_0( global_invocation_id_9 : vec3<u32>)
{
    var _S1791 : vec2<u32> = global_invocation_id_9.xy;
    var _S1792 : vec2<i32> = vec2<i32>(_S1791);
    var _S1793 : vec3<f32> = vec3<f32>(0.0f);
    var _S1794 : vec2<f32> = vec2<f32>(0.0f);
    var _S1795 : Domain = Domain_x24init_0(_S1793, _S1793, Hit_x24init_0(_S1794, u32(0), u32(0), u32(0), 0.0f), 0.0f, 0.0f, _S1794);
    var dom_9 : Domain = _S1795;
    var _S1796 : bool = (currentDomain((_S1792), &(dom_9)));
    var _S1797 : bool = !_S1796;
    if(_S1797)
    {
        var _S1798 : bool = ((RESTIR_USED));
        var _S1799 : bool = !_S1798;
        if(_S1799)
        {
            var _S1800 : Domain = dom_9;
            var _S1801 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1793, 0.0f, vec4<u32>(u32(0)), _S1793, _S1793, u32(0)), 0.0f, _S1793, u32(0), _S1793, false);
            storeImage_0(_S1792, global_invocation_id_9, _S1800, false, _S1793, _S1801);
        }
        var _S1802 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1793, 0.0f, vec4<u32>(u32(0)), _S1793, _S1793, u32(0));
        if (RESTIR_USED) { storeReservoir(reservoir_initial_out, (_S1792), (_S1802), (dom_9.hit)); };
        return;
    }
    var _S1803 : u32 = global_invocation_id_9.x;
    var _S1804 : vec2<u32> = (uniforms_uint.render_size);
    var _S1805 : u32 = _S1803 + _S1804.x * global_invocation_id_9.y;
    var _S1806 : u32 = (uniforms_uint.frame);
    var _S1807 : u32 = hash(_S1806);
    var _S1808 : u32 = stream(_S1807, _S1805);
    var _S1809 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1793, 0.0f, vec4<u32>(u32(0)), _S1793, _S1793, u32(0));
    var _S1810 : Selection = Selection_x24init_0(_S1809, 0.0f, _S1793, u32(0), _S1793, false);
    var initial_0 : Selection = _S1810;
    var _S1811 : u32 = stream(_S1808, u32(193));
    initial_0.random_state = _S1811;
    var _S1812 : bool = ((RESTIR_USED));
    var _S1813 : bool = !_S1812;
    initial_0.sums = _S1813;
    var _S1814 : u32 = stream(_S1808, u32(0));
    initial_0.r.seed = _S1814;
    var _S1815 : Hit = dom_9.hit;
    var _S1816 : u32 = (uniforms_uint.samples);
    var _S1817 : f32 = 1.0f / f32(_S1816);
    var hit_4 : Hit = _S1815;
    var i_8 : u32 = u32(0);
    var seen_2 : vec3<f32> = _S1793;
    loop
    {
        var _S1818 : u32 = (uniforms_uint.samples);
        if(i_8 < _S1818)
        {
        }
        else
        {
            break;
        }
        var r_11 : Reservoir = _S1809;
        var _S1819 : u32 = (uniforms_uint.frame);
        var _S1820 : u32 = (uniforms_uint.samples);
        var _S1821 : u32 = _S1819 * _S1820 + i_8;
        var _S1822 : u32 = noiseOrigin(_S1791, _S1821);
        r_11.seed = _S1822;
        var _S1823 : u32 = (insertBits((u32(0)), (u32(1)), (u32(24)), (u32(1))));
        var _S1824 : u32 = wavelengthStratum(_S1805, _S1821);
        var _S1825 : u32 = (insertBits((_S1823), (_S1824), (u32(25)), (u32(7))));
        r_11.path = _S1825;
        var path_2 : Domain = dom_9;
        var _S1826 : bool = seedDomain_0(_S1792, r_11.seed, &(path_2));
        var _S1827 : bool = !_S1826;
        if(_S1827)
        {
            var _S1828 : vec3<f32> = (vec3<f32>(0.0f));
            var seen_3 : vec3<f32> = seen_2 + _S1828;
            seen_2 = seen_3;
            var i_9 : u32 = i_8 + u32(1);
            i_8 = i_9;
            continue;
        }
        var _S1829 : Shift = passWalk_0(path_2, r_11, false, _S1817, &(initial_0));
        var _S1830 : bool = (initial_0.r.seed) == (r_11.seed);
        var hit_5 : Hit;
        if(_S1830)
        {
            var _S1831 : Hit = path_2.hit;
            hit_5 = _S1831;
        }
        else
        {
            hit_5 = hit_4;
        }
        hit_4 = hit_5;
        var i_9 : u32 = i_8 + u32(1);
        i_8 = i_9;
    }
    var _S1832 : u32 = (uniforms_uint.samples);
    var seen_4 : vec3<f32> = seen_2 + initial_0.glow / vec3<f32>(f32(_S1832));
    var _S1833 : vec3<f32> = seen_4 + initial_0.color;
    var _S1834 : bool = initial_0.sums;
    var _S1835 : vec3<f32> = select(seen_4, _S1833, _S1834);
    _ = (vec4<f32>(_S1835, 1.0f));
    var _S1836 : bool = ((RESTIR_USED));
    var _S1837 : bool = !_S1836;
    if(_S1837)
    {
        storeImage_0(_S1792, global_invocation_id_9, dom_9, true, seen_4 + initial_0.color, initial_0);
    }
    var _S1838 : Reservoir = finalize(initial_0, 1.0f);
    if (RESTIR_USED) { storeReservoir(reservoir_initial_out, (_S1792), (_S1838), (hit_4)); };
    return;
}

fn normal_distribution( state_4 : u32) -> Random
{
    var _S1839 : Random = pcg(state_4);
    var _S1840 : Random = pcg(_S1839.state);
    var _S1841 : f32 = 6.28318548202514648f * _S1839.value;
    var _S1842 : f32 = sqrt(-2.0f * clamp(log(_S1840.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1840.state, _S1842 * cos(_S1841));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_5 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1843 : RandomSphere;
    _S1843.state = state_5;
    _S1843.value = value_1;
    return _S1843;
}

fn random_sphere( state_6 : u32) -> RandomSphere
{
    var _S1844 : Random = normal_distribution(state_6);
    var _S1845 : Random = normal_distribution(_S1844.state);
    var _S1846 : Random = normal_distribution(_S1845.state);
    var _S1847 : vec3<f32> = (normalize((vec3<f32>(_S1844.value, _S1845.value, _S1846.value))));
    return RandomSphere_x24init_0(_S1846.state, _S1847);
}

fn worldToTangent( v_11 : vec3<f32>,  n_12 : vec3<f32>) -> vec3<f32>
{
    const a_6 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S1848 : bool = (abs(dot(n_12, a_6))) > 0.9999847412109375f;
    var a_7 : vec3<f32>;
    if(_S1848)
    {
        const _S1849 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_7 = _S1849;
    }
    else
    {
        a_7 = a_6;
    }
    var _S1850 : vec3<f32> = (normalize((cross(n_12, a_7))));
    var _S1851 : vec3<f32> = cross(n_12, _S1850);
    return vec3<f32>(dot(v_11, _S1850), dot(v_11, n_12), dot(v_11, _S1851));
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_13 : vec3<f32>) -> mat3x3<f32>
{
    var t_21 : vec3<f32>;
    var _S1852 : vec3<f32> = p1_0 - p0_0;
    var _S1853 : vec3<f32> = p2_0 - p0_0;
    var _S1854 : vec2<f32> = uv1_0 - uv0_0;
    var _S1855 : vec2<f32> = uv2_0 - uv0_0;
    var _S1856 : f32 = _S1854.x;
    var _S1857 : f32 = _S1855.y;
    var _S1858 : f32 = _S1854.y;
    var _S1859 : f32 = _S1855.x;
    var _S1860 : f32 = _S1856 * _S1857 - _S1858 * _S1859;
    var _S1861 : f32 = 1.0f / _S1860;
    var _S1862 : vec3<f32> = vec3<f32>(_S1861);
    var t_22 : vec3<f32> = (_S1852 * vec3<f32>(_S1857) - _S1853 * vec3<f32>(_S1858)) * _S1862;
    var _S1863 : vec3<f32> = (_S1853 * vec3<f32>(_S1856) - _S1852 * vec3<f32>(_S1859)) * _S1862;
    loop
    {
        var _S1864 : vec3<f32> = t_22 - n_13 * vec3<f32>(dot(n_13, t_22));
        var _S1865 : bool = (dot(_S1864, _S1864)) > 0.0f;
        if(_S1865)
        {
            var _S1866 : vec3<f32> = (normalize((_S1864)));
            t_21 = _S1866;
            break;
        }
        var _S1867 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_13);
        var _S1868 : vec3<f32> = (normalize((_S1867)));
        t_21 = _S1868;
        break;
    }
    var _S1869 : bool = (dot(cross(n_13, t_21), _S1863)) > 0.0f;
    if(_S1869)
    {
        var _S1870 : vec3<f32> = ((-(t_21)));
        t_21 = _S1870;
    }
    var _S1871 : vec3<f32> = cross(n_13, t_21);
    return mat3x3<f32>(t_21, _S1871, n_13);
}

fn tangentToWorldNormalMap( v_12 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_12)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_3 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1872 : vec3<f32> = t1_0 - t0_0;
    var _S1873 : vec3<f32> = t2_2 - t0_0;
    var _S1874 : vec3<f32> = t2_2 - t1_0;
    var _S1875 : f32 = min(length(_S1872), min(length(_S1873), length(_S1874)));
    var _S1876 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1877 : vec3<f32> = (normalize((n0_0)));
    var _S1878 : f32 = dot(geometry_n_3, _S1877);
    var _S1879 : vec3<f32> = (normalize((n1_0)));
    var _S1880 : f32 = dot(geometry_n_3, _S1879);
    var _S1881 : vec3<f32> = (normalize((n2_0)));
    var _S1882 : vec3<f32> = acos(min(abs(vec3<f32>(_S1878, _S1880, dot(geometry_n_3, _S1881))), vec3<f32>(1.0f)));
    var _S1883 : vec3<f32> = clamp(tan(_S1882), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1876 * _S1883, uvw_0), 0.0f, _S1875 * 0.125f);
}

fn passesLight( transmission_1 : f32,  translucent_0 : vec3<f32>) -> bool
{
    var _S1884 : bool = transmission_1 > 0.0f;
    var _S1885 : bool;
    if(_S1884)
    {
        _S1885 = true;
    }
    else
    {
        var _S1886 : f32 = rgb_to_greyscale(translucent_0);
        _S1885 = _S1886 > 0.0f;
    }
    return _S1885;
}

fn normalWeights( in_dir_12 : vec3<f32>,  n_14 : vec3<f32>,  material_26 : Material,  eta_i_10 : f32,  eta_o_9 : f32) -> Weights
{
    var _S1887 : vec3<f32> = ((-(in_dir_12)));
    var _S1888 : f32 = (sign((dot(n_14, _S1887))));
    var _S1889 : vec3<f32> = n_14 * vec3<f32>(_S1888);
    var _S1890 : CoatFrame = coatFrame(material_26, _S1889);
    var _S1891 : vec3<f32> = vec3<f32>(0.0f);
    var _S1892 : bool = (material_26.coat) > 0.0f;
    var _S1893 : vec3<f32> = select(_S1891, _S1890.normal, _S1892);
    var _S1894 : AnisotropicFrame = anisotropicFrame(material_26, _S1889);
    var _S1895 : SheenProfile = sheenProfile(_S1887, _S1889, material_26);
    var _S1896 : vec3<f32> = coatSeries(_S1890, material_26);
    var _S1897 : Weights = lobeWeights(in_dir_12, _S1887, _S1889, _S1889, _S1893, _S1889, _S1893, _S1894, _S1895, _S1890, _S1896, material_26, eta_i_10, eta_o_9);
    return _S1897;
}

fn stratifiedWavelengthU( pixel_1 : u32,  n_15 : u32,  u_3 : f32) -> f32
{
    var _S1898 : u32 = wavelengthStratum(pixel_1, n_15);
    return (f32(_S1898) + u_3) / 128.0f;
}

fn straightThrough( material_27 : Material) -> vec3<f32>
{
    return vec3<f32>((material_27.transmission * (1.0f - material_27.metallic))) * sqrt(material_27.albedo);
}

fn occluderTransmittance( toward_1 : vec3<f32>,  n_16 : vec3<f32>,  material_28 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var _S1899 : vec3<f32> = vec3<f32>(0.0f);
    var _S1900 : bool = (material_28.ior) == 1.0f;
    var through_3 : vec3<f32>;
    if(_S1900)
    {
        var _S1901 : vec3<f32> = straightThrough(material_28);
        through_3 = _S1901;
    }
    else
    {
        through_3 = _S1899;
    }
    var _S1902 : CoatFrame = coatFrame(material_28, n_16);
    var _S1903 : bool = (_S1902.ior) > 0.0f;
    if(_S1903)
    {
        var _S1904 : f32 = fresnel(abs(dot(_S1902.normal, toward_1)), 1.0f, _S1902.ior);
        var _S1905 : vec3<f32> = (mix((vec3<f32>(1.0f)), (vec3<f32>((1.0f - _S1904)) * material_28.coat_tint), (material_28.coat)));
        var through_4 : vec3<f32> = through_3 * _S1905;
        through_3 = through_4;
    }
    return through_3 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn closureWeight_0( offset_0 : u32,  k_2 : u32) -> f32
{
    return 0.0f;
}

fn closuresBSDF( in_dir_13 : vec3<f32>,  out_dir_3 : vec3<f32>,  n_17 : vec3<f32>,  offset_1 : u32,  count_5 : u32,  wavelength_11 : f32,  eta_i_11 : f32,  eta_o_10 : f32,  refracted_9 : bool,  random_state_14 : u32,  density_7 : ptr<function, f32>) -> vec3<f32>
{
    var _S1906 : vec3<f32>;
    var i_10 : u32;
    var terms_5 : array<vec3<f32>, i32(6)>;
    var pdfs_7 : array<f32, i32(6)>;
    loop
    {
        var _S1907 : vec3<f32> = vec3<f32>(0.0f);
        _S1906 = _S1907;
        var _S1908 : array<vec3<f32>, i32(6)> = array<vec3<f32>, i32(6)>(_S1907, _S1907, _S1907, _S1907, _S1907, _S1907);
        terms_5[i32(0)] = _S1907;
        terms_5[i32(1)] = _S1907;
        terms_5[i32(2)] = _S1907;
        terms_5[i32(3)] = _S1907;
        terms_5[i32(4)] = _S1907;
        terms_5[i32(5)] = _S1907;
        var _S1909 : array<f32, i32(6)> = array<f32, i32(6)>(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
        pdfs_7[i32(0)] = 0.0f;
        pdfs_7[i32(1)] = 0.0f;
        pdfs_7[i32(2)] = 0.0f;
        pdfs_7[i32(3)] = 0.0f;
        pdfs_7[i32(4)] = 0.0f;
        pdfs_7[i32(5)] = 0.0f;
        (*density_7) = 0.0f;
        var k_3 : u32 = u32(0);
        var total_0 : f32 = 0.0f;
        loop
        {
            if(k_3 < count_5)
            {
            }
            else
            {
                break;
            }
            var _S1910 : f32 = closureWeight_0(offset_1, k_3);
            var total_1 : f32 = total_0 + _S1910;
            var k_4 : u32 = k_3 + u32(1);
            k_3 = k_4;
            total_0 = total_1;
        }
        var _S1911 : bool = !(total_0 > 0.0f);
        if(_S1911)
        {
            break;
        }
        k_3 = u32(0);
        loop
        {
            if(k_3 < count_5)
            {
            }
            else
            {
                break;
            }
            var _S1912 : Material = (Material());
            var _S1913 : Material = pathMaterial(_S1912, wavelength_11);
            var _S1914 : Facets = drawFacets(in_dir_13, n_17, _S1913, random_state_14);
            var throughputs_2 : array<vec3<f32>, i32(6)>;
            var lp_0 : array<f32, i32(6)>;
            BSDF(in_dir_13, out_dir_3, n_17, _S1913, eta_i_11, eta_o_10, refracted_9, _S1914, &(throughputs_2), &(lp_0));
            var _S1915 : f32 = closureWeight_0(offset_1, k_3);
            i_10 = u32(0);
            loop
            {
                if(i_10 < u32(6))
                {
                }
                else
                {
                    break;
                }
                var _S1916 : bool = (lp_0[i_10]) > 0.0f;
                if(_S1916)
                {
                    var _S1917 : vec3<f32> = terms_5[i_10] + vec3<f32>(_S1915) * throughputs_2[i_10] * vec3<f32>(lp_0[i_10]);
                    terms_5[i_10] = _S1917;
                    var _S1918 : f32 = _S1915 / total_0 * lp_0[i_10];
                    var _S1919 : f32 = pdfs_7[i_10] + _S1918;
                    pdfs_7[i_10] = _S1919;
                    var _S1920 : f32 = (*density_7) + _S1918;
                    (*density_7) = _S1920;
                }
                else
                {
                }
                var i_11 : u32 = i_10 + u32(1);
                i_10 = i_11;
            }
            var k_5 : u32 = k_3 + u32(1);
            k_3 = k_5;
        }
        break;
    }
    i_10 = u32(0);
    var f_12 : vec3<f32> = _S1906;
    loop
    {
        if(i_10 < u32(6))
        {
        }
        else
        {
            break;
        }
        var f_13 : vec3<f32> = f_12 + terms_5[i_10];
        var i_12 : u32 = i_10 + u32(1);
        i_10 = i_12;
        f_12 = f_13;
    }
    return f_12;
}

fn closuresNEE( offset_2 : u32,  count_6 : u32,  wavelength_12 : f32,  n_dot_v_3 : f32,  eta_i_12 : f32,  eta_o_11 : f32) -> bool
{
    var nee_2 : bool = false;
    var k_6 : u32 = u32(0);
    loop
    {
        if(k_6 < count_6)
        {
        }
        else
        {
            break;
        }
        if(nee_2)
        {
            nee_2 = true;
        }
        else
        {
            var _S1921 : Material = (Material());
            var _S1922 : Material = pathMaterial(_S1921, wavelength_12);
            var _S1923 : bool = neeDecision(_S1922, n_dot_v_3, eta_i_12, eta_o_11);
            nee_2 = _S1923;
        }
        var k_7 : u32 = k_6 + u32(1);
        k_6 = k_7;
    }
    return nee_2;
}

fn Material_x24init_0( albedo_1 : vec3<f32>,  emissive_1 : vec3<f32>,  roughness_0 : f32,  metallic_0 : f32,  transmission_2 : f32,  ior_2 : f32,  absorption_1 : vec3<f32>,  specular_tint_0 : vec3<f32>,  specular_level_0 : f32,  translucent_1 : vec3<f32>,  sheen_2 : vec3<f32>,  sheen_roughness_0 : f32,  anisotropy_0 : f32,  anisotropic_rotation_0 : f32,  tangent_2 : vec3<f32>,  velvet_0 : f32,  dispersion_1 : f32,  coat_3 : f32,  coat_roughness_0 : f32,  coat_ior_0 : f32,  coat_tint_0 : vec3<f32>,  coat_normal_0 : vec3<f32>) -> Material
{
    var _S1924 : Material;
    _S1924.albedo = albedo_1;
    _S1924.emissive = emissive_1;
    _S1924.roughness = roughness_0;
    _S1924.metallic = metallic_0;
    _S1924.transmission = transmission_2;
    _S1924.ior = ior_2;
    _S1924.absorption = absorption_1;
    _S1924.specular_tint = specular_tint_0;
    _S1924.specular_level = specular_level_0;
    _S1924.translucent = translucent_1;
    _S1924.sheen = sheen_2;
    _S1924.sheen_roughness = sheen_roughness_0;
    _S1924.anisotropy = anisotropy_0;
    _S1924.anisotropic_rotation = anisotropic_rotation_0;
    _S1924.tangent = tangent_2;
    _S1924.velvet = velvet_0;
    _S1924.dispersion = dispersion_1;
    _S1924.coat = coat_3;
    _S1924.coat_roughness = coat_roughness_0;
    _S1924.coat_ior = coat_ior_0;
    _S1924.coat_tint = coat_tint_0;
    _S1924.coat_normal = coat_normal_0;
    return _S1924;
}

struct ClosurePick_0
{
     material_29 : Material,
     facets_6 : Facets,
     total_2 : f32,
};

fn ClosurePick_x24init_0( material_30 : Material,  facets_7 : Facets,  total_3 : f32) -> ClosurePick_0
{
    var _S1925 : ClosurePick_0;
    _S1925.material_29 = material_30;
    _S1925.facets_6 = facets_7;
    _S1925.total_2 = total_3;
    return _S1925;
}

fn closuresPick_0( in_dir_14 : vec3<f32>,  smooth_n_5 : vec3<f32>,  offset_3 : u32,  count_7 : u32,  wavelength_13 : f32,  random_state_15 : u32) -> ClosurePick_0
{
    var k_8 : u32 = u32(0);
    var total_4 : f32 = 0.0f;
    loop
    {
        if(k_8 < count_7)
        {
        }
        else
        {
            break;
        }
        var _S1926 : f32 = closureWeight_0(offset_3, k_8);
        var total_5 : f32 = total_4 + _S1926;
        var k_9 : u32 = k_8 + u32(1);
        k_8 = k_9;
        total_4 = total_5;
    }
    var _S1927 : vec3<f32> = vec3<f32>(0.0f);
    var _S1928 : vec3<f32> = vec3<f32>(1.0f);
    var _S1929 : ClosurePick_0 = ClosurePick_x24init_0(Material_x24init_0(_S1927, _S1927, 0.0f, 0.0f, 0.0f, 0.0f, _S1927, _S1928, 1.0f, _S1927, _S1927, 0.5f, 0.0f, 0.0f, _S1927, 0.0f, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1928, _S1927), Facets_x24init_0(_S1927, _S1927), 0.0f);
    var picked_0 : ClosurePick_0 = _S1929;
    picked_0.total_2 = total_4;
    var _S1930 : bool = !(total_4 > 0.0f);
    if(_S1930)
    {
        return picked_0;
    }
    var _S1931 : Random = draw(random_state_15, u32(2147483650));
    var _S1932 : f32 = _S1931.value * total_4;
    var pick_2 : u32 = u32(0);
    var u_4 : f32 = _S1932;
    loop
    {
        var _S1933 : u32 = pick_2 + u32(1);
        if(_S1933 < count_7)
        {
        }
        else
        {
            break;
        }
        var _S1934 : f32 = closureWeight_0(offset_3, pick_2);
        var _S1935 : bool = !(u_4 >= _S1934);
        if(_S1935)
        {
            break;
        }
        var u_5 : f32 = u_4 - _S1934;
        pick_2 = _S1933;
        u_4 = u_5;
    }
    var _S1936 : Material = (Material());
    var _S1937 : Material = pathMaterial(_S1936, wavelength_13);
    picked_0.material_29 = _S1937;
    var _S1938 : Facets = drawFacets(in_dir_14, smooth_n_5, picked_0.material_29, random_state_15);
    picked_0.facets_6 = _S1938;
    return picked_0;
}

fn sampleClosures( in_dir_15 : vec3<f32>,  n_18 : vec3<f32>,  offset_4 : u32,  count_8 : u32,  wavelength_14 : f32,  eta_i_13 : f32,  eta_o_12 : f32,  random_init_1 : u32) -> SampleBSDF
{
    var _S1939 : ClosurePick_0 = closuresPick_0(in_dir_15, n_18, offset_4, count_8, wavelength_14, random_init_1);
    var _S1940 : vec3<f32> = vec3<f32>(0.0f);
    var _S1941 : SampleBSDF = SampleBSDF_x24init_0(_S1940, _S1940, u32(0), false, u32(0), 0.0f);
    var sample_1 : SampleBSDF = _S1941;
    var _S1942 : bool = !((_S1939.total_2) > 0.0f);
    if(_S1942)
    {
        return sample_1;
    }
    var _S1943 : SampleBSDF = sampleBSDF(in_dir_15, n_18, _S1939.material_29, eta_i_13, eta_o_12, _S1939.facets_6, random_init_1, vec2<f32>(0.0f));
    sample_1 = _S1943;
    var _S1944 : vec3<f32> = sample_1.throughput * vec3<f32>(_S1939.total_2);
    sample_1.throughput = _S1944;
    var _S1945 : bool = count_8 > u32(1);
    var _S1946 : bool;
    if(_S1945)
    {
        _S1946 = (sample_1.pdf) > 0.0f;
    }
    else
    {
        _S1946 = false;
    }
    if(_S1946)
    {
        var density_8 : f32;
        var _S1947 : vec3<f32> = closuresBSDF(in_dir_15, sample_1.unit_direction, n_18, offset_4, count_8, wavelength_14, eta_i_13, eta_o_12, sample_1.refracted, random_init_1, &(density_8));
        sample_1.pdf = density_8;
    }
    return sample_1;
}

fn rayLight( light_4 : Light,  a_row_0 : vec4<f32>,  b_row_0 : vec4<f32>,  ray_4 : Ray,  max_len_1 : f32) -> f32
{
    var a_8 : vec3<f32> = a_row_0.xyz;
    var _S1948 : vec3<f32> = b_row_0.xyz;
    var _S1949 : bool = !((dot(a_8, a_8)) > 0.0f);
    var _S1950 : bool;
    if(_S1949)
    {
        _S1950 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S1950 = false;
    }
    var a_9 : vec3<f32>;
    var b_6 : vec3<f32>;
    if(_S1950)
    {
        var _S1951 : mat3x3<f32> = softDisk(light_4.position, light_4.variance, ray_4.origin);
        var _S1952 : vec3<f32> = _S1951[i32(1)] - _S1951[i32(0)];
        var _S1953 : vec3<f32> = _S1951[i32(2)] - _S1951[i32(0)];
        a_9 = _S1952;
        b_6 = _S1953;
    }
    else
    {
        a_9 = a_8;
        b_6 = _S1948;
    }
    var _S1954 : f32 = dot(a_9, a_9);
    var _S1955 : bool = !(_S1954 > 0.0f);
    if(_S1955)
    {
        var _S1956 : f32 = raySphere_0(light_4.position, light_4.variance, ray_4, max_len_1);
        return _S1956;
    }
    var _S1957 : vec3<f32> = cross(a_9, b_6);
    var _S1958 : f32 = dot(ray_4.unit_direction, _S1957);
    var _S1959 : bool = !(_S1958 > 0.0f);
    if(_S1959)
    {
        return 4.294967296e+09f;
    }
    var _S1960 : f32 = dot(light_4.position - ray_4.origin, _S1957) / _S1958;
    var _S1961 : bool = _S1960 > 0.0000152587890625f;
    if(_S1961)
    {
        _S1950 = _S1960 < max_len_1;
    }
    else
    {
        _S1950 = false;
    }
    var _S1962 : bool = !_S1950;
    if(_S1962)
    {
        return 4.294967296e+09f;
    }
    var _S1963 : vec3<f32> = ray_4.origin + vec3<f32>(_S1960) * ray_4.unit_direction - light_4.position;
    var _S1964 : f32 = dot(_S1963, a_9) / _S1954;
    var _S1965 : f32 = dot(_S1963, b_6) / dot(b_6, b_6);
    var _S1966 : vec2<f32> = vec2<f32>(_S1964, _S1965);
    var _S1967 : f32 = max(_S1964 * _S1964, _S1965 * _S1965);
    var _S1968 : f32 = dot(_S1966, _S1966);
    var _S1969 : bool = (a_row_0.w) > 0.0f;
    var _S1970 : f32 = select(_S1967, _S1968, _S1969);
    var _S1971 : bool = _S1970 <= 1.0f;
    var _S1972 : f32 = select(4.294967296e+09f, _S1960, _S1971);
    return _S1972;
}

fn skyBSDF( in_dir_16 : vec3<f32>,  dir_16 : vec3<f32>,  surface_9 : Surface,  material_31 : Material,  eta_2 : vec2<f32>,  is_inside_7 : bool,  facets_8 : Facets,  pdf_5 : f32) -> vec3<f32>
{
    var terms_6 : array<vec3<f32>, i32(6)>;
    var pdfs_8 : array<f32, i32(6)>;
    var _S1973 : vec3<f32> = skyLobes_0(in_dir_16, dir_16, surface_9, material_31, eta_2, is_inside_7, facets_8, pdf_5, true, &(terms_6), &(pdfs_8));
    return _S1973;
}

fn walk_hook( dom_10 : Domain,  r_12 : Reservoir,  replay_3 : bool,  scale_4 : f32,  sel_10 : ptr<function, Selection>) -> Shift
{
    var _S1974 : Shift = walkPaths_0(dom_10, r_12, replay_3, scale_4, &((*sel_10)));
    return _S1974;
}

fn restir_initial_hook( global_invocation_id_10 : vec3<u32>)
{
    restir_initial_0(global_invocation_id_10);
    return;
}

fn restir_temporal_hook( global_invocation_id_11 : vec3<u32>)
{
    restir_temporal_0(global_invocation_id_11);
    return;
}

fn restir_temporal_shift_hook( workgroup_id_3 : vec3<u32>,  local_invocation_index_10 : u32)
{
    restir_temporal_shift_0(workgroup_id_3, local_invocation_index_10);
    return;
}

fn restir_shift_hook( workgroup_id_4 : vec3<u32>,  local_invocation_index_11 : u32)
{
    restir_shift_0(workgroup_id_4, local_invocation_index_11);
    return;
}

fn restir_spatial_hook( global_invocation_id_12 : vec3<u32>)
{
    restir_spatial_0(global_invocation_id_12);
    return;
}

fn restir_temporal_count_hook( global_invocation_id_13 : vec3<u32>,  local_invocation_index_12 : u32)
{
    restir_temporal_count_0(global_invocation_id_13, local_invocation_index_12);
    return;
}

fn restir_temporal_prepass_hook( global_invocation_id_14 : vec3<u32>,  local_invocation_index_13 : u32)
{
    restir_temporal_prepass_0(global_invocation_id_14, local_invocation_index_13);
    return;
}

fn restir_count_hook( global_invocation_id_15 : vec3<u32>,  local_invocation_index_14 : u32)
{
    restir_count_0(global_invocation_id_15, local_invocation_index_14);
    return;
}

fn restir_prepass_hook( global_invocation_id_16 : vec3<u32>,  local_invocation_index_15 : u32)
{
    restir_prepass_0(global_invocation_id_16, local_invocation_index_15);
    return;
}

fn restir_duplicates_hook( global_invocation_id_17 : vec3<u32>,  local_invocation_id_1 : vec3<u32>,  local_invocation_index_16 : u32)
{
    restir_duplicates_0(global_invocation_id_17, local_invocation_id_1, local_invocation_index_16);
    return;
}

fn noiseWhite( x_3 : u32,  y_2 : u32,  t_23 : u32,  size_1 : u32) -> u32
{
    var ranks_0 : array<u32, i32(4)>;
    var i_13 : u32 = u32(0);
    loop
    {
        if(i_13 < u32(4))
        {
        }
        else
        {
            break;
        }
        var _S1975 : u32 = size_1 - u32(1);
        var _S1976 : u32 = ((x_3 + size_1 / u32(2)) & (_S1975));
        var _S1977 : bool = i_13 < u32(2);
        var _S1978 : u32 = select(_S1976, x_3, _S1977);
        var l_3 : u32 = _S1978;
        var r_13 : u32 = y_2;
        var k_10 : u32 = u32(0);
        loop
        {
            if(k_10 < u32(4))
            {
            }
            else
            {
                break;
            }
            var _S1979 : u32 = hash((((((r_13 ^ (((t_23 << (u32(16))))))) ^ (((k_10 << (u32(28))))))) ^ (((((i_13 & (u32(1)))) << (u32(31)))))));
            var _S1980 : u32 = (l_3 ^ (((_S1979 & (_S1975)))));
            var k_11 : u32 = k_10 + u32(1);
            l_3 = r_13;
            r_13 = _S1980;
            k_10 = k_11;
        }
        var _S1981 : u32 = l_3 + r_13 * size_1;
        var _S1982 : u32 = size_1 * size_1;
        var _S1983 : bool = _S1982 >= u32(65536);
        if(_S1983)
        {
            var _S1984 : u32 = _S1981 / (_S1982 / u32(65536));
            ranks_0[i_13] = _S1984;
        }
        else
        {
            var _S1985 : u32 = u32(65536) / _S1982;
            var _S1986 : u32 = _S1981 * _S1985;
            ranks_0[i_13] = _S1986;
        }
        var i_14 : u32 = i_13 + u32(1);
        i_13 = i_14;
    }
    var _S1987 : bool = (ranks_0[i32(0)]) == u32(65535);
    var _S1988 : bool;
    if(_S1987)
    {
        _S1988 = (ranks_0[i32(1)]) == u32(65535);
    }
    else
    {
        _S1988 = false;
    }
    var _S1989 : bool = (ranks_0[i32(2)]) == u32(65535);
    var _S1990 : bool;
    if(_S1989)
    {
        _S1990 = (ranks_0[i32(3)]) == u32(65535);
    }
    else
    {
        _S1990 = false;
    }
    if(_S1988)
    {
        _S1988 = (ranks_0[i32(3)]) != u32(65535);
    }
    else
    {
        _S1988 = false;
    }
    if(_S1988)
    {
        _S1988 = true;
    }
    else
    {
        if(_S1990)
        {
            _S1988 = (ranks_0[i32(1)]) != u32(65535);
        }
        else
        {
            _S1988 = false;
        }
    }
    var _S1991 : u32 = ranks_0[i32(0)];
    var _S1992 : u32 = ranks_0[i32(1)];
    var _S1993 : u32 = ranks_0[i32(3)];
    var _S1994 : u32 = select(_S1992, _S1993, _S1988);
    return (_S1991 | (((_S1994 << (u32(16))))));
}

fn noiseBlock( sweep_0 : u32,  colour_0 : u32,  block_0 : u32,  size_2 : u32) -> vec3<u32>
{
    var _S1995 : u32 = hash(sweep_0 * u32(7919) + u32(1));
    var _S1996 : u32 = size_2 / u32(16);
    var _S1997 : u32 = block_0 % _S1996;
    var _S1998 : u32 = block_0 / _S1996;
    var _S1999 : u32 = _S1998 % _S1996;
    var _S2000 : u32 = block_0 / (_S1996 * _S1996);
    var _S2001 : vec3<u32> = vec3<u32>(_S1997, _S1999, _S2000);
    var _S2002 : vec3<u32> = vec3<u32>((colour_0 & (u32(1))), (((colour_0 >> (u32(1)))) & (u32(1))), (colour_0 >> (u32(2))));
    return _S2001 * vec3<u32>(u32(16)) + _S2002 * vec3<u32>(u32(8)) + vec3<u32>((_S1995 & (u32(7))), (((_S1995 >> (u32(3)))) & (u32(7))), (((_S1995 >> (u32(6)))) & (u32(7))));
}

