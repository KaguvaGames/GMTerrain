#include "tr_terrain.h"

#include "tr_file.h"
#include "tr_jobs.h"
#include "tr_view.h"
#include "tr_window.h"

namespace gmterrain
{

int levelsFor(int cellsX, int cellsY, int tile)
{
    // points of level L are 2^L cells apart; sizes are multiples of the tile, so as long as 2^L divides the tile they end on the map's border
    int levels = 1;
    while ((1 << levels) <= tile && std::max(cellsX, cellsY) > (tile << (levels - 1)))
        levels++;
    return levels;
}

Terrain::Terrain(int cellsX, int cellsY, int tileCells, int layerCount, double cellSize)
    : W(cellsX), H(cellsY), T(tileCells), P(tileCells + 3), layers(layerCount), levels(levelsFor(cellsX, cellsY, tileCells)), cell(cellSize), view(new View())
{
    grid_.resize(static_cast<std::size_t>(levels));
    for (int l = 0; l < levels; l++)
        grid_[static_cast<std::size_t>(l)].resize(static_cast<std::size_t>(tilesX(l)) * static_cast<std::size_t>(tilesY(l)));
}

Terrain::~Terrain()
{
    for (auto& t : loading)
        cancelTask(*t);
}

int Terrain::allTiles() const
{
    int n = 0;
    for (int l = 0; l < levels; l++)
        n += tilesX(l) * tilesY(l);
    return n;
}

std::size_t Terrain::tileBytes() const
{
    const std::size_t n = static_cast<std::size_t>(P) * static_cast<std::size_t>(P);
    const std::size_t b = static_cast<std::size_t>(T / kBlock);
    return sizeof(Tile) + n * 4 + (layers > 1 ? n * static_cast<std::size_t>(layers) : 0) + b * b * 8;
}

void Terrain::createAll()
{
    const std::size_t n = static_cast<std::size_t>(P) * static_cast<std::size_t>(P), L = static_cast<std::size_t>(layers);
    for (int l = levels - 1; l >= 0; l--)
        for (int j = 0; j < tilesY(l); j++)
            for (int i = 0; i < tilesX(l); i++)
            {
                auto t = std::make_unique<Tile>();
                t->level = l;
                t->i = i;
                t->j = j;
                t->z.assign(n, 0.0f);
                if (layers > 1)
                {
                    t->w.assign(n * L, 0);
                    for (std::size_t k = 0; k < n; k++)
                        t->w[k * L] = 255;
                }
                finishTile(*t);
                t->version = ++stamp_;
                if (Tile* up = tile(l + 1, i / 2, j / 2))
                    up->children++;
                grid_[static_cast<std::size_t>(l)][slot(l, i, j)] = std::move(t);
                loadedTiles_++;
            }
}

bool Terrain::loaded(const Rect& r) const
{
    if (!source)
        return true;
    const int i1 = std::min(r.x1 / T, tilesX(0) - 1), j1 = std::min(r.y1 / T, tilesY(0) - 1);
    for (int j = std::min(r.y0 / T, tilesY(0) - 1); j <= j1; j++)
        for (int i = std::min(r.x0 / T, tilesX(0) - 1); i <= i1; i++)
            if (!tile(0, i, j))
                return false;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Keeping a tile complete
// ---------------------------------------------------------------------------------------------------------------------

// Points beyond the map: one more step along the slope at the border, so that normals there are right; further out, the border again
void Terrain::fixOutside(Tile& t) const
{
    const int s = 1 << t.level;
    const int lastX = std::min(T + 1, W / s - t.i * T), lastY = std::min(T + 1, H / s - t.j * T); // the last point on the map, seen from the tile
    const bool left = t.i == 0, top = t.j == 0;
    if (!left && !top && lastX == T + 1 && lastY == T + 1)
        return;
    const std::size_t L = static_cast<std::size_t>(layers);
    auto copy = [&](int x, int y, int fromX, int fromY) {
        if (layers > 1)
            std::memcpy(&t.w[at(x, y) * L], &t.w[at(fromX, fromY) * L], L);
    };
    for (int y = top ? 0 : -1; y <= lastY; y++)
    {
        if (left)
        {
            t.z[at(-1, y)] = 2 * t.z[at(0, y)] - t.z[at(1, y)];
            copy(-1, y, 0, y);
        }
        for (int x = lastX + 1; x <= T + 1; x++)
        {
            t.z[at(x, y)] = x == lastX + 1 ? 2 * t.z[at(lastX, y)] - t.z[at(lastX - 1, y)] : t.z[at(lastX, y)];
            copy(x, y, lastX, y);
        }
    }
    for (int x = -1; x <= T + 1; x++)
    {
        if (top)
        {
            t.z[at(x, -1)] = 2 * t.z[at(x, 0)] - t.z[at(x, 1)];
            copy(x, -1, x, 0);
        }
        for (int y = lastY + 1; y <= T + 1; y++)
        {
            t.z[at(x, y)] = y == lastY + 1 ? 2 * t.z[at(x, lastY)] - t.z[at(x, lastY - 1)] : t.z[at(x, lastY)];
            copy(x, y, x, lastY);
        }
    }
}

// Lowest and highest of the blocks that the tile's points x0..x1, y0..y1 belong to, then of the tile
void Terrain::updateBlocks(Tile& t, int x0, int y0, int x1, int y1) const
{
    const int s = 1 << t.level, n = T / kBlock;
    const int lastX = std::min(T, W / s - t.i * T), lastY = std::min(T, H / s - t.j * T);
    const int bx0 = std::max(0, (x0 - 1) / kBlock), by0 = std::max(0, (y0 - 1) / kBlock);
    const int bx1 = std::min(n - 1, x1 / kBlock), by1 = std::min(n - 1, y1 / kBlock);
    for (int by = by0; by <= by1; by++)
        for (int bx = bx0; bx <= bx1; bx++)
        {
            const int ex = std::min(lastX, (bx + 1) * kBlock), ey = std::min(lastY, (by + 1) * kBlock);
            float lo = INFINITY, hi = -INFINITY;
            if (bx * kBlock < lastX && by * kBlock < lastY) // blocks outside the map stay empty: nothing can hit them
                for (int y = by * kBlock; y <= ey; y++)
                {
                    const float* p = &t.z[at(bx * kBlock, y)];
                    for (int x = bx * kBlock; x <= ex; x++, p++)
                    {
                        lo = std::min(lo, *p);
                        hi = std::max(hi, *p);
                    }
                }
            float* b = &t.blocks[static_cast<std::size_t>(by * n + bx) * 2];
            b[0] = lo;
            b[1] = hi;
        }
    float lo = INFINITY, hi = -INFINITY;
    for (std::size_t k = 0; k < t.blocks.size(); k += 2)
    {
        lo = std::min(lo, t.blocks[k]);
        hi = std::max(hi, t.blocks[k + 1]);
    }
    t.minZ = lo;
    t.maxZ = hi;
}

void Terrain::finishTile(Tile& t) const
{
    fixOutside(t);
    t.blocks.resize(static_cast<std::size_t>(T / kBlock) * static_cast<std::size_t>(T / kBlock) * 2);
    updateBlocks(t, 0, 0, T, T);
}

template <class F> void Terrain::eachTile(const Rect& r, F f)
{
    struct One
    {
        Tile* t;
        Rect own;
        int ox, oy, step;
    };
    std::vector<One> list;
    for (int l = 0; l < levels; l++)
    {
        const int s = T << l, step = 1 << l;
        const int i0 = std::max(0, (r.x0 - step) / s - 1), i1 = std::min(tilesX(l) - 1, (r.x1 + step) / s);
        const int j0 = std::max(0, (r.y0 - step) / s - 1), j1 = std::min(tilesY(l) - 1, (r.y1 + step) / s);
        for (int j = j0; j <= j1; j++)
            for (int i = i0; i <= i1; i++)
            {
                Tile* t = tile(l, i, j);
                if (!t)
                    continue;
                // the tile's own points that lie in the rect
                const int ox = i * s, oy = j * s;
                auto up = [step](int v) { return v >= 0 ? (v + step - 1) / step : -(-v / step); };
                auto down = [step](int v) { return v >= 0 ? v / step : -((-v + step - 1) / step); };
                const Rect own = Rect{up(r.x0 - ox), up(r.y0 - oy), down(r.x1 - ox), down(r.y1 - oy)}.clipped(-1, -1, T + 1, T + 1);
                if (!own.empty())
                    list.push_back({t, own, ox, oy, step});
            }
    }
    if (list.size() < 16)
        for (const One& o : list)
            f(*o.t, o.own, o.ox, o.oy, o.step);
    else
        parallelFor(static_cast<int>(list.size()), [&](int k) {
            const One& o = list[static_cast<std::size_t>(k)];
            f(*o.t, o.own, o.ox, o.oy, o.step);
        });
    for (const One& o : list)
    {
        Tile& t = *o.t;
        if (!(o.own.x1 >= 0 && o.own.y1 >= 0 && o.own.x0 <= T && o.own.y0 <= T)) // only points around it
            continue;
        t.edited = true;
        if (t.version == 0) // writeHeights asks for a new one
            t.version = ++stamp_;
        boundLow = std::min(boundLow, t.minZ);
        boundHigh = std::max(boundHigh, t.maxZ);
    }
}

void Terrain::changed(const Rect& r, bool shape, bool paint)
{
    lastChange.add(r);
    for (auto& w : windows)
        if (w)
            w->touch(r, shape, paint);
}

// ---------------------------------------------------------------------------------------------------------------------
// Reading and writing
// ---------------------------------------------------------------------------------------------------------------------

void Terrain::readHeights(const Rect& r, float* out) const
{
    const std::ptrdiff_t w = r.w();
    for (int y = r.y0; y <= r.y1; y++)
    {
        for (int x = r.x0; x <= r.x1;)
        {
            const Tile* t = pointTile(x, y);
            const int end = std::min(r.x1, t->i * T + T);
            std::memcpy(out + (y - r.y0) * w + (x - r.x0), &t->z[at(x - t->i * T, y - t->j * T)], static_cast<std::size_t>(end - x + 1) * 4);
            x = end + 1;
        }
    }
}

void Terrain::writeHeights(const Rect& r, const float* in, bool undo)
{
    if (r.empty())
        return;
    if (undo)
        remember(r, 0);
    const std::ptrdiff_t w = r.w();
    eachTile(r, [&](Tile& t, const Rect& own, int ox, int oy, int step) {
        for (int y = own.y0; y <= own.y1; y++)
        {
            const float* from = in + (oy + y * step - r.y0) * w + (ox + own.x0 * step - r.x0);
            float* to = &t.z[at(own.x0, y)];
            for (int x = own.x0; x <= own.x1; x++, from += step)
                *to++ = *from;
        }
        fixOutside(t);
        updateBlocks(t, own.x0, own.y0, own.x1, own.y1);
        if (own.x1 >= 0 && own.y1 >= 0 && own.x0 <= T && own.y0 <= T)
            t.version = 0;
    });
    changed(r, true, false);
}

void Terrain::readWeights(const Rect& r, std::uint8_t* out) const
{
    const std::size_t L = static_cast<std::size_t>(layers);
    for (int y = r.y0; y <= r.y1; y++)
        for (int x = r.x0; x <= r.x1; x++, out += L)
            if (layers > 1)
                std::memcpy(out, weights(x, y), L);
            else
                *out = 255;
}

void Terrain::writeWeights(const Rect& r, const std::uint8_t* in, bool undo)
{
    if (r.empty() || layers < 2)
        return;
    if (undo)
        remember(r, 1);
    const std::ptrdiff_t w = r.w(), L = layers;
    eachTile(r, [&](Tile& t, const Rect& own, int ox, int oy, int step) {
        for (int y = own.y0; y <= own.y1; y++)
        {
            const std::uint8_t* from = in + ((oy + y * step - r.y0) * w + (ox + own.x0 * step - r.x0)) * L;
            std::uint8_t* to = &t.w[at(own.x0, y) * static_cast<std::size_t>(L)];
            for (int x = own.x0; x <= own.x1; x++, from += step * L, to += L)
                std::memcpy(to, from, static_cast<std::size_t>(L));
        }
        fixOutside(t);
    });
    changed(r, false, true);
}

void Terrain::readHoles(const Rect& r, std::uint8_t* out) const
{
    for (int y = r.y0; y <= r.y1; y++)
        for (int x = r.x0; x <= r.x1; x++)
        {
            const Tile* t = tile(0, x / T, y / T);
            *out++ = t->hole.empty() ? std::uint8_t(0) : t->hole[static_cast<std::size_t>((y % T) * T + x % T)];
        }
}

void Terrain::writeHoles(const Rect& r, const std::uint8_t* in, bool undo)
{
    if (r.empty())
        return;
    if (undo)
        remember(r, 2);
    const std::ptrdiff_t w = r.w();
    for (int l = 0; l < levels; l++)
    {
        // a cell of level L is a hole where its last cell of level 0 is one: that is the cell the others shrink into as they morph
        const int step = 1 << l, s = T << l;
        for (int j = r.y0 / s; j <= std::min(r.y1 / s, tilesY(l) - 1); j++)
            for (int i = r.x0 / s; i <= std::min(r.x1 / s, tilesX(l) - 1); i++)
            {
                Tile* t = tile(l, i, j);
                if (!t)
                    continue;
                bool any = false;
                for (int y = 0; y < T; y++)
                {
                    const int gy = j * s + y * step + step - 1;
                    if (gy < r.y0 || gy > r.y1)
                        continue;
                    for (int x = 0; x < T; x++)
                    {
                        const int gx = i * s + x * step + step - 1;
                        if (gx < r.x0 || gx > r.x1)
                            continue;
                        const std::uint8_t v = in[(gy - r.y0) * w + gx - r.x0] ? 1 : 0;
                        if (t->hole.empty())
                        {
                            if (!v)
                                continue;
                            t->hole.assign(static_cast<std::size_t>(T) * static_cast<std::size_t>(T), 0);
                        }
                        std::uint8_t& h = t->hole[static_cast<std::size_t>(y * T + x)];
                        any = any || h != v;
                        h = v;
                    }
                }
                if (any)
                {
                    if (std::find(t->hole.begin(), t->hole.end(), std::uint8_t(1)) == t->hole.end())
                        t->hole.clear();
                    t->version = ++stamp_;
                    t->edited = true;
                }
            }
    }
    changed({r.x0, r.y0, r.x1 + 1, r.y1 + 1}, false, false);
}

void Terrain::range(float& low, float& high) const
{
    low = INFINITY;
    high = -INFINITY;
    eachLoaded([&](const Tile& t) {
        low = std::min(low, t.minZ);
        high = std::max(high, t.maxZ);
    });
    if (low > high)
        low = high = 0;
}

std::uint32_t Terrain::checksum() const
{
    std::uint32_t c = 0;
    eachLoaded([&](const Tile& t) {
        const std::int32_t id[3] = {t.level, t.i, t.j};
        c = crc32(id, sizeof id, c);
        c = crc32(t.z.data(), t.z.size() * 4, c);
        c = crc32(t.w.data(), t.w.size(), c);
        c = crc32(t.hole.data(), t.hole.size(), c);
    });
    return c;
}

// ---------------------------------------------------------------------------------------------------------------------
// Undo: the first time a stroke touches a tile it keeps the old content. Undoing swaps old and new.
// ---------------------------------------------------------------------------------------------------------------------

std::size_t Stroke::bytes() const
{
    std::size_t n = sizeof(Stroke);
    for (const Part& p : parts)
        n += sizeof(Part) + p.z.size() * 4 + p.w.size() + p.hole.size();
    return n;
}

Stroke::Part& Terrain::part(int i, int j)
{
    const std::uint64_t key = (static_cast<std::uint64_t>(static_cast<std::uint32_t>(j)) << 32) | static_cast<std::uint32_t>(i);
    const auto found = nowIndex_.find(key);
    if (found != nowIndex_.end())
        return now_.parts[found->second];
    nowIndex_[key] = now_.parts.size();
    now_.parts.emplace_back();
    now_.parts.back().i = i;
    now_.parts.back().j = j;
    return now_.parts.back();
}

void Terrain::remember(const Rect& r, int what)
{
    if (strokeDepth == 0 || undoLimit == 0)
        return;
    const int j1 = std::min(r.y1 / T, tilesY(0) - 1), i1 = std::min(r.x1 / T, tilesX(0) - 1);
    for (int j = std::min(r.y0 / T, tilesY(0) - 1); j <= j1; j++)
        for (int i = std::min(r.x0 / T, tilesX(0) - 1); i <= i1; i++)
        {
            Stroke::Part& p = part(i, j);
            const std::size_t n = static_cast<std::size_t>(T + 1) * static_cast<std::size_t>(T + 1);
            const Rect all = {i * T, j * T, i * T + T, j * T + T}, cells = {all.x0, all.y0, all.x1 - 1, all.y1 - 1};
            if (what == 0)
            {
                if (!p.hadZ)
                {
                    p.z.resize(n);
                    readHeights(all, p.z.data());
                    p.hadZ = true;
                }
                p.zr.add(r.clipped(all.x0, all.y0, all.x1, all.y1));
            }
            else if (what == 1)
            {
                if (!p.hadW)
                {
                    p.w.resize(n * static_cast<std::size_t>(layers));
                    readWeights(all, p.w.data());
                    p.hadW = true;
                }
                p.wr.add(r.clipped(all.x0, all.y0, all.x1, all.y1));
            }
            else
            {
                if (!p.hadHole)
                {
                    p.hole.resize(static_cast<std::size_t>(T) * static_cast<std::size_t>(T));
                    readHoles(cells, p.hole.data());
                    p.hadHole = true;
                }
                p.hr.add(r.clipped(cells.x0, cells.y0, cells.x1, cells.y1));
            }
        }
}

void Terrain::strokeBegin()
{
    if (strokeDepth++ == 0)
    {
        now_ = Stroke();
        nowIndex_.clear();
    }
}

void Terrain::strokeEnd()
{
    if (strokeDepth == 0 || --strokeDepth > 0)
        return;
    nowIndex_.clear();
    if (now_.parts.empty())
        return;
    undo_.push_back(std::move(now_));
    now_ = Stroke();
    redo_.clear();
    trimUndo();
}

void Terrain::trimUndo()
{
    if (undoLimit == 0)
        redo_.clear();
    std::size_t all = undoBytes(), first = 0;
    while (first < undo_.size() && all > undoLimit)
        all -= undo_[first++].bytes();
    undo_.erase(undo_.begin(), undo_.begin() + static_cast<std::ptrdiff_t>(first));
}

std::size_t Terrain::undoBytes() const
{
    std::size_t n = 0;
    for (const Stroke& s : undo_)
        n += s.bytes();
    for (const Stroke& s : redo_)
        n += s.bytes();
    return n;
}

void Terrain::clearUndo()
{
    undo_.clear();
    redo_.clear();
}

bool Terrain::undo(bool redo)
{
    std::vector<Stroke>& from = redo ? redo_ : undo_;
    if (from.empty())
        return false;
    for (const Stroke::Part& p : from.back().parts)
        if (!loadNow(0, p.i, p.j))
            return false;
    const Stroke old = std::move(from.back());
    from.pop_back();
    // read everything before writing anything: a point on a border is in two tiles
    Stroke now = old;
    for (Stroke::Part& p : now.parts)
    {
        const Rect all = {p.i * T, p.j * T, p.i * T + T, p.j * T + T};
        if (p.hadZ)
            readHeights(all, p.z.data());
        if (p.hadW)
            readWeights(all, p.w.data());
        if (p.hadHole)
            readHoles({all.x0, all.y0, all.x1 - 1, all.y1 - 1}, p.hole.data());
    }
    auto cut = [](const auto& whole, const Rect& r, int ox, int oy, std::ptrdiff_t row, std::ptrdiff_t each) {
        auto piece = whole;
        const std::ptrdiff_t w = r.w() * each;
        for (int y = r.y0; y <= r.y1; y++)
            std::copy_n(whole.begin() + ((y - oy) * row + r.x0 - ox) * each, w, piece.begin() + (y - r.y0) * w);
        return piece;
    };
    // the last tile first: of a point in two tiles, the one that was kept first is the older one and must win
    for (std::size_t k = old.parts.size(); k-- > 0;)
    {
        const Stroke::Part& p = old.parts[k];
        const int ox = p.i * T, oy = p.j * T;
        if (p.hadZ)
            writeHeights(p.zr, cut(p.z, p.zr, ox, oy, T + 1, 1).data(), false);
        if (p.hadW)
            writeWeights(p.wr, cut(p.w, p.wr, ox, oy, T + 1, layers).data(), false);
        if (p.hadHole)
            writeHoles(p.hr, cut(p.hole, p.hr, ox, oy, T, 1).data(), false);
    }
    (redo ? undo_ : redo_).push_back(std::move(now));
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Tiles that come and go
// ---------------------------------------------------------------------------------------------------------------------

void Terrain::install(std::unique_ptr<Tile> t)
{
    const int l = t->level, i = t->i, j = t->j;
    auto& place = grid_[static_cast<std::size_t>(l)][slot(l, i, j)];
    if (place)
        return;
    patchFromEdits(*t);
    finishTile(*t);
    t->used = frame;
    t->version = ++stamp_;
    boundLow = loadedTiles_ ? std::min(boundLow, t->minZ) : t->minZ;
    boundHigh = loadedTiles_ ? std::max(boundHigh, t->maxZ) : t->maxZ;
    place = std::move(t);
    loadedTiles_++;
    if (Tile* up = tile(l + 1, i / 2, j / 2))
        up->children++;
    const int s = T << l, step = 1 << l;
    const Rect r = Rect{i * s - step, j * s - step, i * s + s + step, j * s + s + step}.clipped(0, 0, W, H);
    for (auto& w : windows)
        if (w)
            w->arrived(r, l);
}

void Terrain::drop(int l, int i, int j)
{
    auto& place = grid_[static_cast<std::size_t>(l)][slot(l, i, j)];
    if (!place)
        return;
    place.reset();
    loadedTiles_--;
    if (Tile* up = tile(l + 1, i / 2, j / 2))
        up->children--;
}

// Edited tiles stay loaded, so whatever comes from the file later takes from them what it shares with them
void Terrain::patchFromEdits(Tile& t) const
{
    const int s = 1 << t.level, size = T << t.level;
    const Rect mine = Rect{t.i * size - s, t.j * size - s, t.i * size + size + s, t.j * size + size + s}.clipped(0, 0, W, H);
    const std::size_t L = static_cast<std::size_t>(layers);
    for (int j = std::max(0, mine.y0 / T - 1); j <= std::min(tilesY(0) - 1, mine.y1 / T); j++)
        for (int i = std::max(0, mine.x0 / T - 1); i <= std::min(tilesX(0) - 1, mine.x1 / T); i++)
        {
            const Tile* e = tile(0, i, j);
            if (!e || !e->edited)
                continue;
            const Rect r = Rect{i * T, j * T, i * T + T, j * T + T}.clipped(mine.x0, mine.y0, mine.x1, mine.y1);
            for (int y = (r.y0 + s - 1) / s * s; y <= r.y1; y += s)
                for (int x = (r.x0 + s - 1) / s * s; x <= r.x1; x += s)
                {
                    const std::size_t to = at(x / s - t.i * T, y / s - t.j * T), from = at(x - i * T, y - j * T);
                    const int px = x / s - t.i * T, py = y / s - t.j * T;
                    if (px >= 0 && py >= 0 && px <= T && py <= T) // what the file has may be out of date
                        t.edited = t.edited || t.z[to] != e->z[from] || (layers > 1 && std::memcmp(&t.w[to * L], &e->w[from * L], L) != 0);
                    t.z[to] = e->z[from];
                    if (layers > 1)
                        std::memcpy(&t.w[to * L], &e->w[from * L], L);
                }
            for (int y = 0; y < T; y++)
                for (int x = 0; x < T; x++)
                {
                    const int gx = t.i * size + x * s + s - 1 - i * T, gy = t.j * size + y * s + s - 1 - j * T;
                    if (gx < 0 || gy < 0 || gx >= T || gy >= T)
                        continue;
                    const std::uint8_t v = e->hole.empty() ? std::uint8_t(0) : e->hole[static_cast<std::size_t>(gy * T + gx)];
                    if (t.hole.empty())
                    {
                        if (!v)
                            continue;
                        t.hole.assign(static_cast<std::size_t>(T) * static_cast<std::size_t>(T), 0);
                    }
                    std::uint8_t& h = t.hole[static_cast<std::size_t>(y * T + x)];
                    t.edited = t.edited || h != v;
                    h = v;
                }
        }
}

LoadTask* Terrain::findLoad(int l, int i, int j) const
{
    for (const auto& t : loading)
        if (t->level == l && t->i == i && t->j == j)
            return t.get();
    return nullptr;
}

bool Terrain::request(int l, int i, int j, bool urgent)
{
    if (Tile* t = tile(l, i, j))
    {
        t->used = frame;
        return true;
    }
    if (!source || l < 0 || l >= levels || i < 0 || j < 0 || i >= tilesX(l) || j >= tilesY(l))
        return false;
    if (l + 1 < levels && !request(l + 1, i / 2, j / 2, urgent))
        return false;
    if (loading.size() < (urgent ? 64u : 24u) && !findLoad(l, i, j))
        startLoad(*this, l, i, j, urgent);
    return false;
}

void Terrain::finishLoads()
{
    if (loading.empty())
        return;
    std::vector<std::shared_ptr<LoadTask>> later, ready;
    for (auto& t : loading)
        (t->ended() ? ready : later).push_back(t);
    loading.swap(later);
    for (auto& t : ready)
        if (t->tile)
            install(std::move(t->tile));
        else if (!t->error.empty())
            streamError = t->error;
}

bool Terrain::loadNow(int l, int i, int j)
{
    if (tile(l, i, j))
        return true;
    if (!source)
        return false;
    if (l + 1 < levels && !loadNow(l + 1, i / 2, j / 2))
        return false;
    if (LoadTask* t = findLoad(l, i, j))
    {
        waitTask(*t);
        finishLoads();
        if (tile(l, i, j))
            return true;
    }
    std::string error;
    std::unique_ptr<Tile> t = source->read(l, i, j, error);
    if (!t)
    {
        streamError = error;
        return false;
    }
    install(std::move(t));
    return true;
}

void Terrain::evict()
{
    if (!source || memoryLimit == 0 || memory() <= memoryLimit)
        return;
    std::vector<const Tile*> old;
    eachLoaded([&](const Tile& t) {
        if (!t.edited && t.children == 0 && t.used + 30 < frame && t.level + 1 < levels)
            old.push_back(&t);
    });
    std::stable_sort(old.begin(), old.end(), [](const Tile* a, const Tile* b) { return a->used < b->used; });
    for (const Tile* t : old)
    {
        if (memory() <= memoryLimit)
            break;
        drop(t->level, t->i, t->j);
    }
}

void Terrain::markSaved()
{
    eachLoaded([](const Tile& t) { const_cast<Tile&>(t).edited = false; });
}

} // namespace gmterrain
