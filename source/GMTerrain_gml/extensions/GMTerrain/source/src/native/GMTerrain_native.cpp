// GMTerrain: the functions GameMaker calls (spec.gmidl). Checks what comes in; the work is in src/core.
#include "GMTerrain_native.h"

#include "core/GMExtUtils.h"

#include "tr_edit.h"
#include "tr_file.h"
#include "tr_jobs.h"
#include "tr_query.h"
#include "tr_view.h"
#include "tr_web.h"
#include "tr_window.h"

#include <map>
#include <new>
#if defined(__APPLE__)
#include <mach-o/dyld.h>
#include <unistd.h>
#endif

using namespace gmterrain;
using gm::wire::GMBuffer;

namespace
{

// ---------------------------------------------------------------------------------------------------------------------
// Terrains
// ---------------------------------------------------------------------------------------------------------------------

struct Entity
{
    std::unique_ptr<Terrain> t;
    std::shared_ptr<Source> coming; // HTML5: the file is on its way, then it becomes t
    bool stream = true;
};
std::map<double, Entity> gAll;
double gNext = 1;
std::vector<std::uint8_t> gResult;
std::string gSaveArea; // only used where the runner has no file lookup for extensions (Android, iOS)

Entity* entity(double id)
{
    fine();
    const auto found = gAll.find(id);
    if (found != gAll.end())
        return &found->second;
    fail(InvalidHandle, id == 0 ? "0 is no terrain: making it failed, or the variable was never set" : "this terrain doesn't exist (any more)");
    return nullptr;
}
Terrain* get(double id)
{
    Entity* e = entity(id);
    if (e && !e->t)
        fail(e->coming->state < 0 ? FileError : NotLoaded, e->coming->state < 0 ? e->coming->failure : "the map is still on its way: wait until terrain_is_ready");
    return e ? e->t.get() : nullptr;
}
int code() { return lastError().code; }

double add(std::unique_ptr<Terrain> t)
{
    Entity& e = gAll[gNext];
    e.t = std::move(t);
    return gNext++;
}

template <class... N> bool realNumbers(N... n)
{
    if ((std::isfinite(n) && ...))
        return true;
    fail(InvalidArgument, "a number is infinite or not a number");
    return false;
}
bool need(bool ok, const char* text)
{
    if (!ok)
        fail(InvalidArgument, text);
    return ok;
}

// `bytes` bytes of a buffer from `offset` on, or nullptr
std::uint8_t* window(const GMBuffer& b, double offset, double bytes, bool writes)
{
    if (!b.data())
    {
        fail(InvalidArgument, "the buffer doesn't exist");
        return nullptr;
    }
    if (!(offset >= 0) || !(bytes >= 0) || offset + bytes > static_cast<double>(b.length()))
    {
        fail(BufferTooSmall, "the buffer is too small: " + std::to_string(static_cast<long long>(b.length())) + " bytes, " + std::to_string(static_cast<long long>(offset + bytes)) + " are needed");
        return nullptr;
    }
    std::uint8_t* p = static_cast<std::uint8_t*>(b.data()) + static_cast<std::size_t>(offset);
    if (!writes)
        webReading(p, static_cast<std::size_t>(bytes));
    return p;
}

double result(std::vector<std::uint8_t>&& data)
{
    gResult = std::move(data);
    return static_cast<double>(gResult.size());
}

// units -> the points or cells in them
Rect points(const Terrain& t, double x1, double y1, double x2, double y2)
{
    auto low = [&](double v) { return static_cast<int>(std::ceil(std::min(1e9, std::max(-1e9, v / t.cell)))); };
    auto high = [&](double v) { return static_cast<int>(std::floor(std::min(1e9, std::max(-1e9, v / t.cell)))); };
    return Rect{low(std::min(x1, x2)), low(std::min(y1, y2)), high(std::max(x1, x2)), high(std::max(y1, y2))}.clipped(0, 0, t.W, t.H);
}

struct Stroking // one step of undo, unless the game has begun one
{
    Terrain& t;
    explicit Stroking(Terrain& terrain) : t(terrain) { t.strokeBegin(); }
    ~Stroking() { t.strokeEnd(); }
    Stroking(const Stroking&) = delete;
    Stroking& operator=(const Stroking&) = delete;
};

bool brush(double x, double y, double radius, double hardness, Brush& b)
{
    b.x = x;
    b.y = y;
    b.radius = radius;
    b.hardness = std::min(1.0, std::max(0.0, hardness));
    return realNumbers(x, y, radius, hardness) && need(radius > 0, "the radius must be above 0");
}

double unitOf(double v) { return std::min(1.0, std::max(0.0, v)); }

gm_structs::TerrainPoint pointOf(const Spot& s, bool hit)
{
    gm_structs::TerrainPoint p{};
    p.hit = hit;
    p.x = s.x;
    p.y = s.y;
    p.z = s.z;
    p.normal_x = p.face_x = s.nx;
    p.normal_y = p.face_y = s.ny;
    p.normal_z = p.face_z = s.nz;
    p.slope = s.slope;
    p.layer = s.layer;
    p.hole = s.hole;
    p.level = s.level;
    return p;
}

#if !defined(__EMSCRIPTEN__)
bool inSaveArea(const std::string& name) { return !gSaveArea.empty() && !gm::files::HasFileLookup() && !name.empty() && name[0] != '/'; }
std::string smallLetters(std::string name)
{
    for (char& c : name)
        c = c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c;
    return name;
}
std::string readable(const std::string& name)
{
    if (inSaveArea(name))
    {
#if defined(__APPLE__)
        // iOS: included files are in the app, in "games" beside the program, with small letters. The simulator doesn't care, an iPhone does
        if (::access((gSaveArea + name).c_str(), R_OK) != 0)
        {
            char program[4096];
            std::uint32_t size = sizeof program;
            if (_NSGetExecutablePath(program, &size) == 0)
            {
                std::string folder = program;
                folder = folder.substr(0, folder.rfind('/') + 1) + "games/";
                for (const std::string& path : {folder + name, folder + smallLetters(name)})
                    if (::access(path.c_str(), R_OK) == 0)
                        return path;
            }
        }
#endif
        return gSaveArea + name;
    }
    std::string path = gm::files::ResolveReadPath(name.c_str());
#if defined(__linux__) && !defined(__ANDROID__)
    if (path.empty()) // included files have small letters there
        path = gm::files::ResolveReadPath(smallLetters(name).c_str());
#endif
    return path.empty() ? name : path;
}
std::string writable(const std::string& name)
{
    std::string path = inSaveArea(name) ? gSaveArea + name : gm::files::ResolveWritePath(name.c_str());
    return path.empty() ? name : path;
}
#endif

double opened(const std::shared_ptr<Source>& s, const std::string& error, bool stream)
{
    if (!s)
    {
        fail(error.rfind("can't open", 0) == 0 ? NotFound : InvalidData, error);
        return 0;
    }
    std::unique_ptr<Terrain> t = terrainFor(s);
    t->memoryLimit = 256u << 20;
    t->boundLow = s->head.low;
    t->boundHigh = s->head.high;
    if (!stream)
    {
        if (loadAll(*t) != Ok)
            return 0;
        t->source.reset(); // it is all here: edits can go anywhere and the file can be written again
    }
    return add(std::move(t));
}

Window* texture(Terrain* t, int n)
{
    if (!t)
        return nullptr;
    if (n >= 0 && n < static_cast<int>(t->windows.size()) && t->windows[static_cast<std::size_t>(n)])
        return t->windows[static_cast<std::size_t>(n)].get();
    fail(InvalidHandle, "this terrain has no texture with that number");
    return nullptr;
}

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------

std::string terrain_get_version() { return "GMTerrain 1.0.0"; }
std::int32_t terrain_last_error_code() { return lastError().code; }
std::string terrain_last_error() { return lastError().code == Ok ? std::string() : lastError().text; }
void terrain_set_threads(bool enable) { setThreads(enable); }
std::int32_t terrain_get_threads() { return threadCount(); }
void __terrain_set_save_area(std::string_view path) { gSaveArea = std::string(path); }

void terrain_destroy_all()
{
    gAll.clear();
    waitAllTasks();
    gResult = {};
}

double terrain_result_size() { return static_cast<double>(gResult.size()); }

double terrain_result_read(GMBuffer buffer, double offset)
{
    fine();
    std::uint8_t* p = window(buffer, offset, static_cast<double>(gResult.size()), true);
    if (!p)
        return code();
    std::memcpy(p, gResult.data(), gResult.size());
    webWritten(p, gResult.size());
    return static_cast<double>(gResult.size());
}

void terrain_result_clear() { gResult = {}; }

// ---------------------------------------------------------------------------------------------------------------------
// Maps
// ---------------------------------------------------------------------------------------------------------------------

double terrain_create(std::int32_t cells_x, std::int32_t cells_y, double cell_size, std::int32_t layers, std::int32_t tile)
{
    fine();
    if (tile == 0)
        tile = 64;
    if (!need(tile == 32 || tile == 64 || tile == 128, "tile must be 32, 64 or 128 (or 0 = 64)") || !need(cells_x >= tile && cells_y >= tile && cells_x <= kMaxCells && cells_y <= kMaxCells, "the map must be between one tile and 65536 cells on each side")
        || !need(cells_x % tile == 0 && cells_y % tile == 0, "cells_x and cells_y must be multiples of tile") || !need(layers >= 1 && layers <= kMaxLayers, "layers must be between 1 and 8")
        || !realNumbers(cell_size) || !need(cell_size > 0, "cell_size must be above 0"))
        return 0;
    auto t = std::make_unique<Terrain>(cells_x, cells_y, tile, layers, cell_size);
    const double bytes = static_cast<double>(t->allTiles()) * static_cast<double>(t->tileBytes());
    if (bytes > (sizeof(void*) == 8 ? 8e9 : 1.2e9))
    {
        fail(OutOfMemory, "this map would need " + std::to_string(static_cast<int>(bytes / 1048576)) + " MB: make it in parts, save them and stream it, or use fewer layers");
        return 0;
    }
    t->createAll();
    return add(std::move(t));
}

std::int32_t terrain_destroy(double terrain)
{
    if (entity(terrain))
        gAll.erase(terrain);
    return code();
}

bool terrain_exists(double terrain) { return gAll.count(terrain) != 0; }

gm_structs::TerrainInfo terrain_get_info(double terrain)
{
    gm_structs::TerrainInfo i{};
    Entity* e = entity(terrain);
    if (!e)
    {
        i.state = InvalidHandle;
        return i;
    }
    if (!e->t)
    {
        i.state = e->coming->state < 0 ? FileError : 0;
        i.streaming = e->stream;
        i.stream_error = e->coming->failure;
        return i;
    }
    Terrain& t = *e->t;
    i.cells_x = t.W;
    i.cells_y = t.H;
    i.cell_size = t.cell;
    i.layers = t.layers;
    i.tile = t.T;
    i.levels = t.levels;
    i.size_x = t.W * t.cell;
    i.size_y = t.H * t.cell;
    i.low = static_cast<double>(t.boundLow);
    i.high = static_cast<double>(t.boundHigh);
    i.state = 1;
    i.streaming = t.source != nullptr;
    i.tiles = t.loadedTiles();
    i.tiles_all = t.allTiles();
    i.loading = static_cast<double>(t.loading.size());
    i.memory = static_cast<double>(t.memory());
    i.meshes = t.view->slots - static_cast<int>(t.view->freeSlots.size());
    i.meshes_waiting = t.view->working;
    i.missing = t.view->missing;
    i.undo_steps = static_cast<double>(t.undoCount(false));
    i.redo_steps = static_cast<double>(t.undoCount(true));
    i.undo_bytes = static_cast<double>(t.undoBytes());
    i.stream_error = t.streamError;
    return i;
}

double terrain_open(std::string_view path, bool stream)
{
    fine();
    const std::string name(path);
    if (!need(!name.empty(), "the file name is empty"))
        return 0;
#if defined(__EMSCRIPTEN__)
    Entity& e = gAll[gNext];
    e.coming = Source::fetch(name);
    e.stream = stream;
    return gNext++;
#else
    std::string error;
    const std::shared_ptr<Source> s = Source::open(readable(name), error);
    return opened(s, error, stream);
#endif
}

double terrain_open_buffer(GMBuffer buffer, double offset, double size, bool stream)
{
    fine();
    const std::uint8_t* p = window(buffer, offset, size, false);
    if (!p)
        return 0;
    std::string error;
    const std::shared_ptr<Source> s = Source::open(std::vector<std::uint8_t>(p, p + static_cast<std::size_t>(size)), error);
    return opened(s, error, stream);
}

bool terrain_is_ready(double terrain)
{
    Entity* e = entity(terrain);
    if (!e)
        return false;
    if (e->t)
        return true;
    if (e->coming->state < 0)
        fail(FileError, e->coming->failure);
    if (e->coming->state <= 0)
        return false;
    std::shared_ptr<Source> s = std::move(e->coming);
    e->t = terrainFor(s);
    e->t->memoryLimit = 256u << 20;
    e->t->boundLow = s->head.low;
    e->t->boundHigh = s->head.high;
    return true;
}

std::int32_t terrain_save(double terrain, std::string_view path, std::int32_t precision)
{
    Terrain* t = get(terrain);
    if (!t || !need(!path.empty(), "the file name is empty") || !need(precision == 0 || precision == 1, "precision must be a TerrainPrecision"))
        return code();
#if defined(__EMSCRIPTEN__)
    return fail(FileError, "a browser has no files: use terrain_save_result and buffer_save");
#else
    return saveFile(*t, writable(std::string(path)), static_cast<HeightFormat>(precision));
#endif
}

double terrain_save_result(double terrain, std::int32_t precision)
{
    Terrain* t = get(terrain);
    if (!t || !need(precision == 0 || precision == 1, "precision must be a TerrainPrecision"))
        return code();
    std::vector<std::uint8_t> out;
    std::size_t at = 0;
    std::uint64_t bytes = 0;
    const bool good = writeMap(*t, static_cast<HeightFormat>(precision), [&](const void* p, std::size_t n) {
        if (!p)
        {
            at = 0;
            return true;
        }
        if (out.size() < at + n)
            out.resize(at + n);
        std::memcpy(out.data() + at, p, n);
        at += n;
        return true;
    }, bytes);
    return good ? result(std::move(out)) : code();
}

double terrain_changes_save(double terrain)
{
    Terrain* t = get(terrain);
    return t ? result(saveChanges(*t)) : code();
}

std::int32_t terrain_changes_load(double terrain, GMBuffer buffer, double offset, double size)
{
    Terrain* t = get(terrain);
    const std::uint8_t* p = t ? window(buffer, offset, size, false) : nullptr;
    return p ? loadChanges(*t, p, static_cast<std::size_t>(size)) : code();
}

std::int32_t terrain_mark_saved(double terrain)
{
    if (Terrain* t = get(terrain))
    {
        if (t->source)
            return fail(InvalidArgument, "a streamed map has to keep its changes: save it with terrain_save over its own file");
        t->markSaved();
    }
    return code();
}

double terrain_checksum(double terrain)
{
    Terrain* t = get(terrain);
    return t ? static_cast<double>(t->checksum()) : 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Every frame
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t terrain_update(double terrain, double milliseconds)
{
    pumpTasks(std::isfinite(milliseconds) ? std::min(1000.0, std::max(0.0, milliseconds)) : 2); // also brings maps that are on their way
    if (!terrain_is_ready(terrain))
        return code();
    Entity& e = gAll[terrain];
    Terrain& t = *e.t;
    t.frame++;
    t.finishLoads();
    if (!e.stream && t.source) // HTML5: a map that was to be loaded as a whole
    {
        bool all = true;
        for (int l = t.levels - 1; l >= 0; l--)
            for (int j = 0; j < t.tilesY(l); j++)
                for (int i = 0; i < t.tilesX(l); i++)
                    all = t.request(l, i, j, false) && all;
        if (all)
            t.source.reset();
    }
    t.evict();
    return Ok;
}

std::int32_t terrain_keep(double terrain, double x, double y, double radius)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x, y, radius) || !need(radius >= 0, "the radius must not be below 0"))
        return code();
    int missing = 0;
    radius += t->cell; // terrain_is_loaded and the normals at the edge look one cell further
    const double s = t->T * t->cell;
    auto number = [&](double v, int most) { return static_cast<int>(std::min<double>(most, std::max(0.0, std::floor(v / s)))); };
    for (int j = number(y - radius, t->tilesY(0) - 1); j <= number(y + radius, t->tilesY(0) - 1); j++)
        for (int i = number(x - radius, t->tilesX(0) - 1); i <= number(x + radius, t->tilesX(0) - 1); i++)
            missing += t->request(0, i, j, true) ? 0 : 1;
    return missing;
}

std::int32_t terrain_load_all(double terrain)
{
    Terrain* t = get(terrain);
    if (!t)
        return code();
#if defined(__EMSCRIPTEN__)
    if (t->source && !t->source->whole())
        return fail(NotLoaded, "a browser can't wait for the network: open the map with stream = false, or use terrain_keep");
#endif
    t->memoryLimit = 0; // or they would go away again
    return loadAll(*t);
}

bool terrain_is_loaded(double terrain, double x1, double y1, double x2, double y2)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x1, y1, x2, y2))
        return false;
    const Rect r = points(*t, x1 - t->cell, y1 - t->cell, x2 + t->cell, y2 + t->cell);
    return r.empty() || t->loaded(r);
}

std::int32_t terrain_set_memory_limit(double terrain, double megabytes)
{
    Terrain* t = get(terrain);
    if (t && need(megabytes >= 0, "the limit must not be below 0"))
        t->memoryLimit = static_cast<std::size_t>(std::min(megabytes, 4000.0) * 1048576);
    return code();
}

// ---------------------------------------------------------------------------------------------------------------------
// Questions
// ---------------------------------------------------------------------------------------------------------------------

double terrain_get_height(double terrain, double x, double y)
{
    Terrain* t = get(terrain);
    double z = 0;
    if (t && realNumbers(x, y) && heightAt(*t, std::min(std::max(x, 0.0), t->W * t->cell), std::min(std::max(y, 0.0), t->H * t->cell), z) < 0)
        fail(NotLoaded, "nothing of the map is loaded yet: call terrain_update every frame");
    return z;
}

double terrain_get_slope(double terrain, double x, double y)
{
    Terrain* t = get(terrain);
    double a = 0, b = 0;
    if (!t || !realNumbers(x, y) || slopeAt(*t, std::min(std::max(x, 0.0), t->W * t->cell), std::min(std::max(y, 0.0), t->H * t->cell), a, b) < 0)
        return 0;
    return det_atan2(std::sqrt(a * a + b * b), 1) * (180 / kPi);
}

double terrain_get_weight(double terrain, double x, double y, std::int32_t layer)
{
    Terrain* t = get(terrain);
    Spot s;
    if (!t || !realNumbers(x, y) || !need(layer >= 0 && layer < t->layers, "the map has no such layer"))
        return 0;
    spotAt(*t, x, y, s);
    return s.weights[layer];
}

bool terrain_is_hole(double terrain, double x, double y)
{
    Terrain* t = get(terrain);
    Spot s;
    return t && realNumbers(x, y) && spotAt(*t, x, y, s) && s.hole;
}

gm_structs::TerrainPoint terrain_sample(double terrain, double x, double y)
{
    Terrain* t = get(terrain);
    Spot s;
    s.x = x;
    s.y = y;
    const bool hit = t && realNumbers(x, y) && spotAt(*t, x, y, s);
    return pointOf(s, hit);
}

std::int32_t terrain_get_heights(double terrain, GMBuffer buffer, double offset, std::int32_t count, std::int32_t stride)
{
    Terrain* t = get(terrain);
    if (!t || !need(count >= 0, "count must not be below 0") || !need(stride >= 12, "stride must be at least 12: x, y and z as f32"))
        return code();
    if (count == 0)
        return Ok;
    const std::size_t bytes = static_cast<std::size_t>(count - 1) * static_cast<std::size_t>(stride) + 12;
    std::uint8_t* p = window(buffer, offset, static_cast<double>(bytes), false);
    if (!p)
        return code();
    for (std::int32_t k = 0; k < count; k++)
    {
        std::uint8_t* at = p + static_cast<std::size_t>(k) * static_cast<std::size_t>(stride);
        const double x = static_cast<double>(gmterrain::get<float>(at)), y = static_cast<double>(gmterrain::get<float>(at + 4));
        double z = 0;
        if (std::isfinite(x) && std::isfinite(y))
            heightAt(*t, std::min(std::max(x, 0.0), t->W * t->cell), std::min(std::max(y, 0.0), t->H * t->cell), z);
        put(at + 8, static_cast<float>(z));
    }
    webWritten(p, bytes);
    return Ok;
}

static bool castRay(double terrain, double x, double y, double z, double dx, double dy, double dz, double distance, Hit& h)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x, y, z, dx, dy, dz) || !need(distance >= 0, "the distance must not be below 0"))
        return false;
    const double len = std::sqrt(dx * dx + dy * dy + dz * dz);
    if (!need(len > 0, "the direction has no length"))
        return false;
    return rayCast(*t, {x, y, z, dx / len, dy / len, dz / len, std::min(distance, 1e15)}, h);
}

gm_structs::TerrainPoint terrain_raycast(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance)
{
    Hit h;
    if (!castRay(terrain, x, y, z, dir_x, dir_y, dir_z, distance, h))
        return pointOf(Spot(), false);
    gm_structs::TerrainPoint p = pointOf(h, true);
    p.distance = h.distance;
    p.face_x = h.fx;
    p.face_y = h.fy;
    p.face_z = h.fz;
    p.below = h.below;
    return p;
}

double terrain_raycast_distance(double terrain, double x, double y, double z, double dir_x, double dir_y, double dir_z, double distance)
{
    Hit h;
    return castRay(terrain, x, y, z, dir_x, dir_y, dir_z, distance, h) ? h.distance : -1;
}

// ---------------------------------------------------------------------------------------------------------------------
// Brushes
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t terrain_raise(double terrain, double x, double y, double radius, double hardness, double amount)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !realNumbers(amount))
        return code();
    const Stroking s(*t);
    return raise(*t, b, amount);
}

std::int32_t terrain_flatten(double terrain, double x, double y, double radius, double hardness, double height, double strength)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !realNumbers(height, strength))
        return code();
    const Stroking s(*t);
    return flatten(*t, b, height, unitOf(strength));
}

std::int32_t terrain_smooth(double terrain, double x, double y, double radius, double hardness, double strength)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !realNumbers(strength))
        return code();
    const Stroking s(*t);
    return smoothen(*t, b, unitOf(strength));
}

std::int32_t terrain_roughen(double terrain, double x, double y, double radius, double hardness, double amount, double size, std::int32_t seed)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !realNumbers(amount, size) || !need(size > 0, "size must be above 0"))
        return code();
    const Stroking s(*t);
    return roughen(*t, b, amount, size, static_cast<std::uint32_t>(seed));
}

std::int32_t terrain_paint(double terrain, double x, double y, double radius, double hardness, std::int32_t layer, double strength)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !realNumbers(strength) || !need(layer >= 0 && layer < t->layers, "the map has no such layer"))
        return code();
    const Stroking s(*t);
    return paint(*t, b, layer, unitOf(strength));
}

std::int32_t terrain_dig(double terrain, double x, double y, double radius, bool make)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, 1, b))
        return code();
    const Stroking s(*t);
    return dig(*t, b, make);
}

std::int32_t terrain_stamp(double terrain, GMBuffer buffer, double offset, std::int32_t width, std::int32_t height, double x, double y, double size_x, double size_y, double angle, double amount, std::int32_t mode)
{
    Terrain* t = get(terrain);
    if (!t || !need(width >= 2 && height >= 2, "a stamp has at least 2 x 2 numbers") || !realNumbers(x, y, size_x, size_y, angle, amount) || !need(size_x > 0 && size_y > 0, "the size must be above 0")
        || !need(mode >= 0 && mode <= 3, "mode must be a TerrainStamp"))
        return code();
    const std::size_t n = static_cast<std::size_t>(width) * static_cast<std::size_t>(height);
    const std::uint8_t* p = window(buffer, offset, static_cast<double>(n) * 4, false);
    if (!p)
        return code();
    std::vector<float> shape(n);
    std::memcpy(shape.data(), p, n * 4);
    for (const float v : shape)
        if (!std::isfinite(v))
            return fail(InvalidData, "the stamp contains values that are not numbers");
    const Stroking s(*t);
    return stamp(*t, shape.data(), width, height, x, y, size_x, size_y, angle, amount, static_cast<StampMode>(mode));
}

std::int32_t terrain_rain(double terrain, double x, double y, double radius, double hardness, std::int32_t drops, std::int32_t seed)
{
    Terrain* t = get(terrain);
    Brush b;
    if (!t || !brush(x, y, radius, hardness, b) || !need(drops >= 0, "drops must not be below 0"))
        return code();
    Erosion e;
    e.drops = drops;
    e.seed = static_cast<std::uint32_t>(seed);
    const Stroking s(*t);
    return erode(*t, b.points(*t), e, &b);
}

std::int32_t terrain_erode(double terrain, double x1, double y1, double x2, double y2, const gm_structs::TerrainErosion& options)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x1, y1, x2, y2))
        return code();
    const Rect r = points(*t, x1, y1, x2, y2);
    Erosion e;
    e.drops = options.drops.value_or(r.empty() ? 0 : static_cast<int>(static_cast<double>(r.w()) * r.h() / 5));
    e.life = options.life.value_or(e.life);
    e.inertia = options.inertia.value_or(e.inertia);
    e.capacity = options.capacity.value_or(e.capacity);
    e.erode = options.erode.value_or(e.erode);
    e.deposit = options.deposit.value_or(e.deposit);
    e.evaporate = options.evaporate.value_or(e.evaporate);
    e.radius = options.radius.value_or(e.radius);
    e.seed = static_cast<std::uint32_t>(options.seed.value_or(1));
    auto part = [](double v) { return v >= 0 && v <= 1; };
    if (!need(e.drops >= 0 && e.life >= 1 && e.life <= 1000, "drops must not be below 0, and life between 1 and 1000") || !need(part(e.inertia) && part(e.erode) && part(e.deposit) && part(e.evaporate), "inertia, erode, deposit and evaporate go from 0 to 1")
        || !need(e.capacity >= 0 && e.capacity <= 1000, "capacity must be between 0 and 1000") || !need(e.radius >= 0 && e.radius <= 8, "radius must be between 0 and 8"))
        return code();
    const Stroking s(*t);
    return erode(*t, r, e, nullptr);
}

gm_structs::TerrainArea terrain_take_changes(double terrain)
{
    gm_structs::TerrainArea a{};
    Terrain* t = get(terrain);
    if (!t || t->lastChange.empty())
        return a;
    a.any = true;
    a.x1 = t->lastChange.x0 * t->cell;
    a.y1 = t->lastChange.y0 * t->cell;
    a.x2 = t->lastChange.x1 * t->cell;
    a.y2 = t->lastChange.y1 * t->cell;
    t->lastChange = Rect();
    return a;
}

std::int32_t terrain_undo_begin(double terrain)
{
    if (Terrain* t = get(terrain))
        t->strokeBegin();
    return code();
}

std::int32_t terrain_undo_end(double terrain)
{
    if (Terrain* t = get(terrain))
        t->strokeEnd();
    return code();
}

static bool step(double terrain, bool redo)
{
    Terrain* t = get(terrain);
    if (!t || !need(t->strokeDepth == 0, "end the stroke first (terrain_undo_end)"))
        return false;
    return t->undo(redo);
}
bool terrain_undo(double terrain) { return step(terrain, false); }
bool terrain_redo(double terrain) { return step(terrain, true); }

std::int32_t terrain_undo_clear(double terrain)
{
    if (Terrain* t = get(terrain))
        t->clearUndo();
    return code();
}

std::int32_t terrain_undo_limit(double terrain, double megabytes)
{
    Terrain* t = get(terrain);
    if (t && need(megabytes >= 0, "the limit must not be below 0"))
    {
        t->undoLimit = static_cast<std::size_t>(std::min(megabytes, 4000.0) * 1048576);
        t->trimUndo();
    }
    return code();
}

// ---------------------------------------------------------------------------------------------------------------------
// Height maps and other data
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t terrain_import(double terrain, GMBuffer buffer, double offset, std::int32_t format, std::int32_t width, std::int32_t height, double low, double high)
{
    Terrain* t = get(terrain);
    if (!t || !need(format >= 0 && format <= 4, "format must be a TerrainFormat") || !need(width >= 1 && height >= 1, "width and height must be above 0") || !realNumbers(low, high))
        return code();
    const std::uint8_t* p = window(buffer, offset, static_cast<double>(width) * height * static_cast<double>(valueBytes(format)), false);
    if (!p)
        return code();
    const Stroking s(*t);
    return importHeights(*t, p, static_cast<ValueFormat>(format), width, height, low, high, {0, 0, t->W, t->H});
}

std::int32_t terrain_import_png(double terrain, GMBuffer buffer, double offset, double size, double low, double high)
{
    Terrain* t = get(terrain);
    const std::uint8_t* p = t && realNumbers(low, high) ? window(buffer, offset, size, false) : nullptr;
    if (!p)
        return code();
    Grey g;
    std::string error;
    if (!decodePng(p, static_cast<std::size_t>(size), g, error))
        return fail(InvalidData, error);
    const Stroking s(*t);
    return importHeights(*t, reinterpret_cast<const std::uint8_t*>(g.values.data()), ValueU16, g.width, g.height, low, g.bits == 8 ? low + (high - low) * 257 : high, {0, 0, t->W, t->H});
}

gm_structs::TerrainPng terrain_png_get_info(GMBuffer buffer, double offset, double size)
{
    fine();
    gm_structs::TerrainPng i{};
    const std::uint8_t* p = window(buffer, offset, size, false);
    if (!p)
        return i;
    if (size < 33 || std::memcmp(p, "\x89PNG\r\n\x1a\n", 8) != 0)
    {
        fail(InvalidData, "this is not a PNG image");
        return i;
    }
    auto big = [p](int at) { return static_cast<double>(static_cast<std::uint32_t>(p[at]) << 24 | static_cast<std::uint32_t>(p[at + 1]) << 16 | static_cast<std::uint32_t>(p[at + 2]) << 8 | p[at + 3]); };
    i.ok = true;
    i.width = big(16);
    i.height = big(20);
    i.bits = p[24];
    return i;
}

double terrain_export_png(double terrain, double low, double high)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(low, high) || !need(high > low, "high must be above low"))
        return code();
    const Rect all = {0, 0, t->W, t->H};
    if (!t->loaded(all))
        return fail(NotLoaded, "load the whole map first (terrain_load_all)");
    std::vector<float> row(static_cast<std::size_t>(t->W + 1));
    std::vector<std::uint16_t> v(row.size() * static_cast<std::size_t>(t->H + 1));
    for (int y = 0; y <= t->H; y++)
    {
        t->readHeights({0, y, t->W, y}, row.data());
        for (std::size_t x = 0; x < row.size(); x++)
            v[static_cast<std::size_t>(y) * row.size() + x] = static_cast<std::uint16_t>(unitOf((static_cast<double>(row[x]) - low) / (high - low)) * 65535 + 0.5);
    }
    return result(encodePng(v.data(), t->W + 1, t->H + 1));
}

// A rectangle of points (or cells) and its place in the buffer. nullptr = something is wrong
static std::uint8_t* area(Terrain* t, int x, int y, int w, int h, bool cells, int each, const GMBuffer& b, double offset, bool writes, Rect& r)
{
    const int more = cells ? 0 : 1;
    if (!t || !need(w >= 1 && h >= 1 && x >= 0 && y >= 0 && x <= t->W + more - w && y <= t->H + more - h, "the rectangle reaches beyond the map"))
        return nullptr;
    r = {x, y, x + w - 1, y + h - 1};
    if (!t->loaded(r))
    {
        fail(NotLoaded, "this part of the map is not loaded yet");
        return nullptr;
    }
    return window(b, offset, static_cast<double>(w) * h * each, writes);
}

std::int32_t terrain_read_heights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    std::uint8_t* p = area(t, point_x, point_y, width, height, false, 4, buffer, offset, true, r);
    if (!p)
        return code();
    std::vector<float> z(static_cast<std::size_t>(width) * static_cast<std::size_t>(height)); // the buffer may not be aligned
    t->readHeights(r, z.data());
    std::memcpy(p, z.data(), z.size() * 4);
    webWritten(p, z.size() * 4);
    return Ok;
}

std::int32_t terrain_write_heights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    const std::uint8_t* p = area(t, point_x, point_y, width, height, false, 4, buffer, offset, false, r);
    if (!p)
        return code();
    std::vector<float> z(static_cast<std::size_t>(width) * static_cast<std::size_t>(height));
    std::memcpy(z.data(), p, z.size() * 4);
    for (const float v : z)
        if (!std::isfinite(v))
            return fail(InvalidData, "the heights contain values that are not numbers");
    const Stroking s(*t);
    t->writeHeights(r, z.data(), true);
    return Ok;
}

std::int32_t terrain_read_weights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    std::uint8_t* p = area(t, point_x, point_y, width, height, false, t ? t->layers : 1, buffer, offset, true, r);
    if (!p)
        return code();
    t->readWeights(r, p);
    webWritten(p, static_cast<std::size_t>(width) * static_cast<std::size_t>(height) * static_cast<std::size_t>(t->layers));
    return Ok;
}

std::int32_t terrain_write_weights(double terrain, std::int32_t point_x, std::int32_t point_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    const std::uint8_t* p = area(t, point_x, point_y, width, height, false, t ? t->layers : 1, buffer, offset, false, r);
    if (!p)
        return code();
    const std::size_t L = static_cast<std::size_t>(t->layers);
    std::vector<std::uint8_t> w(p, p + static_cast<std::size_t>(width) * static_cast<std::size_t>(height) * L);
    for (std::size_t k = 0; k < w.size(); k += L)
    {
        int sum = 0, given = 0, seen = 0;
        for (std::size_t l = 0; l < L; l++)
            sum += w[k + l];
        if (sum == 255)
            continue;
        if (sum == 0)
        {
            w[k] = 255;
            continue;
        }
        for (std::size_t l = 0; l < L; l++)
        {
            seen += w[k + l];
            const int part = seen * 255 / sum;
            w[k + l] = static_cast<std::uint8_t>(part - given);
            given = part;
        }
    }
    const Stroking s(*t);
    t->writeWeights(r, w.data(), true);
    return Ok;
}

std::int32_t terrain_read_holes(double terrain, std::int32_t cell_x, std::int32_t cell_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    std::uint8_t* p = area(t, cell_x, cell_y, width, height, true, 1, buffer, offset, true, r);
    if (!p)
        return code();
    t->readHoles(r, p);
    webWritten(p, static_cast<std::size_t>(width) * static_cast<std::size_t>(height));
    return Ok;
}

std::int32_t terrain_write_holes(double terrain, std::int32_t cell_x, std::int32_t cell_y, std::int32_t width, std::int32_t height, GMBuffer buffer, double offset)
{
    Rect r;
    Terrain* t = get(terrain);
    const std::uint8_t* p = area(t, cell_x, cell_y, width, height, true, 1, buffer, offset, false, r);
    if (!p)
        return code();
    const Stroking s(*t);
    t->writeHoles(r, p, true);
    return Ok;
}

std::int32_t terrain_rule_add(double terrain, std::int32_t layer, const gm_structs::TerrainRule& o)
{
    Terrain* t = get(terrain);
    if (!t || !need(layer >= 1 && layer < t->layers, "rules paint layers from 1 up (layer 0 is below all of them), and the map must have that layer"))
        return code();
    Rule u{};
    u.layer = layer;
    u.lowZ = o.low.value_or(-1e30);
    u.highZ = o.high.value_or(1e30);
    u.fadeZ = o.fade.value_or(0);
    u.lowSlope = o.slope_low.value_or(0);
    u.highSlope = o.slope_high.value_or(90);
    u.fadeSlope = o.slope_fade.value_or(0);
    u.wobble = o.wobble.value_or(0);
    u.wobbleSize = o.wobble_size.value_or(50);
    u.strength = unitOf(o.strength.value_or(1));
    u.seed = static_cast<std::uint32_t>(o.seed.value_or(layer));
    if (!realNumbers(u.lowZ, u.highZ, u.fadeZ, u.lowSlope, u.highSlope, u.fadeSlope, u.wobble, u.wobbleSize) || !need(u.wobbleSize > 0, "wobble_size must be above 0"))
        return code();
    if (u.lowSlope <= 0)
        u.lowSlope = -1e30; // flat land is inside, not on the soft edge
    if (u.highSlope >= 90)
        u.highSlope = 1e30;
    t->rules.push_back(u);
    return Ok;
}

std::int32_t terrain_rules_clear(double terrain)
{
    if (Terrain* t = get(terrain))
        t->rules.clear();
    return code();
}

std::int32_t terrain_rules_apply(double terrain, double x1, double y1, double x2, double y2)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x1, y1, x2, y2))
        return code();
    const Stroking s(*t);
    return applyRules(*t, points(*t, x1, y1, x2, y2));
}

// ---------------------------------------------------------------------------------------------------------------------
// Things on the land, and meshes
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t terrain_scatter(double terrain, double x1, double y1, double x2, double y2, const gm_structs::TerrainScatter& o)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x1, y1, x2, y2))
        return code();
    Scatter s;
    s.spacing = o.spacing.value_or(4);
    s.jitter = unitOf(o.jitter.value_or(1));
    s.density = o.density.value_or(1);
    s.lowZ = o.low.value_or(-1e30);
    s.highZ = o.high.value_or(1e30);
    s.lowSlope = o.slope_low.value_or(0);
    s.highSlope = o.slope_high.value_or(90);
    s.layer = o.layer.value_or(-1);
    s.least = o.weight.value_or(0.5);
    s.lowScale = o.scale_low.value_or(1);
    s.highScale = o.scale_high.value_or(std::max(1.0, s.lowScale));
    s.clump = unitOf(o.clump.value_or(0));
    s.clumpSize = o.clump_size.value_or(60);
    s.sink = o.sink.value_or(0);
    s.seed = static_cast<std::uint32_t>(o.seed.value_or(1));
    if (!realNumbers(s.spacing, s.density, s.lowZ, s.highZ, s.lowSlope, s.highSlope, s.least, s.lowScale, s.highScale, s.clumpSize, s.sink) || !need(s.spacing > 0 && s.clumpSize > 0, "spacing and clump_size must be above 0")
        || !need(s.layer < t->layers, "the map has no such layer"))
        return code();
    if (!need((std::min(std::max(x1, x2), t->W * t->cell) - std::max(std::min(x1, x2), 0.0)) / s.spacing * ((std::min(std::max(y1, y2), t->H * t->cell) - std::max(std::min(y1, y2), 0.0)) / s.spacing) < 5e7, "more than 50 million places: take a smaller area or more spacing"))
        return code();
    std::vector<Thing> things;
    if (!scatter(*t, std::min(x1, x2), std::min(y1, y2), std::max(x1, x2), std::max(y1, y2), s, 1u << 26, things))
        return fail(NotLoaded, "this part of the map is not loaded yet (terrain_keep loads it)");
    const std::uint8_t* p = reinterpret_cast<const std::uint8_t*>(things.data());
    result(std::vector<std::uint8_t>(p, p + things.size() * sizeof(Thing)));
    return static_cast<std::int32_t>(things.size());
}

std::int32_t terrain_bake(GMBuffer model, double model_offset, std::int32_t vertices, std::int32_t stride, bool normals, GMBuffer places, double places_offset, std::int32_t count, double lean)
{
    fine();
    if (!need(vertices >= 0 && count >= 0, "vertices and count must not be below 0") || !need(stride >= (normals ? 24 : 12), "stride is too small: 12 bytes for a position, 24 with a normal") || !realNumbers(lean))
        return code();
    const double bytes = static_cast<double>(vertices) * stride;
    if (!need(bytes * count <= 2e9, "the result would be larger than 2 GB"))
        return code();
    const std::uint8_t* m = window(model, model_offset, bytes, false);
    const std::uint8_t* h = m ? window(places, places_offset, static_cast<double>(count) * static_cast<double>(sizeof(Thing)), false) : nullptr;
    if (!h)
        return code();
    std::vector<std::uint8_t> out;
    bake(m, static_cast<std::size_t>(vertices), static_cast<std::size_t>(stride), normals, h, static_cast<std::size_t>(count), unitOf(lean), out);
    result(std::move(out));
    return vertices * count;
}

std::int32_t terrain_mesh_build(double terrain, double x1, double y1, double x2, double y2, std::int32_t step, std::int32_t parts)
{
    Terrain* t = get(terrain);
    if (!t || !realNumbers(x1, y1, x2, y2) || !need(step >= 1 && step <= 4096, "step must be between 1 and 4096"))
        return code();
    // whole big cells, so that areas side by side fit together
    Rect r = points(*t, std::min(x1, x2), std::min(y1, y2), std::max(x1, x2), std::max(y1, y2));
    r = {r.x0 / step * step, r.y0 / step * step, std::min(t->W / step, (r.x1 + step - 1) / step) * step - 1, std::min(t->H / step, (r.y1 + step - 1) / step) * step - 1};
    gResult.clear();
    if (r.empty())
        return 0;
    if (!t->loaded({r.x0, r.y0, r.x1 + 1, r.y1 + 1}))
        return fail(NotLoaded, "this part of the map is not loaded yet (terrain_keep loads it)");
    return landMesh(*t, r, step, parts, gResult);
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t terrain_lod_set_range(double terrain, double cells)
{
    Terrain* t = get(terrain);
    if (t && realNumbers(cells))
        t->view->range = std::max(0.0, cells);
    return code();
}

std::int32_t terrain_lod_select(double terrain, double x, double y, double z, GMBuffer buffer, bool wait)
{
    Terrain* t = get(terrain);
    std::uint8_t* p = t && realNumbers(x, y, z) ? window(buffer, 0, 128, false) : nullptr;
    if (!p)
        return code();
    double m[32];
    for (int k = 0; k < 32; k++)
        m[k] = static_cast<double>(gmterrain::get<float>(p + k * 4));
    Camera c;
    c.x = x;
    c.y = y;
    c.z = z;
    c.look(m, m + 16);
    if (wait)
        t->finishLoads();
    std::vector<Draw> draws;
    t->view->select(*t, c, wait, draws);
    const std::size_t bytes = 144 + draws.size() * sizeof(Draw);
    if (!window(buffer, 128, static_cast<double>(bytes), true))
        return code();
    put(p + 128, static_cast<std::int32_t>(draws.size()));
    put(p + 132, static_cast<std::int32_t>(t->levels));
    put(p + 136, static_cast<float>(t->view->lastHeight));
    put(p + 140, static_cast<std::int32_t>(t->view->missing));
    for (int l = 0; l < 16; l++)
    {
        // the last level keeps its shape to the end of the world. A little inside the limits, so that rounding in the shader does no harm
        const bool last = l >= t->levels - 1;
        put(p + 144 + l * 8, static_cast<float>(last ? 2e9 : t->view->levelRange(*t, l) * 0.999));
        put(p + 148 + l * 8, static_cast<float>(last ? 1e9 : t->view->morphStart(*t, l) * 1.001));
    }
    std::memcpy(p + 272, draws.data(), draws.size() * sizeof(Draw));
    webWritten(p + 128, bytes);
    return static_cast<std::int32_t>(draws.size());
}

bool terrain_lod_take(double terrain, GMBuffer buffer)
{
    Terrain* t = get(terrain);
    if (!t || t->view->uploads.empty())
        return false;
    const View::Upload& u = t->view->uploads.back();
    const std::size_t bytes = 16 + u.data.v.size() * sizeof(MeshVertex);
    std::uint8_t* p = window(buffer, 0, static_cast<double>(bytes), true);
    if (!p)
        return false;
    put(p, static_cast<std::int32_t>(u.slot));
    put(p + 4, static_cast<std::int32_t>(u.data.v.size()));
    put(p + 8, std::int32_t(0));
    put(p + 12, std::int32_t(0));
    std::memcpy(p + 16, u.data.v.data(), bytes - 16);
    webWritten(p, bytes);
    t->view->uploads.pop_back();
    return true;
}

std::int32_t terrain_lod_take_dropped(double terrain)
{
    Terrain* t = get(terrain);
    if (!t || t->view->dropped.empty())
        return -1;
    const int slot = t->view->dropped.back();
    t->view->dropped.pop_back();
    return slot;
}

double terrain_lod_max_bytes(double terrain)
{
    Terrain* t = get(terrain);
    // quarters of T/2 columns. A hole cuts a strip in two: at worst every second cell is one, then each cell costs 6 vertices instead of 2
    return t ? 16 + static_cast<double>(sizeof(MeshVertex)) * (t->T * (t->T * 3.0 + 4) * 2 / 2 + 8.0 * (3 * t->T + 4)) : 0;
}

std::int32_t terrain_lod_reset(double terrain)
{
    if (Terrain* t = get(terrain))
        t->view->forget();
    return code();
}

std::int32_t terrain_texture_create(double terrain, std::int32_t kind, std::int32_t size, std::int32_t level)
{
    Terrain* t = get(terrain);
    if (!t || !need(kind >= 0 && kind <= 3, "kind must be a TerrainTexture") || !need(level >= 0 && level < t->levels, "the map has no such level")
        || !need(size == 0 || (size >= 128 && size <= 8192 && (size & (size - 1)) == 0), "size must be 0 (the whole map) or a power of two from 128 to 8192")
        || !need(size != 0 || std::max(t->W, t->H) >> level <= 8192, "the map is too large for one texture at this level: use a higher one"))
        return code();
    t->windows.push_back(std::make_unique<Window>(*t, kind, size, level));
    return static_cast<std::int32_t>(t->windows.size()) - 1;
}

std::int32_t terrain_texture_destroy(double terrain, std::int32_t number)
{
    Terrain* t = get(terrain);
    if (texture(t, number))
        t->windows[static_cast<std::size_t>(number)].reset();
    return code();
}

std::int32_t terrain_texture_move(double terrain, std::int32_t number, double x, double y)
{
    Terrain* t = get(terrain);
    Window* w = texture(t, number);
    if (w && realNumbers(x, y))
        w->move(std::min(std::max(x / t->cell, 0.0), static_cast<double>(t->W)), std::min(std::max(y / t->cell, 0.0), static_cast<double>(t->H)));
    return code();
}

gm_structs::TerrainTextureInfo terrain_texture_get_info(double terrain, std::int32_t number)
{
    gm_structs::TerrainTextureInfo i{};
    Terrain* t = get(terrain);
    if (const Window* w = texture(t, number))
    {
        const double point = std::ldexp(t->cell, w->level);
        i.width = w->width;
        i.height = w->height;
        i.level = w->level;
        i.whole = w->whole;
        i.blocks_waiting = w->dirty();
        i.x = w->cx * point;
        i.y = w->cy * point;
        i.radius = std::min(1e9, w->radius() * t->cell);
    }
    return i;
}

std::int32_t terrain_texture_take(double terrain, std::int32_t number, GMBuffer buffer, std::int32_t blocks)
{
    Window* w = texture(get(terrain), number);
    constexpr std::size_t each = kTexBlock * kTexBlock * 4;
    if (!w || !need(blocks >= 1 && blocks <= 1024, "blocks must be between 1 and 1024"))
        return code();
    std::uint8_t* p = window(buffer, 0, static_cast<double>(blocks) * (each + 8), true);
    if (!p)
        return code();
    std::int32_t n = 0;
    std::uint8_t* places = p + static_cast<std::size_t>(blocks) * each;
    for (int x = 0, y = 0, wide = 0, high = 0; n < blocks && w->take(p + static_cast<std::size_t>(n) * each, x, y, wide, high); n++)
    {
        put(places + n * 8, static_cast<std::int32_t>(x));
        put(places + n * 8 + 4, static_cast<std::int32_t>(y));
    }
    webWritten(p, static_cast<std::size_t>(n) * each);
    webWritten(places, static_cast<std::size_t>(n) * 8);
    return n;
}

bool terrain_texture_take_all(double terrain, std::int32_t number, GMBuffer buffer)
{
    Window* w = texture(get(terrain), number);
    const std::size_t bytes = w ? static_cast<std::size_t>(w->width) * static_cast<std::size_t>(w->height) * 4 : 0;
    std::uint8_t* p = w ? window(buffer, 0, static_cast<double>(bytes), true) : nullptr;
    if (!p)
        return false;
    w->takeAll(p);
    webWritten(p, bytes);
    return true;
}

std::int32_t terrain_texture_reset(double terrain, std::int32_t number)
{
    if (Window* w = texture(get(terrain), number))
        w->refresh();
    return code();
}
