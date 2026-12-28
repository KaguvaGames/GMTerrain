/// @desc Pages
if (!autotest)
{
    for (var _i = 0; _i < 5; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) { open_page(_i); break; }
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 34) open_page(clamp(device_mouse_x_to_gui(0) div 256, 0, 4));
}
if (page == 2) tests.step();
if (scene != undefined) scene.step();
if (autotest) auto.step();
if (show != "" && ++film_frames > (show == "map" ? 1 : 60 * 16)) game_end();
