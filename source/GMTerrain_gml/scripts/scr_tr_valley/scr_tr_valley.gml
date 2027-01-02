// Page: one valley, three things that the extension does to it. Sculpt: terrain_raise and terrain_roughen pull a mountain out of the
// ground. Rain: terrain_rain washes valleys into a smooth hill. Seasons: the rule for snow moves down and up again, and
// terrain_rules_apply paints the land anew. The trees follow each time.

function PageValley(_film = "") constructor
{
    title = "";
    help = DEMO_TOUCH ? "One finger: use the tool.  Two fingers: turn the camera" : "Left button: use the tool.  Right button: turn the camera.  Ctrl+Z: undo";
    film = _film;
    seconds = 10;
    terrain = terrain_create(1024, 1024, 1, 4, 64);
    terrain_undo_limit(terrain, 0);
    stage_make_land(terrain, 2, 1024, 300);
    var _e = new TerrainErosion();
    _e.drops = 260000; _e.seed = 3;
    terrain_erode(terrain, 0, 0, 1024, 1024, _e);
    if (film == "rain") { terrain_raise(terrain, 560, 470, 175, 0, 118); terrain_smooth(terrain, 560, 470, 190, 0.8, 1); terrain_smooth(terrain, 560, 470, 190, 0.8, 1); }
    snow_low = film == "sculpt" ? 138 : 168;
    rules();
    terrain_rules_apply(terrain, 0, 0, 1024, 1024);
    stage = new TrStage(terrain, 1024);
    stage.sun_way = 25; stage.sun_up = 27;
    stage.sun_colour = [3.9, 3.15, 2.2];
    stage.ambient = [0.25, 0.34, 0.50];
    stage.sky_low = [0.72, 0.74, 0.76];
    stage.sky_high = [0.10, 0.26, 0.58];
    stage.mist = [0.0010, 0.022, 20, 0.00010];
    stage.clouds = [0.47, 1, 0, 0];
    stage.shadows_of_clouds = 0.55;
    stage.tints = [[0.82, 0.85, 0.70], [0.145, 0.128, 0.115], [0.85, 0.72, 0.55], [0.98, 1.0, 1.06]];
    stage.rock = [0.35, 8, 4.5, 0.9];
    stage.water = { level: 20, deep: [0.01, 0.07, 0.11], shallow: [0.07, 0.24, 0.22], river: 0 };
    models = [rich_fir_model(stage.small ? 6 : 9), rich_oak_model(), rich_boulder_model(#857c72)];
    trees = stage.grow(models[0], { spacing: 6.5, density: 0.8, low: 22.5, high: 150, slope_high: 33, scale_low: 0.7, scale_high: 1.45, clump: 0.85, clump_size: 80, seed: 5 }, stage.small ? 300 : 900, 64);
    oaks = stage.grow(models[1], { spacing: 9, density: 0.55, low: 21.6, high: 70, slope_high: 22, scale_low: 0.7, scale_high: 1.3, clump: 0.9, clump_size: 120, seed: 15 }, stage.small ? 250 : 800, 64);
    stage.grow(models[2], { spacing: 13, density: 0.5, low: 19, slope_high: 40, scale_low: 0.4, scale_high: 1.9, seed: 9, sink: 0.2 }, 380, 64);
    for (var _i = 0; _i < 3; _i++) stage.props[_i].per_frame = film == "" ? 4 : 400;
    balloon = [stage.thing(rich_balloon_model(#d8322a, #f5e6c4), 0.06), stage.thing(rich_balloon_model(#2f6fb5, #f2c230), 0.06)];
    if (film == "rain") { stage.sun_up = 16; stage.sun_colour = [3.9, 2.7, 1.6]; stage.clouds[0] = 0.56; stage.sky_low = [0.62, 0.52, 0.46]; stage.sky_high = [0.10, 0.17, 0.34]; }
    camera = new DemoCamera();
    tool = 0;               // 0 raise, 1 rain, 2 lower
    tools = ["Raise", "Rain", "Lower", "Season"];
    season = 0;             // 0 summer, 1 winter
    season_to = 0;
    busy = false;
    yaw = 250; pitch = -10; away = 300;
    old_mx = 0; old_my = 0; spread = 0;
    drops = 0;

    static rules = function()
    {
        terrain_rules_clear(terrain);
        stage_rule(terrain, 2, { high: 21.5, fade: 1.5, wobble: 1.5 });
        stage_rule(terrain, 3, { low: snow_low, fade: 12, slope_high: 47, slope_fade: 8, wobble: 24, wobble_size: 70 });
        stage_rule(terrain, 1, { slope_low: 42, slope_fade: 7 });
    };
    /// Where the snow begins: the whole land is painted again
    static snow_at = function(_low)
    {
        snow_low = _low;
        rules();
        terrain_rules_apply(terrain, 0, 0, 1024, 1024);
    };
    static use = function(_x, _y, _r, _dt)
    {
        if (tool == 1)
        {
            terrain_rain(terrain, _x, _y, _r * 1.4, 0.2, ceil(5200 * _dt * 10), 1000 + drops);
            drops++;
        }
        else
        {
            var _way = tool == 0 ? 1 : -1;
            terrain_raise(terrain, _x, _y, _r, 0.05, 30 * _dt * _way);
            terrain_roughen(terrain, _x, _y, _r * 0.95, 0.1, 9 * _dt, 21, 5);
            terrain_roughen(terrain, _x, _y, _r * 0.9, 0.1, 3.6 * _dt, 8, 6);
        }
        terrain_rules_apply(terrain, _x - _r * 1.5, _y - _r * 1.5, _x + _r * 1.5, _y + _r * 1.5);
    };
    static rain_drops = function(_x, _y, _r, _n)
    {
        for (var _i = 0; _i < _n; _i++) { var _a = random(360), _d = _r * sqrt(random(1)), _px = _x + lengthdir_x(_d, _a), _py = _y + lengthdir_y(_d, _a); stage.puffs.add(_px, _py, terrain_get_height(terrain, _px, _py) + 120, 0, 0, -150, 8, 0, 0.8, #c6d6ea, 0.75, 3, 0, 0); }
    };

    static step = function()
    {
        var _dt = film == "" ? min(0.05, delta_time / 1000000) : 1 / 60, _t = stage.time, _c = camera, _tx = 540, _ty = 490, _tz = 42;
        stage.view.brush = [0, 0, 0, 0];
        switch (film)
        {
            case "sculpt":
                // three strokes, each higher than the one before
                var _p = show_path([[500, 430], [575, 455], [640, 500], [590, 540], [520, 500], [560, 470], [600, 490], [565, 482], [568, 484]], clamp((_t - 0.1) / 8 * 8, 0, 7.99));
                var _r = lerp(88, 54, clamp(_t / 8, 0, 1));
                tool = 0;
                if (_t < 8) { use(_p[0], _p[1], _r, _dt * lerp(1.45, 0.72, clamp((_t - 3) / 4, 0, 1))); stage.view.brush = [_p[0], _p[1], _r, 1]; }
                _tx = 565; _ty = 490; _tz = 78;
                yaw = -64 + _t * 2.8; pitch = -13; away = 262;
                break;
            case "rain":
                tool = 1;
                if (_t > 0.4 && _t < 8.6)
                {
                    terrain_rain(terrain, 560, 470, 185, 0.3, floor(lerp(260, 1000, stage_ease(_t / 5))), 1000 + drops);
                    drops++;
                    terrain_rules_apply(terrain, 330, 240, 790, 700);
                }
                if (_t < 8.6) rain_drops(540, 510, 250, 70);
                _tx = 560; _ty = 475; _tz = 66;
                yaw = -40 - _t * 3.2; pitch = -14; away = 240;
                break;
            case "seasons":
                season = stage_ease((_t - 1.0) / 6.2);
                _tx = 445; _ty = 600; _tz = 46;
                yaw = 112 + _t * 3; pitch = -11; away = 250;
                break;
            default:
                play(_dt);
        }
        if (film != "sculpt" && film != "rain")
        {
            // summer, autumn, winter: the snow comes down from the mountains
            if (film == "") season += clamp(season_to - season, -_dt * 0.16, _dt * 0.16);
            var _low = lerp(168, -30, clamp((season - 0.12) / 0.88, 0, 1));
            if (abs(_low - snow_low) > (film == "" ? 4 : 0.2)) snow_at(_low);
            stage.leaf = [0.42, 0.11, 0.015, stage_ease(season / 0.42)];
            stage.snow = [_low + 6, stage_ease(season * 6)];
            stage.tints[0] = [lerp(0.82, 1.2, stage_ease(season * 2)), lerp(0.85, 0.76, stage_ease(season * 2)), lerp(0.7, 0.46, stage_ease(season * 2))];
            stage.sun_up = lerp(27, 17, season);
            stage.sun_colour = [lerp(3.9, 3.4, season), lerp(3.15, 2.65, season), lerp(2.2, 2.15, season)];
            if (season > 0.55) for (var _i = 0; _i < (film == "" ? 2 : 7) * season; _i++) { var _q = random_range(20, 120), _a = _c.yaw + random_range(-38, 38); stage.puffs.add(_c.x + dcos(_a) * _q, _c.y + dsin(_a) * _q, _c.z + random_range(0, 50), random_range(-3, 3), random_range(-3, 3), -7, 0.28, 0, 4, #ffffff, 0.9, 2, 0, 0); }
        }
        var _b = [[430, 560, 92, 0], [330, 470, 118, 2]];
        for (var _i = 0; _i < 2; _i++) balloon[_i].matrix = stage_matrix(_b[_i][0] + _t * 2.2, _b[_i][1] - _t * 1.2, _b[_i][2] + 3 * sin(_t * 0.5 + _b[_i][3]), _t * 5, 0, 0, 1.15);

        _c.yaw = yaw; _c.pitch = pitch; _c.fov = 50;
        _c.x = _tx - dcos(yaw) * dcos(pitch) * away;
        _c.y = _ty - dsin(yaw) * dcos(pitch) * away;
        _c.z = max(_tz - dsin(pitch) * away, terrain_get_height(terrain, _c.x, _c.y) + (film == "" ? 4 : 22));
        _c.place();
        stage.update(_c, _dt);
    };
    static play = function(_dt)
    {
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _two = device_mouse_check_button(1, mb_left), _c = camera;
        if (mouse_check_button(mb_right) || (_two && spread)) { yaw += (_mx - old_mx) * 0.3; pitch = clamp(pitch - (_my - old_my) * 0.3, -70, -4); }
        spread = _two;
        old_mx = _mx; old_my = _my;
        if (mouse_wheel_up()) away = max(60, away * 0.9);
        if (mouse_wheel_down()) away = min(480, away * 1.1);
        if (keyboard_check(vk_control) && keyboard_check_pressed(ord("Z"))) terrain_undo(terrain);
        if (_c.view == undefined) return;
        var _ray = _c.ray(_mx, _my), _hit = terrain_raycast(terrain, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 1500), _on = _hit.hit && _my > 40 && _mx > 150 && !_two;
        if (_on) stage.view.brush = [_hit.x, _hit.y, 45, 0.8];
        if (mouse_check_button_pressed(mb_left) && _on) { busy = true; terrain_undo_limit(terrain, 64); terrain_undo_begin(terrain); }
        if (busy && _on && tool < 3) { use(_hit.x, _hit.y, 45, _dt); if (tool == 1) rain_drops(_hit.x, _hit.y, 60, 4); }
        if (busy && !mouse_check_button(mb_left)) { busy = false; terrain_undo_end(terrain); }
    };
    static draw = function() { stage.draw(camera); };
    static gui = function()
    {
        for (var _i = 0; _i < 3; _i++) if (demo_button(16, 124 + _i * 30, 120, tools[_i], tool == _i)) tool = _i;
        if (demo_button(16, 124 + 3 * 30, 120, season_to ? "Summer" : "Winter", false)) season_to = 1 - season_to;
        demo_text(24, DEMO_H - 34, $"{stage.view.triangles} triangles of land    {string_format(stage.update_ms, 1, 2)} ms for the land each frame    {trees.count + oaks.count} trees    {fps} fps", #e2ecf5);
    };
    static clean = function()
    {
        vertex_delete_buffer(balloon[0].vb); vertex_delete_buffer(balloon[1].vb);
        stage.clean();
        for (var _i = 0; _i < array_length(models); _i++) buffer_delete(models[_i]);
    };
}
