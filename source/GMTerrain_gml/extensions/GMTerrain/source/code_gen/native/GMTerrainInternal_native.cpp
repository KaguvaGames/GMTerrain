// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMTerrainInternal_native.h"
#include "GMTerrainInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMTerrain_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__terrain_get_version()
{
    static std::string __result;
    __result = terrain_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__terrain_last_error_code()
{
    auto&& __result = terrain_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__terrain_last_error()
{
    static std::string __result;
    __result = terrain_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__terrain_set_threads(double enable)
{
    terrain_set_threads(static_cast<bool>(enable));
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_get_threads()
{
    auto&& __result = terrain_get_threads();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____terrain_set_save_area(char* path)
{
    __terrain_set_save_area(path);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_destroy_all()
{
    terrain_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_result_size()
{
    auto&& __result = terrain_result_size();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_result_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_result_read(buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_result_clear()
{
    terrain_result_clear();
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_create(double cells_x, double cells_y, double cell_size, double layers, double tile)
{
    auto&& __result = terrain_create(static_cast<std::int32_t>(cells_x), static_cast<std::int32_t>(cells_y), static_cast<double>(cell_size), static_cast<std::int32_t>(layers), static_cast<std::int32_t>(tile));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_destroy(double terrain)
{
    auto&& __result = terrain_destroy(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_exists(double terrain)
{
    auto&& __result = terrain_exists(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_get_info(double terrain, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = terrain_get_info(static_cast<double>(terrain));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_open(char* path, double stream)
{
    auto&& __result = terrain_open(path, static_cast<bool>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_open_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: stream, type: Bool
    bool stream = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = terrain_open_buffer(buffer, offset, size, stream);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_is_ready(double terrain)
{
    auto&& __result = terrain_is_ready(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_save(double terrain, char* path, double precision)
{
    auto&& __result = terrain_save(static_cast<double>(terrain), path, static_cast<std::int32_t>(precision));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_save_result(double terrain, double precision)
{
    auto&& __result = terrain_save_result(static_cast<double>(terrain), static_cast<std::int32_t>(precision));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_changes_save(double terrain)
{
    auto&& __result = terrain_changes_save(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_changes_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_changes_load(terrain, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_mark_saved(double terrain)
{
    auto&& __result = terrain_mark_saved(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_checksum(double terrain)
{
    auto&& __result = terrain_checksum(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_update(double terrain, double milliseconds)
{
    auto&& __result = terrain_update(static_cast<double>(terrain), static_cast<double>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_keep(double terrain, double x, double y, double radius)
{
    auto&& __result = terrain_keep(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_load_all(double terrain)
{
    auto&& __result = terrain_load_all(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_is_loaded(double terrain, double x1, double y1, double x2, double y2)
{
    auto&& __result = terrain_is_loaded(static_cast<double>(terrain), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_set_memory_limit(double terrain, double megabytes)
{
    auto&& __result = terrain_set_memory_limit(static_cast<double>(terrain), static_cast<double>(megabytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_get_height(double terrain, double x, double y)
{
    auto&& __result = terrain_get_height(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_get_slope(double terrain, double x, double y)
{
    auto&& __result = terrain_get_slope(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_get_weight(double terrain, double x, double y, double layer)
{
    auto&& __result = terrain_get_weight(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<std::int32_t>(layer));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_is_hole(double terrain, double x, double y)
{
    auto&& __result = terrain_is_hole(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_sample(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_sample(terrain, x, y);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_get_heights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = terrain_get_heights(terrain, buffer, offset, count, stride);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dir_x, type: Float64
    double dir_x = gm::wire::codec::readValue<double>(__br);

    // field: dir_y, type: Float64
    double dir_y = gm::wire::codec::readValue<double>(__br);

    // field: dir_z, type: Float64
    double dir_z = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_raycast(terrain, x, y, z, dir_x, dir_y, dir_z, distance);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_raycast_distance(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance)
{
    auto&& __result = terrain_raycast_distance(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(dir_x), static_cast<double>(dir_y), static_cast<double>(dir_z), static_cast<double>(distance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_raise(double terrain, double x, double y, double radius, double hardness, double amount)
{
    auto&& __result = terrain_raise(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<double>(amount));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_flatten(double terrain, double x, double y, double radius, double hardness, double height, double strength)
{
    auto&& __result = terrain_flatten(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<double>(height), static_cast<double>(strength));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_smooth(double terrain, double x, double y, double radius, double hardness, double strength)
{
    auto&& __result = terrain_smooth(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<double>(strength));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_roughen(double terrain, double x, double y, double radius, double hardness, double amount, double size, double seed)
{
    auto&& __result = terrain_roughen(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<double>(amount), static_cast<double>(size), static_cast<std::int32_t>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_paint(double terrain, double x, double y, double radius, double hardness, double layer, double strength)
{
    auto&& __result = terrain_paint(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<std::int32_t>(layer), static_cast<double>(strength));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_dig(double terrain, double x, double y, double radius, double make)
{
    auto&& __result = terrain_dig(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<bool>(make));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_stamp(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: size_x, type: Float64
    double size_x = gm::wire::codec::readValue<double>(__br);

    // field: size_y, type: Float64
    double size_y = gm::wire::codec::readValue<double>(__br);

    // field: angle, type: Float64
    double angle = gm::wire::codec::readValue<double>(__br);

    // field: amount, type: Float64
    double amount = gm::wire::codec::readValue<double>(__br);

    // field: mode, type: Int32
    std::int32_t mode = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = terrain_stamp(terrain, buffer, offset, width, height, x, y, size_x, size_y, angle, amount, mode);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_rain(double terrain, double x, double y, double radius, double hardness, double drops, double seed)
{
    auto&& __result = terrain_rain(static_cast<double>(terrain), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(hardness), static_cast<std::int32_t>(drops), static_cast<std::int32_t>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_erode(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: options, type: struct TerrainErosion
    gm_structs::TerrainErosion options = gm::wire::codec::readValue<gm_structs::TerrainErosion>(__br);

    auto&& __result = terrain_erode(terrain, x1, y1, x2, y2, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_take_changes(double terrain, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = terrain_take_changes(static_cast<double>(terrain));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainArea
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_undo_begin(double terrain)
{
    auto&& __result = terrain_undo_begin(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_undo_end(double terrain)
{
    auto&& __result = terrain_undo_end(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_undo(double terrain)
{
    auto&& __result = terrain_undo(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_redo(double terrain)
{
    auto&& __result = terrain_redo(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_undo_clear(double terrain)
{
    auto&& __result = terrain_undo_clear(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_undo_limit(double terrain, double megabytes)
{
    auto&& __result = terrain_undo_limit(static_cast<double>(terrain), static_cast<double>(megabytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_import(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: low, type: Float64
    double low = gm::wire::codec::readValue<double>(__br);

    // field: high, type: Float64
    double high = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_import(terrain, buffer, offset, format, width, height, low, high);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_import_png(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: low, type: Float64
    double low = gm::wire::codec::readValue<double>(__br);

    // field: high, type: Float64
    double high = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_import_png(terrain, buffer, offset, size, low, high);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_png_get_info(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_png_get_info(buffer, offset, size);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainPng
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_export_png(double terrain, double low, double high)
{
    auto&& __result = terrain_export_png(static_cast<double>(terrain), static_cast<double>(low), static_cast<double>(high));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_read_heights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: point_x, type: Int32
    std::int32_t point_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point_y, type: Int32
    std::int32_t point_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_read_heights(terrain, point_x, point_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_write_heights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: point_x, type: Int32
    std::int32_t point_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point_y, type: Int32
    std::int32_t point_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_write_heights(terrain, point_x, point_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_read_weights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: point_x, type: Int32
    std::int32_t point_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point_y, type: Int32
    std::int32_t point_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_read_weights(terrain, point_x, point_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_write_weights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: point_x, type: Int32
    std::int32_t point_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point_y, type: Int32
    std::int32_t point_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_write_weights(terrain, point_x, point_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_read_holes(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: cell_x, type: Int32
    std::int32_t cell_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cell_y, type: Int32
    std::int32_t cell_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_read_holes(terrain, cell_x, cell_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_write_holes(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: cell_x, type: Int32
    std::int32_t cell_x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cell_y, type: Int32
    std::int32_t cell_y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_write_holes(terrain, cell_x, cell_y, width, height, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_rule_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: layer, type: Int32
    std::int32_t layer = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: struct TerrainRule
    gm_structs::TerrainRule options = gm::wire::codec::readValue<gm_structs::TerrainRule>(__br);

    auto&& __result = terrain_rule_add(terrain, layer, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_rules_clear(double terrain)
{
    auto&& __result = terrain_rules_clear(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_rules_apply(double terrain, double x1, double y1, double x2, double y2)
{
    auto&& __result = terrain_rules_apply(static_cast<double>(terrain), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_scatter(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: options, type: struct TerrainScatter
    gm_structs::TerrainScatter options = gm::wire::codec::readValue<gm_structs::TerrainScatter>(__br);

    auto&& __result = terrain_scatter(terrain, x1, y1, x2, y2, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_bake(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Buffer
    gm::wire::GMBuffer model = __buffer_queue.front();
    __buffer_queue.pop();

    // field: model_offset, type: Float64
    double model_offset = gm::wire::codec::readValue<double>(__br);

    // field: vertices, type: Int32
    std::int32_t vertices = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: normals, type: Bool
    bool normals = gm::wire::codec::readValue<bool>(__br);

    // field: places, type: Buffer
    gm::wire::GMBuffer places = __buffer_queue.front();
    __buffer_queue.pop();

    // field: places_offset, type: Float64
    double places_offset = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: lean, type: Float64
    double lean = gm::wire::codec::readValue<double>(__br);

    auto&& __result = terrain_bake(model, model_offset, vertices, stride, normals, places, places_offset, count, lean);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_mesh_build(double terrain, double x1, double y1, double x2, double y2, double step, double parts)
{
    auto&& __result = terrain_mesh_build(static_cast<double>(terrain), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2), static_cast<std::int32_t>(step), static_cast<std::int32_t>(parts));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_set_range(double terrain, double cells)
{
    auto&& __result = terrain_lod_set_range(static_cast<double>(terrain), static_cast<double>(cells));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_select(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: wait, type: Bool
    bool wait = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = terrain_lod_select(terrain, x, y, z, buffer, wait);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_take(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = terrain_lod_take(terrain, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_take_dropped(double terrain)
{
    auto&& __result = terrain_lod_take_dropped(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_max_bytes(double terrain)
{
    auto&& __result = terrain_lod_max_bytes(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_lod_reset(double terrain)
{
    auto&& __result = terrain_lod_reset(static_cast<double>(terrain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_create(double terrain, double kind, double size, double level)
{
    auto&& __result = terrain_texture_create(static_cast<double>(terrain), static_cast<std::int32_t>(kind), static_cast<std::int32_t>(size), static_cast<std::int32_t>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_destroy(double terrain, double texture)
{
    auto&& __result = terrain_texture_destroy(static_cast<double>(terrain), static_cast<std::int32_t>(texture));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_move(double terrain, double texture, double x, double y)
{
    auto&& __result = terrain_texture_move(static_cast<double>(terrain), static_cast<std::int32_t>(texture), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_get_info(double terrain, double texture, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = terrain_texture_get_info(static_cast<double>(terrain), static_cast<std::int32_t>(texture));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TerrainTextureInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__terrain_texture_take(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: texture, type: Int32
    std::int32_t texture = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: blocks, type: Int32
    std::int32_t blocks = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = terrain_texture_take(terrain, texture, buffer, blocks);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_take_all(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: terrain, type: Float64
    double terrain = gm::wire::codec::readValue<double>(__br);

    // field: texture, type: Int32
    std::int32_t texture = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = terrain_texture_take_all(terrain, texture, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__terrain_texture_reset(double terrain, double texture)
{
    auto&& __result = terrain_texture_reset(static_cast<double>(terrain), static_cast<std::int32_t>(texture));
    return static_cast<double>(__result);
}

