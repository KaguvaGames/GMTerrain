/// The unattended run: what obj_tr_app does when nobody is there
function TrAutotest(_app) constructor
{
    app = _app;
    web = os_browser != browser_not_a_browser;
    frame = 0;
    part = 0;
    wait = 30;     // let the window appear
    clear = false;
    shot = 0;
    // pictures of the island: x, y, height, yaw, pitch, trees, name
    island = [[1500, 1300, 1.8, 40, 2, "walk"], [1500, 1300, 30, 205, -14, "trees"], [2050, 2050, 160, 215, -14, "mountains"], [420, 2000, 12, 10, 0, "coast"], [2048, 300, 900, 90, -38, "all"]];
    sculpt = ["start", "edited", "undone"];

    static picture = function(_name)
    {
        show_debug_message($"TR: shot {_name} ");
        if (!web) screen_save(game_save_id + $"gmterrain_autotest_{_name}.png");
    };

    /// Blocks of a view's textures that are still to be copied
    static waiting = function(_view)
    {
        var _maps = [_view.near_layers, _view.near_normals, _view.far_layers, _view.far_normals], _n = 0;
        for (var _k = 0; _k < 4; _k++) _n += terrain_texture_get_info(_maps[_k].terrain, _maps[_k].number).blocks_waiting;
        return _n;
    };

    /// What the blocks left in a view's surfaces, against the whole texture made anew
    static textures = function(_view, _name)
    {
        var _maps = [_view.near_layers, _view.near_normals, _view.far_layers, _view.far_normals], _names = ["near layers", "near normals", "far layers", "far normals"];
        for (var _k = 0; _k < 4; _k++)
        {
            var _m = _maps[_k], _bytes = _m.width * _m.height * 4, _is = __terrain_buffer(_bytes), _should = __terrain_buffer(_bytes);
            buffer_get_surface(_is, _m.surface, 0);
            terrain_texture_take_all(_m.terrain, _m.number, _should);
            var _wrong = 0, _all = 0, _where = "";
            for (var _o = 0; _o < _bytes; _o += 52 * 4)
            {
                _all++;
                if (buffer_peek(_is, _o, buffer_u32) != buffer_peek(_should, _o, buffer_u32))
                {
                    if (_wrong++ == 0) _where = $", first at {(_o div 4) mod _m.width}, {(_o div 4) div _m.width}: {ptr(buffer_peek(_is, _o, buffer_u32))} instead of {ptr(buffer_peek(_should, _o, buffer_u32))}";
                }
            }
            app.tests.ok($"texture of {_names[_k]}: {_name}", _wrong == 0, $"{_wrong} of {_all} wrong{_where}");
            buffer_delete(_is);
            buffer_delete(_should);
        }
        app.tests.ok($"the near textures are used: {_name}", min(_maps[0].radius, _maps[1].radius) > 800, $"{_maps[0].radius} {_maps[1].radius}");
    };

    static step = function()
    {
        if (wait > 0) { wait--; return; }
        frame++;
        switch (part)
        {
            case 0:
                app.open_page(7);
                part++;
                break;
            case 1:
                if (!app.tests.done) break;
                frame = 0;
                part++;
                break;
            case 2:
                if (frame == 20) picture("0_tests");
                if (frame < 60) break;
                app.open_page(5);
                frame = 0;
                part++;
                break;
            case 3: // the island
                var _s = island[shot];
                if (app.scene.view.info == undefined) { if (frame > 3600) { app.tests.ok("the island opens", false); part = 6; } break; }
                if (app.scene.shot == undefined || frame == 0) { app.scene.shot = _s; frame = 1; }
                if (frame < 150 || ((app.scene.view.missing > 0 || waiting(app.scene.view) > 0) && frame < 1500)) break;
                if (frame mod 4 != 0) break;
                app.tests.note($"island {_s[5]}: {app.scene.view.draws} draws, {app.scene.view.triangles} triangles, {app.scene.view.missing} missing, {app.scene.trees.count} trees, {app.scene.rocks.count} rocks, {app.scene.tufts.count} tufts");
                app.tests.ok($"nothing is missing: {_s[5]}", app.scene.view.missing == 0 && app.scene.view.draws > 10);
                app.tests.ok($"no texture is behind: {_s[5]}", waiting(app.scene.view) == 0, $"{waiting(app.scene.view)} blocks");
                picture($"1_{_s[5]}");
                textures(app.scene.view, _s[5]);
                shot++;
                frame = -40;
                app.scene.shot = _s;
                if (shot >= array_length(island)) { shot = 0; frame = -60; part++; }
                else part = 31;
                break;
            case 31: // leaves time for a browser's picture
                if (frame < 0) break;
                frame = 0;
                app.scene.shot = undefined;
                part = 3;
                break;
            case 4:
                if (frame < 0) break;
                app.open_page(6);
                app.scene.pitch = -28;
                frame = 0;
                part++;
                break;
            case 5: // sculpting
                var _p = app.scene;
                if (frame == 60) picture("2_start");
                if (frame == 120) { _p.radius = 30; _p.tool = 0; terrain_undo_begin(_p.terrain); }
                if (frame > 120 && frame <= 170) _p.use(220, 250, 1 / 60);
                if (frame == 171) { _p.tool = 8; _p.radius = 34; _p.use(285, 300, 0); }
                if (frame == 172) { _p.tool = 6; _p.use(240, 190, 0); }
                if (frame > 172 && frame < 200) { _p.tool = 5; _p.layer = 2; _p.radius = 16; _p.use(170 + (frame - 172) * 4, 230 - (frame - 172) * 2, 1 / 10); }
                if (frame == 200) { terrain_undo_end(_p.terrain); _p.tool = 0; _p.view.brush = [0, 0, 0, 0]; app.tests.ok("one step for all of it", terrain_get_info(_p.terrain).undo_steps == 1); }
                if (frame == 300) picture("2_edited");
                if (frame == 360) terrain_undo(_p.terrain);
                if (frame == 440) picture("2_undone");
                if (frame < 500) break;
                part++;
                frame = 0;
                app.open_page(8);
                break;
            case 6:
                if (app.page == 8 && !app.scene.done) break;
                if (app.page == 8) app.bench_lines = app.scene.lines;
                part++;
                frame = 0;
                break;
            case 7:
                if (frame == 20) picture("3_benchmark");
                if (frame < 60) break;
                app.open_page(4);
                part++;
                frame = 0;
                break;
            case 8: // the flight: starts when the whole map is here
                if (app.scene.time < 3 && frame < 3600) break;
                if (shot == 0) { picture("4_flight"); shot = 1; }
                if (app.scene.time < 4 && frame < 3700) break;
                part = 9;
                shot = 0;
                app.tests.ok("the flight draws the land and its trees", app.scene.view.draws > 5 && app.scene.trees.count > 0, $"{app.scene.view.draws} draws, {app.scene.trees.count} trees, {fps} fps");
                app.open_page(0);
                frame = 0;
                break;
            case 9: // the rich pages: each draws for a while, and a tool or a meteor changes the land
                var _names = ["canyon", "meteors", "valley", "levels"], _q = app.scene;
                if (_q.stage.view.info == undefined || _q.stage.time < 1) { if (frame < 3600) break; }
                if (shot == 1 && frame < 100000) { _q.fall(520, 520, 1, _q.stage.time + 0.5); frame = 100000; break; }
                if (shot == 1 && frame < 100240) break;
                if (shot == 1) app.tests.ok("a meteor digs a crater", terrain_get_height(_q.terrain, 520, 520) < _q.falls[0].z - 8, $"{terrain_get_height(_q.terrain, 520, 520)} from {_q.falls[0].z}");
                if (shot == 2)
                {
                    var _was = terrain_get_height(_q.terrain, 560, 470);
                    for (var _k = 0; _k < 30; _k++) _q.use(560, 470, 60, 1 / 60);
                    app.tests.ok("the valley's tool raises the land", terrain_get_height(_q.terrain, 560, 470) > _was + 10);
                    _q.snow_at(-30);
                    app.tests.ok("the rule brings snow to the lake", terrain_get_weight(_q.terrain, 560, 560, 3) > 0.5 || terrain_get_slope(_q.terrain, 560, 560) > 40);
                }
                picture($"5_{_names[shot]}");
                app.tests.ok($"the page {_names[shot]} draws its land", _q.stage.view.draws > 0 && _q.stage.view.triangles > 1000, $"{_q.stage.view.draws} draws, {_q.stage.view.triangles} triangles, {fps} fps");
                shot++;
                frame = 0;
                if (shot < 4) app.open_page(shot);
                else finish();
                break;
        }
    };

    static finish = function()
    {
        var _t = app.tests, _text = $"{terrain_get_version()} on os {os_type}, browser {os_browser}, threads {terrain_get_threads()}\n";
        for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
        _text += "SUMS\n" + _t.sums;
        for (var _i = 0; _i < array_length(app.bench_lines); _i++) _text += "BENCH " + app.bench_lines[_i] + "\n";
        var _result = $"{_t.passed} passed, {_t.failed} failed\nRESULT={_t.failed == 0 ? "PASS" : "FAIL"}\n";
        show_debug_message("TR: " + _text);
        show_debug_message("TR: " + string_replace(_result, "\n", " "));
        if (!web)
        {
            var _f = file_text_open_write("gmterrain_autotest_log.txt");
            file_text_write_string(_f, _text + _result);
            file_text_close(_f);
        }
        app.autotest = false;
        if (!web) game_end();
    };
}
