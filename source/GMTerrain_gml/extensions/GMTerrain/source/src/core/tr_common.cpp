#include "tr_common.h"

namespace gmterrain
{

Error& lastError()
{
    static Error e;
    return e;
}

int fail(int code, std::string text)
{
    lastError().code = code;
    lastError().text = std::move(text);
    return code;
}

double noise2(double x, double y, std::uint32_t seed)
{
    const double bx = std::floor(x), by = std::floor(y);
    const int ix = static_cast<int>(bx), iy = static_cast<int>(by);
    double fx = x - bx, fy = y - by;
    fx = fx * fx * fx * (fx * (fx * 6 - 15) + 10);
    fy = fy * fy * fy * (fy * (fy * 6 - 15) + 10);
    const double a = unit(hash32(seed, ix, iy)), b = unit(hash32(seed, ix + 1, iy));
    const double c = unit(hash32(seed, ix, iy + 1)), d = unit(hash32(seed, ix + 1, iy + 1));
    const double top = a + (b - a) * fx, bottom = c + (d - c) * fx;
    return (top + (bottom - top) * fy) * 2 - 1;
}

double fractal2(double x, double y, std::uint32_t seed, int octaves)
{
    double sum = 0, amount = 0.5, all = 0;
    for (int i = 0; i < octaves; i++)
    {
        sum += noise2(x, y, seed + static_cast<std::uint32_t>(i) * 101u) * amount;
        all += amount;
        amount *= 0.5;
        x = x * 2 + 17.25;
        y = y * 2 - 9.75;
    }
    return all > 0 ? sum / all : 0;
}

std::uint32_t crc32(const void* data, std::size_t size, std::uint32_t crc)
{
    static const std::vector<std::uint32_t> table = [] {
        std::vector<std::uint32_t> t(256);
        for (std::uint32_t i = 0; i < 256; i++)
        {
            std::uint32_t c = i;
            for (int k = 0; k < 8; k++)
                c = c & 1 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
            t[i] = c;
        }
        return t;
    }();
    const std::uint8_t* p = static_cast<const std::uint8_t*>(data);
    crc = ~crc;
    for (std::size_t i = 0; i < size; i++)
        crc = table[(crc ^ p[i]) & 255] ^ (crc >> 8);
    return ~crc;
}

} // namespace gmterrain
