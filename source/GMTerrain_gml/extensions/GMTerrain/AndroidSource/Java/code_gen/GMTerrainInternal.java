package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMTerrainBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMTerrainInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMTerrain_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMTerrain_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__terrain_get_version()
    {
        return __EXT_JNI__terrain_get_version();
    }
    public double __EXT_NATIVE__terrain_last_error_code()
    {
        return __EXT_JNI__terrain_last_error_code();
    }
    public String __EXT_NATIVE__terrain_last_error()
    {
        return __EXT_JNI__terrain_last_error();
    }
    public double __EXT_NATIVE__terrain_set_threads(double enable)
    {
        return __EXT_JNI__terrain_set_threads(enable);
    }
    public double __EXT_NATIVE__terrain_get_threads()
    {
        return __EXT_JNI__terrain_get_threads();
    }
    public double __EXT_NATIVE____terrain_set_save_area(String path)
    {
        return __EXT_JNI____terrain_set_save_area(path);
    }
    public double __EXT_NATIVE__terrain_destroy_all()
    {
        return __EXT_JNI__terrain_destroy_all();
    }
    public double __EXT_NATIVE__terrain_result_size()
    {
        return __EXT_JNI__terrain_result_size();
    }
    public double __EXT_NATIVE__terrain_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_result_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_result_clear()
    {
        return __EXT_JNI__terrain_result_clear();
    }
    public double __EXT_NATIVE__terrain_create(double cells_x, double cells_y, double cell_size, double layers, double tile)
    {
        return __EXT_JNI__terrain_create(cells_x, cells_y, cell_size, layers, tile);
    }
    public double __EXT_NATIVE__terrain_destroy(double terrain)
    {
        return __EXT_JNI__terrain_destroy(terrain);
    }
    public double __EXT_NATIVE__terrain_exists(double terrain)
    {
        return __EXT_JNI__terrain_exists(terrain);
    }
    public double __EXT_NATIVE__terrain_get_info(double terrain, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_get_info(terrain, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_open(String path, double stream)
    {
        return __EXT_JNI__terrain_open(path, stream);
    }
    public double __EXT_NATIVE__terrain_open_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_open_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_is_ready(double terrain)
    {
        return __EXT_JNI__terrain_is_ready(terrain);
    }
    public double __EXT_NATIVE__terrain_save(double terrain, String path, double precision)
    {
        return __EXT_JNI__terrain_save(terrain, path, precision);
    }
    public double __EXT_NATIVE__terrain_save_result(double terrain, double precision)
    {
        return __EXT_JNI__terrain_save_result(terrain, precision);
    }
    public double __EXT_NATIVE__terrain_changes_save(double terrain)
    {
        return __EXT_JNI__terrain_changes_save(terrain);
    }
    public double __EXT_NATIVE__terrain_changes_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_changes_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_mark_saved(double terrain)
    {
        return __EXT_JNI__terrain_mark_saved(terrain);
    }
    public double __EXT_NATIVE__terrain_checksum(double terrain)
    {
        return __EXT_JNI__terrain_checksum(terrain);
    }
    public double __EXT_NATIVE__terrain_update(double terrain, double milliseconds)
    {
        return __EXT_JNI__terrain_update(terrain, milliseconds);
    }
    public double __EXT_NATIVE__terrain_keep(double terrain, double x, double y, double radius)
    {
        return __EXT_JNI__terrain_keep(terrain, x, y, radius);
    }
    public double __EXT_NATIVE__terrain_load_all(double terrain)
    {
        return __EXT_JNI__terrain_load_all(terrain);
    }
    public double __EXT_NATIVE__terrain_is_loaded(double terrain, double x1, double y1, double x2, double y2)
    {
        return __EXT_JNI__terrain_is_loaded(terrain, x1, y1, x2, y2);
    }
    public double __EXT_NATIVE__terrain_set_memory_limit(double terrain, double megabytes)
    {
        return __EXT_JNI__terrain_set_memory_limit(terrain, megabytes);
    }
    public double __EXT_NATIVE__terrain_get_height(double terrain, double x, double y)
    {
        return __EXT_JNI__terrain_get_height(terrain, x, y);
    }
    public double __EXT_NATIVE__terrain_get_slope(double terrain, double x, double y)
    {
        return __EXT_JNI__terrain_get_slope(terrain, x, y);
    }
    public double __EXT_NATIVE__terrain_get_weight(double terrain, double x, double y, double layer)
    {
        return __EXT_JNI__terrain_get_weight(terrain, x, y, layer);
    }
    public double __EXT_NATIVE__terrain_is_hole(double terrain, double x, double y)
    {
        return __EXT_JNI__terrain_is_hole(terrain, x, y);
    }
    public double __EXT_NATIVE__terrain_sample(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_sample(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_get_heights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_get_heights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_raycast_distance(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance)
    {
        return __EXT_JNI__terrain_raycast_distance(terrain, x, y, z, dir_x, dir_y, dir_z, distance);
    }
    public double __EXT_NATIVE__terrain_raise(double terrain, double x, double y, double radius, double hardness, double amount)
    {
        return __EXT_JNI__terrain_raise(terrain, x, y, radius, hardness, amount);
    }
    public double __EXT_NATIVE__terrain_flatten(double terrain, double x, double y, double radius, double hardness, double height, double strength)
    {
        return __EXT_JNI__terrain_flatten(terrain, x, y, radius, hardness, height, strength);
    }
    public double __EXT_NATIVE__terrain_smooth(double terrain, double x, double y, double radius, double hardness, double strength)
    {
        return __EXT_JNI__terrain_smooth(terrain, x, y, radius, hardness, strength);
    }
    public double __EXT_NATIVE__terrain_roughen(double terrain, double x, double y, double radius, double hardness, double amount, double size, double seed)
    {
        return __EXT_JNI__terrain_roughen(terrain, x, y, radius, hardness, amount, size, seed);
    }
    public double __EXT_NATIVE__terrain_paint(double terrain, double x, double y, double radius, double hardness, double layer, double strength)
    {
        return __EXT_JNI__terrain_paint(terrain, x, y, radius, hardness, layer, strength);
    }
    public double __EXT_NATIVE__terrain_dig(double terrain, double x, double y, double radius, double make)
    {
        return __EXT_JNI__terrain_dig(terrain, x, y, radius, make);
    }
    public double __EXT_NATIVE__terrain_stamp(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_stamp(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_rain(double terrain, double x, double y, double radius, double hardness, double drops, double seed)
    {
        return __EXT_JNI__terrain_rain(terrain, x, y, radius, hardness, drops, seed);
    }
    public double __EXT_NATIVE__terrain_erode(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_erode(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_take_changes(double terrain, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_take_changes(terrain, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_undo_begin(double terrain)
    {
        return __EXT_JNI__terrain_undo_begin(terrain);
    }
    public double __EXT_NATIVE__terrain_undo_end(double terrain)
    {
        return __EXT_JNI__terrain_undo_end(terrain);
    }
    public double __EXT_NATIVE__terrain_undo(double terrain)
    {
        return __EXT_JNI__terrain_undo(terrain);
    }
    public double __EXT_NATIVE__terrain_redo(double terrain)
    {
        return __EXT_JNI__terrain_redo(terrain);
    }
    public double __EXT_NATIVE__terrain_undo_clear(double terrain)
    {
        return __EXT_JNI__terrain_undo_clear(terrain);
    }
    public double __EXT_NATIVE__terrain_undo_limit(double terrain, double megabytes)
    {
        return __EXT_JNI__terrain_undo_limit(terrain, megabytes);
    }
    public double __EXT_NATIVE__terrain_import(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_import(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_import_png(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_import_png(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_png_get_info(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_png_get_info(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_export_png(double terrain, double low, double high)
    {
        return __EXT_JNI__terrain_export_png(terrain, low, high);
    }
    public double __EXT_NATIVE__terrain_read_heights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_read_heights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_write_heights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_write_heights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_read_weights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_read_weights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_write_weights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_write_weights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_read_holes(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_read_holes(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_write_holes(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_write_holes(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_rule_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_rule_add(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_rules_clear(double terrain)
    {
        return __EXT_JNI__terrain_rules_clear(terrain);
    }
    public double __EXT_NATIVE__terrain_rules_apply(double terrain, double x1, double y1, double x2, double y2)
    {
        return __EXT_JNI__terrain_rules_apply(terrain, x1, y1, x2, y2);
    }
    public double __EXT_NATIVE__terrain_scatter(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_scatter(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_bake(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_bake(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_mesh_build(double terrain, double x1, double y1, double x2, double y2, double step, double parts)
    {
        return __EXT_JNI__terrain_mesh_build(terrain, x1, y1, x2, y2, step, parts);
    }
    public double __EXT_NATIVE__terrain_lod_set_range(double terrain, double cells)
    {
        return __EXT_JNI__terrain_lod_set_range(terrain, cells);
    }
    public double __EXT_NATIVE__terrain_lod_select(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_lod_select(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_lod_take(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_lod_take(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_lod_take_dropped(double terrain)
    {
        return __EXT_JNI__terrain_lod_take_dropped(terrain);
    }
    public double __EXT_NATIVE__terrain_lod_max_bytes(double terrain)
    {
        return __EXT_JNI__terrain_lod_max_bytes(terrain);
    }
    public double __EXT_NATIVE__terrain_lod_reset(double terrain)
    {
        return __EXT_JNI__terrain_lod_reset(terrain);
    }
    public double __EXT_NATIVE__terrain_texture_create(double terrain, double kind, double size, double level)
    {
        return __EXT_JNI__terrain_texture_create(terrain, kind, size, level);
    }
    public double __EXT_NATIVE__terrain_texture_destroy(double terrain, double texture)
    {
        return __EXT_JNI__terrain_texture_destroy(terrain, texture);
    }
    public double __EXT_NATIVE__terrain_texture_move(double terrain, double texture, double x, double y)
    {
        return __EXT_JNI__terrain_texture_move(terrain, texture, x, y);
    }
    public double __EXT_NATIVE__terrain_texture_get_info(double terrain, double texture, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__terrain_texture_get_info(terrain, texture, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__terrain_texture_take(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_texture_take(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_texture_take_all(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__terrain_texture_take_all(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__terrain_texture_reset(double terrain, double texture)
    {
        return __EXT_JNI__terrain_texture_reset(terrain, texture);
    }
}