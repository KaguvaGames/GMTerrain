// Together with GMJobs, GMProcGen and GMRecast. tests/crossover/make.py puts this into a copy of the demo as one more part of its tests.

function tr_together(_test)
{
    // threads: the same land with and without them
    jobs_set_workers(4);
    _test.ok("GMJobs' threads are used", terrain_get_threads() > 0, terrain_get_threads());
    var _sums = [], _ms = [];
    for (var _pass = 0; _pass < 2; _pass++)
    {
        terrain_set_threads(_pass == 0);
        var _t0 = get_timer(), _t = terrain_create(512, 512, 2, 4, 64);
        terrain_roughen(_t, 512, 512, 1200, 0.9, 80, 300, 5);
        terrain_roughen(_t, 512, 512, 1200, 0.9, 9, 31, 6);
        var _e = new TerrainErosion();
        _e.drops = 20000;
        terrain_erode(_t, 0, 0, 1024, 1024, _e);
        var _r = new TerrainRule();
        _r.slope_low = 30; _r.slope_fade = 5; _r.wobble = 3;
        terrain_rule_add(_t, 1, _r);
        terrain_rules_apply(_t, 0, 0, 1024, 1024);
        terrain_save_result(_t, TerrainPrecision.Small);
        array_push(_sums, $"{terrain_checksum(_t)} {_test.crc()}");
        array_push(_ms, (get_timer() - _t0) / 1000);
        terrain_destroy(_t);
    }
    terrain_set_threads(true);
    _test.ok("the same with threads", _sums[0] == _sums[1], string(_sums));
    _test.note($"the same work on {terrain_get_threads()} threads: {_ms[0]} ms, without: {_ms[1]} ms");

    // heights from GMProcGen
    var _n = 257, _b = buffer_create(_n * _n * 4, buffer_fixed, 4), _noise = procgen_noise_create(7);
    procgen_noise_set_frequency(_noise, 0.012);
    procgen_noise_set_fractal(_noise, ProcGenFractal.Fbm, 5, 2, 0.5, 0, 2);
    procgen_noise_fill2(_noise, _b, 0, ProcGenFormat.F32, 0, 0, 1, 1, _n, _n);
    var _land = terrain_create(256, 256, 1, 2, 64);
    _test.ok("import noise", terrain_import(_land, _b, 0, TerrainFormat.F32, _n, _n, 20, 50) >= 0);
    var _worst = 0;
    for (var _k = 0; _k < 500; _k++)
    {
        var _x = (_k * 71) mod _n, _y = (_k * 113) mod _n;
        _worst = max(_worst, abs(terrain_get_height(_land, _x, _y) - (20 + 30 * procgen_noise_get2(_noise, _x, _y))));
    }
    _test.ok("the noise's heights", _worst < 0.001, _worst);
    procgen_noise_destroy(_noise);
    buffer_delete(_b);

    // a way over the land with GMRecast, around a wall
    terrain_flatten(_land, 128, 128, 400, 1, 10, 0.7);
    for (var _y = 0; _y < 200; _y += 2) terrain_raise(_land, 128, _y, 6, 0.6, 14);
    var _verts = terrain_mesh_build(_land, 0, 0, 256, 256, 1, 0);
    _b = terrain_result_buffer();
    var _geom = recast_geom_create(), _c = new RecastConfig();
    recast_geom_set_axes(_geom, RecastAxes.ZUp);
    _test.ok("land for GMRecast", recast_geom_add_triangles(_geom, _b, 0, _verts, 12, 1) > 0, recast_last_error());
    buffer_delete(_b);
    _c.agent_radius = 1; _c.agent_height = 3; _c.agent_max_climb = 1; _c.cell_size = 0.5; _c.agent_max_slope = 40;
    var _nav = recast_navmesh_build(_geom, _c);
    _test.ok("navmesh", _nav > 0, recast_last_error());
    var _path = recast_find_path_array(_nav, 60, 60, terrain_get_height(_land, 60, 60), 200, 60, terrain_get_height(_land, 200, 60));
    var _length = 0, _south = 0, _off = 0;
    for (var _i = 0; _i < array_length(_path); _i++)
    {
        _south = max(_south, _path[_i].y);
        _off = max(_off, abs(_path[_i].z - terrain_get_height(_land, _path[_i].x, _path[_i].y)));
        if (_i > 0) _length += point_distance(_path[_i].x, _path[_i].y, _path[_i - 1].x, _path[_i - 1].y);
    }
    _test.ok("the way goes around the wall", array_length(_path) > 2 && _south > 195 && _length > 280 && _length < 450, $"{array_length(_path)} points, {_length} long, y up to {_south}");
    _test.ok("and stays on the ground", _off < 1.5, _off);
    _test.note($"a way of {_length} units in {array_length(_path)} points, at most {_off} above or below the ground");
    recast_navmesh_destroy(_nav);
    recast_geom_destroy(_geom);
    terrain_destroy(_land);
    return true;
}
