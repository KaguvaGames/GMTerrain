// What the C++ asks of tools/web/bridge.js on HTML5. Nothing on the other platforms.
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(__EMSCRIPTEN__)
extern "C"
{
    // The game's buffers live outside WebAssembly's memory: the bridge copies just the bytes named here
    void gmt_reading(const void* p, std::uint32_t bytes);
    void gmt_written(const void* p, std::uint32_t bytes);
    // Downloads a part of a file; gmt_fetched is called in a later frame
    void gmt_fetch(std::uint32_t id, const char* name, double offset, double size);
}
inline void webReading(const void* p, std::size_t n)
{
    if (n)
        gmt_reading(p, static_cast<std::uint32_t>(n));
}
inline void webWritten(const void* p, std::size_t n)
{
    if (n)
        gmt_written(p, static_cast<std::uint32_t>(n));
}
#else
inline void webReading(const void*, std::size_t) {}
inline void webWritten(const void*, std::size_t) {}
#endif
