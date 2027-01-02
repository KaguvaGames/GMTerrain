/// @desc Buttons and numbers
if (show != "") exit;
display_set_gui_size(DEMO_W, DEMO_H);
if (autotest && auto.clear) exit; // a picture without anything on it
for (var _i = 0; _i < 9; _i++)
{
    var _w = DEMO_W / 9;
    draw_set_color(_i == page ? #2f6f8f : #26313d);
    draw_rectangle(_i * _w + 2, 3, _i * _w + _w - 2, 32, false);
    demo_text(_i * _w + 12, 10, page_names[_i]);
}
if (scene != undefined)
{
    demo_text(24, 42, scene.title, c_white, 1.2);
    demo_text(24, scene.title == "" ? 46 : 64, scene.help, #d5e2ee);
    scene.gui();
}
if (page == 7)
{
    demo_text(24, 60, $"{tests.passed} passed, {tests.failed} failed" + (tests.done ? "" : "..."), tests.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = 0; _i < min(26, array_length(tests.lines)); _i++) demo_text(24, 100 + _i * 22, tests.lines[_i], #c9d6e2);
}
