// Page: the whole island of 4 x 4 km from above, down to its trees. L shows the triangles, one colour for each level of detail: near
// the camera they are small, far away 2, 4, 8... times as large. Press it again and the finished land runs over the lines.

function PageLevels(_film = "") constructor
{
    title = "";
    help = DEMO_TOUCH ? "Slide a finger up and down: height.  Tap with two: lines" : "Mouse wheel or up and down: height.  Left, right: turn.  L: the triangles";
    film = _film;
    seconds = _film == "dive" ? 11 : 10;
    terrain = terrain_open(terrain_included_file("island.gmterrain"), true);
    terrain_set_memory_limit(terrain, 400);
    stage = new TrStage(terrain, 4096);
    stage.sun_way = 228; stage.sun_up = 24;
    stage.sun_colour = [4.1, 3.2, 2.2];
    stage.ambient = [0.24, 0.33, 0.50];
    stage.sky_low = [0.66, 0.70, 0.74];
    stage.sky_high = [0.07, 0.20, 0.50];
    stage.mist = [0.00022, 0.010, 0, 0.00005];
    stage.clouds = [0.46, 1, 0, 0];
    stage.shadows_of_clouds = 0.5;
    stage.tints = [[0.78, 0.80, 0.68], [0.135, 0.118, 0.105], [1.15, 1.0, 0.80], [0.98, 1.0, 1.06]];
    stage.rock = [0.35, 11, 6, 0.9];
    stage.water = { level: 0, deep: [0.005, 0.06, 0.12], shallow: [0.06, 0.34, 0.34], river: 0 };
    models = [rich_fir_model(6), rich_oak_model(), rich_boulder_model(#857c72)];
    trees = stage.grow(models[0], { spacing: 11, density: 0.72, layer: 0, weight: 0.75, low: 9, high: 190, slope_high: 31, scale_low: 0.9, scale_high: 2.0, clump: 0.85, clump_size: 110, seed: 5 }, stage.small ? 400 : 1500, 128);
    stage.grow(models[2], { spacing: 24, density: 0.5, low: 1, slope_high: 38, scale_low: 0.4, scale_high: 2.4, seed: 9, sink: 0.2 }, 600, 128);
    for (var _i = 0; _i < 2; _i++) stage.props[_i].per_frame = film == "" ? 3 : 400;
    camera = new DemoCamera();
    camera.near_z = 1;
    camera.far_z = 14000;
    high = 900; high_to = 900;
    yaw = 60;
    wire = false; wave = 9000;
    old_my = 0; old_two = false;
    dive = [[2048, 760, 2700, 90, -53], [2080, 900, 1750, 86, -46], [2050, 1120, 900, 76, -36], [1900, 1260, 330, 60, -22], [1720, 1300, 130, 48, -10], [1610, 1310, 70, 42, -4], [1560, 1330, 50, 40, -2]];
    flight = [[200, 500, 620, 38, -22], [480, 720, 560, 40, -20], [780, 960, 510, 43, -18], [1080, 1200, 480, 47, -16]];

    static height = function(_x, _y) { return max(0, terrain_get_height(terrain, _x, _y)); };
    static step = function()
    {
        if (!terrain_is_ready(terrain)) { if (terrain_exists(terrain)) terrain_update(terrain, 4); return; }
        var _dt = film == "" ? min(0.05, delta_time / 1000000) : 1 / 60, _t = stage.time, _c = camera;
        _c.fov = 52;
        if (film == "dive")
        {
            var _p = show_path(dive, 6 * stage_ease(0.06 + 0.94 * _t / 10.6) );
            _c.x = _p[0]; _c.y = _p[1]; _c.z = max(_p[2], height(_p[0], _p[1]) + 26); _c.yaw = _p[3]; _c.pitch = _p[4];
        }
        else if (film == "lines")
        {
            var _p = show_path(flight, 3 * clamp(_t / 10, 0, 1));
            _c.x = _p[0]; _c.y = _p[1]; _c.z = _p[2]; _c.yaw = _p[3]; _c.pitch = _p[4];
            wire = _t < 8.6;
            wave = _t < 3.2 ? 0 : power((_t - 3.2) / 5, 1.9) * 3600;
            if (!wire) wave = 9000;
        }
        else
        {
            var _my = device_mouse_y_to_gui(0), _two = device_mouse_check_button(1, mb_left);
            if (mouse_wheel_up()) high_to *= 0.8;
            if (mouse_wheel_down()) high_to *= 1.25;
            high_to *= 1 + (keyboard_check(vk_up) - keyboard_check(vk_down)) * _dt;
            if (mouse_check_button(mb_left) && !mouse_check_button_pressed(mb_left) && !_two) high_to *= exp((old_my - _my) * 0.006);
            old_my = _my;
            high_to = clamp(high_to, 14, 2600);
            high = lerp(high, high_to, 1 - exp(-3 * _dt));
            yaw += (keyboard_check(vk_right) - keyboard_check(vk_left)) * 40 * _dt + 2 * _dt;
            if (keyboard_check_pressed(ord("L")) || (_two && !old_two)) { wire = !wire; wave = wire ? -20 : 0; }
            old_two = _two;
            if (!wire) wave += (60 + wave * 1.6) * _dt;
            var _tilt = lerp(-4, -47, clamp(ln(high / 14) / ln(2600 / 14), 0, 1)), _back = high * 1.1;
            _c.x = clamp(1900 - dcos(yaw) * _back, -2000, 6000); _c.y = clamp(1500 - dsin(yaw) * _back, -2000, 6000);
            _c.z = height(clamp(_c.x, 0, 4096), clamp(_c.y, 0, 4096)) + high; _c.yaw = yaw; _c.pitch = _tilt;
        }
        _c.near_z = clamp((_c.z - height(clamp(_c.x, 0, 4096), clamp(_c.y, 0, 4096))) * 0.05, 0.5, 12);
        _c.place();
        // the wave starts under the camera's view
        var _on = wire || (wave < 8000);
        stage.lines = [_c.x + dcos(_c.yaw) * 260, _c.y + dsin(_c.yaw) * 260, wire && film == "" ? -20 : wave, _on];
        stage.clouds[3] = _on && wave < 1 ? 1 : (_on ? clamp(1 - wave / 3400, 0, 1) : 0);
        if (film != "" && _t == 0) terrain_load_all(terrain);
        stage.update(_c, _dt);
    };
    static draw = function() { stage.draw(camera); };
    static gui = function() { if (stage.view.info != undefined) demo_text(24, DEMO_H - 34, $"{stage.view.triangles} triangles of land in {stage.view.draws} draws, of {2048 * 2048 * 2} in the whole map    {trees.count} trees    {fps} fps", #e2ecf5); };
    static clean = function()
    {
        stage.clean();
        for (var _i = 0; _i < array_length(models); _i++) buffer_delete(models[_i]);
    };
}
