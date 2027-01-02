// What the demo's rich pages share (canyon, meteors, valley, levels): light with shadows that follow the sculpting, mist, water with a
// mirror, dust and fire, and the camera's glow. Part of the demo, not of the extension: copy it if you like it. The land, its levels of
// detail, its paint and everything that grows on it come from the extension.
//
// Shadows: the heights of the land go into a texture (terrain_read_heights), trees and models are drawn over it from above, and
// shd_tr_rich_shade works out for every place how high the shadow reaches there. So a mountain's shadow grows with the mountain.

/// Land from shd_tr_rich_make: which 0 canyon, 1 plain, 2 valley. _n points of a side, 1.0 = _high units
function stage_make_land(_terrain, _which, _n, _high)
{
    var _s = surface_create(_n / 2, _n), _dot = surface_create(1, 1), _b = buffer_create(_n * _n * 2, buffer_fixed, 1);
    gpu_set_blendenable(false);
    surface_set_target(_s);
    shader_set(shd_tr_rich_make);
    shader_set_uniform_f(shader_get_uniform(shd_tr_rich_make, "u_make"), _which, _n, _n / 2);
    draw_surface_stretched(_dot, 0, 0, _n / 2, _n);
    shader_reset();
    surface_reset_target();
    gpu_set_blendenable(true);
    buffer_get_surface(_b, _s, 0);
    terrain_import(_terrain, _b, 0, TerrainFormat.U16, _n, _n, 0, _high);
    buffer_delete(_b);
    surface_free(_s);
    surface_free(_dot);
}

/// A rule in one line
function stage_rule(_terrain, _layer, _fields)
{
    var _r = new TerrainRule(), _names = variable_struct_get_names(_fields);
    for (var _i = 0; _i < array_length(_names); _i++) variable_struct_set(_r, _names[_i], variable_struct_get(_fields, _names[_i]));
    terrain_rule_add(_terrain, _layer, _r);
}
function stage_scatter(_fields)
{
    var _r = new TerrainScatter(), _names = variable_struct_get_names(_fields);
    for (var _i = 0; _i < array_length(_names); _i++) variable_struct_set(_r, _names[_i], variable_struct_get(_fields, _names[_i]));
    return _r;
}
function stage_ease(_t) { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); }
/// The same number for the same seed, 0 to 1
function stage_dice(_i) { var _f = sin(_i * 127.1 + 3.7) * 43758.5453; return _f - floor(_f); }

/// A matrix for a model whose nose is along +x: way and climb in degrees, _roll leans it to its +y side
function stage_matrix(_x, _y, _z, _yaw, _pitch, _roll, _scale)
{
    var _a = dcos(_yaw), _b = dsin(_yaw), _c = dcos(_pitch), _d = dsin(_pitch), _e = dcos(_roll), _f = dsin(_roll), _s = _scale;
    var _u = [-_a * _d, -_b * _d, _c];
    return [_a * _c * _s, _b * _c * _s, _d * _s, 0,
            (-_b * _e - _u[0] * _f) * _s, (_a * _e - _u[1] * _f) * _s, -_u[2] * _f * _s, 0,
            (_u[0] * _e - _b * _f) * _s, (_u[1] * _e + _a * _f) * _s, _u[2] * _e * _s, 0,
            _x, _y, _z, 1];
}

/// Dust, fire, sparks and rain. Each: x, y, z, vx, vy, vz, radius, grows, life, colour, strength, kind, falls
function TrPuffs() constructor
{
    list = [];
    vb = vertex_create_buffer();
    static format = function()
    {
        static _format = undefined;
        if (_format == undefined)
        {
            vertex_format_begin();
            vertex_format_add_position_3d();
            vertex_format_add_normal();
            vertex_format_add_colour();
            vertex_format_add_texcoord();
            _format = vertex_format_end();
        }
        return _format;
    };
    static add = function(_x, _y, _z, _vx, _vy, _vz, _radius, _grows, _life, _colour, _strength, _kind = 0, _falls = 0, _slows = 1.2)
    {
        array_push(list, { px: _x, py: _y, pz: _z, vx: _vx, vy: _vy, vz: _vz, radius: _radius, grows: _grows, life: _life, age: 0, tone: _colour, strength: _strength, kind: _kind, falls: _falls, slows: _slows, own: random(1), far: 0 });
    };
    static step = function(_dt)
    {
        for (var _i = array_length(list) - 1; _i >= 0; _i--)
        {
            var _p = list[_i];
            _p.age += _dt;
            if (_p.age >= _p.life) { list[_i] = list[array_length(list) - 1]; array_pop(list); continue; }
            var _k = exp(-_p.slows * _dt);
            _p.vx *= _k; _p.vy *= _k; _p.vz = _p.vz * _k - _p.falls * _dt;
            _p.px += _p.vx * _dt; _p.py += _p.vy * _dt; _p.pz += _p.vz * _dt;
            _p.radius += _p.grows * _dt;
            _p.grows *= exp(-0.9 * _dt);
        }
    };
    static draw = function(_stage, _camera)
    {
        var _n = array_length(list);
        if (_n == 0) return;
        for (var _i = 0; _i < _n; _i++) { var _p = list[_i]; _p.far = (_p.px - _camera.x) * _camera.dir[0] + (_p.py - _camera.y) * _camera.dir[1] + (_p.pz - _camera.z) * _camera.dir[2]; }
        array_sort(list, function(_a, _b) { return sign(_b.far - _a.far); });
        static _cx = [-1, 1, 1, -1, 1, -1], _cy = [-1, -1, 1, -1, 1, 1];
        vertex_begin(vb, format());
        for (var _i = 0; _i < _n; _i++)
        {
            var _p = list[_i], _t = _p.age / _p.life, _a = _p.strength * min(1, _t * 14) * (1 - _t) * (_p.kind == 0 ? (1 - _t * 0.3) : 1);
            if (_p.far < 0.5) continue;
            for (var _k = 0; _k < 6; _k++)
            {
                vertex_position_3d(vb, _p.px, _p.py, _p.pz);
                vertex_normal(vb, _cx[_k], _cy[_k], _p.radius);
                vertex_colour(vb, _p.tone, _a);
                vertex_texcoord(vb, _p.kind, _p.own);
            }
        }
        vertex_end(vb);
        var _s = shd_tr_rich_puff, _yaw = _camera.yaw, _pitch = _camera.pitch;
        _stage.set(_s);
        shader_set_uniform_f(shader_get_uniform(_s, "u_right"), -dsin(_yaw), dcos(_yaw), 0);
        shader_set_uniform_f(shader_get_uniform(_s, "u_up"), -dcos(_yaw) * dsin(_pitch), -dsin(_yaw) * dsin(_pitch), dcos(_pitch));
        shader_set_uniform_f(shader_get_uniform(_s, "u_side"), -dsin(_yaw), dcos(_yaw), 0);
        shader_set_uniform_f(shader_get_uniform(_s, "u_tall"), -dcos(_yaw) * dsin(_pitch), -dsin(_yaw) * dsin(_pitch), dcos(_pitch));
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        gpu_set_zwriteenable(false);
        vertex_submit(vb, pr_trianglelist, -1);
        gpu_set_zwriteenable(true);
        gpu_set_blendmode(bm_normal);
        gpu_set_blendenable(false);
        shader_reset();
    };
    static clean = function() { vertex_delete_buffer(vb); };
}

/// The stage of a page. _size: units along a side of the map, _texels: of the picture with the shadows
function TrStage(_terrain, _size) constructor
{
    terrain = _terrain;
    size = _size;
    land_shader = os_type == os_android && os_browser == browser_not_a_browser ? shd_tr_rich_android : shd_tr_rich;
    small = os_browser != browser_not_a_browser || DEMO_TOUCH;
    view = terrain_view_create(_terrain, demo_grounds());
    view.shader = land_shader;
    view.cliff = 1;
    var _me = self;
    view.prepare = method(_me, function() { ready(land_shader); land_ready(); });
    time = 0;
    sun_way = 200; sun_up = 20;
    sun_colour = [3.4, 2.7, 1.9];
    ambient = [0.20, 0.28, 0.42];
    sky_low = [0.75, 0.62, 0.50];
    sky_high = [0.10, 0.22, 0.48];
    mist = [0.0012, 0.02, 0, 0.00003]; // how thick, how fast it thins with height, where it begins, haze everywhere
    clouds = [0.50, 1, 0, 0];          // how few, how bright, stars, 1 = the dark page with lines
    shadows_of_clouds = 0;
    tints = [[1, 1, 1], [0.34, 0.31, 0.28], [1, 1, 1], [1, 1, 1]];
    rock = [0.4, 7, 7, 1.1];           // stripes, units of one, size of the bumps, how deep
    hot = [[0, 0, 1, 0], [0, 0, 1, 0], [0, 0, 1, 0]];
    lines = [0, 0, 0, 0];
    lamp = [0, 0, 0, 1];
    lamp_colour = [0, 0, 0];
    leaf = [0.5, 0.2, 0.05, 0];        // autumn
    snow = [1000, 0];                  // snow on the trees above this height
    water = undefined;                 // { level, deep, shallow, river }
    glow = 0.55;
    things = [];                       // models: { vb, matrix, shine, casts }
    props = [];                        // what terrain_props_create made
    puffs = new TrPuffs();
    texels = small ? 1024 : 2048;
    float_ok = surface_format_is_supported(surface_rgba32float) && surface_format_is_supported(surface_r32float);
    heights = -1; tall = -1; hills = -1; other1 = -1; mirror = -1; bright1 = -1; bright2 = -1; bright3 = -1;
    bytes = -1;
    points = 0;
    across = [1, 0, 0]; // one pixel of the picture, to the right and up, 1 unit away
    upward = [0, 0, 1];
    mirrored = 0;
    dirty = true;
    update_ms = 0;

    static sun = function() { return [dcos(sun_way) * dcos(sun_up), dsin(sun_way) * dcos(sun_up), dsin(sun_up)]; };
    static thing = function(_vb, _shine, _casts = true)
    {
        var _t = { vb: _vb, matrix: matrix_build_identity(), shine: _shine, casts: _casts, shown: true };
        array_push(things, _t);
        return _t;
    };
    static grow = function(_model, _fields, _distance, _piece)
    {
        var _p = terrain_props_create(view, _model, DEMO_STRIDE, demo_format(), stage_scatter(_fields), _distance);
        _p.piece = _piece;
        array_push(props, _p);
        return _p;
    };

    /// The land, the props and the light for a camera. Not inside a surface
    static update = function(_c, _dt)
    {
        time += _dt;
        view.sun = sun();
        view.sun_colour = sun_colour;
        view.ambient = ambient;
        var _start = get_timer();
        terrain_view_update(view, _c.x, _c.y, _c.z, _c.view, _c.projection);
        // one call copies at most 16 blocks, the nearest first. In a film each picture must be complete, so go on until none is waiting
        if (view.blocks_per_frame >= 1024 && view.far_layers != undefined)
        {
            var _maps = [view.near_layers, view.near_normals, view.far_layers, view.far_normals];
            for (var _i = 0; _i < 4; _i++) for (var _k = 0; _k < 64 && terrain_texture_get_info(terrain, _maps[_i].number).blocks_waiting > 0; _k++) _maps[_i].update(_c.x, _c.y, 16);
        }
        for (var _i = 0; _i < array_length(props); _i++) props[_i].update(_c.x, _c.y);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.1);
        if (view.changes != undefined && view.changes.any) dirty = true;
        puffs.step(_dt);
    };

    static __surface = function(_s, _w, _h, _format)
    {
        if (surface_exists(_s) && surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s;
        if (surface_exists(_s)) surface_free(_s);
        var _old = surface_get_depth_disable();
        surface_depth_disable(true);
        _s = surface_create(_w, _h, _format);
        surface_depth_disable(_old);
        dirty = true;
        return _s;
    };

    /// Heights, what stands on the land, and from that the shadows
    static shade = function()
    {
        if (view.info == undefined) return;
        if (!float_ok)
        {
            if (!surface_exists(hills)) { hills = surface_create(4, 4); surface_set_target(hills); draw_clear_alpha(c_black, 1); surface_reset_target(); }
            return;
        }
        points = view.info.cells_x;
        heights = __surface(heights, points, points, surface_r32float);
        tall = __surface(tall, texels, texels, surface_rgba32float);
        hills = __surface(hills, texels, texels, surface_rgba32float);
        gpu_set_blendenable(false);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_texfilter(true);
        if (dirty)
        {
            if (bytes == -1) bytes = __terrain_buffer(points * points * 4);
            if (!terrain_is_loaded(terrain, 0, 0, size, size)) terrain_load_all(terrain);
            terrain_read_heights(terrain, 0, 0, points, points, bytes, 0);
            buffer_set_surface(bytes, heights, 0);
            dirty = false;
        }
        surface_set_target(tall);
        draw_clear_alpha(c_black, 1);
        shader_set(shd_tr_rich_copy);
        draw_surface_stretched(heights, 0, 0, texels, texels);
        shader_reset();
        // things: the highest one wins, and the land's own height stays as it is
        gpu_set_blendenable(true);
        gpu_set_blendequation(bm_eq_max);
        gpu_set_blendmode_ext(bm_one, bm_one);
        gpu_set_colorwriteenable(false, true, false, false);
        shader_set(shd_tr_rich_tall);
        var _u = shader_get_uniform(shd_tr_rich_tall, "u_row"), _k = texels / size, _o = 0.5 * texels / points, _flat = matrix_build(_o, _o, 0, 0, 0, 0, _k, _k, 0.001);
        matrix_set(matrix_world, _flat);
        shader_set_uniform_f(_u, 0, 0, 1, 0);
        for (var _i = 0; _i < array_length(props); _i++) if (props[_i][$ "casts"] ?? true) props[_i].draw(-1, 0, 0);
        for (var _i = 0; _i < array_length(things); _i++)
        {
            var _t = things[_i];
            if (!_t.casts || !_t.shown) continue;
            var _m = _t.matrix;
            matrix_set(matrix_world, matrix_multiply(_m, _flat));
            shader_set_uniform_f(_u, _m[2], _m[6], _m[10], _m[14]);
            vertex_submit(_t.vb, pr_trianglelist, -1);
        }
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        gpu_set_colorwriteenable(true, true, true, true);
        gpu_set_blendequation(bm_eq_add);
        gpu_set_blendmode(bm_normal);
        gpu_set_blendenable(false);
        surface_reset_target();

        // the shadows: see the shader
        var _way = shader_get_uniform(shd_tr_rich_shade, "u_way"), _pass = shader_get_uniform(shd_tr_rich_shade, "u_pass"), _far = size / texels, _steps = 0;
        while (_far * power(2, _steps) < size) _steps++;
        other1 = __surface(other1, texels, texels, surface_rgba32float);
        for (var _i = 0; _i <= _steps + 1; _i++)
        {
            var _last = _i == _steps + 1, _long = _i == 0 ? _far : _far * power(2, _i - 1), _from = _i == 0 ? tall : ((_i & 1) == (_steps & 1) ? hills : other1), _to = _i == 0 ? ((_steps & 1) ? hills : other1) : (_from == hills ? other1 : hills);
            surface_set_target(_to);
            shader_set(shd_tr_rich_shade);
            shader_set_uniform_f(_way, dcos(sun_way) * _long / size, dsin(sun_way) * _long / size, dtan(max(1, sun_up)) * _long, _long);
            shader_set_uniform_f(_pass, _i == 0 ? 0 : (_last ? 2 : 1), 1 / size);
            draw_surface(_from, 0, 0);
            shader_reset();
            surface_reset_target();
        }
        gpu_set_blendenable(true);
    };

    /// Uniforms that all rich shaders have
    static ready = function(_s)
    {
        static _all = {};
        var _k = string(real(_s));
        if (!variable_struct_exists(_all, _k))
        {
            var _names = ["u_eye", "u_sun", "u_sun_colour", "u_ambient", "u_time", "u_place", "u_air", "u_sky_low", "u_sky_high", "u_lamp", "u_lamp_colour", "u_water"], _list = [];
            for (var _i = 0; _i < array_length(_names); _i++) array_push(_list, shader_get_uniform(_s, _names[_i]));
            array_push(_list, shader_get_sampler_index(_s, "u_hills"));
            variable_struct_set(_all, _k, _list);
        }
        var _u = variable_struct_get(_all, _k), _d = sun();
        shader_set_uniform_f(_u[0], view.camera[0], view.camera[1], view.camera[2]);
        shader_set_uniform_f(_u[1], _d[0], _d[1], _d[2]);
        shader_set_uniform_f(_u[2], sun_colour[0], sun_colour[1], sun_colour[2]);
        shader_set_uniform_f(_u[3], ambient[0], ambient[1], ambient[2]);
        shader_set_uniform_f(_u[4], time);
        shader_set_uniform_f(_u[5], 1 / size, 0.5 / max(1, points), float_ok, shadows_of_clouds);
        shader_set_uniform_f(_u[6], mist[0], mist[1], mist[2], mist[3]);
        shader_set_uniform_f(_u[7], sky_low[0], sky_low[1], sky_low[2]);
        shader_set_uniform_f(_u[8], sky_high[0], sky_high[1], sky_high[2]);
        shader_set_uniform_f(_u[9], lamp[0], lamp[1], lamp[2], lamp[3]);
        shader_set_uniform_f(_u[10], lamp_colour[0], lamp_colour[1], lamp_colour[2]);
        shader_set_uniform_f(_u[11], water == undefined ? -1000 : water.level, mirrored);
        texture_set_stage(_u[12], surface_get_texture(hills));
        gpu_set_texfilter_ext(_u[12], true);
        gpu_set_texrepeat_ext(_u[12], false);
    };
    static set = function(_s) { shader_set(_s); ready(_s); };
    static land_ready = function()
    {
        var _s = land_shader;
        for (var _i = 0; _i < 4; _i++) shader_set_uniform_f(shader_get_uniform(_s, "u_tint" + string(_i)), tints[_i][0], tints[_i][1], tints[_i][2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_rock"), rock[0], rock[1], rock[2], rock[3]);
        var _names = ["u_hot", "u_hot2", "u_hot3"];
        for (var _i = 0; _i < 3; _i++) shader_set_uniform_f(shader_get_uniform(_s, _names[_i]), hot[_i][0], hot[_i][1], hot[_i][2], hot[_i][3]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_lines"), lines[0], lines[1], lines[2], lines[3]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_across"), across[0], across[1], across[2], view.info.cell_size); // these two are only for Android
        shader_set_uniform_f(shader_get_uniform(_s, "u_upward"), upward[0], upward[1], upward[2]);
    };

    static __world = function(_c)
    {
        gpu_set_cullmode(cull_noculling);
        gpu_set_zwriteenable(false);
        gpu_set_ztestenable(false);
        set(shd_tr_rich_sky);
        shader_set_uniform_f(shader_get_uniform(shd_tr_rich_sky, "u_clouds"), clouds[0], clouds[1], clouds[2], clouds[3]);
        matrix_set(matrix_world, matrix_build(view.camera[0], view.camera[1], view.camera[2], 0, 0, 0, 100, 100, 100));
        vertex_submit(demo_cube(), pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(mirrored ? cull_clockwise : cull_counterclockwise);
        terrain_view_draw(view);
        gpu_set_cullmode(cull_noculling);
        var _s = shd_tr_rich_props, _fade = shader_get_uniform(_s, "u_fade");
        set(_s);
        shader_set_uniform_f(shader_get_uniform(_s, "u_clock"), time);
        shader_set_uniform_f(shader_get_uniform(_s, "u_leaf"), leaf[0], leaf[1], leaf[2], leaf[3]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_snow"), snow[0], snow[1]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_dry"), lines[0], lines[1], lines[2], lines[3]);
        for (var _i = 0; _i < array_length(props); _i++)
        {
            if (!(props[_i][$ "shown"] ?? true)) continue;
            shader_set_uniform_f(_fade, props[_i].distance * 0.8, props[_i].distance, 0);
            props[_i].draw(-1, _c.x, _c.y, _c.dir[0], _c.dir[1]);
        }
        for (var _i = 0; _i < array_length(things); _i++)
        {
            var _t = things[_i];
            if (!_t.shown) continue;
            shader_set_uniform_f(_fade, 20000, 30000, max(0.001, _t.shine));
            matrix_set(matrix_world, _t.matrix);
            vertex_submit(_t.vb, pr_trianglelist, -1);
        }
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
    };

    /// Everything, into the surface that is set (the application surface)
    static draw = function(_c)
    {
        if (view.info == undefined || _c.view == undefined) return;
        shade();
        var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface);
        var _pixel = 2 * dtan(_c.fov / 2) / _h;
        across = [-dsin(_c.yaw) * _pixel, dcos(_c.yaw) * _pixel, 0];
        upward = [-dcos(_c.yaw) * dsin(_c.pitch) * _pixel, -dsin(_c.yaw) * dsin(_c.pitch) * _pixel, dcos(_c.pitch) * _pixel];
        gpu_set_blendenable(false);
        if (water != undefined && !small && lines[3] == 0)
        {
            if (surface_exists(mirror) && surface_get_width(mirror) != _w) surface_free(mirror);
            if (!surface_exists(mirror)) mirror = surface_create(_w, _h);
            surface_set_target(mirror);
            draw_clear(c_black);
            _c.apply();
            matrix_set(matrix_view, matrix_multiply(matrix_build(0, 0, water.level * 2, 0, 0, 0, 1, 1, -1), _c.view));
            view.camera[2] = water.level * 2 - view.camera[2]; // the eye in the mirror
            mirrored = 1;
            __world(_c);
            mirrored = 0;
            view.camera[2] = water.level * 2 - view.camera[2];
            surface_reset_target();
        }
        _c.apply();
        __world(_c);
        if (water != undefined)
        {
            var _s = shd_tr_rich_sea, _has = surface_exists(mirror) && lines[3] == 0;
            set(_s);
            shader_set_uniform_f(shader_get_uniform(_s, "u_view"), 1 / _w, 1 / _h, _has, water.river);
            shader_set_uniform_f(shader_get_uniform(_s, "u_fine"), _pixel);
            shader_set_uniform_f(shader_get_uniform(_s, "u_deep"), water.deep[0], water.deep[1], water.deep[2]);
            shader_set_uniform_f(shader_get_uniform(_s, "u_shallow"), water.shallow[0], water.shallow[1], water.shallow[2]);
            shader_set_uniform_f(shader_get_uniform(_s, "u_dry"), lines[0], lines[1], lines[2], lines[3]);
            var _m = shader_get_sampler_index(_s, "u_mirror");
            texture_set_stage(_m, surface_get_texture(_has ? mirror : hills));
            gpu_set_texfilter_ext(_m, true);
            matrix_set(matrix_world, matrix_build(view.camera[0], view.camera[1], water.level, 0, 0, 0, 14000, 14000, 1));
            vertex_submit(demo_square(), pr_trianglelist, -1);
            matrix_set(matrix_world, matrix_build_identity());
            shader_reset();
        }
        puffs.draw(self, _c);
        gpu_set_blendenable(true);
        __glow(_w, _h);
    };

    /// Bright places spill light over what is around them
    static __glow = function(_w, _h)
    {
        if (glow <= 0) return;
        var _view = matrix_get(matrix_view), _projection = matrix_get(matrix_projection);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_blendenable(false);
        gpu_set_texfilter(true);
        var _u = shader_get_uniform(shd_tr_rich_glow, "u_dir"), _a = _w div 4, _b = _h div 4;
        bright1 = __surface(bright1, _a, _b, surface_rgba8unorm);
        bright2 = __surface(bright2, _a, _b, surface_rgba8unorm);
        bright3 = __surface(bright3, _a div 4, _b div 4, surface_rgba8unorm);
        var _to = [bright1, bright2, bright1, bright3], _from = [application_surface, bright1, bright2, bright1];
        var _dir = [[0.5 / _a, 0, 1], [0, 1 / _b, 0], [1 / _a, 0, 0], [2.5 / _a, 2.5 / _b, 0]];
        for (var _i = 0; _i < 4; _i++)
        {
            surface_set_target(_to[_i]);
            shader_set(shd_tr_rich_glow);
            shader_set_uniform_f(_u, _dir[_i][0], _dir[_i][1], _dir[_i][2]);
            draw_surface_stretched(_from[_i], 0, 0, surface_get_width(_to[_i]), surface_get_height(_to[_i]));
            shader_reset();
            surface_reset_target();
        }
        surface_set_target(application_surface);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_colour);
        var _v = floor(255 * clamp(glow, 0, 1)), _tone = make_colour_rgb(_v, _v, _v);
        draw_surface_stretched_ext(bright1, 0, 0, _w, _h, _tone, 1);
        draw_surface_stretched_ext(bright3, 0, 0, _w, _h, _tone, 1);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        gpu_set_texfilter(false);
        matrix_set(matrix_view, _view);
        matrix_set(matrix_projection, _projection);
    };

    static clean = function()
    {
        for (var _i = 0; _i < array_length(props); _i++) props[_i].destroy();
        terrain_view_destroy(view);
        terrain_destroy(terrain);
        puffs.clean();
        var _s = [heights, tall, hills, mirror, bright1, bright2, bright3, other1];
        for (var _i = 0; _i < 8; _i++) if (surface_exists(_s[_i])) surface_free(_s[_i]);
        if (bytes != -1) buffer_delete(bytes);
    };
}
