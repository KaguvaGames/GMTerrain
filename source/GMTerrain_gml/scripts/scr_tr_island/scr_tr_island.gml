// Page 1: an island of 4 x 4 km that streams in from its file while you walk.

function PageIsland() constructor
{
    title = "An island of 4 x 4 km, streamed from a 6 MB file";
    help = DEMO_TOUCH ? "Slide a finger: look around.  Hold a second finger on the screen: walk" : "WASD: walk.  Hold the mouse button: look around.  Shift: faster.  Space: jump.  F: fly.  L: simple shader.  N: no trees";
    terrain = terrain_open(terrain_included_file("island.gmterrain"), true);
    open_error = terrain_last_error();
    view = terrain_view_create(terrain, demo_grounds());
    view.fog_colour = [0.72, 0.81, 0.89];
    view.fog_start = 250;
    view.fog_end = 4200;
    camera = new DemoCamera();
    camera.x = 1500; camera.y = 1300; camera.yaw = 40;
    flying = false;
    vz = 0;
    time = 0;
    started = false;
    props_on = true;
    lite = false;
    old_mx = 0; old_my = 0;
    shot = undefined; // the autotest puts the camera here: [x, y, height above the ground, yaw, pitch]
    update_ms = 0;

    // what grows where
    tree = demo_tree_model();
    rock = demo_rock_model();
    grass = demo_grass_model();
    var _o = new TerrainScatter();
    _o.spacing = 9; _o.density = 0.75; _o.layer = 0; _o.weight = 0.75; _o.low = 9; _o.high = 190; _o.slope_high = 30;
    _o.scale_low = 0.8; _o.scale_high = 1.7; _o.clump = 0.85; _o.clump_size = 110; _o.seed = 5;
    trees = terrain_props_create(view, tree, DEMO_STRIDE, demo_format(), _o, 900);
    trees.piece = 128;
    _o = new TerrainScatter();
    _o.spacing = 24; _o.density = 0.5; _o.low = 2; _o.slope_high = 38; _o.scale_low = 0.35; _o.scale_high = 2.2; _o.seed = 9; _o.sink = 0.1;
    rocks = terrain_props_create(view, rock, DEMO_STRIDE, demo_format(), _o, 450);
    rocks.lean = 0.7;
    _o = new TerrainScatter();
    _o.spacing = 0.62; _o.layer = 0; _o.weight = 0.55; _o.low = 7; _o.slope_high = 36; _o.scale_low = 0.7; _o.scale_high = 1.5; _o.seed = 3;
    tufts = terrain_props_create(view, grass, DEMO_STRIDE, demo_format(), _o, 44);
    tufts.lean = 0.5;
    tufts.piece = 11;
    tufts.per_frame = 3;

    static step = function()
    {
        var _dt = min(0.1, delta_time / 1000000), _c = camera;
        time += _dt;
        if (!terrain_is_ready(terrain)) // HTML5: the first part of the file is on its way
        {
            if (terrain_exists(terrain)) terrain_update(terrain, 4);
            return;
        }
        if (keyboard_check_pressed(ord("F"))) flying = !flying;
        if (keyboard_check_pressed(ord("L"))) lite = !lite;
        if (keyboard_check_pressed(ord("N"))) props_on = !props_on;
        view.shader = lite ? shd_terrain_lite : shd_terrain;
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (mouse_check_button(mb_left) && !mouse_check_button_pressed(mb_left))
        {
            _c.yaw += (_mx - old_mx) * 0.25;
            _c.pitch = clamp(_c.pitch - (_my - old_my) * 0.25, -85, 85);
        }
        old_mx = _mx; old_my = _my;

        // walk or fly
        var _f = keyboard_check(ord("W")) - keyboard_check(ord("S")), _s = keyboard_check(ord("D")) - keyboard_check(ord("A"));
        if (device_mouse_check_button(1, mb_left)) _f = 1; // a second finger
        var _v = (flying ? 60 : 7) * (keyboard_check(vk_shift) ? 4 : 1) * _dt;
        if (_f != 0 && _s != 0) _v *= 0.707;
        _c.x = clamp(_c.x + (dcos(_c.yaw) * _f - dsin(_c.yaw) * _s) * _v, 0, 4096);
        _c.y = clamp(_c.y + (dsin(_c.yaw) * _f + dcos(_c.yaw) * _s) * _v, 0, 4096);
        if (shot != undefined) { _c.x = shot[0]; _c.y = shot[1]; _c.yaw = shot[3]; _c.pitch = shot[4]; }
        var _ground = max(0, terrain_get_height(terrain, _c.x, _c.y)) + 1.8;
        if (flying) { _c.z += (dsin(_c.pitch) * _f + keyboard_check(vk_space)) * _v; vz = 0; }
        else
        {
            var _stands = _c.z < _ground + 0.4 && vz <= 0;
            vz = _stands ? (keyboard_check(vk_space) ? 7 : 0) : vz - 20 * _dt;
            _c.z = _stands && vz == 0 ? _ground : _c.z + vz * _dt;
        }
        if (!started) { started = true; _c.z = _ground; }
        _c.z = max(_c.z, _ground);
        if (shot != undefined) _c.z = _ground - 1.8 + shot[2];
        _c.place();

        var _t = get_timer();
        terrain_view_update(view, _c.x, _c.y, _c.z, _c.view, _c.projection);
        update_ms = lerp(update_ms, (get_timer() - _t) / 1000, 0.1);
        if (props_on)
        {
            trees.update(_c.x, _c.y);
            rocks.update(_c.x, _c.y);
            tufts.update(_c.x, _c.y);
        }
    };

    static draw = function()
    {
        if (camera.view == undefined || view.info == undefined) return;
        camera.apply();
        gpu_set_cullmode(cull_noculling);
        demo_draw_sky(view, time);
        gpu_set_cullmode(cull_counterclockwise);
        terrain_view_draw(view);
        gpu_set_cullmode(cull_noculling);
        if (props_on) demo_draw_props([trees, rocks, tufts], view, camera, time);
        demo_draw_water(view, time, 0);
    };

    static gui = function()
    {
        if (view.info == undefined)
        {
            demo_text(24, 120, terrain_exists(terrain) ? "Loading the map..." : "The map could not be opened: " + open_error, #ffd166, 1.4);
            return;
        }
        var _i = terrain_get_info(terrain);
        demo_text(24, DEMO_H - 58, $"{view.draws} draws, {view.triangles} triangles, {_i.meshes} meshes    {_i.tiles} of {_i.tiles_all} tiles loaded, {floor(_i.memory / 1048576)} MB    {trees.count} trees, {tufts.count} tufts of grass", #e2ecf5);
        demo_text(24, DEMO_H - 34, $"x {floor(camera.x)}  y {floor(camera.y)}  z {floor(camera.z)}    {string_format(update_ms, 1, 2)} ms for the land each frame    {fps} fps    threads: {terrain_get_threads()}", #e2ecf5);
    };

    static clean = function()
    {
        trees.destroy(); rocks.destroy(); tufts.destroy();
        terrain_view_destroy(view);
        terrain_destroy(terrain);
        buffer_delete(tree); buffer_delete(rock); buffer_delete(grass);
    };
}
