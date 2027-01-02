// Models of the rich pages, built from triangles in code: trees, bushes, rocks, a biplane, a balloon. Position, normal, colour; 1.0 = a metre

/// DemoModel with round shapes: smooth light
function RichModel() : DemoModel() constructor
{
    /// Turned around the z axis: a list of [z, radius]. _squeeze: y against x
    static lathe = function(_x, _y, _rings, _sides, _colour, _sway = 0, _rough = 0, _seed = 0)
    {
        var _n = array_length(_rings);
        for (var _r = 0; _r < _n - 1; _r++)
        {
            var _z0 = _rings[_r][0], _r0 = _rings[_r][1], _z1 = _rings[_r + 1][0], _r1 = _rings[_r + 1][1];
            var _up = (_r0 - _r1) / max(0.0001, point_distance(_z0, _r0, _z1, _r1)), _out = (_z1 - _z0) / max(0.0001, point_distance(_z0, _r0, _z1, _r1));
            for (var _i = 0; _i < _sides; _i++)
            {
                var _a = 360 * _i / _sides, _b = 360 * (_i + 1) / _sides;
                var _ka = 1 + _rough * (stage_dice(_i * 7 + _seed) - 0.5), _kb = 1 + _rough * (stage_dice(((_i + 1) mod _sides) * 7 + _seed) - 0.5);
                var _p = [_x + dcos(_a) * _r0 * _ka, _y + dsin(_a) * _r0 * _ka, _z0], _q = [_x + dcos(_b) * _r0 * _kb, _y + dsin(_b) * _r0 * _kb, _z0];
                var _s = [_x + dcos(_a) * _r1 * _ka, _y + dsin(_a) * _r1 * _ka, _z1], _t = [_x + dcos(_b) * _r1 * _kb, _y + dsin(_b) * _r1 * _kb, _z1];
                var _na = [dcos(_a) * _out, dsin(_a) * _out, _up], _nb = [dcos(_b) * _out, dsin(_b) * _out, _up];
                var _c = is_array(_colour) ? _colour[(_r + _i) mod array_length(_colour)] : _colour;
                if (_r0 > 0) { vertex(_p, _na, _c, _sway); vertex(_q, _nb, _c, _sway); vertex(_s, _na, _c, _sway); }
                if (_r1 > 0) { vertex(_q, _nb, _c, _sway); vertex(_t, _nb, _c, _sway); vertex(_s, _na, _c, _sway); }
            }
        }
    };
    /// A ball with bumps
    static ball = function(_x, _y, _z, _rx, _ry, _rz, _across, _down, _colour, _rough = 0, _seed = 0, _sway = 0, _dark = 0)
    {
        for (var _j = 0; _j < _down; _j++)
            for (var _i = 0; _i < _across; _i++)
            {
                var _v = [];
                for (var _k = 0; _k < 4; _k++)
                {
                    var _ii = (_i + (_k == 1 || _k == 2)) mod _across, _jj = _j + (_k >= 2);
                    var _a = 360 * _ii / _across, _e = -90 + 180 * _jj / _down, _l = 1 + _rough * (stage_dice((_jj == 0 || _jj == _down ? 0 : _ii) * 13 + _jj * 57 + _seed) - 0.5) * 2;
                    var _d = [dcos(_a) * dcos(_e), dsin(_a) * dcos(_e), dsin(_e)];
                    _v[_k] = [[_x + _d[0] * _rx * _l, _y + _d[1] * _ry * _l, _z + _d[2] * _rz * _l], _d, merge_colour(_colour, c_black, _dark * (0.5 - 0.5 * _d[2]))];
                }
                static _order = [0, 1, 2, 0, 2, 3];
                for (var _k = 0; _k < 6; _k++) { var _w = _v[_order[_k]]; vertex(_w[0], _w[1], _w[2], _sway); }
            }
    };
    /// A box between two corners
    static box = function(_x0, _y0, _z0, _x1, _y1, _z1, _colour)
    {
        var _m = [(_x0 + _x1) / 2, (_y0 + _y1) / 2, (_z0 + _z1) / 2], _p = [];
        for (var _i = 0; _i < 8; _i++) _p[_i] = [(_i & 1) ? _x1 : _x0, (_i & 2) ? _y1 : _y0, (_i & 4) ? _z1 : _z0];
        static _f = [0, 1, 3, 2, 4, 5, 7, 6, 0, 1, 5, 4, 2, 3, 7, 6, 0, 2, 6, 4, 1, 3, 7, 5];
        for (var _i = 0; _i < 6; _i++)
        {
            triangle(_p[_f[_i * 4]], _p[_f[_i * 4 + 1]], _p[_f[_i * 4 + 2]], _m, _colour);
            triangle(_p[_f[_i * 4]], _p[_f[_i * 4 + 2]], _p[_f[_i * 4 + 3]], _m, _colour);
        }
    };
    /// A thin rod between two points
    static rod = function(_a, _b, _r, _colour)
    {
        var _d = [_b[0] - _a[0], _b[1] - _a[1], _b[2] - _a[2]], _flat = abs(_d[2]) < 0.7 * sqrt(_d[0] * _d[0] + _d[1] * _d[1] + _d[2] * _d[2]);
        var _u = _flat ? [-_d[1], _d[0], 0] : [1, 0, 0], _l = max(0.0001, sqrt(_u[0] * _u[0] + _u[1] * _u[1])), _p = [], _m = [(_a[0] + _b[0]) / 2, (_a[1] + _b[1]) / 2, (_a[2] + _b[2]) / 2];
        _u = [_u[0] / _l * _r, _u[1] / _l * _r, 0];
        var _v = _flat ? [0, 0, _r] : [0, _r, 0];
        for (var _i = 0; _i < 8; _i++)
        {
            var _e = _i < 4 ? _a : _b, _s = (_i & 1) ? 1 : -1, _t = (_i & 2) ? 1 : -1;
            _p[_i] = [_e[0] + _u[0] * _s + _v[0] * _t, _e[1] + _u[1] * _s + _v[1] * _t, _e[2] + _v[2] * _t];
        }
        static _g = [0, 1, 5, 4, 2, 3, 7, 6, 0, 2, 6, 4, 1, 3, 7, 5];
        for (var _i = 0; _i < 4; _i++)
        {
            triangle(_p[_g[_i * 4]], _p[_g[_i * 4 + 1]], _p[_g[_i * 4 + 2]], _m, _colour);
            triangle(_p[_g[_i * 4]], _p[_g[_i * 4 + 2]], _p[_g[_i * 4 + 3]], _m, _colour);
        }
    };
    /// A wing: [x, y, z, half the depth, half the thickness] from one end to the other
    static wing = function(_ends, _colour, _tip)
    {
        for (var _e = 0; _e < array_length(_ends) - 1; _e++)
        {
            var _a = _ends[_e], _b = _ends[_e + 1], _c = _e == 0 || _e == array_length(_ends) - 2 ? _tip : _colour, _n = 10;
            for (var _i = 0; _i < _n; _i++)
            {
                var _v = [];
                for (var _k = 0; _k < 4; _k++)
                {
                    var _w = (_k == 1 || _k == 2) ? _b : _a, _t = 360 * (_i + (_k >= 2)) / _n;
                    _v[_k] = [[_w[0] + dcos(_t) * _w[3], _w[1], _w[2] + dsin(_t) * _w[4]], [dcos(_t) * 0.25, 0, dsin(_t)]];
                }
                static _order2 = [0, 1, 2, 0, 2, 3];
                for (var _k = 0; _k < 6; _k++) { var _q = _v[_order2[_k]]; vertex(_q[0], _q[1], _c, 0); }
            }
        }
    };
    /// The finished model as a vertex buffer
    static done = function()
    {
        var _b = finish(), _vb = vertex_create_buffer_from_buffer(_b, demo_format());
        vertex_freeze(_vb);
        buffer_delete(_b);
        return _vb;
    };
}

/// A fir with branches in rings
function rich_fir_model(_sides = 9)
{
    var _m = new RichModel(), _tiers = 6;
    _m.lathe(0, 0, [[-0.8, 0.30], [2.2, 0.20]], 5, #4a382a);
    for (var _t = 0; _t < _tiers; _t++)
    {
        var _k = _t / (_tiers - 1), _z = 1.0 + 6.6 * power(_k, 0.9), _r = lerp(2.05, 0.55, _k), _h = lerp(2.5, 1.9, _k), _c = merge_colour(#264a26, #446c36, _k);
        _m.lathe(0, 0, [[_z, _r], [_z + _h * 0.35, _r * 0.55], [_z + _h, 0]], _sides, _c, 0.05 + 0.3 * _k, 0.5, _t * 31);
        _m.lathe(0, 0, [[_z + 0.35, 0.1], [_z, _r]], _sides, merge_colour(_c, c_black, 0.55), 0.05 + 0.3 * _k, 0.5, _t * 31);
    }
    return _m.finish();
}
/// A tree with a round crown
function rich_oak_model()
{
    var _m = new RichModel(), _b = [[0, 0, 4.6, 2.0], [1.3, 0.3, 3.9, 1.45], [-1.1, 0.9, 4.0, 1.5], [-0.3, -1.3, 3.8, 1.45], [0.4, 0.5, 5.9, 1.35]];
    _m.lathe(0, 0, [[-0.8, 0.36], [1.4, 0.24], [3.6, 0.16]], 6, #4f3c2c);
    for (var _i = 0; _i < 5; _i++) _m.ball(_b[_i][0], _b[_i][1], _b[_i][2], _b[_i][3], _b[_i][3], _b[_i][3] * 0.82, 8, 5, merge_colour(#4f7c2e, #80a040, _i / 5), 0.16, _i * 91, 0.12, 0.35);
    return _m.finish();
}
function rich_bush_model(_colour)
{
    var _m = new RichModel();
    _m.ball(0, 0, 0.35, 0.8, 0.7, 0.55, 7, 4, _colour, 0.22, 3, 0.05, 0.5);
    _m.ball(0.6, 0.3, 0.25, 0.5, 0.55, 0.42, 6, 4, merge_colour(_colour, c_white, 0.08), 0.22, 77, 0.05, 0.5);
    return _m.finish();
}
function rich_boulder_model(_colour)
{
    var _m = new RichModel();
    _m.ball(0, 0, 0.25, 1, 0.8, 0.75, 9, 6, _colour, 0.17, 11, 0, 0.35);
    return _m.finish();
}

/// A red biplane, nose along +x. Span 8.4
function rich_plane_model()
{
    var _m = new RichModel(), _red = #c8201a, _cream = #f1e2bd, _dark = #2a2326, _n = 12;
    // the body: rings along x
    var _ring = [[2.5, 0.42, 0.0], [2.3, 0.56, 0.0], [1.5, 0.60, 0.0], [0.5, 0.58, 0.02], [-0.8, 0.48, 0.05], [-2.4, 0.28, 0.12], [-3.6, 0.10, 0.20]];
    for (var _r = 0; _r < array_length(_ring) - 1; _r++)
        for (var _i = 0; _i < _n; _i++)
        {
            var _v = [];
            for (var _k = 0; _k < 4; _k++)
            {
                var _w = _ring[_r + (_k >= 2)], _a = 360 * (_i + (_k == 1 || _k == 2)) / _n;
                _v[_k] = [[_w[0], dcos(_a) * _w[1], dsin(_a) * _w[1] * 1.12 + _w[2]], [0.08, dcos(_a), dsin(_a)]];
            }
            static _order = [0, 1, 2, 0, 2, 3];
            for (var _k = 0; _k < 6; _k++) { var _q = _v[_order[_k]]; _m.vertex(_q[0], _q[1], _r < 1 ? _dark : (_r == 3 ? _cream : _red), 0); }
        }
    _m.ball(2.55, 0, 0, 0.35, 0.30, 0.30, 8, 6, _cream);
    _m.ball(-0.35, 0, 0.72, 0.26, 0.24, 0.28, 8, 6, #6b4226);                                  // the pilot
    _m.ball(-0.35, 0, 0.80, 0.24, 0.23, 0.24, 8, 6, #3b2618);
    _m.wing([[1.15, -4.2, 1.34, 0.42, 0.05], [1.2, -3.5, 1.30, 0.66, 0.09], [1.2, 0, 1.24, 0.70, 0.10], [1.2, 3.5, 1.30, 0.66, 0.09], [1.15, 4.2, 1.34, 0.42, 0.05]], _red, _cream);
    _m.wing([[0.75, -3.9, -0.12, 0.40, 0.05], [0.8, -3.2, -0.18, 0.60, 0.08], [0.8, 0, -0.34, 0.64, 0.10], [0.8, 3.2, -0.18, 0.60, 0.08], [0.75, 3.9, -0.12, 0.40, 0.05]], _red, _cream);
    _m.wing([[-3.3, -1.5, 0.30, 0.28, 0.03], [-3.2, -1.0, 0.30, 0.42, 0.05], [-3.2, 1.0, 0.30, 0.42, 0.05], [-3.3, 1.5, 0.30, 0.28, 0.03]], _red, _cream);
    _m.box(-3.72, -0.04, 0.2, -3.0, 0.04, 1.30, _red);
    _m.box(-3.95, -0.03, 0.2, -3.70, 0.03, 1.20, _cream);
    for (var _s = -1; _s <= 1; _s += 2)
    {
        _m.rod([1.45, 2.8 * _s, -0.15], [1.65, 2.9 * _s, 1.28], 0.045, _cream);
        _m.rod([0.45, 2.8 * _s, -0.15], [0.75, 2.9 * _s, 1.28], 0.045, _cream);
        _m.rod([1.3, 0.35 * _s, 0.55], [1.3, 0.6 * _s, 1.24], 0.04, _dark);
        _m.rod([1.1, 0.25 * _s, -0.5], [1.2, 0.85 * _s, -1.15], 0.06, _dark);
        _m.ball(1.2, 0.95 * _s, -1.2, 0.34, 0.09, 0.34, 10, 6, _dark);
    }
    return _m.done();
}
/// Its propeller: two blades and the disc that the eye sees
function rich_propeller_model()
{
    var _m = new RichModel();
    _m.box(-0.03, -1.15, -0.09, 0.03, 1.15, 0.09, #3a2a1c);
    return _m.done();
}
/// A balloon with stripes, 9 wide
function rich_balloon_model(_a, _b)
{
    var _m = new RichModel(), _rings = [];
    for (var _i = 0; _i <= 12; _i++) { var _t = _i / 12; array_push(_rings, [lerp(3.2, 14.2, _t), 4.9 * power(sin(pi * clamp(0.06 + 0.94 * power(_t, 0.78), 0, 1)), 0.75)]); }
    _rings[12][1] = 0;
    _rings[0][1] = 0.9;
    for (var _r = 0; _r < 12; _r++)
        for (var _i = 0; _i < 24; _i++)
        {
            var _v = [];
            for (var _k = 0; _k < 4; _k++)
            {
                var _w = _rings[_r + (_k >= 2)], _q = 360 * (_i + (_k == 1 || _k == 2)) / 24, _bulge = 1 + 0.03 * abs(dsin(_q * 6)), _e = -62 + 152 * (_r + (_k >= 2)) / 12;
                _v[_k] = [[dcos(_q) * _w[1] * _bulge, dsin(_q) * _w[1] * _bulge, _w[0]], [dcos(_q) * dcos(_e), dsin(_q) * dcos(_e), dsin(_e)]];
            }
            static _order = [0, 1, 2, 0, 2, 3];
            for (var _k = 0; _k < 6; _k++) { var _p = _v[_order[_k]]; _m.vertex(_p[0], _p[1], (_i div 2) mod 2 == 0 ? _a : _b, 0); }
        }
    _m.box(-0.75, -0.75, 0, 0.75, 0.75, 1.05, #6e4a26);
    _m.box(-0.85, -0.85, 1.0, 0.85, 0.85, 1.18, #3d2714);
    for (var _s = 0; _s < 4; _s++) _m.rod([(_s & 1) ? 0.7 : -0.7, (_s & 2) ? 0.7 : -0.7, 1.1], [(_s & 1) ? 0.6 : -0.6, (_s & 2) ? 0.6 : -0.6, 3.3], 0.04, #2c2018);
    return _m.done();
}
function rich_meteor_model()
{
    var _m = new RichModel();
    _m.ball(0, 0, 0, 1, 0.9, 0.95, 12, 8, #2a2020, 0.2, 5);
    return _m.done();
}
