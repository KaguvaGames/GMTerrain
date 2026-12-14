// GMTerrain core: shared helpers. Nothing in src/core knows about GameMaker.
#pragma once

#include "tr_math.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace gmterrain
{

enum Err
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    BufferTooSmall = -3,
    InvalidData = -4,
    NotFound = -5,
    FileError = -6,
    NotLoaded = -7,
    Busy = -8,
    OutOfMemory = -9
};

// What went wrong in the last call. Only the game's thread uses it.
struct Error
{
    int code = Ok;
    std::string text;
};
Error& lastError();
int fail(int code, std::string text);
inline void fine()
{
    lastError().code = Ok;
    lastError().text.clear();
}

struct Rect // whole numbers, x1 and y1 included; empty when x1 < x0
{
    int x0 = 0, y0 = 0, x1 = -1, y1 = -1;
    bool empty() const { return x1 < x0 || y1 < y0; }
    int w() const { return x1 - x0 + 1; }
    int h() const { return y1 - y0 + 1; }
    Rect clipped(int ax0, int ay0, int ax1, int ay1) const { return {std::max(x0, ax0), std::max(y0, ay0), std::min(x1, ax1), std::min(y1, ay1)}; }
    Rect grown(int n) const { return {x0 - n, y0 - n, x1 + n, y1 + n}; }
    bool touches(const Rect& o) const { return !empty() && !o.empty() && x0 <= o.x1 && o.x0 <= x1 && y0 <= o.y1 && o.y0 <= y1; }
    void add(const Rect& o)
    {
        if (o.empty())
            return;
        if (empty())
            *this = o;
        else
            *this = {std::min(x0, o.x0), std::min(y0, o.y0), std::max(x1, o.x1), std::max(y1, o.y1)};
    }
};

inline std::uint32_t hash32(std::uint32_t seed, int x, int y, std::uint32_t k = 0)
{
    std::uint32_t h = seed * 0x9E3779B1u + 0x7F4A7C15u;
    h = (h ^ static_cast<std::uint32_t>(x)) * 0x85EBCA77u;
    h = (h ^ (h >> 15)) + static_cast<std::uint32_t>(y) * 0xC2B2AE3Du;
    h = (h ^ (h >> 13)) * 0x27D4EB2Fu + k * 0x165667B1u;
    h ^= h >> 16;
    h *= 0x85EBCA6Bu;
    h ^= h >> 13;
    h *= 0xC2B2AE35u;
    return h ^ (h >> 16);
}
inline double unit(std::uint32_t h) { return h / 4294967296.0; } // 0 <= u < 1

inline double smooth(double t) { return t <= 0 ? 0 : t >= 1 ? 1 : t * t * (3 - 2 * t); }

// Value noise, -1 .. 1, smooth, the same on every platform
double noise2(double x, double y, std::uint32_t seed);
double fractal2(double x, double y, std::uint32_t seed, int octaves);

std::uint32_t crc32(const void* data, std::size_t size, std::uint32_t crc = 0);

// Little-endian numbers in byte arrays
template <class T> inline T get(const std::uint8_t* p)
{
    T v;
    std::memcpy(&v, p, sizeof v);
    return v;
}
template <class T> inline void put(std::uint8_t* p, T v) { std::memcpy(p, &v, sizeof v); }
template <class T> inline void append(std::vector<std::uint8_t>& out, T v)
{
    const std::size_t n = out.size();
    out.resize(n + sizeof v);
    std::memcpy(out.data() + n, &v, sizeof v);
}

} // namespace gmterrain
