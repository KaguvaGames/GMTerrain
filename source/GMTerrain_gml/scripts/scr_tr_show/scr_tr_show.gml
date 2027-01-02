// Page 5: a flight over the island in the evening. The land, the trees and the streaming are those of page 1; the look is shd_tr_show and
// its three sisters. Mountains throw shadows: show_hills works out once, for every place, how high above the sea the shadow reaches there.

#macro SHOW_POINTS 512
#macro SHOW_HIGH 512 // height of 1.0 in the texture

/// A buffer of SHOW_POINTS x SHOW_POINTS colours: red = height of the shadow, green = height of the land + 14, blue and alpha = which way the land faces
function show_hills(_terrain, _sun)
{
    var _i0 = terrain_get_info(_terrain), _n = SHOW_POINTS, _skip = _i0.cells_x div _n, _unit = _skip * _i0.cell_size;
    var _row = buffer_create((_i0.cells_x + 1) * 4, buffer_fixed, 4), _land = array_create(_n * _n), _out = buffer_create(_n * _n * 4, buffer_fixed, 1);
    terrain_load_all(_terrain);
    for (var _y = 0; _y < _n; _y++)
    {
        terrain_read_heights(_terrain, 0, _y * _skip, _i0.cells_x + 1, 1, _row, 0);
        for (var _x = 0; _x < _n; _x++) _land[_y * _n + _x] = buffer_peek(_row, _x * _skip * 4, buffer_f32);
    }
    buffer_delete(_row);
    // row by row away from the sun: a place is in the shadow of its neighbour towards the sun, or in the shadow that falls on that one
    var _along_x = abs(_sun[0]) > abs(_sun[1]), _a = _along_x ? _sun[0] : _sun[1], _b = _along_x ? _sun[1] : _sun[0];
    var _way = sign(_a), _shift = _b / abs(_a), _drop = _unit * _sun[2] / abs(_a), _shade = array_create(_n * _n, -1000);
    for (var _k = 1; _k < _n; _k++)
    {
        var _r = _way > 0 ? _n - 1 - _k : _k, _q = _r + _way;
        for (var _i = 0; _i < _n; _i++)
        {
            var _from = _i + _shift, _j = floor(_from), _t = _from - _j;
            if (_j < 0 || _j >= _n - 1) continue;
            var _p1 = _along_x ? _j * _n + _q : _q * _n + _j, _p2 = _along_x ? _p1 + _n : _p1 + 1;
            _shade[_along_x ? _i * _n + _r : _r * _n + _i] = max(lerp(_land[_p1], _land[_p2], _t), lerp(_shade[_p1], _shade[_p2], _t)) - _drop;
        }
    }
    for (var _i = 0; _i < _n * _n; _i++)
    {
        buffer_write(_out, buffer_u8, clamp(_shade[_i] / SHOW_HIGH * 255, 0, 255));
        buffer_write(_out, buffer_u8, clamp((_land[_i] + 14) / SHOW_HIGH * 255, 0, 255));
        var _x = _i mod _n, _y = _i div _n;
        var _dx = (_land[_i + (_x < _n - 1)] - _land[_i - (_x > 0)]) / _unit / (1 + (_x > 0 && _x < _n - 1)), _dy = (_land[_i + _n * (_y < _n - 1)] - _land[_i - _n * (_y > 0)]) / _unit / (1 + (_y > 0 && _y < _n - 1));
        var _l = 127 / sqrt(1 + _dx * _dx + _dy * _dy);
        buffer_write(_out, buffer_u8, 128 - _dx * _l);
        buffer_write(_out, buffer_u8, 128 - _dy * _l);
    }
    return _out;
}

/// A smooth way through points: _t from 0 to the number of points - 1
function show_path(_points, _t)
{
    var _n = array_length(_points), _i = clamp(floor(_t), 0, _n - 2), _f = clamp(_t - _i, 0, 1), _out = [];
    var _p = [_points[max(0, _i - 1)], _points[_i], _points[_i + 1], _points[min(_n - 1, _i + 2)]];
    for (var _k = 0; _k < array_length(_p[0]); _k++)
    {
        var _a = _p[0][_k], _b = _p[1][_k], _c = _p[2][_k], _d = _p[3][_k];
        _out[_k] = 0.5 * (2 * _b + (_c - _a) * _f + (2 * _a - 5 * _b + 4 * _c - _d) * _f * _f + (3 * _b - _a - 3 * _c + _d) * _f * _f * _f);
    }
    return _out;
}

function PageShow(_film = "") constructor
{
    title = "";
    seconds = 12;
    help = "";
    film = _film;
    small = os_browser != browser_not_a_browser || DEMO_TOUCH;
    terrain = terrain_open(terrain_included_file("island.gmterrain"), true);
    view = terrain_view_create(terrain, demo_grounds());
    view.shader = shd_tr_show;
    var _way = 200, _up = 9;
    view.sun = [dcos(_way) * dcos(_up), dsin(_way) * dcos(_up), dsin(_up)];
    view.sun_colour = [4.3, 2.15, 0.80];
    view.ambient = [0.15, 0.22, 0.38];
    camera = new DemoCamera();
    time = 0;
    hills = -1;
    hills_bytes = -1;
    mirror = -1;
    update_ms = 0;
    mirrored = 0;
    tree = demo_tree_model();
    rock = demo_rock_model();
    grass = demo_grass_model();
    var _o = new TerrainScatter();
    _o.spacing = 9; _o.density = 0.75; _o.layer = 0; _o.weight = 0.75; _o.low = 9; _o.high = 190; _o.slope_high = 30;
    _o.scale_low = 0.8; _o.scale_high = 1.9; _o.clump = 0.85; _o.clump_size = 110; _o.seed = 5;
    trees = terrain_props_create(view, tree, DEMO_STRIDE, demo_format(), _o, small ? 500 : 1900);
    trees.piece = 128;
    trees.per_frame = film == "" ? 2 : 400;
    _o = new TerrainScatter();
    _o.spacing = 24; _o.density = 0.5; _o.low = 2; _o.slope_high = 38; _o.scale_low = 0.35; _o.scale_high = 2.2; _o.seed = 9; _o.sink = 0.1;
    rocks = terrain_props_create(view, rock, DEMO_STRIDE, demo_format(), _o, small ? 250 : 500);
    rocks.lean = 0.7;
    rocks.per_frame = trees.per_frame;
    // x, y, height above the land or sea, yaw, pitch
    route = [[2820, 2330, 34, 184, 1], [2420, 2330, 40, 193, -1], [1960, 2400, 46, 203, -2], [1500, 2430, 40, 208, -2], [1080, 2330, 30, 203, -1], [700, 2210, 26, 199, 0], [380, 2100, 16, 200, 2]];

    static height = function(_x, _y) { return max(0, terrain_get_height(terrain, clamp(_x, 0, 4096), clamp(_y, 0, 4096))); };

    static step = function()
    {
        if (!terrain_is_ready(terrain)) { if (terrain_exists(terrain)) terrain_update(terrain, 4); return; }
        if (hills_bytes == -1) hills_bytes = show_hills(terrain, view.sun);
        time += film == "" ? min(0.05, delta_time / 1000000) : 1 / 60;
        var _c = camera, _long = film == "" ? 16 : 12.5, _t = film == "" ? 0.5 - 0.5 * cos(time * pi / _long / 1.5) : clamp(time / _long, 0, 1), _p = show_path(route, _t * (array_length(route) - 1));
        // the height of the land around, so that the flight is smooth where the land is not
        var _high = 0;
        for (var _i = -3; _i <= 3; _i++) for (var _k = -3; _k <= 3; _k++) _high += height(_p[0] + _i * 50, _p[1] + _k * 50) / 49;
        _c.x = _p[0];
        _c.y = _p[1];
        _c.z = max(_high + _p[2], height(_p[0], _p[1]) + 6);
        _c.yaw = _p[3];
        _c.pitch = _p[4];
        _c.fov = 58;
        _c.place();
        var _start = get_timer();
        terrain_view_update(view, _c.x, _c.y, _c.z, _c.view, _c.projection);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.1);
        trees.update(_c.x, _c.y);
        rocks.update(_c.x, _c.y);
    };

    static light = function(_shader)
    {
        shader_set_uniform_f(shader_get_uniform(_shader, "u_place"), 1 / 4096, SHOW_HIGH, time * 0.03, time * 0.02);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_mist"), 0.00135, 0.021, 0.000028, mirrored);
        var _s = shader_get_sampler_index(_shader, "u_hills");
        texture_set_stage(_s, surface_get_texture(hills));
        gpu_set_texfilter_ext(_s, true);
        gpu_set_texrepeat_ext(_s, false);
    };

    static world = function()
    {
        // the sky
        gpu_set_cullmode(cull_noculling);
        gpu_set_zwriteenable(false);
        gpu_set_ztestenable(false);
        demo_light(shd_tr_show_sky, view, time);
        light(shd_tr_show_sky);
        matrix_set(matrix_world, matrix_build(view.camera[0], view.camera[1], view.camera[2], 0, 0, 0, 100, 100, 100));
        vertex_submit(demo_cube(), pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        // the land
        view.prepare = function() { light(shd_tr_show); };
        gpu_set_cullmode(mirrored ? cull_clockwise : cull_counterclockwise);
        terrain_view_draw(view);
        gpu_set_cullmode(cull_noculling);
        var _props = [trees, rocks];
        for (var _i = 0; _i < 2; _i++)
        {
            demo_light(shd_tr_show_props, view, time);
            light(shd_tr_show_props);
            shader_set_uniform_f(shader_get_uniform(shd_tr_show_props, "u_fade"), _props[_i].distance * 0.8, _props[_i].distance);
            _props[_i].draw(-1, camera.x, camera.y, camera.dir[0], camera.dir[1]);
            shader_reset();
        }
    };

    static draw = function()
    {
        if (camera.view == undefined || view.info == undefined) return;
        if (!surface_exists(hills)) { hills = surface_create(SHOW_POINTS, SHOW_POINTS); buffer_set_surface(hills_bytes, hills, 0); }
        var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface);
        gpu_set_blendenable(false);
        if (!small)
        {
            if (surface_exists(mirror) && surface_get_width(mirror) != _w) surface_free(mirror);
            if (!surface_exists(mirror)) mirror = surface_create(_w, _h);
            surface_set_target(mirror);
            draw_clear(c_black);
            camera.apply();
            matrix_set(matrix_view, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1), camera.view));
            view.camera[2] = -view.camera[2]; // the eye in the mirror
            mirrored = 1;
            world();
            mirrored = 0;
            view.camera[2] = -view.camera[2];
            surface_reset_target();
        }
        camera.apply();
        world();
        demo_light(shd_tr_show_sea, view, time);
        light(shd_tr_show_sea);
        shader_set_uniform_f(shader_get_uniform(shd_tr_show_sea, "u_view"), 1 / _w, 1 / _h, !small);
        var _s = shader_get_sampler_index(shd_tr_show_sea, "u_mirror");
        texture_set_stage(_s, small ? surface_get_texture(hills) : surface_get_texture(mirror));
        gpu_set_texfilter_ext(_s, true);
        matrix_set(matrix_world, matrix_build(view.camera[0], view.camera[1], 0, 0, 0, 0, 12000, 12000, 1));
        vertex_submit(demo_square(), pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        gpu_set_blendenable(true);
    };

    static gui = function()
    {
        if (view.info == undefined) { demo_text(24, 120, "Loading the map...", #ffd166, 1.4); return; }
        demo_text(24, DEMO_H - 34, $"{view.triangles} triangles of land in {view.draws} draws, {trees.count} trees    {string_format(update_ms, 1, 2)} ms for the land each frame    {fps} fps", #e2ecf5);
    };

    static clean = function()
    {
        trees.destroy(); rocks.destroy();
        terrain_view_destroy(view);
        terrain_destroy(terrain);
        buffer_delete(tree); buffer_delete(rock); buffer_delete(grass);
        if (hills_bytes != -1) buffer_delete(hills_bytes);
        if (surface_exists(hills)) surface_free(hills);
        if (surface_exists(mirror)) surface_free(mirror);
    };
}
