// Page: low through a canyon at sunrise, behind a red biplane. The canyon is a height map of 1024 x 1024 cells, washed out by
// terrain_erode and painted by rules. The plane asks the land for its height to stay above it.

function PageCanyon(_film = "") constructor
{
    title = "";
    help = DEMO_TOUCH ? "Slide a finger: steer the plane" : "Mouse or arrow keys: steer the plane";
    film = _film;
    seconds = 10;
    terrain = terrain_create(1024, 1024, 1, 4, 64);
    terrain_undo_limit(terrain, 0);
    stage_make_land(terrain, 0, 1024, 160);
    var _e = new TerrainErosion();
    _e.drops = 160000; _e.seed = 4; _e.life = 40;
    terrain_erode(terrain, 0, 0, 1024, 1024, _e);
    terrain_smooth(terrain, 512, 512, 760, 0.95, 0.30); // walls this steep show every cell
    stage_rule(terrain, 2, { high: 30, fade: 6, slope_high: 30, slope_fade: 8, wobble: 6 });
    stage_rule(terrain, 2, { low: 60, fade: 4, slope_high: 20, slope_fade: 8, strength: 0.85 });
    stage_rule(terrain, 1, { slope_low: 30, slope_fade: 9 });
    stage_rule(terrain, 1, { high: 9, fade: 1.5 });
    terrain_rules_apply(terrain, 0, 0, 1024, 1024);
    stage = new TrStage(terrain, 1024);
    stage.sun_way = 17; stage.sun_up = 13;
    stage.sun_colour = [4.3, 2.45, 1.30];
    stage.ambient = [0.30, 0.33, 0.48];
    stage.sky_low = [0.98, 0.56, 0.30];
    stage.sky_high = [0.13, 0.25, 0.52];
    stage.mist = [0.0026, 0.030, 8, 0.00006];
    stage.clouds = [0.47, 1, 0, 0];
    stage.tints = [[0.9, 0.95, 0.6], [0.60, 0.235, 0.105], [0.95, 0.56, 0.33], [1, 1, 1]];
    stage.rock = [0.95, 7.5, 4.6, 0.95];
    stage.water = { level: 8, deep: [0.01, 0.10, 0.10], shallow: [0.10, 0.32, 0.26], river: 1 };
    models = [rich_bush_model(#8f9f50), rich_oak_model(), rich_boulder_model(#b06a44)];
    stage.grow(models[0], { spacing: 5, density: 0.6, low: 9.6, high: 26, slope_high: 30, scale_low: 0.6, scale_high: 1.7, clump: 0.8, clump_size: 40, seed: 2 }, 420, 64);
    stage.grow(models[1], { spacing: 11, density: 0.55, low: 10.5, high: 22, slope_high: 24, scale_low: 0.55, scale_high: 1.1, clump: 0.9, clump_size: 60, seed: 6 }, 500, 64);
    stage.grow(models[2], { spacing: 9, density: 0.5, low: 6.5, high: 24, slope_high: 40, scale_low: 0.5, scale_high: 2.6, clump: 0.5, clump_size: 50, seed: 8, sink: 0.2 }, 400, 64);
    stage.grow(models[0], { spacing: 8, density: 0.5, low: 60, slope_high: 24, scale_low: 0.8, scale_high: 2.2, clump: 0.7, clump_size: 60, seed: 12 }, 420, 64);
    for (var _i = 0; _i < 4; _i++) stage.props[_i].per_frame = film == "" ? 3 : 400;
    plane = stage.thing(rich_plane_model(), 0.35);
    propeller = stage.thing(rich_propeller_model(), 0.2, false);
    camera = new DemoCamera();
    camera.near_z = 0.5;
    place_x = 250;            // how far along the canyon
    off_y = 0; off_z = 0;     // steered away from the middle
    aim_y = 0; aim_z = 0;
    roll = 0; nose = 0;
    old_y = undefined; old_z = 0;
    eye_y = undefined; eye_z = 0; eye_yaw = 0;

    static way = function(_x) { return 512 + 92 * sin(_x * 0.0115) + 38 * sin(_x * 0.024 + 1); };
    static highest = function(_x, _y, _r)
    {
        var _h = terrain_get_height(terrain, _x, _y);
        for (var _i = 0; _i < 6; _i++) _h = max(_h, terrain_get_height(terrain, _x + lengthdir_x(_r, _i * 60), _y + lengthdir_y(_r, _i * 60)));
        return max(8, _h);
    };

    static step = function()
    {
        var _dt = film == "" ? min(0.05, delta_time / 1000000) : 1 / 60, _t = stage.time;
        place_x += 40 * _dt;
        if (place_x > 860) { place_x = 120; eye_y = undefined; old_y = undefined; }
        if (film == "")
        {
            var _h = keyboard_check(vk_right) - keyboard_check(vk_left), _v = keyboard_check(vk_up) - keyboard_check(vk_down);
            if (_h != 0 || _v != 0) { aim_y = clamp(aim_y + _h * 26 * _dt, -24, 24); aim_z = clamp(aim_z + _v * 26 * _dt, -8, 70); }
            else if (mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 40) { aim_y = (device_mouse_x_to_gui(0) / DEMO_W - 0.5) * 48; aim_z = (0.62 - device_mouse_y_to_gui(0) / DEMO_H) * 80; }
        }
        else
        {
            aim_y = 7 * sin(_t * 1.25 + 0.4);
            aim_z = 2.5 * sin(_t * 0.9) + 20 * stage_ease((_t - 6.2) / 3.4);
        }
        off_y = lerp(off_y, aim_y, 1 - exp(-2.2 * _dt));
        off_z = lerp(off_z, aim_z, 1 - exp(-2.2 * _dt));
        var _x = place_x, _y = way(_x) + off_y, _floor = highest(_x + 5, way(_x + 5) + off_y, 6), _z = max(20 + off_z, _floor + 5);
        if (old_y == undefined) { old_y = _y; old_z = _z; }
        _z = lerp(old_z, _z, 1 - exp(-5 * _dt));
        var _vy = (_y - old_y) / max(0.001, _dt), _vz = (_z - old_z) / max(0.001, _dt), _lean = way(_x + 16) - 2 * way(_x + 4) + way(_x - 8);
        old_y = _y; old_z = _z;
        var _want = clamp(_lean * 10 + (aim_y - off_y) * 3, -58, 58);
        roll = lerp(roll, _want, 1 - exp(-4 * _dt));
        nose = lerp(nose, darctan2(_vz, 40), 1 - exp(-5 * _dt));
        var _head = darctan2(_vy, 40);
        var _m = stage_matrix(_x, _y, _z + 0.25 * sin(_t * 2.1), _head, nose, roll, 1);
        plane.matrix = _m;
        propeller.matrix = matrix_multiply(stage_matrix(2.75, 0, 0, 0, 0, _t * 2900, 1), _m);

        // the camera follows a little later, and looks where the plane is going
        var _back = 13, _cy = way(_x - _back) + off_y * 0.55, _cz = _z + 3.6;
        if (eye_y == undefined) { eye_y = _cy; eye_z = _cz; eye_yaw = _head; }
        eye_y = lerp(eye_y, _cy, 1 - exp(-6 * _dt));
        eye_z = lerp(eye_z, max(_cz, highest(_x - _back, eye_y, 3) + 2), 1 - exp(-3.5 * _dt));
        var _to = darctan2(way(_x + 26) + off_y * 0.5 - eye_y, 26 + _back);
        eye_yaw = lerp(eye_yaw, _to, 1 - exp(-4 * _dt));
        var _c = camera;
        _c.x = _x - _back; _c.y = eye_y; _c.z = eye_z;
        _c.yaw = eye_yaw;
        _c.pitch = -3 + nose * 0.25;
        _c.fov = 62;
        _c.place();
        stage.update(_c, _dt);
    };
    static draw = function() { stage.draw(camera); };
    static gui = function() { demo_text(24, DEMO_H - 34, $"{stage.view.triangles} triangles of land in {stage.view.draws} draws    {string_format(stage.update_ms, 1, 2)} ms for the land each frame    {fps} fps", #e2ecf5); };
    static clean = function()
    {
        vertex_delete_buffer(plane.vb); vertex_delete_buffer(propeller.vb);
        stage.clean();
        for (var _i = 0; _i < array_length(models); _i++) buffer_delete(models[_i]);
    };
}
