// The autotest: every function, against a slow and simple reference written in GML, and checksums that must be the same on every platform.

/// The same land as the extension's, kept in a plain array and changed the obvious way
function TrReference(_w, _h, _cell) constructor
{
    w = _w; h = _h; cell = _cell;
    z = array_create((_w + 1) * (_h + 1), 0);
    static at = function(_x, _y) { return z[clamp(_y, 0, h) * (w + 1) + clamp(_x, 0, w)]; };
    /// The height on one of the cell's two triangles
    static height = function(_x, _y)
    {
        _x = clamp(_x / cell, 0, w); _y = clamp(_y / cell, 0, h);
        var _i = min(floor(_x), w - 1), _j = min(floor(_y), h - 1), _u = _x - _i, _v = _y - _j;
        var _a = at(_i, _j), _b = at(_i + 1, _j), _c = at(_i, _j + 1), _d = at(_i + 1, _j + 1);
        return _u + _v <= 1 ? _a + (_b - _a) * _u + (_c - _a) * _v : _d + (_c - _d) * (1 - _u) + (_b - _d) * (1 - _v);
    };
    static weight = function(_px, _py, _x, _y, _radius, _hard)
    {
        var _q = point_distance(_px, _py, _x, _y) / _radius;
        if (_q >= 1) return 0;
        if (_q <= _hard) return 1;
        var _t = (_q - _hard) / (1 - _hard);
        return 1 - _t * _t * (3 - 2 * _t);
    };
    static raise = function(_x, _y, _radius, _hard, _amount)
    {
        for (var _j = 0; _j <= h; _j++) for (var _i = 0; _i <= w; _i++) z[_j * (w + 1) + _i] += _amount * weight(_i * cell, _j * cell, _x, _y, _radius, _hard);
    };
    static flatten = function(_x, _y, _radius, _hard, _height, _strength)
    {
        for (var _j = 0; _j <= h; _j++) for (var _i = 0; _i <= w; _i++)
        {
            var _k = _j * (w + 1) + _i;
            z[_k] += (_height - z[_k]) * weight(_i * cell, _j * cell, _x, _y, _radius, _hard) * _strength;
        }
    };
    /// The nearest triangle that a line hits, by trying all of them. -1 = none
    static ray = function(_ox, _oy, _oz, _dx, _dy, _dz)
    {
        var _best = -1;
        for (var _j = 0; _j < h; _j++) for (var _i = 0; _i < w; _i++) for (var _t = 0; _t < 2; _t++)
        {
            // corner a, and the other two
            var _ax = _t ? _i + 1 : _i, _ay = _t ? _j + 1 : _j, _az = at(_ax, _ay);
            var _e1x = (_t ? -1 : 1) * cell, _e1z = at(_t ? _i : _i + 1, _ay) - _az, _e2y = (_t ? -1 : 1) * cell, _e2z = at(_ax, _t ? _j : _j + 1) - _az;
            // Moeller, Trumbore
            var _px = -_dz * _e2y, _py = _dz * 0 - _dx * _e2z, _pz = _dx * _e2y;
            _px = _dy * _e2z - _dz * _e2y;
            var _det = _e1x * _px + _e1z * _pz;
            if (abs(_det) == 0) continue;
            var _sx = _ox - _ax * cell, _sy = _oy - _ay * cell, _sz = _oz - _az;
            var _u = (_sx * _px + _sy * _py + _sz * _pz) / _det;
            if (_u < -0.0000001 || _u > 1.0000001) continue;
            var _qx = -_sy * 0 + _sy * _e1z, _qy = _sz * _e1x - _sx * _e1z, _qz = -_sy * _e1x;
            var _v = (_dx * _qx + _dy * _qy + _dz * _qz) / _det;
            if (_v < -0.0000001 || _u + _v > 1.0000001) continue;
            var _d = (_e2y * _qy + _e2z * _qz) / _det;
            if (_d >= 0 && (_best < 0 || _d < _best)) _best = _d;
        }
        return _best;
    };
}

function TrTests() constructor
{
    passed = 0;
    failed = 0;
    lines = [];
    sums = "";
    done = false;
    at = 0;
    frames = 0;
    web = os_browser != browser_not_a_browser;

    static ok = function(_name, _true, _detail = undefined)
    {
        if (_true) passed++;
        else
        {
            failed++;
            _detail ??= terrain_last_error();
            array_push(lines, $"FAIL {_name}  {_detail}");
            show_debug_message($"TR: FAIL {_name}  {_detail}");
        }
    };
    static near = function(_name, _a, _b, _e) { ok(_name, abs(_a - _b) <= _e, $"{string_format(_a, 1, 9)} instead of {string_format(_b, 1, 9)}"); };
    static note = function(_text) { array_push(lines, _text); show_debug_message("TR: " + _text); };
    /// Checksums: the first number is what every platform must give
    /// Every platform gives these numbers (Windows, 2026-12-12; the web had the same ones)
    static sum = function(_name, _value, _expected)
    {
        sums += $"{_name} {_value}\n";
        ok($"checksum {_name}", _value == _expected, $"{_value} instead of {_expected}");
    };
    static error = function(_name, _code)
    {
        ok("error: " + _name, terrain_last_error_code() == _code && terrain_last_error() != "", $"{terrain_last_error_code()} \"{terrain_last_error()}\"");
    };
    static crc = function() { var _b = terrain_result_buffer(), _c = buffer_crc32(_b, 0, buffer_get_size(_b)); buffer_delete(_b); return _c; };

    // ------------------------------------------------------------------------------------------------------------------

    /// A phone's graphics driver can refuse what a computer's takes: the picture is then wrong without any other error
    static shaders = function()
    {
        var _list = [shd_terrain, shd_terrain_lite, shd_tr_height, shd_tr_props, shd_tr_rich, shd_tr_rich_android, shd_tr_rich_copy, shd_tr_rich_glow, shd_tr_rich_make, shd_tr_rich_props, shd_tr_rich_puff, shd_tr_rich_sea, shd_tr_rich_shade, shd_tr_rich_sky, shd_tr_rich_tall, shd_tr_show, shd_tr_show_props, shd_tr_show_sea, shd_tr_show_sky, shd_tr_sky, shd_tr_water];
        var _phone = os_type == os_android && !web;
        // the Android emulator refuses shd_tr_rich; Android uses the other one
        for (var _i = 0; _i < array_length(_list); _i++) if (!_phone || _list[_i] != shd_tr_rich) ok($"the shader {string(_list[_i])} compiles", shader_is_compiled(_list[_i]), "no");
        return true;
    };

    static basics = function()
    {
        ok("version", terrain_get_version() == "GMTerrain 1.0.0", terrain_get_version());
        ok("no terrain", !terrain_exists(0) && !terrain_exists(12345));
        terrain_get_height(12345, 0, 0);
        error("no such terrain", TerrainError.InvalidHandle);
        ok("size must be a multiple", terrain_create(100, 64, 1, 1, 32) == 0);
        error("size", TerrainError.InvalidArgument);
        ok("too many layers", terrain_create(64, 64, 1, 9, 32) == 0);
        ok("too large", terrain_create(65536, 65536, 1, 8, 64) == 0);
        error("memory", TerrainError.OutOfMemory);
        var _t = terrain_create(128, 64, 2.5, 3, 32);
        ok("create", _t > 0 && terrain_exists(_t) && terrain_is_ready(_t));
        var _i = terrain_get_info(_t);
        ok("info", _i.cells_x == 128 && _i.cells_y == 64 && _i.cell_size == 2.5 && _i.layers == 3 && _i.tile == 32 && _i.size_x == 320 && _i.size_y == 160 && _i.state == 1 && !_i.streaming, string(_i));
        ok("all tiles", _i.tiles == _i.tiles_all && _i.tiles >= 8 + 2);
        ok("flat", terrain_get_height(_t, 100, 100) == 0 && terrain_get_slope(_t, 100, 100) == 0);
        ok("layer 0 everywhere", terrain_get_weight(_t, 10, 10, 0) == 1 && terrain_get_weight(_t, 10, 10, 2) == 0);
        terrain_get_weight(_t, 10, 10, 3);
        error("no such layer", TerrainError.InvalidArgument);
        terrain_raise(_t, 10, 10, -1, 0, 5);
        error("radius", TerrainError.InvalidArgument);
        terrain_raise(_t, 10, 10, 5, 0, 0);
        terrain_raise(_t, 10, 10, 5, 0, NaN);
        ok("one number that is none says so", string_pos("not a number", terrain_last_error()) > 0, terrain_last_error());
        terrain_raise(_t, NaN, 10, 5, 0, 5);
        error("not a number", TerrainError.InvalidArgument);
        ok("errors go away", terrain_raise(_t, 10, 10, 5, 0, 0) >= 0 && terrain_last_error_code() == TerrainError.Ok && terrain_last_error() == "");
        var _b = buffer_create(16, buffer_fixed, 1);
        ok("small buffer", terrain_read_heights(_t, 0, 0, 8, 8, _b, 0) == TerrainError.BufferTooSmall);
        ok("outside", terrain_read_heights(_t, 127, 0, 3, 1, _b, 0) == TerrainError.InvalidArgument);
        buffer_delete(_b);
        ok("destroy", terrain_destroy(_t) == TerrainError.Ok && !terrain_exists(_t) && terrain_destroy(_t) == TerrainError.InvalidHandle);
        return true;
    };

    /// Edits and questions against the reference
    static heights = function()
    {
        var _w = 64, _h = 32, _c = 1.5, _t = terrain_create(_w, _h, _c, 4, 32), _r = new TrReference(_w, _h, _c), _n = (_w + 1) * (_h + 1);
        random_set_seed(7);
        var _b = buffer_create(_n * 4, buffer_fixed, 4);
        for (var _k = 0; _k < _n; _k++) buffer_write(_b, buffer_f32, sin(_k * 0.37) * 4 + random(1.5));
        buffer_seek(_b, buffer_seek_start, 0);
        for (var _k = 0; _k < _n; _k++) _r.z[_k] = buffer_read(_b, buffer_f32);
        ok("write heights", terrain_write_heights(_t, 0, 0, _w + 1, _h + 1, _b, 0) == TerrainError.Ok);
        terrain_raise(_t, 40, 20, 17, 0.3, 9); _r.raise(40, 20, 17, 0.3, 9);
        terrain_raise(_t, 3, 3, 12, 0, -6); _r.raise(3, 3, 12, 0, -6);
        terrain_flatten(_t, 60, 30, 15, 0.5, 4, 0.7); _r.flatten(60, 30, 15, 0.5, 4, 0.7);
        terrain_read_heights(_t, 0, 0, _w + 1, _h + 1, _b, 0);
        var _worst = 0;
        for (var _k = 0; _k < _n; _k++) _worst = max(_worst, abs(buffer_peek(_b, _k * 4, buffer_f32) - _r.z[_k]));
        ok("brushes like the reference", _worst * 1000 < 0.05, $"{_worst * 1000000} millionths");
        for (var _k = 0; _k < _n; _k++) _r.z[_k] = buffer_peek(_b, _k * 4, buffer_f32); // the same floats from here on

        // heights between the points
        _worst = 0;
        var _m = buffer_create(400 * 12, buffer_fixed, 4);
        for (var _k = 0; _k < 400; _k++)
        {
            buffer_write(_m, buffer_f32, random_range(-3, _w * _c + 3));
            buffer_write(_m, buffer_f32, random_range(-3, _h * _c + 3));
            buffer_write(_m, buffer_f32, 0);
        }
        ok("heights of many", terrain_get_heights(_t, _m, 0, 400, 12) == TerrainError.Ok);
        for (var _k = 0; _k < 400; _k++)
        {
            var _x = buffer_peek(_m, _k * 12, buffer_f32), _y = buffer_peek(_m, _k * 12 + 4, buffer_f32), _z = terrain_get_height(_t, _x, _y);
            _worst = max(_worst, abs(_z - _r.height(_x, _y)), abs(buffer_peek(_m, _k * 12 + 8, buffer_f32) - _z));
        }
        ok("heights like the reference", _worst * 1000 < 0.05, $"{_worst * 1000000} millionths");
        buffer_delete(_m);

        // normals at the points
        _worst = 0;
        for (var _k = 0; _k < 200; _k++)
        {
            var _i = 1 + irandom(_w - 2), _j = 1 + irandom(_h - 2), _p = terrain_sample(_t, _i * _c, _j * _c);
            var _gx = (_r.at(_i + 1, _j) - _r.at(_i - 1, _j)) / (2 * _c), _gy = (_r.at(_i, _j + 1) - _r.at(_i, _j - 1)) / (2 * _c), _l = sqrt(_gx * _gx + _gy * _gy + 1);
            _worst = max(_worst, abs(_p.normal_x + _gx / _l), abs(_p.normal_y + _gy / _l), abs(_p.normal_z - 1 / _l), abs(_p.slope - darctan(sqrt(_gx * _gx + _gy * _gy))) / 50, abs(_p.z - _r.at(_i, _j)));
        }
        ok("normals like the reference", _worst * 1000 < 0.05, $"{_worst * 1000000} millionths");
        ok("sample outside", !terrain_sample(_t, -1, 5).hit && terrain_sample(_t, 1, 5).hit);

        // rays against every triangle
        _worst = 0;
        var _hits = 0, _wrong = 0;
        for (var _k = 0; _k < 60; _k++)
        {
            var _x = random_range(-10, 106), _y = random_range(-10, 58), _z = random_range(5, 30);
            var _dx = random(_w * _c) - _x, _dy = random(_h * _c) - _y, _dz = random_range(-6, 6) - _z, _l = sqrt(_dx * _dx + _dy * _dy + _dz * _dz);
            var _p = terrain_raycast(_t, _x, _y, _z, _dx, _dy, _dz, 1000), _d = _r.ray(_x, _y, _z, _dx / _l, _dy / _l, _dz / _l);
            if (_p.hit != (_d >= 0)) { _wrong++; continue; }
            if (!_p.hit) continue;
            _hits++;
            _worst = max(_worst, abs(_p.distance - _d), abs(_p.z - _r.height(_p.x, _p.y)), abs(terrain_raycast_distance(_t, _x, _y, _z, _dx, _dy, _dz, 1000) - _d));
        }
        ok("rays like the reference", _wrong == 0 && _hits > 30 && _worst < 0.0001, $"{_wrong} wrong, {_hits} hits, {_worst}");
        ok("a ray that is too short", !terrain_raycast(_t, 50, 20, 100, 0, 0, -1, 50).hit && terrain_raycast(_t, 50, 20, 100, 0, 0, -1, 150).hit);
        ok("a ray from below", terrain_raycast(_t, 50, 20, -100, 0, 0, 1, 200).below);

        // the land as triangles
        _n = terrain_mesh_build(_t, 0, 0, _w * _c, _h * _c, 1, TerrainVertex.Normal + TerrainVertex.Colour + TerrainVertex.Texcoord);
        ok("triangles", _n == _w * _h * 6 && terrain_result_size() == _n * 36, $"{_n} vertices, {terrain_result_size()} bytes");
        _m = terrain_result_buffer();
        _worst = 0;
        var _area = 0;
        for (var _k = 0; _k < _n; _k += 3)
        {
            var _q = _k * 36;
            _worst = max(_worst, abs(buffer_peek(_m, _q + 8, buffer_f32) - _r.at(round(buffer_peek(_m, _q, buffer_f32) / _c), round(buffer_peek(_m, _q + 4, buffer_f32) / _c))));
            _area += abs((buffer_peek(_m, _q + 36, buffer_f32) - buffer_peek(_m, _q, buffer_f32)) * (buffer_peek(_m, _q + 76, buffer_f32) - buffer_peek(_m, _q + 4, buffer_f32)) - (buffer_peek(_m, _q + 72, buffer_f32) - buffer_peek(_m, _q, buffer_f32)) * (buffer_peek(_m, _q + 40, buffer_f32) - buffer_peek(_m, _q + 4, buffer_f32))) / 2;
        }
        ok("triangles on the land", _worst * 1000 < 0.05, $"{_worst * 1000000} millionths");
        near("triangles cover the map once", _area, _w * _h * _c * _c, 0.01);
        buffer_delete(_m);
        ok("half the points", terrain_mesh_build(_t, 0, 0, _w * _c, _h * _c, 2, 0) == _w * _h * 6 / 4);

        // changes and undo
        terrain_take_changes(_t);
        ok("no changes", !terrain_take_changes(_t).any);
        terrain_undo_clear(_t);
        var _before = terrain_checksum(_t);
        terrain_undo_begin(_t);
        terrain_raise(_t, 30, 15, 6, 0.5, 3);
        terrain_paint(_t, 33, 15, 6, 0.5, 2, 1);
        terrain_undo_end(_t);
        var _after = terrain_checksum(_t), _a = terrain_take_changes(_t);
        ok("changes", _a.any && _a.x1 <= 25.5 && _a.x2 >= 37.5 && _a.x1 >= 22 && _a.x2 <= 40 && _a.y1 >= 8 && _a.y2 <= 22, string(_a));
        ok("one step of undo", terrain_get_info(_t).undo_steps == 1);
        ok("undo", terrain_undo(_t) && terrain_checksum(_t) == _before && _before != _after);
        ok("redo", terrain_redo(_t) && terrain_checksum(_t) == _after && !terrain_redo(_t));
        terrain_undo_limit(_t, 0);
        terrain_raise(_t, 30, 15, 6, 0.5, 3);
        ok("no undo", !terrain_undo(_t));
        terrain_destroy(_t);
        buffer_delete(_b);
        return true;
    };

    static layers = function()
    {
        var _t = terrain_create(64, 64, 1, 5, 32), _b = buffer_create(65 * 65 * 5, buffer_fixed, 1);
        terrain_paint(_t, 20, 20, 10, 1, 3, 1);
        near("paint", terrain_get_weight(_t, 20, 20, 3), 1, 0);
        ok("the strongest layer", terrain_sample(_t, 20, 20).layer == 3 && terrain_sample(_t, 50, 50).layer == 0);
        terrain_paint(_t, 24, 20, 10, 0, 1, 0.5);
        terrain_read_weights(_t, 0, 0, 65, 65, _b, 0);
        var _bad = 0;
        for (var _k = 0; _k < 65 * 65; _k++)
        {
            var _s = 0;
            for (var _l = 0; _l < 5; _l++) _s += buffer_peek(_b, _k * 5 + _l, buffer_u8);
            if (_s != 255) _bad++;
        }
        ok("weights make 1", _bad == 0, _bad);
        // any numbers are scaled
        for (var _l = 0; _l < 5; _l++) buffer_poke(_b, _l, buffer_u8, _l == 2 || _l == 4 ? 10 : 0);
        terrain_write_weights(_t, 40, 40, 1, 1, _b, 0);
        near("scaled", terrain_get_weight(_t, 40, 40, 2) + terrain_get_weight(_t, 40, 40, 4), 1, 0.000001);
        near("half each", terrain_get_weight(_t, 40, 40, 4), 0.5, 0.01);

        // holes
        ok("no hole", !terrain_is_hole(_t, 30.5, 30.5));
        ok("dig", terrain_dig(_t, 30, 30, 3, true) > 10 && terrain_is_hole(_t, 30.5, 30.5) && !terrain_is_hole(_t, 34.5, 30.5));
        ok("a ray falls through", !terrain_raycast(_t, 30.5, 30.5, 10, 0, 0, -1, 100).hit && terrain_raycast(_t, 36.5, 30.5, 10, 0, 0, -1, 100).hit);
        terrain_read_holes(_t, 0, 0, 64, 64, _b, 0);
        var _n = 0;
        for (var _k = 0; _k < 4096; _k++) _n += buffer_peek(_b, _k, buffer_u8);
        ok("no triangles there", terrain_mesh_build(_t, 0, 0, 64, 64, 1, 0) == (4096 - _n) * 6 && _n > 10, _n);
        terrain_dig(_t, 30, 30, 20, false);
        ok("filled", !terrain_is_hole(_t, 30.5, 30.5) && terrain_mesh_build(_t, 0, 0, 64, 64, 1, 0) == 4096 * 6);

        // rules: a ramp up to 31.5 along x, then flat
        var _z = buffer_create(65 * 65 * 4, buffer_fixed, 4);
        for (var _y = 0; _y < 65; _y++) for (var _x = 0; _x < 65; _x++) buffer_write(_z, buffer_f32, min(_x, 32) * 1.5);
        terrain_write_heights(_t, 0, 0, 65, 65, _z, 0);
        var _r = new TerrainRule();
        _r.slope_low = 40;
        terrain_rule_add(_t, 1, _r);
        _r = new TerrainRule();
        _r.low = 40;
        _r.slope_high = 20;
        terrain_rule_add(_t, 2, _r);
        ok("rules", terrain_rules_apply(_t, 0, 0, 64, 64) == 65 * 65);
        near("steep is rock", terrain_get_weight(_t, 10, 30, 1), 1, 0.01);
        near("high and flat is snow", terrain_get_weight(_t, 50, 30, 2), 1, 0.01);
        near("slope", terrain_get_slope(_t, 10, 30), darctan(1.5), 0.001);
        terrain_rule_add(_t, 0, _r);
        error("no rule for layer 0", TerrainError.InvalidArgument);

        // a stamp
        terrain_flatten(_t, 32, 32, 100, 1, 0, 1);
        for (var _k = 0; _k < 9; _k++) buffer_poke(_z, _k * 4, buffer_f32, _k == 4 ? 1 : 0);
        ok("stamp", terrain_stamp(_t, _z, 0, 3, 3, 32, 32, 20, 20, 0, 8, TerrainStamp.Add) > 100);
        near("its middle", terrain_get_height(_t, 32, 32), 8, 0.0001);
        near("half way", terrain_get_height(_t, 37, 32), 4, 0.2);
        near("beside it", terrain_get_height(_t, 45, 32), 0, 0);
        terrain_destroy(_t);
        buffer_delete(_b);
        buffer_delete(_z);
        return true;
    };

    /// Trees by rule, and models on them
    static things = function()
    {
        var _t = terrain_create(128, 128, 1, 2, 64), _o = new TerrainScatter();
        terrain_roughen(_t, 64, 64, 200, 1, 12, 40, 2);
        terrain_paint(_t, 40, 40, 30, 1, 1, 1);
        _o.spacing = 3; _o.layer = 1; _o.slope_high = 25; _o.scale_low = 0.5; _o.scale_high = 2; _o.seed = 4;
        var _n = terrain_scatter(_t, 0, 0, 128, 128, _o), _b = terrain_result_buffer(), _bad = 0;
        for (var _k = 0; _k < _n; _k++)
        {
            var _p = _k * 32, _x = buffer_peek(_b, _p, buffer_f32), _y = buffer_peek(_b, _p + 4, buffer_f32), _s = buffer_peek(_b, _p + 12, buffer_f32);
            if (abs(buffer_peek(_b, _p + 8, buffer_f32) - terrain_get_height(_t, _x, _y)) > 0.001 || _s < 0.5 || _s > 2 || terrain_get_weight(_t, _x, _y, 1) < 0.49 || terrain_get_slope(_t, _x, _y) > 25.01) _bad++;
        }
        ok("scatter", _n > 80 && _n < 400 && _bad == 0, $"{_n} things, {_bad} wrong");
        var _parts = terrain_scatter(_t, 0, 0, 50, 128, _o) + terrain_scatter(_t, 50, 0, 128, 128, _o);
        ok("scatter in parts", _parts == _n, $"{_parts}, {_n}");
        _o.seed = 5;
        ok("another seed", terrain_scatter(_t, 0, 0, 128, 128, _o) != 0 && crc() != buffer_crc32(_b, 0, buffer_get_size(_b)));

        // a triangle as a model: position, normal, a number
        var _m = buffer_create(3 * 28, buffer_fixed, 4), _v = [[0, 0, 0], [1, 0, 0], [0, 0, 2]];
        for (var _i = 0; _i < 3; _i++)
        {
            for (var _k = 0; _k < 3; _k++) buffer_write(_m, buffer_f32, _v[_i][_k]);
            buffer_write(_m, buffer_f32, 0); buffer_write(_m, buffer_f32, -1); buffer_write(_m, buffer_f32, 0);
            buffer_write(_m, buffer_u32, 1234567 + _i);
        }
        ok("bake", terrain_bake(_m, 0, 3, 28, true, _b, 0, _n, 0) == _n * 3 && terrain_result_size() == _n * 84);
        var _c = terrain_result_buffer(), _worst = 0;
        for (var _k = 0; _k < min(_n, 60); _k++)
        {
            var _p = _k * 32, _q = _k * 84, _s = buffer_peek(_b, _p + 12, buffer_f32);
            _worst = max(_worst, abs(buffer_peek(_c, _q, buffer_f32) - buffer_peek(_b, _p, buffer_f32)), abs(buffer_peek(_c, _q + 8, buffer_f32) - buffer_peek(_b, _p + 8, buffer_f32)),
                abs(buffer_peek(_c, _q + 64, buffer_f32) - buffer_peek(_b, _p + 8, buffer_f32) - 2 * _s),
                abs(point_distance(buffer_peek(_c, _q, buffer_f32), buffer_peek(_c, _q + 4, buffer_f32), buffer_peek(_c, _q + 28, buffer_f32), buffer_peek(_c, _q + 32, buffer_f32)) - _s),
                abs(buffer_peek(_c, _q + 52, buffer_u32) - 1234568));
        }
        ok("bake: places and sizes", _worst < 0.0001, _worst);
        buffer_delete(_b); buffer_delete(_c); buffer_delete(_m);
        terrain_destroy(_t);
        return true;
    };

    static files = function()
    {
        var _t = terrain_create(128, 64, 2, 4, 32);
        terrain_roughen(_t, 128, 64, 400, 1, 30, 60, 8);
        terrain_paint(_t, 100, 60, 40, 0.2, 2, 1);
        terrain_dig(_t, 60, 60, 8, true);
        var _sum = terrain_checksum(_t), _n = terrain_save_result(_t, TerrainPrecision.Exact), _b = terrain_result_buffer();
        ok("save", _n > 1000 && buffer_get_size(_b) == _n, _n);
        var _u = terrain_open_buffer(_b, 0, _n, false);
        ok("load", _u > 0 && terrain_checksum(_u) == _sum && terrain_get_info(_u).cell_size == 2);

        // only what changed
        ok("nothing to save", terrain_get_info(_u).undo_steps == 0);
        terrain_mark_saved(_u);
        var _empty = terrain_changes_save(_u);
        terrain_raise(_u, 30, 30, 10, 0, 5);
        var _changed = terrain_checksum(_u), _size = terrain_changes_save(_u), _c = terrain_result_buffer();
        ok("changes are small", _size > _empty && _size < _n / 2, $"{_empty}, {_size}, {_n}");
        ok("changes", terrain_changes_load(_t, _c, 0, _size) >= 1 && terrain_checksum(_t) == _changed);
        buffer_delete(_c);
        terrain_destroy(_u);

        // 16 bit
        var _small = terrain_save_result(_t, TerrainPrecision.Small);
        _c = terrain_result_buffer();
        _u = terrain_open_buffer(_c, 0, _small, false);
        var _i = terrain_get_info(_t), _worst = 0;
        for (var _k = 0; _k < 300; _k++) { var _x = (_k * 37) mod 256, _y = (_k * 53) mod 128; _worst = max(_worst, abs(terrain_get_height(_t, _x, _y) - terrain_get_height(_u, _x, _y))); }
        ok("16 bit", _small < _n && _worst <= (_i.high - _i.low) / 65535 * 0.75, $"{_small} of {_n} bytes, {_worst}");
        terrain_destroy(_u);

        // damaged
        buffer_poke(_b, _n div 2, buffer_u8, buffer_peek(_b, _n div 2, buffer_u8) ^ 85);
        _u = terrain_open_buffer(_b, 0, _n, false);
        ok("damaged file", _u == 0 && terrain_last_error_code() == TerrainError.InvalidData);
        ok("not a map", terrain_open_buffer(_b, 100, 500, false) == 0 && terrain_last_error_code() != 0);
        buffer_delete(_b); buffer_delete(_c);

        // PNG
        _n = terrain_export_png(_t, _i.low, _i.high);
        _b = terrain_result_buffer();
        var _p = terrain_png_get_info(_b, 0, _n);
        ok("PNG", _p.ok && _p.width == 129 && _p.height == 65 && _p.bits == 16, string(_p));
        _u = terrain_create(128, 64, 2, 1, 32);
        ok("import PNG", terrain_import_png(_u, _b, 0, _n, _i.low, _i.high) >= 0);
        _worst = 0;
        for (var _k = 0; _k < 300; _k++) { var _x = ((_k * 37) mod 129) * 2, _y = ((_k * 53) mod 65) * 2; _worst = max(_worst, abs(terrain_get_height(_t, _x, _y) - terrain_get_height(_u, _x, _y))); }
        ok("the same heights", _worst <= (_i.high - _i.low) / 65535, _worst);
        buffer_delete(_b);
        // RAW: 2 x 2 numbers become a ramp
        _b = buffer_create(8, buffer_fixed, 1);
        buffer_write(_b, buffer_u16, 0); buffer_write(_b, buffer_u16, 65535); buffer_write(_b, buffer_u16, 0); buffer_write(_b, buffer_u16, 65535);
        ok("import RAW", terrain_import(_u, _b, 0, TerrainFormat.U16, 2, 2, -10, 10) >= 0);
        near("a ramp", terrain_get_height(_u, 128, 50), 0, 0.001);
        near("its end", terrain_get_height(_u, 256, 50), 10, 0.0001);
        buffer_delete(_b);
        terrain_destroy(_u);

        // real files
        if (!web)
        {
            ok("save a file", terrain_save(_t, "gmterrain_autotest_map.gmterrain", TerrainPrecision.Exact) == TerrainError.Ok);
            ok("GameMaker sees it", file_exists("gmterrain_autotest_map.gmterrain"));
            _u = terrain_open("gmterrain_autotest_map.gmterrain", false);
            ok("open it", _u > 0 && terrain_checksum(_u) == terrain_checksum(_t));
            terrain_destroy(_u);
            ok("no such file", terrain_open("gmterrain_autotest_nothing.gmterrain", true) == 0);
            error("no such file", TerrainError.NotFound);
            file_delete("gmterrain_autotest_map.gmterrain");
        }
        else ok("no files in a browser", terrain_save(_t, "x", 0) < 0);
        terrain_destroy(_t);
        return true;
    };

    /// The same work on every platform must give the same bits
    static same = function()
    {
        var _t = terrain_create(256, 256, 1, 4, 64);
        terrain_roughen(_t, 128, 128, 300, 0.9, 50, 90, 3);
        terrain_roughen(_t, 128, 128, 300, 0.9, 12, 17, 9);
        sum("heights", terrain_checksum(_t), 3326030197);
        var _e = new TerrainErosion();
        _e.drops = 20000;
        terrain_erode(_t, 0, 0, 256, 256, _e);
        terrain_rain(_t, 100, 100, 40, 0.2, 500, 7);
        sum("erosion", terrain_checksum(_t), 1350599272);
        var _r = new TerrainRule();
        _r.low = 5; _r.fade = 6; _r.wobble = 4; _r.wobble_size = 25;
        terrain_rule_add(_t, 1, _r);
        _r = new TerrainRule();
        _r.slope_low = 28; _r.slope_fade = 10; _r.strength = 0.9;
        terrain_rule_add(_t, 2, _r);
        terrain_rules_apply(_t, 0, 0, 256, 256);
        terrain_smooth(_t, 60, 180, 40, 0.1, 0.8);
        terrain_paint(_t, 150.5, 99.25, 33, 0.3, 3, 0.6);
        sum("paint", terrain_checksum(_t), 4253327099);
        var _o = new TerrainScatter();
        _o.clump = 0.6; _o.layer = 0; _o.scale_high = 2;
        terrain_scatter(_t, 0, 0, 256, 256, _o);
        sum("scatter", crc(), 1175037241);
        var _b = buffer_create(400 * 8, buffer_fixed, 8);
        for (var _k = 0; _k < 400; _k++) buffer_write(_b, buffer_f64, terrain_raycast_distance(_t, 128, 128, 90, (_k * 7 mod 41) - 20, (_k * 11 mod 37) - 18, -5 - (_k mod 9), 1000));
        sum("rays", buffer_crc32(_b, 0, 3200), 300211500);
        buffer_delete(_b);
        terrain_mesh_build(_t, 0, 0, 256, 256, 1, 7);
        sum("mesh", crc(), 1931632240);
        terrain_save_result(_t, TerrainPrecision.Small);
        sum("file", crc(), 3103873734);
        // what the camera gets
        _b = __terrain_buffer(272 + 16 * 1024);
        var _v = matrix_build_lookat(100, 120, 60, 101, 121, 59.5, 0, 0, 1), _p = matrix_build_projection_perspective_fov(-60, -16 / 9, 1, 5000);
        for (var _i = 0; _i < 16; _i++) { buffer_poke(_b, _i * 4, buffer_f32, _v[_i]); buffer_poke(_b, 64 + _i * 4, buffer_f32, _p[_i]); }
        terrain_lod_set_range(_t, 100);
        var _n = terrain_lod_select(_t, 100, 120, 60, _b, true);
        ok("draws", _n > 0 && _n == buffer_peek(_b, 128, buffer_s32) && buffer_peek(_b, 140, buffer_s32) == 0, _n);
        var _up = __terrain_buffer(terrain_lod_max_bytes(_t)), _sum = 0, _meshes = 0;
        while (terrain_lod_take(_t, _up)) { _sum = (_sum + buffer_crc32(_up, 16, buffer_peek(_up, 4, buffer_s32) * 16)) mod 4294967296; _meshes++; }
        ok("meshes", _meshes >= 4 && _meshes == terrain_get_info(_t).meshes, _meshes);
        sum("meshes", _sum, 4203733770);
        buffer_delete(_up);
        buffer_delete(_b);
        terrain_destroy(_t);
        return true;
    };

    /// A map that streams from a file. Over several frames: on HTML5 its parts come over the network
    static stream = function()
    {
        if (frames == 0)
        {
            s_map = terrain_open(terrain_included_file("island.gmterrain"), true);
            ok("open a stream", s_map > 0);
            if (os_browser == browser_not_a_browser && os_type != os_android) // Linux and iPhones keep included files with small letters
            {
                var _capitals = terrain_open("Island.gmterrain", true);
                ok("an included file asked for with capitals", _capitals > 0, terrain_last_error());
                if (_capitals > 0) terrain_destroy(_capitals);
            }
            s_step = 0;
            s_worst = 0;
        }
        if (frames > 1800) { ok("streaming takes too long", false, $"step {s_step}, {terrain_get_info(s_map)}"); terrain_destroy(s_map); return true; }
        terrain_update(s_map, 4);
        if (!terrain_is_ready(s_map)) { if (terrain_get_info(s_map).state < 0) { ok("stream", false); return true; } return false; }
        var _x = 1500, _y = 1300;
        switch (s_step)
        {
            case 0:
                var _i = terrain_get_info(s_map);
                ok("stream info", _i.streaming && _i.cells_x == 2048 && _i.size_x == 4096 && _i.tiles < _i.tiles_all, string(_i));
                s_step++;
                break;
            case 1:
                if (terrain_keep(s_map, _x, _y, 100) > 0) break;
                ok("loaded around a point", terrain_is_loaded(s_map, _x - 90, _y - 90, _x + 90, _y + 90) && !terrain_is_loaded(s_map, 0, 0, 4096, 4096));
                ok("exact there", terrain_sample(s_map, _x, _y).level == 0 && terrain_sample(s_map, 3000, 3000).level > 0);
                s_height = terrain_get_height(s_map, _x, _y);
                ok("a height", s_height > 5 && s_height < 400, s_height);
                var _b = buffer_create(64, buffer_fixed, 1);
                ok("far away isn't loaded", terrain_read_heights(s_map, 1500, 1500, 4, 4, _b, 0) == TerrainError.NotLoaded);
                buffer_delete(_b);
                terrain_set_memory_limit(s_map, 6);
                s_i = 0;
                s_step++;
                break;
            case 2: // walk over the whole map with little memory
                if (terrain_keep(s_map, 200 + s_i * 180, 400 + s_i * 160, 60) > 0) break;
                s_worst = max(s_worst, terrain_get_info(s_map).memory);
                s_i++;
                if (s_i > 20) s_step++;
                break;
            case 3:
                ok("memory stays small", s_worst < 12 * 1048576, s_worst);
                if (terrain_keep(s_map, _x, _y, 100) > 0) break;
                ok("the same height again", terrain_get_height(s_map, _x, _y) == s_height);
                terrain_raise(s_map, _x, _y, 30, 0.5, 10); // edits of a streamed map stay
                s_i = 0;
                s_step++;
                break;
            case 4:
                if (terrain_keep(s_map, 3500 - s_i * 100, 3000, 60) > 0) break;
                s_i++;
                if (s_i > 12) s_step++;
                break;
            case 5:
                if (terrain_keep(s_map, _x, _y, 60) > 0) break;
                near("edits stay", terrain_get_height(s_map, _x, _y), s_height + 10, 0.0001);
                ok("no errors", terrain_get_info(s_map).stream_error == "", terrain_get_info(s_map).stream_error);
                terrain_destroy(s_map);
                return true;
        }
        return false;
    };

    /// Draws the land and reads the pixels: each must show the height that a ray through it finds
    static pixels = function()
    {
        var _t = terrain_create(256, 256, 1, 4, 32);
        terrain_roughen(_t, 128, 128, 300, 1, 34, 80, 21);
        terrain_roughen(_t, 128, 128, 300, 1, 6, 14, 22);
        terrain_paint(_t, 60, 60, 25, 1, 1, 1);
        terrain_paint(_t, 60, 120, 25, 1, 2, 1);
        terrain_paint(_t, 60, 180, 25, 1, 3, 1);
        terrain_dig(_t, 150, 128, 12, true);
        var _v = terrain_view_create(_t, demo_grounds()), _i = terrain_get_info(_t);
        _v.shader = shd_tr_height;
        var _c = new DemoCamera(), _s = surface_create(320, 180), _span = shader_get_uniform(shd_tr_height, "u_span");
        var _old_v = matrix_get(matrix_view), _old_p = matrix_get(matrix_projection), _b = buffer_create(320 * 180 * 4, buffer_fixed, 4);
        var _shots = [[128, 10, 60, 90, -25], [20, 128, 75, 10, -40], [128, 128, 120, 45, -80], [10, 10, 50, 45, -15], [246, 20, 50, 135, -15], [128, 250, 90, -90, -35]];
        for (var _k = 0; _k < 9; _k++)
        {
            // three pictures of the heights, then six cameras that look for cracks, with the hole filled: the steps of its edge would look like some
            var _cam = _k < 3 ? _k : _k - 3;
            if (_k == 3) terrain_dig(_t, 150, 128, 14, false);
            _c.x = _shots[_cam][0]; _c.y = _shots[_cam][1]; _c.z = _shots[_cam][2]; _c.yaw = _shots[_cam][3]; _c.pitch = _shots[_cam][4];
            _c.place();
            terrain_view_update(_v, _c.x, _c.y, _c.z, _c.view, _c.projection);
            surface_set_target(_s);
            draw_clear_alpha(c_black, 1);
            matrix_set(matrix_view, _c.view);
            matrix_set(matrix_projection, _c.projection);
            gpu_set_ztestenable(true);
            gpu_set_zwriteenable(true);
            gpu_set_blendenable(false);
            gpu_set_cullmode(cull_counterclockwise);
            shader_set(shd_tr_height);
            shader_set_uniform_f(_span, _i.low, 1 / (_i.high - _i.low));
            terrain_view_draw(_v);
            shader_reset();
            gpu_set_cullmode(cull_noculling);
            gpu_set_blendenable(true);
            gpu_set_ztestenable(false);
            gpu_set_zwriteenable(false);
            surface_reset_target();
            matrix_set(matrix_view, _old_v);
            matrix_set(matrix_projection, _old_p);
            buffer_get_surface(_b, _s, 0);
            if (_k >= 3)
            {
                // a crack between two tiles: a spot of nothing with land on both sides of it, where the rays through it and around it all hit
                // the land. Where they don't, it is the sky behind the edge of a hill
                var _cracks = 0, _thin = 0, _text = "", _mask = swapped ? $ff : $ff0000;
                for (var _y = 1; _y < 179; _y++) for (var _x = 1; _x < 319; _x++)
                {
                    var _o = (_y * 320 + _x) * 4;
                    if ((buffer_peek(_b, _o, buffer_u32) & _mask) == 0
                        && ((buffer_peek(_b, _o - 4, buffer_u32) & _mask) != 0 && (buffer_peek(_b, _o + 4, buffer_u32) & _mask) != 0 || (buffer_peek(_b, _o - 1280, buffer_u32) & _mask) != 0 && (buffer_peek(_b, _o + 1280, buffer_u32) & _mask) != 0))
                    {
                        _thin++;
                        var _all = true, _near = infinity, _far = 0;
                        for (var _q = 0; _q < 5 && _all; _q++)
                        {
                            var _r5 = _c.ray((_x + 0.5 + (_q == 1 ? 1 : (_q == 2 ? -1 : 0))) * 4, (_y + 0.5 + (_q == 3 ? 1 : (_q == 4 ? -1 : 0))) * 4);
                            var _d5 = terrain_raycast_distance(_t, _c.x, _c.y, _c.z, _r5[0], _r5[1], _r5[2], 2000);
                            _all = _d5 >= 0;
                            _near = min(_near, _d5); _far = max(_far, _d5);
                        }
                        if (_all) { _cracks++; _text = $"at {_x}, {_y}, {_near} to {_far} away"; }
                    }
                }
                ok($"no cracks, camera {_cam + 1}", _cracks == 0, $"{_cracks} of {_thin} thin spots, {_text}");
                continue;
            }
            var _seen = 0, _wrong = 0, _sky = 0, _text = "";
            for (var _y = 4; _y < 180; _y += 8) for (var _x = 4; _x < 320; _x += 8)
            {
                var _ray = _c.ray((_x + 0.5) * 4, (_y + 0.5) * 4), _hit = terrain_raycast(_t, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 2000);
                var _col = buffer_peek(_b, (_y * 320 + _x) * 4, buffer_u32), _blue = (_col >> 16) & 255;
                // red and green swap places with blue on some platforms: blue is always 255 on the land
                var _a = _col & 255, _g = (_col >> 8) & 255;
                if (swapped) { _a = _blue; _blue = _col & 255; }
                var _land = _blue > 128;
                if (_land != _hit.hit)
                {
                    // the edges of hills and holes may be half a pixel off
                    var _r2 = _c.ray((_x + 1.5) * 4, (_y + 1.5) * 4), _r3 = _c.ray((_x - 0.5) * 4, (_y - 0.5) * 4);
                    if (terrain_raycast_distance(_t, _c.x, _c.y, _c.z, _r2[0], _r2[1], _r2[2], 2000) >= 0 == _hit.hit && terrain_raycast_distance(_t, _c.x, _c.y, _c.z, _r3[0], _r3[1], _r3[2], 2000) >= 0 == _hit.hit)
                    { _wrong++; _text = $"at {_x}, {_y}: land {_land}, ray {_hit.hit}"; }
                    continue;
                }
                if (!_land) { _sky++; continue; }
                _seen++;
                var _height = _i.low + (_a + _g / 255) / 255 * (_i.high - _i.low);
                // a pixel covers some ground, and hills hide others: compare with the heights around
                if (abs(_height - _hit.z) > 0.25)
                {
                    var _fits = false;
                    for (var _q = 0; _q < 4 && !_fits; _q++)
                    {
                        var _r4 = _c.ray((_x + 0.5 + (_q & 1 ? 1.5 : -1.5)) * 4, (_y + 0.5 + (_q & 2 ? 1.5 : -1.5)) * 4), _h4 = terrain_raycast(_t, _c.x, _c.y, _c.z, _r4[0], _r4[1], _r4[2], 2000);
                        if (!_h4.hit || (_height - _hit.z) * (_height - _h4.z) <= 0) _fits = true;
                    }
                    if (!_fits) { _wrong++; _text = $"at {_x}, {_y}: {_height} instead of {_hit.z}"; }
                }
            }
            ok($"picture {_k + 1} shows the land", _seen > 300 && _wrong <= _seen * 0.015, $"{_seen} pixels, {_sky} empty, {_wrong} wrong, {_text}");
            note($"picture {_k + 1}: {_seen} pixels of land, {_sky} empty, {_wrong} wrong; {_v.draws} draws, {_v.triangles} triangles");
        }
        // the same land as plain triangles (terrain_mesh_build): the top is what cull_counterclockwise leaves
        var _verts = terrain_mesh_build(_t, 0, 0, 256, 256, 1, TerrainVertex.Normal + TerrainVertex.Colour), _tri = terrain_result_buffer();
        var _vb = vertex_create_buffer_from_buffer_ext(_tri, demo_format(), 0, _verts);
        buffer_delete(_tri);
        _c.x = 128; _c.y = 128; _c.z = 120; _c.yaw = 45; _c.pitch = -80;
        _c.place();
        surface_set_target(_s);
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_view, _c.view);
        matrix_set(matrix_projection, _c.projection);
        gpu_set_cullmode(cull_counterclockwise);
        _v.fog_colour = [0, 0, 1];
        _v.fog_start = -2; _v.fog_end = -1;
        demo_light(shd_tr_props, _v, 0);
        shader_set_uniform_f(shader_get_uniform(shd_tr_props, "u_fade"), 10000, 20000);
        vertex_submit(_vb, pr_trianglelist, -1);
        shader_reset();
        gpu_set_cullmode(cull_noculling);
        surface_reset_target();
        matrix_set(matrix_view, _old_v);
        matrix_set(matrix_projection, _old_p);
        buffer_get_surface(_b, _s, 0);
        var _full_pixels = 0;
        for (var _q = 0; _q < 320 * 180; _q += 97) { var _col2 = buffer_peek(_b, _q * 4, buffer_u32); if ((_col2 & $ffffff) != 0) _full_pixels++; }
        ok("plain triangles face up", _full_pixels > 400, _full_pixels);
        vertex_delete_buffer(_vb);
        surface_free(_s);

        // the textures
        var _full = _v.near_layers.surface, _names = ["red", "green", "blue"], _at = [[60, 60], [60, 120], [60, 180]];
        for (var _k = 0; _k < 3; _k++)
        {
            var _p = surface_getpixel(_full, _at[_k][0], _at[_k][1]), _is = [colour_get_red(_p), colour_get_green(_p), colour_get_blue(_p)];
            ok($"layer {_k + 1} is {_names[_k]}", _is[_k] > 250 && _is[(_k + 1) mod 3] < 5 && _is[(_k + 2) mod 3] < 5, string(_is));
        }
        var _p = surface_getpixel(_v.near_normals.surface, 100, 90), _w = terrain_sample(_t, 100, 90);
        ok("normals", abs((colour_get_red(_p) - 128) / 127 - _w.normal_x) < 0.02 && abs((colour_get_green(_p) - 128) / 127 - _w.normal_y) < 0.02 && abs((colour_get_blue(_p) - 128) / 127 - _w.normal_z) < 0.02, $"{_p} {_w}");
        // an edit reaches the texture and the meshes
        terrain_paint(_t, 200, 200, 20, 1, 3, 1);
        terrain_raise(_t, 200, 200, 20, 1, 5);
        terrain_view_update(_v, _c.x, _c.y, _c.z, _c.view, _c.projection);
        ok("painted texture", colour_get_blue(surface_getpixel(_full, 200, 200)) > 250, surface_getpixel(_full, 200, 200));
        ok("the view saw the change", _v.changes.any && _v.changes.x1 <= 181 && _v.changes.x2 >= 219, string(_v.changes));
        terrain_view_destroy(_v);
        ok("the view cleans up", terrain_get_info(_t).meshes == 0);
        terrain_destroy(_t);
        buffer_delete(_b);
        return true;
    };
    swapped = false;

    /// What a view shows, in a buffer
    static __picture = function(_v, _c, _s, _b)
    {
        var _old_v = matrix_get(matrix_view), _old_p = matrix_get(matrix_projection);
        surface_set_target(_s);
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_view, _c.view);
        matrix_set(matrix_projection, _c.projection);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_blendenable(false);
        gpu_set_cullmode(cull_counterclockwise);
        terrain_view_draw(_v);
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(true);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        surface_reset_target();
        matrix_set(matrix_view, _old_v);
        matrix_set(matrix_projection, _old_p);
        buffer_get_surface(_b, _s, 0);
    };

    /// Draws the land with grounds in plain colours: each pixel must show the layer that the map has there. With textures that follow the
    /// camera and coarser ones behind them, then with one for all
    static ground = function()
    {
        var _t = terrain_create(512, 512, 2, 4, 32); // cells of 2 units
        terrain_roughen(_t, 512, 512, 1200, 1, 14, 90, 3);
        for (var _j = 0; _j < 16; _j++) for (var _i = 0; _i < 16; _i++) 
        {
            var _l = (_i * 7 + _j * 3 + _i div 4 + (_j div 4) * 2) mod 4; // never the same after 256 units, where the near textures repeat
            if (_l > 0) terrain_paint(_t, 32 + _i * 64, 32 + _j * 64, 26, 1, _l, 1);
        }
        // red, green, blue, white. The green one has a purple edge: that is all there would be if it didn't repeat
        var _colours = [c_red, c_lime, c_blue, c_white], _surfaces = [], _grounds = [];
        for (var _i = 0; _i < 4; _i++)
        {
            var _g = surface_create(64, 64);
            surface_set_target(_g);
            draw_clear_alpha(_i == 1 ? #ff00ff : _colours[_i], 1);
            if (_i == 1) draw_rectangle_colour(1, 1, 62, 62, _colours[1], _colours[1], _colours[1], _colours[1], false);
            surface_reset_target();
            array_push(_surfaces, _g);
            array_push(_grounds, surface_get_texture(_g));
        }
        var _c = new DemoCamera(), _s = surface_create(320, 180), _b = buffer_create(320 * 180 * 4, buffer_fixed, 4);
        _c.x = 610; _c.y = 420; _c.z = 90; _c.yaw = 20; _c.pitch = -35; // where the near textures have gone around
        _c.place();
        for (var _k = 0; _k < 4; _k++)
        {
            var _v = terrain_view_create(_t, _grounds);
            _v.shader = _k & 1 ? shd_terrain_lite : shd_terrain;
            if (_k < 2) { _v.near_size = 128; _v.far_size = 512; }
            _v.sun_colour = [0, 0, 0]; _v.ambient = [1, 1, 1];
            _v.fog_start = 0; _v.fog_end = 0;
            terrain_view_update(_v, _c.x, _c.y, _c.z, _c.view, _c.projection);
            __picture(_v, _c, _s, _b);
            var _seen = [0, 0, 0, 0], _wrong = [0, 0, 0, 0], _text = "", _text1 = "";
            for (var _y = 2; _y < 180; _y += 5) for (var _x = 2; _x < 320; _x += 5)
            {
                var _ray = _c.ray((_x + 0.5) * 4, (_y + 0.5) * 4), _hit = terrain_raycast(_t, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 2000);
                if (!_hit.hit) continue;
                // only where one layer is alone for some units around
                var _layer = -1, _alone = true;
                for (var _q = 0; _q < 5 && _alone; _q++)
                {
                    var _px = _hit.x + (_q == 1 ? 5 : (_q == 2 ? -5 : 0)), _py = _hit.y + (_q == 3 ? 5 : (_q == 4 ? -5 : 0)), _all = 0, _most = 0, _which = 0;
                    for (var _m = 0; _m < 4; _m++) { var _w = terrain_get_weight(_t, _px, _py, _m); _all += _w; if (_w > _most) { _most = _w; _which = _m; } }
                    if (_layer == -1) _layer = _which;
                    _alone = _which == _layer && _most > _all * 0.97;
                }
                if (!_alone) continue;
                var _p = buffer_peek(_b, (_y * 320 + _x) * 4, buffer_u32), _re = _p & 255, _gr = (_p >> 8) & 255, _bl = (_p >> 16) & 255;
                if (swapped) { var _swap = _re; _re = _bl; _bl = _swap; }
                var _is = min(_re, _gr, _bl) > 0.6 * max(_re, _gr, _bl) ? 3 : (_re > max(_gr, _bl) ? 0 : (_gr > max(_re, _bl) ? 1 : (_bl > max(_re, _gr) ? 2 : -1)));
                _seen[_layer]++;
                if (_is != _layer) { _wrong[_layer]++; if (_layer == 1) _text1 = $", at {_hit.x}, {_hit.y}: {_re} {_gr} {_bl}"; if (_layer != 1) _text = $"at {_hit.x}, {_hit.y}: {_re} {_gr} {_bl} for layer {_layer}"; }
            }
            var _name = (_k & 1 ? "simple shader, " : "full shader, ") + (_k < 2 ? "near and far textures" : "one texture");
            ok($"the layers: {_name}", min(_seen[0], _seen[1], _seen[2], _seen[3]) > 20 && _wrong[0] + _wrong[2] + _wrong[3] <= 3, $"seen {_seen}, wrong {_wrong}, {_text}");
            ok($"a ground repeats: {_name}", _wrong[1] < _seen[1] * 0.2, $"{_wrong[1]} of {_seen[1]} show its edge{_text1}");
            if (_k < 2)
            {
                // with a wrong near texture, only what is near must be wrong
                surface_set_target(_v.near_layers.surface);
                draw_clear_alpha(c_blue, 1); // layer 3: white
                surface_reset_target();
                __picture(_v, _c, _s, _b);
                var _near = 0, _near_white = 0, _far = 0, _far_white = 0;
                for (var _y = 2; _y < 180; _y += 5) for (var _x = 2; _x < 320; _x += 5)
                {
                    var _ray = _c.ray((_x + 0.5) * 4, (_y + 0.5) * 4), _hit = terrain_raycast(_t, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 2000);
                    if (!_hit.hit || terrain_get_weight(_t, _hit.x, _hit.y, 3) > 0) continue;
                    var _p = buffer_peek(_b, (_y * 320 + _x) * 4, buffer_u32), _white = min(_p & 255, (_p >> 8) & 255, (_p >> 16) & 255) > 100;
                    var _away = max(abs(_hit.x - _c.x), abs(_hit.y - _c.y));
                    if (_away < 70) { _near++; _near_white += _white; }
                    if (_away > 140) { _far++; _far_white += _white; }
                }
                ok($"the near textures are near: {_name}", _near > 10 && _near_white > _near * 0.9 && _far > 50 && _far_white < _far * 0.02, $"white: {_near_white} of {_near} near, {_far_white} of {_far} far");
            }
            terrain_view_destroy(_v);
        }
        for (var _i = 0; _i < 4; _i++) surface_free(_surfaces[_i]);
        surface_free(_s);
        buffer_delete(_b);
        terrain_destroy(_t);
        return true;
    };

    static colours = function() // in which order surfaces arrive in a buffer
    {
        var _s = surface_create(4, 4), _b = buffer_create(64, buffer_fixed, 1);
        surface_set_target(_s);
        draw_clear_alpha(#FF8000, 1);
        surface_reset_target();
        buffer_get_surface(_b, _s, 0);
        swapped = buffer_peek(_b, 0, buffer_u8) < 10;
        note($"surfaces in buffers: {swapped ? "blue first" : "red first"}");
        surface_free(_s);
        buffer_delete(_b);
        return true;
    };

    stages = ["shaders", "basics", "heights", "layers", "things", "files", "same", "stream", "colours", "pixels", "ground"];

    /// One part a frame, so that a browser doesn't think the page hangs
    static step = function()
    {
        if (done) return;
        var _t = get_timer(), _f = self[$ stages[at]];
        if (_f())
        {
            show_debug_message($"TR: part {stages[at]} done, {failed} failed so far ({(get_timer() - _t) / 1000} ms)");
            at++;
            frames = 0;
            if (at >= array_length(stages)) done = true;
        }
        else frames++;
    };
}
