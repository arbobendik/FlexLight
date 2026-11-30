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

struct ShiftJob
{
     dom : Domain,
     r : Reservoir,
};

fn Hit_x24init_0( uv_0 : vec2<f32>,  instance_index_0 : u32,  triangle_index_0 : u32,  is_point_light_0 : u32,  distance_0 : f32) -> Hit
{
    var _S8 : Hit;
    _S8.uv = uv_0;
    _S8.instance_index = instance_index_0;
    _S8.triangle_index = triangle_index_0;
    _S8.is_point_light = is_point_light_0;
    _S8.distance = distance_0;
    return _S8;
}

fn Domain_x24init_0( x0_0 : vec3<f32>,  x1_0 : vec3<f32>,  hit_0 : Hit) -> Domain
{
    var _S9 : Domain;
    _S9.x0 = x0_0;
    _S9.x1 = x1_0;
    _S9.hit = hit_0;
    return _S9;
}

fn Reservoir_x24init_0( seed_1 : u32,  path_0 : u32,  w_0 : f32,  c_0 : f32,  f_0 : vec3<f32>,  jac_0 : f32,  rc_0 : vec4<u32>,  dir_0 : vec3<f32>,  radiance_0 : vec3<f32>) -> Reservoir
{
    var _S10 : Reservoir;
    _S10.seed = seed_1;
    _S10.path = path_0;
    _S10.w = w_0;
    _S10.c = c_0;
    _S10.f = f_0;
    _S10.jac = jac_0;
    _S10.rc = rc_0;
    _S10.dir = dir_0;
    _S10.radiance = radiance_0;
    return _S10;
}

fn ShiftJob_x24init_0( dom_0 : Domain,  r_0 : Reservoir) -> ShiftJob
{
    var _S11 : ShiftJob;
    _S11.dom = dom_0;
    _S11.r = r_0;
    return _S11;
}

fn hash( x_0 : u32) -> u32
{
    var _S12 : u32 = x_0 * u32(747796405) + u32(2891336453);
    var _S13 : u32 = ((((_S12 >> ((((_S12 >> (u32(28)))) + u32(4))))) ^ (_S12))) * u32(277803737);
    return (((_S13 >> (u32(22)))) ^ (_S13));
}

fn partner_0( p_0 : vec2<i32>,  t_0 : u32) -> vec2<i32>
{
    var sizes_0 : array<i32, i32(3)> = array<i32, i32(3)>( i32(254), i32(230), i32(210) );
    var _S14 : u32 = (uniforms_uint.frame);
    var _S15 : u32 = hash(_S14 * u32(3) + t_0);
    var _S16 : vec2<i32> = vec2<i32>(i32(1));
    var _S17 : vec2<i32> = vec2<i32>(i32(-1));
    var _S18 : vec2<bool> = vec2<bool>(((_S15 & (u32(1)))) != u32(0), ((_S15 & (u32(2)))) != u32(0));
    var _S19 : vec2<i32> = select(_S16, _S17, _S18);
    var _S20 : bool = ((_S15 & (u32(4)))) != u32(0);
    var _S21 : vec2<i32> = vec2<i32>(i32((((_S15 >> (u32(8)))) & (u32(255)))), i32((((_S15 >> (u32(16)))) & (u32(255)))));
    var _S22 : vec2<i32> = p_0.yx;
    var _S23 : vec2<i32> = select(p_0, _S22, _S20);
    var _S24 : vec2<i32> = vec2<i32>(sizes_0[t_0]);
    var _S25 : vec2<i32> = _S23 % _S24;
    var _S26 : vec2<i32> = _S24 - _S25;
    var _S27 : vec2<bool> = _S19 < vec2<i32>(i32(0));
    var _S28 : vec2<i32> = select(_S25, _S26, _S27);
    var _S29 : vec2<i32> = (_S28 + _S21) % _S24;
    var _S30 : vec4<i32> = (textureLoad(pairing, (_S29), (t_0), 0));
    var _S31 : vec2<i32> = _S30.xy * _S19;
    var _S32 : vec2<i32> = _S31.yx;
    var _S33 : vec2<i32> = select(_S31, _S32, _S20);
    return p_0 + _S33;
}

fn spatialJob_0( p_1 : vec2<i32>,  t_1 : u32,  job_0 : ptr<function, ShiftJob>) -> bool
{
    var _S34 : bool = t_1 > u32(2);
    var _S35 : bool;
    if(_S34)
    {
        _S35 = true;
    }
    else
    {
        var _S36 : vec2<u32> = (uniforms_uint.render_size);
        _S35 = (any((p_1 >= vec2<i32>(_S36))));
    }
    if(_S35)
    {
        return false;
    }
    var _S37 : Reservoir = (loadReservoir(reservoir_temp, (p_1)));
    (*job_0).r = _S37;
    var _S38 : bool = ((*job_0).r.w) > 0.0f;
    if(_S38)
    {
        var _S39 : vec2<i32> = partner_0(p_1, t_1);
        var _S40 : Domain = (*job_0).dom;
        var _S41 : bool = (storedDomain(reservoir_temp, (_S39), &(_S40)));
        (*job_0).dom = _S40;
        _S35 = _S41;
    }
    else
    {
        _S35 = false;
    }
    return _S35;
}

fn shiftBin_0( r_1 : Reservoir) -> u32
{
    var _S42 : u32 = (extractBits((r_1.path), (u32(10)), (u32(2))));
    var _S43 : bool = _S42 == u32(2);
    var _S44 : bool;
    if(_S43)
    {
        var _S45 : u32 = (extractBits((r_1.path), (u32(12)), (u32(3))));
        _S44 = _S45 == u32(4);
    }
    else
    {
        _S44 = false;
    }
    var _S46 : u32 = select(_S42, u32(4), _S44);
    var _S47 : u32 = (extractBits((r_1.path), (u32(5)), (u32(5))));
    var _S48 : u32 = (extractBits((r_1.path), (u32(0)), (u32(5))));
    var _S49 : u32 = _S48 + u32(1);
    var _S50 : bool = _S42 == u32(0);
    var _S51 : u32 = select(_S47, _S49, _S50);
    return _S46 * u32(8) + clamp(_S51, u32(1), u32(8)) - u32(1);
}

fn spatialBins_0( p_2 : vec2<i32>,  _S52 : ptr<function, array<u32, i32(3)>>)
{
    var _S53 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_0 : array<u32, i32(3)>;
    bins_0[i32(0)] = u32(40);
    bins_0[i32(1)] = u32(40);
    bins_0[i32(2)] = u32(40);
    var t_2 : u32 = u32(0);
    loop
    {
        var _S54 : u32 = (uniforms_uint.restir_neighbours);
        if(t_2 < _S54)
        {
        }
        else
        {
            break;
        }
        var _S55 : vec3<f32> = vec3<f32>(0.0f);
        var _S56 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S55, _S55, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S55, 0.0f, vec4<u32>(u32(0)), _S55, _S55));
        var job_1 : ShiftJob = _S56;
        var _S57 : bool = spatialJob_0(p_2, t_2, &(job_1));
        if(_S57)
        {
            var _S58 : u32 = shiftBin_0(job_1.r);
            bins_0[t_2] = _S58;
        }
        var t_3 : u32 = t_2 + u32(1);
        t_2 = t_3;
    }
    (*_S52) = bins_0;
    return;
}

var<workgroup> bin_jobs_0 : array<atomic<u32>, i32(40)>;

var<workgroup> bin_offsets_0 : array<u32, i32(40)>;

fn queueShifts_0( p_3 : vec2<i32>,  bins_1 : array<u32, i32(3)>,  global_invocation_id_0 : vec3<u32>,  local_invocation_index_0 : u32)
{
    var _S59 : array<u32, i32(3)> = array<u32, i32(3)>(u32(0), u32(0), u32(0));
    var slots_0 : array<u32, i32(3)>;
    slots_0[i32(0)] = u32(0);
    slots_0[i32(1)] = u32(0);
    slots_0[i32(2)] = u32(0);
    var t_4 : u32 = u32(0);
    loop
    {
        if(t_4 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S60 : u32 = t_4;
        var _S61 : bool = (bins_1[t_4]) < u32(40);
        if(_S61)
        {
            var _S62 : u32 = atomicAdd(&(bin_jobs_0[bins_1[_S60]]), u32(1));
            slots_0[t_4] = _S62;
        }
        var t_5 : u32 = t_4 + u32(1);
        t_4 = t_5;
    }
    workgroupBarrier();
    var _S63 : bool = local_invocation_index_0 < u32(40);
    var bin_0 : u32;
    var groups_0 : u32;
    if(_S63)
    {
        var _S64 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_0]));
        var _S65 : bool = _S64 > u32(0);
        if(_S65)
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
                var _S66 : u32 = (atomicLoad(&shift_queue.counts[(bin_0)]));
                var start_0 : u32 = groups_0 + _S66;
                var bin_1 : u32 = bin_0 + u32(1);
                bin_0 = bin_1;
                groups_0 = start_0;
            }
            var _S67 : u32 = (atomicAdd(&shift_queue.cursors[(local_invocation_index_0)], (_S64)));
            bin_offsets_0[local_invocation_index_0] = groups_0 + _S67;
        }
    }
    workgroupBarrier();
    t_4 = u32(0);
    loop
    {
        if(t_4 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S68 : u32 = t_4;
        var _S69 : bool = (bins_1[t_4]) < u32(40);
        if(_S69)
        {
            shift_queue.jobs[(bin_offsets_0[bins_1[_S68]] + slots_0[t_4])] = ((((u32(p_3.x) | (((u32(p_3.y) << (u32(14))))))) | (((t_4 << (u32(28)))))));
        }
        var t_6 : u32 = t_4 + u32(1);
        t_4 = t_6;
    }
    var _S70 : bool = (all(((global_invocation_id_0.xy) == vec2<u32>(u32(0)))));
    if(_S70)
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
            var _S71 : u32 = (atomicLoad(&shift_queue.counts[(bin_0)]));
            var groups_1 : u32 = groups_0 + (_S71 + u32(63)) / u32(64);
            var bin_2 : u32 = bin_0 + u32(1);
            bin_0 = bin_2;
            groups_0 = groups_1;
        }
        shift_queue.dispatch = array<u32, 3>((min(groups_0, u32(65535))), ((groups_0 + u32(65534)) / u32(65535)), (u32(1)));
    }
    return;
}

fn previousValid_0( q_1 : vec2<i32>) -> bool
{
    var _S72 : bool = (all((q_1 >= vec2<i32>(i32(0)))));
    var _S73 : bool;
    if(_S72)
    {
        var _S74 : vec2<u32> = (uniforms_uint.render_size);
        _S73 = (all((q_1 < vec2<i32>(_S74))));
    }
    else
    {
        _S73 = false;
    }
    if(_S73)
    {
        var _S75 : vec4<u32> = (textureLoad(reservoir_prev, (q_1), (u32(0)), 0));
        _S73 = (bitcast<f32>((_S75.w))) > 0.0f;
    }
    else
    {
        _S73 = false;
    }
    return _S73;
}

fn sameDomain_0( a_0 : Domain,  b_0 : Domain) -> bool
{
    var _S76 : bool = (all(((a_0.x0) == (b_0.x0))));
    var _S77 : bool;
    if(_S76)
    {
        _S77 = (a_0.hit.instance_index) == (b_0.hit.instance_index);
    }
    else
    {
        _S77 = false;
    }
    if(_S77)
    {
        _S77 = (a_0.hit.triangle_index) == (b_0.hit.triangle_index);
    }
    else
    {
        _S77 = false;
    }
    if(_S77)
    {
        _S77 = (all(((a_0.hit.uv) == (b_0.hit.uv))));
    }
    else
    {
        _S77 = false;
    }
    return _S77;
}

fn project_0( view_0 : mat3x3<f32>,  camera_0 : vec3<f32>,  position_0 : vec3<f32>) -> vec2<f32>
{
    var _S78 : vec3<f32> = (((view_0) * (position_0 - camera_0)));
    var _S79 : vec2<f32> = vec2<f32>(0.5f);
    var _S80 : vec2<f32> = _S78.xy / vec2<f32>(_S78.z) * _S79 + _S79;
    var _S81 : vec2<f32> = vec2<f32>(_S80.x, 1.0f - _S80.y);
    var _S82 : vec2<u32> = (uniforms_uint.render_size);
    return _S81 * vec2<f32>(_S82);
}

fn pixelOf_0( position_1 : vec3<f32>,  previous_0 : bool) -> vec2<f32>
{
    var _S83 : mat3x3<f32>;
    if(previous_0)
    {
        var _S84 : mat3x3<f32> = (uniforms_float.prev_view_matrix);
        _S83 = _S84;
    }
    else
    {
        var _S85 : mat3x3<f32> = (uniforms_float.view_matrix);
        _S83 = _S85;
    }
    var _S86 : vec3<f32> = (uniforms_float.camera_position);
    var _S87 : vec3<f32> = (uniforms_float.prev_camera_position);
    var _S88 : vec2<f32> = project_0(_S83, select(_S86, _S87, previous_0), position_1);
    return _S88;
}

fn temporalNeighbor_0( p_4 : vec2<i32>,  dom_1 : Domain,  seed_2 : u32) -> vec2<i32>
{
    var _S89 : bool = previousValid_0(p_4);
    var _S90 : bool;
    if(_S89)
    {
        var _S91 : Domain = (previousDomain((p_4)));
        var _S92 : bool = sameDomain_0(_S91, dom_1);
        _S90 = _S92;
    }
    else
    {
        _S90 = false;
    }
    if(_S90)
    {
        return p_4;
    }
    var _S93 : bool = (dom_1.hit.instance_index) == u32(4294967295);
    if(_S93)
    {
        return vec2<i32>(i32(-1));
    }
    var _S94 : vec2<f32> = pixelOf_0(dom_1.x1, true);
    var _S95 : vec2<i32> = vec2<i32>(floor(_S94));
    var _S96 : bool = previousValid_0(_S95);
    var _S97 : bool = !_S96;
    if(_S97)
    {
        return vec2<i32>(i32(-1));
    }
    var _S98 : vec4<u32> = (textureLoad(reservoir_prev, (_S95), (u32(0)), 0));
    var _S99 : Domain = (previousDomain((_S95)));
    var _S100 : bool = (_S99.hit.instance_index) == (dom_1.hit.instance_index);
    if(_S100)
    {
        var _S101 : f32 = distance(_S99.x1, dom_1.x1);
        var _S102 : f32 = dom_1.hit.distance * 8.0f;
        var _S103 : vec2<u32> = (uniforms_uint.render_size);
        _S90 = _S101 <= (_S102 / f32(_S103.x));
    }
    else
    {
        _S90 = false;
    }
    if(_S90)
    {
        return _S95;
    }
    var _S104 : vec2<f32> = vec2<f32>(p_4 + _S95) + vec2<f32>(1.0f);
    var _S105 : vec2<f32> = pixelOf_0(_S99.x1, false);
    var _S106 : vec2<i32> = vec2<i32>(floor(_S104 - _S105));
    var _S107 : vec2<i32> = vec2<i32>(i32(-1));
    var _S108 : bool = previousValid_0(_S106);
    var _S109 : vec2<i32> = select(_S107, _S106, _S108);
    return _S109;
}

fn sampleNeighbor_0( p_5 : vec2<i32>,  seed_3 : u32) -> vec2<i32>
{
    var _S110 : bool = ((false));
    if(_S110)
    {
        var _S111 : vec2<i32> = vec2<i32>(i32(-1));
        var _S112 : bool = previousValid_0(p_5);
        var _S113 : vec2<i32> = select(_S111, p_5, _S112);
        return _S113;
    }
    var _S114 : vec3<f32> = vec3<f32>(0.0f);
    var _S115 : Domain = Domain_x24init_0(_S114, _S114, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_2 : Domain = _S115;
    var _S116 : vec2<u32> = (uniforms_uint.render_size);
    var _S117 : bool = (any((p_5 >= vec2<i32>(_S116))));
    var _S118 : bool;
    if(_S117)
    {
        _S118 = true;
    }
    else
    {
        var _S119 : bool = (storedDomain(reservoir_initial, (p_5), &(dom_2)));
        _S118 = !_S119;
    }
    if(_S118)
    {
        return vec2<i32>(i32(-1));
    }
    var _S120 : vec2<i32> = temporalNeighbor_0(p_5, dom_2, seed_3);
    return _S120;
}

fn storedNeighbor_0( p_6 : vec2<i32>) -> vec2<i32>
{
    var _S121 : Reservoir = (loadReservoir(reservoir_initial, (p_6)));
    var _S122 : vec2<i32> = sampleNeighbor_0(p_6, _S121.seed);
    return _S122;
}

fn temporalJob_0( p_7 : vec2<i32>,  q_2 : vec2<i32>,  t_7 : u32,  job_2 : ptr<function, ShiftJob>,  target_0 : bool) -> bool
{
    var _S123 : bool = t_7 > u32(1);
    var _S124 : bool;
    if(_S123)
    {
        _S124 = true;
    }
    else
    {
        var _S125 : vec2<u32> = (uniforms_uint.render_size);
        _S124 = (any((p_7 >= vec2<i32>(_S125))));
    }
    if(_S124)
    {
        _S124 = true;
    }
    else
    {
        var _S126 : bool = ((false));
        _S124 = _S126;
    }
    if(_S124)
    {
        _S124 = true;
    }
    else
    {
        _S124 = (q_2.x) < i32(0);
    }
    if(_S124)
    {
        return false;
    }
    var _S127 : bool = t_7 == u32(0);
    if(_S127)
    {
        var _S128 : Reservoir = (loadReservoir(reservoir_prev, (q_2)));
        (*job_2).r = _S128;
        var _S129 : bool = ((*job_2).r.w) > 0.0f;
        if(_S129)
        {
            var _S130 : bool = !target_0;
            if(_S130)
            {
                _S124 = true;
            }
            else
            {
                var _S131 : Domain = (*job_2).dom;
                var _S132 : bool = (storedDomain(reservoir_initial, (p_7), &(_S131)));
                (*job_2).dom = _S131;
                _S124 = _S132;
            }
        }
        else
        {
            _S124 = false;
        }
        return _S124;
    }
    var _S133 : Reservoir = (loadReservoir(reservoir_initial, (p_7)));
    (*job_2).r = _S133;
    var _S134 : bool = !target_0;
    if(_S134)
    {
        var _S135 : bool = ((false));
        _S124 = _S135;
    }
    else
    {
        _S124 = false;
    }
    if(_S124)
    {
        return ((*job_2).r.w) > 0.0f;
    }
    var _S136 : Domain = (previousDomain((q_2)));
    (*job_2).dom = _S136;
    var _S137 : vec3<f32> = vec3<f32>(0.0f);
    var _S138 : Domain = Domain_x24init_0(_S137, _S137, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var own_0 : Domain = _S138;
    var _S139 : bool = ((*job_2).r.w) > 0.0f;
    if(_S139)
    {
        var _S140 : bool = ((false));
        if(_S140)
        {
            _S124 = true;
        }
        else
        {
            var _S141 : bool = (storedDomain(reservoir_initial, (p_7), &(own_0)));
            if(_S141)
            {
                var _S142 : bool = sameDomain_0((*job_2).dom, own_0);
                _S124 = _S142;
            }
            else
            {
                _S124 = false;
            }
            _S124 = !_S124;
        }
    }
    else
    {
        _S124 = false;
    }
    return _S124;
}

fn temporalBins_0( p_8 : vec2<i32>,  _S143 : ptr<function, array<u32, i32(3)>>)
{
    var _S144 : array<u32, i32(3)> = array<u32, i32(3)>( u32(40), u32(40), u32(40) );
    var bins_2 : array<u32, i32(3)>;
    bins_2[i32(0)] = u32(40);
    bins_2[i32(1)] = u32(40);
    bins_2[i32(2)] = u32(40);
    var _S145 : vec2<i32> = storedNeighbor_0(p_8);
    var t_8 : u32 = u32(0);
    loop
    {
        if(t_8 < u32(2))
        {
        }
        else
        {
            break;
        }
        var _S146 : vec3<f32> = vec3<f32>(0.0f);
        var _S147 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S146, _S146, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S146, 0.0f, vec4<u32>(u32(0)), _S146, _S146));
        var job_3 : ShiftJob = _S147;
        var _S148 : bool = temporalJob_0(p_8, _S145, t_8, &(job_3), false);
        if(_S148)
        {
            var _S149 : u32 = shiftBin_0(job_3.r);
            bins_2[t_8] = _S149;
        }
        var t_9 : u32 = t_8 + u32(1);
        t_8 = t_9;
    }
    (*_S143) = bins_2;
    return;
}

fn countShifts_0( bins_3 : array<u32, i32(3)>,  local_invocation_index_1 : u32)
{
    var t_10 : u32 = u32(0);
    loop
    {
        if(t_10 < u32(3))
        {
        }
        else
        {
            break;
        }
        var _S150 : u32 = t_10;
        var _S151 : bool = (bins_3[t_10]) < u32(40);
        if(_S151)
        {
            var _S152 : u32 = atomicAdd(&(bin_jobs_0[bins_3[_S150]]), u32(1));
        }
        var t_11 : u32 = t_10 + u32(1);
        t_10 = t_11;
    }
    workgroupBarrier();
    var _S153 : bool = local_invocation_index_1 < u32(40);
    if(_S153)
    {
        var _S154 : u32 = atomicLoad(&(bin_jobs_0[local_invocation_index_1]));
        var _S155 : bool = _S154 > u32(0);
        if(_S155)
        {
            var _S156 : u32 = (atomicAdd(&shift_queue.counts[(local_invocation_index_1)], (_S154)));
        }
    }
    return;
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
    var _S157 : Selection;
    _S157.r = r_2;
    _S157.w_sum = w_sum_0;
    _S157.color = color_0;
    _S157.random_state = random_state_0;
    _S157.glow = glow_0;
    _S157.sums = sums_0;
    return _S157;
}

fn Shift_x24init_0( f_1 : vec3<f32>,  jac_1 : f32) -> Shift
{
    var _S158 : Shift;
    _S158.f = f_1;
    _S158.jac = jac_1;
    return _S158;
}

fn Ray_x24init_0( origin_0 : vec3<f32>,  unit_direction_0 : vec3<f32>) -> Ray
{
    var _S159 : Ray;
    _S159.origin = origin_0;
    _S159.unit_direction = unit_direction_0;
    return _S159;
}

struct NEEVertex
{
     none : bool,
     pdf : f32,
     origin : vec3<f32>,
     smooth_n : vec3<f32>,
     start : vec3<f32>,
};

fn NEEVertex_x24init_0( none_0 : bool,  pdf_0 : f32,  origin_1 : vec3<f32>,  smooth_n_0 : vec3<f32>,  start_1 : vec3<f32>) -> NEEVertex
{
    var _S160 : NEEVertex;
    _S160.none = none_0;
    _S160.pdf = pdf_0;
    _S160.origin = origin_1;
    _S160.smooth_n = smooth_n_0;
    _S160.start = start_1;
    return _S160;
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
    var _S161 : Vertex;
    _S161.rough = rough_0;
    _S161.lobe = lobe_0;
    _S161.pdf = pdf_1;
    _S161.cos = cos_0;
    _S161.inside = inside_0;
    return _S161;
}

fn Material_x24init_0( albedo_0 : vec3<f32>,  emissive_0 : vec3<f32>,  roughness_0 : f32,  metallic_0 : f32,  transmission_0 : f32,  ior_0 : f32,  absorption_0 : vec3<f32>,  specular_tint_0 : vec3<f32>,  specular_level_0 : f32,  translucent_0 : vec3<f32>,  sheen_0 : vec3<f32>,  sheen_roughness_0 : f32,  anisotropy_0 : f32,  anisotropic_rotation_0 : f32,  tangent_0 : vec3<f32>,  velvet_0 : f32,  dispersion_0 : f32,  coat_0 : f32,  coat_roughness_0 : f32,  coat_ior_0 : f32,  coat_tint_0 : vec3<f32>,  coat_normal_0 : vec3<f32>) -> Material
{
    var _S162 : Material;
    _S162.albedo = albedo_0;
    _S162.emissive = emissive_0;
    _S162.roughness = roughness_0;
    _S162.metallic = metallic_0;
    _S162.transmission = transmission_0;
    _S162.ior = ior_0;
    _S162.absorption = absorption_0;
    _S162.specular_tint = specular_tint_0;
    _S162.specular_level = specular_level_0;
    _S162.translucent = translucent_0;
    _S162.sheen = sheen_0;
    _S162.sheen_roughness = sheen_roughness_0;
    _S162.anisotropy = anisotropy_0;
    _S162.anisotropic_rotation = anisotropic_rotation_0;
    _S162.tangent = tangent_0;
    _S162.velvet = velvet_0;
    _S162.dispersion = dispersion_0;
    _S162.coat = coat_0;
    _S162.coat_roughness = coat_roughness_0;
    _S162.coat_ior = coat_ior_0;
    _S162.coat_tint = coat_tint_0;
    _S162.coat_normal = coat_normal_0;
    return _S162;
}

fn Surface_x24init_0( smooth_n_1 : vec3<f32>,  geometry_n_0 : vec3<f32>,  geometry_offset_0 : f32,  material_0 : Material,  skip_0 : bool,  random_state_1 : u32) -> Surface
{
    var _S163 : Surface;
    _S163.smooth_n = smooth_n_1;
    _S163.geometry_n = geometry_n_0;
    _S163.geometry_offset = geometry_offset_0;
    _S163.material = material_0;
    _S163.skip = skip_0;
    _S163.random_state = random_state_1;
    return _S163;
}

fn noiseOffset( k_0 : u32,  size_0 : u32) -> vec2<u32>
{
    var _S164 : vec2<u32> = vec2<u32>(u32(16));
    return ((((vec2<u32>(k_0 * u32(3242174889), k_0 * u32(2447445414)) >> (_S164))) * vec2<u32>(size_0)) >> (_S164));
}

fn noiseAddress( origin_2 : u32,  bounce_0 : u32) -> u32
{
    var _S165 : vec2<u32> = vec2<u32>((origin_2 & (u32(2047))), (((origin_2 >> (u32(11)))) & (u32(2047))));
    var _S166 : u32 = u32(64) + bounce_0 * u32(17);
    var _S167 : u32 = (fkBlueNoiseSize());
    var _S168 : vec2<u32> = noiseOffset(_S166, _S167);
    var _S169 : vec2<u32> = ((_S165 + _S168) & (vec2<u32>(u32(2047))));
    return ((((_S169.x) | ((((_S169.y) << (u32(11))))))) | (((((origin_2 >> (u32(22)))) << (u32(22))))));
}

fn facingSign( transmission_1 : f32,  face_0 : vec3<f32>,  direction_0 : vec3<f32>) -> f32
{
    var _S170 : bool = transmission_1 > 0.0f;
    var _S171 : bool;
    if(_S170)
    {
        _S171 = true;
    }
    else
    {
        _S171 = (dot(face_0, direction_0)) < 0.0f;
    }
    var _S172 : f32 = select(-1.0f, 1.0f, _S171);
    return _S172;
}

fn facingRay_0( surface_0 : Surface,  dir_1 : vec3<f32>) -> Surface
{
    var _S173 : f32 = facingSign(surface_0.material.transmission, surface_0.geometry_n, dir_1);
    var _S174 : vec3<f32> = vec3<f32>(_S173);
    return Surface_x24init_0(surface_0.smooth_n * _S174, surface_0.geometry_n * _S174, surface_0.geometry_offset, surface_0.material, surface_0.skip, surface_0.random_state);
}

var<private> SPECTRAL_PRIMARIES_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f );
fn upsample( rgb_0 : vec3<f32>,  wavelength_0 : f32) -> f32
{
    var _S175 : f32 = clamp((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S176 : u32 = min(u32(_S175), u32(79));
    var _S177 : u32 = u32(3) * _S176;
    var _S178 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S177], SPECTRAL_PRIMARIES_0[_S177 + u32(1)], SPECTRAL_PRIMARIES_0[_S177 + u32(2)]);
    var _S179 : vec3<f32> = vec3<f32>(SPECTRAL_PRIMARIES_0[_S177 + u32(3)], SPECTRAL_PRIMARIES_0[_S177 + u32(4)], SPECTRAL_PRIMARIES_0[_S177 + u32(5)]);
    return dot(rgb_0, _S178 + (_S179 - _S178) * vec3<f32>((_S175 - f32(_S176))));
}

fn beerLambert( distance_1 : f32,  absorption_1 : vec3<f32>) -> vec3<f32>
{
    var _S180 : vec3<f32> = max(absorption_1, vec3<f32>(0.0000152587890625f));
    return exp(vec3<f32>(distance_1) * log(_S180));
}

fn dispersive( material_1 : Material) -> bool
{
    var _S181 : bool = (material_1.dispersion) > 0.0f;
    var _S182 : bool;
    if(_S181)
    {
        _S182 = (material_1.ior) != 1.0f;
    }
    else
    {
        _S182 = false;
    }
    return _S182;
}

fn stream( seed_4 : u32,  index_0 : u32) -> u32
{
    var _S183 : u32 = hash(index_0);
    var _S184 : u32 = hash((seed_4 ^ (_S183)));
    return _S184;
}

struct Random
{
     state : u32,
     value : f32,
};

fn Random_x24init_0( state_0 : u32,  value_0 : f32) -> Random
{
    var _S185 : Random;
    _S185.state = state_0;
    _S185.value = value_0;
    return _S185;
}

fn pcg( state_1 : u32) -> Random
{
    var _S186 : u32 = state_1 * u32(747796405) + u32(2891336453);
    var _S187 : u32 = hash(state_1);
    return Random_x24init_0(_S186, f32(_S187) / 4.294967296e+09f);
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
        var _S188 : u32 = (low_0 + high_0 + u32(1)) / u32(2);
        var _S189 : bool = (WAVELENGTH_CDF_0[_S188]) <= u_0;
        if(_S189)
        {
            low_0 = _S188;
        }
        else
        {
            var _S190 : u32 = _S188 - u32(1);
            high_0 = _S190;
        }
    }
    var _S191 : u32 = low_0;
    var _S192 : f32 = WAVELENGTH_CDF_0[low_0 + u32(1)] - WAVELENGTH_CDF_0[low_0];
    return vec2<f32>(0.37999999523162842f + 0.00499999988824129f * (f32(low_0) + (u_0 - WAVELENGTH_CDF_0[_S191]) / _S192), _S192 / 0.00499999988824129f);
}

var<private> WAVELENGTH_WEIGHTS_0 : array<f32, i32(243)> = array<f32, i32(243)>( 0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f );
fn wavelengthWeights( wavelength_1 : f32) -> vec3<f32>
{
    var _S193 : f32 = clamp((wavelength_1 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    var _S194 : u32 = min(u32(_S193), u32(79));
    var _S195 : u32 = u32(3) * _S194;
    var _S196 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S195], WAVELENGTH_WEIGHTS_0[_S195 + u32(1)], WAVELENGTH_WEIGHTS_0[_S195 + u32(2)]);
    var _S197 : vec3<f32> = vec3<f32>(WAVELENGTH_WEIGHTS_0[_S195 + u32(3)], WAVELENGTH_WEIGHTS_0[_S195 + u32(4)], WAVELENGTH_WEIGHTS_0[_S195 + u32(5)]);
    return _S196 + (_S197 - _S196) * vec3<f32>((_S193 - f32(_S194)));
}

fn atWavelength( material_2 : Material,  wavelength_2 : f32) -> Material
{
    var at_0 : Material = material_2;
    var _S198 : f32 = upsample(material_2.albedo, wavelength_2);
    var _S199 : vec3<f32> = vec3<f32>(_S198);
    at_0.albedo = _S199;
    var _S200 : f32 = upsample(material_2.emissive, wavelength_2);
    var _S201 : vec3<f32> = vec3<f32>(_S200);
    at_0.emissive = _S201;
    var _S202 : f32 = upsample(material_2.absorption, wavelength_2);
    var _S203 : vec3<f32> = vec3<f32>(_S202);
    at_0.absorption = _S203;
    var _S204 : f32 = upsample(material_2.specular_tint, wavelength_2);
    var _S205 : vec3<f32> = vec3<f32>(_S204);
    at_0.specular_tint = _S205;
    var _S206 : f32 = upsample(material_2.translucent, wavelength_2);
    var _S207 : vec3<f32> = vec3<f32>(_S206);
    at_0.translucent = _S207;
    var _S208 : f32 = upsample(material_2.sheen, wavelength_2);
    var _S209 : vec3<f32> = vec3<f32>(_S208);
    at_0.sheen = _S209;
    var _S210 : f32 = upsample(material_2.coat_tint, wavelength_2);
    var _S211 : vec3<f32> = vec3<f32>(_S210);
    at_0.coat_tint = _S211;
    return at_0;
}

fn pathMaterial( material_3 : Material,  wavelength_3 : f32) -> Material
{
    var _S212 : Material;
    if(wavelength_3 > 0.0f)
    {
        var _S213 : Material = atWavelength(material_3, wavelength_3);
        _S212 = _S213;
    }
    else
    {
        _S212 = material_3;
    }
    return _S212;
}

fn rgb_to_greyscale( rgb_1 : vec3<f32>) -> f32
{
    return dot(rgb_1, vec3<f32>(0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

fn isTranslucent_0( material_4 : Material) -> bool
{
    var _S214 : f32 = rgb_to_greyscale(material_4.translucent);
    return _S214 > 0.0f;
}

fn dispersedIor( ior_1 : f32,  dispersion_1 : f32,  wavelength_4 : f32) -> f32
{
    var _S215 : bool = !(dispersion_1 > 0.0f);
    if(_S215)
    {
        return ior_1;
    }
    var _S216 : f32 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_1 + _S216 * (1.0f / (wavelength_4 * wavelength_4) - 2.89662933349609375f);
}

fn vertexEta( material_5 : Material,  n_dot_v_0 : f32) -> vec2<f32>
{
    var _S217 : bool = n_dot_v_0 < 0.0f;
    var _S218 : f32 = select(1.0f, material_5.ior, _S217);
    var _S219 : f32 = select(material_5.ior, 1.0f, _S217);
    return vec2<f32>(_S218, _S219);
}

fn wavelengthEta( material_6 : Material,  n_dot_v_1 : f32,  wavelength_5 : f32) -> vec2<f32>
{
    var refractive_0 : Material = material_6;
    var _S220 : bool = wavelength_5 > 0.0f;
    if(_S220)
    {
        var _S221 : f32 = dispersedIor(material_6.ior, material_6.dispersion, wavelength_5);
        refractive_0.ior = _S221;
    }
    var _S222 : vec2<f32> = vertexEta(refractive_0, n_dot_v_1);
    return _S222;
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
    var _S223 : AnisotropicFrame;
    _S223.tangent = tangent_1;
    _S223.alphas = alphas_0;
    return _S223;
}

fn tangentToWorld( v_0 : vec3<f32>,  n_0 : vec3<f32>) -> vec3<f32>
{
    const a_1 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S224 : bool = (abs(dot(n_0, a_1))) > 0.9999847412109375f;
    var a_2 : vec3<f32>;
    if(_S224)
    {
        const _S225 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_2 = _S225;
    }
    else
    {
        a_2 = a_1;
    }
    var _S226 : vec3<f32> = (normalize((cross(n_0, a_2))));
    var _S227 : vec3<f32> = cross(n_0, _S226);
    return vec3<f32>(v_0.x) * _S226 + vec3<f32>(v_0.y) * n_0 + vec3<f32>(v_0.z) * _S227;
}

fn anisotropicFrame( material_7 : Material,  n_i_0 : vec3<f32>) -> AnisotropicFrame
{
    var _S228 : vec3<f32>;
    var _S229 : f32 = material_7.roughness;
    var _S230 : f32 = _S229 * _S229;
    var _S231 : bool = (material_7.anisotropy) == 0.0f;
    var _S232 : bool;
    if(_S231)
    {
        _S232 = true;
    }
    else
    {
        _S232 = !(_S230 > 0.0f);
    }
    if(_S232)
    {
        return AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f));
    }
    loop
    {
        var _S233 : vec3<f32> = material_7.tangent - n_i_0 * vec3<f32>(dot(n_i_0, material_7.tangent));
        var _S234 : bool = (dot(_S233, _S233)) > 0.0f;
        if(_S234)
        {
            var _S235 : vec3<f32> = (normalize((_S233)));
            _S228 = _S235;
            break;
        }
        var _S236 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_i_0);
        var _S237 : vec3<f32> = (normalize((_S236)));
        _S228 = _S237;
        break;
    }
    var _S238 : f32 = 6.28318548202514648f * material_7.anisotropic_rotation;
    var _S239 : f32 = sqrt(1.0f - 0.89999997615814209f * abs(material_7.anisotropy));
    var _S240 : f32 = 1.0f / _S239;
    var _S241 : bool = (material_7.anisotropy) < 0.0f;
    var _S242 : f32 = select(_S239, _S240, _S241);
    return AnisotropicFrame_x24init_0(_S228 * vec3<f32>(cos(_S238)) + cross(n_i_0, _S228) * vec3<f32>(sin(_S238)), vec2<f32>(_S230 / _S242, _S230 * _S242));
}

fn noiseTexel_0( address_0 : u32,  variable_0 : u32) -> u32
{
    var _S243 : u32 = (address_0 >> (u32(22)));
    var _S244 : u32 = _S243 / u32(32);
    var _S245 : u32 = (fkBlueNoiseSize());
    var _S246 : u32 = (variable_0 & (u32(2147483647)));
    var _S247 : u32 = stream(_S244, _S246);
    var _S248 : vec2<u32> = vec2<u32>((address_0 & (u32(2047))), (((address_0 >> (u32(11)))) & (u32(2047))));
    var _S249 : vec2<u32> = noiseOffset(_S246, _S245);
    var _S250 : vec2<u32> = _S248 + _S249;
    var _S251 : vec2<u32> = noiseOffset(u32(4096) + _S244, _S245);
    var _S252 : vec2<u32> = ((_S250 + _S251 + vec2<u32>(_S247, (_S247 >> (u32(16))))) & (vec2<u32>((_S245 - u32(1)))));
    var _S253 : u32 = (fkBlueNoise((_S252.x), (_S252.y), ((_S243 + (((_S244 * u32(2654435769)) >> (u32(27))))) % u32(32))));
    return _S253;
}

fn noiseValue_0( rank_0 : u32) -> f32
{
    return (f32((rank_0 & (u32(65535)))) + 0.5f) / 6.5536e+04f;
}

fn drawPair( address_1 : u32,  variable_1 : u32) -> vec2<f32>
{
    var _S254 : u32 = noiseTexel_0(address_1, variable_1);
    var _S255 : bool = _S254 == u32(4294967295);
    if(_S255)
    {
        var _S256 : u32 = stream(address_1, variable_1);
        var _S257 : Random = pcg(_S256);
        var _S258 : Random = pcg(_S257.state);
        return vec2<f32>(_S257.value, _S258.value);
    }
    var _S259 : f32 = noiseValue_0(_S254);
    var _S260 : f32 = noiseValue_0((_S254 >> (u32(16))));
    return vec2<f32>(_S259, _S260);
}

fn anisotropicLocal( w_1 : vec3<f32>,  t_12 : vec3<f32>,  n_1 : vec3<f32>) -> vec3<f32>
{
    return vec3<f32>(dot(w_1, t_12), dot(w_1, cross(n_1, t_12)), dot(w_1, n_1));
}

fn sampleGGXVNDF( Ve_0 : vec3<f32>,  alpha_0 : f32,  U1_0 : f32,  U2_0 : f32) -> vec3<f32>
{
    var _S261 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z))));
    var _S262 : f32 = _S261.x;
    var _S263 : f32 = _S261.y;
    var _S264 : f32 = _S262 * _S262 + _S263 * _S263;
    const _S265 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
    var _S266 : vec3<f32> = vec3<f32>(- _S263, _S262, 0.0f);
    var _S267 : f32 = (inverseSqrt((_S264)));
    var _S268 : vec3<f32> = _S266 * vec3<f32>(_S267);
    var _S269 : bool = _S264 > 0.0f;
    var _S270 : vec3<f32> = select(_S265, _S268, _S269);
    var _S271 : vec3<f32> = cross(_S261, _S270);
    var _S272 : f32 = sqrt(U1_0);
    var _S273 : f32 = 6.28318548202514648f * U2_0;
    var _S274 : f32 = _S272 * cos(_S273);
    var t2_0 : f32 = _S272 * sin(_S273);
    var _S275 : f32 = 0.5f * (1.0f + _S261.z);
    var t2_1 : f32 = (1.0f - _S275) * sqrt(max(0.0f, 1.0f - _S274 * _S274)) + _S275 * t2_0;
    var _S276 : vec3<f32> = vec3<f32>(_S274) * _S270 + vec3<f32>(t2_1) * _S271;
    var _S277 : f32 = ((_S274));
    var _S278 : f32 = ((_S274));
    var _S279 : vec3<f32> = _S276 + vec3<f32>(sqrt(max(0.0f, 1.0f - _S277 * _S278 - t2_1 * t2_1))) * _S261;
    var _S280 : vec3<f32> = (normalize((vec3<f32>(alpha_0 * _S279.x, alpha_0 * _S279.y, max(0.0f, _S279.z)))));
    return _S280;
}

fn sampleHalfVector( v_1 : vec3<f32>,  n_i_1 : vec3<f32>,  alpha_1 : f32,  frame_0 : AnisotropicFrame,  random_state_2 : ptr<function, u32>,  first_0 : u32) -> vec3<f32>
{
    var _S281 : vec2<f32> = drawPair((*random_state_2), first_0);
    var _S282 : bool = !((frame_0.alphas.x) > 0.0f);
    var tangent_2 : vec3<f32>;
    var alphas_1 : vec2<f32>;
    if(_S282)
    {
        const a_3 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
        var _S283 : bool = (abs(dot(n_i_1, a_3))) > 0.9999847412109375f;
        if(_S283)
        {
            const _S284 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
            tangent_2 = _S284;
        }
        else
        {
            tangent_2 = a_3;
        }
        var _S285 : vec3<f32> = (normalize((cross(n_i_1, tangent_2))));
        var _S286 : vec2<f32> = vec2<f32>(alpha_1);
        tangent_2 = _S285;
        alphas_1 = _S286;
    }
    else
    {
        tangent_2 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    var _S287 : vec3<f32> = anisotropicLocal(v_1, tangent_2, n_i_1);
    var _S288 : f32 = alphas_1.x;
    var _S289 : f32 = alphas_1.y;
    var _S290 : vec3<f32> = sampleGGXVNDF(vec3<f32>(_S288 * _S287.x, _S289 * _S287.y, _S287.z), 1.0f, _S281.x, _S281.y);
    var _S291 : vec3<f32> = (normalize((vec3<f32>(_S288 * _S290.x, _S289 * _S290.y, _S290.z))));
    return vec3<f32>(_S291.x) * tangent_2 + vec3<f32>(_S291.y) * cross(n_i_1, tangent_2) + vec3<f32>(_S291.z) * n_i_1;
}

struct CoatFrame
{
     normal : vec3<f32>,
     alpha : f32,
     ior : f32,
};

fn CoatFrame_x24init_0( normal_0 : vec3<f32>,  alpha_2 : f32,  ior_2 : f32) -> CoatFrame
{
    var _S292 : CoatFrame;
    _S292.normal = normal_0;
    _S292.alpha = alpha_2;
    _S292.ior = ior_2;
    return _S292;
}

fn coatFrame( material_8 : Material,  n_2 : vec3<f32>) -> CoatFrame
{
    var _S293 : CoatFrame = CoatFrame_x24init_0(vec3<f32>(0.0f), 0.0f, 0.0f);
    var _S294 : bool = (material_8.coat) > 0.0f;
    var frame_1 : CoatFrame;
    if(_S294)
    {
        var _S295 : vec3<f32> = material_8.coat_normal;
        var _S296 : bool = (dot(_S295, _S295)) > 0.0f;
        var n_c_0 : vec3<f32>;
        if(_S296)
        {
            var _S297 : vec3<f32> = (normalize((material_8.coat_normal)));
            n_c_0 = _S297;
        }
        else
        {
            n_c_0 = n_2;
        }
        var _S298 : f32 = (sign((dot(n_c_0, n_2))));
        var _S299 : f32 = material_8.coat_roughness;
        var _S300 : CoatFrame = CoatFrame_x24init_0(n_c_0 * vec3<f32>(_S298), _S299 * _S299, max(material_8.coat_ior, 1.00999999046325684f));
        frame_1 = _S300;
    }
    else
    {
        frame_1 = _S293;
    }
    return frame_1;
}

fn coatHalf( v_2 : vec3<f32>,  coat_frame_0 : CoatFrame,  random_state_3 : u32) -> vec3<f32>
{
    var _S301 : bool = !((dot(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S301)
    {
        return vec3<f32>(0.0f);
    }
    var state_2 : u32 = random_state_3;
    var _S302 : vec3<f32> = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(vec3<f32>(0.0f), vec2<f32>(0.0f)), &(state_2), u32(1));
    return _S302;
}

fn Facets_x24init_0( h_0 : vec3<f32>,  coat_h_0 : vec3<f32>) -> Facets
{
    var _S303 : Facets;
    _S303.h = h_0;
    _S303.coat_h = coat_h_0;
    return _S303;
}

fn drawFacets( in_dir_0 : vec3<f32>,  n_3 : vec3<f32>,  material_9 : Material,  random_state_4 : u32) -> Facets
{
    var _S304 : vec3<f32> = ((-(in_dir_0)));
    var _S305 : f32 = (sign((dot(n_3, _S304))));
    var _S306 : vec3<f32> = n_3 * vec3<f32>(_S305);
    var state_3 : u32 = random_state_4;
    var _S307 : f32 = material_9.roughness;
    var _S308 : f32 = _S307 * _S307;
    var _S309 : AnisotropicFrame = anisotropicFrame(material_9, _S306);
    var _S310 : vec3<f32> = sampleHalfVector(_S304, _S306, _S308, _S309, &(state_3), u32(0));
    var _S311 : CoatFrame = coatFrame(material_9, _S306);
    var _S312 : vec3<f32> = coatHalf(_S304, _S311, random_state_4);
    return Facets_x24init_0(_S310, _S312);
}

fn fresnel( cos_theta_0 : f32,  eta_i_0 : f32,  eta_o_0 : f32) -> f32
{
    var _S313 : f32 = sqrt(max(0.0f, 1.0f - cos_theta_0 * cos_theta_0));
    var _S314 : f32 = eta_i_0 / eta_o_0 * _S313;
    var _S315 : bool = _S314 < 1.0f;
    var kr_0 : f32;
    if(_S315)
    {
        var _S316 : f32 = sqrt(max(0.0f, 1.0f - _S314 * _S314));
        var _S317 : bool = eta_i_0 == eta_o_0;
        var _S318 : f32 = select(_S316, cos_theta_0, _S317);
        var _S319 : f32 = eta_o_0 * cos_theta_0;
        var _S320 : f32 = eta_i_0 * _S318;
        var _S321 : f32 = (_S319 - _S320) / (_S319 + _S320);
        var _S322 : f32 = eta_i_0 * cos_theta_0;
        var _S323 : f32 = eta_o_0 * _S318;
        var _S324 : f32 = (_S322 - _S323) / (_S322 + _S323);
        var _S325 : f32 = (_S321 * _S321 + _S324 * _S324) / 2.0f;
        kr_0 = _S325;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

fn neeDecision( material_10 : Material,  n_dot_v_2 : f32,  eta_i_1 : f32,  eta_o_1 : f32) -> bool
{
    var _S326 : f32 = fresnel(abs(n_dot_v_2), eta_i_1, eta_o_1);
    var _S327 : vec3<f32> = (mix((vec3<f32>(_S326)), (material_10.albedo), (material_10.metallic)));
    var _S328 : f32 = rgb_to_greyscale(_S327);
    var _S329 : f32 = max((1.0f - _S328) * (1.0f - material_10.metallic) * (1.0f - material_10.transmission), 0.0f);
    var _S330 : bool = _S329 > 0.03999999910593033f;
    var _S331 : bool;
    if(_S330)
    {
        _S331 = true;
    }
    else
    {
        _S331 = (material_10.roughness) > 0.10000000149011612f;
    }
    return _S331;
}

fn emitted_0( emissive_1 : vec3<f32>,  dir_2 : vec3<f32>,  n_4 : vec3<f32>) -> vec3<f32>
{
    var _S332 : f32 = (sign((dot((vec3<f32>(0) - dir_2), n_4))));
    var _S333 : vec3<f32> = emissive_1 * vec3<f32>(max(_S332, 0.0f));
    var _S334 : bool = ((false));
    var _S335 : vec3<f32> = select(_S333, emissive_1, _S334);
    return _S335;
}

fn arrivalLobe_0( b_1 : u32,  prev_lobe_0 : u32) -> u32
{
    var _S336 : bool = b_1 > u32(0);
    var _S337 : u32 = select(u32(3), prev_lobe_0, _S336);
    return _S337;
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
    var _S338 : f32 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    var _S339 : bool = cos_a_0 > cos_b_0;
    var _S340 : f32 = select(_S338, 1.0f, _S339);
    return _S340;
}

fn importance( node_0 : LightBounds,  p_9 : vec3<f32>,  normal_1 : vec3<f32>) -> f32
{
    var _S341 : vec3<f32> = (node_0.low + node_0.high) * vec3<f32>(0.5f);
    var _S342 : vec3<f32> = node_0.high - node_0.low;
    var _S343 : vec3<f32> = p_9 - _S341;
    var _S344 : vec3<f32> = (normalize((_S343)));
    var _S345 : f32 = dot(_S343, _S343);
    var _S346 : f32 = dot(_S342, _S342) / 4.0f;
    var _S347 : f32 = abs(dot(node_0.w, _S344));
    var _S348 : f32 = sine(node_0.cos_theta_o);
    var _S349 : f32 = sqrt(max(1.0f - _S346 / _S345, 0.0f));
    var _S350 : bool = _S345 < _S346;
    var _S351 : f32 = select(_S349, -1.0f, _S350);
    var _S352 : f32 = sine(_S351);
    var _S353 : f32 = sine(_S347);
    var _S354 : f32 = cosSubClamped(_S353, _S347, _S348, node_0.cos_theta_o);
    var _S355 : f32 = sine(_S347);
    var _S356 : f32 = _S355 * node_0.cos_theta_o - _S347 * _S348;
    var _S357 : bool = _S347 > (node_0.cos_theta_o);
    var _S358 : f32 = select(_S356, 0.0f, _S357);
    var _S359 : f32 = cosSubClamped(_S358, _S354, _S352, _S351);
    var _S360 : bool = _S359 <= 0.0f;
    if(_S360)
    {
        return 0.0f;
    }
    var _S361 : f32 = - dot(_S344, normal_1);
    var _S362 : f32 = node_0.phi * _S359 / max(_S345, _S346);
    var _S363 : f32 = sine(_S361);
    var _S364 : f32 = cosSubClamped(_S363, _S361, _S352, _S351);
    var _S365 : bool = (dot(normal_1, normal_1)) == 0.0f;
    var _S366 : f32 = select(_S364, 1.0f, _S365);
    return max(_S362 * _S366, 0.0f);
}

fn childShare( first_1 : LightBounds,  second_0 : LightBounds,  p_10 : vec3<f32>,  normal_2 : vec3<f32>,  child_0 : u32) -> f32
{
    var _S367 : f32 = importance(first_1, p_10, normal_2);
    var _S368 : f32 = importance(second_0, p_10, normal_2);
    var _S369 : vec2<f32> = vec2<f32>(_S367, _S368);
    var _S370 : f32 = _S369[child_0] / (_S367 + _S368);
    var _S371 : bool = (_S369[child_0]) > 0.0f;
    var _S372 : f32 = select(0.0f, _S370, _S371);
    return _S372;
}

fn sphereDensity( center_0 : vec3<f32>,  radius_0 : f32,  p_11 : vec3<f32>) -> f32
{
    var _S373 : vec3<f32> = center_0 - p_11;
    var _S374 : f32 = radius_0 * radius_0 / dot(_S373, _S373);
    var _S375 : bool = _S374 >= 1.0f;
    if(_S375)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + sqrt(1.0f - _S374)) / (6.28318548202514648f * _S374);
}

fn solidAngle( probability_0 : f32,  normal_3 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    var _S376 : f32 = dot(toward_0, toward_0);
    return 2.0f * probability_0 * _S376 * sqrt(_S376) / abs(dot(normal_3, toward_0));
}

fn lightPdf_0( origin_3 : vec3<f32>,  smooth_n_2 : vec3<f32>,  start_2 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S377 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S378 : vec2<u32> = _S377.xy;
    var n_5 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S378;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S379 : vec4<u32> = (access_light_tree(4u + 4u * (n_5)));
        if((_S379.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S380 : u32 = (access_light_tree(3u + 4u * (n_5)).w);
        var _S381 : u32 = n_5 + u32(1);
        var _S382 : LightBounds = (lightBounds((_S381)));
        var _S383 : LightBounds = (lightBounds((_S380)));
        var _S384 : u32 = trail_0.x;
        var _S385 : u32 = (_S384 & (u32(1)));
        var _S386 : f32 = childShare(_S382, _S383, origin_3, smooth_n_2, _S385);
        var probability_2 : f32 = probability_1 * _S386;
        var _S387 : bool = _S385 == u32(1);
        var _S388 : u32 = select(_S381, _S380, _S387);
        var _S389 : u32 = trail_0.y;
        var _S390 : vec2<u32> = vec2<u32>((((_S384 >> (u32(1)))) | (((_S389 << (u32(31)))))), (_S389 >> (u32(1))));
        n_5 = _S388;
        trail_0 = _S390;
        probability_1 = probability_2;
    }
    var _S391 : bool = (((_S377).z == (n_5)));
    var _S392 : bool = !_S391;
    var _S393 : bool;
    if(_S392)
    {
        _S393 = true;
    }
    else
    {
        var _S394 : LightBounds = (lightBounds((n_5)));
        var _S395 : f32 = importance(_S394, origin_3, smooth_n_2);
        _S393 = !(_S395 > 0.0f);
    }
    if(_S393)
    {
        _S393 = true;
    }
    else
    {
        var _S396 : bool = (dot(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S396)
        {
            _S393 = !((dot(smooth_n_2, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S393 = false;
        }
    }
    if(_S393)
    {
        return 0.0f;
    }
    var _S397 : vec4<u32> = (access_light_tree(4u + 4u * (n_5)));
    var _S398 : bool = ((true));
    if(_S398)
    {
        _S393 = (_S397.x) == u32(2);
    }
    else
    {
        _S393 = false;
    }
    var _S399 : u32 = _S397.w;
    var _S400 : bool = ((true));
    var _S401 : u32 = select(u32(0), _S399, _S400);
    var _S402 : bool;
    if(_S393)
    {
        _S402 = _S401 == u32(0);
    }
    else
    {
        _S402 = false;
    }
    if(_S402)
    {
        var _S403 : Light = (lights[(_S397.y)]);
        var _S404 : f32 = sphereDensity(_S403.position, _S403.variance, start_2);
        return probability_1 * _S404;
    }
    var _S405 : bool = !_S393;
    var triangle_index_1 : u32;
    if(_S405)
    {
        var _S406 : u32 = ((instance_uint[(_S397.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S407 : u32 = _S406 + _S397.z;
        triangle_index_1 = _S407;
    }
    else
    {
        triangle_index_1 = u32(4294967295);
    }
    var _S408 : mat3x3<f32> = (worldTriangle((_S397.y), (triangle_index_1)));
    var _S409 : vec3<f32> = cross(_S408[i32(1)] - _S408[i32(0)], _S408[i32(2)] - _S408[i32(0)]);
    var _S410 : bool = _S401 == u32(1);
    var _S411 : f32 = select(1.0f, 8.0f, _S410);
    var _S412 : bool = _S401 == u32(2);
    var _S413 : f32 = select(_S411, 6.28318548202514648f, _S412);
    var _S414 : f32 = solidAngle(probability_1, _S409 * vec3<f32>(_S413), light_point_0 - start_2);
    return _S414;
}

fn powerHeuristic( a_4 : f32,  b_2 : f32) -> f32
{
    var _S415 : f32 = 1.0f / (1.0f + b_2 / a_4 * (b_2 / a_4));
    var _S416 : bool = b_2 > 0.0f;
    var _S417 : f32 = select(1.0f, _S415, _S416);
    return _S417;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_1 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S418 : u32 = (lightSlot((hit_1)));
    var _S419 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S418, light_point_1);
    var _S420 : f32 = powerHeuristic(vertex_0.pdf, _S419);
    return _S420;
}

fn pathColor( f_2 : vec3<f32>,  weight_0 : vec3<f32>,  wavelength_6 : f32) -> vec3<f32>
{
    var _S421 : bool = wavelength_6 > 0.0f;
    if(_S421)
    {
        var _S422 : f32 = upsample(f_2, wavelength_6);
        return weight_0 * vec3<f32>(_S422);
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

fn TreeSample_x24init_0( dir_3 : vec3<f32>,  radiance_1 : vec3<f32>,  density_0 : f32,  random_state_5 : u32) -> TreeSample
{
    var _S423 : TreeSample;
    _S423.dir = dir_3;
    _S423.radiance = radiance_1;
    _S423.density = density_0;
    _S423.random_state = random_state_5;
    return _S423;
}

fn draw( address_2 : u32,  variable_2 : u32) -> Random
{
    var _S424 : u32 = noiseTexel_0(address_2, variable_2);
    var _S425 : bool = ((variable_2 & (u32(2147483648)))) != u32(0);
    var _S426 : bool = _S424 == u32(4294967295);
    if(_S426)
    {
        var _S427 : u32 = stream(address_2, (variable_2 & (u32(2147483647))));
        var _S428 : Random = pcg(_S427);
        if(_S425)
        {
            var _S429 : Random = pcg(_S428.state);
            return Random_x24init_0(address_2, _S429.value);
        }
        return Random_x24init_0(address_2, _S428.value);
    }
    var _S430 : u32 = select(u32(0), u32(16), _S425);
    var _S431 : f32 = noiseValue_0((_S424 >> (_S430)));
    return Random_x24init_0(address_2, _S431);
}

fn pickChild( first_2 : LightBounds,  second_1 : LightBounds,  p_12 : vec3<f32>,  normal_4 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S432 : f32 = importance(first_2, p_12, normal_4);
    var _S433 : f32 = importance(second_1, p_12, normal_4);
    var _S434 : vec2<f32> = vec2<f32>(_S432, _S433);
    var _S435 : bool = _S432 == 0.0f;
    var _S436 : bool;
    if(_S435)
    {
        _S436 = _S433 == 0.0f;
    }
    else
    {
        _S436 = false;
    }
    if(_S436)
    {
        return u32(2);
    }
    var _S437 : f32 = _S432 + _S433;
    var _S438 : bool = _S433 > 0.0f;
    if(_S438)
    {
        _S436 = ((*pick_0) * _S437) >= _S432;
    }
    else
    {
        _S436 = false;
    }
    var _S439 : u32 = select(u32(0), u32(1), _S436);
    var _S440 : f32 = min(((*pick_0) * _S437 - f32(_S439) * _S432) / _S434[_S439], 0.99999994039535522f);
    (*pick_0) = _S440;
    var _S441 : f32 = (*probability_3) * (_S434[_S439] / _S437);
    (*probability_3) = _S441;
    return _S439;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_13 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S442 : vec3<f32> = center_1 - p_13;
    var _S443 : f32 = radius_1 * radius_1 / dot(_S442, _S442);
    var _S444 : f32 = u1_0 * _S443 / (1.0f + sqrt(max(1.0f - _S443, 0.0f)));
    var _S445 : f32 = 2.0f * u1_0;
    var _S446 : bool = _S443 >= 1.0f;
    var _S447 : f32 = select(_S444, _S445, _S446);
    var _S448 : f32 = sqrt(max(_S447 * (2.0f - _S447), 0.0f));
    var _S449 : f32 = 6.28318548202514648f * u2_0;
    var _S450 : vec3<f32> = vec3<f32>(_S448 * cos(_S449), 1.0f - _S447, _S448 * sin(_S449));
    var _S451 : vec3<f32> = (normalize((_S442)));
    var _S452 : vec3<f32> = tangentToWorld(_S450, _S451);
    return _S452;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S453 : vec3<f32> = center_2 - ray_0.origin;
    var _S454 : f32 = dot(_S453, ray_0.unit_direction);
    var _S455 : vec3<f32> = _S453 - vec3<f32>(_S454) * ray_0.unit_direction;
    var _S456 : f32 = dot(_S455, _S455);
    var _S457 : f32 = radius_3 * radius_3;
    var _S458 : bool = _S456 > _S457;
    if(_S458)
    {
        return 4.294967296e+09f;
    }
    var _S459 : f32 = sqrt(_S457 - _S456);
    var _S460 : f32 = _S454 - _S459;
    var _S461 : f32 = _S454 + _S459;
    var _S462 : bool = _S460 > 0.0000152587890625f;
    var _S463 : bool;
    if(_S462)
    {
        _S463 = _S460 < max_len_0;
    }
    else
    {
        _S463 = false;
    }
    if(_S463)
    {
        return _S460;
    }
    var _S464 : bool = _S461 > 0.0000152587890625f;
    if(_S464)
    {
        _S463 = _S461 < max_len_0;
    }
    else
    {
        _S463 = false;
    }
    if(_S463)
    {
        return _S461;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_4 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_offset_1 : f32,  light_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S465 : vec3<f32> = (normalize((light_dir_0)));
    var _S466 : bool = (dot(smooth_n_3, _S465)) < 0.0f;
    if(_S466)
    {
        return vec3<f32>(0.0f);
    }
    var _S467 : vec3<f32> = origin_4 + vec3<f32>(geometry_offset_1) * smooth_n_3;
    var _S468 : Ray = Ray_x24init_0(_S467, _S465);
    var _S469 : f32 = shadowLength(light_dir_0);
    var _S470 : vec3<f32> = (shadowTransmittance((_S468), (_S469)));
    return _S470;
}

fn sampleLightTree_0( origin_5 : vec3<f32>,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  geometry_offset_2 : f32,  sided_0 : bool,  init_random_state_0 : u32) -> TreeSample
{
    var _S471 : Random = draw(init_random_state_0, u32(4));
    var _S472 : vec3<f32> = vec3<f32>(0.0f);
    var _S473 : TreeSample = TreeSample_x24init_0(_S472, _S472, 0.0f, init_random_state_0);
    var sample_0 : TreeSample = _S473;
    var _S474 : vec3<f32> = select(smooth_n_4, _S472, sided_0);
    var _S475 : vec3<f32> = vec3<f32>(geometry_offset_2);
    var _S476 : vec3<f32> = origin_5 + _S475 * smooth_n_4;
    var pick_1 : f32 = _S471.value;
    var probability_4 : f32 = 1.0f;
    var n_6 : u32 = u32(0);
    loop
    {
        var _S477 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
        if((_S477.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S478 : u32 = (access_light_tree(3u + 4u * (n_6)).w);
        var _S479 : u32 = n_6 + u32(1);
        var _S480 : LightBounds = (lightBounds((_S479)));
        var _S481 : LightBounds = (lightBounds((_S478)));
        var _S482 : u32 = pickChild(_S480, _S481, origin_5, _S474, &(pick_1), &(probability_4));
        var _S483 : bool = _S482 > u32(1);
        if(_S483)
        {
            return sample_0;
        }
        var _S484 : bool = _S482 == u32(1);
        var _S485 : u32 = select(_S479, _S478, _S484);
        n_6 = _S485;
    }
    var _S486 : bool = n_6 == u32(0);
    var _S487 : bool;
    if(_S486)
    {
        var _S488 : LightBounds = (lightBounds((u32(0))));
        var _S489 : f32 = importance(_S488, origin_5, _S474);
        _S487 = !(_S489 > 0.0f);
    }
    else
    {
        _S487 = false;
    }
    if(_S487)
    {
        return sample_0;
    }
    var _S490 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
    var _S491 : bool = ((true));
    if(_S491)
    {
        _S487 = (_S490.x) == u32(2);
    }
    else
    {
        _S487 = false;
    }
    var _S492 : u32 = _S490.w;
    var _S493 : bool = ((true));
    var _S494 : u32 = select(u32(0), _S492, _S493);
    var _S495 : bool;
    if(_S487)
    {
        _S495 = _S494 == u32(0);
    }
    else
    {
        _S495 = false;
    }
    var start_3 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    if(_S495)
    {
        var _S496 : Light = (lights[(_S490.y)]);
        if(sided_0)
        {
            var _S497 : f32 = (sign((dot(geometry_n_1, _S496.position - origin_5))));
            var lift_n_1 : vec3<f32> = smooth_n_4 * vec3<f32>(_S497);
            var _S498 : vec3<f32> = origin_5 + _S475 * lift_n_1;
            start_3 = _S498;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_3 = _S476;
            lift_n_0 = smooth_n_4;
        }
        var _S499 : bool = (_S496.variance) == 0.0f;
        if(_S499)
        {
            var _S500 : vec3<f32> = _S496.position - start_3;
            var _S501 : vec3<f32> = (normalize((_S500)));
            sample_0.dir = _S501;
            var _S502 : vec3<f32> = _S496.color * vec3<f32>(_S496.intensity) / vec3<f32>((dot(_S500, _S500) * probability_4));
            sample_0.radiance = _S502;
            shadow_1 = _S500;
        }
        else
        {
            var _S503 : vec2<f32> = drawPair(init_random_state_0, u32(5));
            var _S504 : vec3<f32> = sampleSphere(_S496.position, _S496.variance, start_3, _S503.x, _S503.y);
            sample_0.dir = _S504;
            var _S505 : f32 = sphereDensity(_S496.position, _S496.variance, start_3);
            var _S506 : f32 = probability_4 * _S505;
            sample_0.density = _S506;
            var _S507 : vec3<f32> = pointLightRadiance(_S496.color, _S496.intensity, _S496.variance);
            var _S508 : vec3<f32> = _S507 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S508;
            var _S509 : f32 = raySphere_0(_S496.position, _S496.variance, Ray_x24init_0(start_3, sample_0.dir), 4.294967296e+09f);
            var _S510 : vec3<f32> = sample_0.dir * vec3<f32>(_S509);
            shadow_1 = _S510;
        }
    }
    else
    {
        var _S511 : bool = !_S487;
        var triangle_index_2 : u32;
        if(_S511)
        {
            var _S512 : u32 = ((instance_uint[(_S490.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
            var _S513 : u32 = _S512 + _S490.z;
            triangle_index_2 = _S513;
        }
        else
        {
            triangle_index_2 = u32(4294967295);
        }
        var _S514 : u32 = _S490.y;
        var _S515 : mat3x3<f32> = (worldTriangle((_S514), (triangle_index_2)));
        var _S516 : vec2<f32> = drawPair(init_random_state_0, u32(5));
        var _S517 : f32 = sqrt(_S516.x);
        var _S518 : f32 = _S516.y;
        var _S519 : vec2<f32> = vec2<f32>(_S517 * (1.0f - _S518), _S517 * _S518);
        var _S520 : bool = _S494 == u32(1);
        var uv_1 : vec2<f32>;
        if(_S520)
        {
            var _S521 : vec2<f32> = vec2<f32>(2.0f) * _S516 - vec2<f32>(1.0f);
            uv_1 = _S521;
        }
        else
        {
            var _S522 : bool = _S494 == u32(2);
            if(_S522)
            {
                var _S523 : f32 = 6.28318548202514648f * _S518;
                var _S524 : vec2<f32> = vec2<f32>(_S517) * vec2<f32>(cos(_S523), sin(_S523));
                uv_1 = _S524;
            }
            else
            {
                uv_1 = _S519;
            }
        }
        var _S525 : f32 = 1.0f - uv_1.x - uv_1.y;
        var _S526 : f32 = 1.0f - _S517;
        var _S527 : bool = _S494 == u32(0);
        var _S528 : f32 = select(_S525, _S526, _S527);
        var _S529 : vec3<f32> = (((_S515) * (vec3<f32>(_S528, uv_1))));
        var _S530 : vec3<f32> = cross(_S515[i32(1)] - _S515[i32(0)], _S515[i32(2)] - _S515[i32(0)]);
        if(_S487)
        {
            _S487 = !((dot(_S530, _S529 - origin_5)) > 0.0f);
        }
        else
        {
            _S487 = false;
        }
        if(_S487)
        {
            return sample_0;
        }
        if(sided_0)
        {
            var _S531 : f32 = (sign((dot(geometry_n_1, _S529 - origin_5))));
            var lift_n_2 : vec3<f32> = smooth_n_4 * vec3<f32>(_S531);
            var _S532 : vec3<f32> = origin_5 + _S475 * lift_n_2;
            start_3 = _S532;
            lift_n_0 = lift_n_2;
        }
        else
        {
            var _S533 : bool = !((dot(smooth_n_4, _S529 - origin_5)) > 0.0f);
            if(_S533)
            {
                return sample_0;
            }
            start_3 = _S476;
            lift_n_0 = smooth_n_4;
        }
        var _S534 : Surface = (surfaceAt((Hit_x24init_0(uv_1, _S514, triangle_index_2, u32(0), 0.0f)), (_S529), (init_random_state_0)));
        sample_0.random_state = _S534.random_state;
        var _S535 : vec3<f32> = _S529 - start_3;
        var _S536 : vec3<f32> = (normalize((_S535)));
        sample_0.dir = _S536;
        var _S537 : f32 = solidAngle(probability_4, _S530, _S535);
        sample_0.density = _S537;
        var _S538 : vec3<f32> = emitted_0(_S534.material.emissive, sample_0.dir, _S534.smooth_n);
        var _S539 : vec3<f32> = select(_S538, _S472, _S534.skip);
        var _S540 : vec3<f32> = _S539 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S540;
        shadow_1 = _S535;
    }
    var _S541 : vec3<f32> = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_2, shadow_1);
    var _S542 : vec3<f32> = sample_0.radiance * _S541;
    var _S543 : bool = (all((_S541 == _S472)));
    var _S544 : vec3<f32> = select(_S542, _S472, _S543);
    sample_0.radiance = _S544;
    return sample_0;
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_1 : f32) -> SheenProfile
{
    var _S545 : SheenProfile;
    _S545.on = on_0;
    _S545.albedo = albedo_1;
    return _S545;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_3 : vec3<f32>,  n_i_2 : vec3<f32>,  material_11 : Material) -> SheenProfile
{
    var _S546 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S547 : f32 = rgb_to_greyscale(material_11.sheen);
    var _S548 : bool = _S547 > 0.0f;
    var profile_0 : SheenProfile;
    if(_S548)
    {
        var _S549 : f32 = clamp(sqrt(max(dot(n_i_2, v_3), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S550 : u32 = min(u32(_S549), u32(22));
        var _S551 : f32 = sqrt(0.05000000074505806f);
        var _S552 : f32 = sqrt(0.00999999977648258f);
        var _S553 : bool = (material_11.velvet) > 0.0f;
        var _S554 : f32 = select(_S551, _S552, _S553);
        var _S555 : f32 = (clamp(sqrt(max(material_11.sheen_roughness, 0.0f)), _S554, 1.0f) - _S554) / (1.0f - _S554) * 23.0f;
        var _S556 : u32 = min(u32(_S555), u32(22));
        var _S557 : u32 = _S550 * u32(24) + _S556;
        var _S558 : f32 = _S549 - f32(_S550);
        var _S559 : f32 = _S555 - f32(_S556);
        if(_S553)
        {
            var _S560 : u32 = _S557 + u32(24);
            var _S561 : f32 = VELVET_ALBEDO_0[_S557] + (VELVET_ALBEDO_0[_S560] - VELVET_ALBEDO_0[_S557]) * _S558;
            var _S562 : u32 = _S557 + u32(1);
            var _S563 : f32 = VELVET_ALBEDO_0[_S562] + (VELVET_ALBEDO_0[_S560 + u32(1)] - VELVET_ALBEDO_0[_S562]) * _S558;
            var _S564 : SheenProfile = SheenProfile_x24init_0(true, _S561 + (_S563 - _S561) * _S559);
            profile_0 = _S564;
        }
        else
        {
            var _S565 : u32 = _S557 + u32(24);
            var _S566 : f32 = SHEEN_ALBEDO_0[_S557] + (SHEEN_ALBEDO_0[_S565] - SHEEN_ALBEDO_0[_S557]) * _S558;
            var _S567 : u32 = _S557 + u32(1);
            var _S568 : f32 = SHEEN_ALBEDO_0[_S567] + (SHEEN_ALBEDO_0[_S565 + u32(1)] - SHEEN_ALBEDO_0[_S567]) * _S558;
            var _S569 : SheenProfile = SheenProfile_x24init_0(true, exp(_S566 + (_S568 - _S566) * _S559));
            profile_0 = _S569;
        }
    }
    else
    {
        profile_0 = _S546;
    }
    return profile_0;
}

fn coatSeries( coat_frame_1 : CoatFrame,  material_12 : Material) -> vec3<f32>
{
    var _S570 : vec3<f32> = vec3<f32>(0.0f);
    var _S571 : bool = (coat_frame_1.ior) > 0.0f;
    var series_0 : vec3<f32>;
    if(_S571)
    {
        var _S572 : f32 = coat_frame_1.ior * coat_frame_1.ior;
        var _S573 : f32 = _S572 * _S572;
        var _S574 : f32 = coat_frame_1.ior - 1.0f;
        var _S575 : f32 = coat_frame_1.ior + 1.0f;
        var _S576 : f32 = _S572 - 1.0f;
        var _S577 : f32 = _S572 + 1.0f;
        var _S578 : f32 = _S573 - 1.0f;
        var _S579 : f32 = _S577 * _S578;
        var _S580 : f32 = 0.5f + _S574 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S575 * _S575) + _S572 * _S576 * _S576 / (_S577 * _S577 * _S577) * log(_S574 / _S575) - 2.0f * _S572 * coat_frame_1.ior * (_S572 + 2.0f * coat_frame_1.ior - 1.0f) / _S579 + 8.0f * _S573 * (_S573 + 1.0f) / (_S579 * _S578) * log(coat_frame_1.ior);
        var _S581 : f32 = 1.0f - (1.0f - _S580) / _S572;
        var _S582 : vec3<f32> = vec3<f32>(1.0f);
        var _S583 : vec3<f32> = _S582 - material_12.albedo;
        var _S584 : vec3<f32> = clamp(material_12.albedo + _S583 / vec3<f32>(21.0f) - (_S582 - material_12.specular_tint) * (material_12.albedo + _S583 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S570, vec3<f32>(1.0f));
        var _S585 : vec3<f32> = (mix((material_12.albedo), (_S584), (material_12.metallic)));
        var _S586 : vec3<f32> = material_12.coat_tint;
        var _S587 : vec3<f32> = _S586 * _S586 * vec3<f32>((1.0f - _S581)) / (_S582 - _S585 * vec3<f32>(_S581));
        series_0 = _S587;
    }
    else
    {
        series_0 = _S570;
    }
    return series_0;
}

fn reflectedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S588 : vec3<f32> = ((-(in_dir_1)));
    var _S589 : vec3<f32> = (normalize((_S588 + out_dir_0)));
    return _S589;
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
    var _S590 : f32 = max(w_2.z, 0.0f);
    return 2.0f * _S590 / (_S590 + length(vec3<f32>(alphas_2.x * w_2.x, alphas_2.y * w_2.y, _S590)));
}

fn smithG1( alpha_3 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S591 : bool = !(alpha_3 > 0.0f);
    if(_S591)
    {
        return 1.0f;
    }
    var _S592 : f32 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S592 + (1.0f - _S592) * n_dot_x_0 * n_dot_x_0));
}

fn maskingG1( l_0 : vec3<f32>,  n_i_3 : vec3<f32>,  side_0 : f32,  alpha_4 : f32,  frame_2 : AnisotropicFrame) -> f32
{
    var _S593 : bool = (frame_2.alphas.x) > 0.0f;
    if(_S593)
    {
        var _S594 : vec3<f32> = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * vec3<f32>(side_0));
        var _S595 : f32 = anisotropicG1(_S594, frame_2.alphas);
        return _S595;
    }
    var _S596 : f32 = smithG1(alpha_4, max(side_0 * dot(n_i_3, l_0), 0.0f));
    return _S596;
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
    var _S597 : HalfTerms_0;
    _S597.v_dot_h_0 = v_dot_h_1;
    _S597.refracted_0 = refracted_1;
    _S597.F_dielectric_0 = F_dielectric_1;
    _S597.G1_l_0 = G1_l_1;
    return _S597;
}

struct CoatLayer_0
{
     coat_1 : vec3<f32>,
     up_0 : vec3<f32>,
     through_0 : vec3<f32>,
};

fn CoatLayer_x24init_0( coat_2 : vec3<f32>,  up_1 : vec3<f32>,  through_1 : vec3<f32>) -> CoatLayer_0
{
    var _S598 : CoatLayer_0;
    _S598.coat_1 = coat_2;
    _S598.up_0 = up_1;
    _S598.through_0 = through_1;
    return _S598;
}

fn coatFresnel( in_dir_2 : vec3<f32>,  v_4 : vec3<f32>,  coat_h_1 : vec3<f32>,  coat_frame_2 : CoatFrame,  eta_i_2 : f32,  behind_0 : bool) -> f32
{
    var _S599 : f32 = dot(coat_frame_2.normal, reflect(in_dir_2, coat_h_1));
    var _S600 : f32 = abs(dot(v_4, coat_h_1));
    var _S601 : f32 = eta_i_2 / coat_frame_2.ior * sqrt(max(1.0f - _S600 * _S600, 0.0f));
    var _S602 : f32 = sqrt(max(1.0f - _S601 * _S601, 0.0f));
    var _S603 : f32 = select(_S600, _S602, behind_0);
    var _S604 : f32 = select(1.0f, coat_frame_2.ior, behind_0);
    var _S605 : f32 = select(coat_frame_2.ior, 1.0f, behind_0);
    var _S606 : f32 = fresnel(_S603, _S604, _S605);
    var _S607 : f32 = smithG1(coat_frame_2.alpha, _S599);
    var _S608 : f32 = _S606 * _S607;
    var _S609 : bool = _S599 > 0.0f;
    var _S610 : f32 = select(0.0f, _S608, _S609);
    return _S610;
}

fn Weights_x24init_0( v_dot_h_2 : f32,  refracted_2 : vec3<f32>,  F_0 : vec3<f32>,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  p_sheen_velvet_0 : f32,  p_toon_0 : f32,  sheen_1 : vec3<f32>,  toon_0 : vec3<f32>,  coat_3 : vec3<f32>,  p_coat_0 : f32,  translucent_share_0 : f32) -> Weights
{
    var _S611 : Weights;
    _S611.v_dot_h = v_dot_h_2;
    _S611.refracted = refracted_2;
    _S611.F = F_0;
    _S611.reflect_weight = reflect_weight_0;
    _S611.diffuse_weight = diffuse_weight_0;
    _S611.refract_weight = refract_weight_0;
    _S611.p_diffuse = p_diffuse_0;
    _S611.p_reflect = p_reflect_0;
    _S611.p_refract = p_refract_0;
    _S611.p_sheen_velvet = p_sheen_velvet_0;
    _S611.p_toon = p_toon_0;
    _S611.sheen = sheen_1;
    _S611.toon = toon_0;
    _S611.coat = coat_3;
    _S611.p_coat = p_coat_0;
    _S611.translucent_share = translucent_share_0;
    return _S611;
}

fn translucentShare( material_13 : Material) -> f32
{
    var _S612 : f32 = rgb_to_greyscale(material_13.translucent);
    var _S613 : f32 = rgb_to_greyscale(material_13.albedo);
    var _S614 : f32 = _S612 / (_S613 + _S612);
    var _S615 : bool = _S612 > 0.0f;
    var _S616 : f32 = select(0.0f, _S614, _S615);
    return _S616;
}

fn lobeWeights( in_dir_3 : vec3<f32>,  v_5 : vec3<f32>,  n_i_4 : vec3<f32>,  h_1 : vec3<f32>,  coat_h_2 : vec3<f32>,  ggx_n_0 : vec3<f32>,  coat_n_0 : vec3<f32>,  frame_3 : AnisotropicFrame,  sheen_profile_0 : SheenProfile,  coat_frame_3 : CoatFrame,  coat_series_0 : vec3<f32>,  material_14 : Material,  eta_i_3 : f32,  eta_o_2 : f32) -> Weights
{
    var _S617 : f32 = min(sqrt(material_14.specular_level) * abs(eta_i_3 - eta_o_2) / (eta_i_3 + eta_o_2), 0.9999847412109375f);
    var _S618 : f32 = _S617 * _S617;
    var _S619 : f32 = (1.0f + _S617) / (1.0f - _S617);
    var _S620 : vec3<f32> = vec3<f32>(1.0f);
    var _S621 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_2 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S622 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S623 : vec3<f32> = vec3<f32>(1.0f) - material_14.sheen * vec3<f32>(_S622);
        var _S624 : f32 = rgb_to_greyscale(material_14.sheen);
        var _S625 : f32 = _S624 * _S622;
        var _S626 : vec3<f32> = material_14.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S623;
        sheen_component_0 = _S625;
        sheen_2 = _S626;
    }
    else
    {
        scale_0 = _S620;
        sheen_component_0 = 0.0f;
        sheen_2 = _S621;
    }
    var _S627 : bool = (material_14.metallic) > 0.0f;
    var rebounce_0 : vec3<f32>;
    if(_S627)
    {
        var _S628 : f32 = frame_3.alphas.x;
        var _S629 : f32 = sqrt(min(_S628, frame_3.alphas.y));
        var _S630 : bool = _S628 > 0.0f;
        var _S631 : f32 = select(material_14.roughness, _S629, _S630);
        var _S632 : f32 = _S631 * _S631;
        var _S633 : f32 = pow(_S632, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S632) / (1.0f + 1.28094995021820068f * _S632);
        var _S634 : bool = _S632 > 0.0f;
        var _S635 : f32 = select(0.0f, _S633, _S634);
        var _S636 : f32 = clamp(dot(n_i_4, v_5), 0.0f, 1.0f);
        var _S637 : f32 = _S632 * _S631;
        var _S638 : f32 = min(1.00064504146575928f - _S631 * (0.00375499995425344f + _S636 * (-0.04133399948477745f + _S636 * (-0.90938502550125122f + _S636 * 0.35275399684906006f))) - _S632 * (0.27602800726890564f + _S636 * (1.27023398876190186f + _S636 * 0.04740000143647194f)) - _S637 * (0.31452900171279907f - _S636 * 0.34830701351165771f) + _S637 * _S631 * 0.27229699492454529f, 1.0f);
        var _S639 : vec3<f32> = vec3<f32>(1.0f);
        var _S640 : vec3<f32> = _S639 - material_14.albedo;
        var _S641 : vec3<f32> = clamp(material_14.albedo + _S640 / vec3<f32>(21.0f) - (_S639 - material_14.specular_tint) * (material_14.albedo + _S640 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S621, _S620);
        var _S642 : vec3<f32> = min(_S639 / (_S639 - _S641 * vec3<f32>(_S635)), vec3<f32>((1.0f / max(_S638, 0.0000152587890625f))));
        rebounce_0 = _S642;
    }
    else
    {
        rebounce_0 = _S620;
    }
    var _S643 : f32 = dot(h_1, v_5);
    var _S644 : f32 = abs(_S643);
    var _S645 : bool = eta_i_3 > eta_o_2;
    var _S646 : f32 = select(1.0f, _S619, _S645);
    var _S647 : f32 = select(_S619, 1.0f, _S645);
    var _S648 : f32 = fresnel(_S644, _S646, _S647);
    var _S649 : f32 = eta_i_3 * eta_i_3;
    var _S650 : f32 = eta_o_2 * eta_o_2;
    var _S651 : bool = (_S649 * (1.0f - _S643 * _S643)) >= _S650;
    var _S652 : vec3<f32> = material_14.specular_tint * vec3<f32>(_S618);
    var _S653 : vec3<f32> = vec3<f32>(1.0f);
    var _S654 : vec3<f32> = _S653 - _S652;
    var _S655 : vec3<f32> = vec3<f32>((1.0f - _S618));
    var _S656 : vec3<f32> = _S652 + _S654 * vec3<f32>((_S648 - _S618)) / _S655;
    var _S657 : vec3<f32> = select(_S656, _S620, _S651);
    var _S658 : bool = (material_14.transmission) > 0.0f;
    var _S659 : bool;
    if(_S658)
    {
        _S659 = !_S651;
    }
    else
    {
        _S659 = false;
    }
    var refracted_3 : vec3<f32>;
    if(_S659)
    {
        var _S660 : f32 = eta_i_3 / eta_o_2;
        var _S661 : vec3<f32> = (normalize((refract(in_dir_3, h_1, _S660))));
        refracted_3 = _S661;
    }
    else
    {
        refracted_3 = _S621;
    }
    var _S662 : f32 = 1.0f - material_14.metallic;
    var _S663 : f32 = (1.0f - material_14.transmission) * _S662;
    var _S664 : bool = _S663 > 0.0f;
    var G1_l_2 : f32;
    if(_S664)
    {
        var _S665 : f32 = material_14.roughness;
        var _S666 : f32 = maskingG1(reflect(in_dir_3, h_1), n_i_4, 1.0f, _S665 * _S665, frame_3);
        G1_l_2 = _S666;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    var _S667 : HalfTerms_0 = HalfTerms_x24init_0(_S643, refracted_3, _S657, G1_l_2);
    var _S668 : CoatLayer_0 = CoatLayer_x24init_0(_S621, _S620, _S620);
    var _S669 : bool = (dot(coat_h_2, coat_h_2)) > 0.0f;
    var layer_0 : CoatLayer_0;
    if(_S669)
    {
        var _S670 : f32 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_3, _S645);
        var _S671 : f32 = material_14.coat * _S670;
        var _S672 : vec3<f32> = material_14.coat_tint;
        var _S673 : vec3<f32> = _S672 * _S672;
        var _S674 : vec3<f32> = select(_S620, _S673, _S645);
        var _S675 : vec3<f32> = vec3<f32>(_S671) * _S674;
        var _S676 : f32 = 1.0f - _S670;
        var _S677 : bool = !_S645;
        var _S678 : vec3<f32> = select(_S620, coat_series_0, _S677);
        var _S679 : vec3<f32> = vec3<f32>(_S676);
        var _S680 : vec3<f32> = (mix((_S620), (_S679 * _S678), (material_14.coat)));
        var _S681 : vec3<f32> = (mix((_S620), (_S679 * material_14.coat_tint), (material_14.coat)));
        var _S682 : CoatLayer_0 = CoatLayer_x24init_0(_S675, _S680, _S681);
        layer_0 = _S682;
    }
    else
    {
        layer_0 = _S668;
    }
    var _S683 : vec3<f32> = scale_0 * layer_0.coat_1;
    var _S684 : f32 = rgb_to_greyscale(_S683);
    var F_metal_0 : vec3<f32>;
    if(_S627)
    {
        var _S685 : f32 = min(abs(_S667.v_dot_h_0), 1.0f);
        var _S686 : f32 = 1.0f - _S685;
        var _S687 : f32 = _S686 * _S686;
        var _S688 : vec3<f32> = _S653 - material_14.albedo;
        var _S689 : vec3<f32> = material_14.albedo + _S688 * vec3<f32>(0.46266436576843262f);
        var _S690 : vec3<f32> = vec3<f32>(_S687);
        var _S691 : vec3<f32> = clamp(material_14.albedo + _S688 * _S690 * _S690 * vec3<f32>(_S686) - (_S653 - material_14.specular_tint) * _S689 * vec3<f32>(_S685) * _S690 * _S690 * _S690 * vec3<f32>(17.65138435363769531f), _S621, _S620);
        F_metal_0 = _S691;
    }
    else
    {
        F_metal_0 = _S621;
    }
    var _S692 : vec3<f32> = (mix((_S667.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
    var _S693 : CoatLayer_0 = layer_0;
    var F_1 : vec3<f32> = _S692 * scale_0 * layer_0.up_0;
    var _S694 : f32 = rgb_to_greyscale(F_1);
    var _S695 : vec3<f32> = vec3<f32>(_S663);
    var _S696 : vec3<f32> = _S695 * (_S653 - _S667.F_dielectric_0 * vec3<f32>(_S667.G1_l_0)) * scale_0;
    var _S697 : vec3<f32> = _S696 * _S693.up_0;
    var _S698 : vec3<f32> = vec3<f32>((material_14.transmission * _S662));
    var _S699 : vec3<f32> = _S698 * (_S653 - _S667.F_dielectric_0) * scale_0;
    var _S700 : CoatLayer_0 = layer_0;
    var _S701 : vec3<f32> = _S699 * layer_0.through_0;
    var _S702 : f32 = max(_S694, 0.0f);
    var _S703 : f32 = rgb_to_greyscale(_S697);
    var _S704 : f32 = max(_S703, 0.0f);
    var _S705 : f32 = rgb_to_greyscale(_S701);
    var _S706 : f32 = length(_S667.refracted_0);
    var _S707 : f32 = (sign((_S706)));
    var _S708 : f32 = max(_S705 * _S707, 0.0f);
    var _S709 : f32 = _S702 + _S704 + _S708 + _S684;
    var _S710 : f32 = min(sheen_component_0, 1.0f);
    var _S711 : bool = sheen_component_0 > 0.0f;
    if(_S711)
    {
        _S659 = !(_S709 > 0.0f);
    }
    else
    {
        _S659 = false;
    }
    var _S712 : f32 = select(_S710, 1.0f, _S659);
    var _S713 : f32 = (1.0f - _S712) / max(_S709, 0.0000152587890625f);
    var _S714 : f32 = _S704 * _S713;
    var _S715 : f32 = _S702 * _S713;
    var _S716 : f32 = _S708 * _S713;
    var _S717 : Weights = Weights_x24init_0(_S667.v_dot_h_0, _S667.refracted_0, F_1, 1.0f, _S697, _S701, _S714, _S715, _S716, _S712, 0.0f * _S713, sheen_2, _S621, _S683, _S684 * _S713, 0.0f);
    var _S718 : bool = (any((ggx_n_0 != h_1)));
    var leaving_0 : Weights;
    if(_S718)
    {
        var _S719 : f32 = dot(ggx_n_0, v_5);
        var _S720 : f32 = abs(_S719);
        var _S721 : f32 = select(1.0f, _S619, _S645);
        var _S722 : f32 = select(_S619, 1.0f, _S645);
        var _S723 : f32 = fresnel(_S720, _S721, _S722);
        var _S724 : bool = (_S649 * (1.0f - _S719 * _S719)) >= _S650;
        var _S725 : vec3<f32> = _S652 + _S654 * vec3<f32>((_S723 - _S618)) / _S655;
        var _S726 : vec3<f32> = select(_S725, _S620, _S724);
        if(_S658)
        {
            _S659 = !_S724;
        }
        else
        {
            _S659 = false;
        }
        if(_S659)
        {
            var _S727 : f32 = eta_i_3 / eta_o_2;
            var _S728 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S727))));
            refracted_3 = _S728;
        }
        else
        {
            refracted_3 = _S621;
        }
        if(_S664)
        {
            var _S729 : f32 = material_14.roughness;
            var _S730 : f32 = maskingG1(reflect(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S729 * _S729, frame_3);
            G1_l_2 = _S730;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        var _S731 : HalfTerms_0 = HalfTerms_x24init_0(_S719, refracted_3, _S726, G1_l_2);
        var _S732 : f32 = rgb_to_greyscale(_S683);
        if(_S627)
        {
            var _S733 : f32 = min(abs(_S731.v_dot_h_0), 1.0f);
            var _S734 : f32 = 1.0f - _S733;
            var _S735 : f32 = _S734 * _S734;
            var _S736 : vec3<f32> = _S653 - material_14.albedo;
            var _S737 : vec3<f32> = material_14.albedo + _S736 * vec3<f32>(0.46266436576843262f);
            var _S738 : vec3<f32> = vec3<f32>(_S735);
            var _S739 : vec3<f32> = clamp(material_14.albedo + _S736 * _S738 * _S738 * vec3<f32>(_S734) - (_S653 - material_14.specular_tint) * _S737 * vec3<f32>(_S733) * _S738 * _S738 * _S738 * vec3<f32>(17.65138435363769531f), _S621, _S620);
            F_metal_0 = _S739;
        }
        else
        {
            F_metal_0 = _S621;
        }
        var _S740 : vec3<f32> = (mix((_S731.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
        var F_2 : vec3<f32> = _S740 * scale_0 * _S693.up_0;
        var _S741 : f32 = rgb_to_greyscale(F_2);
        var _S742 : vec3<f32> = _S695 * (_S653 - _S731.F_dielectric_0 * vec3<f32>(_S731.G1_l_0)) * scale_0 * _S693.up_0;
        var _S743 : vec3<f32> = _S698 * (_S653 - _S731.F_dielectric_0) * scale_0 * _S700.through_0;
        var _S744 : f32 = max(_S741, 0.0f);
        var _S745 : f32 = rgb_to_greyscale(_S742);
        var _S746 : f32 = max(_S745, 0.0f);
        var _S747 : f32 = rgb_to_greyscale(_S743);
        var _S748 : f32 = (sign((length(_S731.refracted_0))));
        var _S749 : f32 = max(_S747 * _S748, 0.0f);
        var _S750 : f32 = _S744 + _S746 + _S749 + _S732;
        if(_S711)
        {
            _S659 = !(_S750 > 0.0f);
        }
        else
        {
            _S659 = false;
        }
        var _S751 : f32 = select(_S710, 1.0f, _S659);
        var _S752 : f32 = (1.0f - _S751) / max(_S750, 0.0000152587890625f);
        var _S753 : f32 = _S746 * _S752;
        var _S754 : f32 = _S744 * _S752;
        var _S755 : f32 = _S749 * _S752;
        var _S756 : Weights = Weights_x24init_0(_S731.v_dot_h_0, _S731.refracted_0, F_2, 1.0f, _S742, _S743, _S753, _S754, _S755, _S751, 0.0f * _S752, sheen_2, _S621, _S683, _S732 * _S752, 0.0f);
        leaving_0 = _S756;
    }
    else
    {
        leaving_0 = _S717;
    }
    var _S757 : bool = (any((coat_n_0 != coat_h_2)));
    if(_S757)
    {
        _S659 = (dot(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S659 = false;
    }
    var coated_0 : Weights;
    if(_S659)
    {
        var _S758 : bool = (dot(coat_n_0, coat_n_0)) > 0.0f;
        if(_S758)
        {
            var _S759 : f32 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_3, _S645);
            var _S760 : f32 = material_14.coat * _S759;
            var _S761 : vec3<f32> = material_14.coat_tint;
            var _S762 : vec3<f32> = _S761 * _S761;
            var _S763 : vec3<f32> = select(_S620, _S762, _S645);
            var _S764 : vec3<f32> = vec3<f32>(_S760) * _S763;
            var _S765 : f32 = 1.0f - _S759;
            var _S766 : bool = !_S645;
            var _S767 : vec3<f32> = select(_S620, coat_series_0, _S766);
            var _S768 : vec3<f32> = vec3<f32>(_S765);
            var _S769 : vec3<f32> = (mix((_S620), (_S768 * _S767), (material_14.coat)));
            var _S770 : vec3<f32> = (mix((_S620), (_S768 * material_14.coat_tint), (material_14.coat)));
            var _S771 : CoatLayer_0 = CoatLayer_x24init_0(_S764, _S769, _S770);
            layer_0 = _S771;
        }
        else
        {
            layer_0 = _S668;
        }
        var _S772 : vec3<f32> = scale_0 * layer_0.coat_1;
        var _S773 : f32 = rgb_to_greyscale(_S772);
        if(_S627)
        {
            var _S774 : f32 = min(abs(_S667.v_dot_h_0), 1.0f);
            var _S775 : f32 = 1.0f - _S774;
            var _S776 : f32 = _S775 * _S775;
            var _S777 : vec3<f32> = _S653 - material_14.albedo;
            var _S778 : vec3<f32> = material_14.albedo + _S777 * vec3<f32>(0.46266436576843262f);
            var _S779 : vec3<f32> = vec3<f32>(_S776);
            var _S780 : vec3<f32> = clamp(material_14.albedo + _S777 * _S779 * _S779 * vec3<f32>(_S775) - (_S653 - material_14.specular_tint) * _S778 * vec3<f32>(_S774) * _S779 * _S779 * _S779 * vec3<f32>(17.65138435363769531f), _S621, _S620);
            F_metal_0 = _S780;
        }
        else
        {
            F_metal_0 = _S621;
        }
        var _S781 : vec3<f32> = (mix((_S667.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
        var _S782 : CoatLayer_0 = layer_0;
        var F_3 : vec3<f32> = _S781 * scale_0 * layer_0.up_0;
        var _S783 : f32 = rgb_to_greyscale(F_3);
        var _S784 : vec3<f32> = _S696 * _S782.up_0;
        var _S785 : vec3<f32> = _S699 * layer_0.through_0;
        var _S786 : f32 = max(_S783, 0.0f);
        var _S787 : f32 = rgb_to_greyscale(_S784);
        var _S788 : f32 = max(_S787, 0.0f);
        var _S789 : f32 = rgb_to_greyscale(_S785);
        var _S790 : f32 = (sign((_S706)));
        var _S791 : f32 = max(_S789 * _S790, 0.0f);
        var _S792 : f32 = _S786 + _S788 + _S791 + _S773;
        if(_S711)
        {
            _S659 = !(_S792 > 0.0f);
        }
        else
        {
            _S659 = false;
        }
        var _S793 : f32 = select(_S710, 1.0f, _S659);
        var _S794 : f32 = (1.0f - _S793) / max(_S792, 0.0000152587890625f);
        var _S795 : f32 = _S788 * _S794;
        var _S796 : f32 = _S786 * _S794;
        var _S797 : f32 = _S791 * _S794;
        var _S798 : Weights = Weights_x24init_0(_S667.v_dot_h_0, _S667.refracted_0, F_3, 1.0f, _S784, _S785, _S795, _S796, _S797, _S793, 0.0f * _S794, sheen_2, _S621, _S772, _S773 * _S794, 0.0f);
        coated_0 = _S798;
    }
    else
    {
        coated_0 = _S717;
    }
    var _S799 : f32 = translucentShare(material_14);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S717.diffuse_weight, leaving_0.refract_weight, _S717.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S717.p_sheen_velvet, _S717.p_toon, sheen_2, _S621, coated_0.coat, coated_0.p_coat, _S799);
}

fn diffusePDF( n_i_dot_l_0 : f32,  n_i_dot_v_0 : f32,  material_15 : Material,  w_3 : Weights) -> f32
{
    var _S800 : f32 = w_3.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S801 : f32 = w_3.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S802 : f32 = 1.0f - w_3.translucent_share;
    var _S803 : bool = n_i_dot_l_0 < 0.0f;
    var _S804 : f32 = select(_S802, w_3.translucent_share, _S803);
    var _S805 : f32 = _S801 * _S804;
    var _S806 : bool = (w_3.translucent_share) > 0.0f;
    var _S807 : f32 = select(_S800, _S805, _S806);
    var _S808 : bool = n_i_dot_v_0 > 0.0f;
    var _S809 : f32 = select(0.0f, _S807, _S808);
    return _S809;
}

fn diffuseBSDF( l_1 : vec3<f32>,  n_i_5 : vec3<f32>,  material_16 : Material,  w_4 : Weights) -> vec3<f32>
{
    var _S810 : bool = (dot(n_i_5, l_1)) < 0.0f;
    var _S811 : vec3<f32> = select(material_16.albedo, material_16.translucent, _S810);
    var _S812 : f32 = 1.0f - w_4.translucent_share;
    var _S813 : f32 = select(_S812, w_4.translucent_share, _S810);
    var _S814 : vec3<f32> = _S811 / vec3<f32>(_S813);
    var _S815 : bool = (w_4.translucent_share) > 0.0f;
    var _S816 : vec3<f32> = select(material_16.albedo, _S814, _S815);
    return w_4.diffuse_weight * _S816 / vec3<f32>(w_4.p_diffuse);
}

fn anisotropicD( h_2 : vec3<f32>,  alphas_3 : vec2<f32>) -> f32
{
    var _S817 : f32 = alphas_3.x;
    var _S818 : f32 = h_2.x / _S817;
    var _S819 : f32 = alphas_3.y;
    var _S820 : f32 = h_2.y / _S819;
    var _S821 : f32 = h_2.z;
    var _S822 : f32 = _S818 * _S818 + _S820 * _S820 + _S821 * _S821;
    return 1.0f / max(3.14159274101257324f * _S817 * _S819 * _S822 * _S822, 1.17549435082228751e-38f);
}

fn trowbridgeReitz( alpha_5 : f32,  n_dot_h_0 : f32) -> f32
{
    var _S823 : f32 = alpha_5 * alpha_5;
    var _S824 : f32 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S823 * n_dot_h_0 * n_dot_h_0;
    return _S823 / max(3.14159274101257324f * _S824 * _S824, 1.17549435082228751e-38f);
}

fn vndfPDF( v_6 : vec3<f32>,  h_3 : vec3<f32>,  n_i_6 : vec3<f32>,  n_i_dot_v_1 : f32,  alpha_6 : f32,  frame_4 : AnisotropicFrame,  v_dot_h_3 : f32) -> f32
{
    var _S825 : f32 = dot(n_i_6, h_3);
    var _S826 : bool = (frame_4.alphas.x) > 0.0f;
    var _S827 : bool;
    if(_S826)
    {
        var _S828 : vec3<f32> = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        var _S829 : f32 = anisotropicG1(_S828, frame_4.alphas);
        var _S830 : vec3<f32> = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        var _S831 : f32 = anisotropicD(_S830, frame_4.alphas);
        var _S832 : f32 = _S829 * _S831;
        var _S833 : f32 = _S832 * v_dot_h_3 / n_i_dot_v_1;
        var _S834 : bool = v_dot_h_3 > 0.0f;
        if(_S834)
        {
            _S827 = _S825 > 0.0f;
        }
        else
        {
            _S827 = false;
        }
        if(_S827)
        {
            _S827 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S827 = false;
        }
        var _S835 : f32 = select(0.0f, _S833, _S827);
        return _S835;
    }
    var _S836 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S837 : f32 = _S836 * v_dot_h_3;
    var _S838 : f32 = trowbridgeReitz(alpha_6, _S825);
    var _S839 : f32 = _S837 * _S838 / n_i_dot_v_1;
    var _S840 : bool = alpha_6 > 0.0f;
    if(_S840)
    {
        _S827 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S827 = false;
    }
    if(_S827)
    {
        _S827 = _S825 > 0.0f;
    }
    else
    {
        _S827 = false;
    }
    if(_S827)
    {
        _S827 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S827 = false;
    }
    var _S841 : f32 = select(0.0f, _S839, _S827);
    return _S841;
}

fn refractPDF( l_dot_h_0 : f32,  pdf_h_0 : f32,  w_5 : Weights,  eta_i_4 : f32,  eta_o_3 : f32) -> f32
{
    var _S842 : f32 = eta_i_4 * w_5.v_dot_h + eta_o_3 * l_dot_h_0;
    var _S843 : f32 = w_5.p_refract * pdf_h_0 * eta_o_3 * eta_o_3 * abs(l_dot_h_0) / (_S842 * _S842);
    var _S844 : bool = eta_i_4 != eta_o_3;
    var _S845 : bool;
    if(_S844)
    {
        _S845 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S845 = false;
    }
    var _S846 : f32 = select(0.0f, _S843, _S845);
    return _S846;
}

fn refractBSDF( G1_l_3 : f32,  material_17 : Material,  w_6 : Weights) -> vec3<f32>
{
    var _S847 : bool = (material_17.ior) == 1.0f;
    var _S848 : f32 = select(G1_l_3, 1.0f, _S847);
    return w_6.refract_weight * vec3<f32>(_S848) * sqrt(material_17.albedo) / vec3<f32>(w_6.p_refract);
}

fn reflectPDF( pdf_h_1 : f32,  w_7 : Weights) -> f32
{
    var _S849 : f32 = w_7.p_reflect * pdf_h_1 / (4.0f * w_7.v_dot_h);
    var _S850 : bool = pdf_h_1 > 0.0f;
    var _S851 : f32 = select(0.0f, _S849, _S850);
    return _S851;
}

fn reflectBSDF( G1_l_4 : f32,  w_8 : Weights) -> vec3<f32>
{
    var _S852 : vec3<f32> = vec3<f32>(0.0f);
    var _S853 : vec3<f32> = vec3<f32>((w_8.reflect_weight * G1_l_4)) * w_8.F / vec3<f32>(w_8.p_reflect);
    var _S854 : bool = (w_8.p_reflect) > 0.0f;
    var _S855 : vec3<f32> = select(_S852, _S853, _S854);
    return _S855;
}

fn sheenVelvetPDF( n_i_dot_l_1 : f32,  n_i_dot_v_2 : f32,  w_9 : Weights) -> f32
{
    var _S856 : f32 = w_9.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S857 : bool = n_i_dot_l_1 > 0.0f;
    var _S858 : bool;
    if(_S857)
    {
        _S858 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S858 = false;
    }
    var _S859 : f32 = select(0.0f, _S856, _S858);
    return _S859;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  v_7 : vec3<f32>,  h_4 : vec3<f32>,  n_i_7 : vec3<f32>,  material_18 : Material,  w_10 : Weights) -> vec3<f32>
{
    var _S860 : f32 = dot(n_i_7, h_4);
    var _S861 : f32 = max(dot(n_i_7, l_2), 0.0f);
    var _S862 : f32 = max(dot(n_i_7, v_7), 0.0f);
    var _S863 : bool = (material_18.velvet) > 0.0f;
    var f_3 : f32;
    if(_S863)
    {
        var _S864 : f32 = max(material_18.sheen_roughness, 0.00999999977648258f);
        var _S865 : f32 = _S864 * _S864;
        var _S866 : f32 = max(1.0f - _S860 * _S860, 0.0000152587890625f);
        var _S867 : f32 = exp(- _S860 * _S860 / (_S866 * _S865)) / (3.14159274101257324f * _S865 * _S866 * _S866) * min(1.0f, 2.0f * _S860 * min(_S861, _S862) / max(abs(dot(h_4, v_7)), 0.0000152587890625f)) / max(4.0f * _S861 * _S862, 0.0000152587890625f);
        f_3 = _S867;
    }
    else
    {
        var _S868 : f32 = 1.0f / max(material_18.sheen_roughness, 0.05000000074505806f);
        var _S869 : f32 = (2.0f + _S868) * pow(max(1.0f - _S860 * _S860, 0.0f), 0.5f * _S868) * 0.5f * 0.31830987334251404f / max(4.0f * (_S861 + _S862 - _S861 * _S862), 0.0000152587890625f);
        f_3 = _S869;
    }
    return w_10.sheen * vec3<f32>((f_3 * _S861 * 2.0f * 3.14159274101257324f / w_10.p_sheen_velvet));
}

fn coatPDF( v_8 : vec3<f32>,  coat_h_3 : vec3<f32>,  coat_frame_4 : CoatFrame,  w_11 : Weights) -> f32
{
    var _S870 : bool = !((coat_frame_4.alpha) > 0.0f);
    if(_S870)
    {
        return 0.0f;
    }
    var _S871 : f32 = dot(coat_frame_4.normal, v_8);
    var _S872 : f32 = smithG1(coat_frame_4.alpha, _S871);
    var _S873 : f32 = trowbridgeReitz(coat_frame_4.alpha, dot(coat_frame_4.normal, coat_h_3));
    return w_11.p_coat * (_S872 * _S873 / (4.0f * _S871));
}

fn coatBSDF( w_12 : Weights) -> vec3<f32>
{
    return w_12.coat / vec3<f32>(w_12.p_coat);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_1 : vec3<f32>,  n_7 : vec3<f32>,  material_19 : Material,  eta_i_5 : f32,  eta_o_4 : f32,  refracted_4 : bool,  facets_0 : Facets,  throughputs_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_0 : ptr<function, array<f32, i32(6)>>)
{
    var _S874 : vec3<f32> = ((-(in_dir_4)));
    var _S875 : f32 = dot(n_7, _S874);
    var _S876 : f32 = (sign((_S875)));
    var _S877 : vec3<f32> = n_7 * vec3<f32>(_S876);
    var _S878 : f32 = dot(_S877, out_dir_1);
    var _S879 : f32 = material_19.roughness;
    var _S880 : f32 = _S879 * _S879;
    var _S881 : AnisotropicFrame = anisotropicFrame(material_19, _S877);
    var _S882 : SheenProfile = sheenProfile(_S874, _S877, material_19);
    var _S883 : CoatFrame = coatFrame(material_19, _S877);
    var _S884 : vec3<f32> = coatSeries(_S883, material_19);
    var _S885 : f32 = rgb_to_greyscale(material_19.translucent);
    var _S886 : bool = _S885 > 0.0f;
    var _S887 : bool = (dot(n_7, out_dir_1) * _S875) < 0.0f;
    var _S888 : vec3<f32> = facets_0.coat_h;
    var _S889 : bool = (dot(_S888, _S888)) > 0.0f;
    var _S890 : bool;
    if(_S886)
    {
        _S890 = _S887;
    }
    else
    {
        _S890 = false;
    }
    var _S891 : bool = _S890 == refracted_4;
    var _S892 : bool = !refracted_4;
    if(_S892)
    {
        _S890 = _S889;
    }
    else
    {
        _S890 = false;
    }
    var _S893 : vec3<f32> = vec3<f32>(0.0f);
    var ggx_n_1 : vec3<f32>;
    if(refracted_4)
    {
        var _S894 : vec3<f32> = ((-(vec3<f32>(eta_i_5) * _S874 + vec3<f32>(eta_o_4) * out_dir_1)));
        var _S895 : vec3<f32> = (normalize((_S894)));
        var _S896 : f32 = (sign((dot(_S895, _S877))));
        var _S897 : vec3<f32> = _S895 * vec3<f32>(_S896);
        ggx_n_1 = _S897;
    }
    else
    {
        var _S898 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S898;
    }
    var _S899 : vec3<f32> = select(_S893, ggx_n_1, _S890);
    var _S900 : Weights = lobeWeights(in_dir_4, _S874, _S877, facets_0.h, facets_0.coat_h, ggx_n_1, _S899, _S881, _S882, _S883, _S884, material_19, eta_i_5, eta_o_4);
    var _S901 : array<vec3<f32>, i32(6)> = array<vec3<f32>, i32(6)>(_S893, _S893, _S893, _S893, _S893, _S893);
    (*throughputs_0)[i32(0)] = _S893;
    (*throughputs_0)[i32(1)] = _S893;
    (*throughputs_0)[i32(2)] = _S893;
    (*throughputs_0)[i32(3)] = _S893;
    (*throughputs_0)[i32(4)] = _S893;
    (*throughputs_0)[i32(5)] = _S893;
    var _S902 : array<f32, i32(6)> = array<f32, i32(6)>(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    (*pdfs_0)[i32(0)] = 0.0f;
    (*pdfs_0)[i32(1)] = 0.0f;
    (*pdfs_0)[i32(2)] = 0.0f;
    (*pdfs_0)[i32(3)] = 0.0f;
    (*pdfs_0)[i32(4)] = 0.0f;
    (*pdfs_0)[i32(5)] = 0.0f;
    var _S903 : bool;
    if(_S891)
    {
        _S903 = (_S900.p_diffuse) > 0.0f;
    }
    else
    {
        _S903 = false;
    }
    if(_S903)
    {
        var _S904 : f32 = diffusePDF(_S878, abs(_S875), material_19, _S900);
        (*pdfs_0)[i32(0)] = _S904;
        var _S905 : vec3<f32> = diffuseBSDF(out_dir_1, _S877, material_19, _S900);
        (*throughputs_0)[i32(0)] = _S905;
    }
    var _S906 : f32 = select(_S900.p_reflect, _S900.p_refract, refracted_4);
    var _S907 : bool = _S906 > 0.0f;
    if(_S907)
    {
        var _S908 : f32 = vndfPDF(_S874, ggx_n_1, _S877, abs(_S875), _S880, _S881, _S900.v_dot_h);
        if(refracted_4)
        {
            var _S909 : f32 = refractPDF(dot(out_dir_1, ggx_n_1), _S908, _S900, eta_i_5, eta_o_4);
            (*pdfs_0)[i32(1)] = _S909;
            var _S910 : f32 = maskingG1(out_dir_1, _S877, -1.0f, _S880, _S881);
            var _S911 : vec3<f32> = refractBSDF(_S910, material_19, _S900);
            (*throughputs_0)[i32(1)] = _S911;
        }
        else
        {
            var _S912 : f32 = reflectPDF(_S908, _S900);
            (*pdfs_0)[i32(2)] = _S912;
            var _S913 : f32 = maskingG1(out_dir_1, _S877, 1.0f, _S880, _S881);
            var _S914 : vec3<f32> = reflectBSDF(_S913, _S900);
            (*throughputs_0)[i32(2)] = _S914;
        }
    }
    if(_S892)
    {
        _S903 = (_S900.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S903 = false;
    }
    if(_S903)
    {
        var _S915 : f32 = sheenVelvetPDF(_S878, abs(_S875), _S900);
        (*pdfs_0)[i32(3)] = _S915;
        var _S916 : vec3<f32> = sheenVelvetBSDF(out_dir_1, _S874, ggx_n_1, _S877, material_19, _S900);
        (*throughputs_0)[i32(3)] = _S916;
    }
    if(_S890)
    {
        _S890 = (_S900.p_coat) > 0.0f;
    }
    else
    {
        _S890 = false;
    }
    if(_S890)
    {
        var _S917 : f32 = coatPDF(_S874, _S899, _S883, _S900);
        (*pdfs_0)[i32(5)] = _S917;
        var _S918 : vec3<f32> = coatBSDF(_S900);
        (*throughputs_0)[i32(5)] = _S918;
    }
    return;
}

fn lightBSDF_0( in_dir_5 : vec3<f32>,  light_0 : TreeSample,  smooth_n_5 : vec3<f32>,  geometry_n_2 : vec3<f32>,  material_20 : Material,  eta_i_6 : f32,  eta_o_5 : f32,  competing_0 : bool,  facets_1 : Facets) -> vec3<f32>
{
    var _S919 : bool = (dot(geometry_n_2, (vec3<f32>(0) - in_dir_5)) * dot(geometry_n_2, light_0.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(6)>;
    var pdfs_1 : array<f32, i32(6)>;
    BSDF(in_dir_5, light_0.dir, smooth_n_5, material_20, eta_i_6, eta_o_5, _S919, facets_1, &(throughputs_1), &(pdfs_1));
    var _S920 : bool;
    if(competing_0)
    {
        _S920 = (light_0.density) != 0.0f;
    }
    else
    {
        _S920 = false;
    }
    var _S921 : vec3<f32> = vec3<f32>(0.0f);
    var i_0 : u32 = u32(0);
    var f_4 : vec3<f32> = _S921;
    loop
    {
        if(i_0 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S922 : bool = (pdfs_1[i_0]) > 0.0f;
        if(_S922)
        {
            var f_5 : vec3<f32>;
            if(_S920)
            {
                var _S923 : f32 = pdfs_1[i_0] / light_0.density;
                var f_6 : vec3<f32> = f_4 + throughputs_1[i_0] * vec3<f32>(pdfs_1[i_0]) / vec3<f32>((light_0.density * (1.0f + _S923 * _S923)));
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
    var _S924 : vec3<f32> = f_4 * light_0.radiance;
    var _S925 : vec3<f32> = _S924 * vec3<f32>(light_0.density);
    var _S926 : vec3<f32> = select(_S924, _S925, _S920);
    return _S926;
}

fn skyFrame_0( dir_4 : vec3<f32>) -> vec3<f32>
{
    var _S927 : vec3<f32> = vec3<f32>(- dir_4.x, dir_4.z, dir_4.y);
    var _S928 : bool = ((false));
    var _S929 : vec3<f32> = select(dir_4, _S927, _S928);
    return _S929;
}

fn environmentPdf_0( dir_5 : vec3<f32>) -> f32
{
    var _S930 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S931 : vec2<u32> = _S930 - vec2<u32>(u32(1), u32(0));
    var _S932 : vec3<f32> = skyFrame_0(dir_5);
    var _S933 : vec2<f32> = vec2<f32>(atan2(- _S932.z, - _S932.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S932.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S934 : vec2<u32> = min(vec2<u32>(_S933 * vec2<f32>(_S931)), _S931 - vec2<u32>(u32(1)));
    var _S935 : vec4<f32> = (textureLoad(environment_cdf, (_S934), 0));
    var _S936 : f32 = _S935.y;
    var _S937 : u32 = _S931.x;
    var _S938 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S937, _S934.y)), 0));
    var _S939 : f32 = _S936 * _S938.y;
    return _S939 * f32(_S937 * _S931.y) / (19.73921012878417969f * length(_S932.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_5 : bool,  dir_6 : vec3<f32>,  geometry_n_3 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_5) != ((dot(dir_6, geometry_n_3)) > 0.0f);
}

fn skyLobes_0( in_dir_6 : vec3<f32>,  dir_7 : vec3<f32>,  surface_1 : Surface,  material_21 : Material,  eta_0 : vec2<f32>,  is_inside_1 : bool,  facets_2 : Facets,  pdf_2 : f32,  terms_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_2 : ptr<function, array<f32, i32(6)>>) -> vec3<f32>
{
    var _S940 : bool = wrongSide_0(is_inside_1, false, dir_7, surface_1.geometry_n);
    BSDF(in_dir_6, dir_7, surface_1.smooth_n, material_21, eta_0.x, eta_0.y, _S940, facets_2, &((*terms_0)), &((*pdfs_2)));
    var _S941 : vec3<f32> = vec3<f32>(0.0f);
    var i_2 : u32 = u32(0);
    var f_8 : vec3<f32> = _S941;
    loop
    {
        if(i_2 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S942 : bool = ((*pdfs_2)[i_2]) > 0.0f;
        if(_S942)
        {
            var _S943 : vec3<f32> = (*terms_0)[i_2] * vec3<f32>((*pdfs_2)[i_2]) / vec3<f32>(((*pdfs_2)[i_2] + pdf_2));
            (*terms_0)[i_2] = _S943;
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
    var _S944 : vec3<f32> = skyLobes_0(in_dir_7, dir_8, surface_2, material_22, eta_1, is_inside_2, facets_3, pdf_3, &(terms_1), &(pdfs_3));
    return _S944;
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
    var _S945 : u32 = count_0 - u32(1);
    var low_1 : u32 = u32(0);
    var high_1 : u32 = _S945;
    loop
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        var _S946 : u32 = (low_1 + high_1) / u32(2);
        var _S947 : vec4<f32> = (textureLoad(environment_cdf, (start_4 + step_0 * vec2<u32>(_S946)), 0));
        var _S948 : bool = (_S947.x) > u_1;
        if(_S948)
        {
            high_1 = _S946;
        }
        else
        {
            var _S949 : u32 = _S946 + u32(1);
            low_1 = _S949;
        }
    }
    return low_1;
}

fn SkySample_x24init_0( dir_9 : vec3<f32>,  radiance_2 : vec3<f32>,  color_2 : vec3<f32>,  random_state_6 : u32) -> SkySample
{
    var _S950 : SkySample;
    _S950.dir = dir_9;
    _S950.radiance = radiance_2;
    _S950.color = color_2;
    _S950.random_state = random_state_6;
    return _S950;
}

fn skyRadiance_0( origin_6 : vec3<f32>,  surface_3 : Surface,  is_inside_3 : bool,  dir_10 : vec3<f32>) -> vec3<f32>
{
    var _S951 : bool = wrongSide_0(is_inside_3, false, dir_10, surface_3.geometry_n);
    var _S952 : bool = is_inside_3 != _S951;
    var _S953 : vec3<f32> = (vec3<f32>(0) - surface_3.smooth_n);
    var _S954 : vec3<f32> = select(surface_3.smooth_n, _S953, _S952);
    var _S955 : Ray = Ray_x24init_0(origin_6 + vec3<f32>(surface_3.geometry_offset) * _S954, dir_10);
    var _S956 : vec3<f32> = (env_map_sample((dir_10)));
    var _S957 : vec3<f32> = (shadowTransmittance((_S955), (4.294967296e+09f)));
    return _S956 * _S957;
}

fn sampleSky_0( ray_1 : Ray,  surface_4 : Surface,  wavelength_7 : f32,  eta_2 : vec2<f32>,  is_inside_4 : bool,  init_random_state_1 : u32,  facets_4 : Facets) -> SkySample
{
    var _S958 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S959 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S960 : vec2<u32> = _S958 - _S959;
    var _S961 : vec2<f32> = drawPair(init_random_state_1, u32(6));
    var _S962 : vec2<f32> = drawPair(init_random_state_1, u32(7));
    var _S963 : u32 = _S960.x;
    var _S964 : u32 = searchCDF_0(vec2<u32>(_S963, u32(0)), vec2<u32>(u32(0), u32(1)), _S960.y, _S961.x);
    var _S965 : u32 = searchCDF_0(vec2<u32>(u32(0), _S964), _S959, _S963, _S961.y);
    var _S966 : vec2<f32> = (vec2<f32>(f32(_S965), f32(_S964)) + _S962) / vec2<f32>(_S960) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S967 : f32 = _S966.y;
    var _S968 : f32 = sin(_S967);
    var _S969 : f32 = _S966.x;
    var _S970 : vec3<f32> = skyFrame_0(vec3<f32>(_S968 * cos(_S969), cos(_S967), _S968 * sin(_S969)));
    var _S971 : f32 = environmentPdf_0(_S970);
    var _S972 : bool = !(_S971 > 0.0f);
    if(_S972)
    {
        var _S973 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S970, _S973, _S973, init_random_state_1);
    }
    var _S974 : Material = pathMaterial(surface_4.material, wavelength_7);
    var terms_2 : array<vec3<f32>, i32(6)>;
    var pdfs_4 : array<f32, i32(6)>;
    var _S975 : vec3<f32> = skyLobes_0(ray_1.unit_direction, _S970, surface_4, _S974, eta_2, is_inside_4, facets_4, _S971, &(terms_2), &(pdfs_4));
    var _S976 : vec3<f32> = vec3<f32>(0.0f);
    var _S977 : bool = (all((_S975 == _S976)));
    if(_S977)
    {
        return SkySample_x24init_0(_S970, _S976, _S976, init_random_state_1);
    }
    var _S978 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_4, is_inside_4, _S970);
    return SkySample_x24init_0(_S970, _S978, _S975 * _S978, init_random_state_1);
}

fn safeDivide( a_5 : vec3<f32>,  b_3 : vec3<f32>) -> vec3<f32>
{
    var _S979 : vec3<f32> = a_5 / b_3;
    var _S980 : vec3<f32> = vec3<f32>(0.0f);
    var _S981 : vec3<bool> = b_3 == _S980;
    var _S982 : vec3<f32> = select(_S979, _S980, _S981);
    return _S982;
}

fn withEnd( r_3 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_10 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_3;
    var _S983 : u32 = (insertBits((r_3.path), (end_0), (u32(0)), (u32(5))));
    var _S984 : u32 = (insertBits((_S983), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S984;
    candidate_0.f = f_10;
    return candidate_0;
}

fn resamplingTarget( f_11 : vec3<f32>) -> f32
{
    var _S985 : f32 = rgb_to_greyscale(abs(f_11));
    return _S985;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_1 : vec3<f32>)
{
    var _S986 : f32 = resamplingTarget(weight_1);
    var _S987 : bool = _S986 > 0.0f;
    var _S988 : bool;
    if(_S987)
    {
        _S988 = _S986 < 3.00000000549775576e+38f;
    }
    else
    {
        _S988 = false;
    }
    var _S989 : bool = !_S988;
    if(_S989)
    {
        return;
    }
    var _S990 : f32 = (*sel_0).w_sum + _S986;
    (*sel_0).w_sum = _S990;
    var _S991 : vec3<f32> = (*sel_0).color + weight_1;
    (*sel_0).color = _S991;
    var _S992 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S992.state;
    var _S993 : bool = (_S992.value * (*sel_0).w_sum) <= _S986;
    if(_S993)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn environmentMapped_0() -> bool
{
    var _S994 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S994 > vec2<u32>(u32(1)))));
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

fn SampleBSDF_x24init_0( unit_direction_1 : vec3<f32>,  throughput_0 : vec3<f32>,  random_state_7 : u32,  refracted_6 : bool,  lobe_1 : u32,  pdf_4 : f32) -> SampleBSDF
{
    var _S995 : SampleBSDF;
    _S995.unit_direction = unit_direction_1;
    _S995.throughput = throughput_0;
    _S995.random_state = random_state_7;
    _S995.refracted = refracted_6;
    _S995.lobe = lobe_1;
    _S995.pdf = pdf_4;
    return _S995;
}

fn sheenVelvetSample( v_9 : vec3<f32>,  n_i_8 : vec3<f32>,  n_i_dot_v_3 : f32,  material_23 : Material,  w_13 : Weights,  random_state_8 : u32) -> SampleBSDF
{
    var _S996 : vec2<f32> = drawPair(random_state_8, u32(3));
    var _S997 : f32 = _S996.x;
    var _S998 : f32 = sqrt(max(0.0f, 1.0f - _S997 * _S997));
    var _S999 : f32 = 6.28318548202514648f * _S996.y;
    var _S1000 : vec3<f32> = tangentToWorld(vec3<f32>(_S998 * cos(_S999), _S997, _S998 * sin(_S999)), n_i_8);
    var _S1001 : vec3<f32> = (normalize((_S1000 + v_9)));
    var _S1002 : vec3<f32> = sheenVelvetBSDF(_S1000, v_9, _S1001, n_i_8, material_23, w_13);
    var _S1003 : f32 = sheenVelvetPDF(_S997, n_i_dot_v_3, w_13);
    return SampleBSDF_x24init_0(_S1000, _S1002, random_state_8, false, u32(4), _S1003);
}

fn coatSample( in_dir_8 : vec3<f32>,  v_10 : vec3<f32>,  coat_h_4 : vec3<f32>,  coat_frame_5 : CoatFrame,  w_14 : Weights,  random_state_9 : u32) -> SampleBSDF
{
    var _S1004 : vec3<f32> = (normalize((reflect(in_dir_8, coat_h_4))));
    var _S1005 : vec3<f32> = coatBSDF(w_14);
    var _S1006 : f32 = coatPDF(v_10, coat_h_4, coat_frame_5, w_14);
    return SampleBSDF_x24init_0(_S1004, _S1005, random_state_9, false, u32(5), _S1006);
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S1007 : f32 = sqrt(random_1_0);
    var _S1008 : f32 = 6.28318548202514648f * random_2_0;
    var _S1009 : f32 = _S1007 * cos(_S1008);
    var _S1010 : f32 = _S1007 * sin(_S1008);
    var _S1011 : f32 = sqrt(max(0.0f, 1.0f - _S1009 * _S1009 - _S1010 * _S1010));
    return vec3<f32>(_S1009, _S1011, _S1010);
}

fn diffuseSample( u_2 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_4 : f32,  material_24 : Material,  w_15 : Weights,  random_state_10 : u32) -> SampleBSDF
{
    var _S1012 : vec2<f32> = drawPair(random_state_10, u32(3));
    var _S1013 : vec3<f32> = sampleCosWeightedHemisphere(_S1012.x, _S1012.y);
    var _S1014 : bool = u_2 < (w_15.p_diffuse * w_15.translucent_share);
    var _S1015 : f32 = _S1013.y;
    var _S1016 : f32 = - _S1015;
    var _S1017 : f32 = select(_S1015, _S1016, _S1014);
    var _S1018 : vec3<f32> = tangentToWorld(vec3<f32>(_S1013.x, _S1017, _S1013.z), n_i_9);
    var _S1019 : vec3<f32> = diffuseBSDF(_S1018, n_i_9, material_24, w_15);
    var _S1020 : f32 = diffusePDF(_S1017, n_i_dot_v_4, material_24, w_15);
    return SampleBSDF_x24init_0(_S1018, _S1019, random_state_10, _S1014, u32(0), _S1020);
}

fn refractSample( ggx_n_2 : vec3<f32>,  n_i_10 : vec3<f32>,  alpha_7 : f32,  frame_5 : AnisotropicFrame,  material_25 : Material,  w_16 : Weights,  pdf_h_2 : f32,  eta_i_7 : f32,  eta_o_6 : f32,  random_state_11 : u32) -> SampleBSDF
{
    var _S1021 : f32 = maskingG1(w_16.refracted, n_i_10, -1.0f, alpha_7, frame_5);
    var _S1022 : vec3<f32> = refractBSDF(_S1021, material_25, w_16);
    var _S1023 : f32 = refractPDF(dot(w_16.refracted, ggx_n_2), pdf_h_2, w_16, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_16.refracted, _S1022, random_state_11, true, u32(1), _S1023);
}

fn reflectSample( in_dir_9 : vec3<f32>,  ggx_n_3 : vec3<f32>,  n_i_11 : vec3<f32>,  alpha_8 : f32,  frame_6 : AnisotropicFrame,  w_17 : Weights,  pdf_h_3 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S1024 : vec3<f32> = (normalize((reflect(in_dir_9, ggx_n_3))));
    var _S1025 : f32 = maskingG1(_S1024, n_i_11, 1.0f, alpha_8, frame_6);
    var _S1026 : vec3<f32> = reflectBSDF(_S1025, w_17);
    var _S1027 : f32 = reflectPDF(pdf_h_3, w_17);
    return SampleBSDF_x24init_0(_S1024, _S1026, random_state_12, false, u32(2), _S1027);
}

fn sampleBSDF( in_dir_10 : vec3<f32>,  n_8 : vec3<f32>,  material_26 : Material,  eta_i_8 : f32,  eta_o_7 : f32,  facets_5 : Facets,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var _S1028 : vec3<f32> = ((-(in_dir_10)));
    var _S1029 : f32 = dot(n_8, _S1028);
    var _S1030 : f32 = (sign((_S1029)));
    var n_i_12 : vec3<f32> = n_8 * vec3<f32>(_S1030);
    var _S1031 : f32 = abs(_S1029);
    var _S1032 : f32 = material_26.roughness;
    var _S1033 : f32 = _S1032 * _S1032;
    var _S1034 : AnisotropicFrame = anisotropicFrame(material_26, n_i_12);
    var _S1035 : SheenProfile = sheenProfile(_S1028, n_i_12, material_26);
    var _S1036 : CoatFrame = coatFrame(material_26, n_i_12);
    var _S1037 : vec3<f32> = coatSeries(_S1036, material_26);
    var _S1038 : Weights = lobeWeights(in_dir_10, _S1028, n_i_12, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1034, _S1035, _S1036, _S1037, material_26, eta_i_8, eta_o_7);
    var _S1039 : Random = draw(random_init_0, u32(2));
    var _S1040 : bool = (_S1039.value) < (_S1038.p_sheen_velvet);
    if(_S1040)
    {
        var _S1041 : SampleBSDF = sheenVelvetSample(_S1028, n_i_12, _S1031, material_26, _S1038, _S1039.state);
        return _S1041;
    }
    var _S1042 : f32 = _S1039.value - _S1038.p_sheen_velvet;
    var _S1043 : bool = _S1042 < (_S1038.p_coat);
    if(_S1043)
    {
        var _S1044 : SampleBSDF = coatSample(in_dir_10, _S1028, facets_5.coat_h, _S1036, _S1038, _S1039.state);
        return _S1044;
    }
    var _S1045 : f32 = _S1042 - _S1038.p_coat;
    var _S1046 : bool = _S1045 < (_S1038.p_diffuse);
    if(_S1046)
    {
        var _S1047 : SampleBSDF = diffuseSample(_S1045, n_i_12, _S1031, material_26, _S1038, _S1039.state);
        return _S1047;
    }
    var _S1048 : f32 = vndfPDF(_S1028, facets_5.h, n_i_12, _S1031, _S1033, _S1034, _S1038.v_dot_h);
    var _S1049 : bool = _S1045 < (_S1038.p_diffuse + _S1038.p_refract);
    if(_S1049)
    {
        var _S1050 : SampleBSDF = refractSample(facets_5.h, n_i_12, _S1033, _S1034, material_26, _S1038, _S1048, eta_i_8, eta_o_7, _S1039.state);
        return _S1050;
    }
    var _S1051 : SampleBSDF = reflectSample(in_dir_10, facets_5.h, n_i_12, _S1033, _S1034, _S1038, _S1048, _S1039.state);
    return _S1051;
}

fn refractedHalf( in_dir_11 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_9 : vec3<f32>,  eta_i_9 : f32,  eta_o_8 : f32) -> vec3<f32>
{
    var _S1052 : vec3<f32> = ((-(in_dir_11)));
    var _S1053 : vec3<f32> = ((-(vec3<f32>(eta_i_9) * _S1052 + vec3<f32>(eta_o_8) * out_dir_2)));
    var _S1054 : vec3<f32> = (normalize((_S1053)));
    var _S1055 : f32 = (sign((dot(n_9, _S1052))));
    var _S1056 : f32 = (sign((dot(_S1053, n_9 * vec3<f32>(_S1055)))));
    return _S1054 * vec3<f32>(_S1056);
}

fn escapeWeight_0( pdf_5 : f32,  dir_11 : vec3<f32>) -> f32
{
    var _S1057 : bool = pdf_5 <= 0.0f;
    var _S1058 : bool;
    if(_S1057)
    {
        _S1058 = true;
    }
    else
    {
        var _S1059 : bool = environmentMapped_0();
        _S1058 = !_S1059;
    }
    if(_S1058)
    {
        return 1.0f;
    }
    var _S1060 : f32 = environmentPdf_0(dir_11);
    return pdf_5 / (pdf_5 + _S1060);
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S1061 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S1061.x, max(_S1061.y, _S1061.z)), 0.0f, 1.0f);
}

fn environment_0( dir_12 : vec3<f32>) -> vec3<f32>
{
    var _S1062 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S1063 : bool = (all((_S1062 > vec2<u32>(u32(1)))));
    if(_S1063)
    {
        var _S1064 : vec3<f32> = (env_map_sample((dir_12)));
        return _S1064;
    }
    var _S1065 : vec3<f32> = (uniforms_float.ambient);
    return _S1065;
}

fn escape_0( r_4 : Reservoir,  replay_0 : bool,  stop_0 : u32,  rc_1 : u32,  end_1 : u32,  end_type_1 : u32,  scale_1 : f32,  strata_0 : u32,  chain_0 : Reservoir,  chain_throughput_0 : vec3<f32>,  b_4 : u32,  ray_2 : Ray,  throughput_2 : vec3<f32>,  density_2 : f32,  prev_0 : Vertex,  nee_vertex_0 : NEEVertex,  sky_pdf_0 : f32,  spectral_weight_0 : vec3<f32>,  wavelength_8 : f32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S1066 : Shift = Shift_x24init_0(vec3<f32>(0.0f), 0.0f);
    var _S1067 : bool = !nee_vertex_0.none;
    var _S1068 : f32 = select(0.0f, sky_pdf_0, _S1067);
    var _S1069 : f32 = escapeWeight_0(_S1068, ray_2.unit_direction);
    var _S1070 : vec3<f32> = environment_0(ray_2.unit_direction);
    var _S1071 : vec3<f32> = pathColor(throughput_2 * _S1070, spectral_weight_0, wavelength_8);
    if(replay_0)
    {
        var _S1072 : bool = b_4 == stop_0;
        var _S1073 : bool;
        if(_S1072)
        {
            _S1073 = rc_1 == u32(3);
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            return Shift_x24init_0(_S1071 * vec3<f32>(_S1069) / vec3<f32>(r_4.jac), density_2 / r_4.jac);
        }
        var _S1074 : bool = rc_1 == u32(0);
        if(_S1074)
        {
            _S1073 = end_type_1 == u32(3);
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            _S1073 = b_4 == end_1;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            _S1073 = !prev_0.rough;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            return Shift_x24init_0(_S1071 * vec3<f32>(_S1069), 1.0f);
        }
        return _S1066;
    }
    var candidate_2 : Reservoir = chain_0;
    var _S1075 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
    var _S1076 : bool = _S1075 == u32(1);
    if(_S1076)
    {
        var _S1077 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
        var _S1078 : bool = _S1077 == b_4;
        var _S1079 : f32 = select(_S1069, 1.0f, _S1078);
        var _S1080 : vec3<f32> = safeDivide(_S1071 * vec3<f32>(_S1079), chain_throughput_0);
        candidate_2.radiance = _S1080;
    }
    else
    {
        if(prev_0.rough)
        {
            var _S1081 : u32 = (insertBits((strata_0), (b_4 + u32(1)), (u32(5)), (u32(5))));
            var _S1082 : u32 = (insertBits((_S1081), (u32(3)), (u32(10)), (u32(2))));
            var _S1083 : u32 = (insertBits((_S1082), (prev_0.lobe), (u32(15)), (u32(3))));
            var _S1084 : u32 = select(u32(0), u32(1), prev_0.inside);
            var _S1085 : u32 = (insertBits((_S1083), (_S1084), (u32(22)), (u32(1))));
            candidate_2.path = _S1085;
            candidate_2.jac = prev_0.pdf;
            candidate_2.dir = ray_2.unit_direction;
        }
    }
    var _S1086 : vec3<f32> = _S1071 * vec3<f32>(_S1069);
    var _S1087 : Reservoir = withEnd(candidate_2, u32(3), b_4, _S1086);
    offer(&((*sel_1)), _S1087, _S1086 * vec3<f32>(scale_1) / vec3<f32>(density_2));
    return _S1066;
}

fn walk_0( dom_3 : Domain,  r_5 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_2 : ptr<function, Selection>) -> Shift
{
    var _S1088 : vec3<f32> = vec3<f32>(0.0f);
    var _S1089 : Shift = Shift_x24init_0(_S1088, 0.0f);
    var _S1090 : u32 = (extractBits((r_5.path), (u32(0)), (u32(5))));
    var _S1091 : u32 = (extractBits((r_5.path), (u32(5)), (u32(5))));
    var _S1092 : u32 = (extractBits((r_5.path), (u32(10)), (u32(2))));
    var _S1093 : u32 = (extractBits((r_5.path), (u32(12)), (u32(3))));
    var is_inside_5 : bool;
    if(replay_1)
    {
        var _S1094 : bool = _S1093 == u32(4);
        var _S1095 : u32 = select(u32(0), u32(1), _S1094);
        var _S1096 : u32 = _S1090 + _S1095;
        var _S1097 : u32 = (uniforms_uint.max_bounces);
        var _S1098 : bool = _S1093 == u32(1);
        if(_S1098)
        {
            is_inside_5 = true;
        }
        else
        {
            is_inside_5 = _S1093 == u32(2);
        }
        var _S1099 : u32 = select(u32(0), u32(1), is_inside_5);
        is_inside_5 = _S1096 > (_S1097 + _S1099);
    }
    else
    {
        is_inside_5 = false;
    }
    if(is_inside_5)
    {
        return _S1089;
    }
    var _S1100 : u32 = _S1091 - u32(1);
    var _S1101 : bool = _S1093 == u32(3);
    var _S1102 : u32 = select(u32(0), u32(1), _S1101);
    var _S1103 : u32 = _S1090 + _S1102;
    var _S1104 : bool = _S1092 == u32(0);
    var _S1105 : u32 = select(_S1100, _S1103, _S1104);
    var _S1106 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((r_5.rc.zw))), r_5.rc.x, r_5.rc.y, u32(0), 0.0f);
    var _S1107 : vec3<f32> = (normalize((dom_3.x1 - dom_3.x0)));
    var _S1108 : Ray = Ray_x24init_0(dom_3.x1, _S1107);
    var ray_3 : Ray = _S1108;
    var hit_2 : Hit = dom_3.hit;
    var _S1109 : vec3<f32> = vec3<f32>(1.0f);
    var _S1110 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S1088, _S1088, _S1088);
    var nee_vertex_1 : NEEVertex = _S1110;
    var _S1111 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_1 : Vertex = _S1111;
    var _S1112 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1088, 0.0f, vec4<u32>(u32(0)), _S1088, _S1088);
    var chain_1 : Reservoir = _S1112;
    chain_1.seed = r_5.seed;
    var _S1113 : u32 = (extractBits((r_5.path), (u32(24)), (u32(8))));
    var _S1114 : u32 = (insertBits((u32(0)), (_S1113), (u32(24)), (u32(8))));
    chain_1.path = _S1114;
    is_inside_5 = false;
    var wavelength_9 : f32 = 0.0f;
    var threshold_0 : f32 = 0.0f;
    var spectral_weight_1 : vec3<f32> = _S1109;
    var chain_throughput_1 : vec3<f32> = _S1088;
    var reconnection_0 : vec3<f32> = _S1088;
    var b_5 : u32 = u32(0);
    var throughput_3 : vec3<f32> = _S1109;
    var scatter_in_0 : vec3<f32> = _S1088;
    var extinction_in_0 : vec3<f32> = _S1088;
    var density_3 : f32 = 1.0f;
    var sky_pdf_1 : f32 = 0.0f;
    loop
    {
        var _S1115 : bool = ((true));
        var _S1116 : bool;
        if(_S1115)
        {
            _S1116 = (hit_2.is_point_light) == u32(1);
        }
        else
        {
            _S1116 = false;
        }
        var _S1117 : bool;
        if(replay_1)
        {
            _S1117 = _S1092 == u32(1);
        }
        else
        {
            _S1117 = false;
        }
        var _S1118 : bool;
        if(_S1117)
        {
            _S1118 = b_5 == _S1091;
        }
        else
        {
            _S1118 = false;
        }
        var _S1119 : bool;
        if(_S1118)
        {
            var _S1120 : bool = (hit_2.instance_index) != (_S1106.instance_index);
            if(_S1120)
            {
                _S1119 = true;
            }
            else
            {
                _S1119 = (hit_2.triangle_index) != (_S1106.triangle_index);
            }
        }
        else
        {
            _S1119 = false;
        }
        if(_S1119)
        {
            return _S1089;
        }
        var _S1121 : Surface = Surface_x24init_0(_S1088, _S1088, 0.0f, Material_x24init_0(_S1088, _S1088, 0.0f, 0.0f, 0.0f, 0.0f, _S1088, _S1109, 1.0f, _S1088, _S1088, 0.5f, 0.0f, 0.0f, _S1088, 0.0f, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1109, _S1088), false, u32(0));
        var _S1122 : bool = !_S1116;
        var scatter_0 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_4 : vec3<f32>;
        var surface_5 : Surface;
        if(_S1122)
        {
            var _S1123 : u32 = noiseAddress(r_5.seed, b_5);
            var _S1124 : Surface = (surfaceAt((hit_2), (ray_3.origin), (_S1123)));
            var surface_6 : Surface = facingRay_0(_S1124, ray_3.unit_direction);
            if(is_inside_5)
            {
                var _S1125 : f32 = hit_2.distance;
                var _S1126 : f32 = upsample(surface_6.material.absorption, wavelength_9);
                var _S1127 : vec3<f32> = vec3<f32>(_S1126);
                var _S1128 : bool = wavelength_9 > 0.0f;
                var _S1129 : vec3<f32> = select(surface_6.material.absorption, _S1127, _S1128);
                var _S1130 : vec3<f32> = beerLambert(_S1125, _S1129);
                var _S1131 : vec3<f32> = throughput_3 * _S1130;
                front_n_0 = _S1131;
            }
            else
            {
                front_n_0 = throughput_3;
            }
            var _S1132 : bool = !surface_6.skip;
            var geometry_density_1 : f32 = abs(dot(surface_6.geometry_n, ray_3.unit_direction)) / (hit_2.distance * hit_2.distance);
            var _S1133 : bool = b_5 == u32(0);
            if(_S1133)
            {
                var _S1134 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1134;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S1135 : vec3<f32> = front_n_0;
            var _S1136 : f32 = geometry_density_0;
            scatter_0 = _S1132;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1136;
            front_n_0 = _S1124.smooth_n;
            surface_5 = surface_6;
            throughput_4 = _S1135;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            front_n_0 = _S1088;
            surface_5 = _S1121;
            throughput_4 = throughput_3;
        }
        var _S1137 : bool;
        if(scatter_0)
        {
            _S1137 = prev_1.rough;
        }
        else
        {
            _S1137 = false;
        }
        var _S1138 : bool;
        if(_S1137)
        {
            _S1138 = (prev_1.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1138 = false;
        }
        var _S1139 : Surface = surface_5;
        var _S1140 : f32 = dot(surface_5.smooth_n, (vec3<f32>(0) - ray_3.unit_direction));
        var _S1141 : bool = ((true));
        var _S1142 : bool;
        if(_S1141)
        {
            _S1142 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1142 = false;
        }
        var _S1143 : bool;
        if(_S1142)
        {
            _S1143 = scatter_0;
        }
        else
        {
            _S1143 = false;
        }
        var _S1144 : bool;
        if(_S1143)
        {
            var _S1145 : bool = dispersive(surface_5.material);
            _S1144 = _S1145;
        }
        else
        {
            _S1144 = false;
        }
        var throughput_5 : vec3<f32>;
        if(_S1144)
        {
            var _S1146 : u32 = stream(r_5.seed, u32(512));
            var _S1147 : Random = pcg(_S1146);
            var _S1148 : u32 = (extractBits((r_5.path), (u32(25)), (u32(7))));
            var _S1149 : f32 = (f32(_S1148) + _S1147.value) / 128.0f;
            var _S1150 : u32 = (extractBits((r_5.path), (u32(24)), (u32(1))));
            var _S1151 : bool = _S1150 == u32(1);
            var _S1152 : f32 = select(_S1147.value, _S1149, _S1151);
            var _S1153 : vec2<f32> = sampleWavelength(_S1152);
            var wavelength_10 : f32 = _S1153.x;
            var _S1154 : vec3<f32> = wavelengthWeights(wavelength_10);
            var _S1155 : vec3<f32> = _S1154 / vec3<f32>(_S1153.y);
            var _S1156 : f32 = upsample(throughput_4, wavelength_10);
            var _S1157 : vec3<f32> = vec3<f32>(_S1156);
            var _S1158 : f32 = upsample(scatter_in_0, wavelength_10);
            var _S1159 : vec3<f32> = vec3<f32>(_S1158);
            var _S1160 : f32 = upsample(extinction_in_0, wavelength_10);
            var _S1161 : vec3<f32> = vec3<f32>(_S1160);
            wavelength_9 = wavelength_10;
            spectral_weight_1 = _S1155;
            throughput_5 = _S1157;
            scatter_in_0 = _S1159;
            extinction_in_0 = _S1161;
        }
        else
        {
            throughput_5 = throughput_4;
        }
        var _S1162 : Material = pathMaterial(surface_5.material, wavelength_9);
        var _S1163 : bool = isTranslucent_0(_S1162);
        var _S1164 : vec2<f32> = wavelengthEta(_S1162, _S1140, wavelength_9);
        var _S1165 : Surface = surface_5;
        var facets_6 : Facets = drawFacets(ray_3.unit_direction, _S1139.smooth_n, _S1162, surface_5.random_state);
        var _S1166 : bool;
        if(scatter_0)
        {
            var _S1167 : u32 = (uniforms_uint.max_bounces);
            _S1166 = b_5 <= _S1167;
        }
        else
        {
            _S1166 = false;
        }
        var _S1168 : bool;
        if(_S1166)
        {
            var _S1169 : bool = neeDecision(_S1162, _S1140, _S1164.x, _S1164.y);
            _S1168 = _S1169;
        }
        else
        {
            _S1168 = false;
        }
        var _S1170 : vec3<f32> = emitted_0(_S1162.emissive, ray_3.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S1116)
        {
            var _S1171 : u32 = arrivalLobe_0(b_5, prev_1.lobe);
            var _S1172 : vec3<f32> = (calculatePointLightContrib((hit_2.instance_index)));
            emission_0 = _S1172;
        }
        else
        {
            emission_0 = _S1170;
        }
        var _S1173 : bool = !replay_1;
        var _S1174 : bool;
        if(_S1173)
        {
            _S1174 = true;
        }
        else
        {
            _S1174 = b_5 >= _S1105;
        }
        var _S1175 : bool;
        if(_S1174)
        {
            var _S1176 : f32 = rgb_to_greyscale(emission_0);
            _S1175 = _S1176 > 0.0f;
        }
        else
        {
            _S1175 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S1175)
        {
            var _S1177 : f32 = emissionWeight_0(nee_vertex_1, hit_2, ray_3.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S1177);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S1178 : bool;
        if(replay_1)
        {
            _S1178 = _S1092 == u32(1);
        }
        else
        {
            _S1178 = false;
        }
        var _S1179 : bool;
        if(_S1178)
        {
            _S1179 = b_5 > _S1091;
        }
        else
        {
            _S1179 = false;
        }
        var _S1180 : bool;
        if(_S1179)
        {
            _S1180 = b_5 == _S1090;
        }
        else
        {
            _S1180 = false;
        }
        var _S1181 : bool;
        if(_S1180)
        {
            var _S1182 : bool = _S1093 == u32(1);
            if(_S1182)
            {
                _S1181 = true;
            }
            else
            {
                _S1181 = _S1093 == u32(2);
            }
        }
        else
        {
            _S1181 = false;
        }
        if(_S1181)
        {
            var _S1183 : bool = _S1116 != (_S1093 == u32(2));
            if(_S1183)
            {
                return _S1089;
            }
            var _S1184 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1184 / vec3<f32>(r_5.jac), density_3 / r_5.jac);
        }
        var _S1185 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
        var _S1186 : bool = _S1185 == u32(1);
        var here_0 : Reservoir = chain_1;
        var _S1187 : u32 = (insertBits((_S1114), (b_5), (u32(5)), (u32(5))));
        var _S1188 : u32 = (insertBits((_S1187), (u32(1)), (u32(10)), (u32(2))));
        var _S1189 : u32 = (insertBits((_S1188), (prev_1.lobe), (u32(15)), (u32(3))));
        var _S1190 : bool = prev_1.inside;
        var _S1191 : u32 = select(u32(0), u32(1), _S1190);
        var _S1192 : u32 = (insertBits((_S1189), (_S1191), (u32(22)), (u32(1))));
        here_0.path = _S1192;
        var _S1193 : u32 = here_0.path;
        var _S1194 : bool = wavelength_9 > 0.0f;
        var _S1195 : u32 = select(u32(0), u32(1), _S1194);
        var _S1196 : u32 = (insertBits((_S1193), (_S1195), (u32(23)), (u32(1))));
        here_0.path = _S1196;
        var _S1197 : f32 = prev_1.pdf * geometry_density_0;
        here_0.jac = _S1197;
        var _S1198 : vec4<u32> = vec4<u32>(hit_2.instance_index, hit_2.triangle_index, (bitcast<vec2<u32>>((hit_2.uv))));
        here_0.rc = _S1198;
        var _S1199 : bool;
        if(replay_1)
        {
            _S1199 = _S1092 == u32(1);
        }
        else
        {
            _S1199 = false;
        }
        var _S1200 : bool;
        if(_S1199)
        {
            _S1200 = b_5 == _S1091;
        }
        else
        {
            _S1200 = false;
        }
        var _S1201 : bool = b_5 == _S1105;
        var _S1202 : bool;
        if(_S1201)
        {
            var _S1203 : bool = !scatter_0;
            if(_S1203)
            {
                _S1202 = true;
            }
            else
            {
                var _S1204 : bool = _S1092 != u32(1);
                if(_S1204)
                {
                    _S1202 = _S1092 != u32(3);
                }
                else
                {
                    _S1202 = false;
                }
            }
        }
        else
        {
            _S1202 = false;
        }
        var _S1205 : bool;
        if(_S1202)
        {
            _S1205 = _S1092 == u32(2);
        }
        else
        {
            _S1205 = false;
        }
        var _S1206 : bool;
        if(_S1205)
        {
            _S1206 = !_S1138;
        }
        else
        {
            _S1206 = false;
        }
        var _S1207 : bool;
        if(_S1206)
        {
            _S1207 = _S1093 != u32(4);
        }
        else
        {
            _S1207 = false;
        }
        var _S1208 : bool = _S1091 == _S1090;
        var _S1209 : bool;
        if(_S1208)
        {
            _S1209 = _S1093 == u32(0);
        }
        else
        {
            _S1209 = false;
        }
        var _S1210 : bool;
        if(_S1209)
        {
            _S1210 = (hit_2.instance_index) == (_S1106.instance_index);
        }
        else
        {
            _S1210 = false;
        }
        var _S1211 : bool;
        if(_S1210)
        {
            _S1211 = (hit_2.triangle_index) == (_S1106.triangle_index);
        }
        else
        {
            _S1211 = false;
        }
        var _S1212 : bool;
        if(_S1211)
        {
            _S1212 = _S1138;
        }
        else
        {
            _S1212 = false;
        }
        var _S1213 : bool = select(_S1207, _S1212, _S1200);
        var _S1214 : bool;
        if(_S1168)
        {
            _S1214 = select(scatter_0, _S1213, replay_1);
        }
        else
        {
            _S1214 = false;
        }
        var _S1215 : TreeSample = TreeSample_x24init_0(_S1088, _S1088, 0.0f, u32(0));
        var lit_0 : vec3<f32>;
        var light_1 : TreeSample;
        if(_S1214)
        {
            var _S1216 : Surface = surface_5;
            var _S1217 : u32 = noiseAddress(r_5.seed, b_5);
            var _S1218 : TreeSample = sampleLightTree_0(ray_3.origin, _S1139.smooth_n, surface_5.geometry_n, surface_5.geometry_offset, _S1163, _S1217);
            var _S1219 : bool = (any(((_S1218.radiance) != _S1088)));
            if(_S1219)
            {
                var _S1220 : f32 = _S1164.x;
                var _S1221 : f32 = _S1164.y;
                var _S1222 : u32 = (uniforms_uint.max_bounces);
                var _S1223 : vec3<f32> = lightBSDF_0(ray_3.unit_direction, _S1218, _S1139.smooth_n, _S1216.geometry_n, _S1162, _S1220, _S1221, b_5 < _S1222, facets_6);
                lit_0 = _S1223;
            }
            else
            {
                lit_0 = _S1088;
            }
            light_1 = _S1218;
        }
        else
        {
            light_1 = _S1215;
            lit_0 = _S1088;
        }
        var _S1224 : bool;
        var _S1225 : bool;
        var wrong_side_0 : bool;
        var refracted_7 : bool;
        var _S1226 : bool;
        var density_4 : f32;
        var throughput_6 : vec3<f32>;
        if(_S1200)
        {
            var _S1227 : bool = !_S1138;
            if(_S1227)
            {
                return _S1089;
            }
            var _S1228 : u32 = (extractBits((r_5.path), (u32(23)), (u32(1))));
            var _S1229 : bool = _S1194 != (_S1228 == u32(1));
            if(_S1229)
            {
                return _S1089;
            }
            var throughput_7 : vec3<f32> = throughput_5 * vec3<f32>(geometry_density_0);
            var density_5 : f32 = density_3 * geometry_density_0;
            if(_S1208)
            {
                _S1224 = _S1093 == u32(1);
            }
            else
            {
                _S1224 = false;
            }
            if(_S1224)
            {
                var _S1230 : vec3<f32> = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1230 / vec3<f32>(r_5.jac), density_5 / r_5.jac);
            }
            if(_S1208)
            {
                _S1225 = _S1093 == u32(0);
            }
            else
            {
                _S1225 = false;
            }
            if(_S1225)
            {
                var _S1231 : bool = !_S1168;
                if(_S1231)
                {
                    is_inside_5 = true;
                }
                else
                {
                    var _S1232 : f32 = rgb_to_greyscale(light_1.radiance);
                    is_inside_5 = !(_S1232 > 0.0f);
                }
                if(is_inside_5)
                {
                    return _S1089;
                }
                var _S1233 : vec3<f32> = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1233 / vec3<f32>(r_5.jac), density_5 / r_5.jac);
            }
            if(_S1208)
            {
                wrong_side_0 = _S1093 == u32(4);
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S1234 : bool = !_S1168;
                if(_S1234)
                {
                    return _S1089;
                }
                var _S1235 : f32 = environmentPdf_0(r_5.dir);
                var _S1236 : vec3<f32> = skyBSDF(ray_3.unit_direction, r_5.dir, surface_5, _S1162, _S1164, is_inside_5, facets_6, _S1235);
                var _S1237 : vec3<f32> = pathColor(throughput_7 * _S1236 * r_5.radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1237 / vec3<f32>(r_5.jac), density_5 / r_5.jac);
            }
            var _S1238 : u32 = (extractBits((r_5.path), (u32(21)), (u32(1))));
            var _S1239 : bool = _S1168 != (_S1238 == u32(1));
            if(_S1239)
            {
                return _S1089;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1224 = _S1201;
            }
            else
            {
                _S1224 = false;
            }
            if(_S1224)
            {
                var _S1240 : bool = !scatter_0;
                if(_S1240)
                {
                    _S1225 = true;
                }
                else
                {
                    var _S1241 : bool = _S1092 != u32(1);
                    if(_S1241)
                    {
                        _S1225 = _S1092 != u32(3);
                    }
                    else
                    {
                        _S1225 = false;
                    }
                }
            }
            else
            {
                _S1225 = false;
            }
            if(_S1225)
            {
                var _S1242 : bool = _S1092 == u32(2);
                if(_S1242)
                {
                    _S1117 = _S1168;
                }
                else
                {
                    _S1117 = false;
                }
                if(_S1117)
                {
                    _S1117 = !_S1138;
                }
                else
                {
                    _S1117 = false;
                }
                if(_S1117)
                {
                    _S1117 = _S1093 == u32(4);
                }
                else
                {
                    _S1117 = false;
                }
                if(_S1117)
                {
                    var _S1243 : u32 = noiseAddress(r_5.seed, b_5);
                    var _S1244 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S1164, is_inside_5, _S1243, facets_6);
                    var _S1245 : vec3<f32> = pathColor(throughput_5 * _S1244.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1245, 1.0f);
                }
                if(_S1242)
                {
                    is_inside_5 = _S1168;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S1138;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1246 : f32 = rgb_to_greyscale(light_1.radiance);
                    var _S1247 : bool = !(_S1246 > 0.0f);
                    if(_S1247)
                    {
                        return _S1089;
                    }
                    var _S1248 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1248, 1.0f);
                }
                if(_S1104)
                {
                    is_inside_5 = _S1093 == u32(2);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = _S1116;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1249 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1249, 1.0f);
                }
                if(_S1104)
                {
                    is_inside_5 = _S1093 == u32(1);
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
                    is_inside_5 = !_S1138;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1250 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1250, 1.0f);
                }
                return _S1089;
            }
            else
            {
                if(_S1173)
                {
                    wrong_side_0 = scatter_0;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    var _S1251 : bool = b_5 > u32(0);
                    if(_S1251)
                    {
                        var candidate_3 : Reservoir = chain_1;
                        if(_S1186)
                        {
                            var _S1252 : vec3<f32> = safeDivide(throughput_5 * emission_1, chain_throughput_1);
                            candidate_3.radiance = _S1252;
                        }
                        else
                        {
                            if(_S1138)
                            {
                                candidate_3 = here_0;
                            }
                        }
                        var _S1253 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                        var _S1254 : Reservoir = withEnd(candidate_3, u32(1), b_5, _S1253);
                        offer(&((*sel_2)), _S1254, _S1253 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S1168)
                    {
                        var _S1255 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                        var candidate_4 : Reservoir = chain_1;
                        if(_S1186)
                        {
                            var _S1256 : vec3<f32> = safeDivide(_S1255, chain_throughput_1);
                            candidate_4.radiance = _S1256;
                        }
                        else
                        {
                            if(_S1138)
                            {
                                candidate_4 = here_0;
                                var _S1257 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S1257;
                                candidate_4.dir = light_1.dir;
                                candidate_4.radiance = light_1.radiance;
                            }
                            else
                            {
                                var _S1258 : u32 = (insertBits((_S1114), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1259 : u32 = (insertBits((_S1258), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S1259;
                            }
                        }
                        var _S1260 : Reservoir = withEnd(candidate_4, u32(0), b_5, _S1255);
                        offer(&((*sel_2)), _S1260, _S1255 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S1168)
                    {
                        var _S1261 : bool = environmentMapped_0();
                        refracted_7 = _S1261;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        var _S1262 : u32 = (uniforms_uint.max_bounces);
                        _S1226 = b_5 < _S1262;
                    }
                    else
                    {
                        _S1226 = false;
                    }
                    if(_S1226)
                    {
                        var _S1263 : u32 = noiseAddress(r_5.seed, b_5);
                        var _S1264 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S1164, is_inside_5, _S1263, facets_6);
                        var _S1265 : vec3<f32> = pathColor(throughput_5 * _S1264.color, spectral_weight_1, wavelength_9);
                        var candidate_5 : Reservoir = chain_1;
                        if(_S1186)
                        {
                            var _S1266 : vec3<f32> = safeDivide(_S1265, chain_throughput_1);
                            candidate_5.radiance = _S1266;
                        }
                        else
                        {
                            if(_S1138)
                            {
                                candidate_5 = here_0;
                                var _S1267 : u32 = (insertBits((candidate_5.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_5.path = _S1267;
                                candidate_5.dir = _S1264.dir;
                                candidate_5.radiance = _S1264.radiance;
                            }
                            else
                            {
                                var _S1268 : u32 = (insertBits((_S1114), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1269 : u32 = (insertBits((_S1268), (u32(2)), (u32(10)), (u32(2))));
                                candidate_5.path = _S1269;
                            }
                        }
                        var _S1270 : Reservoir = withEnd(candidate_5, u32(4), b_5, _S1265);
                        offer(&((*sel_2)), _S1270, _S1265 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_3;
        }
        if(scatter_0)
        {
            var _S1271 : u32 = (uniforms_uint.max_bounces);
            _S1224 = b_5 <= _S1271;
        }
        else
        {
            _S1224 = false;
        }
        var _S1272 : bool;
        var _S1273 : bool;
        var _S1274 : bool;
        var straight_0 : bool;
        var _S1275 : bool;
        var _S1276 : bool;
        var _S1277 : bool;
        var _S1278 : bool;
        var density_6 : f32;
        var survival_probability_0 : f32;
        if(_S1224)
        {
            if(replay_1)
            {
                _S1225 = _S1201;
            }
            else
            {
                _S1225 = false;
            }
            var _S1279 : u32 = (extractBits((r_5.path), (u32(15)), (u32(3))));
            var _S1280 : u32 = (extractBits((r_5.path), (u32(18)), (u32(3))));
            var _S1281 : u32 = select(_S1279, _S1280, _S1200);
            var refracted_8 : bool = _S1281 == u32(1);
            var _S1282 : SampleBSDF = SampleBSDF_x24init_0(_S1088, _S1088, u32(0), false, u32(0), 0.0f);
            var lobe_2 : SampleBSDF = _S1282;
            var dir_13 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            var lobe_index_0 : u32;
            if(_S1225)
            {
                var _S1283 : u32 = (extractBits((r_5.path), (u32(22)), (u32(1))));
                var _S1284 : bool = is_inside_5 != (_S1283 == u32(1));
                if(_S1284)
                {
                    return _S1089;
                }
                var _S1285 : bool = _S1092 == u32(1);
                if(_S1285)
                {
                    var _S1286 : vec3<f32> = (hitPosition((_S1106)));
                    dir_13 = _S1286;
                }
                else
                {
                    dir_13 = reconnection_0;
                }
                if(refracted_8)
                {
                    refracted_7 = true;
                }
                else
                {
                    var _S1287 : bool = isTranslucent_0(_S1162);
                    if(_S1287)
                    {
                        wrong_side_0 = _S1281 == u32(0);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1288 : vec3<f32> = dir_13 - ray_3.origin;
                        var _S1289 : vec3<f32> = select(r_5.dir, _S1288, _S1285);
                        refracted_7 = (dot(_S1139.smooth_n, _S1289) * _S1140) < 0.0f;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                }
                if(_S1285)
                {
                    var _S1290 : vec3<f32> = ray_3.origin;
                    var _S1291 : Surface = surface_5;
                    var _S1292 : vec3<f32> = (vec3<f32>(0) - _S1139.smooth_n);
                    var _S1293 : bool = is_inside_5 != refracted_7;
                    var _S1294 : vec3<f32> = select(_S1139.smooth_n, _S1292, _S1293);
                    var _S1295 : vec3<f32> = (normalize((dir_13 - (_S1290 + vec3<f32>(_S1291.geometry_offset) * _S1294))));
                    reconnection_1 = _S1295;
                }
                else
                {
                    reconnection_1 = r_5.dir;
                }
                var _S1296 : bool = wrongSide_0(is_inside_5, refracted_7, reconnection_1, surface_5.geometry_n);
                if(_S1296)
                {
                    return _S1089;
                }
                var _S1297 : vec3<f32> = dir_13;
                dir_13 = reconnection_1;
                lobe_index_0 = _S1281;
                wrong_side_0 = false;
                reconnection_1 = _S1297;
            }
            else
            {
                var _S1298 : bool = !_S1200;
                if(_S1298)
                {
                    var _S1299 : f32 = _S1164.x;
                    var _S1300 : f32 = _S1164.y;
                    var _S1301 : vec2<f32> = vec2<f32>(0.0f);
                    var _S1302 : SampleBSDF = sampleBSDF(ray_3.unit_direction, _S1139.smooth_n, _S1162, _S1299, _S1300, facets_6, _S1165.random_state, _S1301);
                    var bsdf_sampled_0 : SampleBSDF = _S1302;
                    var _S1303 : Surface = surface_5;
                    var wrong_side_1 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_5.geometry_n);
                    if(wrong_side_1)
                    {
                        wrong_side_0 = (_S1162.transmission) > 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1304 : Facets = drawFacets(bsdf_sampled_0.unit_direction, _S1303.geometry_n, _S1162, bsdf_sampled_0.random_state);
                        var _S1305 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, _S1303.geometry_n, _S1162, _S1299, _S1300, _S1304, bsdf_sampled_0.random_state, _S1301);
                        bsdf_sampled_0.unit_direction = _S1305.unit_direction;
                        bsdf_sampled_0.refracted = _S1305.refracted;
                        bsdf_sampled_0.throughput = _S1305.throughput;
                        bsdf_sampled_0.lobe = _S1305.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            var _S1306 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, _S1303.geometry_n))) * _S1303.geometry_n;
                            bsdf_sampled_0.unit_direction = _S1306;
                        }
                    }
                    var _S1307 : u32 = bsdf_sampled_0.lobe;
                    var _S1308 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S1309 : bool = bsdf_sampled_0.refracted;
                    lobe_2 = bsdf_sampled_0;
                    var _S1310 : f32 = bsdf_sampled_0.pdf;
                    var _S1311 : f32 = select(_S1310, 0.0f, wrong_side_1);
                    lobe_2.pdf = _S1311;
                    dir_13 = _S1308;
                    lobe_index_0 = _S1307;
                    wrong_side_0 = wrong_side_1;
                    refracted_7 = _S1309;
                }
                else
                {
                    dir_13 = r_5.dir;
                    lobe_index_0 = _S1281;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S1225)
            {
                _S1226 = true;
            }
            else
            {
                _S1226 = _S1200;
            }
            var throughput_8 : vec3<f32>;
            var throughput_9 : vec3<f32>;
            if(_S1226)
            {
                var _S1312 : vec3<f32> = ray_3.unit_direction;
                var _S1313 : vec3<f32> = ((-(_S1312)));
                var _S1314 : f32 = (sign((_S1140)));
                var _S1315 : vec3<f32> = _S1139.smooth_n * vec3<f32>(_S1314);
                var _S1316 : f32 = dot(_S1315, dir_13);
                var _S1317 : f32 = _S1162.roughness;
                var _S1318 : f32 = _S1317 * _S1317;
                var _S1319 : AnisotropicFrame = anisotropicFrame(_S1162, _S1315);
                var _S1320 : SheenProfile = sheenProfile(_S1313, _S1315, _S1162);
                var _S1321 : CoatFrame = coatFrame(_S1162, _S1315);
                var _S1322 : vec3<f32> = coatSeries(_S1321, _S1162);
                var _S1323 : vec3<f32> = reflectedHalf(_S1312, dir_13);
                var _S1324 : bool = lobe_index_0 == u32(1);
                if(_S1324)
                {
                    var _S1325 : vec3<f32> = refractedHalf(_S1312, dir_13, _S1139.smooth_n, _S1164.x, _S1164.y);
                    throughput_8 = _S1325;
                }
                else
                {
                    throughput_8 = _S1323;
                }
                var _S1326 : vec3<f32> = facets_6.coat_h;
                var _S1327 : bool = (dot(_S1326, _S1326)) > 0.0f;
                var _S1328 : vec3<f32> = select(_S1088, _S1323, _S1327);
                var _S1329 : f32 = _S1164.x;
                var _S1330 : f32 = _S1164.y;
                var _S1331 : Weights = lobeWeights(_S1312, _S1313, _S1315, facets_6.h, facets_6.coat_h, throughput_8, _S1328, _S1319, _S1320, _S1321, _S1322, _S1162, _S1329, _S1330);
                switch(lobe_index_0)
                {
                case u32(0):
                    {
                        var _S1332 : f32 = diffusePDF(_S1316, abs(_S1140), _S1162, _S1331);
                        var _S1333 : vec3<f32> = diffuseBSDF(dir_13, _S1315, _S1162, _S1331);
                        density_6 = _S1332;
                        throughput_9 = _S1333;
                    }
                case u32(1):
                    {
                        var _S1334 : f32 = dot(dir_13, throughput_8);
                        var _S1335 : f32 = vndfPDF(_S1313, throughput_8, _S1315, abs(_S1140), _S1318, _S1319, _S1331.v_dot_h);
                        var _S1336 : f32 = refractPDF(_S1334, _S1335, _S1331, _S1329, _S1330);
                        var _S1337 : f32 = maskingG1(dir_13, _S1315, -1.0f, _S1318, _S1319);
                        var _S1338 : vec3<f32> = refractBSDF(_S1337, _S1162, _S1331);
                        density_6 = _S1336;
                        throughput_9 = _S1338;
                    }
                case u32(4):
                    {
                        var _S1339 : f32 = sheenVelvetPDF(_S1316, abs(_S1140), _S1331);
                        var _S1340 : vec3<f32> = sheenVelvetBSDF(dir_13, _S1313, _S1323, _S1315, _S1162, _S1331);
                        density_6 = _S1339;
                        throughput_9 = _S1340;
                    }
                case u32(5):
                    {
                        var _S1341 : f32 = coatPDF(_S1313, _S1328, _S1321, _S1331);
                        var _S1342 : vec3<f32> = coatBSDF(_S1331);
                        density_6 = _S1341;
                        throughput_9 = _S1342;
                    }
                default :
                    {
                        var _S1343 : f32 = vndfPDF(_S1313, throughput_8, _S1315, abs(_S1140), _S1318, _S1319, _S1331.v_dot_h);
                        var _S1344 : f32 = reflectPDF(_S1343, _S1331);
                        var _S1345 : f32 = maskingG1(dir_13, _S1315, 1.0f, _S1318, _S1319);
                        var _S1346 : vec3<f32> = reflectBSDF(_S1345, _S1331);
                        density_6 = _S1344;
                        throughput_9 = _S1346;
                    }
                }
                var _S1347 : bool = density_6 > 0.0f;
                if(_S1347)
                {
                    var _S1348 : SampleBSDF = SampleBSDF_x24init_0(dir_13, throughput_9, _S1165.random_state, _S1324, lobe_index_0, density_6);
                    lobe_2 = _S1348;
                }
            }
            var _S1349 : bool = lobe_index_0 == u32(0);
            if(_S1349)
            {
                _S1272 = true;
            }
            else
            {
                _S1272 = lobe_index_0 == u32(4);
            }
            if(_S1272)
            {
                _S1273 = true;
            }
            else
            {
                _S1273 = lobe_index_0 == u32(6);
            }
            var _S1350 : bool = lobe_index_0 == u32(5);
            var _S1351 : f32 = select(_S1162.roughness, _S1162.coat_roughness, _S1350);
            var _S1352 : bool = !_S1273;
            if(_S1352)
            {
                var _S1353 : bool = _S1351 == 0.0f;
                if(_S1353)
                {
                    _S1274 = true;
                }
                else
                {
                    var _S1354 : bool = lobe_index_0 == u32(1);
                    if(_S1354)
                    {
                        _S1274 = (_S1164.x) == (_S1164.y);
                    }
                    else
                    {
                        _S1274 = false;
                    }
                }
            }
            else
            {
                _S1274 = false;
            }
            var _S1355 : bool = lobe_index_0 == u32(1);
            if(_S1355)
            {
                straight_0 = (_S1162.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            var _S1356 : bool = isTranslucent_0(_S1162);
            if(_S1356)
            {
                _S1275 = _S1349;
            }
            else
            {
                _S1275 = false;
            }
            if(_S1275)
            {
                _S1276 = (dot(dir_13, surface_5.geometry_n)) < 0.0f;
            }
            else
            {
                _S1276 = false;
            }
            if(_S1168)
            {
                _S1277 = !_S1274;
            }
            else
            {
                _S1277 = false;
            }
            if(_S1277)
            {
                _S1278 = !wrong_side_0;
            }
            else
            {
                _S1278 = false;
            }
            var _S1357 : bool;
            if(_S1278)
            {
                var _S1358 : f32 = lobe_2.pdf;
                var _S1359 : vec3<f32> = ray_3.origin;
                var _S1360 : vec3<f32> = select(_S1139.smooth_n, _S1088, _S1163);
                var _S1361 : vec3<f32> = ray_3.origin;
                var _S1362 : Surface = surface_5;
                var _S1363 : vec3<f32> = (vec3<f32>(0) - _S1139.smooth_n);
                var _S1364 : vec3<f32> = select(_S1139.smooth_n, _S1363, _S1276);
                var _S1365 : NEEVertex = NEEVertex_x24init_0(false, _S1358, _S1359, _S1360, _S1361 + vec3<f32>(_S1362.geometry_offset) * _S1364);
                nee_vertex_1 = _S1365;
            }
            else
            {
                var _S1366 : bool = lobe_index_0 != u32(1);
                if(_S1366)
                {
                    _S1357 = true;
                }
                else
                {
                    _S1357 = (_S1164.x) != (_S1164.y);
                }
                if(_S1357)
                {
                    nee_vertex_1.none = true;
                }
            }
            var _S1367 : bool = (lobe_2.pdf) > 0.0f;
            if(_S1367)
            {
                if(_S1273)
                {
                    _S1357 = true;
                }
                else
                {
                    _S1357 = (lobe_2.pdf * prev_1.cos / (hit_2.distance * hit_2.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1357 = false;
            }
            var _S1368 : bool = (lobe_2.pdf) > 0.0f;
            var _S1369 : bool;
            if(_S1368)
            {
                if(_S1273)
                {
                    _S1369 = true;
                }
                else
                {
                    _S1369 = _S1351 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1369 = false;
            }
            var _S1370 : bool;
            if(_S1200)
            {
                var _S1371 : bool = !_S1357;
                if(_S1371)
                {
                    return _S1089;
                }
                var _S1372 : bool = _S1093 != u32(1);
                if(_S1372)
                {
                    _S1370 = _S1093 != u32(2);
                }
                else
                {
                    _S1370 = false;
                }
                if(_S1370)
                {
                    if(_S1208)
                    {
                        is_inside_5 = _S1101;
                    }
                    else
                    {
                        is_inside_5 = false;
                    }
                    if(is_inside_5)
                    {
                        var _S1373 : f32 = lobe_2.pdf;
                        var _S1374 : f32 = select(0.0f, _S1373, _S1168);
                        var _S1375 : f32 = escapeWeight_0(_S1374, r_5.dir);
                        density_6 = _S1375;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf)) * r_5.radiance * vec3<f32>(density_6) / vec3<f32>(r_5.jac), density_4 * lobe_2.pdf / r_5.jac);
                }
                var _S1376 : vec3<f32> = throughput_6 * vec3<f32>(lobe_2.pdf);
                var _S1377 : f32 = density_4 * lobe_2.pdf;
                throughput_8 = _S1376;
                density_6 = _S1377;
            }
            else
            {
                throughput_8 = throughput_6;
                density_6 = density_4;
            }
            if(replay_1)
            {
                _S1370 = b_5 <= _S1105;
            }
            else
            {
                _S1370 = false;
            }
            var _S1378 : bool;
            if(_S1370)
            {
                _S1378 = _S1138;
            }
            else
            {
                _S1378 = false;
            }
            var _S1379 : bool;
            if(_S1378)
            {
                _S1379 = _S1357;
            }
            else
            {
                _S1379 = false;
            }
            var _S1380 : bool;
            if(_S1379)
            {
                _S1380 = true;
            }
            else
            {
                if(_S1225)
                {
                    _S1380 = !_S1369;
                }
                else
                {
                    _S1380 = false;
                }
            }
            if(_S1380)
            {
                return _S1089;
            }
            if(_S1225)
            {
                var _S1381 : vec3<f32> = throughput_8 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf));
                var _S1382 : f32 = lobe_2.pdf;
                throughput_9 = _S1381;
                survival_probability_0 = _S1382;
            }
            else
            {
                var _S1383 : vec3<f32> = throughput_8 * max(lobe_2.throughput, _S1088);
                throughput_9 = _S1383;
                survival_probability_0 = density_6;
            }
            var _S1384 : bool;
            if(_S1173)
            {
                _S1384 = !_S1186;
            }
            else
            {
                _S1384 = false;
            }
            var _S1385 : bool;
            if(_S1384)
            {
                _S1385 = _S1138;
            }
            else
            {
                _S1385 = false;
            }
            var _S1386 : bool;
            if(_S1385)
            {
                _S1386 = _S1357;
            }
            else
            {
                _S1386 = false;
            }
            var chain_throughput_2 : vec3<f32>;
            if(_S1386)
            {
                chain_1 = here_0;
                var _S1387 : u32 = (insertBits((chain_1.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S1388 : u32 = select(u32(0), u32(1), _S1168);
                var _S1389 : u32 = (insertBits((_S1387), (_S1388), (u32(21)), (u32(1))));
                chain_1.path = _S1389;
                var _S1390 : f32 = chain_1.jac * lobe_2.pdf;
                chain_1.jac = _S1390;
                chain_1.dir = dir_13;
                chain_throughput_2 = throughput_9;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            var _S1391 : Vertex = Vertex_x24init_0(_S1369, lobe_index_0, lobe_2.pdf, abs(dot(surface_5.geometry_n, dir_13)), is_inside_5);
            prev_1 = _S1391;
            var _S1392 : f32 = lobe_2.pdf;
            var _S1393 : bool;
            if(_S1355)
            {
                _S1393 = (_S1164.x) == (_S1164.y);
            }
            else
            {
                _S1393 = false;
            }
            var _S1394 : f32 = select(_S1392, sky_pdf_1, _S1393);
            var _S1395 : bool;
            if(refracted_7)
            {
                _S1395 = !_S1276;
            }
            else
            {
                _S1395 = false;
            }
            var is_inside_6 : bool;
            if(_S1395)
            {
                var _S1396 : bool = !is_inside_5;
                is_inside_6 = _S1396;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_3.unit_direction = dir_13;
            var _S1397 : Surface = surface_5;
            var _S1398 : f32 = select(_S1397.geometry_offset, 0.0f, straight_0);
            var _S1399 : vec3<f32> = (vec3<f32>(0) - _S1139.smooth_n);
            var _S1400 : bool = is_inside_6 != _S1276;
            var _S1401 : vec3<f32> = select(_S1139.smooth_n, _S1399, _S1400);
            var _S1402 : vec3<f32> = ray_3.origin + vec3<f32>(_S1398) * _S1401;
            ray_3.origin = _S1402;
            chain_throughput_1 = chain_throughput_2;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_6;
            throughput_3 = throughput_9;
            density_6 = survival_probability_0;
            sky_pdf_1 = _S1394;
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
        var _S1403 : u32 = (uniforms_uint.max_bounces);
        var _S1404 : bool = b_5 >= _S1403;
        if(_S1404)
        {
            if(_S1168)
            {
                _S1225 = true;
            }
            else
            {
                _S1225 = !scatter_0;
            }
            if(_S1225)
            {
                wrong_side_0 = true;
            }
            else
            {
                var _S1405 : u32 = (uniforms_uint.max_bounces);
                wrong_side_0 = b_5 > _S1405;
            }
            _S1225 = wrong_side_0;
        }
        else
        {
            _S1225 = false;
        }
        if(replay_1)
        {
            wrong_side_0 = _S1225;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1089;
        }
        if(_S1173)
        {
            if(_S1116)
            {
                var _S1406 : vec3<f32> = pathColor(throughput_3 * emission_1, spectral_weight_1, wavelength_9);
                var candidate_6 : Reservoir = chain_1;
                var _S1407 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
                var _S1408 : bool = _S1407 == u32(1);
                if(_S1408)
                {
                    var _S1409 : vec3<f32> = safeDivide(_S1406, chain_throughput_1);
                    candidate_6.radiance = _S1409;
                }
                var _S1410 : Reservoir = withEnd(candidate_6, u32(2), b_5, _S1406);
                offer(&((*sel_2)), _S1410, _S1406 * vec3<f32>(scale_2) / vec3<f32>(density_6));
            }
            if(_S1116)
            {
                refracted_7 = true;
            }
            else
            {
                refracted_7 = scatter_0;
            }
            if(refracted_7)
            {
                var _S1411 : f32 = survivalProbability(abs(throughput_3), density_6);
                survival_probability_0 = _S1411;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            if(_S1225)
            {
                _S1226 = true;
            }
            else
            {
                var _S1412 : bool = survival_probability_0 < 1.0f;
                if(_S1412)
                {
                    var _S1413 : u32 = noiseAddress(r_5.seed, b_5);
                    var _S1414 : Random = draw(_S1413, u32(8));
                    _S1226 = survival_probability_0 < (_S1414.value);
                }
                else
                {
                    _S1226 = false;
                }
            }
            if(_S1226)
            {
                break;
            }
            var _S1415 : f32 = density_6 * survival_probability_0;
            density_3 = _S1415;
        }
        else
        {
            density_3 = density_6;
        }
        var _S1416 : Ray = ray_3;
        var _S1417 : f32 = distance(reconnection_0, ray_3.origin) * 1.0010000467300415f;
        if(replay_1)
        {
            refracted_7 = _S1201;
        }
        else
        {
            refracted_7 = false;
        }
        if(refracted_7)
        {
            _S1226 = _S1092 == u32(1);
        }
        else
        {
            _S1226 = false;
        }
        var _S1418 : f32 = select(4.294967296e+09f, _S1417, _S1226);
        var _S1419 : Hit;
        if(straight_0)
        {
            _S1419 = hit_2;
        }
        else
        {
            _S1419 = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        }
        var _S1420 : Hit = (traverseInstanceBVH((_S1416), (_S1122), (_S1418), (_S1419)));
        hit_2 = _S1420;
        if(replay_1)
        {
            _S1272 = _S1201;
        }
        else
        {
            _S1272 = false;
        }
        if(_S1272)
        {
            _S1273 = _S1092 == u32(1);
        }
        else
        {
            _S1273 = false;
        }
        if(_S1273)
        {
            _S1274 = (hit_2.instance_index) == (_S1106.instance_index);
        }
        else
        {
            _S1274 = false;
        }
        if(_S1274)
        {
            _S1275 = (hit_2.triangle_index) == (_S1106.triangle_index);
        }
        else
        {
            _S1275 = false;
        }
        if(_S1275)
        {
            hit_2.uv = _S1106.uv;
            var _S1421 : f32 = distance(reconnection_0, ray_3.origin);
            hit_2.distance = _S1421;
        }
        if(replay_1)
        {
            _S1276 = _S1201;
        }
        else
        {
            _S1276 = false;
        }
        if(_S1276)
        {
            _S1277 = _S1092 == u32(3);
        }
        else
        {
            _S1277 = false;
        }
        if(_S1277)
        {
            _S1278 = (hit_2.instance_index) != u32(4294967295);
        }
        else
        {
            _S1278 = false;
        }
        if(_S1278)
        {
            return _S1089;
        }
        var _S1422 : bool = (hit_2.instance_index) == u32(4294967295);
        if(_S1422)
        {
            var _S1423 : u32 = (uniforms_uint.max_bounces);
            var _S1424 : bool = b_5 >= _S1423;
            if(_S1424)
            {
                is_inside_5 = !straight_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                return _S1089;
            }
            var _S1425 : Shift = escape_0(r_5, replay_1, _S1105, _S1092, _S1090, _S1093, scale_2, _S1114, chain_1, chain_throughput_1, b_5, ray_3, throughput_3, density_3, prev_1, nee_vertex_1, sky_pdf_1, spectral_weight_1, wavelength_9, &((*sel_2)));
            return _S1425;
        }
        var _S1426 : Hit = hit_2;
        var _S1427 : u32 = (uniforms_uint.max_bounces);
        var _S1428 : bool = b_5 >= _S1427;
        var _S1429 : vec3<f32> = select(_S1088, _S1088, _S1428);
        var _S1430 : vec3<f32> = ray_3.origin + vec3<f32>(_S1426.distance) * ray_3.unit_direction;
        ray_3.origin = _S1430;
        var _S1431 : u32 = b_5 + u32(1);
        b_5 = _S1431;
    }
    return _S1089;
}

fn shift_0( dom_4 : Domain,  r_6 : Reservoir) -> Shift
{
    var _S1432 : vec3<f32> = vec3<f32>(0.0f);
    var _S1433 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1432, 0.0f, vec4<u32>(u32(0)), _S1432, _S1432), 0.0f, _S1432, u32(0), _S1432, false);
    var sel_3 : Selection = _S1433;
    var _S1434 : bool = (r_6.w) <= 0.0f;
    if(_S1434)
    {
        return Shift_x24init_0(_S1432, 0.0f);
    }
    var _S1435 : Shift = walk_0(dom_4, r_6, true, 0.0f, &(sel_3));
    return _S1435;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_2 : u32) -> u32
{
    var _S1436 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_3 : u32 = u32(0);
    var group_0 : u32 = _S1436;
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
        var _S1437 : u32 = (queued_shifts[(u32(3) + bin_3)]);
        var _S1438 : u32 = (_S1437 + u32(63)) / u32(64);
        var _S1439 : bool = group_0 < _S1438;
        if(_S1439)
        {
            var _S1440 : u32 = group_0 * u32(64) + local_invocation_index_2;
            var _S1441 : bool = _S1440 < _S1437;
            if(_S1441)
            {
                var _S1442 : u32 = (queued_shifts[(u32(83) + start_5 + _S1440)]);
                return _S1442;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1438;
        var start_6 : u32 = start_5 + _S1437;
        var bin_4 : u32 = bin_3 + u32(1);
        bin_3 = bin_4;
        group_0 = group_1;
        start_5 = start_6;
    }
    return u32(4294967295);
}

fn passWalk_0( dom_5 : Domain,  r_7 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_4 : ptr<function, Selection>) -> Shift
{
    var _S1443 : Shift = walk_0(dom_5, r_7, replay_2, scale_3, &((*sel_4)));
    return _S1443;
}

fn passShift_0( dom_6 : Domain,  r_8 : Reservoir) -> Shift
{
    var _S1444 : vec3<f32> = vec3<f32>(0.0f);
    var _S1445 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1444, 0.0f, vec4<u32>(u32(0)), _S1444, _S1444), 0.0f, _S1444, u32(0), _S1444, false);
    var sel_5 : Selection = _S1445;
    var _S1446 : bool = (r_8.w) <= 0.0f;
    if(_S1446)
    {
        return Shift_x24init_0(_S1444, 0.0f);
    }
    var _S1447 : Shift = passWalk_0(dom_6, r_8, true, 0.0f, &(sel_5));
    return _S1447;
}

fn temporalShiftAt_0( p_14 : vec2<i32>,  q_3 : vec2<i32>,  t_13 : u32) -> Shift
{
    var _S1448 : vec3<f32> = vec3<f32>(0.0f);
    var _S1449 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1448, _S1448, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1448, 0.0f, vec4<u32>(u32(0)), _S1448, _S1448));
    var job_4 : ShiftJob = _S1449;
    var _S1450 : bool = temporalJob_0(p_14, q_3, t_13, &(job_4), true);
    var _S1451 : bool = !_S1450;
    if(_S1451)
    {
        return Shift_x24init_0(_S1448, 0.0f);
    }
    var _S1452 : Shift = passShift_0(job_4.dom, job_4.r);
    return _S1452;
}

fn seedDomain_0( p_15 : vec2<i32>,  seed_5 : u32,  dom_7 : ptr<function, Domain>) -> bool
{
    return true;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_1 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var _S1453 : vec2<u32> = global_invocation_id_1.xy;
    var _S1454 : vec2<i32> = vec2<i32>(_S1453 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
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
        var _S1455 : u32 = previousSeed_0(_S1454 + vec2<i32>(i32(i_4 % u32(24)), i32(i_4 / u32(24))));
        duplication_seeds_0[i_4] = _S1455;
        var i_5 : u32 = i_4 + u32(64);
        i_4 = i_5;
    }
    workgroupBarrier();
    var _S1456 : u32 = local_invocation_id_0.y;
    var _S1457 : u32 = local_invocation_id_0.x;
    var _S1458 : u32 = duplication_seeds_0[(_S1456 + u32(8)) * u32(24) + _S1457 + u32(8)];
    var _S1459 : bool = _S1458 == u32(0);
    if(_S1459)
    {
        textureStore(duplication_out, (vec2<i32>(_S1453)), 0, (vec4<u32>(u32(0))));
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
            var _S1460 : bool = (duplication_seeds_0[(_S1456 + y_0) * u32(24) + _S1457 + x_1]) == _S1458;
            var _S1461 : u32 = select(u32(0), u32(1), _S1460);
            var count_2 : u32 = count_1 + _S1461;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_1 : u32 = y_0 + u32(1);
        y_0 = y_1;
    }
    var _S1462 : f32 = f32(count_1 - u32(1)) / 288.0f;
    textureStore(duplication_out, (vec2<i32>(_S1453)), 0, (vec4<u32>((bitcast<u32>((_S1462))), u32(0), u32(0), u32(0))));
    return;
}

fn restir_prepass_0( global_invocation_id_2 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1463 : vec2<i32> = vec2<i32>(global_invocation_id_2.xy);
    var _S1464 : array<u32, i32(3)>;
    spatialBins_0(_S1463, &(_S1464));
    var _S1465 : array<u32, i32(3)> = _S1464;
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
        var _S1466 : bool = (_S1465[t_14]) == u32(40);
        if(_S1466)
        {
            textureStore(shift_data_out, (_S1463), (t_14), (vec4<u32>(u32(0))));
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    queueShifts_0(_S1463, _S1465, global_invocation_id_2, local_invocation_index_4);
    return;
}

fn restir_count_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1467 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_3.xy), &(_S1467));
    countShifts_0(_S1467, local_invocation_index_5);
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1468 : vec2<i32> = vec2<i32>(global_invocation_id_4.xy);
    var _S1469 : array<u32, i32(3)>;
    temporalBins_0(_S1468, &(_S1469));
    var _S1470 : array<u32, i32(3)> = _S1469;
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
        var _S1471 : bool = (_S1470[t_16]) == u32(40);
        if(_S1471)
        {
            textureStore(temporal_shifts_out, (_S1468), (t_16), (vec4<u32>(u32(0))));
        }
        var t_17 : u32 = t_16 + u32(1);
        t_16 = t_17;
    }
    queueShifts_0(_S1468, _S1470, global_invocation_id_4, local_invocation_index_6);
    return;
}

fn restir_temporal_count_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1472 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1473 : array<u32, i32(3)>;
    temporalBins_0(_S1472, &(_S1473));
    countShifts_0(_S1473, local_invocation_index_7);
    return;
}

fn offerShifted( sel_6 : ptr<function, Selection>,  r_9 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_9;
    var _S1474 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1474;
    var _S1475 : f32 = r_9.jac * shifted_0.jac;
    candidate_7.jac = _S1475;
    offer(&((*sel_6)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_9.w));
    return;
}

fn finalize( sel_7 : Selection,  c_2 : f32) -> Reservoir
{
    var r_10 : Reservoir = sel_7.r;
    var _S1476 : f32 = resamplingTarget(r_10.f);
    var _S1477 : f32 = sel_7.w_sum / _S1476;
    var _S1478 : bool = _S1476 > 0.0f;
    var _S1479 : f32 = select(0.0f, _S1477, _S1478);
    r_10.w = _S1479;
    r_10.c = c_2;
    return r_10;
}

fn restir_spatial_0( global_invocation_id_6 : vec3<u32>)
{
    var _S1480 : vec2<u32> = global_invocation_id_6.xy;
    var _S1481 : vec2<i32> = vec2<i32>(_S1480);
    var _S1482 : vec3<f32> = vec3<f32>(0.0f);
    var _S1483 : Domain = Domain_x24init_0(_S1482, _S1482, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_8 : Domain = _S1483;
    var _S1484 : bool = (currentDomain((_S1481), &(dom_8)));
    var _S1485 : bool = !_S1484;
    if(_S1485)
    {
        var _S1486 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1482, 0.0f, vec4<u32>(u32(0)), _S1482, _S1482);
        storeReservoir(reservoir_prev_out, (_S1481), (_S1486), (dom_8.hit));
        var _S1487 : vec2<f32> = vec2<f32>(_S1480);
        var _S1488 : vec2<u32> = (uniforms_uint.render_size);
        var _S1489 : vec2<f32> = _S1487 / vec2<f32>(_S1488.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1490 : vec3<f32> = vec3<f32>(_S1489, 1.0f);
        var _S1491 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1492 : vec3<f32> = (normalize(((((_S1491) * (_S1490))))));
        var _S1493 : vec3<f32> = environment_0(_S1492);
        textureStore(compute_out, (_S1481), (u32(0)), (vec4<f32>(_S1493, 1.0f)));
        var _S1494 : u32 = (uniforms_uint.is_temporal);
        var _S1495 : bool = _S1494 == u32(1);
        if(_S1495)
        {
            textureStore(compute_out, (_S1481), (u32(1)), (vec4<f32>(0.0f)));
        }
        return;
    }
    var _S1496 : Reservoir = (loadReservoir(reservoir_temp, (_S1481)));
    var partners_0 : array<vec2<i32>, i32(3)>;
    var t_18 : u32 = u32(0);
    var domains_0 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1496.c;
    loop
    {
        var _S1497 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1497)
        {
        }
        else
        {
            break;
        }
        var _S1498 : vec2<i32> = partner_0(_S1481, t_18);
        partners_0[t_18] = _S1498;
        var neighbor_0 : Domain = _S1483;
        var _S1499 : bool = (currentDomain((_S1498), &(neighbor_0)));
        if(_S1499)
        {
            var domains_1 : u32 = (domains_0 | (((u32(1) << (t_18)))));
            var count_4 : f32 = count_3 + 1.0f;
            var _S1500 : vec4<u32> = (textureLoad(reservoir_temp, (_S1498), (u32(0)), 0));
            var c_sum_1 : f32 = c_sum_0 + (bitcast<f32>((_S1500.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_19 : u32 = t_18 + u32(1);
        t_18 = t_19;
    }
    var _S1501 : f32 = _S1496.c / max(count_3, 1.0f);
    var _S1502 : f32 = resamplingTarget(_S1496.f);
    var _S1503 : bool = count_3 == 0.0f;
    var _S1504 : f32 = select(0.0f, 1.0f, _S1503);
    var _S1505 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1482, 0.0f, vec4<u32>(u32(0)), _S1482, _S1482), 0.0f, _S1482, u32(0), _S1482, false);
    var sel_8 : Selection = _S1505;
    var _S1506 : u32 = (uniforms_uint.frame);
    var _S1507 : u32 = hash(_S1506);
    var _S1508 : u32 = global_invocation_id_6.x;
    var _S1509 : vec2<u32> = (uniforms_uint.render_size);
    var _S1510 : u32 = stream(_S1507, _S1508 + _S1509.x * global_invocation_id_6.y);
    var _S1511 : u32 = stream(_S1510, u32(195));
    sel_8.random_state = _S1511;
    t_18 = u32(0);
    var canonical_mis_0 : f32 = _S1504;
    loop
    {
        var _S1512 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1512)
        {
        }
        else
        {
            break;
        }
        var _S1513 : vec2<i32> = partners_0[t_18];
        var _S1514 : bool = ((((domains_0 >> (t_18))) & (u32(1)))) != u32(0);
        if(_S1514)
        {
            var _S1515 : Reservoir = (loadReservoir(reservoir_temp, (_S1513)));
            var _S1516 : vec4<u32> = (textureLoad(shift_data, (_S1513), (t_18), 0));
            var _S1517 : vec4<f32> = (bitcast<vec4<f32>>((_S1516)));
            var _S1518 : vec4<u32> = (textureLoad(shift_data, (_S1481), (t_18), 0));
            var _S1519 : vec4<f32> = (bitcast<vec4<f32>>((_S1518)));
            var _S1520 : f32 = (_S1515.c + _S1501) / c_sum_0;
            var _S1521 : bool = _S1502 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1521)
            {
                var _S1522 : f32 = _S1520 * _S1501 * _S1502;
                var _S1523 : f32 = _S1501 * _S1502;
                var _S1524 : f32 = resamplingTarget(_S1519.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1522 / (_S1523 + _S1515.c * _S1524);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1525 : f32 = resamplingTarget(_S1515.f);
            var _S1526 : vec3<f32> = _S1517.xyz;
            var _S1527 : Shift = Shift_x24init_0(_S1526, _S1517.w);
            var _S1528 : f32 = _S1520 * _S1515.c * _S1525;
            var _S1529 : f32 = _S1515.c * _S1525;
            var _S1530 : f32 = resamplingTarget(_S1526);
            offerShifted(&(sel_8), _S1515, _S1527, _S1528 / (_S1529 + _S1501 * _S1530));
            canonical_mis_0 = canonical_mis_1;
        }
        var t_20 : u32 = t_18 + u32(1);
        t_18 = t_20;
    }
    offerShifted(&(sel_8), _S1496, Shift_x24init_0(_S1496.f, 1.0f), canonical_mis_0);
    var _S1531 : Reservoir = finalize(sel_8, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1481), (_S1531), (dom_8.hit));
    textureStore(reservoir_prev_out, (_S1481), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_8.hit.uv))), u32(0), u32(0))));
    var _S1532 : Surface = (surfaceAt((dom_8.hit), (dom_8.x1), (sel_8.random_state)));
    var _S1533 : vec3<f32> = (normalize((dom_8.x0 - dom_8.x1)));
    var _S1534 : f32 = (sign((dot(_S1533, _S1532.smooth_n))));
    var _S1535 : vec3<f32> = _S1532.material.emissive * vec3<f32>(max(_S1534, 0.0f));
    var _S1536 : vec3<f32> = select(_S1535, _S1482, _S1532.skip);
    var _S1537 : vec3<f32> = clamp(sel_8.color + _S1536, vec3<f32>(-65519.0f), vec3<f32>(65519.0f));
    textureStore(compute_out, (_S1481), (u32(0)), (vec4<f32>(_S1537, 1.0f)));
    var _S1538 : u32 = (uniforms_uint.is_temporal);
    var _S1539 : bool = _S1538 == u32(1);
    if(_S1539)
    {
        textureStore(compute_out, (_S1481), (u32(1)), (vec4<f32>(dom_8.x1, f32(dom_8.hit.instance_index))));
    }
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1540 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_8);
    var _S1541 : bool = _S1540 != u32(4294967295);
    if(_S1541)
    {
        var _S1542 : vec2<i32> = vec2<i32>((vec2<u32>(_S1540, (_S1540 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1543 : vec3<f32> = vec3<f32>(0.0f);
        var _S1544 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1543, _S1543, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1543, 0.0f, vec4<u32>(u32(0)), _S1543, _S1543));
        var shift_job_0 : ShiftJob = _S1544;
        var _S1545 : u32 = (_S1540 >> (u32(28)));
        var _S1546 : bool = spatialJob_0(_S1542, _S1545, &(shift_job_0));
        var _S1547 : Shift = shift_0(shift_job_0.dom, shift_job_0.r);
        textureStore(shift_data_out, (_S1542), (_S1545), (vec4<u32>((bitcast<vec3<u32>>((_S1547.f))), (bitcast<u32>((_S1547.jac))))));
    }
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1548 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_9);
    var _S1549 : bool = _S1548 != u32(4294967295);
    if(_S1549)
    {
        var _S1550 : vec2<i32> = vec2<i32>((vec2<u32>(_S1548, (_S1548 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1551 : vec2<i32> = storedNeighbor_0(_S1550);
        var _S1552 : u32 = (_S1548 >> (u32(28)));
        var _S1553 : Shift = temporalShiftAt_0(_S1550, _S1551, _S1552);
        textureStore(temporal_shifts_out, (_S1550), (_S1552), (vec4<u32>((bitcast<vec3<u32>>((_S1553.f))), (bitcast<u32>((_S1553.jac))))));
    }
    return;
}

fn restir_temporal_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1554 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1555 : vec3<f32> = vec3<f32>(0.0f);
    var _S1556 : Domain = Domain_x24init_0(_S1555, _S1555, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_9 : Domain = _S1556;
    var _S1557 : bool = (currentDomain((_S1554), &(dom_9)));
    var _S1558 : bool = !_S1557;
    if(_S1558)
    {
        var _S1559 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1555, 0.0f, vec4<u32>(u32(0)), _S1555, _S1555);
        storeReservoir(reservoir_temp_out, (_S1554), (_S1559), (dom_9.hit));
        return;
    }
    var _S1560 : Reservoir = (loadReservoir(reservoir_initial, (_S1554)));
    var _S1561 : bool = ((true));
    var _S1562 : bool = ((false));
    var _S1563 : bool;
    if(_S1562)
    {
        _S1563 = true;
    }
    else
    {
        _S1563 = !_S1561;
    }
    var _S1564 : vec2<i32>;
    if(_S1563)
    {
        var _S1565 : vec2<i32> = sampleNeighbor_0(_S1554, _S1560.seed);
        _S1564 = _S1565;
    }
    else
    {
        var _S1566 : vec2<i32> = storedNeighbor_0(_S1554);
        _S1564 = _S1566;
    }
    var _S1567 : bool = (_S1564.x) >= i32(0);
    var r_11 : Reservoir;
    if(_S1567)
    {
        var _S1568 : Reservoir = (loadReservoir(reservoir_prev, (_S1564)));
        var _S1569 : f32 = min(_S1568.c, 20.0f);
        var _S1570 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1571 : bool = _S1570 == u32(1);
        var c_t_0 : f32;
        if(_S1571)
        {
            var _S1572 : vec4<u32> = (textureLoad(duplication, (_S1564), 0, 0));
            var _S1573 : f32 = (bitcast<f32>((_S1572.x)));
            var _S1574 : f32 = (mix((20.0f), (1.0f), (pow(_S1573, 0.10000000149011612f))));
            var _S1575 : f32 = min(_S1568.c, _S1574);
            c_t_0 = _S1575;
        }
        else
        {
            c_t_0 = _S1569;
        }
        var _S1576 : bool = ((false));
        var _S1577 : vec4<f32> = vec4<f32>(_S1568.f, 1.0f);
        var _S1578 : bool = !_S1576;
        if(_S1578)
        {
            _S1563 = _S1561;
        }
        else
        {
            _S1563 = false;
        }
        var to_current_0 : vec4<f32>;
        if(_S1563)
        {
            var _S1579 : vec4<u32> = (textureLoad(temporal_shifts, (_S1554), (u32(0)), 0));
            var _S1580 : vec4<f32> = (bitcast<vec4<f32>>((_S1579)));
            to_current_0 = _S1580;
        }
        else
        {
            if(_S1578)
            {
                _S1563 = !_S1561;
            }
            else
            {
                _S1563 = false;
            }
            if(_S1563)
            {
                var _S1581 : Shift = temporalShiftAt_0(_S1554, _S1564, u32(0));
                var _S1582 : vec4<f32> = vec4<f32>(_S1581.f, _S1581.jac);
                to_current_0 = _S1582;
            }
            else
            {
                to_current_0 = _S1577;
            }
        }
        var own_1 : Domain = _S1556;
        if(_S1576)
        {
            _S1563 = true;
        }
        else
        {
            var _S1583 : bool = ((false));
            var _S1584 : bool = !_S1583;
            if(_S1584)
            {
                _S1563 = (_S1560.w) > 0.0f;
            }
            else
            {
                _S1563 = false;
            }
            if(_S1563)
            {
                var _S1585 : bool = (storedDomain(reservoir_initial, (_S1554), &(own_1)));
                _S1563 = _S1585;
            }
            else
            {
                _S1563 = false;
            }
            if(_S1563)
            {
                var _S1586 : Domain = (previousDomain((_S1564)));
                var _S1587 : bool = sameDomain_0(_S1586, own_1);
                _S1563 = _S1587;
            }
            else
            {
                _S1563 = false;
            }
        }
        var _S1588 : vec4<f32> = vec4<f32>(_S1560.f, 1.0f);
        var _S1589 : bool = !_S1563;
        if(_S1589)
        {
            _S1563 = _S1561;
        }
        else
        {
            _S1563 = false;
        }
        var to_previous_0 : vec4<f32>;
        if(_S1563)
        {
            var _S1590 : vec4<u32> = (textureLoad(temporal_shifts, (_S1554), (u32(1)), 0));
            var _S1591 : vec4<f32> = (bitcast<vec4<f32>>((_S1590)));
            to_previous_0 = _S1591;
        }
        else
        {
            if(_S1589)
            {
                _S1563 = !_S1561;
            }
            else
            {
                _S1563 = false;
            }
            if(_S1563)
            {
                var _S1592 : Shift = temporalShiftAt_0(_S1554, _S1564, u32(1));
                var _S1593 : vec4<f32> = vec4<f32>(_S1592.f, _S1592.jac);
                to_previous_0 = _S1593;
            }
            else
            {
                to_previous_0 = _S1588;
            }
        }
        var _S1594 : f32 = resamplingTarget(_S1560.f);
        var _S1595 : f32 = resamplingTarget(_S1568.f);
        var _S1596 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1555, 0.0f, vec4<u32>(u32(0)), _S1555, _S1555), 0.0f, _S1555, u32(0), _S1555, false);
        var sel_9 : Selection = _S1596;
        var _S1597 : u32 = (uniforms_uint.frame);
        var _S1598 : u32 = hash(_S1597);
        var _S1599 : u32 = global_invocation_id_7.x;
        var _S1600 : vec2<u32> = (uniforms_uint.render_size);
        var _S1601 : u32 = stream(_S1598, _S1599 + _S1600.x * global_invocation_id_7.y);
        var _S1602 : u32 = stream(_S1601, u32(194));
        sel_9.random_state = _S1602;
        var _S1603 : f32 = _S1560.c * _S1594;
        var _S1604 : f32 = resamplingTarget(to_previous_0.xyz);
        var _S1605 : f32 = _S1603 / (_S1603 + c_t_0 * _S1604);
        var _S1606 : f32 = c_t_0 * _S1595;
        var _S1607 : vec3<f32> = to_current_0.xyz;
        var _S1608 : f32 = resamplingTarget(_S1607);
        var _S1609 : f32 = _S1606 / (_S1606 + _S1560.c * _S1608);
        var _S1610 : vec2<f32> = vec2<f32>(_S1605, _S1609);
        offerShifted(&(sel_9), _S1560, Shift_x24init_0(_S1560.f, 1.0f), _S1605);
        offerShifted(&(sel_9), _S1568, Shift_x24init_0(_S1607, to_current_0.w), _S1609);
        var _S1611 : Reservoir = finalize(sel_9, _S1560.c + c_t_0);
        r_11 = _S1611;
    }
    else
    {
        r_11 = _S1560;
    }
    storeReservoir(reservoir_temp_out, (_S1554), (r_11), (dom_9.hit));
    return;
}

fn noiseOrigin( p_16 : vec2<u32>,  k_1 : u32) -> u32
{
    var _S1612 : u32 = ((((p_16.x) >> (u32(11)))) | ((((((p_16.y) >> (u32(11)))) << (u32(4))))));
    var _S1613 : u32 = u32(8192) + ((k_1 >> (u32(10)))) + ((_S1612 << (u32(20))));
    var _S1614 : u32 = (fkBlueNoiseSize());
    var _S1615 : vec2<u32> = noiseOffset(_S1613, _S1614);
    var _S1616 : vec2<u32> = ((p_16 + _S1615) & (vec2<u32>(u32(2047))));
    return ((((_S1616.x) | ((((_S1616.y) << (u32(11))))))) | (((((k_1 & (u32(1023)))) << (u32(22))))));
}

fn wavelengthStratum( pixel_0 : u32,  n_10 : u32) -> u32
{
    var _S1617 : u32 = stream(pixel_0, u32(512));
    return ((_S1617 + n_10 * u32(2654435769)) >> (u32(25)));
}

fn restir_initial_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1618 : vec2<u32> = global_invocation_id_8.xy;
    var _S1619 : vec2<i32> = vec2<i32>(_S1618);
    var _S1620 : vec3<f32> = vec3<f32>(0.0f);
    var _S1621 : Domain = Domain_x24init_0(_S1620, _S1620, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_10 : Domain = _S1621;
    var _S1622 : bool = (currentDomain((_S1619), &(dom_10)));
    var _S1623 : bool = !_S1622;
    if(_S1623)
    {
        var _S1624 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1620, 0.0f, vec4<u32>(u32(0)), _S1620, _S1620);
        storeReservoir(reservoir_initial_out, (_S1619), (_S1624), (dom_10.hit));
        return;
    }
    var _S1625 : u32 = global_invocation_id_8.x;
    var _S1626 : vec2<u32> = (uniforms_uint.render_size);
    var _S1627 : u32 = _S1625 + _S1626.x * global_invocation_id_8.y;
    var _S1628 : u32 = (uniforms_uint.frame);
    var _S1629 : u32 = hash(_S1628);
    var _S1630 : u32 = stream(_S1629, _S1627);
    var _S1631 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1620, 0.0f, vec4<u32>(u32(0)), _S1620, _S1620);
    var _S1632 : Selection = Selection_x24init_0(_S1631, 0.0f, _S1620, u32(0), _S1620, false);
    var initial_0 : Selection = _S1632;
    var _S1633 : u32 = stream(_S1630, u32(193));
    initial_0.random_state = _S1633;
    var _S1634 : bool = ((true));
    var _S1635 : bool = !_S1634;
    initial_0.sums = _S1635;
    var _S1636 : u32 = stream(_S1630, u32(0));
    initial_0.r.seed = _S1636;
    var _S1637 : Hit = dom_10.hit;
    var _S1638 : u32 = (uniforms_uint.samples);
    var _S1639 : f32 = 1.0f / f32(_S1638);
    var hit_3 : Hit = _S1637;
    var i_6 : u32 = u32(0);
    var seen_0 : vec3<f32> = _S1620;
    loop
    {
        var _S1640 : u32 = (uniforms_uint.samples);
        if(i_6 < _S1640)
        {
        }
        else
        {
            break;
        }
        var r_12 : Reservoir = _S1631;
        var _S1641 : u32 = (uniforms_uint.frame);
        var _S1642 : u32 = (uniforms_uint.samples);
        var _S1643 : u32 = _S1641 * _S1642 + i_6;
        var _S1644 : u32 = noiseOrigin(_S1618, _S1643);
        r_12.seed = _S1644;
        var _S1645 : u32 = (insertBits((u32(0)), (u32(1)), (u32(24)), (u32(1))));
        var _S1646 : u32 = wavelengthStratum(_S1627, _S1643);
        var _S1647 : u32 = (insertBits((_S1645), (_S1646), (u32(25)), (u32(7))));
        r_12.path = _S1647;
        var path_1 : Domain = dom_10;
        var _S1648 : bool = seedDomain_0(_S1619, r_12.seed, &(path_1));
        var _S1649 : bool = !_S1648;
        if(_S1649)
        {
            var _S1650 : vec3<f32> = (vec3<f32>(0.0f));
            var seen_1 : vec3<f32> = seen_0 + _S1650;
            seen_0 = seen_1;
            var i_7 : u32 = i_6 + u32(1);
            i_6 = i_7;
            continue;
        }
        var _S1651 : Shift = passWalk_0(path_1, r_12, false, _S1639, &(initial_0));
        var _S1652 : bool = (initial_0.r.seed) == (r_12.seed);
        var hit_4 : Hit;
        if(_S1652)
        {
            var _S1653 : Hit = path_1.hit;
            hit_4 = _S1653;
        }
        else
        {
            hit_4 = hit_3;
        }
        hit_3 = hit_4;
        var i_7 : u32 = i_6 + u32(1);
        i_6 = i_7;
    }
    var _S1654 : u32 = (uniforms_uint.samples);
    var seen_2 : vec3<f32> = seen_0 + initial_0.glow / vec3<f32>(f32(_S1654));
    var _S1655 : vec3<f32> = seen_2 + initial_0.color;
    var _S1656 : bool = initial_0.sums;
    var _S1657 : vec3<f32> = select(seen_2, _S1655, _S1656);
    _ = (vec4<f32>(_S1657, 1.0f));
    var _S1658 : Reservoir = finalize(initial_0, 1.0f);
    storeReservoir(reservoir_initial_out, (_S1619), (_S1658), (hit_3));
    return;
}

fn normal_distribution( state_4 : u32) -> Random
{
    var _S1659 : Random = pcg(state_4);
    var _S1660 : Random = pcg(_S1659.state);
    var _S1661 : f32 = 6.28318548202514648f * _S1659.value;
    var _S1662 : f32 = sqrt(-2.0f * clamp(log(_S1660.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1660.state, _S1662 * cos(_S1661));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_5 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1663 : RandomSphere;
    _S1663.state = state_5;
    _S1663.value = value_1;
    return _S1663;
}

fn random_sphere( state_6 : u32) -> RandomSphere
{
    var _S1664 : Random = normal_distribution(state_6);
    var _S1665 : Random = normal_distribution(_S1664.state);
    var _S1666 : Random = normal_distribution(_S1665.state);
    var _S1667 : vec3<f32> = (normalize((vec3<f32>(_S1664.value, _S1665.value, _S1666.value))));
    return RandomSphere_x24init_0(_S1666.state, _S1667);
}

fn worldToTangent( v_11 : vec3<f32>,  n_11 : vec3<f32>) -> vec3<f32>
{
    const a_6 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S1668 : bool = (abs(dot(n_11, a_6))) > 0.9999847412109375f;
    var a_7 : vec3<f32>;
    if(_S1668)
    {
        const _S1669 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_7 = _S1669;
    }
    else
    {
        a_7 = a_6;
    }
    var _S1670 : vec3<f32> = (normalize((cross(n_11, a_7))));
    var _S1671 : vec3<f32> = cross(n_11, _S1670);
    return vec3<f32>(dot(v_11, _S1670), dot(v_11, n_11), dot(v_11, _S1671));
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_12 : vec3<f32>) -> mat3x3<f32>
{
    var t_21 : vec3<f32>;
    var _S1672 : vec3<f32> = p1_0 - p0_0;
    var _S1673 : vec3<f32> = p2_0 - p0_0;
    var _S1674 : vec2<f32> = uv1_0 - uv0_0;
    var _S1675 : vec2<f32> = uv2_0 - uv0_0;
    var _S1676 : f32 = _S1674.x;
    var _S1677 : f32 = _S1675.y;
    var _S1678 : f32 = _S1674.y;
    var _S1679 : f32 = _S1675.x;
    var _S1680 : f32 = _S1676 * _S1677 - _S1678 * _S1679;
    var _S1681 : f32 = 1.0f / _S1680;
    var _S1682 : vec3<f32> = vec3<f32>(_S1681);
    var t_22 : vec3<f32> = (_S1672 * vec3<f32>(_S1677) - _S1673 * vec3<f32>(_S1678)) * _S1682;
    var _S1683 : vec3<f32> = (_S1673 * vec3<f32>(_S1676) - _S1672 * vec3<f32>(_S1679)) * _S1682;
    loop
    {
        var _S1684 : vec3<f32> = t_22 - n_12 * vec3<f32>(dot(n_12, t_22));
        var _S1685 : bool = (dot(_S1684, _S1684)) > 0.0f;
        if(_S1685)
        {
            var _S1686 : vec3<f32> = (normalize((_S1684)));
            t_21 = _S1686;
            break;
        }
        var _S1687 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_12);
        var _S1688 : vec3<f32> = (normalize((_S1687)));
        t_21 = _S1688;
        break;
    }
    var _S1689 : bool = (dot(cross(n_12, t_21), _S1683)) > 0.0f;
    if(_S1689)
    {
        var _S1690 : vec3<f32> = ((-(t_21)));
        t_21 = _S1690;
    }
    var _S1691 : vec3<f32> = cross(n_12, t_21);
    return mat3x3<f32>(t_21, _S1691, n_12);
}

fn tangentToWorldNormalMap( v_12 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_12)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_4 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1692 : vec3<f32> = t1_0 - t0_0;
    var _S1693 : vec3<f32> = t2_2 - t0_0;
    var _S1694 : vec3<f32> = t2_2 - t1_0;
    var _S1695 : f32 = min(length(_S1692), min(length(_S1693), length(_S1694)));
    var _S1696 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1697 : vec3<f32> = (normalize((n0_0)));
    var _S1698 : f32 = dot(geometry_n_4, _S1697);
    var _S1699 : vec3<f32> = (normalize((n1_0)));
    var _S1700 : f32 = dot(geometry_n_4, _S1699);
    var _S1701 : vec3<f32> = (normalize((n2_0)));
    var _S1702 : vec3<f32> = acos(min(abs(vec3<f32>(_S1698, _S1700, dot(geometry_n_4, _S1701))), vec3<f32>(1.0f)));
    var _S1703 : vec3<f32> = clamp(tan(_S1702), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1696 * _S1703, uvw_0), 0.0f, _S1695 * 0.125f);
}

fn passesLight( transmission_2 : f32,  translucent_1 : vec3<f32>) -> bool
{
    var _S1704 : bool = transmission_2 > 0.0f;
    var _S1705 : bool;
    if(_S1704)
    {
        _S1705 = true;
    }
    else
    {
        var _S1706 : f32 = rgb_to_greyscale(translucent_1);
        _S1705 = _S1706 > 0.0f;
    }
    return _S1705;
}

fn normalWeights( in_dir_12 : vec3<f32>,  n_13 : vec3<f32>,  material_27 : Material,  eta_i_10 : f32,  eta_o_9 : f32) -> Weights
{
    var _S1707 : vec3<f32> = ((-(in_dir_12)));
    var _S1708 : f32 = (sign((dot(n_13, _S1707))));
    var _S1709 : vec3<f32> = n_13 * vec3<f32>(_S1708);
    var _S1710 : CoatFrame = coatFrame(material_27, _S1709);
    var _S1711 : vec3<f32> = vec3<f32>(0.0f);
    var _S1712 : bool = (material_27.coat) > 0.0f;
    var _S1713 : vec3<f32> = select(_S1711, _S1710.normal, _S1712);
    var _S1714 : AnisotropicFrame = anisotropicFrame(material_27, _S1709);
    var _S1715 : SheenProfile = sheenProfile(_S1707, _S1709, material_27);
    var _S1716 : vec3<f32> = coatSeries(_S1710, material_27);
    var _S1717 : Weights = lobeWeights(in_dir_12, _S1707, _S1709, _S1709, _S1713, _S1709, _S1713, _S1714, _S1715, _S1710, _S1716, material_27, eta_i_10, eta_o_9);
    return _S1717;
}

fn stratifiedWavelengthU( pixel_1 : u32,  n_14 : u32,  u_3 : f32) -> f32
{
    var _S1718 : u32 = wavelengthStratum(pixel_1, n_14);
    return (f32(_S1718) + u_3) / 128.0f;
}

fn straightThrough( material_28 : Material) -> vec3<f32>
{
    return vec3<f32>((material_28.transmission * (1.0f - material_28.metallic))) * sqrt(material_28.albedo);
}

fn occluderTransmittance( toward_1 : vec3<f32>,  n_15 : vec3<f32>,  material_29 : Material,  coverage_0 : f32) -> vec3<f32>
{
    var through_2 : vec3<f32>;
    if((material_29.ior) == 1.0f)
    {
        var _S1719 : vec3<f32> = straightThrough(material_29);
        through_2 = _S1719;
    }
    else
    {
        through_2 = vec3<f32>(0.0f);
    }
    var _S1720 : CoatFrame = coatFrame(material_29, n_15);
    var _S1721 : bool = (_S1720.ior) > 0.0f;
    if(_S1721)
    {
        var _S1722 : f32 = fresnel(abs(dot(_S1720.normal, toward_1)), 1.0f, _S1720.ior);
        var _S1723 : vec3<f32> = (mix((vec3<f32>(1.0f)), (vec3<f32>((1.0f - _S1722)) * material_29.coat_tint), (material_29.coat)));
        var through_3 : vec3<f32> = through_2 * _S1723;
        through_2 = through_3;
    }
    return through_2 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn rayLight( light_2 : Light,  a_8 : vec4<f32>,  b_6 : vec4<f32>,  ray_4 : Ray,  max_len_1 : f32) -> f32
{
    var _S1724 : vec3<f32> = a_8.xyz;
    var _S1725 : f32 = dot(_S1724, _S1724);
    var _S1726 : bool = !(_S1725 > 0.0f);
    if(_S1726)
    {
        var _S1727 : f32 = raySphere_0(light_2.position, light_2.variance, ray_4, max_len_1);
        return _S1727;
    }
    var _S1728 : vec3<f32> = b_6.xyz;
    var _S1729 : vec3<f32> = cross(_S1724, _S1728);
    var _S1730 : f32 = dot(ray_4.unit_direction, _S1729);
    var _S1731 : bool = !(_S1730 > 0.0f);
    if(_S1731)
    {
        return 4.294967296e+09f;
    }
    var _S1732 : f32 = dot(light_2.position - ray_4.origin, _S1729) / _S1730;
    var _S1733 : bool = _S1732 > 0.0000152587890625f;
    var _S1734 : bool;
    if(_S1733)
    {
        _S1734 = _S1732 < max_len_1;
    }
    else
    {
        _S1734 = false;
    }
    var _S1735 : bool = !_S1734;
    if(_S1735)
    {
        return 4.294967296e+09f;
    }
    var _S1736 : vec3<f32> = ray_4.origin + vec3<f32>(_S1732) * ray_4.unit_direction - light_2.position;
    var _S1737 : f32 = dot(_S1736, _S1724) / _S1725;
    var _S1738 : f32 = dot(_S1736, _S1728) / dot(_S1728, _S1728);
    var _S1739 : vec2<f32> = vec2<f32>(_S1737, _S1738);
    var _S1740 : f32 = max(_S1737 * _S1737, _S1738 * _S1738);
    var _S1741 : f32 = dot(_S1739, _S1739);
    var _S1742 : bool = (a_8.w) > 0.0f;
    var _S1743 : f32 = select(_S1740, _S1741, _S1742);
    var _S1744 : bool = _S1743 <= 1.0f;
    var _S1745 : f32 = select(4.294967296e+09f, _S1732, _S1744);
    return _S1745;
}

fn walk_hook( dom_11 : Domain,  r_13 : Reservoir,  replay_3 : bool,  scale_4 : f32,  sel_10 : ptr<function, Selection>) -> Shift
{
    var _S1746 : Shift = walk_0(dom_11, r_13, replay_3, scale_4, &((*sel_10)));
    return _S1746;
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

fn restir_spatial_hook( global_invocation_id_11 : vec3<u32>)
{
    restir_spatial_0(global_invocation_id_11);
    return;
}

fn restir_temporal_count_hook( global_invocation_id_12 : vec3<u32>,  local_invocation_index_12 : u32)
{
    restir_temporal_count_0(global_invocation_id_12, local_invocation_index_12);
    return;
}

fn restir_temporal_prepass_hook( global_invocation_id_13 : vec3<u32>,  local_invocation_index_13 : u32)
{
    restir_temporal_prepass_0(global_invocation_id_13, local_invocation_index_13);
    return;
}

fn restir_count_hook( global_invocation_id_14 : vec3<u32>,  local_invocation_index_14 : u32)
{
    restir_count_0(global_invocation_id_14, local_invocation_index_14);
    return;
}

fn restir_prepass_hook( global_invocation_id_15 : vec3<u32>,  local_invocation_index_15 : u32)
{
    restir_prepass_0(global_invocation_id_15, local_invocation_index_15);
    return;
}

fn restir_duplicates_hook( global_invocation_id_16 : vec3<u32>,  local_invocation_id_1 : vec3<u32>,  local_invocation_index_16 : u32)
{
    restir_duplicates_0(global_invocation_id_16, local_invocation_id_1, local_invocation_index_16);
    return;
}

fn noiseWhite( x_3 : u32,  y_2 : u32,  t_23 : u32,  size_1 : u32) -> u32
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
        var _S1747 : u32 = size_1 - u32(1);
        var _S1748 : u32 = ((x_3 + size_1 / u32(2)) & (_S1747));
        var _S1749 : bool = i_8 < u32(2);
        var _S1750 : u32 = select(_S1748, x_3, _S1749);
        var l_3 : u32 = _S1750;
        var r_14 : u32 = y_2;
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
            var _S1751 : u32 = hash((((((r_14 ^ (((t_23 << (u32(16))))))) ^ (((k_2 << (u32(28))))))) ^ (((((i_8 & (u32(1)))) << (u32(31)))))));
            var _S1752 : u32 = (l_3 ^ (((_S1751 & (_S1747)))));
            var k_3 : u32 = k_2 + u32(1);
            l_3 = r_14;
            r_14 = _S1752;
            k_2 = k_3;
        }
        var _S1753 : u32 = l_3 + r_14 * size_1;
        var _S1754 : u32 = size_1 * size_1;
        var _S1755 : u32;
        if(_S1754 >= u32(65536))
        {
            var _S1756 : u32 = _S1753 / (_S1754 / u32(65536));
            _S1755 = _S1756;
        }
        else
        {
            var _S1757 : u32 = u32(65536) / _S1754;
            _S1755 = _S1753 * _S1757;
        }
        ranks_0[i_8] = _S1755;
        var i_9 : u32 = i_8 + u32(1);
        i_8 = i_9;
    }
    var _S1758 : bool = (ranks_0[i32(0)]) == u32(65535);
    var _S1759 : bool;
    if(_S1758)
    {
        _S1759 = (ranks_0[i32(1)]) == u32(65535);
    }
    else
    {
        _S1759 = false;
    }
    var _S1760 : bool = (ranks_0[i32(2)]) == u32(65535);
    var _S1761 : bool;
    if(_S1760)
    {
        _S1761 = (ranks_0[i32(3)]) == u32(65535);
    }
    else
    {
        _S1761 = false;
    }
    if(_S1759)
    {
        _S1759 = (ranks_0[i32(3)]) != u32(65535);
    }
    else
    {
        _S1759 = false;
    }
    if(_S1759)
    {
        _S1759 = true;
    }
    else
    {
        if(_S1761)
        {
            _S1759 = (ranks_0[i32(1)]) != u32(65535);
        }
        else
        {
            _S1759 = false;
        }
    }
    var _S1762 : u32 = ranks_0[i32(0)];
    var _S1763 : u32 = ranks_0[i32(1)];
    var _S1764 : u32 = ranks_0[i32(3)];
    var _S1765 : u32 = select(_S1763, _S1764, _S1759);
    return (_S1762 | (((_S1765 << (u32(16))))));
}

fn noiseBlock( sweep_0 : u32,  colour_0 : u32,  block_0 : u32,  size_2 : u32) -> vec3<u32>
{
    var _S1766 : u32 = hash(sweep_0 * u32(7919) + u32(1));
    var _S1767 : u32 = size_2 / u32(16);
    var _S1768 : u32 = block_0 % _S1767;
    var _S1769 : u32 = block_0 / _S1767;
    var _S1770 : u32 = _S1769 % _S1767;
    var _S1771 : u32 = block_0 / (_S1767 * _S1767);
    var _S1772 : vec3<u32> = vec3<u32>(_S1768, _S1770, _S1771);
    var _S1773 : vec3<u32> = vec3<u32>((colour_0 & (u32(1))), (((colour_0 >> (u32(1)))) & (u32(1))), (colour_0 >> (u32(2))));
    return _S1772 * vec3<u32>(u32(16)) + _S1773 * vec3<u32>(u32(8)) + vec3<u32>((_S1766 & (u32(7))), (((_S1766 >> (u32(3)))) & (u32(7))), (((_S1766 >> (u32(6)))) & (u32(7))));
}

