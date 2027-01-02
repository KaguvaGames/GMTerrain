/// @desc Pictures of the film
if (show == "" || film_frames < 1) exit;
if (quick)
{
    var _every = max(1, 60 * scene.seconds div 12);
    if (film_frames == 2 || film_frames mod _every == 0) surface_save(application_surface, "gmterrain_show/" + string_replace_all(string_format(film_number++, 4, 0), " ", "0") + ".png");
    exit;
}
if (!surface_exists(film_small)) film_small = surface_create(1920, 1080);
if (film_bytes == -1) film_bytes = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
gpu_set_texfilter(true);
gpu_set_blendenable(false);
surface_set_target(film_small);
draw_surface_stretched(application_surface, 0, 0, 1920, 1080);
surface_reset_target();
gpu_set_blendenable(true);
gpu_set_texfilter(false);
buffer_get_surface(film_bytes, film_small, 0);
buffer_save(film_bytes, "gmterrain_show/" + string_replace_all(string_format(film_number++, 4, 0), " ", "0") + ".raw");
