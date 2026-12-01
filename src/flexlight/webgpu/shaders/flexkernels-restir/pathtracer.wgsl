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

fn softDisk( c_2 : vec3<f32>,  r_3 : f32,  p_12 : vec3<f32>) -> mat3x3<f32>
{
    var _S376 : vec3<f32> = (normalize((c_2 - p_12)));
    var _S377 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), _S376);
    var _S378 : vec3<f32> = vec3<f32>(r_3);
    var _S379 : vec3<f32> = c_2 + _S378 * _S377;
    var _S380 : vec3<f32> = tangentToWorld(vec3<f32>(0.0f, 0.0f, 1.0f), _S376);
    return mat3x3<f32>(c_2, _S379, c_2 + _S378 * _S380);
}

fn lightShape_0( leaf_0 : vec4<u32>,  triangle_index_1 : u32,  shape_0 : u32,  p_13 : vec3<f32>) -> mat3x3<f32>
{
    var _S381 : bool = shape_0 == u32(3);
    if(_S381)
    {
        var _S382 : Light = (lights[(leaf_0.y)]);
        var _S383 : mat3x3<f32> = softDisk(_S382.position, _S382.variance, p_13);
        return _S383;
    }
    var _S384 : mat3x3<f32> = (worldTriangle((leaf_0.y), (triangle_index_1)));
    return _S384;
}

fn solidAngle( probability_0 : f32,  normal_3 : vec3<f32>,  toward_0 : vec3<f32>) -> f32
{
    var _S385 : f32 = dot(toward_0, toward_0);
    return 2.0f * probability_0 * _S385 * sqrt(_S385) / abs(dot(normal_3, toward_0));
}

fn lightPdf_0( origin_3 : vec3<f32>,  smooth_n_2 : vec3<f32>,  start_2 : vec3<f32>,  j_0 : u32,  light_point_0 : vec3<f32>) -> f32
{
    var _S386 : vec4<u32> = (access_light_tree(access_light_tree(0u).y + (j_0)));
    var _S387 : vec2<u32> = _S386.xy;
    var n_5 : u32 = u32(0);
    var trail_0 : vec2<u32> = _S387;
    var probability_1 : f32 = 1.0f;
    loop
    {
        var _S388 : vec4<u32> = (access_light_tree(4u + 4u * (n_5)));
        if((_S388.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S389 : u32 = (access_light_tree(3u + 4u * (n_5)).w);
        var _S390 : u32 = n_5 + u32(1);
        var _S391 : LightBounds = (lightBounds((_S390)));
        var _S392 : LightBounds = (lightBounds((_S389)));
        var _S393 : u32 = trail_0.x;
        var _S394 : u32 = (_S393 & (u32(1)));
        var _S395 : f32 = childShare(_S391, _S392, origin_3, smooth_n_2, _S394);
        var probability_2 : f32 = probability_1 * _S395;
        var _S396 : bool = _S394 == u32(1);
        var _S397 : u32 = select(_S390, _S389, _S396);
        var _S398 : u32 = trail_0.y;
        var _S399 : vec2<u32> = vec2<u32>((((_S393 >> (u32(1)))) | (((_S398 << (u32(31)))))), (_S398 >> (u32(1))));
        n_5 = _S397;
        trail_0 = _S399;
        probability_1 = probability_2;
    }
    var _S400 : bool = (((_S386).z == (n_5)));
    var _S401 : bool = !_S400;
    var _S402 : bool;
    if(_S401)
    {
        _S402 = true;
    }
    else
    {
        var _S403 : LightBounds = (lightBounds((n_5)));
        var _S404 : f32 = importance(_S403, origin_3, smooth_n_2);
        _S402 = !(_S404 > 0.0f);
    }
    if(_S402)
    {
        _S402 = true;
    }
    else
    {
        var _S405 : bool = (dot(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S405)
        {
            _S402 = !((dot(smooth_n_2, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S402 = false;
        }
    }
    if(_S402)
    {
        return 0.0f;
    }
    var _S406 : vec4<u32> = (access_light_tree(4u + 4u * (n_5)));
    var _S407 : bool = ((true));
    if(_S407)
    {
        _S402 = (_S406.x) == u32(2);
    }
    else
    {
        _S402 = false;
    }
    var _S408 : u32 = _S406.w;
    var _S409 : bool = ((true));
    var _S410 : u32 = select(u32(0), _S408, _S409);
    var _S411 : bool;
    if(_S402)
    {
        _S411 = _S410 == u32(0);
    }
    else
    {
        _S411 = false;
    }
    if(_S411)
    {
        var _S412 : Light = (lights[(_S406.y)]);
        var _S413 : f32 = sphereDensity(_S412.position, _S412.variance, start_2);
        return probability_1 * _S413;
    }
    var _S414 : bool = !_S402;
    var triangle_index_2 : u32;
    if(_S414)
    {
        var _S415 : u32 = ((instance_uint[(_S406.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
        var _S416 : u32 = _S415 + _S406.z;
        triangle_index_2 = _S416;
    }
    else
    {
        triangle_index_2 = u32(4294967295);
    }
    var _S417 : mat3x3<f32> = lightShape_0(_S406, triangle_index_2, _S410, start_2);
    var _S418 : vec3<f32> = cross(_S417[i32(1)] - _S417[i32(0)], _S417[i32(2)] - _S417[i32(0)]);
    var _S419 : bool = _S410 == u32(1);
    var _S420 : f32 = select(1.0f, 8.0f, _S419);
    var _S421 : bool = _S410 >= u32(2);
    var _S422 : f32 = select(_S420, 6.28318548202514648f, _S421);
    var _S423 : f32 = solidAngle(probability_1, _S418 * vec3<f32>(_S422), light_point_0 - start_2);
    return _S423;
}

fn powerHeuristic( a_4 : f32,  b_2 : f32) -> f32
{
    var _S424 : f32 = 1.0f / (1.0f + b_2 / a_4 * (b_2 / a_4));
    var _S425 : bool = b_2 > 0.0f;
    var _S426 : f32 = select(1.0f, _S424, _S425);
    return _S426;
}

fn emissionWeight_0( vertex_0 : NEEVertex,  hit_1 : Hit,  light_point_1 : vec3<f32>) -> f32
{
    if(vertex_0.none)
    {
        return 1.0f;
    }
    var _S427 : u32 = (lightSlot((hit_1)));
    var _S428 : f32 = lightPdf_0(vertex_0.origin, vertex_0.smooth_n, vertex_0.start, _S427, light_point_1);
    var _S429 : f32 = powerHeuristic(vertex_0.pdf, _S428);
    return _S429;
}

fn pathColor( f_2 : vec3<f32>,  weight_0 : vec3<f32>,  wavelength_6 : f32) -> vec3<f32>
{
    var _S430 : bool = wavelength_6 > 0.0f;
    if(_S430)
    {
        var _S431 : f32 = upsample(f_2, wavelength_6);
        return weight_0 * vec3<f32>(_S431);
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
    var _S432 : TreeSample;
    _S432.dir = dir_3;
    _S432.radiance = radiance_1;
    _S432.density = density_0;
    _S432.random_state = random_state_5;
    return _S432;
}

fn draw( address_2 : u32,  variable_2 : u32) -> Random
{
    var _S433 : u32 = noiseTexel_0(address_2, variable_2);
    var _S434 : bool = ((variable_2 & (u32(2147483648)))) != u32(0);
    var _S435 : bool = _S433 == u32(4294967295);
    if(_S435)
    {
        var _S436 : u32 = stream(address_2, (variable_2 & (u32(2147483647))));
        var _S437 : Random = pcg(_S436);
        if(_S434)
        {
            var _S438 : Random = pcg(_S437.state);
            return Random_x24init_0(address_2, _S438.value);
        }
        return Random_x24init_0(address_2, _S437.value);
    }
    var _S439 : u32 = select(u32(0), u32(16), _S434);
    var _S440 : f32 = noiseValue_0((_S433 >> (_S439)));
    return Random_x24init_0(address_2, _S440);
}

fn pickChild( first_2 : LightBounds,  second_1 : LightBounds,  p_14 : vec3<f32>,  normal_4 : vec3<f32>,  pick_0 : ptr<function, f32>,  probability_3 : ptr<function, f32>) -> u32
{
    var _S441 : f32 = importance(first_2, p_14, normal_4);
    var _S442 : f32 = importance(second_1, p_14, normal_4);
    var _S443 : vec2<f32> = vec2<f32>(_S441, _S442);
    var _S444 : bool = _S441 == 0.0f;
    var _S445 : bool;
    if(_S444)
    {
        _S445 = _S442 == 0.0f;
    }
    else
    {
        _S445 = false;
    }
    if(_S445)
    {
        return u32(2);
    }
    var _S446 : f32 = _S441 + _S442;
    var _S447 : bool = _S442 > 0.0f;
    if(_S447)
    {
        _S445 = ((*pick_0) * _S446) >= _S441;
    }
    else
    {
        _S445 = false;
    }
    var _S448 : u32 = select(u32(0), u32(1), _S445);
    var _S449 : f32 = min(((*pick_0) * _S446 - f32(_S448) * _S441) / _S443[_S448], 0.99999994039535522f);
    (*pick_0) = _S449;
    var _S450 : f32 = (*probability_3) * (_S443[_S448] / _S446);
    (*probability_3) = _S450;
    return _S448;
}

fn sampleSphere( center_1 : vec3<f32>,  radius_1 : f32,  p_15 : vec3<f32>,  u1_0 : f32,  u2_0 : f32) -> vec3<f32>
{
    var _S451 : vec3<f32> = center_1 - p_15;
    var _S452 : f32 = radius_1 * radius_1 / dot(_S451, _S451);
    var _S453 : f32 = u1_0 * _S452 / (1.0f + sqrt(max(1.0f - _S452, 0.0f)));
    var _S454 : f32 = 2.0f * u1_0;
    var _S455 : bool = _S452 >= 1.0f;
    var _S456 : f32 = select(_S453, _S454, _S455);
    var _S457 : f32 = sqrt(max(_S456 * (2.0f - _S456), 0.0f));
    var _S458 : f32 = 6.28318548202514648f * u2_0;
    var _S459 : vec3<f32> = vec3<f32>(_S457 * cos(_S458), 1.0f - _S456, _S457 * sin(_S458));
    var _S460 : vec3<f32> = (normalize((_S451)));
    var _S461 : vec3<f32> = tangentToWorld(_S459, _S460);
    return _S461;
}

fn pointLightRadiance( color_1 : vec3<f32>,  intensity_0 : f32,  radius_2 : f32) -> vec3<f32>
{
    return color_1 * vec3<f32>(intensity_0) / vec3<f32>((3.14159274101257324f * radius_2 * radius_2));
}

fn raySphere_0( center_2 : vec3<f32>,  radius_3 : f32,  ray_0 : Ray,  max_len_0 : f32) -> f32
{
    var _S462 : vec3<f32> = center_2 - ray_0.origin;
    var _S463 : f32 = dot(_S462, ray_0.unit_direction);
    var _S464 : vec3<f32> = _S462 - vec3<f32>(_S463) * ray_0.unit_direction;
    var _S465 : f32 = dot(_S464, _S464);
    var _S466 : f32 = radius_3 * radius_3;
    var _S467 : bool = _S465 > _S466;
    if(_S467)
    {
        return 4.294967296e+09f;
    }
    var _S468 : f32 = sqrt(_S466 - _S465);
    var _S469 : f32 = _S463 - _S468;
    var _S470 : f32 = _S463 + _S468;
    var _S471 : bool = _S469 > 0.0000152587890625f;
    var _S472 : bool;
    if(_S471)
    {
        _S472 = _S469 < max_len_0;
    }
    else
    {
        _S472 = false;
    }
    if(_S472)
    {
        return _S469;
    }
    var _S473 : bool = _S470 > 0.0000152587890625f;
    if(_S473)
    {
        _S472 = _S470 < max_len_0;
    }
    else
    {
        _S472 = false;
    }
    if(_S472)
    {
        return _S470;
    }
    return 4.294967296e+09f;
}

fn shadowLength( shadow_0 : vec3<f32>) -> f32
{
    return length(shadow_0) * 0.99989998340606689f;
}

fn lightTransmittance_0( origin_4 : vec3<f32>,  smooth_n_3 : vec3<f32>,  geometry_offset_1 : f32,  light_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S474 : vec3<f32> = (normalize((light_dir_0)));
    var _S475 : bool = (dot(smooth_n_3, _S474)) < 0.0f;
    if(_S475)
    {
        return vec3<f32>(0.0f);
    }
    var _S476 : vec3<f32> = origin_4 + vec3<f32>(geometry_offset_1) * smooth_n_3;
    var _S477 : Ray = Ray_x24init_0(_S476, _S474);
    var _S478 : f32 = shadowLength(light_dir_0);
    var _S479 : vec3<f32> = (shadowTransmittance((_S477), (_S478)));
    return _S479;
}

fn sampleLightTree_0( origin_5 : vec3<f32>,  smooth_n_4 : vec3<f32>,  geometry_n_1 : vec3<f32>,  geometry_offset_2 : f32,  sided_0 : bool,  init_random_state_0 : u32) -> TreeSample
{
    var _S480 : Random = draw(init_random_state_0, u32(4));
    var _S481 : vec3<f32> = vec3<f32>(0.0f);
    var _S482 : TreeSample = TreeSample_x24init_0(_S481, _S481, 0.0f, init_random_state_0);
    var sample_0 : TreeSample = _S482;
    var _S483 : vec3<f32> = select(smooth_n_4, _S481, sided_0);
    var _S484 : vec3<f32> = vec3<f32>(geometry_offset_2);
    var _S485 : vec3<f32> = origin_5 + _S484 * smooth_n_4;
    var pick_1 : f32 = _S480.value;
    var probability_4 : f32 = 1.0f;
    var n_6 : u32 = u32(0);
    loop
    {
        var _S486 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
        if((_S486.x) == u32(0))
        {
        }
        else
        {
            break;
        }
        var _S487 : u32 = (access_light_tree(3u + 4u * (n_6)).w);
        var _S488 : u32 = n_6 + u32(1);
        var _S489 : LightBounds = (lightBounds((_S488)));
        var _S490 : LightBounds = (lightBounds((_S487)));
        var _S491 : u32 = pickChild(_S489, _S490, origin_5, _S483, &(pick_1), &(probability_4));
        var _S492 : bool = _S491 > u32(1);
        if(_S492)
        {
            return sample_0;
        }
        var _S493 : bool = _S491 == u32(1);
        var _S494 : u32 = select(_S488, _S487, _S493);
        n_6 = _S494;
    }
    var _S495 : bool = n_6 == u32(0);
    var _S496 : bool;
    if(_S495)
    {
        var _S497 : LightBounds = (lightBounds((u32(0))));
        var _S498 : f32 = importance(_S497, origin_5, _S483);
        _S496 = !(_S498 > 0.0f);
    }
    else
    {
        _S496 = false;
    }
    if(_S496)
    {
        return sample_0;
    }
    var _S499 : vec4<u32> = (access_light_tree(4u + 4u * (n_6)));
    var _S500 : bool = ((true));
    if(_S500)
    {
        _S496 = (_S499.x) == u32(2);
    }
    else
    {
        _S496 = false;
    }
    var _S501 : u32 = _S499.w;
    var _S502 : bool = ((true));
    var _S503 : u32 = select(u32(0), _S501, _S502);
    var _S504 : bool;
    if(_S496)
    {
        _S504 = _S503 == u32(0);
    }
    else
    {
        _S504 = false;
    }
    var start_3 : vec3<f32>;
    var lift_n_0 : vec3<f32>;
    var shadow_1 : vec3<f32>;
    if(_S504)
    {
        var _S505 : Light = (lights[(_S499.y)]);
        if(sided_0)
        {
            var _S506 : f32 = (sign((dot(geometry_n_1, _S505.position - origin_5))));
            var lift_n_1 : vec3<f32> = smooth_n_4 * vec3<f32>(_S506);
            var _S507 : vec3<f32> = origin_5 + _S484 * lift_n_1;
            start_3 = _S507;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_3 = _S485;
            lift_n_0 = smooth_n_4;
        }
        var _S508 : bool = (_S505.variance) == 0.0f;
        if(_S508)
        {
            var _S509 : vec3<f32> = _S505.position - start_3;
            var _S510 : vec3<f32> = (normalize((_S509)));
            sample_0.dir = _S510;
            var _S511 : vec3<f32> = _S505.color * vec3<f32>(_S505.intensity) / vec3<f32>((dot(_S509, _S509) * probability_4));
            sample_0.radiance = _S511;
            shadow_1 = _S509;
        }
        else
        {
            var _S512 : vec2<f32> = drawPair(init_random_state_0, u32(5));
            var _S513 : vec3<f32> = sampleSphere(_S505.position, _S505.variance, start_3, _S512.x, _S512.y);
            sample_0.dir = _S513;
            var _S514 : f32 = sphereDensity(_S505.position, _S505.variance, start_3);
            var _S515 : f32 = probability_4 * _S514;
            sample_0.density = _S515;
            var _S516 : vec3<f32> = pointLightRadiance(_S505.color, _S505.intensity, _S505.variance);
            var _S517 : vec3<f32> = _S516 / vec3<f32>(sample_0.density);
            sample_0.radiance = _S517;
            var _S518 : f32 = raySphere_0(_S505.position, _S505.variance, Ray_x24init_0(start_3, sample_0.dir), 4.294967296e+09f);
            var _S519 : vec3<f32> = sample_0.dir * vec3<f32>(_S518);
            shadow_1 = _S519;
        }
    }
    else
    {
        var _S520 : bool = !_S496;
        var triangle_index_3 : u32;
        if(_S520)
        {
            var _S521 : u32 = ((instance_uint[(_S499.y) * INSTANCE_UINT_SIZE] / TRIANGLE_SIZE));
            var _S522 : u32 = _S521 + _S499.z;
            triangle_index_3 = _S522;
        }
        else
        {
            triangle_index_3 = u32(4294967295);
        }
        var _S523 : bool = _S503 == u32(3);
        if(_S523)
        {
            _S504 = sided_0;
        }
        else
        {
            _S504 = false;
        }
        if(_S504)
        {
            var _S524 : Light = (lights[(_S499.y)]);
            var _S525 : f32 = (sign((dot(geometry_n_1, _S524.position - origin_5))));
            var lift_n_2 : vec3<f32> = smooth_n_4 * vec3<f32>(_S525);
            var _S526 : vec3<f32> = origin_5 + _S484 * lift_n_2;
            start_3 = _S526;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_3 = _S485;
            lift_n_0 = smooth_n_4;
        }
        var _S527 : mat3x3<f32> = lightShape_0(_S499, triangle_index_3, _S503, start_3);
        var _S528 : vec2<f32> = drawPair(init_random_state_0, u32(5));
        var _S529 : f32 = sqrt(_S528.x);
        var _S530 : f32 = _S528.y;
        var _S531 : vec2<f32> = vec2<f32>(_S529 * (1.0f - _S530), _S529 * _S530);
        var _S532 : bool = _S503 == u32(1);
        var uv_1 : vec2<f32>;
        if(_S532)
        {
            var _S533 : vec2<f32> = vec2<f32>(2.0f) * _S528 - vec2<f32>(1.0f);
            uv_1 = _S533;
        }
        else
        {
            var _S534 : bool = _S503 >= u32(2);
            if(_S534)
            {
                var _S535 : f32 = 6.28318548202514648f * _S530;
                var _S536 : vec2<f32> = vec2<f32>(_S529) * vec2<f32>(cos(_S535), sin(_S535));
                uv_1 = _S536;
            }
            else
            {
                uv_1 = _S531;
            }
        }
        var _S537 : f32 = 1.0f - uv_1.x - uv_1.y;
        var _S538 : f32 = 1.0f - _S529;
        var _S539 : bool = _S503 == u32(0);
        var _S540 : f32 = select(_S537, _S538, _S539);
        var _S541 : vec3<f32> = (((_S527) * (vec3<f32>(_S540, uv_1))));
        var _S542 : vec3<f32> = cross(_S527[i32(1)] - _S527[i32(0)], _S527[i32(2)] - _S527[i32(0)]);
        if(_S496)
        {
            _S496 = !((dot(_S542, _S541 - origin_5)) > 0.0f);
        }
        else
        {
            _S496 = false;
        }
        if(_S496)
        {
            return sample_0;
        }
        if(sided_0)
        {
            var _S543 : f32 = (sign((dot(geometry_n_1, _S541 - origin_5))));
            var _S544 : vec3<f32> = smooth_n_4 * vec3<f32>(_S543);
            var _S545 : vec3<f32> = select(_S544, lift_n_0, _S523);
            var _S546 : vec3<f32> = origin_5 + _S484 * _S545;
            start_3 = _S546;
            lift_n_0 = _S545;
        }
        else
        {
            var _S547 : bool = !((dot(smooth_n_4, _S541 - origin_5)) > 0.0f);
            if(_S547)
            {
                return sample_0;
            }
        }
        var _S548 : Surface = (surfaceAt((Hit_x24init_0(uv_1, _S499.y, triangle_index_3, u32(0), 0.0f)), (_S541), (init_random_state_0)));
        sample_0.random_state = _S548.random_state;
        var _S549 : vec3<f32> = _S541 - start_3;
        var _S550 : vec3<f32> = (normalize((_S549)));
        sample_0.dir = _S550;
        var _S551 : f32 = solidAngle(probability_4, _S542, _S549);
        sample_0.density = _S551;
        var _S552 : vec3<f32> = emitted_0(_S548.material.emissive, sample_0.dir, _S548.smooth_n);
        var _S553 : vec3<f32> = select(_S552, _S481, _S548.skip);
        var _S554 : vec3<f32> = _S553 / vec3<f32>(sample_0.density);
        sample_0.radiance = _S554;
        shadow_1 = _S549;
    }
    var _S555 : vec3<f32> = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_2, shadow_1);
    var _S556 : vec3<f32> = sample_0.radiance * _S555;
    var _S557 : bool = (all((_S555 == _S481)));
    var _S558 : vec3<f32> = select(_S556, _S481, _S557);
    sample_0.radiance = _S558;
    return sample_0;
}

struct SheenProfile
{
     on : bool,
     albedo : f32,
};

fn SheenProfile_x24init_0( on_0 : bool,  albedo_1 : f32) -> SheenProfile
{
    var _S559 : SheenProfile;
    _S559.on = on_0;
    _S559.albedo = albedo_1;
    return _S559;
}

var<private> VELVET_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f );
var<private> SHEEN_ALBEDO_0 : array<f32, i32(576)> = array<f32, i32(576)>( 0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f );
fn sheenProfile( v_3 : vec3<f32>,  n_i_2 : vec3<f32>,  material_11 : Material) -> SheenProfile
{
    var _S560 : SheenProfile = SheenProfile_x24init_0(false, 0.0f);
    var _S561 : f32 = rgb_to_greyscale(material_11.sheen);
    var _S562 : bool = _S561 > 0.0f;
    var profile_0 : SheenProfile;
    if(_S562)
    {
        var _S563 : f32 = clamp(sqrt(max(dot(n_i_2, v_3), 0.0f)), 0.0f, 1.0f) * 23.0f;
        var _S564 : u32 = min(u32(_S563), u32(22));
        var _S565 : f32 = sqrt(0.05000000074505806f);
        var _S566 : f32 = sqrt(0.00999999977648258f);
        var _S567 : bool = (material_11.velvet) > 0.0f;
        var _S568 : f32 = select(_S565, _S566, _S567);
        var _S569 : f32 = (clamp(sqrt(max(material_11.sheen_roughness, 0.0f)), _S568, 1.0f) - _S568) / (1.0f - _S568) * 23.0f;
        var _S570 : u32 = min(u32(_S569), u32(22));
        var _S571 : u32 = _S564 * u32(24) + _S570;
        var _S572 : f32 = _S563 - f32(_S564);
        var _S573 : f32 = _S569 - f32(_S570);
        if(_S567)
        {
            var _S574 : u32 = _S571 + u32(24);
            var _S575 : f32 = VELVET_ALBEDO_0[_S571] + (VELVET_ALBEDO_0[_S574] - VELVET_ALBEDO_0[_S571]) * _S572;
            var _S576 : u32 = _S571 + u32(1);
            var _S577 : f32 = VELVET_ALBEDO_0[_S576] + (VELVET_ALBEDO_0[_S574 + u32(1)] - VELVET_ALBEDO_0[_S576]) * _S572;
            var _S578 : SheenProfile = SheenProfile_x24init_0(true, _S575 + (_S577 - _S575) * _S573);
            profile_0 = _S578;
        }
        else
        {
            var _S579 : u32 = _S571 + u32(24);
            var _S580 : f32 = SHEEN_ALBEDO_0[_S571] + (SHEEN_ALBEDO_0[_S579] - SHEEN_ALBEDO_0[_S571]) * _S572;
            var _S581 : u32 = _S571 + u32(1);
            var _S582 : f32 = SHEEN_ALBEDO_0[_S581] + (SHEEN_ALBEDO_0[_S579 + u32(1)] - SHEEN_ALBEDO_0[_S581]) * _S572;
            var _S583 : SheenProfile = SheenProfile_x24init_0(true, exp(_S580 + (_S582 - _S580) * _S573));
            profile_0 = _S583;
        }
    }
    else
    {
        profile_0 = _S560;
    }
    return profile_0;
}

fn coatSeries( coat_frame_1 : CoatFrame,  material_12 : Material) -> vec3<f32>
{
    var _S584 : vec3<f32> = vec3<f32>(0.0f);
    var _S585 : bool = (coat_frame_1.ior) > 0.0f;
    var series_0 : vec3<f32>;
    if(_S585)
    {
        var _S586 : f32 = coat_frame_1.ior * coat_frame_1.ior;
        var _S587 : f32 = _S586 * _S586;
        var _S588 : f32 = coat_frame_1.ior - 1.0f;
        var _S589 : f32 = coat_frame_1.ior + 1.0f;
        var _S590 : f32 = _S586 - 1.0f;
        var _S591 : f32 = _S586 + 1.0f;
        var _S592 : f32 = _S587 - 1.0f;
        var _S593 : f32 = _S591 * _S592;
        var _S594 : f32 = 0.5f + _S588 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S589 * _S589) + _S586 * _S590 * _S590 / (_S591 * _S591 * _S591) * log(_S588 / _S589) - 2.0f * _S586 * coat_frame_1.ior * (_S586 + 2.0f * coat_frame_1.ior - 1.0f) / _S593 + 8.0f * _S587 * (_S587 + 1.0f) / (_S593 * _S592) * log(coat_frame_1.ior);
        var _S595 : f32 = 1.0f - (1.0f - _S594) / _S586;
        var _S596 : vec3<f32> = vec3<f32>(1.0f);
        var _S597 : vec3<f32> = _S596 - material_12.albedo;
        var _S598 : vec3<f32> = clamp(material_12.albedo + _S597 / vec3<f32>(21.0f) - (_S596 - material_12.specular_tint) * (material_12.albedo + _S597 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S584, vec3<f32>(1.0f));
        var _S599 : vec3<f32> = (mix((material_12.albedo), (_S598), (material_12.metallic)));
        var _S600 : vec3<f32> = material_12.coat_tint;
        var _S601 : vec3<f32> = _S600 * _S600 * vec3<f32>((1.0f - _S595)) / (_S596 - _S599 * vec3<f32>(_S595));
        series_0 = _S601;
    }
    else
    {
        series_0 = _S584;
    }
    return series_0;
}

fn reflectedHalf( in_dir_1 : vec3<f32>,  out_dir_0 : vec3<f32>) -> vec3<f32>
{
    var _S602 : vec3<f32> = ((-(in_dir_1)));
    var _S603 : vec3<f32> = (normalize((_S602 + out_dir_0)));
    return _S603;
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
    var _S604 : f32 = max(w_2.z, 0.0f);
    return 2.0f * _S604 / (_S604 + length(vec3<f32>(alphas_2.x * w_2.x, alphas_2.y * w_2.y, _S604)));
}

fn smithG1( alpha_3 : f32,  n_dot_x_0 : f32) -> f32
{
    var _S605 : bool = !(alpha_3 > 0.0f);
    if(_S605)
    {
        return 1.0f;
    }
    var _S606 : f32 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + sqrt(_S606 + (1.0f - _S606) * n_dot_x_0 * n_dot_x_0));
}

fn maskingG1( l_0 : vec3<f32>,  n_i_3 : vec3<f32>,  side_0 : f32,  alpha_4 : f32,  frame_2 : AnisotropicFrame) -> f32
{
    var _S607 : bool = (frame_2.alphas.x) > 0.0f;
    if(_S607)
    {
        var _S608 : vec3<f32> = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * vec3<f32>(side_0));
        var _S609 : f32 = anisotropicG1(_S608, frame_2.alphas);
        return _S609;
    }
    var _S610 : f32 = smithG1(alpha_4, max(side_0 * dot(n_i_3, l_0), 0.0f));
    return _S610;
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
    var _S611 : HalfTerms_0;
    _S611.v_dot_h_0 = v_dot_h_1;
    _S611.refracted_0 = refracted_1;
    _S611.F_dielectric_0 = F_dielectric_1;
    _S611.G1_l_0 = G1_l_1;
    return _S611;
}

struct CoatLayer_0
{
     coat_1 : vec3<f32>,
     up_0 : vec3<f32>,
     through_0 : vec3<f32>,
};

fn CoatLayer_x24init_0( coat_2 : vec3<f32>,  up_1 : vec3<f32>,  through_1 : vec3<f32>) -> CoatLayer_0
{
    var _S612 : CoatLayer_0;
    _S612.coat_1 = coat_2;
    _S612.up_0 = up_1;
    _S612.through_0 = through_1;
    return _S612;
}

fn coatFresnel( in_dir_2 : vec3<f32>,  v_4 : vec3<f32>,  coat_h_1 : vec3<f32>,  coat_frame_2 : CoatFrame,  eta_i_2 : f32,  behind_0 : bool) -> f32
{
    var _S613 : f32 = dot(coat_frame_2.normal, reflect(in_dir_2, coat_h_1));
    var _S614 : f32 = abs(dot(v_4, coat_h_1));
    var _S615 : f32 = eta_i_2 / coat_frame_2.ior * sqrt(max(1.0f - _S614 * _S614, 0.0f));
    var _S616 : f32 = sqrt(max(1.0f - _S615 * _S615, 0.0f));
    var _S617 : f32 = select(_S614, _S616, behind_0);
    var _S618 : f32 = select(1.0f, coat_frame_2.ior, behind_0);
    var _S619 : f32 = select(coat_frame_2.ior, 1.0f, behind_0);
    var _S620 : f32 = fresnel(_S617, _S618, _S619);
    var _S621 : f32 = smithG1(coat_frame_2.alpha, _S613);
    var _S622 : f32 = _S620 * _S621;
    var _S623 : bool = _S613 > 0.0f;
    var _S624 : f32 = select(0.0f, _S622, _S623);
    return _S624;
}

fn Weights_x24init_0( v_dot_h_2 : f32,  refracted_2 : vec3<f32>,  F_0 : vec3<f32>,  reflect_weight_0 : f32,  diffuse_weight_0 : vec3<f32>,  refract_weight_0 : vec3<f32>,  p_diffuse_0 : f32,  p_reflect_0 : f32,  p_refract_0 : f32,  p_sheen_velvet_0 : f32,  p_toon_0 : f32,  sheen_1 : vec3<f32>,  toon_0 : vec3<f32>,  coat_3 : vec3<f32>,  p_coat_0 : f32,  translucent_share_0 : f32) -> Weights
{
    var _S625 : Weights;
    _S625.v_dot_h = v_dot_h_2;
    _S625.refracted = refracted_2;
    _S625.F = F_0;
    _S625.reflect_weight = reflect_weight_0;
    _S625.diffuse_weight = diffuse_weight_0;
    _S625.refract_weight = refract_weight_0;
    _S625.p_diffuse = p_diffuse_0;
    _S625.p_reflect = p_reflect_0;
    _S625.p_refract = p_refract_0;
    _S625.p_sheen_velvet = p_sheen_velvet_0;
    _S625.p_toon = p_toon_0;
    _S625.sheen = sheen_1;
    _S625.toon = toon_0;
    _S625.coat = coat_3;
    _S625.p_coat = p_coat_0;
    _S625.translucent_share = translucent_share_0;
    return _S625;
}

fn translucentShare( material_13 : Material) -> f32
{
    var _S626 : f32 = rgb_to_greyscale(material_13.translucent);
    var _S627 : f32 = rgb_to_greyscale(material_13.albedo);
    var _S628 : f32 = _S626 / (_S627 + _S626);
    var _S629 : bool = _S626 > 0.0f;
    var _S630 : f32 = select(0.0f, _S628, _S629);
    return _S630;
}

fn lobeWeights( in_dir_3 : vec3<f32>,  v_5 : vec3<f32>,  n_i_4 : vec3<f32>,  h_1 : vec3<f32>,  coat_h_2 : vec3<f32>,  ggx_n_0 : vec3<f32>,  coat_n_0 : vec3<f32>,  frame_3 : AnisotropicFrame,  sheen_profile_0 : SheenProfile,  coat_frame_3 : CoatFrame,  coat_series_0 : vec3<f32>,  material_14 : Material,  eta_i_3 : f32,  eta_o_2 : f32) -> Weights
{
    var _S631 : f32 = min(sqrt(material_14.specular_level) * abs(eta_i_3 - eta_o_2) / (eta_i_3 + eta_o_2), 0.9999847412109375f);
    var _S632 : f32 = _S631 * _S631;
    var _S633 : f32 = (1.0f + _S631) / (1.0f - _S631);
    var _S634 : vec3<f32> = vec3<f32>(1.0f);
    var _S635 : vec3<f32> = vec3<f32>(0.0f);
    var scale_0 : vec3<f32>;
    var sheen_2 : vec3<f32>;
    var sheen_component_0 : f32;
    if(sheen_profile_0.on)
    {
        var _S636 : f32 = min(sheen_profile_0.albedo, 1.0f);
        var _S637 : vec3<f32> = vec3<f32>(1.0f) - material_14.sheen * vec3<f32>(_S636);
        var _S638 : f32 = rgb_to_greyscale(material_14.sheen);
        var _S639 : f32 = _S638 * _S636;
        var _S640 : vec3<f32> = material_14.sheen / vec3<f32>(max(sheen_profile_0.albedo, 1.0f));
        scale_0 = _S637;
        sheen_component_0 = _S639;
        sheen_2 = _S640;
    }
    else
    {
        scale_0 = _S634;
        sheen_component_0 = 0.0f;
        sheen_2 = _S635;
    }
    var _S641 : bool = (material_14.metallic) > 0.0f;
    var rebounce_0 : vec3<f32>;
    if(_S641)
    {
        var _S642 : f32 = frame_3.alphas.x;
        var _S643 : f32 = sqrt(min(_S642, frame_3.alphas.y));
        var _S644 : bool = _S642 > 0.0f;
        var _S645 : f32 = select(material_14.roughness, _S643, _S644);
        var _S646 : f32 = _S645 * _S645;
        var _S647 : f32 = pow(_S646, 1.81585001945495605f) * (2.15371990203857422f - 0.73285001516342163f * _S646) / (1.0f + 1.28094995021820068f * _S646);
        var _S648 : bool = _S646 > 0.0f;
        var _S649 : f32 = select(0.0f, _S647, _S648);
        var _S650 : f32 = clamp(dot(n_i_4, v_5), 0.0f, 1.0f);
        var _S651 : f32 = _S646 * _S645;
        var _S652 : f32 = min(1.00064504146575928f - _S645 * (0.00375499995425344f + _S650 * (-0.04133399948477745f + _S650 * (-0.90938502550125122f + _S650 * 0.35275399684906006f))) - _S646 * (0.27602800726890564f + _S650 * (1.27023398876190186f + _S650 * 0.04740000143647194f)) - _S651 * (0.31452900171279907f - _S650 * 0.34830701351165771f) + _S651 * _S645 * 0.27229699492454529f, 1.0f);
        var _S653 : vec3<f32> = vec3<f32>(1.0f);
        var _S654 : vec3<f32> = _S653 - material_14.albedo;
        var _S655 : vec3<f32> = clamp(material_14.albedo + _S654 / vec3<f32>(21.0f) - (_S653 - material_14.specular_tint) * (material_14.albedo + _S654 * vec3<f32>(0.46266436576843262f)) * vec3<f32>(0.14009036123752594f), _S635, _S634);
        var _S656 : vec3<f32> = min(_S653 / (_S653 - _S655 * vec3<f32>(_S649)), vec3<f32>((1.0f / max(_S652, 0.0000152587890625f))));
        rebounce_0 = _S656;
    }
    else
    {
        rebounce_0 = _S634;
    }
    var _S657 : f32 = dot(h_1, v_5);
    var _S658 : f32 = abs(_S657);
    var _S659 : bool = eta_i_3 > eta_o_2;
    var _S660 : f32 = select(1.0f, _S633, _S659);
    var _S661 : f32 = select(_S633, 1.0f, _S659);
    var _S662 : f32 = fresnel(_S658, _S660, _S661);
    var _S663 : f32 = eta_i_3 * eta_i_3;
    var _S664 : f32 = eta_o_2 * eta_o_2;
    var _S665 : bool = (_S663 * (1.0f - _S657 * _S657)) >= _S664;
    var _S666 : vec3<f32> = material_14.specular_tint * vec3<f32>(_S632);
    var _S667 : vec3<f32> = vec3<f32>(1.0f);
    var _S668 : vec3<f32> = _S667 - _S666;
    var _S669 : vec3<f32> = vec3<f32>((1.0f - _S632));
    var _S670 : vec3<f32> = _S666 + _S668 * vec3<f32>((_S662 - _S632)) / _S669;
    var _S671 : vec3<f32> = select(_S670, _S634, _S665);
    var _S672 : bool = (material_14.transmission) > 0.0f;
    var _S673 : bool;
    if(_S672)
    {
        _S673 = !_S665;
    }
    else
    {
        _S673 = false;
    }
    var refracted_3 : vec3<f32>;
    if(_S673)
    {
        var _S674 : f32 = eta_i_3 / eta_o_2;
        var _S675 : vec3<f32> = (normalize((refract(in_dir_3, h_1, _S674))));
        refracted_3 = _S675;
    }
    else
    {
        refracted_3 = _S635;
    }
    var _S676 : f32 = 1.0f - material_14.metallic;
    var _S677 : f32 = (1.0f - material_14.transmission) * _S676;
    var _S678 : bool = _S677 > 0.0f;
    var G1_l_2 : f32;
    if(_S678)
    {
        var _S679 : f32 = material_14.roughness;
        var _S680 : f32 = maskingG1(reflect(in_dir_3, h_1), n_i_4, 1.0f, _S679 * _S679, frame_3);
        G1_l_2 = _S680;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    var _S681 : HalfTerms_0 = HalfTerms_x24init_0(_S657, refracted_3, _S671, G1_l_2);
    var _S682 : CoatLayer_0 = CoatLayer_x24init_0(_S635, _S634, _S634);
    var _S683 : bool = (dot(coat_h_2, coat_h_2)) > 0.0f;
    var layer_0 : CoatLayer_0;
    if(_S683)
    {
        var _S684 : f32 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_3, _S659);
        var _S685 : f32 = material_14.coat * _S684;
        var _S686 : vec3<f32> = material_14.coat_tint;
        var _S687 : vec3<f32> = _S686 * _S686;
        var _S688 : vec3<f32> = select(_S634, _S687, _S659);
        var _S689 : vec3<f32> = vec3<f32>(_S685) * _S688;
        var _S690 : f32 = 1.0f - _S684;
        var _S691 : bool = !_S659;
        var _S692 : vec3<f32> = select(_S634, coat_series_0, _S691);
        var _S693 : vec3<f32> = vec3<f32>(_S690);
        var _S694 : vec3<f32> = (mix((_S634), (_S693 * _S692), (material_14.coat)));
        var _S695 : vec3<f32> = (mix((_S634), (_S693 * material_14.coat_tint), (material_14.coat)));
        var _S696 : CoatLayer_0 = CoatLayer_x24init_0(_S689, _S694, _S695);
        layer_0 = _S696;
    }
    else
    {
        layer_0 = _S682;
    }
    var _S697 : vec3<f32> = scale_0 * layer_0.coat_1;
    var _S698 : f32 = rgb_to_greyscale(_S697);
    var F_metal_0 : vec3<f32>;
    if(_S641)
    {
        var _S699 : f32 = min(abs(_S681.v_dot_h_0), 1.0f);
        var _S700 : f32 = 1.0f - _S699;
        var _S701 : f32 = _S700 * _S700;
        var _S702 : vec3<f32> = _S667 - material_14.albedo;
        var _S703 : vec3<f32> = material_14.albedo + _S702 * vec3<f32>(0.46266436576843262f);
        var _S704 : vec3<f32> = vec3<f32>(_S701);
        var _S705 : vec3<f32> = clamp(material_14.albedo + _S702 * _S704 * _S704 * vec3<f32>(_S700) - (_S667 - material_14.specular_tint) * _S703 * vec3<f32>(_S699) * _S704 * _S704 * _S704 * vec3<f32>(17.65138435363769531f), _S635, _S634);
        F_metal_0 = _S705;
    }
    else
    {
        F_metal_0 = _S635;
    }
    var _S706 : vec3<f32> = (mix((_S681.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
    var _S707 : CoatLayer_0 = layer_0;
    var F_1 : vec3<f32> = _S706 * scale_0 * layer_0.up_0;
    var _S708 : f32 = rgb_to_greyscale(F_1);
    var _S709 : vec3<f32> = vec3<f32>(_S677);
    var _S710 : vec3<f32> = _S709 * (_S667 - _S681.F_dielectric_0 * vec3<f32>(_S681.G1_l_0)) * scale_0;
    var _S711 : vec3<f32> = _S710 * _S707.up_0;
    var _S712 : vec3<f32> = vec3<f32>((material_14.transmission * _S676));
    var _S713 : vec3<f32> = _S712 * (_S667 - _S681.F_dielectric_0) * scale_0;
    var _S714 : CoatLayer_0 = layer_0;
    var _S715 : vec3<f32> = _S713 * layer_0.through_0;
    var _S716 : f32 = max(_S708, 0.0f);
    var _S717 : f32 = rgb_to_greyscale(_S711);
    var _S718 : f32 = max(_S717, 0.0f);
    var _S719 : f32 = rgb_to_greyscale(_S715);
    var _S720 : f32 = length(_S681.refracted_0);
    var _S721 : f32 = (sign((_S720)));
    var _S722 : f32 = max(_S719 * _S721, 0.0f);
    var _S723 : f32 = _S716 + _S718 + _S722 + _S698;
    var _S724 : f32 = min(sheen_component_0, 1.0f);
    var _S725 : bool = sheen_component_0 > 0.0f;
    if(_S725)
    {
        _S673 = !(_S723 > 0.0f);
    }
    else
    {
        _S673 = false;
    }
    var _S726 : f32 = select(_S724, 1.0f, _S673);
    var _S727 : f32 = (1.0f - _S726) / max(_S723, 0.0000152587890625f);
    var _S728 : f32 = _S718 * _S727;
    var _S729 : f32 = _S716 * _S727;
    var _S730 : f32 = _S722 * _S727;
    var _S731 : Weights = Weights_x24init_0(_S681.v_dot_h_0, _S681.refracted_0, F_1, 1.0f, _S711, _S715, _S728, _S729, _S730, _S726, 0.0f * _S727, sheen_2, _S635, _S697, _S698 * _S727, 0.0f);
    var _S732 : bool = (any((ggx_n_0 != h_1)));
    var leaving_0 : Weights;
    if(_S732)
    {
        var _S733 : f32 = dot(ggx_n_0, v_5);
        var _S734 : f32 = abs(_S733);
        var _S735 : f32 = select(1.0f, _S633, _S659);
        var _S736 : f32 = select(_S633, 1.0f, _S659);
        var _S737 : f32 = fresnel(_S734, _S735, _S736);
        var _S738 : bool = (_S663 * (1.0f - _S733 * _S733)) >= _S664;
        var _S739 : vec3<f32> = _S666 + _S668 * vec3<f32>((_S737 - _S632)) / _S669;
        var _S740 : vec3<f32> = select(_S739, _S634, _S738);
        if(_S672)
        {
            _S673 = !_S738;
        }
        else
        {
            _S673 = false;
        }
        if(_S673)
        {
            var _S741 : f32 = eta_i_3 / eta_o_2;
            var _S742 : vec3<f32> = (normalize((refract(in_dir_3, ggx_n_0, _S741))));
            refracted_3 = _S742;
        }
        else
        {
            refracted_3 = _S635;
        }
        if(_S678)
        {
            var _S743 : f32 = material_14.roughness;
            var _S744 : f32 = maskingG1(reflect(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S743 * _S743, frame_3);
            G1_l_2 = _S744;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        var _S745 : HalfTerms_0 = HalfTerms_x24init_0(_S733, refracted_3, _S740, G1_l_2);
        var _S746 : f32 = rgb_to_greyscale(_S697);
        if(_S641)
        {
            var _S747 : f32 = min(abs(_S745.v_dot_h_0), 1.0f);
            var _S748 : f32 = 1.0f - _S747;
            var _S749 : f32 = _S748 * _S748;
            var _S750 : vec3<f32> = _S667 - material_14.albedo;
            var _S751 : vec3<f32> = material_14.albedo + _S750 * vec3<f32>(0.46266436576843262f);
            var _S752 : vec3<f32> = vec3<f32>(_S749);
            var _S753 : vec3<f32> = clamp(material_14.albedo + _S750 * _S752 * _S752 * vec3<f32>(_S748) - (_S667 - material_14.specular_tint) * _S751 * vec3<f32>(_S747) * _S752 * _S752 * _S752 * vec3<f32>(17.65138435363769531f), _S635, _S634);
            F_metal_0 = _S753;
        }
        else
        {
            F_metal_0 = _S635;
        }
        var _S754 : vec3<f32> = (mix((_S745.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
        var F_2 : vec3<f32> = _S754 * scale_0 * _S707.up_0;
        var _S755 : f32 = rgb_to_greyscale(F_2);
        var _S756 : vec3<f32> = _S709 * (_S667 - _S745.F_dielectric_0 * vec3<f32>(_S745.G1_l_0)) * scale_0 * _S707.up_0;
        var _S757 : vec3<f32> = _S712 * (_S667 - _S745.F_dielectric_0) * scale_0 * _S714.through_0;
        var _S758 : f32 = max(_S755, 0.0f);
        var _S759 : f32 = rgb_to_greyscale(_S756);
        var _S760 : f32 = max(_S759, 0.0f);
        var _S761 : f32 = rgb_to_greyscale(_S757);
        var _S762 : f32 = (sign((length(_S745.refracted_0))));
        var _S763 : f32 = max(_S761 * _S762, 0.0f);
        var _S764 : f32 = _S758 + _S760 + _S763 + _S746;
        if(_S725)
        {
            _S673 = !(_S764 > 0.0f);
        }
        else
        {
            _S673 = false;
        }
        var _S765 : f32 = select(_S724, 1.0f, _S673);
        var _S766 : f32 = (1.0f - _S765) / max(_S764, 0.0000152587890625f);
        var _S767 : f32 = _S760 * _S766;
        var _S768 : f32 = _S758 * _S766;
        var _S769 : f32 = _S763 * _S766;
        var _S770 : Weights = Weights_x24init_0(_S745.v_dot_h_0, _S745.refracted_0, F_2, 1.0f, _S756, _S757, _S767, _S768, _S769, _S765, 0.0f * _S766, sheen_2, _S635, _S697, _S746 * _S766, 0.0f);
        leaving_0 = _S770;
    }
    else
    {
        leaving_0 = _S731;
    }
    var _S771 : bool = (any((coat_n_0 != coat_h_2)));
    if(_S771)
    {
        _S673 = (dot(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S673 = false;
    }
    var coated_0 : Weights;
    if(_S673)
    {
        var _S772 : bool = (dot(coat_n_0, coat_n_0)) > 0.0f;
        if(_S772)
        {
            var _S773 : f32 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_3, _S659);
            var _S774 : f32 = material_14.coat * _S773;
            var _S775 : vec3<f32> = material_14.coat_tint;
            var _S776 : vec3<f32> = _S775 * _S775;
            var _S777 : vec3<f32> = select(_S634, _S776, _S659);
            var _S778 : vec3<f32> = vec3<f32>(_S774) * _S777;
            var _S779 : f32 = 1.0f - _S773;
            var _S780 : bool = !_S659;
            var _S781 : vec3<f32> = select(_S634, coat_series_0, _S780);
            var _S782 : vec3<f32> = vec3<f32>(_S779);
            var _S783 : vec3<f32> = (mix((_S634), (_S782 * _S781), (material_14.coat)));
            var _S784 : vec3<f32> = (mix((_S634), (_S782 * material_14.coat_tint), (material_14.coat)));
            var _S785 : CoatLayer_0 = CoatLayer_x24init_0(_S778, _S783, _S784);
            layer_0 = _S785;
        }
        else
        {
            layer_0 = _S682;
        }
        var _S786 : vec3<f32> = scale_0 * layer_0.coat_1;
        var _S787 : f32 = rgb_to_greyscale(_S786);
        if(_S641)
        {
            var _S788 : f32 = min(abs(_S681.v_dot_h_0), 1.0f);
            var _S789 : f32 = 1.0f - _S788;
            var _S790 : f32 = _S789 * _S789;
            var _S791 : vec3<f32> = _S667 - material_14.albedo;
            var _S792 : vec3<f32> = material_14.albedo + _S791 * vec3<f32>(0.46266436576843262f);
            var _S793 : vec3<f32> = vec3<f32>(_S790);
            var _S794 : vec3<f32> = clamp(material_14.albedo + _S791 * _S793 * _S793 * vec3<f32>(_S789) - (_S667 - material_14.specular_tint) * _S792 * vec3<f32>(_S788) * _S793 * _S793 * _S793 * vec3<f32>(17.65138435363769531f), _S635, _S634);
            F_metal_0 = _S794;
        }
        else
        {
            F_metal_0 = _S635;
        }
        var _S795 : vec3<f32> = (mix((_S681.F_dielectric_0), (F_metal_0 * rebounce_0), (material_14.metallic)));
        var _S796 : CoatLayer_0 = layer_0;
        var F_3 : vec3<f32> = _S795 * scale_0 * layer_0.up_0;
        var _S797 : f32 = rgb_to_greyscale(F_3);
        var _S798 : vec3<f32> = _S710 * _S796.up_0;
        var _S799 : vec3<f32> = _S713 * layer_0.through_0;
        var _S800 : f32 = max(_S797, 0.0f);
        var _S801 : f32 = rgb_to_greyscale(_S798);
        var _S802 : f32 = max(_S801, 0.0f);
        var _S803 : f32 = rgb_to_greyscale(_S799);
        var _S804 : f32 = (sign((_S720)));
        var _S805 : f32 = max(_S803 * _S804, 0.0f);
        var _S806 : f32 = _S800 + _S802 + _S805 + _S787;
        if(_S725)
        {
            _S673 = !(_S806 > 0.0f);
        }
        else
        {
            _S673 = false;
        }
        var _S807 : f32 = select(_S724, 1.0f, _S673);
        var _S808 : f32 = (1.0f - _S807) / max(_S806, 0.0000152587890625f);
        var _S809 : f32 = _S802 * _S808;
        var _S810 : f32 = _S800 * _S808;
        var _S811 : f32 = _S805 * _S808;
        var _S812 : Weights = Weights_x24init_0(_S681.v_dot_h_0, _S681.refracted_0, F_3, 1.0f, _S798, _S799, _S809, _S810, _S811, _S807, 0.0f * _S808, sheen_2, _S635, _S786, _S787 * _S808, 0.0f);
        coated_0 = _S812;
    }
    else
    {
        coated_0 = _S731;
    }
    var _S813 : f32 = translucentShare(material_14);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S731.diffuse_weight, leaving_0.refract_weight, _S731.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S731.p_sheen_velvet, _S731.p_toon, sheen_2, _S635, coated_0.coat, coated_0.p_coat, _S813);
}

fn diffusePDF( n_i_dot_l_0 : f32,  n_i_dot_v_0 : f32,  material_15 : Material,  w_3 : Weights) -> f32
{
    var _S814 : f32 = w_3.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    var _S815 : f32 = w_3.p_diffuse * abs(n_i_dot_l_0) * 0.31830987334251404f;
    var _S816 : f32 = 1.0f - w_3.translucent_share;
    var _S817 : bool = n_i_dot_l_0 < 0.0f;
    var _S818 : f32 = select(_S816, w_3.translucent_share, _S817);
    var _S819 : f32 = _S815 * _S818;
    var _S820 : bool = (w_3.translucent_share) > 0.0f;
    var _S821 : f32 = select(_S814, _S819, _S820);
    var _S822 : bool = n_i_dot_v_0 > 0.0f;
    var _S823 : f32 = select(0.0f, _S821, _S822);
    return _S823;
}

fn diffuseBSDF( l_1 : vec3<f32>,  n_i_5 : vec3<f32>,  material_16 : Material,  w_4 : Weights) -> vec3<f32>
{
    var _S824 : bool = (dot(n_i_5, l_1)) < 0.0f;
    var _S825 : vec3<f32> = select(material_16.albedo, material_16.translucent, _S824);
    var _S826 : f32 = 1.0f - w_4.translucent_share;
    var _S827 : f32 = select(_S826, w_4.translucent_share, _S824);
    var _S828 : vec3<f32> = _S825 / vec3<f32>(_S827);
    var _S829 : bool = (w_4.translucent_share) > 0.0f;
    var _S830 : vec3<f32> = select(material_16.albedo, _S828, _S829);
    return w_4.diffuse_weight * _S830 / vec3<f32>(w_4.p_diffuse);
}

fn anisotropicD( h_2 : vec3<f32>,  alphas_3 : vec2<f32>) -> f32
{
    var _S831 : f32 = alphas_3.x;
    var _S832 : f32 = h_2.x / _S831;
    var _S833 : f32 = alphas_3.y;
    var _S834 : f32 = h_2.y / _S833;
    var _S835 : f32 = h_2.z;
    var _S836 : f32 = _S832 * _S832 + _S834 * _S834 + _S835 * _S835;
    return 1.0f / max(3.14159274101257324f * _S831 * _S833 * _S836 * _S836, 1.17549435082228751e-38f);
}

fn trowbridgeReitz( alpha_5 : f32,  n_dot_h_0 : f32) -> f32
{
    var _S837 : f32 = alpha_5 * alpha_5;
    var _S838 : f32 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S837 * n_dot_h_0 * n_dot_h_0;
    return _S837 / max(3.14159274101257324f * _S838 * _S838, 1.17549435082228751e-38f);
}

fn vndfPDF( v_6 : vec3<f32>,  h_3 : vec3<f32>,  n_i_6 : vec3<f32>,  n_i_dot_v_1 : f32,  alpha_6 : f32,  frame_4 : AnisotropicFrame,  v_dot_h_3 : f32) -> f32
{
    var _S839 : f32 = dot(n_i_6, h_3);
    var _S840 : bool = (frame_4.alphas.x) > 0.0f;
    var _S841 : bool;
    if(_S840)
    {
        var _S842 : vec3<f32> = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        var _S843 : f32 = anisotropicG1(_S842, frame_4.alphas);
        var _S844 : vec3<f32> = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        var _S845 : f32 = anisotropicD(_S844, frame_4.alphas);
        var _S846 : f32 = _S843 * _S845;
        var _S847 : f32 = _S846 * v_dot_h_3 / n_i_dot_v_1;
        var _S848 : bool = v_dot_h_3 > 0.0f;
        if(_S848)
        {
            _S841 = _S839 > 0.0f;
        }
        else
        {
            _S841 = false;
        }
        if(_S841)
        {
            _S841 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S841 = false;
        }
        var _S849 : f32 = select(0.0f, _S847, _S841);
        return _S849;
    }
    var _S850 : f32 = smithG1(alpha_6, n_i_dot_v_1);
    var _S851 : f32 = _S850 * v_dot_h_3;
    var _S852 : f32 = trowbridgeReitz(alpha_6, _S839);
    var _S853 : f32 = _S851 * _S852 / n_i_dot_v_1;
    var _S854 : bool = alpha_6 > 0.0f;
    if(_S854)
    {
        _S841 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S841 = false;
    }
    if(_S841)
    {
        _S841 = _S839 > 0.0f;
    }
    else
    {
        _S841 = false;
    }
    if(_S841)
    {
        _S841 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S841 = false;
    }
    var _S855 : f32 = select(0.0f, _S853, _S841);
    return _S855;
}

fn refractPDF( l_dot_h_0 : f32,  pdf_h_0 : f32,  w_5 : Weights,  eta_i_4 : f32,  eta_o_3 : f32) -> f32
{
    var _S856 : f32 = eta_i_4 * w_5.v_dot_h + eta_o_3 * l_dot_h_0;
    var _S857 : f32 = w_5.p_refract * pdf_h_0 * eta_o_3 * eta_o_3 * abs(l_dot_h_0) / (_S856 * _S856);
    var _S858 : bool = eta_i_4 != eta_o_3;
    var _S859 : bool;
    if(_S858)
    {
        _S859 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S859 = false;
    }
    var _S860 : f32 = select(0.0f, _S857, _S859);
    return _S860;
}

fn refractBSDF( G1_l_3 : f32,  material_17 : Material,  w_6 : Weights) -> vec3<f32>
{
    var _S861 : bool = (material_17.ior) == 1.0f;
    var _S862 : f32 = select(G1_l_3, 1.0f, _S861);
    return w_6.refract_weight * vec3<f32>(_S862) * sqrt(material_17.albedo) / vec3<f32>(w_6.p_refract);
}

fn reflectPDF( pdf_h_1 : f32,  w_7 : Weights) -> f32
{
    var _S863 : f32 = w_7.p_reflect * pdf_h_1 / (4.0f * w_7.v_dot_h);
    var _S864 : bool = pdf_h_1 > 0.0f;
    var _S865 : f32 = select(0.0f, _S863, _S864);
    return _S865;
}

fn reflectBSDF( G1_l_4 : f32,  w_8 : Weights) -> vec3<f32>
{
    var _S866 : vec3<f32> = vec3<f32>(0.0f);
    var _S867 : vec3<f32> = vec3<f32>((w_8.reflect_weight * G1_l_4)) * w_8.F / vec3<f32>(w_8.p_reflect);
    var _S868 : bool = (w_8.p_reflect) > 0.0f;
    var _S869 : vec3<f32> = select(_S866, _S867, _S868);
    return _S869;
}

fn sheenVelvetPDF( n_i_dot_l_1 : f32,  n_i_dot_v_2 : f32,  w_9 : Weights) -> f32
{
    var _S870 : f32 = w_9.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    var _S871 : bool = n_i_dot_l_1 > 0.0f;
    var _S872 : bool;
    if(_S871)
    {
        _S872 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S872 = false;
    }
    var _S873 : f32 = select(0.0f, _S870, _S872);
    return _S873;
}

fn sheenVelvetBSDF( l_2 : vec3<f32>,  v_7 : vec3<f32>,  h_4 : vec3<f32>,  n_i_7 : vec3<f32>,  material_18 : Material,  w_10 : Weights) -> vec3<f32>
{
    var _S874 : f32 = dot(n_i_7, h_4);
    var _S875 : f32 = max(dot(n_i_7, l_2), 0.0f);
    var _S876 : f32 = max(dot(n_i_7, v_7), 0.0f);
    var _S877 : bool = (material_18.velvet) > 0.0f;
    var f_3 : f32;
    if(_S877)
    {
        var _S878 : f32 = max(material_18.sheen_roughness, 0.00999999977648258f);
        var _S879 : f32 = _S878 * _S878;
        var _S880 : f32 = max(1.0f - _S874 * _S874, 0.0000152587890625f);
        var _S881 : f32 = exp(- _S874 * _S874 / (_S880 * _S879)) / (3.14159274101257324f * _S879 * _S880 * _S880) * min(1.0f, 2.0f * _S874 * min(_S875, _S876) / max(abs(dot(h_4, v_7)), 0.0000152587890625f)) / max(4.0f * _S875 * _S876, 0.0000152587890625f);
        f_3 = _S881;
    }
    else
    {
        var _S882 : f32 = 1.0f / max(material_18.sheen_roughness, 0.05000000074505806f);
        var _S883 : f32 = (2.0f + _S882) * pow(max(1.0f - _S874 * _S874, 0.0f), 0.5f * _S882) * 0.5f * 0.31830987334251404f / max(4.0f * (_S875 + _S876 - _S875 * _S876), 0.0000152587890625f);
        f_3 = _S883;
    }
    return w_10.sheen * vec3<f32>((f_3 * _S875 * 2.0f * 3.14159274101257324f / w_10.p_sheen_velvet));
}

fn coatPDF( v_8 : vec3<f32>,  coat_h_3 : vec3<f32>,  coat_frame_4 : CoatFrame,  w_11 : Weights) -> f32
{
    var _S884 : bool = !((coat_frame_4.alpha) > 0.0f);
    if(_S884)
    {
        return 0.0f;
    }
    var _S885 : f32 = dot(coat_frame_4.normal, v_8);
    var _S886 : f32 = smithG1(coat_frame_4.alpha, _S885);
    var _S887 : f32 = trowbridgeReitz(coat_frame_4.alpha, dot(coat_frame_4.normal, coat_h_3));
    return w_11.p_coat * (_S886 * _S887 / (4.0f * _S885));
}

fn coatBSDF( w_12 : Weights) -> vec3<f32>
{
    return w_12.coat / vec3<f32>(w_12.p_coat);
}

fn BSDF( in_dir_4 : vec3<f32>,  out_dir_1 : vec3<f32>,  n_7 : vec3<f32>,  material_19 : Material,  eta_i_5 : f32,  eta_o_4 : f32,  refracted_4 : bool,  facets_0 : Facets,  throughputs_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_0 : ptr<function, array<f32, i32(6)>>)
{
    var _S888 : vec3<f32> = ((-(in_dir_4)));
    var _S889 : f32 = dot(n_7, _S888);
    var _S890 : f32 = (sign((_S889)));
    var _S891 : vec3<f32> = n_7 * vec3<f32>(_S890);
    var _S892 : f32 = dot(_S891, out_dir_1);
    var _S893 : f32 = material_19.roughness;
    var _S894 : f32 = _S893 * _S893;
    var _S895 : AnisotropicFrame = anisotropicFrame(material_19, _S891);
    var _S896 : SheenProfile = sheenProfile(_S888, _S891, material_19);
    var _S897 : CoatFrame = coatFrame(material_19, _S891);
    var _S898 : vec3<f32> = coatSeries(_S897, material_19);
    var _S899 : f32 = rgb_to_greyscale(material_19.translucent);
    var _S900 : bool = _S899 > 0.0f;
    var _S901 : bool = (dot(n_7, out_dir_1) * _S889) < 0.0f;
    var _S902 : vec3<f32> = facets_0.coat_h;
    var _S903 : bool = (dot(_S902, _S902)) > 0.0f;
    var _S904 : bool;
    if(_S900)
    {
        _S904 = _S901;
    }
    else
    {
        _S904 = false;
    }
    var _S905 : bool = _S904 == refracted_4;
    var _S906 : bool = !refracted_4;
    if(_S906)
    {
        _S904 = _S903;
    }
    else
    {
        _S904 = false;
    }
    var _S907 : vec3<f32> = vec3<f32>(0.0f);
    var ggx_n_1 : vec3<f32>;
    if(refracted_4)
    {
        var _S908 : vec3<f32> = ((-(vec3<f32>(eta_i_5) * _S888 + vec3<f32>(eta_o_4) * out_dir_1)));
        var _S909 : vec3<f32> = (normalize((_S908)));
        var _S910 : f32 = (sign((dot(_S909, _S891))));
        var _S911 : vec3<f32> = _S909 * vec3<f32>(_S910);
        ggx_n_1 = _S911;
    }
    else
    {
        var _S912 : vec3<f32> = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S912;
    }
    var _S913 : vec3<f32> = select(_S907, ggx_n_1, _S904);
    var _S914 : Weights = lobeWeights(in_dir_4, _S888, _S891, facets_0.h, facets_0.coat_h, ggx_n_1, _S913, _S895, _S896, _S897, _S898, material_19, eta_i_5, eta_o_4);
    var _S915 : array<vec3<f32>, i32(6)> = array<vec3<f32>, i32(6)>(_S907, _S907, _S907, _S907, _S907, _S907);
    (*throughputs_0)[i32(0)] = _S907;
    (*throughputs_0)[i32(1)] = _S907;
    (*throughputs_0)[i32(2)] = _S907;
    (*throughputs_0)[i32(3)] = _S907;
    (*throughputs_0)[i32(4)] = _S907;
    (*throughputs_0)[i32(5)] = _S907;
    var _S916 : array<f32, i32(6)> = array<f32, i32(6)>(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    (*pdfs_0)[i32(0)] = 0.0f;
    (*pdfs_0)[i32(1)] = 0.0f;
    (*pdfs_0)[i32(2)] = 0.0f;
    (*pdfs_0)[i32(3)] = 0.0f;
    (*pdfs_0)[i32(4)] = 0.0f;
    (*pdfs_0)[i32(5)] = 0.0f;
    var _S917 : bool;
    if(_S905)
    {
        _S917 = (_S914.p_diffuse) > 0.0f;
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        var _S918 : f32 = diffusePDF(_S892, abs(_S889), material_19, _S914);
        (*pdfs_0)[i32(0)] = _S918;
        var _S919 : vec3<f32> = diffuseBSDF(out_dir_1, _S891, material_19, _S914);
        (*throughputs_0)[i32(0)] = _S919;
    }
    var _S920 : f32 = select(_S914.p_reflect, _S914.p_refract, refracted_4);
    var _S921 : bool = _S920 > 0.0f;
    if(_S921)
    {
        var _S922 : f32 = vndfPDF(_S888, ggx_n_1, _S891, abs(_S889), _S894, _S895, _S914.v_dot_h);
        if(refracted_4)
        {
            var _S923 : f32 = refractPDF(dot(out_dir_1, ggx_n_1), _S922, _S914, eta_i_5, eta_o_4);
            (*pdfs_0)[i32(1)] = _S923;
            var _S924 : f32 = maskingG1(out_dir_1, _S891, -1.0f, _S894, _S895);
            var _S925 : vec3<f32> = refractBSDF(_S924, material_19, _S914);
            (*throughputs_0)[i32(1)] = _S925;
        }
        else
        {
            var _S926 : f32 = reflectPDF(_S922, _S914);
            (*pdfs_0)[i32(2)] = _S926;
            var _S927 : f32 = maskingG1(out_dir_1, _S891, 1.0f, _S894, _S895);
            var _S928 : vec3<f32> = reflectBSDF(_S927, _S914);
            (*throughputs_0)[i32(2)] = _S928;
        }
    }
    if(_S906)
    {
        _S917 = (_S914.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        var _S929 : f32 = sheenVelvetPDF(_S892, abs(_S889), _S914);
        (*pdfs_0)[i32(3)] = _S929;
        var _S930 : vec3<f32> = sheenVelvetBSDF(out_dir_1, _S888, ggx_n_1, _S891, material_19, _S914);
        (*throughputs_0)[i32(3)] = _S930;
    }
    if(_S904)
    {
        _S904 = (_S914.p_coat) > 0.0f;
    }
    else
    {
        _S904 = false;
    }
    if(_S904)
    {
        var _S931 : f32 = coatPDF(_S888, _S913, _S897, _S914);
        (*pdfs_0)[i32(5)] = _S931;
        var _S932 : vec3<f32> = coatBSDF(_S914);
        (*throughputs_0)[i32(5)] = _S932;
    }
    return;
}

fn lightBSDF_0( in_dir_5 : vec3<f32>,  light_0 : TreeSample,  smooth_n_5 : vec3<f32>,  geometry_n_2 : vec3<f32>,  material_20 : Material,  eta_i_6 : f32,  eta_o_5 : f32,  competing_0 : bool,  facets_1 : Facets) -> vec3<f32>
{
    var _S933 : bool = (dot(geometry_n_2, (vec3<f32>(0) - in_dir_5)) * dot(geometry_n_2, light_0.dir)) <= 0.0f;
    var throughputs_1 : array<vec3<f32>, i32(6)>;
    var pdfs_1 : array<f32, i32(6)>;
    BSDF(in_dir_5, light_0.dir, smooth_n_5, material_20, eta_i_6, eta_o_5, _S933, facets_1, &(throughputs_1), &(pdfs_1));
    var _S934 : bool;
    if(competing_0)
    {
        _S934 = (light_0.density) != 0.0f;
    }
    else
    {
        _S934 = false;
    }
    var _S935 : vec3<f32> = vec3<f32>(0.0f);
    var i_0 : u32 = u32(0);
    var f_4 : vec3<f32> = _S935;
    loop
    {
        if(i_0 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S936 : bool = (pdfs_1[i_0]) > 0.0f;
        if(_S936)
        {
            var f_5 : vec3<f32>;
            if(_S934)
            {
                var _S937 : f32 = pdfs_1[i_0] / light_0.density;
                var f_6 : vec3<f32> = f_4 + throughputs_1[i_0] * vec3<f32>(pdfs_1[i_0]) / vec3<f32>((light_0.density * (1.0f + _S937 * _S937)));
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
    var _S938 : vec3<f32> = f_4 * light_0.radiance;
    var _S939 : vec3<f32> = _S938 * vec3<f32>(light_0.density);
    var _S940 : vec3<f32> = select(_S938, _S939, _S934);
    return _S940;
}

fn skyFrame_0( dir_4 : vec3<f32>) -> vec3<f32>
{
    var _S941 : vec3<f32> = vec3<f32>(- dir_4.x, dir_4.z, dir_4.y);
    var _S942 : bool = ((false));
    var _S943 : vec3<f32> = select(dir_4, _S941, _S942);
    return _S943;
}

fn environmentPdf_0( dir_5 : vec3<f32>) -> f32
{
    var _S944 : vec2<u32> = (textureDimensions(environment_cdf));
    var _S945 : vec2<u32> = _S944 - vec2<u32>(u32(1), u32(0));
    var _S946 : vec3<f32> = skyFrame_0(dir_5);
    var _S947 : vec2<f32> = vec2<f32>(atan2(- _S946.z, - _S946.x) / 6.28318548202514648f + 0.5f, acos(clamp(_S946.y, -1.0f, 1.0f)) / 3.14159274101257324f);
    var _S948 : vec2<u32> = min(vec2<u32>(_S947 * vec2<f32>(_S945)), _S945 - vec2<u32>(u32(1)));
    var _S949 : vec4<f32> = (textureLoad(environment_cdf, (_S948), 0));
    var _S950 : f32 = _S949.y;
    var _S951 : u32 = _S945.x;
    var _S952 : vec4<f32> = (textureLoad(environment_cdf, (vec2<u32>(_S951, _S948.y)), 0));
    var _S953 : f32 = _S950 * _S952.y;
    return _S953 * f32(_S951 * _S945.y) / (19.73921012878417969f * length(_S946.xz));
}

fn wrongSide_0( is_inside_0 : bool,  refracted_5 : bool,  dir_6 : vec3<f32>,  geometry_n_3 : vec3<f32>) -> bool
{
    return (is_inside_0 == refracted_5) != ((dot(dir_6, geometry_n_3)) > 0.0f);
}

fn skyLobes_0( in_dir_6 : vec3<f32>,  dir_7 : vec3<f32>,  surface_1 : Surface,  material_21 : Material,  eta_0 : vec2<f32>,  is_inside_1 : bool,  facets_2 : Facets,  pdf_2 : f32,  terms_0 : ptr<function, array<vec3<f32>, i32(6)>>,  pdfs_2 : ptr<function, array<f32, i32(6)>>) -> vec3<f32>
{
    var _S954 : bool = wrongSide_0(is_inside_1, false, dir_7, surface_1.geometry_n);
    BSDF(in_dir_6, dir_7, surface_1.smooth_n, material_21, eta_0.x, eta_0.y, _S954, facets_2, &((*terms_0)), &((*pdfs_2)));
    var _S955 : vec3<f32> = vec3<f32>(0.0f);
    var i_2 : u32 = u32(0);
    var f_8 : vec3<f32> = _S955;
    loop
    {
        if(i_2 < u32(6))
        {
        }
        else
        {
            break;
        }
        var _S956 : bool = ((*pdfs_2)[i_2]) > 0.0f;
        if(_S956)
        {
            var _S957 : vec3<f32> = (*terms_0)[i_2] * vec3<f32>((*pdfs_2)[i_2]) / vec3<f32>(((*pdfs_2)[i_2] + pdf_2));
            (*terms_0)[i_2] = _S957;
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
    var _S958 : vec3<f32> = skyLobes_0(in_dir_7, dir_8, surface_2, material_22, eta_1, is_inside_2, facets_3, pdf_3, &(terms_1), &(pdfs_3));
    return _S958;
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
    var _S959 : u32 = count_0 - u32(1);
    var low_1 : u32 = u32(0);
    var high_1 : u32 = _S959;
    loop
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        var _S960 : u32 = (low_1 + high_1) / u32(2);
        var _S961 : vec4<f32> = (textureLoad(environment_cdf, (start_4 + step_0 * vec2<u32>(_S960)), 0));
        var _S962 : bool = (_S961.x) > u_1;
        if(_S962)
        {
            high_1 = _S960;
        }
        else
        {
            var _S963 : u32 = _S960 + u32(1);
            low_1 = _S963;
        }
    }
    return low_1;
}

fn SkySample_x24init_0( dir_9 : vec3<f32>,  radiance_2 : vec3<f32>,  color_2 : vec3<f32>,  random_state_6 : u32) -> SkySample
{
    var _S964 : SkySample;
    _S964.dir = dir_9;
    _S964.radiance = radiance_2;
    _S964.color = color_2;
    _S964.random_state = random_state_6;
    return _S964;
}

fn skyRadiance_0( origin_6 : vec3<f32>,  surface_3 : Surface,  is_inside_3 : bool,  dir_10 : vec3<f32>) -> vec3<f32>
{
    var _S965 : bool = wrongSide_0(is_inside_3, false, dir_10, surface_3.geometry_n);
    var _S966 : bool = is_inside_3 != _S965;
    var _S967 : vec3<f32> = (vec3<f32>(0) - surface_3.smooth_n);
    var _S968 : vec3<f32> = select(surface_3.smooth_n, _S967, _S966);
    var _S969 : Ray = Ray_x24init_0(origin_6 + vec3<f32>(surface_3.geometry_offset) * _S968, dir_10);
    var _S970 : vec3<f32> = (env_map_sample((dir_10)));
    var _S971 : vec3<f32> = (shadowTransmittance((_S969), (4.294967296e+09f)));
    return _S970 * _S971;
}

fn sampleSky_0( ray_1 : Ray,  surface_4 : Surface,  wavelength_7 : f32,  eta_2 : vec2<f32>,  is_inside_4 : bool,  init_random_state_1 : u32,  facets_4 : Facets) -> SkySample
{
    var _S972 : vec2<u32> = (textureDimensions(environment_cdf));
    const _S973 : vec2<u32> = vec2<u32>(u32(1), u32(0));
    var _S974 : vec2<u32> = _S972 - _S973;
    var _S975 : vec2<f32> = drawPair(init_random_state_1, u32(6));
    var _S976 : vec2<f32> = drawPair(init_random_state_1, u32(7));
    var _S977 : u32 = _S974.x;
    var _S978 : u32 = searchCDF_0(vec2<u32>(_S977, u32(0)), vec2<u32>(u32(0), u32(1)), _S974.y, _S975.x);
    var _S979 : u32 = searchCDF_0(vec2<u32>(u32(0), _S978), _S973, _S977, _S975.y);
    var _S980 : vec2<f32> = (vec2<f32>(f32(_S979), f32(_S978)) + _S976) / vec2<f32>(_S974) * vec2<f32>(6.28318548202514648f, 3.14159274101257324f);
    var _S981 : f32 = _S980.y;
    var _S982 : f32 = sin(_S981);
    var _S983 : f32 = _S980.x;
    var _S984 : vec3<f32> = skyFrame_0(vec3<f32>(_S982 * cos(_S983), cos(_S981), _S982 * sin(_S983)));
    var _S985 : f32 = environmentPdf_0(_S984);
    var _S986 : bool = !(_S985 > 0.0f);
    if(_S986)
    {
        var _S987 : vec3<f32> = vec3<f32>(0.0f);
        return SkySample_x24init_0(_S984, _S987, _S987, init_random_state_1);
    }
    var _S988 : Material = pathMaterial(surface_4.material, wavelength_7);
    var terms_2 : array<vec3<f32>, i32(6)>;
    var pdfs_4 : array<f32, i32(6)>;
    var _S989 : vec3<f32> = skyLobes_0(ray_1.unit_direction, _S984, surface_4, _S988, eta_2, is_inside_4, facets_4, _S985, &(terms_2), &(pdfs_4));
    var _S990 : vec3<f32> = vec3<f32>(0.0f);
    var _S991 : bool = (all((_S989 == _S990)));
    if(_S991)
    {
        return SkySample_x24init_0(_S984, _S990, _S990, init_random_state_1);
    }
    var _S992 : vec3<f32> = skyRadiance_0(ray_1.origin, surface_4, is_inside_4, _S984);
    return SkySample_x24init_0(_S984, _S992, _S989 * _S992, init_random_state_1);
}

fn safeDivide( a_5 : vec3<f32>,  b_3 : vec3<f32>) -> vec3<f32>
{
    var _S993 : vec3<f32> = a_5 / b_3;
    var _S994 : vec3<f32> = vec3<f32>(0.0f);
    var _S995 : vec3<bool> = b_3 == _S994;
    var _S996 : vec3<f32> = select(_S993, _S994, _S995);
    return _S996;
}

fn withEnd( r_4 : Reservoir,  end_type_0 : u32,  end_0 : u32,  f_10 : vec3<f32>) -> Reservoir
{
    var candidate_0 : Reservoir = r_4;
    var _S997 : u32 = (insertBits((r_4.path), (end_0), (u32(0)), (u32(5))));
    var _S998 : u32 = (insertBits((_S997), (end_type_0), (u32(12)), (u32(3))));
    candidate_0.path = _S998;
    candidate_0.f = f_10;
    return candidate_0;
}

fn resamplingTarget( f_11 : vec3<f32>) -> f32
{
    var _S999 : f32 = rgb_to_greyscale(abs(f_11));
    return _S999;
}

fn offer( sel_0 : ptr<function, Selection>,  candidate_1 : Reservoir,  weight_1 : vec3<f32>)
{
    var _S1000 : f32 = resamplingTarget(weight_1);
    var _S1001 : bool = _S1000 > 0.0f;
    var _S1002 : bool;
    if(_S1001)
    {
        _S1002 = _S1000 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1002 = false;
    }
    var _S1003 : bool = !_S1002;
    if(_S1003)
    {
        return;
    }
    var _S1004 : f32 = (*sel_0).w_sum + _S1000;
    (*sel_0).w_sum = _S1004;
    var _S1005 : vec3<f32> = (*sel_0).color + weight_1;
    (*sel_0).color = _S1005;
    var _S1006 : Random = pcg((*sel_0).random_state);
    (*sel_0).random_state = _S1006.state;
    var _S1007 : bool = (_S1006.value * (*sel_0).w_sum) <= _S1000;
    if(_S1007)
    {
        (*sel_0).r = candidate_1;
    }
    return;
}

fn environmentMapped_0() -> bool
{
    var _S1008 : vec2<u32> = (uniforms_uint.environment_map_size);
    return (all((_S1008 > vec2<u32>(u32(1)))));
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
    var _S1009 : SampleBSDF;
    _S1009.unit_direction = unit_direction_1;
    _S1009.throughput = throughput_0;
    _S1009.random_state = random_state_7;
    _S1009.refracted = refracted_6;
    _S1009.lobe = lobe_1;
    _S1009.pdf = pdf_4;
    return _S1009;
}

fn sheenVelvetSample( v_9 : vec3<f32>,  n_i_8 : vec3<f32>,  n_i_dot_v_3 : f32,  material_23 : Material,  w_13 : Weights,  random_state_8 : u32) -> SampleBSDF
{
    var _S1010 : vec2<f32> = drawPair(random_state_8, u32(3));
    var _S1011 : f32 = _S1010.x;
    var _S1012 : f32 = sqrt(max(0.0f, 1.0f - _S1011 * _S1011));
    var _S1013 : f32 = 6.28318548202514648f * _S1010.y;
    var _S1014 : vec3<f32> = tangentToWorld(vec3<f32>(_S1012 * cos(_S1013), _S1011, _S1012 * sin(_S1013)), n_i_8);
    var _S1015 : vec3<f32> = (normalize((_S1014 + v_9)));
    var _S1016 : vec3<f32> = sheenVelvetBSDF(_S1014, v_9, _S1015, n_i_8, material_23, w_13);
    var _S1017 : f32 = sheenVelvetPDF(_S1011, n_i_dot_v_3, w_13);
    return SampleBSDF_x24init_0(_S1014, _S1016, random_state_8, false, u32(4), _S1017);
}

fn coatSample( in_dir_8 : vec3<f32>,  v_10 : vec3<f32>,  coat_h_4 : vec3<f32>,  coat_frame_5 : CoatFrame,  w_14 : Weights,  random_state_9 : u32) -> SampleBSDF
{
    var _S1018 : vec3<f32> = (normalize((reflect(in_dir_8, coat_h_4))));
    var _S1019 : vec3<f32> = coatBSDF(w_14);
    var _S1020 : f32 = coatPDF(v_10, coat_h_4, coat_frame_5, w_14);
    return SampleBSDF_x24init_0(_S1018, _S1019, random_state_9, false, u32(5), _S1020);
}

fn sampleCosWeightedHemisphere( random_1_0 : f32,  random_2_0 : f32) -> vec3<f32>
{
    var _S1021 : f32 = sqrt(random_1_0);
    var _S1022 : f32 = 6.28318548202514648f * random_2_0;
    var _S1023 : f32 = _S1021 * cos(_S1022);
    var _S1024 : f32 = _S1021 * sin(_S1022);
    var _S1025 : f32 = sqrt(max(0.0f, 1.0f - _S1023 * _S1023 - _S1024 * _S1024));
    return vec3<f32>(_S1023, _S1025, _S1024);
}

fn diffuseSample( u_2 : f32,  n_i_9 : vec3<f32>,  n_i_dot_v_4 : f32,  material_24 : Material,  w_15 : Weights,  random_state_10 : u32) -> SampleBSDF
{
    var _S1026 : vec2<f32> = drawPair(random_state_10, u32(3));
    var _S1027 : vec3<f32> = sampleCosWeightedHemisphere(_S1026.x, _S1026.y);
    var _S1028 : bool = u_2 < (w_15.p_diffuse * w_15.translucent_share);
    var _S1029 : f32 = _S1027.y;
    var _S1030 : f32 = - _S1029;
    var _S1031 : f32 = select(_S1029, _S1030, _S1028);
    var _S1032 : vec3<f32> = tangentToWorld(vec3<f32>(_S1027.x, _S1031, _S1027.z), n_i_9);
    var _S1033 : vec3<f32> = diffuseBSDF(_S1032, n_i_9, material_24, w_15);
    var _S1034 : f32 = diffusePDF(_S1031, n_i_dot_v_4, material_24, w_15);
    return SampleBSDF_x24init_0(_S1032, _S1033, random_state_10, _S1028, u32(0), _S1034);
}

fn refractSample( ggx_n_2 : vec3<f32>,  n_i_10 : vec3<f32>,  alpha_7 : f32,  frame_5 : AnisotropicFrame,  material_25 : Material,  w_16 : Weights,  pdf_h_2 : f32,  eta_i_7 : f32,  eta_o_6 : f32,  random_state_11 : u32) -> SampleBSDF
{
    var _S1035 : f32 = maskingG1(w_16.refracted, n_i_10, -1.0f, alpha_7, frame_5);
    var _S1036 : vec3<f32> = refractBSDF(_S1035, material_25, w_16);
    var _S1037 : f32 = refractPDF(dot(w_16.refracted, ggx_n_2), pdf_h_2, w_16, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_16.refracted, _S1036, random_state_11, true, u32(1), _S1037);
}

fn reflectSample( in_dir_9 : vec3<f32>,  ggx_n_3 : vec3<f32>,  n_i_11 : vec3<f32>,  alpha_8 : f32,  frame_6 : AnisotropicFrame,  w_17 : Weights,  pdf_h_3 : f32,  random_state_12 : u32) -> SampleBSDF
{
    var _S1038 : vec3<f32> = (normalize((reflect(in_dir_9, ggx_n_3))));
    var _S1039 : f32 = maskingG1(_S1038, n_i_11, 1.0f, alpha_8, frame_6);
    var _S1040 : vec3<f32> = reflectBSDF(_S1039, w_17);
    var _S1041 : f32 = reflectPDF(pdf_h_3, w_17);
    return SampleBSDF_x24init_0(_S1038, _S1040, random_state_12, false, u32(2), _S1041);
}

fn sampleBSDF( in_dir_10 : vec3<f32>,  n_8 : vec3<f32>,  material_26 : Material,  eta_i_8 : f32,  eta_o_7 : f32,  facets_5 : Facets,  random_init_0 : u32,  screen_space_0 : vec2<f32>) -> SampleBSDF
{
    var _S1042 : vec3<f32> = ((-(in_dir_10)));
    var _S1043 : f32 = dot(n_8, _S1042);
    var _S1044 : f32 = (sign((_S1043)));
    var n_i_12 : vec3<f32> = n_8 * vec3<f32>(_S1044);
    var _S1045 : f32 = abs(_S1043);
    var _S1046 : f32 = material_26.roughness;
    var _S1047 : f32 = _S1046 * _S1046;
    var _S1048 : AnisotropicFrame = anisotropicFrame(material_26, n_i_12);
    var _S1049 : SheenProfile = sheenProfile(_S1042, n_i_12, material_26);
    var _S1050 : CoatFrame = coatFrame(material_26, n_i_12);
    var _S1051 : vec3<f32> = coatSeries(_S1050, material_26);
    var _S1052 : Weights = lobeWeights(in_dir_10, _S1042, n_i_12, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1048, _S1049, _S1050, _S1051, material_26, eta_i_8, eta_o_7);
    var _S1053 : Random = draw(random_init_0, u32(2));
    var _S1054 : bool = (_S1053.value) < (_S1052.p_sheen_velvet);
    if(_S1054)
    {
        var _S1055 : SampleBSDF = sheenVelvetSample(_S1042, n_i_12, _S1045, material_26, _S1052, _S1053.state);
        return _S1055;
    }
    var _S1056 : f32 = _S1053.value - _S1052.p_sheen_velvet;
    var _S1057 : bool = _S1056 < (_S1052.p_coat);
    if(_S1057)
    {
        var _S1058 : SampleBSDF = coatSample(in_dir_10, _S1042, facets_5.coat_h, _S1050, _S1052, _S1053.state);
        return _S1058;
    }
    var _S1059 : f32 = _S1056 - _S1052.p_coat;
    var _S1060 : bool = _S1059 < (_S1052.p_diffuse);
    if(_S1060)
    {
        var _S1061 : SampleBSDF = diffuseSample(_S1059, n_i_12, _S1045, material_26, _S1052, _S1053.state);
        return _S1061;
    }
    var _S1062 : f32 = vndfPDF(_S1042, facets_5.h, n_i_12, _S1045, _S1047, _S1048, _S1052.v_dot_h);
    var _S1063 : bool = _S1059 < (_S1052.p_diffuse + _S1052.p_refract);
    if(_S1063)
    {
        var _S1064 : SampleBSDF = refractSample(facets_5.h, n_i_12, _S1047, _S1048, material_26, _S1052, _S1062, eta_i_8, eta_o_7, _S1053.state);
        return _S1064;
    }
    var _S1065 : SampleBSDF = reflectSample(in_dir_10, facets_5.h, n_i_12, _S1047, _S1048, _S1052, _S1062, _S1053.state);
    return _S1065;
}

fn refractedHalf( in_dir_11 : vec3<f32>,  out_dir_2 : vec3<f32>,  n_9 : vec3<f32>,  eta_i_9 : f32,  eta_o_8 : f32) -> vec3<f32>
{
    var _S1066 : vec3<f32> = ((-(in_dir_11)));
    var _S1067 : vec3<f32> = ((-(vec3<f32>(eta_i_9) * _S1066 + vec3<f32>(eta_o_8) * out_dir_2)));
    var _S1068 : vec3<f32> = (normalize((_S1067)));
    var _S1069 : f32 = (sign((dot(n_9, _S1066))));
    var _S1070 : f32 = (sign((dot(_S1067, n_9 * vec3<f32>(_S1069)))));
    return _S1068 * vec3<f32>(_S1070);
}

fn escapeWeight_0( pdf_5 : f32,  dir_11 : vec3<f32>) -> f32
{
    var _S1071 : bool = pdf_5 <= 0.0f;
    var _S1072 : bool;
    if(_S1071)
    {
        _S1072 = true;
    }
    else
    {
        var _S1073 : bool = environmentMapped_0();
        _S1072 = !_S1073;
    }
    if(_S1072)
    {
        return 1.0f;
    }
    var _S1074 : f32 = environmentPdf_0(dir_11);
    return pdf_5 / (pdf_5 + _S1074);
}

fn survivalProbability( throughput_1 : vec3<f32>,  density_1 : f32) -> f32
{
    var _S1075 : vec3<f32> = throughput_1 / vec3<f32>(density_1);
    return clamp(max(_S1075.x, max(_S1075.y, _S1075.z)), 0.0f, 1.0f);
}

fn environment_0( dir_12 : vec3<f32>) -> vec3<f32>
{
    var _S1076 : vec2<u32> = (uniforms_uint.environment_map_size);
    var _S1077 : bool = (all((_S1076 > vec2<u32>(u32(1)))));
    if(_S1077)
    {
        var _S1078 : vec3<f32> = (env_map_sample((dir_12)));
        return _S1078;
    }
    var _S1079 : vec3<f32> = (uniforms_float.ambient);
    return _S1079;
}

fn escape_0( r_5 : Reservoir,  replay_0 : bool,  stop_0 : u32,  rc_1 : u32,  end_1 : u32,  end_type_1 : u32,  scale_1 : f32,  strata_0 : u32,  chain_0 : Reservoir,  chain_throughput_0 : vec3<f32>,  b_4 : u32,  ray_2 : Ray,  throughput_2 : vec3<f32>,  density_2 : f32,  prev_0 : Vertex,  nee_vertex_0 : NEEVertex,  sky_pdf_0 : f32,  spectral_weight_0 : vec3<f32>,  wavelength_8 : f32,  sel_1 : ptr<function, Selection>) -> Shift
{
    var _S1080 : Shift = Shift_x24init_0(vec3<f32>(0.0f), 0.0f);
    var _S1081 : bool = !nee_vertex_0.none;
    var _S1082 : f32 = select(0.0f, sky_pdf_0, _S1081);
    var _S1083 : f32 = escapeWeight_0(_S1082, ray_2.unit_direction);
    var _S1084 : vec3<f32> = environment_0(ray_2.unit_direction);
    var _S1085 : vec3<f32> = pathColor(throughput_2 * _S1084, spectral_weight_0, wavelength_8);
    if(replay_0)
    {
        var _S1086 : bool = b_4 == stop_0;
        var _S1087 : bool;
        if(_S1086)
        {
            _S1087 = rc_1 == u32(3);
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            return Shift_x24init_0(_S1085 * vec3<f32>(_S1083) / vec3<f32>(r_5.jac), density_2 / r_5.jac);
        }
        var _S1088 : bool = rc_1 == u32(0);
        if(_S1088)
        {
            _S1087 = end_type_1 == u32(3);
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            _S1087 = b_4 == end_1;
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            _S1087 = !prev_0.rough;
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            return Shift_x24init_0(_S1085 * vec3<f32>(_S1083), 1.0f);
        }
        return _S1080;
    }
    var candidate_2 : Reservoir = chain_0;
    var _S1089 : u32 = (extractBits((chain_0.path), (u32(10)), (u32(2))));
    var _S1090 : bool = _S1089 == u32(1);
    if(_S1090)
    {
        var _S1091 : u32 = (extractBits((chain_0.path), (u32(5)), (u32(5))));
        var _S1092 : bool = _S1091 == b_4;
        var _S1093 : f32 = select(_S1083, 1.0f, _S1092);
        var _S1094 : vec3<f32> = safeDivide(_S1085 * vec3<f32>(_S1093), chain_throughput_0);
        candidate_2.radiance = _S1094;
    }
    else
    {
        if(prev_0.rough)
        {
            var _S1095 : u32 = (insertBits((strata_0), (b_4 + u32(1)), (u32(5)), (u32(5))));
            var _S1096 : u32 = (insertBits((_S1095), (u32(3)), (u32(10)), (u32(2))));
            var _S1097 : u32 = (insertBits((_S1096), (prev_0.lobe), (u32(15)), (u32(3))));
            var _S1098 : u32 = select(u32(0), u32(1), prev_0.inside);
            var _S1099 : u32 = (insertBits((_S1097), (_S1098), (u32(22)), (u32(1))));
            candidate_2.path = _S1099;
            candidate_2.jac = prev_0.pdf;
            candidate_2.dir = ray_2.unit_direction;
        }
    }
    var _S1100 : vec3<f32> = _S1085 * vec3<f32>(_S1083);
    var _S1101 : Reservoir = withEnd(candidate_2, u32(3), b_4, _S1100);
    offer(&((*sel_1)), _S1101, _S1100 * vec3<f32>(scale_1) / vec3<f32>(density_2));
    return _S1080;
}

fn walk_0( dom_3 : Domain,  r_6 : Reservoir,  replay_1 : bool,  scale_2 : f32,  sel_2 : ptr<function, Selection>) -> Shift
{
    var _S1102 : vec3<f32> = vec3<f32>(0.0f);
    var _S1103 : Shift = Shift_x24init_0(_S1102, 0.0f);
    var _S1104 : u32 = (extractBits((r_6.path), (u32(0)), (u32(5))));
    var _S1105 : u32 = (extractBits((r_6.path), (u32(5)), (u32(5))));
    var _S1106 : u32 = (extractBits((r_6.path), (u32(10)), (u32(2))));
    var _S1107 : u32 = (extractBits((r_6.path), (u32(12)), (u32(3))));
    var is_inside_5 : bool;
    if(replay_1)
    {
        var _S1108 : bool = _S1107 == u32(4);
        var _S1109 : u32 = select(u32(0), u32(1), _S1108);
        var _S1110 : u32 = _S1104 + _S1109;
        var _S1111 : u32 = (uniforms_uint.max_bounces);
        var _S1112 : bool = _S1107 == u32(1);
        if(_S1112)
        {
            is_inside_5 = true;
        }
        else
        {
            is_inside_5 = _S1107 == u32(2);
        }
        var _S1113 : u32 = select(u32(0), u32(1), is_inside_5);
        is_inside_5 = _S1110 > (_S1111 + _S1113);
    }
    else
    {
        is_inside_5 = false;
    }
    if(is_inside_5)
    {
        return _S1103;
    }
    var _S1114 : u32 = _S1105 - u32(1);
    var _S1115 : bool = _S1107 == u32(3);
    var _S1116 : u32 = select(u32(0), u32(1), _S1115);
    var _S1117 : u32 = _S1104 + _S1116;
    var _S1118 : bool = _S1106 == u32(0);
    var _S1119 : u32 = select(_S1114, _S1117, _S1118);
    var _S1120 : Hit = Hit_x24init_0((bitcast<vec2<f32>>((r_6.rc.zw))), r_6.rc.x, r_6.rc.y, u32(0), 0.0f);
    var _S1121 : vec3<f32> = (normalize((dom_3.x1 - dom_3.x0)));
    var _S1122 : Ray = Ray_x24init_0(dom_3.x1, _S1121);
    var ray_3 : Ray = _S1122;
    var hit_2 : Hit = dom_3.hit;
    var _S1123 : vec3<f32> = vec3<f32>(1.0f);
    var _S1124 : NEEVertex = NEEVertex_x24init_0(true, 0.0f, _S1102, _S1102, _S1102);
    var nee_vertex_1 : NEEVertex = _S1124;
    var _S1125 : Vertex = Vertex_x24init_0(false, u32(0), 0.0f, 0.0f, false);
    var prev_1 : Vertex = _S1125;
    var _S1126 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1102, 0.0f, vec4<u32>(u32(0)), _S1102, _S1102);
    var chain_1 : Reservoir = _S1126;
    chain_1.seed = r_6.seed;
    var _S1127 : u32 = (extractBits((r_6.path), (u32(24)), (u32(8))));
    var _S1128 : u32 = (insertBits((u32(0)), (_S1127), (u32(24)), (u32(8))));
    chain_1.path = _S1128;
    is_inside_5 = false;
    var wavelength_9 : f32 = 0.0f;
    var threshold_0 : f32 = 0.0f;
    var spectral_weight_1 : vec3<f32> = _S1123;
    var chain_throughput_1 : vec3<f32> = _S1102;
    var reconnection_0 : vec3<f32> = _S1102;
    var b_5 : u32 = u32(0);
    var throughput_3 : vec3<f32> = _S1123;
    var scatter_in_0 : vec3<f32> = _S1102;
    var extinction_in_0 : vec3<f32> = _S1102;
    var density_3 : f32 = 1.0f;
    var sky_pdf_1 : f32 = 0.0f;
    loop
    {
        var _S1129 : bool = ((true));
        var _S1130 : bool;
        if(_S1129)
        {
            _S1130 = (hit_2.is_point_light) == u32(1);
        }
        else
        {
            _S1130 = false;
        }
        var _S1131 : bool;
        if(replay_1)
        {
            _S1131 = _S1106 == u32(1);
        }
        else
        {
            _S1131 = false;
        }
        var _S1132 : bool;
        if(_S1131)
        {
            _S1132 = b_5 == _S1105;
        }
        else
        {
            _S1132 = false;
        }
        var _S1133 : bool;
        if(_S1132)
        {
            var _S1134 : bool = (hit_2.instance_index) != (_S1120.instance_index);
            if(_S1134)
            {
                _S1133 = true;
            }
            else
            {
                _S1133 = (hit_2.triangle_index) != (_S1120.triangle_index);
            }
        }
        else
        {
            _S1133 = false;
        }
        if(_S1133)
        {
            return _S1103;
        }
        var _S1135 : Surface = Surface_x24init_0(_S1102, _S1102, 0.0f, Material_x24init_0(_S1102, _S1102, 0.0f, 0.0f, 0.0f, 0.0f, _S1102, _S1123, 1.0f, _S1102, _S1102, 0.5f, 0.0f, 0.0f, _S1102, 0.0f, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1123, _S1102), false, u32(0));
        var _S1136 : bool = !_S1130;
        var scatter_0 : bool;
        var geometry_density_0 : f32;
        var front_n_0 : vec3<f32>;
        var throughput_4 : vec3<f32>;
        var surface_5 : Surface;
        if(_S1136)
        {
            var _S1137 : u32 = noiseAddress(r_6.seed, b_5);
            var _S1138 : Surface = (surfaceAt((hit_2), (ray_3.origin), (_S1137)));
            var surface_6 : Surface = facingRay_0(_S1138, ray_3.unit_direction);
            if(is_inside_5)
            {
                var _S1139 : f32 = hit_2.distance;
                var _S1140 : f32 = upsample(surface_6.material.absorption, wavelength_9);
                var _S1141 : vec3<f32> = vec3<f32>(_S1140);
                var _S1142 : bool = wavelength_9 > 0.0f;
                var _S1143 : vec3<f32> = select(surface_6.material.absorption, _S1141, _S1142);
                var _S1144 : vec3<f32> = beerLambert(_S1139, _S1143);
                var _S1145 : vec3<f32> = throughput_3 * _S1144;
                front_n_0 = _S1145;
            }
            else
            {
                front_n_0 = throughput_3;
            }
            var _S1146 : bool = !surface_6.skip;
            var geometry_density_1 : f32 = abs(dot(surface_6.geometry_n, ray_3.unit_direction)) / (hit_2.distance * hit_2.distance);
            var _S1147 : bool = b_5 == u32(0);
            if(_S1147)
            {
                var _S1148 : f32 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1148;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            var _S1149 : vec3<f32> = front_n_0;
            var _S1150 : f32 = geometry_density_0;
            scatter_0 = _S1146;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1150;
            front_n_0 = _S1138.smooth_n;
            surface_5 = surface_6;
            throughput_4 = _S1149;
        }
        else
        {
            scatter_0 = false;
            geometry_density_0 = 0.0f;
            front_n_0 = _S1102;
            surface_5 = _S1135;
            throughput_4 = throughput_3;
        }
        var _S1151 : bool;
        if(scatter_0)
        {
            _S1151 = prev_1.rough;
        }
        else
        {
            _S1151 = false;
        }
        var _S1152 : bool;
        if(_S1151)
        {
            _S1152 = (prev_1.pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1152 = false;
        }
        var _S1153 : Surface = surface_5;
        var _S1154 : f32 = dot(surface_5.smooth_n, (vec3<f32>(0) - ray_3.unit_direction));
        var _S1155 : bool = ((true));
        var _S1156 : bool;
        if(_S1155)
        {
            _S1156 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1156 = false;
        }
        var _S1157 : bool;
        if(_S1156)
        {
            _S1157 = scatter_0;
        }
        else
        {
            _S1157 = false;
        }
        var _S1158 : bool;
        if(_S1157)
        {
            var _S1159 : bool = dispersive(surface_5.material);
            _S1158 = _S1159;
        }
        else
        {
            _S1158 = false;
        }
        var throughput_5 : vec3<f32>;
        if(_S1158)
        {
            var _S1160 : u32 = stream(r_6.seed, u32(512));
            var _S1161 : Random = pcg(_S1160);
            var _S1162 : u32 = (extractBits((r_6.path), (u32(25)), (u32(7))));
            var _S1163 : f32 = (f32(_S1162) + _S1161.value) / 128.0f;
            var _S1164 : u32 = (extractBits((r_6.path), (u32(24)), (u32(1))));
            var _S1165 : bool = _S1164 == u32(1);
            var _S1166 : f32 = select(_S1161.value, _S1163, _S1165);
            var _S1167 : vec2<f32> = sampleWavelength(_S1166);
            var wavelength_10 : f32 = _S1167.x;
            var _S1168 : vec3<f32> = wavelengthWeights(wavelength_10);
            var _S1169 : vec3<f32> = _S1168 / vec3<f32>(_S1167.y);
            var _S1170 : f32 = upsample(throughput_4, wavelength_10);
            var _S1171 : vec3<f32> = vec3<f32>(_S1170);
            var _S1172 : f32 = upsample(scatter_in_0, wavelength_10);
            var _S1173 : vec3<f32> = vec3<f32>(_S1172);
            var _S1174 : f32 = upsample(extinction_in_0, wavelength_10);
            var _S1175 : vec3<f32> = vec3<f32>(_S1174);
            wavelength_9 = wavelength_10;
            spectral_weight_1 = _S1169;
            throughput_5 = _S1171;
            scatter_in_0 = _S1173;
            extinction_in_0 = _S1175;
        }
        else
        {
            throughput_5 = throughput_4;
        }
        var _S1176 : Material = pathMaterial(surface_5.material, wavelength_9);
        var _S1177 : bool = isTranslucent_0(_S1176);
        var _S1178 : vec2<f32> = wavelengthEta(_S1176, _S1154, wavelength_9);
        var _S1179 : Surface = surface_5;
        var facets_6 : Facets = drawFacets(ray_3.unit_direction, _S1153.smooth_n, _S1176, surface_5.random_state);
        var _S1180 : bool;
        if(scatter_0)
        {
            var _S1181 : u32 = (uniforms_uint.max_bounces);
            _S1180 = b_5 <= _S1181;
        }
        else
        {
            _S1180 = false;
        }
        var _S1182 : bool;
        if(_S1180)
        {
            var _S1183 : bool = neeDecision(_S1176, _S1154, _S1178.x, _S1178.y);
            _S1182 = _S1183;
        }
        else
        {
            _S1182 = false;
        }
        var _S1184 : vec3<f32> = emitted_0(_S1176.emissive, ray_3.unit_direction, front_n_0);
        var emission_0 : vec3<f32>;
        if(_S1130)
        {
            var _S1185 : u32 = arrivalLobe_0(b_5, prev_1.lobe);
            var _S1186 : vec3<f32> = (calculatePointLightContrib((hit_2.instance_index)));
            emission_0 = _S1186;
        }
        else
        {
            emission_0 = _S1184;
        }
        var _S1187 : bool = !replay_1;
        var _S1188 : bool;
        if(_S1187)
        {
            _S1188 = true;
        }
        else
        {
            _S1188 = b_5 >= _S1119;
        }
        var _S1189 : bool;
        if(_S1188)
        {
            var _S1190 : f32 = rgb_to_greyscale(emission_0);
            _S1189 = _S1190 > 0.0f;
        }
        else
        {
            _S1189 = false;
        }
        var emission_1 : vec3<f32>;
        if(_S1189)
        {
            var _S1191 : f32 = emissionWeight_0(nee_vertex_1, hit_2, ray_3.origin);
            var emission_2 : vec3<f32> = emission_0 * vec3<f32>(_S1191);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        var _S1192 : bool;
        if(replay_1)
        {
            _S1192 = _S1106 == u32(1);
        }
        else
        {
            _S1192 = false;
        }
        var _S1193 : bool;
        if(_S1192)
        {
            _S1193 = b_5 > _S1105;
        }
        else
        {
            _S1193 = false;
        }
        var _S1194 : bool;
        if(_S1193)
        {
            _S1194 = b_5 == _S1104;
        }
        else
        {
            _S1194 = false;
        }
        var _S1195 : bool;
        if(_S1194)
        {
            var _S1196 : bool = _S1107 == u32(1);
            if(_S1196)
            {
                _S1195 = true;
            }
            else
            {
                _S1195 = _S1107 == u32(2);
            }
        }
        else
        {
            _S1195 = false;
        }
        if(_S1195)
        {
            var _S1197 : bool = _S1130 != (_S1107 == u32(2));
            if(_S1197)
            {
                return _S1103;
            }
            var _S1198 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1198 / vec3<f32>(r_6.jac), density_3 / r_6.jac);
        }
        var _S1199 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
        var _S1200 : bool = _S1199 == u32(1);
        var here_0 : Reservoir = chain_1;
        var _S1201 : u32 = (insertBits((_S1128), (b_5), (u32(5)), (u32(5))));
        var _S1202 : u32 = (insertBits((_S1201), (u32(1)), (u32(10)), (u32(2))));
        var _S1203 : u32 = (insertBits((_S1202), (prev_1.lobe), (u32(15)), (u32(3))));
        var _S1204 : bool = prev_1.inside;
        var _S1205 : u32 = select(u32(0), u32(1), _S1204);
        var _S1206 : u32 = (insertBits((_S1203), (_S1205), (u32(22)), (u32(1))));
        here_0.path = _S1206;
        var _S1207 : u32 = here_0.path;
        var _S1208 : bool = wavelength_9 > 0.0f;
        var _S1209 : u32 = select(u32(0), u32(1), _S1208);
        var _S1210 : u32 = (insertBits((_S1207), (_S1209), (u32(23)), (u32(1))));
        here_0.path = _S1210;
        var _S1211 : f32 = prev_1.pdf * geometry_density_0;
        here_0.jac = _S1211;
        var _S1212 : vec4<u32> = vec4<u32>(hit_2.instance_index, hit_2.triangle_index, (bitcast<vec2<u32>>((hit_2.uv))));
        here_0.rc = _S1212;
        var _S1213 : bool;
        if(replay_1)
        {
            _S1213 = _S1106 == u32(1);
        }
        else
        {
            _S1213 = false;
        }
        var _S1214 : bool;
        if(_S1213)
        {
            _S1214 = b_5 == _S1105;
        }
        else
        {
            _S1214 = false;
        }
        var _S1215 : bool = b_5 == _S1119;
        var _S1216 : bool;
        if(_S1215)
        {
            var _S1217 : bool = !scatter_0;
            if(_S1217)
            {
                _S1216 = true;
            }
            else
            {
                var _S1218 : bool = _S1106 != u32(1);
                if(_S1218)
                {
                    _S1216 = _S1106 != u32(3);
                }
                else
                {
                    _S1216 = false;
                }
            }
        }
        else
        {
            _S1216 = false;
        }
        var _S1219 : bool;
        if(_S1216)
        {
            _S1219 = _S1106 == u32(2);
        }
        else
        {
            _S1219 = false;
        }
        var _S1220 : bool;
        if(_S1219)
        {
            _S1220 = !_S1152;
        }
        else
        {
            _S1220 = false;
        }
        var _S1221 : bool;
        if(_S1220)
        {
            _S1221 = _S1107 != u32(4);
        }
        else
        {
            _S1221 = false;
        }
        var _S1222 : bool = _S1105 == _S1104;
        var _S1223 : bool;
        if(_S1222)
        {
            _S1223 = _S1107 == u32(0);
        }
        else
        {
            _S1223 = false;
        }
        var _S1224 : bool;
        if(_S1223)
        {
            _S1224 = (hit_2.instance_index) == (_S1120.instance_index);
        }
        else
        {
            _S1224 = false;
        }
        var _S1225 : bool;
        if(_S1224)
        {
            _S1225 = (hit_2.triangle_index) == (_S1120.triangle_index);
        }
        else
        {
            _S1225 = false;
        }
        var _S1226 : bool;
        if(_S1225)
        {
            _S1226 = _S1152;
        }
        else
        {
            _S1226 = false;
        }
        var _S1227 : bool = select(_S1221, _S1226, _S1214);
        var _S1228 : bool;
        if(_S1182)
        {
            _S1228 = select(scatter_0, _S1227, replay_1);
        }
        else
        {
            _S1228 = false;
        }
        var _S1229 : TreeSample = TreeSample_x24init_0(_S1102, _S1102, 0.0f, u32(0));
        var lit_0 : vec3<f32>;
        var light_1 : TreeSample;
        if(_S1228)
        {
            var _S1230 : Surface = surface_5;
            var _S1231 : u32 = noiseAddress(r_6.seed, b_5);
            var _S1232 : TreeSample = sampleLightTree_0(ray_3.origin, _S1153.smooth_n, surface_5.geometry_n, surface_5.geometry_offset, _S1177, _S1231);
            var _S1233 : bool = (any(((_S1232.radiance) != _S1102)));
            if(_S1233)
            {
                var _S1234 : f32 = _S1178.x;
                var _S1235 : f32 = _S1178.y;
                var _S1236 : u32 = (uniforms_uint.max_bounces);
                var _S1237 : vec3<f32> = lightBSDF_0(ray_3.unit_direction, _S1232, _S1153.smooth_n, _S1230.geometry_n, _S1176, _S1234, _S1235, b_5 < _S1236, facets_6);
                lit_0 = _S1237;
            }
            else
            {
                lit_0 = _S1102;
            }
            light_1 = _S1232;
        }
        else
        {
            light_1 = _S1229;
            lit_0 = _S1102;
        }
        var _S1238 : bool;
        var _S1239 : bool;
        var wrong_side_0 : bool;
        var refracted_7 : bool;
        var _S1240 : bool;
        var density_4 : f32;
        var throughput_6 : vec3<f32>;
        if(_S1214)
        {
            var _S1241 : bool = !_S1152;
            if(_S1241)
            {
                return _S1103;
            }
            var _S1242 : u32 = (extractBits((r_6.path), (u32(23)), (u32(1))));
            var _S1243 : bool = _S1208 != (_S1242 == u32(1));
            if(_S1243)
            {
                return _S1103;
            }
            var throughput_7 : vec3<f32> = throughput_5 * vec3<f32>(geometry_density_0);
            var density_5 : f32 = density_3 * geometry_density_0;
            if(_S1222)
            {
                _S1238 = _S1107 == u32(1);
            }
            else
            {
                _S1238 = false;
            }
            if(_S1238)
            {
                var _S1244 : vec3<f32> = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1244 / vec3<f32>(r_6.jac), density_5 / r_6.jac);
            }
            if(_S1222)
            {
                _S1239 = _S1107 == u32(0);
            }
            else
            {
                _S1239 = false;
            }
            if(_S1239)
            {
                var _S1245 : bool = !_S1182;
                if(_S1245)
                {
                    is_inside_5 = true;
                }
                else
                {
                    var _S1246 : f32 = rgb_to_greyscale(light_1.radiance);
                    is_inside_5 = !(_S1246 > 0.0f);
                }
                if(is_inside_5)
                {
                    return _S1103;
                }
                var _S1247 : vec3<f32> = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1247 / vec3<f32>(r_6.jac), density_5 / r_6.jac);
            }
            if(_S1222)
            {
                wrong_side_0 = _S1107 == u32(4);
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                var _S1248 : bool = !_S1182;
                if(_S1248)
                {
                    return _S1103;
                }
                var _S1249 : f32 = environmentPdf_0(r_6.dir);
                var _S1250 : vec3<f32> = skyBSDF(ray_3.unit_direction, r_6.dir, surface_5, _S1176, _S1178, is_inside_5, facets_6, _S1249);
                var _S1251 : vec3<f32> = pathColor(throughput_7 * _S1250 * r_6.radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1251 / vec3<f32>(r_6.jac), density_5 / r_6.jac);
            }
            var _S1252 : u32 = (extractBits((r_6.path), (u32(21)), (u32(1))));
            var _S1253 : bool = _S1182 != (_S1252 == u32(1));
            if(_S1253)
            {
                return _S1103;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1238 = _S1215;
            }
            else
            {
                _S1238 = false;
            }
            if(_S1238)
            {
                var _S1254 : bool = !scatter_0;
                if(_S1254)
                {
                    _S1239 = true;
                }
                else
                {
                    var _S1255 : bool = _S1106 != u32(1);
                    if(_S1255)
                    {
                        _S1239 = _S1106 != u32(3);
                    }
                    else
                    {
                        _S1239 = false;
                    }
                }
            }
            else
            {
                _S1239 = false;
            }
            if(_S1239)
            {
                var _S1256 : bool = _S1106 == u32(2);
                if(_S1256)
                {
                    _S1131 = _S1182;
                }
                else
                {
                    _S1131 = false;
                }
                if(_S1131)
                {
                    _S1131 = !_S1152;
                }
                else
                {
                    _S1131 = false;
                }
                if(_S1131)
                {
                    _S1131 = _S1107 == u32(4);
                }
                else
                {
                    _S1131 = false;
                }
                if(_S1131)
                {
                    var _S1257 : u32 = noiseAddress(r_6.seed, b_5);
                    var _S1258 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S1178, is_inside_5, _S1257, facets_6);
                    var _S1259 : vec3<f32> = pathColor(throughput_5 * _S1258.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1259, 1.0f);
                }
                if(_S1256)
                {
                    is_inside_5 = _S1182;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = !_S1152;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1260 : f32 = rgb_to_greyscale(light_1.radiance);
                    var _S1261 : bool = !(_S1260 > 0.0f);
                    if(_S1261)
                    {
                        return _S1103;
                    }
                    var _S1262 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1262, 1.0f);
                }
                if(_S1118)
                {
                    is_inside_5 = _S1107 == u32(2);
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    is_inside_5 = _S1130;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1263 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1263, 1.0f);
                }
                if(_S1118)
                {
                    is_inside_5 = _S1107 == u32(1);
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
                    is_inside_5 = !_S1152;
                }
                else
                {
                    is_inside_5 = false;
                }
                if(is_inside_5)
                {
                    var _S1264 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1264, 1.0f);
                }
                return _S1103;
            }
            else
            {
                if(_S1187)
                {
                    wrong_side_0 = scatter_0;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    var _S1265 : bool = b_5 > u32(0);
                    if(_S1265)
                    {
                        var candidate_3 : Reservoir = chain_1;
                        if(_S1200)
                        {
                            var _S1266 : vec3<f32> = safeDivide(throughput_5 * emission_1, chain_throughput_1);
                            candidate_3.radiance = _S1266;
                        }
                        else
                        {
                            if(_S1152)
                            {
                                candidate_3 = here_0;
                            }
                        }
                        var _S1267 : vec3<f32> = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_9);
                        var _S1268 : Reservoir = withEnd(candidate_3, u32(1), b_5, _S1267);
                        offer(&((*sel_2)), _S1268, _S1267 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S1182)
                    {
                        var _S1269 : vec3<f32> = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_9);
                        var candidate_4 : Reservoir = chain_1;
                        if(_S1200)
                        {
                            var _S1270 : vec3<f32> = safeDivide(_S1269, chain_throughput_1);
                            candidate_4.radiance = _S1270;
                        }
                        else
                        {
                            if(_S1152)
                            {
                                candidate_4 = here_0;
                                var _S1271 : u32 = (insertBits((candidate_4.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_4.path = _S1271;
                                candidate_4.dir = light_1.dir;
                                candidate_4.radiance = light_1.radiance;
                            }
                            else
                            {
                                var _S1272 : u32 = (insertBits((_S1128), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1273 : u32 = (insertBits((_S1272), (u32(2)), (u32(10)), (u32(2))));
                                candidate_4.path = _S1273;
                            }
                        }
                        var _S1274 : Reservoir = withEnd(candidate_4, u32(0), b_5, _S1269);
                        offer(&((*sel_2)), _S1274, _S1269 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                    if(_S1182)
                    {
                        var _S1275 : bool = environmentMapped_0();
                        refracted_7 = _S1275;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        var _S1276 : u32 = (uniforms_uint.max_bounces);
                        _S1240 = b_5 < _S1276;
                    }
                    else
                    {
                        _S1240 = false;
                    }
                    if(_S1240)
                    {
                        var _S1277 : u32 = noiseAddress(r_6.seed, b_5);
                        var _S1278 : SkySample = sampleSky_0(ray_3, surface_5, wavelength_9, _S1178, is_inside_5, _S1277, facets_6);
                        var _S1279 : vec3<f32> = pathColor(throughput_5 * _S1278.color, spectral_weight_1, wavelength_9);
                        var candidate_5 : Reservoir = chain_1;
                        if(_S1200)
                        {
                            var _S1280 : vec3<f32> = safeDivide(_S1279, chain_throughput_1);
                            candidate_5.radiance = _S1280;
                        }
                        else
                        {
                            if(_S1152)
                            {
                                candidate_5 = here_0;
                                var _S1281 : u32 = (insertBits((candidate_5.path), (u32(1)), (u32(21)), (u32(1))));
                                candidate_5.path = _S1281;
                                candidate_5.dir = _S1278.dir;
                                candidate_5.radiance = _S1278.radiance;
                            }
                            else
                            {
                                var _S1282 : u32 = (insertBits((_S1128), (b_5 + u32(1)), (u32(5)), (u32(5))));
                                var _S1283 : u32 = (insertBits((_S1282), (u32(2)), (u32(10)), (u32(2))));
                                candidate_5.path = _S1283;
                            }
                        }
                        var _S1284 : Reservoir = withEnd(candidate_5, u32(4), b_5, _S1279);
                        offer(&((*sel_2)), _S1284, _S1279 * vec3<f32>(scale_2) / vec3<f32>(density_3));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_3;
        }
        if(scatter_0)
        {
            var _S1285 : u32 = (uniforms_uint.max_bounces);
            _S1238 = b_5 <= _S1285;
        }
        else
        {
            _S1238 = false;
        }
        var _S1286 : bool;
        var _S1287 : bool;
        var _S1288 : bool;
        var straight_0 : bool;
        var _S1289 : bool;
        var _S1290 : bool;
        var _S1291 : bool;
        var _S1292 : bool;
        var density_6 : f32;
        var survival_probability_0 : f32;
        if(_S1238)
        {
            if(replay_1)
            {
                _S1239 = _S1215;
            }
            else
            {
                _S1239 = false;
            }
            var _S1293 : u32 = (extractBits((r_6.path), (u32(15)), (u32(3))));
            var _S1294 : u32 = (extractBits((r_6.path), (u32(18)), (u32(3))));
            var _S1295 : u32 = select(_S1293, _S1294, _S1214);
            var refracted_8 : bool = _S1295 == u32(1);
            var _S1296 : SampleBSDF = SampleBSDF_x24init_0(_S1102, _S1102, u32(0), false, u32(0), 0.0f);
            var lobe_2 : SampleBSDF = _S1296;
            var dir_13 : vec3<f32>;
            var reconnection_1 : vec3<f32>;
            var lobe_index_0 : u32;
            if(_S1239)
            {
                var _S1297 : u32 = (extractBits((r_6.path), (u32(22)), (u32(1))));
                var _S1298 : bool = is_inside_5 != (_S1297 == u32(1));
                if(_S1298)
                {
                    return _S1103;
                }
                var _S1299 : bool = _S1106 == u32(1);
                if(_S1299)
                {
                    var _S1300 : vec3<f32> = (hitPosition((_S1120)));
                    dir_13 = _S1300;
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
                    var _S1301 : bool = isTranslucent_0(_S1176);
                    if(_S1301)
                    {
                        wrong_side_0 = _S1295 == u32(0);
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1302 : vec3<f32> = dir_13 - ray_3.origin;
                        var _S1303 : vec3<f32> = select(r_6.dir, _S1302, _S1299);
                        refracted_7 = (dot(_S1153.smooth_n, _S1303) * _S1154) < 0.0f;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                }
                if(_S1299)
                {
                    var _S1304 : vec3<f32> = ray_3.origin;
                    var _S1305 : Surface = surface_5;
                    var _S1306 : vec3<f32> = (vec3<f32>(0) - _S1153.smooth_n);
                    var _S1307 : bool = is_inside_5 != refracted_7;
                    var _S1308 : vec3<f32> = select(_S1153.smooth_n, _S1306, _S1307);
                    var _S1309 : vec3<f32> = (normalize((dir_13 - (_S1304 + vec3<f32>(_S1305.geometry_offset) * _S1308))));
                    reconnection_1 = _S1309;
                }
                else
                {
                    reconnection_1 = r_6.dir;
                }
                var _S1310 : bool = wrongSide_0(is_inside_5, refracted_7, reconnection_1, surface_5.geometry_n);
                if(_S1310)
                {
                    return _S1103;
                }
                var _S1311 : vec3<f32> = dir_13;
                dir_13 = reconnection_1;
                lobe_index_0 = _S1295;
                wrong_side_0 = false;
                reconnection_1 = _S1311;
            }
            else
            {
                var _S1312 : bool = !_S1214;
                if(_S1312)
                {
                    var _S1313 : f32 = _S1178.x;
                    var _S1314 : f32 = _S1178.y;
                    var _S1315 : vec2<f32> = vec2<f32>(0.0f);
                    var _S1316 : SampleBSDF = sampleBSDF(ray_3.unit_direction, _S1153.smooth_n, _S1176, _S1313, _S1314, facets_6, _S1179.random_state, _S1315);
                    var bsdf_sampled_0 : SampleBSDF = _S1316;
                    var _S1317 : Surface = surface_5;
                    var wrong_side_1 : bool = wrongSide_0(is_inside_5, bsdf_sampled_0.refracted, bsdf_sampled_0.unit_direction, surface_5.geometry_n);
                    if(wrong_side_1)
                    {
                        wrong_side_0 = (_S1176.transmission) > 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        var _S1318 : Facets = drawFacets(bsdf_sampled_0.unit_direction, _S1317.geometry_n, _S1176, bsdf_sampled_0.random_state);
                        var _S1319 : SampleBSDF = sampleBSDF(bsdf_sampled_0.unit_direction, _S1317.geometry_n, _S1176, _S1313, _S1314, _S1318, bsdf_sampled_0.random_state, _S1315);
                        bsdf_sampled_0.unit_direction = _S1319.unit_direction;
                        bsdf_sampled_0.refracted = _S1319.refracted;
                        bsdf_sampled_0.throughput = _S1319.throughput;
                        bsdf_sampled_0.lobe = _S1319.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            var _S1320 : vec3<f32> = bsdf_sampled_0.unit_direction - vec3<f32>((2.0f * dot(bsdf_sampled_0.unit_direction, _S1317.geometry_n))) * _S1317.geometry_n;
                            bsdf_sampled_0.unit_direction = _S1320;
                        }
                    }
                    var _S1321 : u32 = bsdf_sampled_0.lobe;
                    var _S1322 : vec3<f32> = bsdf_sampled_0.unit_direction;
                    var _S1323 : bool = bsdf_sampled_0.refracted;
                    lobe_2 = bsdf_sampled_0;
                    var _S1324 : f32 = bsdf_sampled_0.pdf;
                    var _S1325 : f32 = select(_S1324, 0.0f, wrong_side_1);
                    lobe_2.pdf = _S1325;
                    dir_13 = _S1322;
                    lobe_index_0 = _S1321;
                    wrong_side_0 = wrong_side_1;
                    refracted_7 = _S1323;
                }
                else
                {
                    dir_13 = r_6.dir;
                    lobe_index_0 = _S1295;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                reconnection_1 = reconnection_0;
            }
            if(_S1239)
            {
                _S1240 = true;
            }
            else
            {
                _S1240 = _S1214;
            }
            var throughput_8 : vec3<f32>;
            var throughput_9 : vec3<f32>;
            if(_S1240)
            {
                var _S1326 : vec3<f32> = ray_3.unit_direction;
                var _S1327 : vec3<f32> = ((-(_S1326)));
                var _S1328 : f32 = (sign((_S1154)));
                var _S1329 : vec3<f32> = _S1153.smooth_n * vec3<f32>(_S1328);
                var _S1330 : f32 = dot(_S1329, dir_13);
                var _S1331 : f32 = _S1176.roughness;
                var _S1332 : f32 = _S1331 * _S1331;
                var _S1333 : AnisotropicFrame = anisotropicFrame(_S1176, _S1329);
                var _S1334 : SheenProfile = sheenProfile(_S1327, _S1329, _S1176);
                var _S1335 : CoatFrame = coatFrame(_S1176, _S1329);
                var _S1336 : vec3<f32> = coatSeries(_S1335, _S1176);
                var _S1337 : vec3<f32> = reflectedHalf(_S1326, dir_13);
                var _S1338 : bool = lobe_index_0 == u32(1);
                if(_S1338)
                {
                    var _S1339 : vec3<f32> = refractedHalf(_S1326, dir_13, _S1153.smooth_n, _S1178.x, _S1178.y);
                    throughput_8 = _S1339;
                }
                else
                {
                    throughput_8 = _S1337;
                }
                var _S1340 : vec3<f32> = facets_6.coat_h;
                var _S1341 : bool = (dot(_S1340, _S1340)) > 0.0f;
                var _S1342 : vec3<f32> = select(_S1102, _S1337, _S1341);
                var _S1343 : f32 = _S1178.x;
                var _S1344 : f32 = _S1178.y;
                var _S1345 : Weights = lobeWeights(_S1326, _S1327, _S1329, facets_6.h, facets_6.coat_h, throughput_8, _S1342, _S1333, _S1334, _S1335, _S1336, _S1176, _S1343, _S1344);
                switch(lobe_index_0)
                {
                case u32(0):
                    {
                        var _S1346 : f32 = diffusePDF(_S1330, abs(_S1154), _S1176, _S1345);
                        var _S1347 : vec3<f32> = diffuseBSDF(dir_13, _S1329, _S1176, _S1345);
                        density_6 = _S1346;
                        throughput_9 = _S1347;
                    }
                case u32(1):
                    {
                        var _S1348 : f32 = dot(dir_13, throughput_8);
                        var _S1349 : f32 = vndfPDF(_S1327, throughput_8, _S1329, abs(_S1154), _S1332, _S1333, _S1345.v_dot_h);
                        var _S1350 : f32 = refractPDF(_S1348, _S1349, _S1345, _S1343, _S1344);
                        var _S1351 : f32 = maskingG1(dir_13, _S1329, -1.0f, _S1332, _S1333);
                        var _S1352 : vec3<f32> = refractBSDF(_S1351, _S1176, _S1345);
                        density_6 = _S1350;
                        throughput_9 = _S1352;
                    }
                case u32(4):
                    {
                        var _S1353 : f32 = sheenVelvetPDF(_S1330, abs(_S1154), _S1345);
                        var _S1354 : vec3<f32> = sheenVelvetBSDF(dir_13, _S1327, _S1337, _S1329, _S1176, _S1345);
                        density_6 = _S1353;
                        throughput_9 = _S1354;
                    }
                case u32(5):
                    {
                        var _S1355 : f32 = coatPDF(_S1327, _S1342, _S1335, _S1345);
                        var _S1356 : vec3<f32> = coatBSDF(_S1345);
                        density_6 = _S1355;
                        throughput_9 = _S1356;
                    }
                default :
                    {
                        var _S1357 : f32 = vndfPDF(_S1327, throughput_8, _S1329, abs(_S1154), _S1332, _S1333, _S1345.v_dot_h);
                        var _S1358 : f32 = reflectPDF(_S1357, _S1345);
                        var _S1359 : f32 = maskingG1(dir_13, _S1329, 1.0f, _S1332, _S1333);
                        var _S1360 : vec3<f32> = reflectBSDF(_S1359, _S1345);
                        density_6 = _S1358;
                        throughput_9 = _S1360;
                    }
                }
                var _S1361 : bool = density_6 > 0.0f;
                if(_S1361)
                {
                    var _S1362 : SampleBSDF = SampleBSDF_x24init_0(dir_13, throughput_9, _S1179.random_state, _S1338, lobe_index_0, density_6);
                    lobe_2 = _S1362;
                }
            }
            var _S1363 : bool = lobe_index_0 == u32(0);
            if(_S1363)
            {
                _S1286 = true;
            }
            else
            {
                _S1286 = lobe_index_0 == u32(4);
            }
            if(_S1286)
            {
                _S1287 = true;
            }
            else
            {
                _S1287 = lobe_index_0 == u32(6);
            }
            var _S1364 : bool = lobe_index_0 == u32(5);
            var _S1365 : f32 = select(_S1176.roughness, _S1176.coat_roughness, _S1364);
            var _S1366 : bool = !_S1287;
            if(_S1366)
            {
                var _S1367 : bool = _S1365 == 0.0f;
                if(_S1367)
                {
                    _S1288 = true;
                }
                else
                {
                    var _S1368 : bool = lobe_index_0 == u32(1);
                    if(_S1368)
                    {
                        _S1288 = (_S1178.x) == (_S1178.y);
                    }
                    else
                    {
                        _S1288 = false;
                    }
                }
            }
            else
            {
                _S1288 = false;
            }
            var _S1369 : bool = lobe_index_0 == u32(1);
            if(_S1369)
            {
                straight_0 = (_S1176.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            var _S1370 : bool = isTranslucent_0(_S1176);
            if(_S1370)
            {
                _S1289 = _S1363;
            }
            else
            {
                _S1289 = false;
            }
            if(_S1289)
            {
                _S1290 = (dot(dir_13, surface_5.geometry_n)) < 0.0f;
            }
            else
            {
                _S1290 = false;
            }
            if(_S1182)
            {
                _S1291 = !_S1288;
            }
            else
            {
                _S1291 = false;
            }
            if(_S1291)
            {
                _S1292 = !wrong_side_0;
            }
            else
            {
                _S1292 = false;
            }
            var _S1371 : bool;
            if(_S1292)
            {
                var _S1372 : f32 = lobe_2.pdf;
                var _S1373 : vec3<f32> = ray_3.origin;
                var _S1374 : vec3<f32> = select(_S1153.smooth_n, _S1102, _S1177);
                var _S1375 : vec3<f32> = ray_3.origin;
                var _S1376 : Surface = surface_5;
                var _S1377 : vec3<f32> = (vec3<f32>(0) - _S1153.smooth_n);
                var _S1378 : vec3<f32> = select(_S1153.smooth_n, _S1377, _S1290);
                var _S1379 : NEEVertex = NEEVertex_x24init_0(false, _S1372, _S1373, _S1374, _S1375 + vec3<f32>(_S1376.geometry_offset) * _S1378);
                nee_vertex_1 = _S1379;
            }
            else
            {
                var _S1380 : bool = lobe_index_0 != u32(1);
                if(_S1380)
                {
                    _S1371 = true;
                }
                else
                {
                    _S1371 = (_S1178.x) != (_S1178.y);
                }
                if(_S1371)
                {
                    nee_vertex_1.none = true;
                }
            }
            var _S1381 : bool = (lobe_2.pdf) > 0.0f;
            if(_S1381)
            {
                if(_S1287)
                {
                    _S1371 = true;
                }
                else
                {
                    _S1371 = (lobe_2.pdf * prev_1.cos / (hit_2.distance * hit_2.distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1371 = false;
            }
            var _S1382 : bool = (lobe_2.pdf) > 0.0f;
            var _S1383 : bool;
            if(_S1382)
            {
                if(_S1287)
                {
                    _S1383 = true;
                }
                else
                {
                    _S1383 = _S1365 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1383 = false;
            }
            var _S1384 : bool;
            if(_S1214)
            {
                var _S1385 : bool = !_S1371;
                if(_S1385)
                {
                    return _S1103;
                }
                var _S1386 : bool = _S1107 != u32(1);
                if(_S1386)
                {
                    _S1384 = _S1107 != u32(2);
                }
                else
                {
                    _S1384 = false;
                }
                if(_S1384)
                {
                    if(_S1222)
                    {
                        is_inside_5 = _S1115;
                    }
                    else
                    {
                        is_inside_5 = false;
                    }
                    if(is_inside_5)
                    {
                        var _S1387 : f32 = lobe_2.pdf;
                        var _S1388 : f32 = select(0.0f, _S1387, _S1182);
                        var _S1389 : f32 = escapeWeight_0(_S1388, r_6.dir);
                        density_6 = _S1389;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf)) * r_6.radiance * vec3<f32>(density_6) / vec3<f32>(r_6.jac), density_4 * lobe_2.pdf / r_6.jac);
                }
                var _S1390 : vec3<f32> = throughput_6 * vec3<f32>(lobe_2.pdf);
                var _S1391 : f32 = density_4 * lobe_2.pdf;
                throughput_8 = _S1390;
                density_6 = _S1391;
            }
            else
            {
                throughput_8 = throughput_6;
                density_6 = density_4;
            }
            if(replay_1)
            {
                _S1384 = b_5 <= _S1119;
            }
            else
            {
                _S1384 = false;
            }
            var _S1392 : bool;
            if(_S1384)
            {
                _S1392 = _S1152;
            }
            else
            {
                _S1392 = false;
            }
            var _S1393 : bool;
            if(_S1392)
            {
                _S1393 = _S1371;
            }
            else
            {
                _S1393 = false;
            }
            var _S1394 : bool;
            if(_S1393)
            {
                _S1394 = true;
            }
            else
            {
                if(_S1239)
                {
                    _S1394 = !_S1383;
                }
                else
                {
                    _S1394 = false;
                }
            }
            if(_S1394)
            {
                return _S1103;
            }
            if(_S1239)
            {
                var _S1395 : vec3<f32> = throughput_8 * (lobe_2.throughput * vec3<f32>(lobe_2.pdf));
                var _S1396 : f32 = lobe_2.pdf;
                throughput_9 = _S1395;
                survival_probability_0 = _S1396;
            }
            else
            {
                var _S1397 : vec3<f32> = throughput_8 * max(lobe_2.throughput, _S1102);
                throughput_9 = _S1397;
                survival_probability_0 = density_6;
            }
            var _S1398 : bool;
            if(_S1187)
            {
                _S1398 = !_S1200;
            }
            else
            {
                _S1398 = false;
            }
            var _S1399 : bool;
            if(_S1398)
            {
                _S1399 = _S1152;
            }
            else
            {
                _S1399 = false;
            }
            var _S1400 : bool;
            if(_S1399)
            {
                _S1400 = _S1371;
            }
            else
            {
                _S1400 = false;
            }
            var chain_throughput_2 : vec3<f32>;
            if(_S1400)
            {
                chain_1 = here_0;
                var _S1401 : u32 = (insertBits((chain_1.path), (lobe_index_0), (u32(18)), (u32(3))));
                var _S1402 : u32 = select(u32(0), u32(1), _S1182);
                var _S1403 : u32 = (insertBits((_S1401), (_S1402), (u32(21)), (u32(1))));
                chain_1.path = _S1403;
                var _S1404 : f32 = chain_1.jac * lobe_2.pdf;
                chain_1.jac = _S1404;
                chain_1.dir = dir_13;
                chain_throughput_2 = throughput_9;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            var _S1405 : Vertex = Vertex_x24init_0(_S1383, lobe_index_0, lobe_2.pdf, abs(dot(surface_5.geometry_n, dir_13)), is_inside_5);
            prev_1 = _S1405;
            var _S1406 : f32 = lobe_2.pdf;
            var _S1407 : bool;
            if(_S1369)
            {
                _S1407 = (_S1178.x) == (_S1178.y);
            }
            else
            {
                _S1407 = false;
            }
            var _S1408 : f32 = select(_S1406, sky_pdf_1, _S1407);
            var _S1409 : bool;
            if(refracted_7)
            {
                _S1409 = !_S1290;
            }
            else
            {
                _S1409 = false;
            }
            var is_inside_6 : bool;
            if(_S1409)
            {
                var _S1410 : bool = !is_inside_5;
                is_inside_6 = _S1410;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            ray_3.unit_direction = dir_13;
            var _S1411 : Surface = surface_5;
            var _S1412 : f32 = select(_S1411.geometry_offset, 0.0f, straight_0);
            var _S1413 : vec3<f32> = (vec3<f32>(0) - _S1153.smooth_n);
            var _S1414 : bool = is_inside_6 != _S1290;
            var _S1415 : vec3<f32> = select(_S1153.smooth_n, _S1413, _S1414);
            var _S1416 : vec3<f32> = ray_3.origin + vec3<f32>(_S1412) * _S1415;
            ray_3.origin = _S1416;
            chain_throughput_1 = chain_throughput_2;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_6;
            throughput_3 = throughput_9;
            density_6 = survival_probability_0;
            sky_pdf_1 = _S1408;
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
        var _S1417 : u32 = (uniforms_uint.max_bounces);
        var _S1418 : bool = b_5 >= _S1417;
        if(_S1418)
        {
            if(_S1182)
            {
                _S1239 = true;
            }
            else
            {
                _S1239 = !scatter_0;
            }
            if(_S1239)
            {
                wrong_side_0 = true;
            }
            else
            {
                var _S1419 : u32 = (uniforms_uint.max_bounces);
                wrong_side_0 = b_5 > _S1419;
            }
            _S1239 = wrong_side_0;
        }
        else
        {
            _S1239 = false;
        }
        if(replay_1)
        {
            wrong_side_0 = _S1239;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1103;
        }
        if(_S1187)
        {
            if(_S1130)
            {
                var _S1420 : vec3<f32> = pathColor(throughput_3 * emission_1, spectral_weight_1, wavelength_9);
                var candidate_6 : Reservoir = chain_1;
                var _S1421 : u32 = (extractBits((chain_1.path), (u32(10)), (u32(2))));
                var _S1422 : bool = _S1421 == u32(1);
                if(_S1422)
                {
                    var _S1423 : vec3<f32> = safeDivide(_S1420, chain_throughput_1);
                    candidate_6.radiance = _S1423;
                }
                var _S1424 : Reservoir = withEnd(candidate_6, u32(2), b_5, _S1420);
                offer(&((*sel_2)), _S1424, _S1420 * vec3<f32>(scale_2) / vec3<f32>(density_6));
            }
            if(_S1130)
            {
                refracted_7 = true;
            }
            else
            {
                refracted_7 = scatter_0;
            }
            if(refracted_7)
            {
                var _S1425 : f32 = survivalProbability(abs(throughput_3), density_6);
                survival_probability_0 = _S1425;
            }
            else
            {
                survival_probability_0 = 1.0f;
            }
            if(_S1239)
            {
                _S1240 = true;
            }
            else
            {
                var _S1426 : bool = survival_probability_0 < 1.0f;
                if(_S1426)
                {
                    var _S1427 : u32 = noiseAddress(r_6.seed, b_5);
                    var _S1428 : Random = draw(_S1427, u32(8));
                    _S1240 = survival_probability_0 < (_S1428.value);
                }
                else
                {
                    _S1240 = false;
                }
            }
            if(_S1240)
            {
                break;
            }
            var _S1429 : f32 = density_6 * survival_probability_0;
            density_3 = _S1429;
        }
        else
        {
            density_3 = density_6;
        }
        var _S1430 : Ray = ray_3;
        var _S1431 : f32 = distance(reconnection_0, ray_3.origin) * 1.0010000467300415f;
        if(replay_1)
        {
            refracted_7 = _S1215;
        }
        else
        {
            refracted_7 = false;
        }
        if(refracted_7)
        {
            _S1240 = _S1106 == u32(1);
        }
        else
        {
            _S1240 = false;
        }
        var _S1432 : f32 = select(4.294967296e+09f, _S1431, _S1240);
        var _S1433 : Hit;
        if(straight_0)
        {
            _S1433 = hit_2;
        }
        else
        {
            _S1433 = Hit_x24init_0(vec2<f32>(0.0f), u32(4294967295), u32(0), u32(0), 0.0f);
        }
        var _S1434 : Hit = (traverseInstanceBVH((_S1430), (_S1136), (_S1432), (_S1433)));
        hit_2 = _S1434;
        if(replay_1)
        {
            _S1286 = _S1215;
        }
        else
        {
            _S1286 = false;
        }
        if(_S1286)
        {
            _S1287 = _S1106 == u32(1);
        }
        else
        {
            _S1287 = false;
        }
        if(_S1287)
        {
            _S1288 = (hit_2.instance_index) == (_S1120.instance_index);
        }
        else
        {
            _S1288 = false;
        }
        if(_S1288)
        {
            _S1289 = (hit_2.triangle_index) == (_S1120.triangle_index);
        }
        else
        {
            _S1289 = false;
        }
        if(_S1289)
        {
            hit_2.uv = _S1120.uv;
            var _S1435 : f32 = distance(reconnection_0, ray_3.origin);
            hit_2.distance = _S1435;
        }
        if(replay_1)
        {
            _S1290 = _S1215;
        }
        else
        {
            _S1290 = false;
        }
        if(_S1290)
        {
            _S1291 = _S1106 == u32(3);
        }
        else
        {
            _S1291 = false;
        }
        if(_S1291)
        {
            _S1292 = (hit_2.instance_index) != u32(4294967295);
        }
        else
        {
            _S1292 = false;
        }
        if(_S1292)
        {
            return _S1103;
        }
        var _S1436 : bool = (hit_2.instance_index) == u32(4294967295);
        if(_S1436)
        {
            var _S1437 : u32 = (uniforms_uint.max_bounces);
            var _S1438 : bool = b_5 >= _S1437;
            if(_S1438)
            {
                is_inside_5 = !straight_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                return _S1103;
            }
            var _S1439 : Shift = escape_0(r_6, replay_1, _S1119, _S1106, _S1104, _S1107, scale_2, _S1128, chain_1, chain_throughput_1, b_5, ray_3, throughput_3, density_3, prev_1, nee_vertex_1, sky_pdf_1, spectral_weight_1, wavelength_9, &((*sel_2)));
            return _S1439;
        }
        var _S1440 : Hit = hit_2;
        var _S1441 : u32 = (uniforms_uint.max_bounces);
        var _S1442 : bool = b_5 >= _S1441;
        var _S1443 : vec3<f32> = select(_S1102, _S1102, _S1442);
        var _S1444 : vec3<f32> = ray_3.origin + vec3<f32>(_S1440.distance) * ray_3.unit_direction;
        ray_3.origin = _S1444;
        var _S1445 : u32 = b_5 + u32(1);
        b_5 = _S1445;
    }
    return _S1103;
}

fn shift_0( dom_4 : Domain,  r_7 : Reservoir) -> Shift
{
    var _S1446 : vec3<f32> = vec3<f32>(0.0f);
    var _S1447 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1446, 0.0f, vec4<u32>(u32(0)), _S1446, _S1446), 0.0f, _S1446, u32(0), _S1446, false);
    var sel_3 : Selection = _S1447;
    var _S1448 : bool = (r_7.w) <= 0.0f;
    if(_S1448)
    {
        return Shift_x24init_0(_S1446, 0.0f);
    }
    var _S1449 : Shift = walk_0(dom_4, r_7, true, 0.0f, &(sel_3));
    return _S1449;
}

fn queuedShift_0( workgroup_id_0 : vec3<u32>,  local_invocation_index_2 : u32) -> u32
{
    var _S1450 : u32 = workgroup_id_0.y * u32(65535) + workgroup_id_0.x;
    var bin_3 : u32 = u32(0);
    var group_0 : u32 = _S1450;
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
        var _S1451 : u32 = (queued_shifts[(u32(3) + bin_3)]);
        var _S1452 : u32 = (_S1451 + u32(63)) / u32(64);
        var _S1453 : bool = group_0 < _S1452;
        if(_S1453)
        {
            var _S1454 : u32 = group_0 * u32(64) + local_invocation_index_2;
            var _S1455 : bool = _S1454 < _S1451;
            if(_S1455)
            {
                var _S1456 : u32 = (queued_shifts[(u32(83) + start_5 + _S1454)]);
                return _S1456;
            }
            return u32(4294967295);
        }
        var group_1 : u32 = group_0 - _S1452;
        var start_6 : u32 = start_5 + _S1451;
        var bin_4 : u32 = bin_3 + u32(1);
        bin_3 = bin_4;
        group_0 = group_1;
        start_5 = start_6;
    }
    return u32(4294967295);
}

fn passWalk_0( dom_5 : Domain,  r_8 : Reservoir,  replay_2 : bool,  scale_3 : f32,  sel_4 : ptr<function, Selection>) -> Shift
{
    var _S1457 : Shift = walk_0(dom_5, r_8, replay_2, scale_3, &((*sel_4)));
    return _S1457;
}

fn passShift_0( dom_6 : Domain,  r_9 : Reservoir) -> Shift
{
    var _S1458 : vec3<f32> = vec3<f32>(0.0f);
    var _S1459 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1458, 0.0f, vec4<u32>(u32(0)), _S1458, _S1458), 0.0f, _S1458, u32(0), _S1458, false);
    var sel_5 : Selection = _S1459;
    var _S1460 : bool = (r_9.w) <= 0.0f;
    if(_S1460)
    {
        return Shift_x24init_0(_S1458, 0.0f);
    }
    var _S1461 : Shift = passWalk_0(dom_6, r_9, true, 0.0f, &(sel_5));
    return _S1461;
}

fn temporalShiftAt_0( p_16 : vec2<i32>,  q_3 : vec2<i32>,  t_13 : u32) -> Shift
{
    var _S1462 : vec3<f32> = vec3<f32>(0.0f);
    var _S1463 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1462, _S1462, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1462, 0.0f, vec4<u32>(u32(0)), _S1462, _S1462));
    var job_4 : ShiftJob = _S1463;
    var _S1464 : bool = temporalJob_0(p_16, q_3, t_13, &(job_4), true);
    var _S1465 : bool = !_S1464;
    if(_S1465)
    {
        return Shift_x24init_0(_S1462, 0.0f);
    }
    var _S1466 : Shift = passShift_0(job_4.dom, job_4.r);
    return _S1466;
}

fn seedDomain_0( p_17 : vec2<i32>,  seed_5 : u32,  dom_7 : ptr<function, Domain>) -> bool
{
    return true;
}

var<workgroup> duplication_seeds_0 : array<u32, i32(576)>;

fn restir_duplicates_0( global_invocation_id_1 : vec3<u32>,  local_invocation_id_0 : vec3<u32>,  local_invocation_index_3 : u32)
{
    var _S1467 : vec2<u32> = global_invocation_id_1.xy;
    var _S1468 : vec2<i32> = vec2<i32>(_S1467 - local_invocation_id_0.xy) - vec2<i32>(i32(8));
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
        var _S1469 : u32 = previousSeed_0(_S1468 + vec2<i32>(i32(i_4 % u32(24)), i32(i_4 / u32(24))));
        duplication_seeds_0[i_4] = _S1469;
        var i_5 : u32 = i_4 + u32(64);
        i_4 = i_5;
    }
    workgroupBarrier();
    var _S1470 : u32 = local_invocation_id_0.y;
    var _S1471 : u32 = local_invocation_id_0.x;
    var _S1472 : u32 = duplication_seeds_0[(_S1470 + u32(8)) * u32(24) + _S1471 + u32(8)];
    var _S1473 : bool = _S1472 == u32(0);
    if(_S1473)
    {
        textureStore(duplication_out, (vec2<i32>(_S1467)), 0, (vec4<u32>(u32(0))));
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
            var _S1474 : bool = (duplication_seeds_0[(_S1470 + y_0) * u32(24) + _S1471 + x_1]) == _S1472;
            var _S1475 : u32 = select(u32(0), u32(1), _S1474);
            var count_2 : u32 = count_1 + _S1475;
            var x_2 : u32 = x_1 + u32(1);
            x_1 = x_2;
            count_1 = count_2;
        }
        var y_1 : u32 = y_0 + u32(1);
        y_0 = y_1;
    }
    var _S1476 : f32 = f32(count_1 - u32(1)) / 288.0f;
    textureStore(duplication_out, (vec2<i32>(_S1467)), 0, (vec4<u32>((bitcast<u32>((_S1476))), u32(0), u32(0), u32(0))));
    return;
}

fn restir_prepass_0( global_invocation_id_2 : vec3<u32>,  local_invocation_index_4 : u32)
{
    var _S1477 : vec2<i32> = vec2<i32>(global_invocation_id_2.xy);
    var _S1478 : array<u32, i32(3)>;
    spatialBins_0(_S1477, &(_S1478));
    var _S1479 : array<u32, i32(3)> = _S1478;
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
        var _S1480 : bool = (_S1479[t_14]) == u32(40);
        if(_S1480)
        {
            textureStore(shift_data_out, (_S1477), (t_14), (vec4<u32>(u32(0))));
        }
        var t_15 : u32 = t_14 + u32(1);
        t_14 = t_15;
    }
    queueShifts_0(_S1477, _S1479, global_invocation_id_2, local_invocation_index_4);
    return;
}

fn restir_count_0( global_invocation_id_3 : vec3<u32>,  local_invocation_index_5 : u32)
{
    var _S1481 : array<u32, i32(3)>;
    spatialBins_0(vec2<i32>(global_invocation_id_3.xy), &(_S1481));
    countShifts_0(_S1481, local_invocation_index_5);
    return;
}

fn restir_temporal_prepass_0( global_invocation_id_4 : vec3<u32>,  local_invocation_index_6 : u32)
{
    var _S1482 : vec2<i32> = vec2<i32>(global_invocation_id_4.xy);
    var _S1483 : array<u32, i32(3)>;
    temporalBins_0(_S1482, &(_S1483));
    var _S1484 : array<u32, i32(3)> = _S1483;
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
        var _S1485 : bool = (_S1484[t_16]) == u32(40);
        if(_S1485)
        {
            textureStore(temporal_shifts_out, (_S1482), (t_16), (vec4<u32>(u32(0))));
        }
        var t_17 : u32 = t_16 + u32(1);
        t_16 = t_17;
    }
    queueShifts_0(_S1482, _S1484, global_invocation_id_4, local_invocation_index_6);
    return;
}

fn restir_temporal_count_0( global_invocation_id_5 : vec3<u32>,  local_invocation_index_7 : u32)
{
    var _S1486 : vec2<i32> = vec2<i32>(global_invocation_id_5.xy);
    var _S1487 : array<u32, i32(3)>;
    temporalBins_0(_S1486, &(_S1487));
    countShifts_0(_S1487, local_invocation_index_7);
    return;
}

fn offerShifted( sel_6 : ptr<function, Selection>,  r_10 : Reservoir,  shifted_0 : Shift,  mis_0 : f32)
{
    var candidate_7 : Reservoir = r_10;
    var _S1488 : vec3<f32> = shifted_0.f / vec3<f32>(shifted_0.jac);
    candidate_7.f = _S1488;
    var _S1489 : f32 = r_10.jac * shifted_0.jac;
    candidate_7.jac = _S1489;
    offer(&((*sel_6)), candidate_7, vec3<f32>(mis_0) * shifted_0.f * vec3<f32>(r_10.w));
    return;
}

fn finalize( sel_7 : Selection,  c_3 : f32) -> Reservoir
{
    var r_11 : Reservoir = sel_7.r;
    var _S1490 : f32 = resamplingTarget(r_11.f);
    var _S1491 : f32 = sel_7.w_sum / _S1490;
    var _S1492 : bool = _S1490 > 0.0f;
    var _S1493 : f32 = select(0.0f, _S1491, _S1492);
    r_11.w = _S1493;
    r_11.c = c_3;
    return r_11;
}

fn restir_spatial_0( global_invocation_id_6 : vec3<u32>)
{
    var _S1494 : vec2<u32> = global_invocation_id_6.xy;
    var _S1495 : vec2<i32> = vec2<i32>(_S1494);
    var _S1496 : vec3<f32> = vec3<f32>(0.0f);
    var _S1497 : Domain = Domain_x24init_0(_S1496, _S1496, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_8 : Domain = _S1497;
    var _S1498 : bool = (currentDomain((_S1495), &(dom_8)));
    var _S1499 : bool = !_S1498;
    if(_S1499)
    {
        var _S1500 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1496, 0.0f, vec4<u32>(u32(0)), _S1496, _S1496);
        storeReservoir(reservoir_prev_out, (_S1495), (_S1500), (dom_8.hit));
        var _S1501 : vec2<f32> = vec2<f32>(_S1494);
        var _S1502 : vec2<u32> = (uniforms_uint.render_size);
        var _S1503 : vec2<f32> = _S1501 / vec2<f32>(_S1502.xy) * vec2<f32>(2.0f, -2.0f) + vec2<f32>(-1.0f, 1.0f);
        var _S1504 : vec3<f32> = vec3<f32>(_S1503, 1.0f);
        var _S1505 : mat3x3<f32> = (uniforms_float.inv_view_matrix);
        var _S1506 : vec3<f32> = (normalize(((((_S1505) * (_S1504))))));
        var _S1507 : vec3<f32> = environment_0(_S1506);
        textureStore(compute_out, (_S1495), (u32(0)), (vec4<f32>(_S1507, 1.0f)));
        var _S1508 : u32 = (uniforms_uint.is_temporal);
        var _S1509 : bool = _S1508 == u32(1);
        if(_S1509)
        {
            textureStore(compute_out, (_S1495), (u32(1)), (vec4<f32>(0.0f)));
        }
        return;
    }
    var _S1510 : Reservoir = (loadReservoir(reservoir_temp, (_S1495)));
    var partners_0 : array<vec2<i32>, i32(3)>;
    var t_18 : u32 = u32(0);
    var domains_0 : u32 = u32(0);
    var count_3 : f32 = 0.0f;
    var c_sum_0 : f32 = _S1510.c;
    loop
    {
        var _S1511 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1511)
        {
        }
        else
        {
            break;
        }
        var _S1512 : vec2<i32> = partner_0(_S1495, t_18);
        partners_0[t_18] = _S1512;
        var neighbor_0 : Domain = _S1497;
        var _S1513 : bool = (currentDomain((_S1512), &(neighbor_0)));
        if(_S1513)
        {
            var domains_1 : u32 = (domains_0 | (((u32(1) << (t_18)))));
            var count_4 : f32 = count_3 + 1.0f;
            var _S1514 : vec4<u32> = (textureLoad(reservoir_temp, (_S1512), (u32(0)), 0));
            var c_sum_1 : f32 = c_sum_0 + (bitcast<f32>((_S1514.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        var t_19 : u32 = t_18 + u32(1);
        t_18 = t_19;
    }
    var _S1515 : f32 = _S1510.c / max(count_3, 1.0f);
    var _S1516 : f32 = resamplingTarget(_S1510.f);
    var _S1517 : bool = count_3 == 0.0f;
    var _S1518 : f32 = select(0.0f, 1.0f, _S1517);
    var _S1519 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1496, 0.0f, vec4<u32>(u32(0)), _S1496, _S1496), 0.0f, _S1496, u32(0), _S1496, false);
    var sel_8 : Selection = _S1519;
    var _S1520 : u32 = (uniforms_uint.frame);
    var _S1521 : u32 = hash(_S1520);
    var _S1522 : u32 = global_invocation_id_6.x;
    var _S1523 : vec2<u32> = (uniforms_uint.render_size);
    var _S1524 : u32 = stream(_S1521, _S1522 + _S1523.x * global_invocation_id_6.y);
    var _S1525 : u32 = stream(_S1524, u32(195));
    sel_8.random_state = _S1525;
    t_18 = u32(0);
    var canonical_mis_0 : f32 = _S1518;
    loop
    {
        var _S1526 : u32 = (uniforms_uint.restir_neighbours);
        if(t_18 < _S1526)
        {
        }
        else
        {
            break;
        }
        var _S1527 : vec2<i32> = partners_0[t_18];
        var _S1528 : bool = ((((domains_0 >> (t_18))) & (u32(1)))) != u32(0);
        if(_S1528)
        {
            var _S1529 : Reservoir = (loadReservoir(reservoir_temp, (_S1527)));
            var _S1530 : vec4<u32> = (textureLoad(shift_data, (_S1527), (t_18), 0));
            var _S1531 : vec4<f32> = (bitcast<vec4<f32>>((_S1530)));
            var _S1532 : vec4<u32> = (textureLoad(shift_data, (_S1495), (t_18), 0));
            var _S1533 : vec4<f32> = (bitcast<vec4<f32>>((_S1532)));
            var _S1534 : f32 = (_S1529.c + _S1515) / c_sum_0;
            var _S1535 : bool = _S1516 > 0.0f;
            var canonical_mis_1 : f32;
            if(_S1535)
            {
                var _S1536 : f32 = _S1534 * _S1515 * _S1516;
                var _S1537 : f32 = _S1515 * _S1516;
                var _S1538 : f32 = resamplingTarget(_S1533.xyz);
                var canonical_mis_2 : f32 = canonical_mis_0 + _S1536 / (_S1537 + _S1529.c * _S1538);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            var _S1539 : f32 = resamplingTarget(_S1529.f);
            var _S1540 : vec3<f32> = _S1531.xyz;
            var _S1541 : Shift = Shift_x24init_0(_S1540, _S1531.w);
            var _S1542 : f32 = _S1534 * _S1529.c * _S1539;
            var _S1543 : f32 = _S1529.c * _S1539;
            var _S1544 : f32 = resamplingTarget(_S1540);
            offerShifted(&(sel_8), _S1529, _S1541, _S1542 / (_S1543 + _S1515 * _S1544));
            canonical_mis_0 = canonical_mis_1;
        }
        var t_20 : u32 = t_18 + u32(1);
        t_18 = t_20;
    }
    offerShifted(&(sel_8), _S1510, Shift_x24init_0(_S1510.f, 1.0f), canonical_mis_0);
    var _S1545 : Reservoir = finalize(sel_8, c_sum_0);
    storeReservoir(reservoir_prev_out, (_S1495), (_S1545), (dom_8.hit));
    textureStore(reservoir_prev_out, (_S1495), (u32(5)), (vec4<u32>((bitcast<vec2<u32>>((dom_8.hit.uv))), u32(0), u32(0))));
    var _S1546 : Surface = (surfaceAt((dom_8.hit), (dom_8.x1), (sel_8.random_state)));
    var _S1547 : vec3<f32> = (normalize((dom_8.x0 - dom_8.x1)));
    var _S1548 : f32 = (sign((dot(_S1547, _S1546.smooth_n))));
    var _S1549 : vec3<f32> = _S1546.material.emissive * vec3<f32>(max(_S1548, 0.0f));
    var _S1550 : vec3<f32> = select(_S1549, _S1496, _S1546.skip);
    var _S1551 : vec3<f32> = clamp(sel_8.color + _S1550, vec3<f32>(-65519.0f), vec3<f32>(65519.0f));
    textureStore(compute_out, (_S1495), (u32(0)), (vec4<f32>(_S1551, 1.0f)));
    var _S1552 : u32 = (uniforms_uint.is_temporal);
    var _S1553 : bool = _S1552 == u32(1);
    if(_S1553)
    {
        textureStore(compute_out, (_S1495), (u32(1)), (vec4<f32>(dom_8.x1, f32(dom_8.hit.instance_index))));
    }
    return;
}

fn restir_shift_0( workgroup_id_1 : vec3<u32>,  local_invocation_index_8 : u32)
{
    var _S1554 : u32 = queuedShift_0(workgroup_id_1, local_invocation_index_8);
    var _S1555 : bool = _S1554 != u32(4294967295);
    if(_S1555)
    {
        var _S1556 : vec2<i32> = vec2<i32>((vec2<u32>(_S1554, (_S1554 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1557 : vec3<f32> = vec3<f32>(0.0f);
        var _S1558 : ShiftJob = ShiftJob_x24init_0(Domain_x24init_0(_S1557, _S1557, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f)), Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1557, 0.0f, vec4<u32>(u32(0)), _S1557, _S1557));
        var shift_job_0 : ShiftJob = _S1558;
        var _S1559 : u32 = (_S1554 >> (u32(28)));
        var _S1560 : bool = spatialJob_0(_S1556, _S1559, &(shift_job_0));
        var _S1561 : Shift = shift_0(shift_job_0.dom, shift_job_0.r);
        textureStore(shift_data_out, (_S1556), (_S1559), (vec4<u32>((bitcast<vec3<u32>>((_S1561.f))), (bitcast<u32>((_S1561.jac))))));
    }
    return;
}

fn restir_temporal_shift_0( workgroup_id_2 : vec3<u32>,  local_invocation_index_9 : u32)
{
    var _S1562 : u32 = queuedShift_0(workgroup_id_2, local_invocation_index_9);
    var _S1563 : bool = _S1562 != u32(4294967295);
    if(_S1563)
    {
        var _S1564 : vec2<i32> = vec2<i32>((vec2<u32>(_S1562, (_S1562 >> (u32(14)))) & (vec2<u32>(u32(16383)))));
        var _S1565 : vec2<i32> = storedNeighbor_0(_S1564);
        var _S1566 : u32 = (_S1562 >> (u32(28)));
        var _S1567 : Shift = temporalShiftAt_0(_S1564, _S1565, _S1566);
        textureStore(temporal_shifts_out, (_S1564), (_S1566), (vec4<u32>((bitcast<vec3<u32>>((_S1567.f))), (bitcast<u32>((_S1567.jac))))));
    }
    return;
}

fn restir_temporal_0( global_invocation_id_7 : vec3<u32>)
{
    var _S1568 : vec2<i32> = vec2<i32>(global_invocation_id_7.xy);
    var _S1569 : vec3<f32> = vec3<f32>(0.0f);
    var _S1570 : Domain = Domain_x24init_0(_S1569, _S1569, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_9 : Domain = _S1570;
    var _S1571 : bool = (currentDomain((_S1568), &(dom_9)));
    var _S1572 : bool = !_S1571;
    if(_S1572)
    {
        var _S1573 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1569, 0.0f, vec4<u32>(u32(0)), _S1569, _S1569);
        storeReservoir(reservoir_temp_out, (_S1568), (_S1573), (dom_9.hit));
        return;
    }
    var _S1574 : Reservoir = (loadReservoir(reservoir_initial, (_S1568)));
    var _S1575 : bool = ((true));
    var _S1576 : bool = ((false));
    var _S1577 : bool;
    if(_S1576)
    {
        _S1577 = true;
    }
    else
    {
        _S1577 = !_S1575;
    }
    var _S1578 : vec2<i32>;
    if(_S1577)
    {
        var _S1579 : vec2<i32> = sampleNeighbor_0(_S1568, _S1574.seed);
        _S1578 = _S1579;
    }
    else
    {
        var _S1580 : vec2<i32> = storedNeighbor_0(_S1568);
        _S1578 = _S1580;
    }
    var _S1581 : bool = (_S1578.x) >= i32(0);
    var r_12 : Reservoir;
    if(_S1581)
    {
        var _S1582 : Reservoir = (loadReservoir(reservoir_prev, (_S1578)));
        var _S1583 : f32 = min(_S1582.c, 20.0f);
        var _S1584 : u32 = (uniforms_uint.restir_decorrelation);
        var _S1585 : bool = _S1584 == u32(1);
        var c_t_0 : f32;
        if(_S1585)
        {
            var _S1586 : vec4<u32> = (textureLoad(duplication, (_S1578), 0, 0));
            var _S1587 : f32 = (bitcast<f32>((_S1586.x)));
            var _S1588 : f32 = (mix((20.0f), (1.0f), (pow(_S1587, 0.10000000149011612f))));
            var _S1589 : f32 = min(_S1582.c, _S1588);
            c_t_0 = _S1589;
        }
        else
        {
            c_t_0 = _S1583;
        }
        var _S1590 : bool = ((false));
        var _S1591 : vec4<f32> = vec4<f32>(_S1582.f, 1.0f);
        var _S1592 : bool = !_S1590;
        if(_S1592)
        {
            _S1577 = _S1575;
        }
        else
        {
            _S1577 = false;
        }
        var to_current_0 : vec4<f32>;
        if(_S1577)
        {
            var _S1593 : vec4<u32> = (textureLoad(temporal_shifts, (_S1568), (u32(0)), 0));
            var _S1594 : vec4<f32> = (bitcast<vec4<f32>>((_S1593)));
            to_current_0 = _S1594;
        }
        else
        {
            if(_S1592)
            {
                _S1577 = !_S1575;
            }
            else
            {
                _S1577 = false;
            }
            if(_S1577)
            {
                var _S1595 : Shift = temporalShiftAt_0(_S1568, _S1578, u32(0));
                var _S1596 : vec4<f32> = vec4<f32>(_S1595.f, _S1595.jac);
                to_current_0 = _S1596;
            }
            else
            {
                to_current_0 = _S1591;
            }
        }
        var own_1 : Domain = _S1570;
        if(_S1590)
        {
            _S1577 = true;
        }
        else
        {
            var _S1597 : bool = ((false));
            var _S1598 : bool = !_S1597;
            if(_S1598)
            {
                _S1577 = (_S1574.w) > 0.0f;
            }
            else
            {
                _S1577 = false;
            }
            if(_S1577)
            {
                var _S1599 : bool = (storedDomain(reservoir_initial, (_S1568), &(own_1)));
                _S1577 = _S1599;
            }
            else
            {
                _S1577 = false;
            }
            if(_S1577)
            {
                var _S1600 : Domain = (previousDomain((_S1578)));
                var _S1601 : bool = sameDomain_0(_S1600, own_1);
                _S1577 = _S1601;
            }
            else
            {
                _S1577 = false;
            }
        }
        var _S1602 : vec4<f32> = vec4<f32>(_S1574.f, 1.0f);
        var _S1603 : bool = !_S1577;
        if(_S1603)
        {
            _S1577 = _S1575;
        }
        else
        {
            _S1577 = false;
        }
        var to_previous_0 : vec4<f32>;
        if(_S1577)
        {
            var _S1604 : vec4<u32> = (textureLoad(temporal_shifts, (_S1568), (u32(1)), 0));
            var _S1605 : vec4<f32> = (bitcast<vec4<f32>>((_S1604)));
            to_previous_0 = _S1605;
        }
        else
        {
            if(_S1603)
            {
                _S1577 = !_S1575;
            }
            else
            {
                _S1577 = false;
            }
            if(_S1577)
            {
                var _S1606 : Shift = temporalShiftAt_0(_S1568, _S1578, u32(1));
                var _S1607 : vec4<f32> = vec4<f32>(_S1606.f, _S1606.jac);
                to_previous_0 = _S1607;
            }
            else
            {
                to_previous_0 = _S1602;
            }
        }
        var _S1608 : f32 = resamplingTarget(_S1574.f);
        var _S1609 : f32 = resamplingTarget(_S1582.f);
        var _S1610 : Selection = Selection_x24init_0(Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1569, 0.0f, vec4<u32>(u32(0)), _S1569, _S1569), 0.0f, _S1569, u32(0), _S1569, false);
        var sel_9 : Selection = _S1610;
        var _S1611 : u32 = (uniforms_uint.frame);
        var _S1612 : u32 = hash(_S1611);
        var _S1613 : u32 = global_invocation_id_7.x;
        var _S1614 : vec2<u32> = (uniforms_uint.render_size);
        var _S1615 : u32 = stream(_S1612, _S1613 + _S1614.x * global_invocation_id_7.y);
        var _S1616 : u32 = stream(_S1615, u32(194));
        sel_9.random_state = _S1616;
        var _S1617 : f32 = _S1574.c * _S1608;
        var _S1618 : f32 = resamplingTarget(to_previous_0.xyz);
        var _S1619 : f32 = _S1617 / (_S1617 + c_t_0 * _S1618);
        var _S1620 : f32 = c_t_0 * _S1609;
        var _S1621 : vec3<f32> = to_current_0.xyz;
        var _S1622 : f32 = resamplingTarget(_S1621);
        var _S1623 : f32 = _S1620 / (_S1620 + _S1574.c * _S1622);
        var _S1624 : vec2<f32> = vec2<f32>(_S1619, _S1623);
        offerShifted(&(sel_9), _S1574, Shift_x24init_0(_S1574.f, 1.0f), _S1619);
        offerShifted(&(sel_9), _S1582, Shift_x24init_0(_S1621, to_current_0.w), _S1623);
        var _S1625 : Reservoir = finalize(sel_9, _S1574.c + c_t_0);
        r_12 = _S1625;
    }
    else
    {
        r_12 = _S1574;
    }
    storeReservoir(reservoir_temp_out, (_S1568), (r_12), (dom_9.hit));
    return;
}

fn noiseOrigin( p_18 : vec2<u32>,  k_1 : u32) -> u32
{
    var _S1626 : u32 = ((((p_18.x) >> (u32(11)))) | ((((((p_18.y) >> (u32(11)))) << (u32(4))))));
    var _S1627 : u32 = u32(8192) + ((k_1 >> (u32(10)))) + ((_S1626 << (u32(20))));
    var _S1628 : u32 = (fkBlueNoiseSize());
    var _S1629 : vec2<u32> = noiseOffset(_S1627, _S1628);
    var _S1630 : vec2<u32> = ((p_18 + _S1629) & (vec2<u32>(u32(2047))));
    return ((((_S1630.x) | ((((_S1630.y) << (u32(11))))))) | (((((k_1 & (u32(1023)))) << (u32(22))))));
}

fn wavelengthStratum( pixel_0 : u32,  n_10 : u32) -> u32
{
    var _S1631 : u32 = stream(pixel_0, u32(512));
    return ((_S1631 + n_10 * u32(2654435769)) >> (u32(25)));
}

fn restir_initial_0( global_invocation_id_8 : vec3<u32>)
{
    var _S1632 : vec2<u32> = global_invocation_id_8.xy;
    var _S1633 : vec2<i32> = vec2<i32>(_S1632);
    var _S1634 : vec3<f32> = vec3<f32>(0.0f);
    var _S1635 : Domain = Domain_x24init_0(_S1634, _S1634, Hit_x24init_0(vec2<f32>(0.0f), u32(0), u32(0), u32(0), 0.0f));
    var dom_10 : Domain = _S1635;
    var _S1636 : bool = (currentDomain((_S1633), &(dom_10)));
    var _S1637 : bool = !_S1636;
    if(_S1637)
    {
        var _S1638 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1634, 0.0f, vec4<u32>(u32(0)), _S1634, _S1634);
        storeReservoir(reservoir_initial_out, (_S1633), (_S1638), (dom_10.hit));
        return;
    }
    var _S1639 : u32 = global_invocation_id_8.x;
    var _S1640 : vec2<u32> = (uniforms_uint.render_size);
    var _S1641 : u32 = _S1639 + _S1640.x * global_invocation_id_8.y;
    var _S1642 : u32 = (uniforms_uint.frame);
    var _S1643 : u32 = hash(_S1642);
    var _S1644 : u32 = stream(_S1643, _S1641);
    var _S1645 : Reservoir = Reservoir_x24init_0(u32(0), u32(0), 0.0f, 0.0f, _S1634, 0.0f, vec4<u32>(u32(0)), _S1634, _S1634);
    var _S1646 : Selection = Selection_x24init_0(_S1645, 0.0f, _S1634, u32(0), _S1634, false);
    var initial_0 : Selection = _S1646;
    var _S1647 : u32 = stream(_S1644, u32(193));
    initial_0.random_state = _S1647;
    var _S1648 : bool = ((true));
    var _S1649 : bool = !_S1648;
    initial_0.sums = _S1649;
    var _S1650 : u32 = stream(_S1644, u32(0));
    initial_0.r.seed = _S1650;
    var _S1651 : Hit = dom_10.hit;
    var _S1652 : u32 = (uniforms_uint.samples);
    var _S1653 : f32 = 1.0f / f32(_S1652);
    var hit_3 : Hit = _S1651;
    var i_6 : u32 = u32(0);
    var seen_0 : vec3<f32> = _S1634;
    loop
    {
        var _S1654 : u32 = (uniforms_uint.samples);
        if(i_6 < _S1654)
        {
        }
        else
        {
            break;
        }
        var r_13 : Reservoir = _S1645;
        var _S1655 : u32 = (uniforms_uint.frame);
        var _S1656 : u32 = (uniforms_uint.samples);
        var _S1657 : u32 = _S1655 * _S1656 + i_6;
        var _S1658 : u32 = noiseOrigin(_S1632, _S1657);
        r_13.seed = _S1658;
        var _S1659 : u32 = (insertBits((u32(0)), (u32(1)), (u32(24)), (u32(1))));
        var _S1660 : u32 = wavelengthStratum(_S1641, _S1657);
        var _S1661 : u32 = (insertBits((_S1659), (_S1660), (u32(25)), (u32(7))));
        r_13.path = _S1661;
        var path_1 : Domain = dom_10;
        var _S1662 : bool = seedDomain_0(_S1633, r_13.seed, &(path_1));
        var _S1663 : bool = !_S1662;
        if(_S1663)
        {
            var _S1664 : vec3<f32> = (vec3<f32>(0.0f));
            var seen_1 : vec3<f32> = seen_0 + _S1664;
            seen_0 = seen_1;
            var i_7 : u32 = i_6 + u32(1);
            i_6 = i_7;
            continue;
        }
        var _S1665 : Shift = passWalk_0(path_1, r_13, false, _S1653, &(initial_0));
        var _S1666 : bool = (initial_0.r.seed) == (r_13.seed);
        var hit_4 : Hit;
        if(_S1666)
        {
            var _S1667 : Hit = path_1.hit;
            hit_4 = _S1667;
        }
        else
        {
            hit_4 = hit_3;
        }
        hit_3 = hit_4;
        var i_7 : u32 = i_6 + u32(1);
        i_6 = i_7;
    }
    var _S1668 : u32 = (uniforms_uint.samples);
    var seen_2 : vec3<f32> = seen_0 + initial_0.glow / vec3<f32>(f32(_S1668));
    var _S1669 : vec3<f32> = seen_2 + initial_0.color;
    var _S1670 : bool = initial_0.sums;
    var _S1671 : vec3<f32> = select(seen_2, _S1669, _S1670);
    _ = (vec4<f32>(_S1671, 1.0f));
    var _S1672 : Reservoir = finalize(initial_0, 1.0f);
    storeReservoir(reservoir_initial_out, (_S1633), (_S1672), (hit_3));
    return;
}

fn normal_distribution( state_4 : u32) -> Random
{
    var _S1673 : Random = pcg(state_4);
    var _S1674 : Random = pcg(_S1673.state);
    var _S1675 : f32 = 6.28318548202514648f * _S1673.value;
    var _S1676 : f32 = sqrt(-2.0f * clamp(log(_S1674.value), -8.388607e+06f, 0.0f));
    return Random_x24init_0(_S1674.state, _S1676 * cos(_S1675));
}

struct RandomSphere
{
     state : u32,
     value : vec3<f32>,
};

fn RandomSphere_x24init_0( state_5 : u32,  value_1 : vec3<f32>) -> RandomSphere
{
    var _S1677 : RandomSphere;
    _S1677.state = state_5;
    _S1677.value = value_1;
    return _S1677;
}

fn random_sphere( state_6 : u32) -> RandomSphere
{
    var _S1678 : Random = normal_distribution(state_6);
    var _S1679 : Random = normal_distribution(_S1678.state);
    var _S1680 : Random = normal_distribution(_S1679.state);
    var _S1681 : vec3<f32> = (normalize((vec3<f32>(_S1678.value, _S1679.value, _S1680.value))));
    return RandomSphere_x24init_0(_S1680.state, _S1681);
}

fn worldToTangent( v_11 : vec3<f32>,  n_11 : vec3<f32>) -> vec3<f32>
{
    const a_6 : vec3<f32> = vec3<f32>(0.0f, 1.0f, 0.0f);
    var _S1682 : bool = (abs(dot(n_11, a_6))) > 0.9999847412109375f;
    var a_7 : vec3<f32>;
    if(_S1682)
    {
        const _S1683 : vec3<f32> = vec3<f32>(1.0f, 0.0f, 0.0f);
        a_7 = _S1683;
    }
    else
    {
        a_7 = a_6;
    }
    var _S1684 : vec3<f32> = (normalize((cross(n_11, a_7))));
    var _S1685 : vec3<f32> = cross(n_11, _S1684);
    return vec3<f32>(dot(v_11, _S1684), dot(v_11, n_11), dot(v_11, _S1685));
}

fn normalMapTBN( p0_0 : vec3<f32>,  p1_0 : vec3<f32>,  p2_0 : vec3<f32>,  uv0_0 : vec2<f32>,  uv1_0 : vec2<f32>,  uv2_0 : vec2<f32>,  n_12 : vec3<f32>) -> mat3x3<f32>
{
    var t_21 : vec3<f32>;
    var _S1686 : vec3<f32> = p1_0 - p0_0;
    var _S1687 : vec3<f32> = p2_0 - p0_0;
    var _S1688 : vec2<f32> = uv1_0 - uv0_0;
    var _S1689 : vec2<f32> = uv2_0 - uv0_0;
    var _S1690 : f32 = _S1688.x;
    var _S1691 : f32 = _S1689.y;
    var _S1692 : f32 = _S1688.y;
    var _S1693 : f32 = _S1689.x;
    var _S1694 : f32 = _S1690 * _S1691 - _S1692 * _S1693;
    var _S1695 : f32 = 1.0f / _S1694;
    var _S1696 : vec3<f32> = vec3<f32>(_S1695);
    var t_22 : vec3<f32> = (_S1686 * vec3<f32>(_S1691) - _S1687 * vec3<f32>(_S1692)) * _S1696;
    var _S1697 : vec3<f32> = (_S1687 * vec3<f32>(_S1690) - _S1686 * vec3<f32>(_S1693)) * _S1696;
    loop
    {
        var _S1698 : vec3<f32> = t_22 - n_12 * vec3<f32>(dot(n_12, t_22));
        var _S1699 : bool = (dot(_S1698, _S1698)) > 0.0f;
        if(_S1699)
        {
            var _S1700 : vec3<f32> = (normalize((_S1698)));
            t_21 = _S1700;
            break;
        }
        var _S1701 : vec3<f32> = tangentToWorld(vec3<f32>(1.0f, 0.0f, 0.0f), n_12);
        var _S1702 : vec3<f32> = (normalize((_S1701)));
        t_21 = _S1702;
        break;
    }
    var _S1703 : bool = (dot(cross(n_12, t_21), _S1697)) > 0.0f;
    if(_S1703)
    {
        var _S1704 : vec3<f32> = ((-(t_21)));
        t_21 = _S1704;
    }
    var _S1705 : vec3<f32> = cross(n_12, t_21);
    return mat3x3<f32>(t_21, _S1705, n_12);
}

fn tangentToWorldNormalMap( v_12 : vec3<f32>,  tbn_0 : mat3x3<f32>) -> vec3<f32>
{
    return (((tbn_0) * (v_12)));
}

fn geometryOffset( t0_0 : vec3<f32>,  t1_0 : vec3<f32>,  t2_2 : vec3<f32>,  n0_0 : vec3<f32>,  n1_0 : vec3<f32>,  n2_0 : vec3<f32>,  geometry_n_4 : vec3<f32>,  uvw_0 : vec3<f32>,  position_2 : vec3<f32>) -> f32
{
    var _S1706 : vec3<f32> = t1_0 - t0_0;
    var _S1707 : vec3<f32> = t2_2 - t0_0;
    var _S1708 : vec3<f32> = t2_2 - t1_0;
    var _S1709 : f32 = min(length(_S1706), min(length(_S1707), length(_S1708)));
    var _S1710 : vec3<f32> = vec3<f32>(distance(position_2, t0_0), distance(position_2, t1_0), distance(position_2, t2_2));
    var _S1711 : vec3<f32> = (normalize((n0_0)));
    var _S1712 : f32 = dot(geometry_n_4, _S1711);
    var _S1713 : vec3<f32> = (normalize((n1_0)));
    var _S1714 : f32 = dot(geometry_n_4, _S1713);
    var _S1715 : vec3<f32> = (normalize((n2_0)));
    var _S1716 : vec3<f32> = acos(min(abs(vec3<f32>(_S1712, _S1714, dot(geometry_n_4, _S1715))), vec3<f32>(1.0f)));
    var _S1717 : vec3<f32> = clamp(tan(_S1716), vec3<f32>(0.0f), vec3<f32>(0.78539818525314331f));
    return clamp(dot(_S1710 * _S1717, uvw_0), 0.0f, _S1709 * 0.125f);
}

fn passesLight( transmission_2 : f32,  translucent_1 : vec3<f32>) -> bool
{
    var _S1718 : bool = transmission_2 > 0.0f;
    var _S1719 : bool;
    if(_S1718)
    {
        _S1719 = true;
    }
    else
    {
        var _S1720 : f32 = rgb_to_greyscale(translucent_1);
        _S1719 = _S1720 > 0.0f;
    }
    return _S1719;
}

fn normalWeights( in_dir_12 : vec3<f32>,  n_13 : vec3<f32>,  material_27 : Material,  eta_i_10 : f32,  eta_o_9 : f32) -> Weights
{
    var _S1721 : vec3<f32> = ((-(in_dir_12)));
    var _S1722 : f32 = (sign((dot(n_13, _S1721))));
    var _S1723 : vec3<f32> = n_13 * vec3<f32>(_S1722);
    var _S1724 : CoatFrame = coatFrame(material_27, _S1723);
    var _S1725 : vec3<f32> = vec3<f32>(0.0f);
    var _S1726 : bool = (material_27.coat) > 0.0f;
    var _S1727 : vec3<f32> = select(_S1725, _S1724.normal, _S1726);
    var _S1728 : AnisotropicFrame = anisotropicFrame(material_27, _S1723);
    var _S1729 : SheenProfile = sheenProfile(_S1721, _S1723, material_27);
    var _S1730 : vec3<f32> = coatSeries(_S1724, material_27);
    var _S1731 : Weights = lobeWeights(in_dir_12, _S1721, _S1723, _S1723, _S1727, _S1723, _S1727, _S1728, _S1729, _S1724, _S1730, material_27, eta_i_10, eta_o_9);
    return _S1731;
}

fn stratifiedWavelengthU( pixel_1 : u32,  n_14 : u32,  u_3 : f32) -> f32
{
    var _S1732 : u32 = wavelengthStratum(pixel_1, n_14);
    return (f32(_S1732) + u_3) / 128.0f;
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
        var _S1733 : vec3<f32> = straightThrough(material_29);
        through_2 = _S1733;
    }
    else
    {
        through_2 = vec3<f32>(0.0f);
    }
    var _S1734 : CoatFrame = coatFrame(material_29, n_15);
    var _S1735 : bool = (_S1734.ior) > 0.0f;
    if(_S1735)
    {
        var _S1736 : f32 = fresnel(abs(dot(_S1734.normal, toward_1)), 1.0f, _S1734.ior);
        var _S1737 : vec3<f32> = (mix((vec3<f32>(1.0f)), (vec3<f32>((1.0f - _S1736)) * material_29.coat_tint), (material_29.coat)));
        var through_3 : vec3<f32> = through_2 * _S1737;
        through_2 = through_3;
    }
    return through_2 * vec3<f32>(coverage_0) + vec3<f32>((1.0f - coverage_0));
}

fn closuresBSDF( in_dir_13 : vec3<f32>,  out_dir_3 : vec3<f32>,  n_16 : vec3<f32>,  offset_0 : u32,  count_5 : u32,  wavelength_11 : f32,  eta_i_11 : f32,  eta_o_10 : f32,  refracted_9 : bool,  random_state_13 : u32,  density_7 : ptr<function, f32>) -> vec3<f32>
{
    var k_2 : u32 = u32(0);
    var total_0 : f32 = 0.0f;
    loop
    {
        if(k_2 < count_5)
        {
        }
        else
        {
            break;
        }
        var _S1738 : f32 = (fkClosureWeight((offset_0), (k_2)));
        var total_1 : f32 = total_0 + _S1738;
        var k_3 : u32 = k_2 + u32(1);
        k_2 = k_3;
        total_0 = total_1;
    }
    var _S1739 : vec3<f32> = reflectedHalf(in_dir_13, out_dir_3);
    var _S1740 : vec3<f32> = refractedHalf(in_dir_13, out_dir_3, n_16, eta_i_11, eta_o_10);
    var _S1741 : vec3<f32> = select(_S1739, _S1740, refracted_9);
    var _S1742 : vec3<f32> = vec3<f32>(0.0f);
    (*density_7) = 0.0f;
    k_2 = u32(0);
    var f_12 : vec3<f32> = _S1742;
    loop
    {
        if(k_2 < count_5)
        {
        }
        else
        {
            break;
        }
        var _S1743 : Material = (fkClosureMaterial((offset_0), (k_2)));
        var _S1744 : Material = pathMaterial(_S1743, wavelength_11);
        var _S1745 : Facets = drawFacets(in_dir_13, n_16, _S1744, random_state_13);
        var _S1746 : vec3<f32> = _S1745.coat_h;
        var _S1747 : bool = (dot(_S1746, _S1746)) > 0.0f;
        var _S1748 : vec3<f32> = reflectedHalf(in_dir_13, out_dir_3);
        var _S1749 : vec3<f32> = select(_S1742, _S1748, _S1747);
        var _S1750 : Facets = Facets_x24init_0(_S1741, _S1749);
        var throughputs_2 : array<vec3<f32>, i32(6)>;
        var pdfs_5 : array<f32, i32(6)>;
        BSDF(in_dir_13, out_dir_3, n_16, _S1744, eta_i_11, eta_o_10, refracted_9, _S1750, &(throughputs_2), &(pdfs_5));
        var _S1751 : f32 = (fkClosureWeight((offset_0), (k_2)));
        var i_8 : u32 = u32(0);
        loop
        {
            if(i_8 < u32(6))
            {
            }
            else
            {
                break;
            }
            var f_13 : vec3<f32> = f_12 + vec3<f32>(_S1751) * throughputs_2[i_8] * vec3<f32>(pdfs_5[i_8]);
            var _S1752 : f32 = (*density_7) + _S1751 / total_0 * pdfs_5[i_8];
            (*density_7) = _S1752;
            var i_9 : u32 = i_8 + u32(1);
            i_8 = i_9;
            f_12 = f_13;
        }
        var k_4 : u32 = k_2 + u32(1);
        k_2 = k_4;
    }
    return f_12;
}

fn closuresNEE( offset_1 : u32,  count_6 : u32,  wavelength_12 : f32,  n_dot_v_3 : f32,  eta_i_12 : f32,  eta_o_11 : f32) -> bool
{
    var nee_0 : bool = false;
    var k_5 : u32 = u32(0);
    loop
    {
        if(k_5 < count_6)
        {
        }
        else
        {
            break;
        }
        if(nee_0)
        {
            nee_0 = true;
        }
        else
        {
            var _S1753 : Material = (fkClosureMaterial((offset_1), (k_5)));
            var _S1754 : Material = pathMaterial(_S1753, wavelength_12);
            var _S1755 : bool = neeDecision(_S1754, n_dot_v_3, eta_i_12, eta_o_11);
            nee_0 = _S1755;
        }
        var k_6 : u32 = k_5 + u32(1);
        k_5 = k_6;
    }
    return nee_0;
}

fn sampleClosures( in_dir_14 : vec3<f32>,  n_17 : vec3<f32>,  offset_2 : u32,  count_7 : u32,  wavelength_13 : f32,  eta_i_13 : f32,  eta_o_12 : f32,  random_init_1 : u32) -> SampleBSDF
{
    var _S1756 : bool;
    var k_7 : u32 = u32(0);
    var total_2 : f32 = 0.0f;
    loop
    {
        if(k_7 < count_7)
        {
        }
        else
        {
            break;
        }
        var _S1757 : f32 = (fkClosureWeight((offset_2), (k_7)));
        var total_3 : f32 = total_2 + _S1757;
        var k_8 : u32 = k_7 + u32(1);
        k_7 = k_8;
        total_2 = total_3;
    }
    var _S1758 : Random = draw(random_init_1, u32(2147483650));
    var _S1759 : f32 = _S1758.value * total_2;
    var pick_2 : u32 = u32(0);
    var u_4 : f32 = _S1759;
    loop
    {
        var _S1760 : u32 = pick_2 + u32(1);
        var _S1761 : bool = _S1760 < count_7;
        if(_S1761)
        {
            var _S1762 : f32 = (fkClosureWeight((offset_2), (pick_2)));
            _S1756 = u_4 >= _S1762;
        }
        else
        {
            _S1756 = false;
        }
        if(_S1756)
        {
        }
        else
        {
            break;
        }
        var _S1763 : f32 = (fkClosureWeight((offset_2), (pick_2)));
        var u_5 : f32 = u_4 - _S1763;
        pick_2 = _S1760;
        u_4 = u_5;
    }
    var _S1764 : Material = (fkClosureMaterial((offset_2), (pick_2)));
    var _S1765 : Material = pathMaterial(_S1764, wavelength_13);
    var _S1766 : Facets = drawFacets(in_dir_14, n_17, _S1765, random_init_1);
    var _S1767 : SampleBSDF = sampleBSDF(in_dir_14, n_17, _S1765, eta_i_13, eta_o_12, _S1766, random_init_1, vec2<f32>(0.0f));
    var sample_1 : SampleBSDF = _S1767;
    var _S1768 : vec3<f32> = sample_1.throughput * vec3<f32>(total_2);
    sample_1.throughput = _S1768;
    var _S1769 : bool = count_7 > u32(1);
    if(_S1769)
    {
        _S1756 = (sample_1.pdf) > 0.0f;
    }
    else
    {
        _S1756 = false;
    }
    if(_S1756)
    {
        var density_8 : f32;
        var _S1770 : vec3<f32> = closuresBSDF(in_dir_14, sample_1.unit_direction, n_17, offset_2, count_7, wavelength_13, eta_i_13, eta_o_12, sample_1.refracted, random_init_1, &(density_8));
        sample_1.pdf = density_8;
    }
    return sample_1;
}

fn rayLight( light_2 : Light,  a_row_0 : vec4<f32>,  b_row_0 : vec4<f32>,  ray_4 : Ray,  max_len_1 : f32) -> f32
{
    var a_8 : vec3<f32> = a_row_0.xyz;
    var _S1771 : vec3<f32> = b_row_0.xyz;
    var _S1772 : bool = !((dot(a_8, a_8)) > 0.0f);
    var _S1773 : bool;
    if(_S1772)
    {
        _S1773 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S1773 = false;
    }
    var a_9 : vec3<f32>;
    var b_6 : vec3<f32>;
    if(_S1773)
    {
        var _S1774 : mat3x3<f32> = softDisk(light_2.position, light_2.variance, ray_4.origin);
        var _S1775 : vec3<f32> = _S1774[i32(1)] - _S1774[i32(0)];
        var _S1776 : vec3<f32> = _S1774[i32(2)] - _S1774[i32(0)];
        a_9 = _S1775;
        b_6 = _S1776;
    }
    else
    {
        a_9 = a_8;
        b_6 = _S1771;
    }
    var _S1777 : f32 = dot(a_9, a_9);
    var _S1778 : bool = !(_S1777 > 0.0f);
    if(_S1778)
    {
        var _S1779 : f32 = raySphere_0(light_2.position, light_2.variance, ray_4, max_len_1);
        return _S1779;
    }
    var _S1780 : vec3<f32> = cross(a_9, b_6);
    var _S1781 : f32 = dot(ray_4.unit_direction, _S1780);
    var _S1782 : bool = !(_S1781 > 0.0f);
    if(_S1782)
    {
        return 4.294967296e+09f;
    }
    var _S1783 : f32 = dot(light_2.position - ray_4.origin, _S1780) / _S1781;
    var _S1784 : bool = _S1783 > 0.0000152587890625f;
    if(_S1784)
    {
        _S1773 = _S1783 < max_len_1;
    }
    else
    {
        _S1773 = false;
    }
    var _S1785 : bool = !_S1773;
    if(_S1785)
    {
        return 4.294967296e+09f;
    }
    var _S1786 : vec3<f32> = ray_4.origin + vec3<f32>(_S1783) * ray_4.unit_direction - light_2.position;
    var _S1787 : f32 = dot(_S1786, a_9) / _S1777;
    var _S1788 : f32 = dot(_S1786, b_6) / dot(b_6, b_6);
    var _S1789 : vec2<f32> = vec2<f32>(_S1787, _S1788);
    var _S1790 : f32 = max(_S1787 * _S1787, _S1788 * _S1788);
    var _S1791 : f32 = dot(_S1789, _S1789);
    var _S1792 : bool = (a_row_0.w) > 0.0f;
    var _S1793 : f32 = select(_S1790, _S1791, _S1792);
    var _S1794 : bool = _S1793 <= 1.0f;
    var _S1795 : f32 = select(4.294967296e+09f, _S1783, _S1794);
    return _S1795;
}

fn walk_hook( dom_11 : Domain,  r_14 : Reservoir,  replay_3 : bool,  scale_4 : f32,  sel_10 : ptr<function, Selection>) -> Shift
{
    var _S1796 : Shift = walk_0(dom_11, r_14, replay_3, scale_4, &((*sel_10)));
    return _S1796;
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
    var i_10 : u32 = u32(0);
    loop
    {
        if(i_10 < u32(4))
        {
        }
        else
        {
            break;
        }
        var _S1797 : u32 = size_1 - u32(1);
        var _S1798 : u32 = ((x_3 + size_1 / u32(2)) & (_S1797));
        var _S1799 : bool = i_10 < u32(2);
        var _S1800 : u32 = select(_S1798, x_3, _S1799);
        var l_3 : u32 = _S1800;
        var r_15 : u32 = y_2;
        var k_9 : u32 = u32(0);
        loop
        {
            if(k_9 < u32(4))
            {
            }
            else
            {
                break;
            }
            var _S1801 : u32 = hash((((((r_15 ^ (((t_23 << (u32(16))))))) ^ (((k_9 << (u32(28))))))) ^ (((((i_10 & (u32(1)))) << (u32(31)))))));
            var _S1802 : u32 = (l_3 ^ (((_S1801 & (_S1797)))));
            var k_10 : u32 = k_9 + u32(1);
            l_3 = r_15;
            r_15 = _S1802;
            k_9 = k_10;
        }
        var _S1803 : u32 = l_3 + r_15 * size_1;
        var _S1804 : u32 = size_1 * size_1;
        var _S1805 : u32;
        if(_S1804 >= u32(65536))
        {
            var _S1806 : u32 = _S1803 / (_S1804 / u32(65536));
            _S1805 = _S1806;
        }
        else
        {
            var _S1807 : u32 = u32(65536) / _S1804;
            _S1805 = _S1803 * _S1807;
        }
        ranks_0[i_10] = _S1805;
        var i_11 : u32 = i_10 + u32(1);
        i_10 = i_11;
    }
    var _S1808 : bool = (ranks_0[i32(0)]) == u32(65535);
    var _S1809 : bool;
    if(_S1808)
    {
        _S1809 = (ranks_0[i32(1)]) == u32(65535);
    }
    else
    {
        _S1809 = false;
    }
    var _S1810 : bool = (ranks_0[i32(2)]) == u32(65535);
    var _S1811 : bool;
    if(_S1810)
    {
        _S1811 = (ranks_0[i32(3)]) == u32(65535);
    }
    else
    {
        _S1811 = false;
    }
    if(_S1809)
    {
        _S1809 = (ranks_0[i32(3)]) != u32(65535);
    }
    else
    {
        _S1809 = false;
    }
    if(_S1809)
    {
        _S1809 = true;
    }
    else
    {
        if(_S1811)
        {
            _S1809 = (ranks_0[i32(1)]) != u32(65535);
        }
        else
        {
            _S1809 = false;
        }
    }
    var _S1812 : u32 = ranks_0[i32(0)];
    var _S1813 : u32 = ranks_0[i32(1)];
    var _S1814 : u32 = ranks_0[i32(3)];
    var _S1815 : u32 = select(_S1813, _S1814, _S1809);
    return (_S1812 | (((_S1815 << (u32(16))))));
}

fn noiseBlock( sweep_0 : u32,  colour_0 : u32,  block_0 : u32,  size_2 : u32) -> vec3<u32>
{
    var _S1816 : u32 = hash(sweep_0 * u32(7919) + u32(1));
    var _S1817 : u32 = size_2 / u32(16);
    var _S1818 : u32 = block_0 % _S1817;
    var _S1819 : u32 = block_0 / _S1817;
    var _S1820 : u32 = _S1819 % _S1817;
    var _S1821 : u32 = block_0 / (_S1817 * _S1817);
    var _S1822 : vec3<u32> = vec3<u32>(_S1818, _S1820, _S1821);
    var _S1823 : vec3<u32> = vec3<u32>((colour_0 & (u32(1))), (((colour_0 >> (u32(1)))) & (u32(1))), (colour_0 >> (u32(2))));
    return _S1822 * vec3<u32>(u32(16)) + _S1823 * vec3<u32>(u32(8)) + vec3<u32>((_S1816 & (u32(7))), (((_S1816 >> (u32(3)))) & (u32(7))), (((_S1816 >> (u32(6)))) & (u32(7))));
}

