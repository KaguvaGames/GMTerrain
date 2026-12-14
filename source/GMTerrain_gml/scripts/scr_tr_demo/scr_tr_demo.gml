// Shared pieces of the demo. The pages are in scr_tr_island and scr_tr_sculpt.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false
#macro DEMO_STRIDE 28
#macro DEMO_TOUCH (os_type == os_android || os_type == os_ios)

function demo_grounds() { return [sprite_get_texture(spr_tr_grass, 0), sprite_get_texture(spr_tr_rock, 0), sprite_get_texture(spr_tr_sand, 0), sprite_get_texture(spr_tr_snow, 0)]; }

/// The demo's models: position, normal, colour (DEMO_STRIDE bytes). The colour's alpha is how much the wind moves the vertex
function demo_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        _format = vertex_format_end();
    }
    return _format;
}

/// Builds a model triangle by triangle
function DemoModel() constructor
{
    buffer = buffer_create(4096, buffer_grow, 1);

    static vertex = function(_p, _n, _colour, _sway)
    {
        for (var _i = 0; _i < 3; _i++) buffer_write(buffer, buffer_f32, _p[_i]);
        for (var _i = 0; _i < 3; _i++) buffer_write(buffer, buffer_f32, _n[_i]);
        buffer_write(buffer, buffer_u8, colour_get_red(_colour));
        buffer_write(buffer, buffer_u8, colour_get_green(_colour));
        buffer_write(buffer, buffer_u8, colour_get_blue(_colour));
        buffer_write(buffer, buffer_u8, floor(_sway * 255));
    };
    /// One triangle with flat light, away from the point `_in`
    static triangle = function(_a, _b, _c, _in, _colour, _sway = [0, 0, 0])
    {
        var _ux = _b[0] - _a[0], _uy = _b[1] - _a[1], _uz = _b[2] - _a[2], _vx = _c[0] - _a[0], _vy = _c[1] - _a[1], _vz = _c[2] - _a[2];
        var _n = [_uy * _vz - _uz * _vy, _uz * _vx - _ux * _vz, _ux * _vy - _uy * _vx];
        var _l = max(0.000001, sqrt(_n[0] * _n[0] + _n[1] * _n[1] + _n[2] * _n[2]));
        if (_n[0] * (_a[0] - _in[0]) + _n[1] * (_a[1] - _in[1]) + _n[2] * (_a[2] - _in[2]) < 0) _l = -_l;
        _n = [_n[0] / _l, _n[1] / _l, _n[2] / _l];
        vertex(_a, _n, _colour, _sway[0]);
        vertex(_b, _n, _colour, _sway[1]);
        vertex(_c, _n, _colour, _sway[2]);
    };
    static cone = function(_z, _height, _radius, _top, _sides, _colour, _turn, _sway = 0)
    {
        var _in = [0, 0, _z + _height * 0.3];
        for (var _i = 0; _i < _sides; _i++)
        {
            var _a = _turn + 360 * _i / _sides, _b = _turn + 360 * (_i + 1) / _sides;
            var _c = merge_colour(_colour, c_black, 0.06 * (_i mod 3));
            var _p = [lengthdir_x(_radius, _a), lengthdir_y(_radius, _a), _z], _q = [lengthdir_x(_radius, _b), lengthdir_y(_radius, _b), _z];
            var _r = [lengthdir_x(_top, _a), lengthdir_y(_top, _a), _z + _height], _s = [lengthdir_x(_top, _b), lengthdir_y(_top, _b), _z + _height];
            triangle(_p, _q, _r, _in, _c, [0, 0, _sway]);
            if (_top > 0) triangle(_q, _s, _r, _in, _c, [0, _sway, _sway]);
            else triangle(_q, _p, [0, 0, _z + _height * 0.12], [0, 0, _z + _height], merge_colour(_c, c_black, 0.45));
        }
    };
    /// The finished model: only the bytes that were written
    static finish = function()
    {
        var _n = buffer_tell(buffer), _b = buffer_create(_n, buffer_fixed, 1);
        buffer_copy(buffer, 0, _n, _b, 0);
        buffer_delete(buffer);
        buffer = _b;
        return _b;
    };
}

function demo_tree_model()
{
    var _m = new DemoModel();
    _m.cone(-0.6, 2.6, 0.28, 0.2, 5, #5b4632, 0);
    _m.cone(1.2, 3.2, 1.9, 0, 8, #2f5a2c, 10, 0.1);
    _m.cone(2.9, 2.9, 1.5, 0, 8, #386a33, 33, 0.2);
    _m.cone(4.5, 2.7, 1.05, 0, 8, #44793a, 5, 0.35);
    return _m.finish();
}

function demo_rock_model()
{
    var _m = new DemoModel(), _r = [1.15, 0.9, 1.05, 0.8, 1.2, 0.95, 1], _low = [], _high = [];
    for (var _i = 0; _i < 7; _i++)
    {
        var _a = _i * 360 / 7;
        array_push(_low, [lengthdir_x(_r[_i], _a), lengthdir_y(_r[_i] * 0.8, _a), -0.35]);
        array_push(_high, [lengthdir_x(_r[(_i + 3) mod 7] * 0.72, _a + 14), lengthdir_y(_r[(_i + 2) mod 7] * 0.55, _a + 14), 0.45 + 0.12 * (_i mod 3)]);
    }
    for (var _i = 0; _i < 7; _i++)
    {
        var _j = (_i + 1) mod 7, _c = merge_colour(#8a837a, #5f5a54, (_i * 3 mod 7) / 7);
        _m.triangle(_low[_i], _low[_j], _high[_i], [0, 0, 0], _c);
        _m.triangle(_low[_j], _high[_j], _high[_i], [0, 0, 0], _c);
        _m.triangle(_high[_i], _high[_j], [0.1, 0, 0.82], [0, 0, 0], merge_colour(_c, c_white, 0.12));
    }
    return _m.finish();
}

/// A tuft: blades with the light of the ground below them
function demo_grass_model()
{
    var _m = new DemoModel(), _n = [0, 0, 1];
    for (var _i = 0; _i < 9; _i++)
    {
        var _a = _i * 137.5, _d = 0.09 * sqrt(_i + 0.5), _x = lengthdir_x(_d, _a), _y = lengthdir_y(_d, _a), _h = 0.34 + 0.07 * (_i * 5 mod 4);
        var _wx = lengthdir_x(0.022, _a + 70), _wy = lengthdir_y(0.022, _a + 70), _lean = 0.10 + 0.03 * (_i mod 3);
        var _c = merge_colour(#7f9a48, #a3a95c, (_i * 4 mod 9) / 9);
        _m.vertex([_x - _wx, _y - _wy, -0.05], _n, #46601f, 0);
        _m.vertex([_x + _wx, _y + _wy, -0.05], _n, #46601f, 0);
        _m.vertex([_x + lengthdir_x(_lean, _a), _y + lengthdir_y(_lean, _a), _h], _n, _c, 0.6);
    }
    return _m.finish();
}

/// Sets one of the demo's own shaders with the sun, the fog and the camera of a view
function demo_light(_shader, _view, _time)
{
    static _all = {};
    var _k = string(real(_shader)); // shader_get_name is no good here: HTML5 has the same answer for all of them
    if (!variable_struct_exists(_all, _k))
    {
        var _names = ["u_sun", "u_sun_colour", "u_ambient", "u_eye", "u_fog_colour", "u_fog", "u_time"], _list = [];
        for (var _i = 0; _i < array_length(_names); _i++) array_push(_list, shader_get_uniform(_shader, _names[_i]));
        variable_struct_set(_all, _k, _list);
    }
    var _u = variable_struct_get(_all, _k), _s = _view.sun, _l = sqrt(_s[0] * _s[0] + _s[1] * _s[1] + _s[2] * _s[2]);
    shader_set(_shader);
    shader_set_uniform_f(_u[0], _s[0] / _l, _s[1] / _l, _s[2] / _l);
    shader_set_uniform_f(_u[1], _view.sun_colour[0], _view.sun_colour[1], _view.sun_colour[2]);
    shader_set_uniform_f(_u[2], _view.ambient[0], _view.ambient[1], _view.ambient[2]);
    shader_set_uniform_f(_u[3], _view.camera[0], _view.camera[1], _view.camera[2]);
    shader_set_uniform_f(_u[4], _view.fog_colour[0], _view.fog_colour[1], _view.fog_colour[2]);
    shader_set_uniform_f(_u[5], _view.fog_start, 1 / max(1, _view.fog_end - _view.fog_start));
    shader_set_uniform_f(_u[6], _time);
}

/// Where the camera is and what it sees. Heights go up with z
function DemoCamera() constructor
{
    x = 0; y = 0; z = 0;
    yaw = 0;    // degrees, 0 = along x, 90 = along y
    pitch = 0;  // above 0 = up
    fov = 62;
    near_z = 0.3;
    far_z = 9000;
    view = undefined;
    projection = undefined;
    dir = [1, 0, 0];

    static place = function()
    {
        dir = [dcos(yaw) * dcos(pitch), dsin(yaw) * dcos(pitch), dsin(pitch)];
        view = matrix_build_lookat(x, y, z, x + dir[0], y + dir[1], z + dir[2], 0, 0, 1);
        projection = terrain_projection(fov, DEMO_W / DEMO_H, near_z, far_z);
    };
    /// Direction of the ray through a point of the 1280 x 720 picture
    static ray = function(_mx, _my)
    {
        var _t = dtan(fov / 2), _sx = (_mx / DEMO_W * 2 - 1) * _t * DEMO_W / DEMO_H, _sy = (1 - _my / DEMO_H * 2) * _t;
        var _rx = -dsin(yaw), _ry = dcos(yaw);                                         // to the right: +y when looking along +x
        var _ux = -dcos(yaw) * dsin(pitch), _uy = -dsin(yaw) * dsin(pitch), _uz = dcos(pitch); // up in the picture
        return [dir[0] + _rx * _sx + _ux * _sy, dir[1] + _ry * _sx + _uy * _sy, dir[2] + _uz * _sy];
    };
    static apply = function()
    {
        matrix_set(matrix_view, view);
        matrix_set(matrix_projection, projection);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
    };
}

/// A square and a cube of 2 units, for the sea and the sky
function demo_square()
{
    static _vb = -1;
    if (_vb == -1) _vb = __demo_sides(1);
    return _vb;
}
function demo_cube()
{
    static _vb = -1;
    if (_vb == -1) _vb = __demo_sides(6);
    return _vb;
}
/// Sides of a box, or one flat square. In 12 x 12 parts: the iOS simulator lost very large triangles that go past the camera
function __demo_sides(_count)
{
    var _vb = vertex_create_buffer(), _p = [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]], _n = 12;
    vertex_begin(_vb, demo_format());
    for (var _f = 0; _f < _count; _f++)
        for (var _k = 0; _k < _n * _n; _k++)
            for (var _i = 0; _i < 6; _i++)
            {
                var _v = [(_k mod _n + _p[_i][0]) / _n * 2 - 1, (_k div _n + _p[_i][1]) / _n * 2 - 1, _count == 1 ? 0 : (_f < 3 ? 1 : -1)], _t = _f mod 3;
                if (_count == 1) { _v[0] *= _v[0] * _v[0]; _v[1] *= _v[1] * _v[1]; } // the square: small parts near the camera
                vertex_position_3d(_vb, _v[_t], _v[(_t + 1) mod 3], _v[(_t + 2) mod 3]);
                vertex_normal(_vb, 0, 0, 1);
                vertex_colour(_vb, c_white, 1);
            }
    vertex_end(_vb);
    return _vb;
}

function demo_draw_sky(_view, _time)
{
    gpu_set_zwriteenable(false);
    gpu_set_ztestenable(false);
    demo_light(shd_tr_sky, _view, _time);
    matrix_set(matrix_world, matrix_build(_view.camera[0], _view.camera[1], _view.camera[2], 0, 0, 0, 100, 100, 100));
    vertex_submit(demo_cube(), pr_trianglelist, -1);
    matrix_set(matrix_world, matrix_build_identity());
    shader_reset();
    gpu_set_ztestenable(true);
    gpu_set_zwriteenable(true);
}

function demo_draw_water(_view, _time, _level)
{
    demo_light(shd_tr_water, _view, _time);
    gpu_set_zwriteenable(false);
    matrix_set(matrix_world, matrix_build(_view.camera[0], _view.camera[1], _level, 0, 0, 0, 12000, 12000, 1));
    vertex_submit(demo_square(), pr_trianglelist, -1);
    matrix_set(matrix_world, matrix_build_identity());
    gpu_set_zwriteenable(true);
    shader_reset();
}

/// Trees, rocks or grass with the demo's light. They fade away before their distance ends
function demo_draw_props(_props, _view, _camera, _time)
{
    static _fade = shader_get_uniform(shd_tr_props, "u_fade");
    demo_light(shd_tr_props, _view, _time);
    for (var _i = 0; _i < array_length(_props); _i++)
    {
        shader_set_uniform_f(_fade, _props[_i].distance * 0.75, _props[_i].distance);
        _props[_i].draw(-1, _camera.x, _camera.y, _camera.dir[0], _camera.dir[1]);
    }
    shader_reset();
}

/// Text with a shadow
function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    draw_set_color(c_black);
    draw_set_alpha(0.6);
    draw_text_transformed(_x + 1, _y + 1, _text, _scale, _scale, 0);
    draw_set_alpha(1);
    draw_set_color(_color);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    draw_set_color(c_white);
}

/// true when the button was clicked
function demo_button(_x, _y, _w, _text, _on)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _over = _mx >= _x && _mx < _x + _w && _my >= _y && _my < _y + 26;
    draw_set_alpha(0.85);
    draw_set_color(_on ? #2f6f8f : (_over ? #3b4b5b : #26313d));
    draw_rectangle(_x, _y, _x + _w - 1, _y + 25, false);
    draw_set_alpha(1);
    demo_text(_x + 10, _y + 5, _text);
    return _over && mouse_check_button_pressed(mb_left);
}
