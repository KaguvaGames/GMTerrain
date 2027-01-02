// Page: meteors. Each one changes the land while the game runs: terrain_stamp for the crater, terrain_roughen for its rough edge,
// terrain_paint for the burnt ground. The trees there go by themselves, because they only grow where the grass layer is.

function PageMeteor(_film = "") constructor
{
    title = "";
    help = DEMO_TOUCH ? "Tap the land: a meteor comes down there" : "Click the land: a meteor comes down there.  Right button: turn the camera";
    film = _film;
    seconds = 10;
    terrain = terrain_create(1024, 1024, 1, 4, 64);
    terrain_undo_limit(terrain, 0);
    stage_make_land(terrain, 1, 1024, 260);
    var _e = new TerrainErosion();
    _e.drops = 220000; _e.seed = 2;
    terrain_erode(terrain, 0, 0, 1024, 1024, _e);
    stage_rule(terrain, 3, { low: 120, fade: 14, slope_high: 46, slope_fade: 8, wobble: 16 });
    stage_rule(terrain, 1, { slope_low: 33, slope_fade: 7 });
    terrain_rules_apply(terrain, 0, 0, 1024, 1024);
    stage = new TrStage(terrain, 1024);
    stage.sun_way = 128; stage.sun_up = 9;
    stage.sun_colour = [3.5, 1.65, 0.85];
    stage.ambient = [0.24, 0.27, 0.46];
    stage.sky_low = [0.70, 0.30, 0.24];
    stage.sky_high = [0.045, 0.075, 0.24];
    stage.mist = [0.0019, 0.030, 16, 0.00005];
    stage.clouds = [0.49, 1, 0.5, 0];
    stage.tints = [[0.95, 0.95, 0.75], [0.25, 0.21, 0.20], [0.27, 0.215, 0.185], [0.95, 0.97, 1.05]];
    stage.rock = [0.35, 7, 4, 0.9];
    stage.glow = 0.8;
    models = [rich_fir_model(stage.small ? 6 : 9), rich_boulder_model(#6f665e)];
    trees = stage.grow(models[0], { spacing: 7.5, density: 0.8, layer: 0, weight: 0.8, low: 4, high: 120, slope_high: 30, scale_low: 0.65, scale_high: 1.35, clump: 0.85, clump_size: 90, seed: 5 }, stage.small ? 300 : 760, 64);
    stage.grow(models[1], { spacing: 13, density: 0.5, slope_high: 38, scale_low: 0.4, scale_high: 1.9, seed: 9, sink: 0.2 }, 360, 64);
    trees.per_frame = film == "" ? 4 : 400;
    stage.props[1].per_frame = trees.per_frame;
    // the crater: deep in the middle, a high edge, land thrown out around it
    crater = buffer_create(96 * 96 * 4, buffer_fixed, 4);
    for (var _y = 0; _y < 96; _y++)
        for (var _x = 0; _x < 96; _x++)
        {
            var _d = point_distance(_x, _y, 47.5, 47.5) / 47.5, _a = point_direction(47.5, 47.5, _x, _y), _ray = 1 + 0.22 * dsin(_a * 7 + 40) + 0.16 * dsin(_a * 13);
            var _h = 0;
            if (_d < 0.5) _h = -1 + 1.42 * power(_d / 0.5, 2.6);
            else if (_d < 1) _h = 0.42 * power(1 - (_d - 0.5) / 0.5, 2.2) * lerp(1, _ray, (_d - 0.5) * 2);
            buffer_write(crater, buffer_f32, _h);
        }
    stone = stage.thing(rich_meteor_model(), 0.01, false);
    stone.shown = false;
    falls = [];   // { x, y, size, time it lands, digs: steps so far }
    craters = 0;
    camera = new DemoCamera();
    yaw = 52; pitch = -7; away = 165;
    shake = 0;
    old_mx = 0; old_my = 0;
    // the film: when, where, how large
    plan = [[1.35, 500, 515, 1.0], [4.3, 615, 590, 0.75], [5.9, 440, 640, 0.9], [7.6, 585, 470, 0.55]];
    if (film != "") for (var _i = 0; _i < array_length(plan); _i++) fall(plan[_i][1], plan[_i][2], plan[_i][3], plan[_i][0]);

    static fall = function(_x, _y, _size, _when) { array_push(falls, { x: _x, y: _y, size: _size, lands: _when, digs: 0, z: terrain_get_height(terrain, _x, _y), smoke: 0 }); };

    /// What a meteor does to the land: eight steps in an eighth of a second
    static dig = function(_f)
    {
        var _r = 46 * _f.size, _deep = 21 * _f.size;
        terrain_stamp(terrain, crater, 0, 96, 96, _f.x, _f.y, _r * 4, _r * 4, _f.size * 300, _deep / 8, TerrainStamp.Add);
        terrain_paint(terrain, _f.x, _f.y, _r * 1.45, 0.35, 2, 0.4);
        if (_f.digs == 7) { terrain_roughen(terrain, _f.x, _f.y, _r * 1.9, 0.5, 3.2 * _f.size, 9, 3 + craters); terrain_roughen(terrain, _f.x, _f.y, _r * 1.7, 0.5, 1.2 * _f.size, 3, 9 + craters); }
    };
    static boom = function(_f)
    {
        var _p = stage.puffs, _s = _f.size, _z = _f.z;
        for (var _i = 0; _i < 34; _i++) { var _a = random(360), _v = random_range(6, 34) * _s; _p.add(_f.x + lengthdir_x(6, _a), _f.y + lengthdir_y(6, _a), _z + random(8), lengthdir_x(_v, _a), lengthdir_y(_v, _a), random_range(14, 62) * _s, 9 * _s, 15 * _s, random_range(0.6, 1.5), merge_colour(#ffb060, #ffffff, random(1)), 0.95, 1, 6, 1.6); }
        for (var _i = 0; _i < 90; _i++) { var _a = random(360), _v = random_range(20, 120) * _s; _p.add(_f.x, _f.y, _z + 3, lengthdir_x(_v, _a), lengthdir_y(_v, _a), random_range(25, 105) * _s, random_range(0.5, 1.5) * _s, 0, random_range(1.2, 3), #ff9a3c, 1, 2, 42, 0.25); }
        for (var _i = 0; _i < 54; _i++) { var _a = random(360), _v = random_range(5, 40) * _s; _p.add(_f.x + lengthdir_x(14 * _s, _a), _f.y + lengthdir_y(14 * _s, _a), _z + 5, lengthdir_x(_v, _a), lengthdir_y(_v, _a), random_range(12, 75) * _s, 9 * _s, 11 * _s, random_range(2.6, 5.2), merge_colour(#4a3b32, #8d7565, random(1)), 0.85, 0, 5, 1.1); }
        for (var _i = 0; _i < 60; _i++) { var _a = _i * 6 + random(5), _v = random_range(85, 120) * _s; _p.add(_f.x + lengthdir_x(30 * _s, _a), _f.y + lengthdir_y(30 * _s, _a), _z + 4, lengthdir_x(_v, _a), lengthdir_y(_v, _a), 4, 7 * _s, 9 * _s, random_range(1.5, 2.9), #a58c78, 0.6, 0, 0, 1.3); }
        shake = max(shake, 2.6 * _s);
        stage.hot[craters mod 3] = [_f.x, _f.y, 34 * _s, 1.25];
        craters++;
    };

    static step = function()
    {
        var _dt = film == "" ? min(0.05, delta_time / 1000000) : 1 / 60, _t = stage.time, _c = camera;
        if (film == "")
        {
            var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
            if (mouse_check_button(mb_right)) { yaw += (_mx - old_mx) * 0.3; pitch = clamp(pitch - (_my - old_my) * 0.3, -60, -3); }
            old_mx = _mx; old_my = _my;
            if (mouse_check_button_pressed(mb_left) && _my > 40 && _c.view != undefined)
            {
                var _ray = _c.ray(_mx, _my), _hit = terrain_raycast(terrain, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 900);
                if (_hit.hit) fall(_hit.x, _hit.y, random_range(0.6, 1), _t + 1.3);
            }
        }
        // the ones on their way
        stone.shown = false;
        stage.lamp_colour = [0, 0, 0];
        for (var _i = array_length(falls) - 1; _i >= 0; _i--)
        {
            var _f = falls[_i], _left = _f.lands - _t;
            if (_left > 1.5) continue;
            if (_left > 0)
            {
                // from far behind and above, at 260 units a second
                var _dx = 0.62, _dy = 0.42, _dz = 0.66, _far = _left * 260, _x = _f.x + _dx * _far, _y = _f.y + _dy * _far, _z = _f.z + _dz * _far;
                stone.shown = true;
                stone.matrix = stage_matrix(_x, _y, _z, _t * 190, _t * 260, _t * 90, 5.2 * _f.size);
                stage.lamp = [_x - _dx * 9, _y - _dy * 9, _z - _dz * 9, 34 * _f.size];
                var _k = 9 + 16 * (1 - _left / 1.5);
                stage.lamp_colour = [_k, _k * 0.42, _k * 0.12];
                for (var _q = 0; _q < 5; _q++)
                {
                    var _b = _q * 260 * _dt / 5 + 3;
                    stage.puffs.add(_x + _dx * _b + random_range(-2, 2), _y + _dy * _b + random_range(-2, 2), _z + _dz * _b + random_range(-2, 2), 10, 6, 6, random_range(4.5, 7) * _f.size, 3, random_range(0.35, 0.75), #ffd9a0, 1, 1);
                    if (_q < 2) stage.puffs.add(_x + _dx * (_b + 24), _y + _dy * (_b + 24), _z + _dz * (_b + 24), random_range(-3, 3), random_range(-3, 3), 2, 5 * _f.size, 7 * _f.size, random_range(1.6, 3.2), #5b4c46, 0.5, 0);
                }
                continue;
            }
            if (_f.digs < 8)
            {
                if (_f.digs == 0) boom(_f);
                dig(_f);
                _f.digs++;
                stage.lamp = [_f.x, _f.y, _f.z + 22, 52 * _f.size];
                stage.lamp_colour = [34, 15, 5];
                continue;
            }
            var _after = -_left;
            if (_i == array_length(falls) - 1 || _after < 1.2) { var _k2 = 24 * exp(-_after * 2.6) + 1.1; stage.lamp = [_f.x, _f.y, _f.z + 12, 44 * _f.size]; stage.lamp_colour = [_k2, _k2 * 0.36, _k2 * 0.10]; }
            _f.smoke += _dt;
            if (_f.smoke > 0.09 && _after < 9) { _f.smoke = 0; stage.puffs.add(_f.x + random_range(-14, 14) * _f.size, _f.y + random_range(-14, 14) * _f.size, _f.z - 6, 3, 2, random_range(9, 15), 5 * _f.size, 4.5, random_range(2.6, 4.6), #43383a, 0.42, 0, 0, 0.3); }
            if (_after > 12) array_delete(falls, _i, 1);
        }
        for (var _i = 0; _i < 3; _i++) stage.hot[_i][3] = max(0.55 * (stage.hot[_i][3] > 0), stage.hot[_i][3] - _dt * 0.10);
        shake *= exp(-3.2 * _dt);

        if (film != "") { yaw = 50 + _t * 2.6; away = 172 - 4 * _t; pitch = -7.5; }
        var _gx = 512, _gy = 540;
        _c.yaw = yaw + shake * 0.5 * sin(_t * 61);
        _c.pitch = pitch + shake * 0.6 * sin(_t * 73 + 1);
        _c.x = _gx - dcos(yaw) * dcos(pitch) * away;
        _c.y = _gy - dsin(yaw) * dcos(pitch) * away;
        _c.z = max(44 - dsin(pitch) * away * 0.9, terrain_get_height(terrain, _c.x, _c.y) + 5);
        _c.fov = 56;
        _c.place();
        stage.update(_c, _dt);
    };
    static draw = function() { stage.draw(camera); };
    static gui = function() { demo_text(24, DEMO_H - 34, $"{stage.view.triangles} triangles of land    {string_format(stage.update_ms, 1, 2)} ms for the land each frame    {trees.count} trees    {fps} fps", #e2ecf5); };
    static clean = function()
    {
        vertex_delete_buffer(stone.vb);
        stage.clean();
        for (var _i = 0; _i < array_length(models); _i++) buffer_delete(models[_i]);
        buffer_delete(crater);
    };
}
