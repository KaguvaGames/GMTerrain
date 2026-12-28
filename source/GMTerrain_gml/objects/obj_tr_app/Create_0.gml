/// The demo's controller: one page at a time, and the autotest
pages = [PageIsland, PageSculpt, undefined, PageBench, PageShow];
page_names = ["1  Island", "2  Sculpt", "3  Tests", "4  Benchmark", "5  Flight"];
page = -1;
show = os_browser == browser_not_a_browser ? environment_get_variable("GMTERRAIN_SHOW") : ""; // the film of page 5: pictures in the folder show
film_frames = 0;
scene = undefined;
tests = undefined;
bench_lines = [];
draw_set_font(-1);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 2) { if (tests == undefined) tests = new TrTests(); }
    else { var _make = pages[_page]; scene = new _make(); }
};

// Unattended run: GMTERRAIN_AUTOTEST=1, the argument -autotest, ?autotest=1 in a browser, or DEMO_AUTOTEST true (phones:
// tools/windows/tr_apk.ps1 -Autotest sets it). Tests, pictures of every page, the benchmark, the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMTERRAIN_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
auto = undefined;
if (autotest) auto = new TrAutotest(id); else open_page(4);
if (show != "") surface_resize(application_surface, 1920, 1080);
