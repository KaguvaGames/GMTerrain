#include "tr_window.h"

#include "tr_jobs.h"

#include <atomic>

namespace gmterrain
{

Window::Window(Terrain& terrain, int kindOf, int size, int ofLevel) : t(terrain), kind(kindOf), level(ofLevel), whole(size == 0)
{
    // a power of two: WebGL only repeats those. A map that is one has a last row and column of points that don't fit, half a texel of its edge
    auto up = [](int n) {
        int p = kTexBlock;
        while (p < n)
            p *= 2;
        return p;
    };
    width = whole ? up(t.W >> level) : size;
    height = whole ? up(t.H >> level) : size;
    blocks_.resize(static_cast<std::size_t>(bw()) * static_cast<std::size_t>(bh()));
    dirty_ = static_cast<int>(blocks_.size());
    move(t.W * 0.5, t.H * 0.5);
}

void Window::soil(Block& b)
{
    dirty_ += b.dirty ? 0 : 1;
    b.dirty = true;
}

void Window::refresh()
{
    for (Block& b : blocks_)
    {
        soil(b);
        b.wrong = true;
    }
}

void Window::move(double x, double y)
{
    cx = std::ldexp(x, -level);
    cy = std::ldexp(y, -level);
    if (whole)
        return;
    // stays on the map's side of zero: block numbers are never negative
    const int nx = std::max(0, static_cast<int>(std::floor(cx / kTexBlock + 0.5)) - bw() / 2), ny = std::max(0, static_cast<int>(std::floor(cy / kTexBlock + 0.5)) - bh() / 2);
    if (nx == bx && ny == by)
        return;
    const Rect old = {bx, by, bx + bw() - 1, by + bh() - 1};
    bx = nx;
    by = ny;
    for (int gy = by; gy < by + bh(); gy++)
        for (int gx = bx; gx < bx + bw(); gx++)
            if (gx < old.x0 || gy < old.y0 || gx > old.x1 || gy > old.y1)
            {
                soil(block(gx, gy));
                block(gx, gy).wrong = true;
            }
}

double Window::radius() const
{
    if (whole)
        return std::any_of(blocks_.begin(), blocks_.end(), [](const Block& b) { return b.wrong; }) ? 0 : 1e9;
    // the border of the map is no border of the window
    double r = 1e9;
    const int endX = (bx + bw()) * kTexBlock, endY = (by + bh()) * kTexBlock;
    if (bx > 0)
        r = std::min(r, cx - bx * kTexBlock);
    if (by > 0)
        r = std::min(r, cy - by * kTexBlock);
    if (endX <= t.W >> level)
        r = std::min(r, endX - 1 - cx);
    if (endY <= t.H >> level)
        r = std::min(r, endY - 1 - cy);
    if (dirty_)
        for (int gy = by; gy < by + bh(); gy++)
            for (int gx = bx; gx < bx + bw(); gx++)
                if (block(gx, gy).wrong)
                {
                    const double x0 = gx * kTexBlock - 1, y0 = gy * kTexBlock - 1, x1 = x0 + kTexBlock + 1, y1 = y0 + kTexBlock + 1;
                    r = std::min(r, std::max(cx < x0 ? x0 - cx : cx > x1 ? cx - x1 : 0, cy < y0 ? y0 - cy : cy > y1 ? cy - y1 : 0));
                }
    return std::max(0.0, std::ldexp(r, level));
}

void Window::touch(const Rect& r, bool shape, bool paint)
{
    if (kind == TexNormals ? !shape : !paint)
        return;
    const int grow = kind == TexNormals ? 1 : 0; // a normal also looks at the points next to it
    const Rect p = {(r.x0 >> level) - grow, (r.y0 >> level) - grow, ((r.x1 + (1 << level) - 1) >> level) + grow, ((r.y1 + (1 << level) - 1) >> level) + grow};
    const Rect b = Rect{std::max(0, p.x0) / kTexBlock, std::max(0, p.y0) / kTexBlock, p.x1 / kTexBlock, p.y1 / kTexBlock}.clipped(bx, by, bx + bw() - 1, by + bh() - 1);
    for (int gy = b.y0; gy <= b.y1; gy++)
        for (int gx = b.x0; gx <= b.x1; gx++)
            soil(block(gx, gy));
}

void Window::arrived(const Rect& r, int from)
{
    if (from < level)
        return;
    const Rect b = Rect{(r.x0 >> level) / kTexBlock, (r.y0 >> level) / kTexBlock, (r.x1 >> level) / kTexBlock, (r.y1 >> level) / kTexBlock}.clipped(bx, by, bx + bw() - 1, by + bh() - 1);
    for (int gy = b.y0; gy <= b.y1; gy++)
        for (int gx = b.x0; gx <= b.x1; gx++)
            if (Block& x = block(gx, gy); x.from > from)
                soil(x);
}

int Window::fill(int gx, int gy, std::uint8_t* out, std::size_t row)
{
    const int lastX = t.W >> level, lastY = t.H >> level, T = t.T, part = std::min(kTexBlock, T);
    const std::size_t L = static_cast<std::size_t>(t.layers);
    int worst = level;
    for (int py = 0; py < kTexBlock; py += part)
        for (int px = 0; px < kTexBlock; px += part)
        {
            const int ox = std::min(gx * kTexBlock + px, lastX), oy = std::min(gy * kTexBlock + py, lastY);
            const Tile* tile = nullptr;
            int l = level, s = 0;
            for (; l < t.levels && !tile; l++)
            {
                s = l - level;
                tile = t.tile(l, std::min((ox >> s) / T, t.tilesX(l) - 1), std::min((oy >> s) / T, t.tilesY(l) - 1));
            }
            worst = std::max(worst, tile ? tile->level : t.levels);
            const float scale = static_cast<float>(1.0 / (2.0 * std::ldexp(t.cell, tile ? tile->level : 0)));
            for (int y = 0; y < part; y++)
            {
                std::uint8_t* p = out + static_cast<std::size_t>(py + y) * row + static_cast<std::size_t>(px) * 4;
                for (int x = 0; x < part; x++, p += 4)
                {
                    p[0] = p[1] = kind == TexNormals ? 128 : 0;
                    p[2] = kind == TexNormals ? 255 : 0;
                    p[3] = 255; // never anything else: blending and premultiplied alpha can't harm the numbers
                    if (!tile)
                        continue;
                    const int tx = (std::min(ox + x, lastX) >> s) - tile->i * T, ty = (std::min(oy + y, lastY) >> s) - tile->j * T;
                    const std::size_t at = t.at(std::min(tx, T), std::min(ty, T));
                    if (kind == TexNormals)
                    {
                        const float* z = &tile->z[at];
                        const float nx = (z[-1] - z[1]) * scale, ny = (z[-t.P] - z[t.P]) * scale;
                        const float f = 127.0f / std::sqrt(nx * nx + ny * ny + 1.0f);
                        p[0] = static_cast<std::uint8_t>(128.5f + nx * f);
                        p[1] = static_cast<std::uint8_t>(128.5f + ny * f);
                        p[2] = static_cast<std::uint8_t>(128.5f + f);
                    }
                    else if (L > 1)
                    {
                        const std::size_t first = static_cast<std::size_t>(kind) * 3 - 2;
                        for (std::size_t k = first; k < std::min(L, first + 3); k++)
                            p[k - first] = tile->w[at * L + k];
                    }
                }
            }
        }
    return worst;
}

bool Window::take(std::uint8_t* out, int& x, int& y, int& w, int& h)
{
    if (!dirty_)
        return false;
    int bestX = 0, bestY = 0;
    double best = INFINITY;
    for (int gy = by; gy < by + bh(); gy++)
        for (int gx = bx; gx < bx + bw(); gx++)
            if (block(gx, gy).dirty)
            {
                const double dx = (gx + 0.5) * kTexBlock - cx, dy = (gy + 0.5) * kTexBlock - cy, d = dx * dx + dy * dy;
                if (d < best)
                {
                    best = d;
                    bestX = gx;
                    bestY = gy;
                }
            }
    Block& b = block(bestX, bestY);
    b.from = fill(bestX, bestY, out, kTexBlock * 4);
    b.dirty = b.wrong = false;
    dirty_--;
    x = bestX % bw() * kTexBlock;
    y = bestY % bh() * kTexBlock;
    w = h = kTexBlock;
    return true;
}

void Window::takeAll(std::uint8_t* out)
{
    const std::size_t row = static_cast<std::size_t>(width) * 4;
    parallelFor(bh(), [&](int j) {
        for (int gx = bx; gx < bx + bw(); gx++)
        {
            const int gy = by + j;
            Block& b = block(gx, gy);
            b.from = fill(gx, gy, out + static_cast<std::size_t>(gy % bh() * kTexBlock) * row + static_cast<std::size_t>(gx % bw() * kTexBlock) * 4, row);
            b.dirty = b.wrong = false;
        }
    });
    dirty_ = 0;
}

} // namespace gmterrain
