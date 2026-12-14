// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class TerrainError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        BufferTooSmall = -3,
        InvalidData = -4,
        NotFound = -5,
        FileFailed = -6,
        NotLoaded = -7,
        Busy = -8,
        OutOfMemory = -9
    };

    enum class TerrainFormat : std::int32_t
    {
        F32 = 0,
        U16 = 1,
        S16 = 2,
        U16Big = 3,
        U8 = 4
    };

    enum class TerrainPrecision : std::int32_t
    {
        Small = 0,
        Exact = 1
    };

    enum class TerrainStamp : std::int32_t
    {
        Add = 0,
        Highest = 1,
        Lowest = 2,
        Replace = 3
    };

    enum class TerrainTexture : std::int32_t
    {
        Normals = 0,
        Layers1 = 1,
        Layers4 = 2,
        Layers7 = 3
    };

    enum class TerrainVertex : std::int32_t
    {
        Position = 0,
        Normal = 1,
        Colour = 2,
        Texcoord = 4
    };

}


namespace gm_structs
{
    struct TerrainInfo;
    struct TerrainPoint;
    struct TerrainArea;
    struct TerrainTextureInfo;
    struct TerrainPng;
    struct TerrainRule;
    struct TerrainScatter;
    struct TerrainErosion;

    struct TerrainInfo
    {
        double cells_x;
        double cells_y;
        double cell_size;
        double layers;
        double tile;
        double levels;
        double size_x;
        double size_y;
        double low;
        double high;
        std::int32_t state;
        bool streaming;
        double tiles;
        double tiles_all;
        double loading;
        double memory;
        double meshes;
        double meshes_waiting;
        double missing;
        double undo_steps;
        double redo_steps;
        double undo_bytes;
        std::string stream_error;
    };

    struct TerrainPoint
    {
        bool hit;
        double x;
        double y;
        double z;
        double distance;
        double normal_x;
        double normal_y;
        double normal_z;
        double face_x;
        double face_y;
        double face_z;
        double slope;
        std::int32_t layer;
        bool hole;
        bool below;
        std::int32_t level;
    };

    struct TerrainArea
    {
        bool any;
        double x1;
        double y1;
        double x2;
        double y2;
    };

    struct TerrainTextureInfo
    {
        double width;
        double height;
        std::int32_t level;
        bool whole;
        double blocks_waiting;
        double x;
        double y;
        double radius;
    };

    struct TerrainPng
    {
        bool ok;
        double width;
        double height;
        double bits;
    };

    struct TerrainRule
    {
        std::optional<double> low;
        std::optional<double> high;
        std::optional<double> fade;
        std::optional<double> slope_low;
        std::optional<double> slope_high;
        std::optional<double> slope_fade;
        std::optional<double> wobble;
        std::optional<double> wobble_size;
        std::optional<double> strength;
        std::optional<std::int32_t> seed;
    };

    struct TerrainScatter
    {
        std::optional<double> spacing;
        std::optional<double> jitter;
        std::optional<double> density;
        std::optional<double> low;
        std::optional<double> high;
        std::optional<double> slope_low;
        std::optional<double> slope_high;
        std::optional<std::int32_t> layer;
        std::optional<double> weight;
        std::optional<double> scale_low;
        std::optional<double> scale_high;
        std::optional<double> clump;
        std::optional<double> clump_size;
        std::optional<double> sink;
        std::optional<std::int32_t> seed;
    };

    struct TerrainErosion
    {
        std::optional<std::int32_t> drops;
        std::optional<std::int32_t> life;
        std::optional<double> inertia;
        std::optional<double> capacity;
        std::optional<double> erode;
        std::optional<double> deposit;
        std::optional<double> evaporate;
        std::optional<std::int32_t> radius;
        std::optional<std::int32_t> seed;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::TerrainInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.cells_x);
        gm::wire::codec::writeValue(_buf, obj.cells_y);
        gm::wire::codec::writeValue(_buf, obj.cell_size);
        gm::wire::codec::writeValue(_buf, obj.layers);
        gm::wire::codec::writeValue(_buf, obj.tile);
        gm::wire::codec::writeValue(_buf, obj.levels);
        gm::wire::codec::writeValue(_buf, obj.size_x);
        gm::wire::codec::writeValue(_buf, obj.size_y);
        gm::wire::codec::writeValue(_buf, obj.low);
        gm::wire::codec::writeValue(_buf, obj.high);
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.streaming);
        gm::wire::codec::writeValue(_buf, obj.tiles);
        gm::wire::codec::writeValue(_buf, obj.tiles_all);
        gm::wire::codec::writeValue(_buf, obj.loading);
        gm::wire::codec::writeValue(_buf, obj.memory);
        gm::wire::codec::writeValue(_buf, obj.meshes);
        gm::wire::codec::writeValue(_buf, obj.meshes_waiting);
        gm::wire::codec::writeValue(_buf, obj.missing);
        gm::wire::codec::writeValue(_buf, obj.undo_steps);
        gm::wire::codec::writeValue(_buf, obj.redo_steps);
        gm::wire::codec::writeValue(_buf, obj.undo_bytes);
        gm::wire::codec::writeValue(_buf, obj.stream_error);
    }

    template<>
    inline gm_structs::TerrainInfo readValue<gm_structs::TerrainInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainInfo obj;
        obj.cells_x = gm::wire::codec::readValue<double>(_buf);
        obj.cells_y = gm::wire::codec::readValue<double>(_buf);
        obj.cell_size = gm::wire::codec::readValue<double>(_buf);
        obj.layers = gm::wire::codec::readValue<double>(_buf);
        obj.tile = gm::wire::codec::readValue<double>(_buf);
        obj.levels = gm::wire::codec::readValue<double>(_buf);
        obj.size_x = gm::wire::codec::readValue<double>(_buf);
        obj.size_y = gm::wire::codec::readValue<double>(_buf);
        obj.low = gm::wire::codec::readValue<double>(_buf);
        obj.high = gm::wire::codec::readValue<double>(_buf);
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.streaming = gm::wire::codec::readValue<bool>(_buf);
        obj.tiles = gm::wire::codec::readValue<double>(_buf);
        obj.tiles_all = gm::wire::codec::readValue<double>(_buf);
        obj.loading = gm::wire::codec::readValue<double>(_buf);
        obj.memory = gm::wire::codec::readValue<double>(_buf);
        obj.meshes = gm::wire::codec::readValue<double>(_buf);
        obj.meshes_waiting = gm::wire::codec::readValue<double>(_buf);
        obj.missing = gm::wire::codec::readValue<double>(_buf);
        obj.undo_steps = gm::wire::codec::readValue<double>(_buf);
        obj.redo_steps = gm::wire::codec::readValue<double>(_buf);
        obj.undo_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.stream_error = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.hit);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.normal_x);
        gm::wire::codec::writeValue(_buf, obj.normal_y);
        gm::wire::codec::writeValue(_buf, obj.normal_z);
        gm::wire::codec::writeValue(_buf, obj.face_x);
        gm::wire::codec::writeValue(_buf, obj.face_y);
        gm::wire::codec::writeValue(_buf, obj.face_z);
        gm::wire::codec::writeValue(_buf, obj.slope);
        gm::wire::codec::writeValue(_buf, obj.layer);
        gm::wire::codec::writeValue(_buf, obj.hole);
        gm::wire::codec::writeValue(_buf, obj.below);
        gm::wire::codec::writeValue(_buf, obj.level);
    }

    template<>
    inline gm_structs::TerrainPoint readValue<gm_structs::TerrainPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainPoint obj;
        obj.hit = gm::wire::codec::readValue<bool>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.normal_x = gm::wire::codec::readValue<double>(_buf);
        obj.normal_y = gm::wire::codec::readValue<double>(_buf);
        obj.normal_z = gm::wire::codec::readValue<double>(_buf);
        obj.face_x = gm::wire::codec::readValue<double>(_buf);
        obj.face_y = gm::wire::codec::readValue<double>(_buf);
        obj.face_z = gm::wire::codec::readValue<double>(_buf);
        obj.slope = gm::wire::codec::readValue<double>(_buf);
        obj.layer = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.hole = gm::wire::codec::readValue<bool>(_buf);
        obj.below = gm::wire::codec::readValue<bool>(_buf);
        obj.level = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainArea>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainArea& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.any);
        gm::wire::codec::writeValue(_buf, obj.x1);
        gm::wire::codec::writeValue(_buf, obj.y1);
        gm::wire::codec::writeValue(_buf, obj.x2);
        gm::wire::codec::writeValue(_buf, obj.y2);
    }

    template<>
    inline gm_structs::TerrainArea readValue<gm_structs::TerrainArea>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainArea obj;
        obj.any = gm::wire::codec::readValue<bool>(_buf);
        obj.x1 = gm::wire::codec::readValue<double>(_buf);
        obj.y1 = gm::wire::codec::readValue<double>(_buf);
        obj.x2 = gm::wire::codec::readValue<double>(_buf);
        obj.y2 = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainTextureInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainTextureInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.whole);
        gm::wire::codec::writeValue(_buf, obj.blocks_waiting);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.radius);
    }

    template<>
    inline gm_structs::TerrainTextureInfo readValue<gm_structs::TerrainTextureInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainTextureInfo obj;
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.level = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.whole = gm::wire::codec::readValue<bool>(_buf);
        obj.blocks_waiting = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.radius = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainPng>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainPng& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.ok);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.bits);
    }

    template<>
    inline gm_structs::TerrainPng readValue<gm_structs::TerrainPng>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainPng obj;
        obj.ok = gm::wire::codec::readValue<bool>(_buf);
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.bits = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainRule>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainRule& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.low);
        gm::wire::codec::writeValue(_buf, obj.high);
        gm::wire::codec::writeValue(_buf, obj.fade);
        gm::wire::codec::writeValue(_buf, obj.slope_low);
        gm::wire::codec::writeValue(_buf, obj.slope_high);
        gm::wire::codec::writeValue(_buf, obj.slope_fade);
        gm::wire::codec::writeValue(_buf, obj.wobble);
        gm::wire::codec::writeValue(_buf, obj.wobble_size);
        gm::wire::codec::writeValue(_buf, obj.strength);
        gm::wire::codec::writeValue(_buf, obj.seed);
    }

    template<>
    inline gm_structs::TerrainRule readValue<gm_structs::TerrainRule>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainRule obj;
        obj.low = gm::wire::codec::readOptional<double>(_buf);
        obj.high = gm::wire::codec::readOptional<double>(_buf);
        obj.fade = gm::wire::codec::readOptional<double>(_buf);
        obj.slope_low = gm::wire::codec::readOptional<double>(_buf);
        obj.slope_high = gm::wire::codec::readOptional<double>(_buf);
        obj.slope_fade = gm::wire::codec::readOptional<double>(_buf);
        obj.wobble = gm::wire::codec::readOptional<double>(_buf);
        obj.wobble_size = gm::wire::codec::readOptional<double>(_buf);
        obj.strength = gm::wire::codec::readOptional<double>(_buf);
        obj.seed = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainScatter>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainScatter& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.spacing);
        gm::wire::codec::writeValue(_buf, obj.jitter);
        gm::wire::codec::writeValue(_buf, obj.density);
        gm::wire::codec::writeValue(_buf, obj.low);
        gm::wire::codec::writeValue(_buf, obj.high);
        gm::wire::codec::writeValue(_buf, obj.slope_low);
        gm::wire::codec::writeValue(_buf, obj.slope_high);
        gm::wire::codec::writeValue(_buf, obj.layer);
        gm::wire::codec::writeValue(_buf, obj.weight);
        gm::wire::codec::writeValue(_buf, obj.scale_low);
        gm::wire::codec::writeValue(_buf, obj.scale_high);
        gm::wire::codec::writeValue(_buf, obj.clump);
        gm::wire::codec::writeValue(_buf, obj.clump_size);
        gm::wire::codec::writeValue(_buf, obj.sink);
        gm::wire::codec::writeValue(_buf, obj.seed);
    }

    template<>
    inline gm_structs::TerrainScatter readValue<gm_structs::TerrainScatter>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainScatter obj;
        obj.spacing = gm::wire::codec::readOptional<double>(_buf);
        obj.jitter = gm::wire::codec::readOptional<double>(_buf);
        obj.density = gm::wire::codec::readOptional<double>(_buf);
        obj.low = gm::wire::codec::readOptional<double>(_buf);
        obj.high = gm::wire::codec::readOptional<double>(_buf);
        obj.slope_low = gm::wire::codec::readOptional<double>(_buf);
        obj.slope_high = gm::wire::codec::readOptional<double>(_buf);
        obj.layer = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.weight = gm::wire::codec::readOptional<double>(_buf);
        obj.scale_low = gm::wire::codec::readOptional<double>(_buf);
        obj.scale_high = gm::wire::codec::readOptional<double>(_buf);
        obj.clump = gm::wire::codec::readOptional<double>(_buf);
        obj.clump_size = gm::wire::codec::readOptional<double>(_buf);
        obj.sink = gm::wire::codec::readOptional<double>(_buf);
        obj.seed = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TerrainErosion>(gm::byteio::IByteWriter& _buf, const gm_structs::TerrainErosion& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.drops);
        gm::wire::codec::writeValue(_buf, obj.life);
        gm::wire::codec::writeValue(_buf, obj.inertia);
        gm::wire::codec::writeValue(_buf, obj.capacity);
        gm::wire::codec::writeValue(_buf, obj.erode);
        gm::wire::codec::writeValue(_buf, obj.deposit);
        gm::wire::codec::writeValue(_buf, obj.evaporate);
        gm::wire::codec::writeValue(_buf, obj.radius);
        gm::wire::codec::writeValue(_buf, obj.seed);
    }

    template<>
    inline gm_structs::TerrainErosion readValue<gm_structs::TerrainErosion>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TerrainErosion obj;
        obj.drops = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.life = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.inertia = gm::wire::codec::readOptional<double>(_buf);
        obj.capacity = gm::wire::codec::readOptional<double>(_buf);
        obj.erode = gm::wire::codec::readOptional<double>(_buf);
        obj.deposit = gm::wire::codec::readOptional<double>(_buf);
        obj.evaporate = gm::wire::codec::readOptional<double>(_buf);
        obj.radius = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.seed = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::TerrainInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainArea>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainTextureInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainPng>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainRule>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainScatter>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::TerrainErosion>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

}

std::string terrain_get_version();
std::int32_t terrain_last_error_code();
std::string terrain_last_error();
void terrain_set_threads(bool enable);
std::int32_t terrain_get_threads();
void __terrain_set_save_area(std::string_view path);
void terrain_destroy_all();
double terrain_result_size();
double terrain_result_read(gm::wire::GMBuffer buffer, double offset);
void terrain_result_clear();
double terrain_create(std::int32_t cells_x, std::int32_t cells_y, double cell_size, std::int32_t layers, std::int32_t tile);
std::int32_t terrain_destroy(double terrain);
bool terrain_exists(double terrain);
gm_structs::TerrainInfo terrain_get_info(double terrain);
double terrain_open(std::string_view path, bool stream);
double terrain_open_buffer(gm::wire::GMBuffer buffer, double offset, double size, bool stream);
bool terrain_is_ready(double terrain);
std::int32_t terrain_save(double terrain, std::string_view path, std::int32_t precision);
double terrain_save_result(double terrain, std::int32_t precision);
double terrain_changes_save(double terrain);
std::int32_t terrain_changes_load(double terrain, gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t terrain_mark_saved(double terrain);
double terrain_checksum(double terrain);
std::int32_t terrain_update(double terrain, double milliseconds);
std::int32_t terrain_keep(double terrain, double x, double y, double radius);
std::int32_t terrain_load_all(double terrain);
bool terrain_is_loaded(double terrain, double x1, double y1, double x2, double y2);
std::int32_t terrain_set_memory_limit(double terrain, double megabytes);
double terrain_get_height(double terrain, double x, double y);
double terrain_get_slope(double terrain, double x, double y);
double terrain_get_weight(double terrain, double x, double y, std::int32_t layer);
bool terrain_is_hole(double terrain, double x, double y);
gm_structs::TerrainPoint terrain_sample(double terrain, double x, double y);
std::int32_t terrain_get_heights(double terrain, gm::wire::GMBuffer buffer, double offset, std::int32_t count, std::int32_t stride);
gm_structs::TerrainPoint terrain_raycast(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance);
double terrain_raycast_distance(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance);
std::int32_t terrain_raise(double terrain, double x, double y, double radius, double hardness, double amount);
std::int32_t terrain_flatten(double terrain, double x, double y, double radius, double hardness, double height, double strength);
std::int32_t terrain_smooth(double terrain, double x, double y, double radius, double hardness, double strength);
std::int32_t terrain_roughen(double terrain, double x, double y, double radius, double hardness, double amount, double size, std::int32_t seed);
std::int32_t terrain_paint(double terrain, double x, double y, double radius, double hardness, std::int32_t layer, double strength);
std::int32_t terrain_dig(double terrain, double x, double y, double radius, bool make);
std::int32_t terrain_stamp(double terrain, gm::wire::GMBuffer buffer, double offset, std::int32_t width, std::int32_t height, double x, double y, double size_x, double size_y, double angle, double amount, std::int32_t mode);
std::int32_t terrain_rain(double terrain, double x, double y, double radius, double hardness, std::int32_t drops, std::int32_t seed);
std::int32_t terrain_erode(double terrain, double x1, double y1, double x2, double y2, const gm_structs::TerrainErosion& options);
gm_structs::TerrainArea terrain_take_changes(double terrain);
std::int32_t terrain_undo_begin(double terrain);
std::int32_t terrain_undo_end(double terrain);
bool terrain_undo(double terrain);
bool terrain_redo(double terrain);
std::int32_t terrain_undo_clear(double terrain);
std::int32_t terrain_undo_limit(double terrain, double megabytes);
std::int32_t terrain_import(double terrain, gm::wire::GMBuffer buffer, double offset, std::int32_t format, std::int32_t width, std::int32_t height, double low, double high);
std::int32_t terrain_import_png(double terrain, gm::wire::GMBuffer buffer, double offset, double size, double low, double high);
gm_structs::TerrainPng terrain_png_get_info(gm::wire::GMBuffer buffer, double offset, double size);
double terrain_export_png(double terrain, double low, double high);
std::int32_t terrain_read_heights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_write_heights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_read_weights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_write_weights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_read_holes(double terrain, std::int32_t cell_x, std::int32_t cell_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_write_holes(double terrain, std::int32_t cell_x, std::int32_t cell_y, std::int32_t width, std::int32_t height, gm::wire::GMBuffer buffer, double offset);
std::int32_t terrain_rule_add(double terrain, std::int32_t layer, const gm_structs::TerrainRule& options);
std::int32_t terrain_rules_clear(double terrain);
std::int32_t terrain_rules_apply(double terrain, double x1, double y1, double x2, double y2);
std::int32_t terrain_scatter(double terrain, double x1, double y1, double x2, double y2, const gm_structs::TerrainScatter& options);
std::int32_t terrain_bake(gm::wire::GMBuffer model, double model_offset, std::int32_t vertices, std::int32_t stride, bool normals, gm::wire::GMBuffer places, double places_offset, std::int32_t count, double lean);
std::int32_t terrain_mesh_build(double terrain, double x1, double y1, double x2, double y2, std::int32_t step, std::int32_t parts);
std::int32_t terrain_lod_set_range(double terrain, double cells);
std::int32_t terrain_lod_select(double terrain, double x, double y, double z, gm::wire::GMBuffer buffer, bool wait);
bool terrain_lod_take(double terrain, gm::wire::GMBuffer buffer);
std::int32_t terrain_lod_take_dropped(double terrain);
double terrain_lod_max_bytes(double terrain);
std::int32_t terrain_lod_reset(double terrain);
std::int32_t terrain_texture_create(double terrain, std::int32_t kind, std::int32_t size, std::int32_t level);
std::int32_t terrain_texture_destroy(double terrain, std::int32_t texture);
std::int32_t terrain_texture_move(double terrain, std::int32_t texture, double x, double y);
gm_structs::TerrainTextureInfo terrain_texture_get_info(double terrain, std::int32_t texture);
std::int32_t terrain_texture_take(double terrain, std::int32_t texture, gm::wire::GMBuffer buffer, std::int32_t blocks);
bool terrain_texture_take_all(double terrain, std::int32_t texture, gm::wire::GMBuffer buffer);
std::int32_t terrain_texture_reset(double terrain, std::int32_t texture);
