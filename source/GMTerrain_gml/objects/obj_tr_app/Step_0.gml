/// @desc Pages
if (!autotest && show == "")
{
    for (var _i = 0; _i < 9; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) { open_page(_i); break; }
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 34) open_page(clamp(floor(device_mouse_x_to_gui(0) / DEMO_W * 9), 0, 8));
}
if (page == 7) tests.step();
if (scene != undefined) scene.step();
if (autotest) auto.step();
if (show != "" && ++film_frames > 60 * scene.seconds) game_end();
