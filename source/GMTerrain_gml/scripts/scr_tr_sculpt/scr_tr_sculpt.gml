// Page 2: a small map to sculpt with the mouse.

function PageSculpt() constructor
{
    title = "Sculpt";
    help = DEMO_TOUCH ? "One finger: use the tool.  Two fingers: turn the camera and zoom" : "Left button: use the tool.  Right button: turn the camera.  Wheel: zoom.  WASD: move.  Q E: size of the brush.  Ctrl+Z, Ctrl+Y: undo, redo";
    terrain = terrain_create(512, 512, 1, 4, 64);
    view = terrain_view_create(terrain, demo_grounds());
    view.fog_colour = [0.72, 0.81, 0.89];
    view.fog_start = 300;
    view.fog_end = 1600;
    camera = new DemoCamera();
    target = [256, 256];
    yaw = 60; pitch = -32; away = 210;
    tools = ["Raise", "Lower", "Smooth", "Flatten", "Roughen", "Paint", "Hole", "Fill hole", "Stamp", "Rain"];
    tool = 0;
    spread = 0; // between two fingers
    layer = 2;
    radius = 22;
    time = 0;
    busy = false;       // the button is down
    plane = 0;          // Flatten: the height where the stroke began
    under = undefined;  // what the mouse points at
    message = "";
    old_mx = 0; old_my = 0;
    edit_ms = 0;

    /// How steep, how high: what paints the land
    static add_rules = function()
    {
        var _r = new TerrainRule();
        _r.high = 6; _r.fade = 2; _r.wobble = 2;
        terrain_rule_add(terrain, 2, _r);
        _r = new TerrainRule();
        _r.low = 62; _r.fade = 8; _r.slope_high = 44; _r.slope_fade = 6; _r.wobble = 10;
        terrain_rule_add(terrain, 3, _r);
        _r = new TerrainRule();
        _r.slope_low = 36; _r.slope_fade = 7;
        terrain_rule_add(terrain, 1, _r);
    };
    static rain = function(_seed)
    {
        var _e = new TerrainErosion();
        _e.drops = 60000;
        _e.seed = _seed;
        terrain_undo_begin(terrain);
        terrain_erode(terrain, 0, 0, 512, 512, _e);
        terrain_rules_apply(terrain, 0, 0, 512, 512);
        terrain_undo_end(terrain);
    };

    // the land to begin with: no undo for it
    terrain_undo_limit(terrain, 0);
    terrain_raise(terrain, 256, 256, 400, 0, 14);
    terrain_roughen(terrain, 256, 256, 500, 0.9, 16, 130, 4);
    terrain_roughen(terrain, 256, 256, 500, 0.9, 5, 38, 5);
    terrain_roughen(terrain, 256, 256, 500, 0.9, 1.2, 9, 6);
    terrain_raise(terrain, 330, 215, 120, 0.1, 62);
    terrain_roughen(terrain, 330, 215, 120, 0.3, 26, 34, 7);
    terrain_roughen(terrain, 330, 215, 120, 0.3, 8, 11, 8);
    add_rules();
    rain(1);
    terrain_undo_limit(terrain, 64);

    // the stamp: a crater of 64 x 64 numbers
    crater = buffer_create(64 * 64 * 4, buffer_fixed, 4);
    for (var _y = 0; _y < 64; _y++)
        for (var _x = 0; _x < 64; _x++)
        {
            var _d = point_distance(_x, _y, 31.5, 31.5) / 31.5;
            buffer_write(crater, buffer_f32, _d >= 1 ? 0 : (_d < 0.55 ? -0.6 + 1.6 * sqr(_d / 0.55) : sqr(1 - (_d - 0.55) / 0.45)));
        }

    tree = demo_tree_model();
    var _o = new TerrainScatter();
    _o.spacing = 7; _o.density = 0.7; _o.layer = 0; _o.weight = 0.8; _o.slope_high = 28; _o.scale_low = 0.7; _o.scale_high = 1.3; _o.clump = 0.8; _o.clump_size = 60;
    trees = terrain_props_create(view, tree, DEMO_STRIDE, demo_format(), _o, 700);
    trees.piece = 64;
    trees.per_frame = 2;

    /// One frame of the tool at a place
    static use = function(_x, _y, _dt)
    {
        switch (tool)
        {
            case 0: terrain_raise(terrain, _x, _y, radius, 0.1, 26 * _dt); break;
            case 1: terrain_raise(terrain, _x, _y, radius, 0.1, -26 * _dt); break;
            case 2: terrain_smooth(terrain, _x, _y, radius, 0.3, min(1, 9 * _dt)); break;
            case 3: terrain_flatten(terrain, _x, _y, radius, 0.6, plane, min(1, 6 * _dt)); break;
            case 4: terrain_roughen(terrain, _x, _y, radius, 0.2, 16 * _dt, 7, 3); break;
            case 5: terrain_paint(terrain, _x, _y, radius, 0.4, layer, min(1, 6 * _dt)); break;
            case 6: terrain_dig(terrain, _x, _y, radius * 0.4, true); break;
            case 7: terrain_dig(terrain, _x, _y, radius, false); break;
            case 8: terrain_stamp(terrain, crater, 0, 64, 64, _x, _y, radius * 2, radius * 2, 0, radius * 0.5, TerrainStamp.Add); break;
            case 9: terrain_rain(terrain, _x, _y, radius * 1.5, 0, 60, irandom(1000000)); break;
        }
        // the shape has changed: paint it again
        var _r = radius * 1.6;
        if (tool < 5 || tool > 7) terrain_rules_apply(terrain, _x - _r, _y - _r, _x + _r, _y + _r);
    };

    static step = function()
    {
        var _dt = min(0.1, delta_time / 1000000), _c = camera;
        time += _dt;
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (mouse_check_button(mb_right)) { yaw += (_mx - old_mx) * 0.3; pitch = clamp(pitch - (_my - old_my) * 0.3, -88, -5); }
        var _fingers = device_mouse_check_button(0, mb_left) && device_mouse_check_button(1, mb_left);
        if (_fingers)
        {
            var _far = point_distance(_mx, _my, device_mouse_x_to_gui(1), device_mouse_y_to_gui(1));
            if (spread > 0)
            {
                yaw += (_mx - old_mx) * 0.3; pitch = clamp(pitch - (_my - old_my) * 0.3, -88, -5);
                away = clamp(away * spread / max(1, _far), 20, 700);
            }
            spread = _far;
        }
        else spread = 0;
        old_mx = _mx; old_my = _my;
        if (mouse_wheel_up()) away = max(20, away * 0.88);
        if (mouse_wheel_down()) away = min(700, away * 1.13);
        if (keyboard_check(vk_control))
        {
            if (keyboard_check_pressed(ord("Z"))) terrain_undo(terrain);
            if (keyboard_check_pressed(ord("Y"))) terrain_redo(terrain);
        }
        else
        {
            var _f = keyboard_check(ord("W")) - keyboard_check(ord("S")), _s = keyboard_check(ord("D")) - keyboard_check(ord("A")), _v = away * 0.8 * _dt;
            target[0] = clamp(target[0] + (dcos(yaw) * _f - dsin(yaw) * _s) * _v, 0, 512);
            target[1] = clamp(target[1] + (dsin(yaw) * _f + dcos(yaw) * _s) * _v, 0, 512);
            radius = clamp(radius * (1 + (keyboard_check(ord("E")) - keyboard_check(ord("Q"))) * _dt * 1.5), 3, 90);
        }
        place();

        // what is under the mouse
        var _ray = _c.ray(_mx, _my);
        under = terrain_raycast(terrain, _c.x, _c.y, _c.z, _ray[0], _ray[1], _ray[2], 3000);
        var _menu = _my < 116 || _mx < 150;
        if (mouse_check_button_pressed(mb_left) && under.hit && !_menu)
        {
            busy = true;
            plane = under.z;
            terrain_undo_begin(terrain); // all until the button goes up is one step
            if (tool == 8) use(under.x, under.y, 0);
        }
        if (busy && under.hit && tool != 8)
        {
            var _t = get_timer();
            use(under.x, under.y, _dt);
            edit_ms = lerp(edit_ms, (get_timer() - _t) / 1000, 0.2);
        }
        if (busy && (_fingers || !mouse_check_button(mb_left))) { busy = false; terrain_undo_end(terrain); }
        view.brush = under.hit && !_menu ? [under.x, under.y, tool == 6 ? radius * 0.4 : radius, 0.9] : [0, 0, 0, 0];
        refresh();
    };

    static place = function()
    {
        var _c = camera;
        _c.yaw = yaw; _c.pitch = pitch;
        _c.x = target[0] - dcos(yaw) * dcos(pitch) * away;
        _c.y = target[1] - dsin(yaw) * dcos(pitch) * away;
        _c.z = max(terrain_get_height(terrain, target[0], target[1]) - dsin(pitch) * away, terrain_get_height(terrain, _c.x, _c.y) + 2);
        _c.place();
    };
    static refresh = function()
    {
        terrain_view_update(view, camera.x, camera.y, camera.z, camera.view, camera.projection);
        trees.update(target[0], target[1]);
    };

    static draw = function()
    {
        if (camera.view == undefined) return;
        camera.apply();
        gpu_set_cullmode(cull_noculling);
        demo_draw_sky(view, time);
        gpu_set_cullmode(cull_counterclockwise);
        terrain_view_draw(view);
        gpu_set_cullmode(cull_noculling);
        demo_draw_props([trees], view, camera, time);
        demo_draw_water(view, time, 0);
    };

    static gui = function()
    {
        for (var _i = 0; _i < array_length(tools); _i++) if (demo_button(16, 124 + _i * 30, 120, tools[_i], tool == _i)) tool = _i;
        if (tool == 5)
        {
            var _names = ["Grass", "Rock", "Sand", "Snow"];
            for (var _i = 0; _i < 4; _i++) if (demo_button(16, 440 + _i * 30, 120, _names[_i], layer == _i)) layer = _i;
        }
        if (demo_button(160, 86, 80, "Undo", false)) terrain_undo(terrain);
        if (demo_button(246, 86, 80, "Redo", false)) terrain_redo(terrain);
        if (demo_button(332, 86, 170, "Rain everywhere", false)) rain(irandom(1000000));
        if (demo_button(508, 86, 170, "Paint by rules", false)) terrain_rules_apply(terrain, 0, 0, 512, 512);
        if (demo_button(684, 86, 80, "Save", false)) save_map();
        if (demo_button(770, 86, 80, "Load", false)) load_map();
        demo_text(870, 91, message, #ffd166);
        var _i2 = terrain_get_info(terrain);
        demo_text(24, DEMO_H - 34, $"{view.draws} draws, {view.triangles} triangles    {string_format(edit_ms, 1, 2)} ms for an edit    {_i2.undo_steps} steps to undo, {floor(_i2.undo_bytes / 1024)} KB    {trees.count} trees    {fps} fps", #e2ecf5);
    };

    /// Through a buffer: that works the same on every platform, HTML5 too
    static save_map = function()
    {
        terrain_save_result(terrain, TerrainPrecision.Small);
        var _b = terrain_result_buffer();
        buffer_save(_b, "sculpted.gmterrain");
        message = $"Saved {buffer_get_size(_b) div 1024} KB";
        buffer_delete(_b);
    };
    static load_map = function()
    {
        var _b = file_exists("sculpted.gmterrain") ? buffer_load("sculpted.gmterrain") : -1;
        if (_b == -1) { message = "Nothing was saved yet"; return; }
        var _t = terrain_open_buffer(_b, 0, buffer_get_size(_b), false);
        buffer_delete(_b);
        if (_t == 0) { message = terrain_last_error(); return; }
        // the new terrain takes the place of the old one
        trees.destroy();
        terrain_view_destroy(view);
        terrain_destroy(terrain);
        terrain = _t;
        view.terrain = _t;
        add_rules();
        message = "Loaded";
    };

    static clean = function()
    {
        trees.destroy();
        terrain_view_destroy(view);
        terrain_destroy(terrain);
        buffer_delete(crater);
        buffer_delete(tree);
    };
}
