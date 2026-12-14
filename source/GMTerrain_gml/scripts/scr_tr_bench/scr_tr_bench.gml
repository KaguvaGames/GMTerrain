// Page 4: how long things take on this machine.

function PageBench() constructor
{
    title = "Benchmark";
    help = "A flight over the island in different ways, without waiting for the screen, then edits and questions";
    lines = [];
    done = false;
    mode = -1;
    frame = 0;
    last = 0;
    began = 0;
    total = 0; slowest = 0; update_total = 0; count = 0;
    island = new PageIsland();
    plain = -1;
    plain_vertices = 0;
    modes = ["the land, trees and grass", "only the land", "only the land, simple shader", "512 x 512 cells without levels of detail"];
    web = os_browser != browser_not_a_browser;
    old_speed = game_get_speed(gamespeed_fps);
    static FRAMES = 300;

    static say = function(_text) { array_push(lines, _text); show_debug_message("TR: " + _text); };

    static step = function()
    {
        if (done) return;
        if (mode < 0) // load first
        {
            island.shot = [1100, 1300, 120, 30, -12];
            island.step();
            if (++frame < 90 || island.view.info == undefined) return;
            if (!web) display_reset(0, false);
            game_set_speed(9999, gamespeed_fps);
            next();
            return;
        }
        var _now = get_timer(), _ms = (_now - last) / 1000;
        last = _now;
        if (frame > 60 || frame > 4 && began + 4000000 < _now) { total += _ms; slowest = max(slowest, _ms); count++; }
        if (frame >= FRAMES || count > 4 && began + 12000000 < _now) // a slow machine: fewer frames
        {
            say($"{modes[mode]}: {string_format(total / count, 1, 2)} ms a frame ({round(1000 * count / total)} fps), slowest {string_format(slowest, 1, 1)} ms; {string_format(update_total / count, 1, 2)} ms of it for the land's update; {mode < 3 ? island.view.draws : 1} draws, {mode < 3 ? island.view.triangles : plain_vertices div 3} triangles");
            next();
            if (done) return;
        }
        frame++;
        var _f = frame / FRAMES;
        island.shot = [1100 + 1500 * _f, 1300 + 700 * _f, 60 + 60 * _f, 25 + 70 * _f, -12];
        island.props_on = mode == 0;
        island.lite = mode == 2;
        var _t = get_timer();
        if (mode < 3) island.step();
        if (count > 0) update_total += (get_timer() - _t) / 1000;
    };

    static next = function()
    {
        mode++;
        frame = 0; total = 0; slowest = 0; update_total = 0; count = 0;
        last = get_timer();
        began = last;
        if (mode == 3)
        {
            if (terrain_keep(island.terrain, 1700, 1500, 700) >= 0) terrain_load_all(island.terrain);
            if (terrain_is_loaded(island.terrain, 1200, 1000, 2224, 2024))
            {
                var _n = terrain_mesh_build(island.terrain, 1200, 1000, 2224, 2024, 1, TerrainVertex.Normal + TerrainVertex.Colour), _b = terrain_result_buffer();
                plain_vertices = _n;
                plain = vertex_create_buffer_from_buffer_ext(_b, demo_format(), 0, _n);
                vertex_freeze(plain);
                buffer_delete(_b);
                terrain_result_clear();
            }
            else mode++;
        }
        if (mode >= 4) finish();
    };

    static draw = function()
    {
        if (mode < 3) { island.draw(); return; }
        if (plain == -1 || island.camera.view == undefined) return;
        island.camera.apply();
        gpu_set_cullmode(cull_counterclockwise);
        demo_light(shd_tr_props, island.view, 0);
        shader_set_uniform_f(shader_get_uniform(shd_tr_props, "u_fade"), 10000, 20000);
        vertex_submit(plain, pr_trianglelist, -1);
        shader_reset();
        gpu_set_cullmode(cull_noculling);
    };

    /// The functions themselves
    static finish = function()
    {
        game_set_speed(old_speed, gamespeed_fps);
        if (!web) display_reset(0, true);
        if (terrain_is_loaded(island.terrain, 1400, 1280, 1700, 1450))
        {
            var _t1 = get_timer();
            repeat (10) island.trees.__make(12, 10);
            say($"a piece of forest, 128 x 128 units, {variable_struct_get(island.trees.pieces, "12,10").count} trees: {(get_timer() - _t1) / 10000} ms");
            _t1 = get_timer();
            repeat (10) island.tufts.__make(136, 118);
            say($"a piece of meadow, 11 x 11 units, {variable_struct_get(island.tufts.pieces, "136,118").count} tufts: {(get_timer() - _t1) / 10000} ms");
            // and its parts
            var _p = island.tufts, _ms = [0, 0, 0, 0], _size = 0;
            repeat (10)
            {
                _t1 = get_timer();
                var _m = terrain_scatter(island.terrain, 1496, 1298, 1507, 1309, _p.options), _places = terrain_scratch(terrain_result_size());
                terrain_result_read(_places, 0);
                _ms[0] += get_timer() - _t1; _t1 = get_timer();
                var _v = terrain_bake(_p.model, 0, _p.vertices, _p.stride, true, _places, 0, _m, _p.lean);
                _ms[1] += get_timer() - _t1; _t1 = get_timer();
                _size = terrain_result_size();
                var _made = terrain_scratch(_size);
                terrain_result_read(_made, 0);
                _ms[2] += get_timer() - _t1; _t1 = get_timer();
                var _vb = vertex_create_buffer_from_buffer_ext(_made, _p.format, 0, _v);
                vertex_freeze(_vb);
                _ms[3] += get_timer() - _t1;
                vertex_delete_buffer(_vb);
            }
            say($"    of it: places {_ms[0] / 10000} ms, vertices {_ms[1] / 10000} ms, copying {_size} bytes {_ms[2] / 10000} ms, vertex buffer {_ms[3] / 10000} ms");
        }
        if (plain != -1) { vertex_delete_buffer(plain); plain = -1; }
        var _t0 = get_timer(), _t = terrain_create(1024, 1024, 1, 4, 64);
        say($"terrain_create 1024 x 1024: {(get_timer() - _t0) / 1000} ms");
        terrain_undo_limit(_t, 0);
        _t0 = get_timer(); terrain_roughen(_t, 512, 512, 900, 1, 60, 200, 1); say($"terrain_roughen on all of it: {(get_timer() - _t0) / 1000} ms");
        var _e = new TerrainErosion();
        _e.drops = 50000;
        _t0 = get_timer(); terrain_erode(_t, 0, 0, 512, 512, _e); say($"terrain_erode, 50000 drops on 512 x 512: {(get_timer() - _t0) / 1000} ms");
        var _r = new TerrainRule(); _r.slope_low = 30; _r.slope_fade = 5; terrain_rule_add(_t, 1, _r);
        _t0 = get_timer(); terrain_rules_apply(_t, 0, 0, 1024, 1024); say($"terrain_rules_apply on all of it: {(get_timer() - _t0) / 1000} ms");
        terrain_undo_limit(_t, 64);
        _t0 = get_timer(); repeat (200) terrain_raise(_t, random(1024), random(1024), 20, 0, 1); say($"terrain_raise, radius 20: {(get_timer() - _t0) / 200000} ms each");
        _t0 = get_timer(); repeat (20) terrain_raise(_t, 512, 512, 100, 0, 1); say($"terrain_raise, radius 100: {(get_timer() - _t0) / 20000} ms each");
        _t0 = get_timer(); repeat (20000) terrain_get_height(_t, 500, 300.5); say($"terrain_get_height: {(get_timer() - _t0) / 20000} us each");
        _t0 = get_timer(); repeat (10000) terrain_raycast_distance(_t, 100, 100, 150, 1, 0.8, -0.3, 2000); say($"terrain_raycast_distance: {(get_timer() - _t0) / 10000} us each");
        _t0 = get_timer(); repeat (3000) terrain_raycast(_t, 100, 100, 150, 1, 0.8, -0.3, 2000); say($"terrain_raycast with the whole answer: {(get_timer() - _t0) / 3000} us each");
        var _b = buffer_create(120000, buffer_fixed, 4);
        buffer_fill(_b, 0, buffer_f32, 333, 120000);
        _t0 = get_timer(); terrain_get_heights(_t, _b, 0, 10000, 12); say($"terrain_get_heights, 10000 at once: {(get_timer() - _t0) / 1000} ms");
        buffer_delete(_b);
        var _o = new TerrainScatter(); _o.spacing = 2;
        _t0 = get_timer(); var _n = terrain_scatter(_t, 0, 0, 512, 512, _o); say($"terrain_scatter, {_n} things: {(get_timer() - _t0) / 1000} ms");
        _t0 = get_timer(); _n = terrain_save_result(_t, TerrainPrecision.Small); say($"terrain_save_result, {floor(_n / 1024)} KB: {(get_timer() - _t0) / 1000} ms");
        _b = terrain_result_buffer();
        terrain_result_clear();
        _t0 = get_timer(); var _u = terrain_open_buffer(_b, 0, _n, false); say($"terrain_open_buffer, all of it: {(get_timer() - _t0) / 1000} ms");
        buffer_delete(_b);
        terrain_destroy(_u);
        terrain_destroy(_t);
        done = true;
    };

    static gui = function() { for (var _i = 0; _i < array_length(lines); _i++) demo_text(24, 110 + _i * 22, lines[_i], #e2ecf5); };
    static clean = function()
    {
        if (!done) { game_set_speed(old_speed, gamespeed_fps); if (!web) display_reset(0, true); }
        if (plain != -1) vertex_delete_buffer(plain);
        island.clean();
    };
}
