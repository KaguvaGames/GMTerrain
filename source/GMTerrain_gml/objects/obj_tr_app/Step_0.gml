/// @desc Pages
if (!autotest)
{
    for (var _i = 0; _i < 4; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) { open_page(_i); break; }
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 34) open_page(clamp(device_mouse_x_to_gui(0) div 320, 0, 3));
}
if (page == 2) tests.step();
if (scene != undefined) scene.step();
if (autotest) auto.step();
