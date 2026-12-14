#include "tr_file.h"

#include "tr_web.h"

#include "gmterrain_miniz.h"

#include <map>
#include <unordered_set>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#elif !defined(__EMSCRIPTEN__)
#include <sys/stat.h>
#endif

namespace gmterrain
{
namespace
{

std::size_t square(int n) { return static_cast<std::size_t>(n) * static_cast<std::size_t>(n); }
std::uint32_t bitsOf(float z)
{
    std::uint32_t v;
    std::memcpy(&v, &z, 4);
    return v;
}

#if defined(_WIN32)
std::wstring wide(const std::string& s)
{
    std::wstring w(static_cast<std::size_t>(std::max(1, MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, nullptr, 0))), L'\0');
    MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, w.data(), static_cast<int>(w.size()));
    return w;
}
#endif

std::FILE* openFile(const std::string& path, bool write)
{
#if defined(_WIN32)
    std::FILE* f = nullptr;
    return _wfopen_s(&f, wide(path).c_str(), write ? L"wb" : L"rb") == 0 ? f : nullptr;
#else
    std::FILE* f = std::fopen(path.c_str(), write ? "wb" : "rb");
#if (defined(__linux__) && !defined(__ANDROID__)) || defined(__APPLE__)
    if (!f && !write) // GameMaker gives included files lower-case names on Linux and iOS
    {
        std::string low = path;
        for (std::size_t i = low.rfind('/') == std::string::npos ? 0 : low.rfind('/'); i < low.size(); i++)
            if (low[i] >= 'A' && low[i] <= 'Z')
                low[i] = static_cast<char>(low[i] + 32);
        f = std::fopen(low.c_str(), "rb");
    }
#endif
    return f;
#endif
}

bool seekTo(std::FILE* f, std::uint64_t offset)
{
#if defined(_WIN32)
    return _fseeki64(f, static_cast<long long>(offset), SEEK_SET) == 0;
#elif defined(__ANDROID__) && !defined(__LP64__)
    return std::fseek(f, static_cast<long>(offset), SEEK_SET) == 0; // 32 bit phones before Android 7 have no fseeko64
#else
    return fseeko(f, static_cast<off_t>(offset), SEEK_SET) == 0;
#endif
}

bool replaceFile(const std::string& from, const std::string& to)
{
#if defined(_WIN32)
    return MoveFileExW(wide(from).c_str(), wide(to).c_str(), MOVEFILE_REPLACE_EXISTING) != 0;
#else
    return std::rename(from.c_str(), to.c_str()) == 0;
#endif
}

// The folders a file is in. Those that are there already stay as they are
void makeFolders(const std::string& path)
{
    for (std::size_t i = 1; i < path.size(); i++)
        if (path[i] == '/' || path[i] == '\\')
        {
            const std::string folder = path.substr(0, i);
#if defined(_WIN32)
            CreateDirectoryW(wide(folder).c_str(), nullptr);
#elif !defined(__EMSCRIPTEN__)
            mkdir(folder.c_str(), 0777);
#endif
        }
}

void removeFile(const std::string& path)
{
#if defined(_WIN32)
    DeleteFileW(wide(path).c_str());
#else
    std::remove(path.c_str());
#endif
}

// --- numbers close to their neighbour become small ones, and bytes of one kind stand together: that is what deflate likes

void packFloats(const float* z, std::size_t n, std::vector<std::uint8_t>& raw)
{
    const std::size_t at = raw.size();
    raw.resize(at + n * 4);
    std::uint32_t last = 0;
    for (std::size_t k = 0; k < n; k++)
    {
        const std::uint32_t v = bitsOf(z[k]), d = v - last;
        last = v;
        for (std::size_t b = 0; b < 4; b++)
            raw[at + (3 - b) * n + k] = static_cast<std::uint8_t>(d >> (8 * b));
    }
}
// false: not all of them are numbers
bool unpackFloats(const std::uint8_t* raw, std::size_t n, float* z)
{
    std::uint32_t last = 0;
    bool good = true;
    for (std::size_t k = 0; k < n; k++)
    {
        last += static_cast<std::uint32_t>(raw[k]) << 24 | static_cast<std::uint32_t>(raw[n + k]) << 16 | static_cast<std::uint32_t>(raw[2 * n + k]) << 8 | raw[3 * n + k];
        std::memcpy(z + k, &last, 4);
        good = good && std::isfinite(z[k]);
    }
    return good;
}
void packWeights(const std::uint8_t* w, std::size_t n, std::size_t layers, std::vector<std::uint8_t>& raw) // layer 0 is what the others leave of 255
{
    for (std::size_t l = 1; l < layers; l++)
    {
        std::uint8_t last = 0;
        for (std::size_t k = 0; k < n; k++)
        {
            const std::uint8_t v = w[k * layers + l];
            raw.push_back(static_cast<std::uint8_t>(v - last));
            last = v;
        }
    }
}
bool unpackWeights(const std::uint8_t* raw, std::size_t n, std::size_t layers, std::uint8_t* w)
{
    for (std::size_t l = 1; l < layers; l++)
    {
        std::uint8_t last = 0;
        for (std::size_t k = 0; k < n; k++)
        {
            last = static_cast<std::uint8_t>(last + *raw++);
            w[k * layers + l] = last;
        }
    }
    for (std::size_t k = 0; k < n; k++)
    {
        int rest = 255;
        for (std::size_t l = 1; l < layers; l++)
            rest -= w[k * layers + l];
        if (rest < 0)
            return false;
        w[k * layers] = static_cast<std::uint8_t>(rest);
    }
    return true;
}
void packHoles(const std::vector<std::uint8_t>& hole, std::vector<std::uint8_t>& raw)
{
    const std::size_t at = raw.size();
    raw.resize(at + hole.size() / 8, 0);
    for (std::size_t k = 0; k < hole.size(); k++)
        if (hole[k])
            raw[at + k / 8] = static_cast<std::uint8_t>(raw[at + k / 8] | (1u << (k % 8)));
}
void unpackHoles(const std::uint8_t* raw, std::vector<std::uint8_t>& hole)
{
    for (std::size_t k = 0; k < hole.size(); k++)
        hole[k] = (raw[k / 8] >> (k % 8)) & 1;
}

// A guess from the points to the left, above and between: exact on every even slope
inline int guess(const std::uint16_t* q, std::size_t k, std::size_t row)
{
    if (k % row == 0)
        return k >= row ? q[k - row] : 0;
    return k >= row ? q[k - 1] + q[k - row] - q[k - row - 1] : q[k - 1];
}

enum ZKind : std::uint8_t
{
    ZFlat = 0,
    Z16 = 1,
    ZExact = 2
};

std::vector<std::uint8_t> encode(const Terrain& t, const Tile& tile, HeightFormat format, float low, float high)
{
    const std::size_t row = static_cast<std::size_t>(t.P), n = row * row, L = static_cast<std::size_t>(t.layers);
    std::vector<std::uint8_t> raw;
    bool flat = true;
    for (const float z : tile.z)
        flat = flat && bitsOf(z) == bitsOf(tile.z[0]);
    // ground that was raised or dug out of the file's range since it was made is kept exactly
    const ZKind kind = flat ? ZFlat : format == HeightsExact || tile.minZ < low || tile.maxZ > high || !(high > low) ? ZExact : Z16;
    if (kind == ZFlat)
        append(raw, tile.z[0]);
    else if (kind == ZExact)
        packFloats(tile.z.data(), n, raw);
    else
    {
        std::vector<std::uint16_t> q(n);
        const double scale = 65535.0 / (static_cast<double>(high) - static_cast<double>(low));
        raw.resize(n * 2);
        for (std::size_t k = 0; k < n; k++)
        {
            // the points outside the map may lie outside the range: they are made again when the tile is read
            q[k] = static_cast<std::uint16_t>(std::min(65535.0, std::max(0.0, std::floor((static_cast<double>(tile.z[k]) - static_cast<double>(low)) * scale + 0.5))));
            const std::uint16_t d = static_cast<std::uint16_t>(q[k] - guess(q.data(), k, row));
            raw[k] = static_cast<std::uint8_t>(d >> 8);
            raw[n + k] = static_cast<std::uint8_t>(d);
        }
    }
    bool plain = true;
    for (std::size_t k = 0; plain && k < tile.w.size(); k += L)
        plain = tile.w[k] == 255;
    if (!plain)
        packWeights(tile.w.data(), n, L, raw);
    if (!tile.hole.empty())
        packHoles(tile.hole, raw);

    std::vector<std::uint8_t> out = {kind, static_cast<std::uint8_t>(tile.hole.empty() ? 0 : 1), static_cast<std::uint8_t>(plain ? 0 : 1), 0};
    append(out, static_cast<std::uint32_t>(raw.size()));
    const std::vector<std::uint8_t> packed = deflateBytes(raw.data(), raw.size(), false);
    out.insert(out.end(), packed.begin(), packed.end());
    return out;
}

std::uint64_t keyOf(int l, int i, int j) { return static_cast<std::uint64_t>(l) << 48 | static_cast<std::uint64_t>(j) << 24 | static_cast<std::uint64_t>(i); }

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Deflate
// ---------------------------------------------------------------------------------------------------------------------

std::vector<std::uint8_t> deflateBytes(const std::uint8_t* data, std::size_t size, bool zlibHeader)
{
    std::size_t n = 0;
    void* p = tdefl_compress_mem_to_heap(data, size, &n, 128 | (zlibHeader ? static_cast<int>(TDEFL_WRITE_ZLIB_HEADER) : 0));
    std::vector<std::uint8_t> out;
    if (p)
        out.assign(static_cast<std::uint8_t*>(p), static_cast<std::uint8_t*>(p) + n);
    mz_free(p);
    return out;
}

bool inflateBytes(const std::uint8_t* data, std::size_t size, std::uint8_t* out, std::size_t outSize, bool zlibHeader)
{
    if (size == 0)
        return false;
    return tinfl_decompress_mem_to_mem(out, outSize, data, size, zlibHeader ? TINFL_FLAG_PARSE_ZLIB_HEADER : 0) == outSize;
}

// ---------------------------------------------------------------------------------------------------------------------
// Source
// ---------------------------------------------------------------------------------------------------------------------

const Entry& Source::entry(int l, int i, int j) const
{
    const int s = head.tile << l, w = (head.cellsX + s - 1) / s;
    return entries[static_cast<std::size_t>(l)][static_cast<std::size_t>(j) * static_cast<std::size_t>(w) + static_cast<std::size_t>(i)];
}

bool Source::bytes(std::uint64_t offset, std::size_t size, std::uint8_t* out)
{
    if (!data_.empty())
    {
        if (offset > data_.size() || size > data_.size() - offset)
            return false;
        std::memcpy(out, data_.data() + offset, size);
        return true;
    }
    std::lock_guard<std::mutex> hold(lock_);
    return file_ && seekTo(file_, offset) && std::fread(out, 1, size, file_) == size;
}

bool Source::readHead(const std::uint8_t* d, std::string& error)
{
    if (std::memcmp(d, "GMTR", 4) != 0)
    {
        error = "this is not a GMTerrain map";
        return false;
    }
    if (get<std::uint32_t>(d + 4) != 1)
    {
        error = "the map was made by a newer GMTerrain";
        return false;
    }
    const std::uint32_t w = get<std::uint32_t>(d + 8), h = get<std::uint32_t>(d + 12), tile = get<std::uint32_t>(d + 16);
    const std::uint32_t levels = get<std::uint32_t>(d + 20), layers = get<std::uint32_t>(d + 24), most = static_cast<std::uint32_t>(kMaxCells);
    head.cell = get<double>(d + 32);
    head.low = get<float>(d + 40);
    head.high = get<float>(d + 44);
    head.index = get<std::uint64_t>(d + 48);
    head.indexCrc = get<std::uint32_t>(d + 56);
    if (crc32(d, 60) != get<std::uint32_t>(d + 60) || (tile != 32 && tile != 64 && tile != 128) || w < tile || h < tile || w > most || h > most || w % tile || h % tile || layers < 1
        || layers > static_cast<std::uint32_t>(kMaxLayers) || !(head.cell > 0) || !std::isfinite(head.low) || !std::isfinite(head.high)
        || levels != static_cast<std::uint32_t>(levelsFor(static_cast<int>(w), static_cast<int>(h), static_cast<int>(tile))))
    {
        error = "the map's header is damaged";
        return false;
    }
    head.cellsX = static_cast<int>(w);
    head.cellsY = static_cast<int>(h);
    head.tile = static_cast<int>(tile);
    head.levels = static_cast<int>(levels);
    head.layers = static_cast<int>(layers);
    return true;
}

std::size_t Source::indexBytes() const
{
    std::size_t n = 0;
    for (int l = 0; l < head.levels; l++)
    {
        const int s = head.tile << l;
        n += static_cast<std::size_t>((head.cellsX + s - 1) / s) * static_cast<std::size_t>((head.cellsY + s - 1) / s);
    }
    return n * kEntryBytes;
}

bool Source::readIndex(const std::uint8_t* d, std::string& error)
{
    error = "the map's list of tiles is damaged";
    if (crc32(d, indexBytes()) != head.indexCrc)
        return false;
    entries.assign(static_cast<std::size_t>(head.levels), {});
    for (int l = 0; l < head.levels; l++)
    {
        const int s = head.tile << l;
        auto& e = entries[static_cast<std::size_t>(l)];
        e.resize(static_cast<std::size_t>((head.cellsX + s - 1) / s) * static_cast<std::size_t>((head.cellsY + s - 1) / s));
        for (Entry& x : e)
        {
            x = {get<std::uint64_t>(d), get<std::uint32_t>(d + 8), get<std::uint32_t>(d + 12), get<float>(d + 16), get<float>(d + 20)};
            d += kEntryBytes;
            if (x.bytes < 8 || x.bytes > (64u << 20))
                return false;
        }
    }
    error.clear();
    return true;
}

bool Source::start(std::string& error)
{
    std::uint8_t h[kHeadBytes];
    if (!bytes(0, sizeof h, h))
    {
        error = "this is not a GMTerrain map: it is too short";
        return false;
    }
    if (!readHead(h, error))
        return false;
    std::vector<std::uint8_t> index(indexBytes());
    if (!bytes(head.index, index.size(), index.data()))
    {
        error = "the map's end is missing";
        return false;
    }
    return readIndex(index.data(), error);
}

std::shared_ptr<Source> Source::open(const std::string& path, std::string& error)
{
    auto s = std::make_shared<Source>();
    s->path = path;
    s->file_ = openFile(path, false);
    if (!s->file_)
    {
        error = "can't open \"" + path + "\"";
        return nullptr;
    }
    return s->start(error) ? s : nullptr;
}

std::shared_ptr<Source> Source::open(std::vector<std::uint8_t> data, std::string& error)
{
    auto s = std::make_shared<Source>();
    s->data_ = std::move(data);
    return s->start(error) ? s : nullptr;
}

void Source::close()
{
    std::lock_guard<std::mutex> hold(lock_);
    if (file_)
        std::fclose(file_);
    file_ = nullptr;
}

Source::~Source() { close(); }

std::unique_ptr<Tile> Source::decode(const std::uint8_t* d, std::size_t size, int l, int i, int j, std::string& error) const
{
    error = "a tile of the map is damaged";
    if (size < 8)
        return nullptr;
    const std::size_t row = static_cast<std::size_t>(head.tile + 3), n = row * row, holes = square(head.tile), L = static_cast<std::size_t>(head.layers);
    const std::size_t zBytes = d[0] == ZFlat ? 4 : d[0] == Z16 ? n * 2 : n * 4;
    std::vector<std::uint8_t> raw(zBytes + (d[2] ? (L - 1) * n : 0) + (d[1] ? holes / 8 : 0));
    if (d[0] > ZExact || get<std::uint32_t>(d + 4) != raw.size() || crc32(d, size) != entry(l, i, j).crc || !inflateBytes(d + 8, size - 8, raw.data(), raw.size(), false))
        return nullptr;
    auto t = std::make_unique<Tile>();
    t->level = l;
    t->i = i;
    t->j = j;
    t->z.resize(n);
    const std::uint8_t* p = raw.data();
    if (d[0] == ZFlat)
    {
        const float z = get<float>(p);
        if (!std::isfinite(z))
            return nullptr;
        t->z.assign(n, z);
    }
    else if (d[0] == ZExact)
    {
        if (!unpackFloats(p, n, t->z.data()))
            return nullptr;
    }
    else
    {
        std::vector<std::uint16_t> q(n);
        const double low = head.low, step = (static_cast<double>(head.high) - low) / 65535.0;
        for (std::size_t k = 0; k < n; k++)
        {
            q[k] = static_cast<std::uint16_t>((p[k] << 8 | p[n + k]) + guess(q.data(), k, row));
            t->z[k] = static_cast<float>(low + q[k] * step);
        }
    }
    p += zBytes;
    if (L > 1)
    {
        t->w.assign(n * L, 0);
        if (d[2])
        {
            if (!unpackWeights(p, n, L, t->w.data()))
                return nullptr;
            p += (L - 1) * n;
        }
        else
            for (std::size_t k = 0; k < n; k++)
                t->w[k * L] = 255;
    }
    if (d[1])
    {
        t->hole.resize(holes);
        unpackHoles(p, t->hole);
    }
    error.clear();
    return t;
}

std::unique_ptr<Tile> Source::read(int l, int i, int j, std::string& error)
{
    const Entry& e = entry(l, i, j);
    std::vector<std::uint8_t> d(e.bytes);
    if (!bytes(e.offset, d.size(), d.data()))
    {
#if defined(__EMSCRIPTEN__)
        error = "this part of the map has not been downloaded yet";
#else
        error = "can't read the map: its end is missing, or the file went away";
#endif
        return nullptr;
    }
    return decode(d.data(), d.size(), l, i, j, error);
}

void LoadTask::run() { tile = given.empty() ? source->read(level, i, j, error) : source->decode(given.data(), given.size(), level, i, j, error); }

// ---------------------------------------------------------------------------------------------------------------------
// HTML5: the file comes over the network. A server that can send parts of a file sends the tiles that are needed, any
// other sends the whole file once.
// ---------------------------------------------------------------------------------------------------------------------

#if defined(__EMSCRIPTEN__)
namespace
{
struct Wanted
{
    std::shared_ptr<Source> source;
    std::shared_ptr<LoadTask> task; // empty: the head or the list of tiles
    bool list = false;
};
std::map<std::uint32_t, Wanted> gWanted;
std::uint32_t gFetch = 0;

void want(Wanted w, double offset, double size)
{
    const std::string path = w.source->path;
    const std::uint32_t id = ++gFetch;
    gWanted[id] = std::move(w);
    gmt_fetch(id, path.c_str(), offset, size);
}
} // namespace

std::shared_ptr<Source> Source::fetch(const std::string& path)
{
    auto s = std::make_shared<Source>();
    s->path = path;
    s->state = 0;
    want({s, nullptr, false}, 0, kHeadBytes);
    return s;
}

// status: 1 = the bytes that were asked for, 2 = the whole file, anything else = failed
extern "C" __attribute__((used, visibility("default"))) void gmt_fetched(std::uint32_t id, const std::uint8_t* data, std::uint32_t size, int status)
{
    const auto found = gWanted.find(id);
    if (found == gWanted.end())
        return;
    const Wanted w = found->second;
    gWanted.erase(found);
    Source& s = *w.source;
    if (w.task)
    {
        if (status == 1)
        {
            w.task->given.assign(data, data + size);
            submitTask(w.task, false);
            return;
        }
        w.task->error = "can't download a part of \"" + s.path + "\"";
        w.task->state.store(1);
        return;
    }
    s.state = -1;
    if (status == 2)
    {
        const std::shared_ptr<Source> whole = Source::open(std::vector<std::uint8_t>(data, data + size), s.failure);
        if (whole)
        {
            s.head = whole->head;
            s.entries = whole->entries;
            s.data_.swap(whole->data_);
            s.state = 1;
        }
    }
    else if (status != 1)
        s.failure = "can't download \"" + s.path + "\"";
    else if (w.list)
        s.state = size >= s.indexBytes() && s.readIndex(data, s.failure) ? 1 : -1;
    else if (size < kHeadBytes)
        s.failure = "this is not a GMTerrain map: it is too short";
    else if (s.readHead(data, s.failure))
    {
        s.state = 0;
        want({w.source, nullptr, true}, static_cast<double>(s.head.index), static_cast<double>(s.indexBytes()));
    }
}
#endif

void startLoad(Terrain& t, int level, int i, int j, bool urgent)
{
    auto task = std::make_shared<LoadTask>();
    task->source = t.source;
    task->level = level;
    task->i = i;
    task->j = j;
    t.loading.push_back(task);
#if defined(__EMSCRIPTEN__)
    if (!t.source->whole())
    {
        const Entry& e = t.source->entry(level, i, j);
        want({t.source, task, false}, static_cast<double>(e.offset), static_cast<double>(e.bytes));
        return;
    }
#endif
    submitTask(task, urgent);
}

// ---------------------------------------------------------------------------------------------------------------------
// Writing
// ---------------------------------------------------------------------------------------------------------------------

bool writeMap(Terrain& t, HeightFormat format, const std::function<bool(const void*, std::size_t)>& out, std::uint64_t& bytes)
{
    Source* from = t.source.get();
    float low = from ? from->head.low : 0, high = from ? from->head.high : 0;
    if (!from)
        t.range(low, high);

    // tiles that share points with edited ones: what the file has is out of date there too
    std::unordered_set<std::uint64_t> touched;
    if (from)
        t.eachLoaded([&](const Tile& e) {
            if (e.level || !e.edited)
                return;
            for (int l = 0; l < t.levels; l++)
                for (int y = -1; y <= 1; y++)
                    for (int x = -1; x <= 1; x++)
                        touched.insert(keyOf(l, std::max(0, (e.i >> l) + x), std::max(0, (e.j >> l) + y)));
        });

    struct Work
    {
        int l, i, j;
        std::vector<std::uint8_t> data;
        float minZ, maxZ;
        std::string error;
    };
    std::vector<Work> work;
    for (int l = 0; l < t.levels; l++)
        for (int j = 0; j < t.tilesY(l); j++)
            for (int i = 0; i < t.tilesX(l); i++)
                work.push_back({l, i, j, {}, 0, 0, {}});
    std::vector<std::uint8_t> index;
    index.reserve(work.size() * kEntryBytes);

    std::uint8_t h[kHeadBytes] = {'G', 'M', 'T', 'R', 1};
    const int sizes[5] = {t.W, t.H, t.T, t.levels, t.layers};
    for (std::size_t k = 0; k < 5; k++)
        put(h + 8 + k * 4, static_cast<std::uint32_t>(sizes[k]));
    put(h + 32, t.cell);
    put(h + 40, low);
    put(h + 44, high);
    if (!out(h, sizeof h)) // written again at the end, when the place of the list is known
        return false;
    std::uint64_t at = sizeof h;

    for (std::size_t first = 0; first < work.size(); first += 256)
    {
        const int n = static_cast<int>(std::min<std::size_t>(256, work.size() - first));
        parallelFor(n, [&](int k) {
            Work& w = work[first + static_cast<std::size_t>(k)];
            const Tile* tile = t.tile(w.l, w.i, w.j);
            if (from && !(tile && tile->edited) && !touched.count(keyOf(w.l, w.i, w.j)))
            {
                const Entry& e = from->entry(w.l, w.i, w.j);
                w.data.resize(e.bytes);
                w.minZ = e.minZ;
                w.maxZ = e.maxZ;
                if (!from->bytes(e.offset, w.data.size(), w.data.data()))
                    w.error = "can't read the map this one comes from";
                return;
            }
            std::unique_ptr<Tile> own;
            if (!tile)
            {
                own = from->read(w.l, w.i, w.j, w.error);
                if (!own)
                    return;
                t.patchFromEdits(*own);
                t.finishTile(*own);
                tile = own.get();
            }
            w.data = encode(t, *tile, format, low, high);
            w.minZ = tile->minZ;
            w.maxZ = tile->maxZ;
        });
        for (int k = 0; k < n; k++)
        {
            Work& w = work[first + static_cast<std::size_t>(k)];
            if (!w.error.empty())
            {
                fail(FileError, w.error);
                return false;
            }
            append(index, at);
            append(index, static_cast<std::uint32_t>(w.data.size()));
            append(index, crc32(w.data.data(), w.data.size()));
            append(index, w.minZ);
            append(index, w.maxZ);
            if (!out(w.data.data(), w.data.size()))
                return false;
            at += w.data.size();
            std::vector<std::uint8_t>().swap(w.data);
        }
    }
    if (!out(index.data(), index.size()))
        return false;
    put(h + 48, at);
    put(h + 56, crc32(index.data(), index.size()));
    put(h + 60, crc32(h, 60));
    bytes = at + index.size();
    return out(nullptr, 0) && out(h, sizeof h);
}

int saveFile(Terrain& t, const std::string& path, HeightFormat format)
{
    const std::string temp = path + ".tmp";
    std::FILE* f = openFile(temp, true);
    if (!f) // a game that never saved anything has no save folder yet
    {
        makeFolders(temp);
        f = openFile(temp, true);
    }
    if (!f)
        return fail(FileError, "can't write \"" + path + "\"");
    fine();
    std::uint64_t bytes = 0;
    bool good = writeMap(t, format, [f](const void* p, std::size_t n) { return p ? std::fwrite(p, 1, n, f) == n : seekTo(f, 0); }, bytes);
    good = std::fclose(f) == 0 && good;
    const bool same = t.source && t.source->path == path;
    if (good && same) // Windows can't replace a file that is open
    {
        for (auto& l : t.loading)
            waitTask(*l);
        t.finishLoads();
        t.source->close();
    }
    const bool placed = good && replaceFile(temp, path);
    if (!placed)
        removeFile(temp);
    if (good && same)
    {
        std::string error;
        auto s = Source::open(path, error);
        if (!s)
            return fail(FileError, "the map can't be opened again: " + error);
        t.source = s;
    }
    if (!placed)
        return lastError().code != Ok ? lastError().code : fail(FileError, "can't write \"" + path + "\": is the disk full, or another program using the file?");
    if (!t.source || same)
        t.markSaved();
    return Ok;
}

std::unique_ptr<Terrain> terrainFor(const std::shared_ptr<Source>& s)
{
    auto t = std::make_unique<Terrain>(s->head.cellsX, s->head.cellsY, s->head.tile, s->head.layers, s->head.cell);
    t->source = s;
    return t;
}

int loadAll(Terrain& t)
{
    if (!t.source)
        return Ok;
    for (int l = t.levels - 1; l >= 0; l--)
    {
        const int w = t.tilesX(l), all = w * t.tilesY(l);
        std::vector<std::unique_ptr<Tile>> got(static_cast<std::size_t>(all));
        std::vector<std::string> errors(static_cast<std::size_t>(all));
        parallelFor(all, [&](int k) {
            if (!t.tile(l, k % w, k / w))
                got[static_cast<std::size_t>(k)] = t.source->read(l, k % w, k / w, errors[static_cast<std::size_t>(k)]);
        });
        for (std::size_t k = 0; k < got.size(); k++)
            if (got[k])
                t.install(std::move(got[k]));
            else if (!errors[k].empty())
                return fail(InvalidData, errors[k]);
    }
    return Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// Changes only
// ---------------------------------------------------------------------------------------------------------------------

std::vector<std::uint8_t> saveChanges(const Terrain& t)
{
    std::vector<std::uint8_t> out = {'G', 'M', 'T', 'C'};
    for (const int v : {1, t.W, t.H, t.T, t.layers, 0})
        append(out, static_cast<std::uint32_t>(v));
    std::uint32_t number = 0;
    const std::size_t n = square(t.T + 1), L = static_cast<std::size_t>(t.layers);
    t.eachLoaded([&](const Tile& e) {
        if (e.level || !e.edited)
            return;
        std::vector<float> z(n);
        std::vector<std::uint8_t> w(n * L), raw;
        std::size_t k = 0;
        for (int y = 0; y <= t.T; y++)
            for (int x = 0; x <= t.T; x++, k++)
            {
                z[k] = e.z[t.at(x, y)];
                if (L > 1)
                    std::memcpy(&w[k * L], &e.w[t.at(x, y) * L], L);
            }
        packFloats(z.data(), n, raw);
        packWeights(w.data(), n, L, raw);
        packHoles(e.hole, raw);
        const std::vector<std::uint8_t> packed = deflateBytes(raw.data(), raw.size(), false);
        append(out, static_cast<std::uint32_t>(e.i));
        append(out, static_cast<std::uint32_t>(e.j));
        append(out, static_cast<std::uint32_t>(e.hole.empty() ? 0 : 1));
        append(out, static_cast<std::uint32_t>(packed.size()));
        append(out, crc32(packed.data(), packed.size()));
        out.insert(out.end(), packed.begin(), packed.end());
        number++;
    });
    put(out.data() + 24, number);
    return out;
}

int loadChanges(Terrain& t, const std::uint8_t* d, std::size_t size)
{
    if (size < 28 || std::memcmp(d, "GMTC", 4) != 0 || get<std::uint32_t>(d + 4) != 1)
        return fail(InvalidData, "these are not changes of a GMTerrain map");
    const int want[4] = {t.W, t.H, t.T, t.layers};
    for (std::size_t k = 0; k < 4; k++)
        if (get<std::uint32_t>(d + 8 + k * 4) != static_cast<std::uint32_t>(want[k]))
            return fail(InvalidData, "these changes belong to a map of another size, tile or number of layers");
    const std::size_t n = square(t.T + 1), L = static_cast<std::size_t>(t.layers), holes = square(t.T);
    struct Part
    {
        int i, j;
        std::vector<float> z;
        std::vector<std::uint8_t> w, hole;
    };
    std::vector<Part> parts;
    std::size_t at = 28;
    for (std::uint32_t left = get<std::uint32_t>(d + 24); left > 0; left--)
    {
        const bool head = size - at >= 20;
        const std::uint32_t i = head ? get<std::uint32_t>(d + at) : 0, j = head ? get<std::uint32_t>(d + at + 4) : 0, hole = head ? get<std::uint32_t>(d + at + 8) : 0;
        const std::uint32_t packed = head ? get<std::uint32_t>(d + at + 12) : 0, crc = head ? get<std::uint32_t>(d + at + 16) : 0;
        at += 20;
        std::vector<std::uint8_t> raw(n * 4 + n * (L - 1) + (hole ? holes / 8 : 0));
        if (!head || i >= static_cast<std::uint32_t>(t.tilesX(0)) || j >= static_cast<std::uint32_t>(t.tilesY(0)) || packed > size - at || crc32(d + at, packed) != crc
            || !inflateBytes(d + at, packed, raw.data(), raw.size(), false))
            return fail(InvalidData, "the changes are damaged");
        at += packed;
        Part p{static_cast<int>(i), static_cast<int>(j), std::vector<float>(n), std::vector<std::uint8_t>(n * L, 255), std::vector<std::uint8_t>(holes, 0)};
        if (!unpackFloats(raw.data(), n, p.z.data()) || !unpackWeights(raw.data() + n * 4, n, L, p.w.data()))
            return fail(InvalidData, "the changes are damaged");
        if (hole)
            unpackHoles(raw.data() + raw.size() - holes / 8, p.hole);
        parts.push_back(std::move(p));
    }
    for (const Part& p : parts) // all or nothing
        if (!t.loadNow(0, p.i, p.j))
            return fail(NotLoaded, "a tile these changes belong to can't be loaded: " + t.streamError);
    for (const Part& p : parts)
    {
        const Rect r = {p.i * t.T, p.j * t.T, p.i * t.T + t.T, p.j * t.T + t.T};
        t.writeHeights(r, p.z.data(), false);
        t.writeWeights(r, p.w.data(), false);
        t.writeHoles({r.x0, r.y0, r.x1 - 1, r.y1 - 1}, p.hole.data(), false);
    }
    return static_cast<int>(parts.size());
}

// ---------------------------------------------------------------------------------------------------------------------
// PNG
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
std::uint32_t big32(const std::uint8_t* p) { return static_cast<std::uint32_t>(p[0]) << 24 | static_cast<std::uint32_t>(p[1]) << 16 | static_cast<std::uint32_t>(p[2]) << 8 | p[3]; }
void addBig32(std::vector<std::uint8_t>& out, std::uint32_t n)
{
    for (int k = 24; k >= 0; k -= 8)
        out.push_back(static_cast<std::uint8_t>(n >> k));
}
int paeth(int a, int b, int c)
{
    const int q = a + b - c, pa = std::abs(q - a), pb = std::abs(q - b), pc = std::abs(q - c);
    return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
}
const std::uint8_t kPng[8] = {0x89, 'P', 'N', 'G', 13, 10, 26, 10};
} // namespace

bool decodePng(const std::uint8_t* d, std::size_t size, Grey& out, std::string& error)
{
    if (size < 33 || std::memcmp(d, kPng, 8) != 0)
    {
        error = "this is not a PNG image";
        return false;
    }
    std::vector<std::uint8_t> packed;
    std::uint32_t w = 0, h = 0;
    int bits = 0, color = -1, interlace = 0;
    for (std::size_t at = 8; at + 12 <= size;)
    {
        const std::uint32_t n = big32(d + at);
        const std::uint8_t* type = d + at + 4;
        if (n > size - at - 12 || !std::memcmp(type, "IEND", 4))
            break;
        if (!std::memcmp(type, "IHDR", 4) && n >= 13)
        {
            w = big32(type + 4);
            h = big32(type + 8);
            bits = type[12];
            color = type[13];
            interlace = type[16];
        }
        else if (!std::memcmp(type, "IDAT", 4))
            packed.insert(packed.end(), type + 4, type + 4 + n);
        at += n + 12;
    }
    const std::size_t channels = color == 0 ? 1 : color == 2 ? 3 : color == 4 ? 2 : color == 6 ? 4 : 0;
    if (!channels || (bits != 8 && bits != 16) || w == 0 || h == 0 || w > 65537 || h > 65537 || interlace)
    {
        error = "only PNG images with 8 or 16 bits, grey or RGB, not interlaced, are supported";
        return false;
    }
    const std::size_t each = channels * static_cast<std::size_t>(bits / 8), row = each * w;
    std::vector<std::uint8_t> raw((row + 1) * h);
    error = "the PNG image is damaged";
    if (!inflateBytes(packed.data(), packed.size(), raw.data(), raw.size(), true))
        return false;
    out.width = static_cast<int>(w);
    out.height = static_cast<int>(h);
    out.bits = bits;
    out.values.resize(static_cast<std::size_t>(w) * h);
    const std::vector<std::uint8_t> none(row, 0);
    const std::uint8_t* up = none.data();
    for (std::size_t y = 0; y < h; y++)
    {
        const std::uint8_t filter = raw[y * (row + 1)];
        std::uint8_t* p = &raw[y * (row + 1) + 1];
        if (filter > 4)
            return false;
        for (std::size_t x = 0; x < row && filter; x++)
        {
            const int a = x >= each ? p[x - each] : 0, b = up[x], c = x >= each ? up[x - each] : 0;
            p[x] = static_cast<std::uint8_t>(p[x] + (filter == 1 ? a : filter == 2 ? b : filter == 3 ? (a + b) / 2 : paeth(a, b, c)));
        }
        for (std::size_t x = 0; x < w; x++) // grey, or the red channel
            out.values[y * w + x] = bits == 16 ? static_cast<std::uint16_t>(p[x * each] << 8 | p[x * each + 1]) : p[x * each];
        up = p;
    }
    error.clear();
    return true;
}

std::vector<std::uint8_t> encodePng(const std::uint16_t* v, int width, int height)
{
    const std::size_t w = static_cast<std::size_t>(width), h = static_cast<std::size_t>(height), row = w * 2;
    std::vector<std::uint8_t> raw((row + 1) * h), line(row), up(row, 0);
    for (std::size_t y = 0; y < h; y++)
    {
        for (std::size_t x = 0; x < w; x++)
        {
            line[x * 2] = static_cast<std::uint8_t>(v[y * w + x] >> 8);
            line[x * 2 + 1] = static_cast<std::uint8_t>(v[y * w + x]);
        }
        std::uint8_t* p = &raw[y * (row + 1)];
        *p++ = 4;
        for (std::size_t x = 0; x < row; x++)
            p[x] = static_cast<std::uint8_t>(line[x] - paeth(x >= 2 ? line[x - 2] : 0, up[x], x >= 2 ? up[x - 2] : 0));
        up = line;
    }
    std::vector<std::uint8_t> out(kPng, kPng + 8), head;
    auto chunk = [&out](const char* type, const std::vector<std::uint8_t>& data) {
        addBig32(out, static_cast<std::uint32_t>(data.size()));
        const std::size_t at = out.size();
        out.insert(out.end(), type, type + 4);
        out.insert(out.end(), data.begin(), data.end());
        addBig32(out, crc32(&out[at], out.size() - at));
    };
    addBig32(head, static_cast<std::uint32_t>(width));
    addBig32(head, static_cast<std::uint32_t>(height));
    for (const int b : {16, 0, 0, 0, 0})
        head.push_back(static_cast<std::uint8_t>(b));
    chunk("IHDR", head);
    chunk("IDAT", deflateBytes(raw.data(), raw.size(), true));
    chunk("IEND", {});
    return out;
}

} // namespace gmterrain
