package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMTerrainBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMTerrain");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMTerrain_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__terrain_get_version();
    public static native double __EXT_JNI__terrain_last_error_code();
    public static native String __EXT_JNI__terrain_last_error();
    public static native double __EXT_JNI__terrain_set_threads(double enable);
    public static native double __EXT_JNI__terrain_get_threads();
    public static native double __EXT_JNI____terrain_set_save_area(String path);
    public static native double __EXT_JNI__terrain_destroy_all();
    public static native double __EXT_JNI__terrain_result_size();
    public static native double __EXT_JNI__terrain_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_result_clear();
    public static native double __EXT_JNI__terrain_create(double cells_x, double cells_y, double cell_size, double layers, double tile);
    public static native double __EXT_JNI__terrain_destroy(double terrain);
    public static native double __EXT_JNI__terrain_exists(double terrain);
    public static native double __EXT_JNI__terrain_get_info(double terrain, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_open(String path, double stream);
    public static native double __EXT_JNI__terrain_open_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_is_ready(double terrain);
    public static native double __EXT_JNI__terrain_save(double terrain, String path, double precision);
    public static native double __EXT_JNI__terrain_save_result(double terrain, double precision);
    public static native double __EXT_JNI__terrain_changes_save(double terrain);
    public static native double __EXT_JNI__terrain_changes_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_mark_saved(double terrain);
    public static native double __EXT_JNI__terrain_checksum(double terrain);
    public static native double __EXT_JNI__terrain_update(double terrain, double milliseconds);
    public static native double __EXT_JNI__terrain_keep(double terrain, double x, double y, double radius);
    public static native double __EXT_JNI__terrain_load_all(double terrain);
    public static native double __EXT_JNI__terrain_is_loaded(double terrain, double x1, double y1, double x2, double y2);
    public static native double __EXT_JNI__terrain_set_memory_limit(double terrain, double megabytes);
    public static native double __EXT_JNI__terrain_get_height(double terrain, double x, double y);
    public static native double __EXT_JNI__terrain_get_slope(double terrain, double x, double y);
    public static native double __EXT_JNI__terrain_get_weight(double terrain, double x, double y, double layer);
    public static native double __EXT_JNI__terrain_is_hole(double terrain, double x, double y);
    public static native double __EXT_JNI__terrain_sample(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_get_heights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_raycast_distance(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance);
    public static native double __EXT_JNI__terrain_raise(double terrain, double x, double y, double radius, double hardness, double amount);
    public static native double __EXT_JNI__terrain_flatten(double terrain, double x, double y, double radius, double hardness, double height, double strength);
    public static native double __EXT_JNI__terrain_smooth(double terrain, double x, double y, double radius, double hardness, double strength);
    public static native double __EXT_JNI__terrain_roughen(double terrain, double x, double y, double radius, double hardness, double amount, double size, double seed);
    public static native double __EXT_JNI__terrain_paint(double terrain, double x, double y, double radius, double hardness, double layer, double strength);
    public static native double __EXT_JNI__terrain_dig(double terrain, double x, double y, double radius, double make);
    public static native double __EXT_JNI__terrain_stamp(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_rain(double terrain, double x, double y, double radius, double hardness, double drops, double seed);
    public static native double __EXT_JNI__terrain_erode(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_take_changes(double terrain, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_undo_begin(double terrain);
    public static native double __EXT_JNI__terrain_undo_end(double terrain);
    public static native double __EXT_JNI__terrain_undo(double terrain);
    public static native double __EXT_JNI__terrain_redo(double terrain);
    public static native double __EXT_JNI__terrain_undo_clear(double terrain);
    public static native double __EXT_JNI__terrain_undo_limit(double terrain, double megabytes);
    public static native double __EXT_JNI__terrain_import(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_import_png(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_png_get_info(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_export_png(double terrain, double low, double high);
    public static native double __EXT_JNI__terrain_read_heights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_write_heights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_read_weights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_write_weights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_read_holes(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_write_holes(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_rule_add(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_rules_clear(double terrain);
    public static native double __EXT_JNI__terrain_rules_apply(double terrain, double x1, double y1, double x2, double y2);
    public static native double __EXT_JNI__terrain_scatter(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_bake(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_mesh_build(double terrain, double x1, double y1, double x2, double y2, double step, double parts);
    public static native double __EXT_JNI__terrain_lod_set_range(double terrain, double cells);
    public static native double __EXT_JNI__terrain_lod_select(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_lod_take(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_lod_take_dropped(double terrain);
    public static native double __EXT_JNI__terrain_lod_max_bytes(double terrain);
    public static native double __EXT_JNI__terrain_lod_reset(double terrain);
    public static native double __EXT_JNI__terrain_texture_create(double terrain, double kind, double size, double level);
    public static native double __EXT_JNI__terrain_texture_destroy(double terrain, double texture);
    public static native double __EXT_JNI__terrain_texture_move(double terrain, double texture, double x, double y);
    public static native double __EXT_JNI__terrain_texture_get_info(double terrain, double texture, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__terrain_texture_take(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_texture_take_all(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__terrain_texture_reset(double terrain, double texture);
}