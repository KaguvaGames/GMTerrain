/// The demo's controller: one page at a time, and the autotest
pages = [PageCanyon, PageMeteor, PageValley, PageLevels, PageShow, PageIsland, PageSculpt, undefined, PageBench];
page_names = ["1  Canyon", "2  Meteors", "3  Valley", "4  Levels", "5  Evening", "6  Island", "7  Sculpt", "8  Tests", "9  Speed"];
page = -1;
// A film: GMTERRAIN_SHOW=canyon, meteor, sculpt, rain, seasons, lines, dive or evening. 60 pictures for each second in the folder
// gmterrain_show, drawn twice as large and made smaller. GMTERRAIN_QUICK=1: only twelve pictures, to look at
show = os_browser == browser_not_a_browser ? environment_get_variable("GMTERRAIN_SHOW") : "";
quick = show != "" && environment_get_variable("GMTERRAIN_QUICK") != "";
film_frames = 0;
film_small = -1;
film_bytes = -1;
film_number = 0;
scene = undefined;
tests = undefined;
bench_lines = [];
draw_set_font(-1);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 7) { if (tests == undefined) tests = new TrTests(); }
    else { var _make = pages[_page]; scene = new _make(); }
};

// Unattended run: GMTERRAIN_AUTOTEST=1, the argument -autotest, ?autotest=1 in a browser, or DEMO_AUTOTEST true (phones:
// tools/windows/tr_apk.ps1 -Autotest sets it). Tests, pictures of every page, the benchmark, the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMTERRAIN_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
auto = undefined;
if (show != "")
{
    random_set_seed(7);
    var _names = ["canyon", "meteor", "sculpt", "rain", "seasons", "lines", "dive", "evening"], _which = [0, 1, 2, 2, 2, 3, 3, 4], _n = max(0, array_get_index(_names, show));
    page = _which[_n];
    var _make = pages[page];
    scene = new _make(show);
    if (variable_struct_exists(scene, "stage")) { scene.stage.view.work_ms = 1000; scene.stage.view.blocks_per_frame = 1024; } // a picture may take its time: everything is ready in each
    if (quick) surface_resize(application_surface, 1280, 720);
    else surface_resize(application_surface, 3840, 2160);
    film_frames = -4; // the first ones load what they need
    window_set_position(-3000, 100); // out of the way
}
else if (autotest) auto = new TrAutotest(id);
else open_page(0);
