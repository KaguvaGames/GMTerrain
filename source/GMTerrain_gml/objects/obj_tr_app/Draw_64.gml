/// @desc Buttons and numbers
if (show != "") exit;
display_set_gui_size(DEMO_W, DEMO_H);
if (autotest && auto.clear) exit; // a picture without anything on it
for (var _i = 0; _i < 5; _i++)
{
    draw_set_color(_i == page ? #2f6f8f : #26313d);
    draw_rectangle(_i * 256 + 2, 3, _i * 256 + 253, 32, false);
    demo_text(_i * 256 + 14, 10, page_names[_i]);
}
if (scene != undefined)
{
    demo_text(24, 42, scene.title, c_white, 1.2);
    demo_text(24, 64, scene.help, #d5e2ee);
    scene.gui();
}
if (page == 2)
{
    demo_text(24, 60, $"{tests.passed} passed, {tests.failed} failed" + (tests.done ? "" : "..."), tests.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = 0; _i < min(26, array_length(tests.lines)); _i++) demo_text(24, 100 + _i * 22, tests.lines[_i], #c9d6e2);
}
