#include "tr_query.h"

#include "tr_jobs.h"

namespace gmterrain
{
namespace
{

struct Place
{
    const Tile* t = nullptr;
    int x = 0, y = 0;      // the cell in the tile
    double fx = 0, fy = 0; // the point in the cell, 0..1
};

// u, v in cells. From the finest level that is loaded
Place find(const Terrain& t, double u, double v)
{
    if (!(u >= 0 && v >= 0 && u <= t.W && v <= t.H))
        return {};
    for (int l = 0; l < t.levels; l++)
    {
        const double a = std::ldexp(u, -l), b = std::ldexp(v, -l);
        const int x = std::min(static_cast<int>(a), (t.W >> l) - 1), y = std::min(static_cast<int>(b), (t.H >> l) - 1);
        if (const Tile* tile = t.tile(l, x / t.T, y / t.T))
            return {tile, x - tile->i * t.T, y - tile->j * t.T, a - x, b - y};
    }
    return {};
}

double onTriangle(const float* z, int row, double fx, double fy)
{
    const double b = static_cast<double>(z[1]), c = static_cast<double>(z[row]);
    if (fx + fy <= 1)
    {
        const double a = static_cast<double>(z[0]);
        return a + (b - a) * fx + (c - a) * fy;
    }
    const double d = static_cast<double>(z[row + 1]);
    return d + (c - d) * (1 - fx) + (b - d) * (1 - fy);
}

void gradient(const Terrain& t, const Place& p, double& gx, double& gy)
{
    const double per = 1 / (2 * std::ldexp(t.cell, p.t->level));
    double ax[4], ay[4];
    for (int k = 0; k < 4; k++)
    {
        const float* z = &p.t->z[t.at(p.x + (k & 1), p.y + (k >> 1))];
        ax[k] = (static_cast<double>(z[1]) - static_cast<double>(z[-1])) * per;
        ay[k] = (static_cast<double>(z[t.P]) - static_cast<double>(z[-t.P])) * per;
    }
    auto mix = [&p](const double* a) {
        const double top = a[0] + (a[1] - a[0]) * p.fx, low = a[2] + (a[3] - a[2]) * p.fx;
        return top + (low - top) * p.fy;
    };
    gx = mix(ax);
    gy = mix(ay);
}

bool isHole(const Terrain& t, const Tile& tile, int x, int y) { return !tile.hole.empty() && tile.hole[static_cast<std::size_t>(y * t.T + x)]; }

void weightsAt(const Terrain& t, const Place& p, double* out) // 0..255 each
{
    if (t.layers < 2)
    {
        out[0] = 255;
        return;
    }
    const std::size_t L = static_cast<std::size_t>(t.layers), row = static_cast<std::size_t>(t.P) * L;
    const std::uint8_t* w = &p.t->w[t.at(p.x, p.y) * L];
    for (std::size_t l = 0; l < L; l++)
    {
        const double top = w[l] + (w[L + l] - w[l]) * p.fx, low = w[row + l] + (w[row + L + l] - w[row + l]) * p.fx;
        out[l] = top + (low - top) * p.fy;
    }
}

double degrees(double rise) { return det_atan2(rise, 1) * (180 / kPi); }

// Goes through the squares of a grid along x + dx * s, y + dy * s for s0 <= s <= s1. f(ix, iy, from, to) returns true to stop
template <class F> bool walk(double x, double y, double dx, double dy, double s0, double s1, double size, F f)
{
    const double px = (x + dx * s0) / size, py = (y + dy * s0) / size;
    int ix = static_cast<int>(std::floor(px)), iy = static_cast<int>(std::floor(py));
    // going left from exactly on a line starts in the square on the left
    if (dx < 0 && px == ix)
        ix--;
    if (dy < 0 && py == iy)
        iy--;
    for (double s = s0;;)
    {
        const double nx = dx > 0 ? ((ix + 1) * size - x) / dx : dx < 0 ? (ix * size - x) / dx : INFINITY;
        const double ny = dy > 0 ? ((iy + 1) * size - y) / dy : dy < 0 ? (iy * size - y) / dy : INFINITY;
        const double to = std::max(s, std::min(s1, std::min(nx, ny)));
        if (f(ix, iy, s, to))
            return true;
        if (std::min(nx, ny) >= s1)
            return false;
        if (nx <= ny)
            ix += dx > 0 ? 1 : -1;
        else
            iy += dy > 0 ? 1 : -1;
        s = to;
    }
}

} // namespace

int heightAt(const Terrain& t, double x, double y, double& z)
{
    const Place p = find(t, x / t.cell, y / t.cell);
    if (!p.t)
        return -1;
    z = onTriangle(&p.t->z[t.at(p.x, p.y)], t.P, p.fx, p.fy);
    return p.t->level;
}

int slopeAt(const Terrain& t, double x, double y, double& gx, double& gy)
{
    const Place p = find(t, x / t.cell, y / t.cell);
    if (!p.t)
        return -1;
    gradient(t, p, gx, gy);
    return p.t->level;
}

bool spotAt(const Terrain& t, double x, double y, Spot& s)
{
    s = Spot();
    s.x = x;
    s.y = y;
    const Place p = find(t, x / t.cell, y / t.cell);
    if (!p.t)
        return false;
    s.level = p.t->level;
    s.z = onTriangle(&p.t->z[t.at(p.x, p.y)], t.P, p.fx, p.fy);
    double gx, gy;
    gradient(t, p, gx, gy);
    const double f = 1 / std::sqrt(gx * gx + gy * gy + 1);
    s.nx = -gx * f;
    s.ny = -gy * f;
    s.nz = f;
    s.slope = degrees(std::sqrt(gx * gx + gy * gy));
    weightsAt(t, p, s.weights);
    for (int l = 0; l < t.layers; l++)
    {
        s.weights[l] /= 255;
        if (s.weights[l] > s.weights[s.layer])
            s.layer = l;
    }
    s.hole = isHole(t, *p.t, p.x, p.y);
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Rays
// ---------------------------------------------------------------------------------------------------------------------

bool rayCast(const Terrain& t, const Ray& r, Hit& hit)
{
    // in cells, so that the tiles are whole numbers; s stays in the game's units
    const double x = r.x / t.cell, y = r.y / t.cell, dx = r.dx / t.cell, dy = r.dy / t.cell;
    double s0 = 0, s1 = r.length;
    auto clip = [&](double p, double d, double end) {
        if (d == 0)
            return p >= 0 && p <= end;
        const double a = -p / d, b = (end - p) / d;
        s0 = std::max(s0, std::min(a, b));
        s1 = std::min(s1, std::max(a, b));
        return s0 <= s1;
    };
    if (!clip(x, dx, t.W) || !clip(y, dy, t.H))
        return false;

    // Which side of the land the ray is on: 1 above, -1 below, 0 not known yet. It is never forgotten between two cells, so a ray can't slip
    // through where they meet
    int side = 0;
    bool touching = false; // it started exactly on the ground
    double found = -1, start = s0;
    bool below = false;
    const Tile* at = nullptr;
    int cellX = 0, cellY = 0;
    bool second = false;
    auto look = [&](double s, double above, double before, double beforeS) { // true = the land was crossed
        const int now = above > 0 ? 1 : above < 0 ? -1 : 0;
        if (side == 0)
        {
            if (touching && now < 0)
            {
                found = start;
                return true;
            }
            if (now == 0 && !touching)
            {
                touching = true;
                start = s;
            }
            touching = touching && now == 0;
            side = now;
            return false;
        }
        if (now == side)
            return false;
        found = before != above && before * side > 0 ? beforeS + (s - beforeS) * (before / (before - above)) : s;
        below = side < 0;
        return true;
    };

    const bool any = walk(x, y, dx, dy, s0, s1, t.T, [&](int ti, int tj, double a0, double a1) {
        ti = std::min(std::max(ti, 0), t.tilesX(0) - 1);
        tj = std::min(std::max(tj, 0), t.tilesY(0) - 1);
        const Tile* tile = nullptr;
        for (int l = 0; l < t.levels && !tile; l++)
            tile = t.tile(l, ti >> l, tj >> l);
        if (!tile)
        {
            side = 0;
            touching = false;
            return false;
        }
        const int l = tile->level;
        const double step = std::ldexp(1.0, l), ox = static_cast<double>(tile->i) * t.T * step, oy = static_cast<double>(tile->j) * t.T * step;
        auto skip = [&](double b0, double b1, float lo, float hi) { // all above or all below
            const double z0 = r.z + r.dz * b0, z1 = r.z + r.dz * b1;
            const int where = std::min(z0, z1) > static_cast<double>(hi) ? 1 : std::max(z0, z1) < static_cast<double>(lo) ? -1 : 0;
            if (where == 0 || touching || (side != 0 && side != where))
                return false; // if the side differs it has just been crossed: the cells will find out
            if (tile->hole.empty())
                side = where;
            return true;
        };
        if (skip(a0, a1, tile->minZ, tile->maxZ))
            return false;
        const int lastX = std::min(t.T, (t.W >> l) - tile->i * t.T) - 1, lastY = std::min(t.T, (t.H >> l) - tile->j * t.T) - 1, blocks = t.T / kBlock;
        return walk(x - ox, y - oy, dx, dy, a0, a1, kBlock * step, [&](int bi, int bj, double b0, double b1) {
            bi = std::min(std::max(bi, 0), lastX / kBlock);
            bj = std::min(std::max(bj, 0), lastY / kBlock);
            const float* range = &tile->blocks[static_cast<std::size_t>(bj * blocks + bi) * 2];
            if (skip(b0, b1, range[0], range[1]))
                return false;
            return walk(x - ox, y - oy, dx, dy, b0, b1, step, [&](int cx, int cy, double c0, double c1) {
                cx = std::min(std::max(cx, 0), lastX);
                cy = std::min(std::max(cy, 0), lastY);
                if (isHole(t, *tile, cx, cy))
                {
                    side = 0;
                    touching = false;
                    return false;
                }
                const float* z = &tile->z[t.at(cx, cy)];
                auto above = [&](double s) {
                    const double fx = (x + dx * s - ox) / step - cx, fy = (y + dy * s - oy) / step - cy;
                    return r.z + r.dz * s - onTriangle(z, t.P, std::min(std::max(fx, 0.0), 1.0), std::min(std::max(fy, 0.0), 1.0));
                };
                // straight on each of the two triangles: the border between them is where fx + fy = 1
                const double d0 = (x + dx * c0 - ox + y + dy * c0 - oy) / step - cx - cy, d1 = (x + dx * c1 - ox + y + dy * c1 - oy) / step - cx - cy;
                at = tile;
                cellX = cx;
                cellY = cy;
                double last = above(c0), lastS = c0;
                second = d0 > 1 || (d0 == 1 && d1 > 1);
                if (look(c0, last, last, c0))
                    return true;
                if ((d0 - 1) * (d1 - 1) < 0)
                {
                    const double c = c0 + (c1 - c0) * ((1 - d0) / (d1 - d0)), f = above(c);
                    if (look(c, f, last, lastS))
                        return true;
                    last = f;
                    lastS = c;
                    second = d1 > 1;
                }
                return look(c1, above(c1), last, lastS);
            });
        });
    });
    if (!any)
        return false;
    const double z = r.z + r.dz * found;
    spotAt(t, std::min(std::max(r.x + r.dx * found, 0.0), t.W * t.cell), std::min(std::max(r.y + r.dy * found, 0.0), t.H * t.cell), hit);
    hit.z = z;
    hit.distance = found;
    hit.below = below;
    const float* c = &at->z[t.at(cellX, cellY)];
    const double size = std::ldexp(t.cell, at->level);
    const double gx = second ? static_cast<double>(c[t.P + 1]) - static_cast<double>(c[t.P]) : static_cast<double>(c[1]) - static_cast<double>(c[0]);
    const double gy = second ? static_cast<double>(c[t.P + 1]) - static_cast<double>(c[1]) : static_cast<double>(c[t.P]) - static_cast<double>(c[0]);
    const double f = 1 / std::sqrt(gx * gx + gy * gy + size * size);
    hit.fx = -gx * f;
    hit.fy = -gy * f;
    hit.fz = size * f;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Things on the land
// ---------------------------------------------------------------------------------------------------------------------

bool scatter(const Terrain& t, double x0, double y0, double x1, double y1, const Scatter& s, std::size_t most, std::vector<Thing>& out)
{
    x0 = std::max(x0, 0.0);
    y0 = std::max(y0, 0.0);
    x1 = std::min(x1, t.W * t.cell);
    y1 = std::min(y1, t.H * t.cell);
    out.clear();
    if (!(x1 > x0 && y1 > y0))
        return true;
    const Rect points = {static_cast<int>(x0 / t.cell), static_cast<int>(y0 / t.cell), std::min(t.W, static_cast<int>(x1 / t.cell) + 1), std::min(t.H, static_cast<int>(y1 / t.cell) + 1)};
    if (!t.loaded(points))
        return false;
    const int gx0 = static_cast<int>(x0 / s.spacing), gy0 = static_cast<int>(y0 / s.spacing), gx1 = static_cast<int>(x1 / s.spacing), gy1 = static_cast<int>(y1 / s.spacing);
    std::vector<std::vector<Thing>> rows(static_cast<std::size_t>(gy1 - gy0 + 1));
    parallelFor(static_cast<int>(rows.size()), [&](int k) {
        const int gy = gy0 + k;
        auto& row = rows[static_cast<std::size_t>(k)];
        for (int gx = gx0; gx <= gx1; gx++)
        {
            auto chance = [&](std::uint32_t n) { return unit(hash32(s.seed, gx, gy, n)); };
            const double x = (gx + 0.5 + (chance(1) - 0.5) * s.jitter) * s.spacing, y = (gy + 0.5 + (chance(2) - 0.5) * s.jitter) * s.spacing;
            if (x < x0 || y < y0 || x >= x1 || y >= y1)
                continue;
            double p = s.density;
            if (s.clump > 0)
                p *= 1 - s.clump + s.clump * smooth((noise2(x / s.clumpSize, y / s.clumpSize, s.seed ^ 0x51ED27u) + 0.2) * 2.5);
            const double lot = chance(3);
            if (lot >= p)
                continue;
            const Place at = find(t, x / t.cell, y / t.cell);
            if (isHole(t, *at.t, at.x, at.y))
                continue;
            const double z = onTriangle(&at.t->z[t.at(at.x, at.y)], t.P, at.fx, at.fy);
            if (z < s.lowZ || z > s.highZ)
                continue;
            double ax, ay;
            gradient(t, at, ax, ay);
            const double rise = std::sqrt(ax * ax + ay * ay);
            if (s.lowSlope > 0 || s.highSlope < 90)
            {
                const double d = degrees(rise);
                if (d < s.lowSlope || d > s.highSlope)
                    continue;
            }
            if (s.layer >= 0)
            {
                double w[kMaxLayers];
                weightsAt(t, at, w);
                if (w[s.layer] < s.least * 255 || lot >= p * (w[s.layer] / 255))
                    continue;
            }
            const double f = 1 / std::sqrt(rise * rise + 1);
            row.push_back({static_cast<float>(x), static_cast<float>(y), static_cast<float>(z - s.sink), static_cast<float>(s.lowScale + (s.highScale - s.lowScale) * chance(4)),
                static_cast<float>(chance(5) * 360), static_cast<float>(-ax * f), static_cast<float>(-ay * f), static_cast<float>(chance(6))});
        }
    });
    for (const auto& r : rows)
        out.insert(out.end(), r.begin(), r.begin() + static_cast<std::ptrdiff_t>(std::min(r.size(), most - out.size())));
    return true;
}

void bake(const std::uint8_t* model, std::size_t vertices, std::size_t stride, bool normals, const std::uint8_t* things, std::size_t count, double lean, std::vector<std::uint8_t>& out)
{
    out.resize(vertices * stride * count);
    parallelFor(static_cast<int>(count), [&](int k) {
        const Thing h = get<Thing>(things + static_cast<std::size_t>(k) * sizeof(Thing));
        const double a = static_cast<double>(h.angle) * (kPi / 180), c = det_cos(a), s = det_sin(a), size = static_cast<double>(h.scale);
        // up goes from straight up to the ground's normal. The other two axes: the model's, turned, made square to it
        const double ux = static_cast<double>(h.nx) * lean, uy = static_cast<double>(h.ny) * lean, uz = std::sqrt(std::max(0.0, 1 - ux * ux - uy * uy));
        const double dot = c * ux + s * uy;
        double ax = c - ux * dot, ay = s - uy * dot, az = -uz * dot;
        const double f = 1 / std::sqrt(std::max(1e-12, ax * ax + ay * ay + az * az));
        ax *= f;
        ay *= f;
        az *= f;
        const double bx = uy * az - uz * ay, by = uz * ax - ux * az, bz = ux * ay - uy * ax;
        auto turn = [&](const std::uint8_t* from, std::uint8_t* to, double scale, double px, double py, double pz) {
            const double x = static_cast<double>(get<float>(from)) * scale, y = static_cast<double>(get<float>(from + 4)) * scale, z = static_cast<double>(get<float>(from + 8)) * scale;
            put(to, static_cast<float>(ax * x + bx * y + ux * z + px));
            put(to + 4, static_cast<float>(ay * x + by * y + uy * z + py));
            put(to + 8, static_cast<float>(az * x + bz * y + uz * z + pz));
        };
        std::uint8_t* to = out.data() + static_cast<std::size_t>(k) * vertices * stride;
        std::memcpy(to, model, vertices * stride);
        for (std::size_t v = 0; v < vertices; v++)
        {
            turn(model + v * stride, to + v * stride, size, static_cast<double>(h.x), static_cast<double>(h.y), static_cast<double>(h.z));
            if (normals)
                turn(model + v * stride + 12, to + v * stride + 12, 1, 0, 0, 0);
        }
    });
}

int landMesh(const Terrain& t, const Rect& cells, int step, int parts, std::vector<std::uint8_t>& out)
{
    const int nx = cells.w() / step, ny = cells.h() / step;
    std::vector<std::uint8_t> hole(static_cast<std::size_t>(cells.w()) * static_cast<std::size_t>(cells.h()));
    t.readHoles(cells, hole.data());
    auto isOpen = [&](int x, int y) { // a big cell is open if one of its cells is
        for (int j = 0; j < step; j++)
            for (int i = 0; i < step; i++)
                if (!hole[static_cast<std::size_t>((y * step + j) * cells.w() + x * step + i)])
                    return true;
        return false;
    };
    std::size_t open = 0;
    for (int y = 0; y < ny; y++)
        for (int x = 0; x < nx; x++)
            open += isOpen(x, y) ? 1 : 0;
    const std::size_t stride = 12 + (parts & MeshNormal ? 12u : 0u) + (parts & MeshWeights ? 4u : 0u) + (parts & MeshTexcoord ? 8u : 0u);
    if (open * 6 * stride > 0x7fffffffu)
        return fail(OutOfMemory, "the mesh would need more than 2 GB: take a smaller area or a larger step");
    out.resize(open * 6 * stride);
    std::uint8_t* p = out.data();
    auto vertex = [&](int x, int y) {
        const double wx = x * t.cell, wy = y * t.cell;
        put(p, static_cast<float>(wx));
        put(p + 4, static_cast<float>(wy));
        put(p + 8, t.height(x, y));
        p += 12;
        if (parts & MeshNormal)
        {
            double gx = 0, gy = 0;
            slopeAt(t, wx, wy, gx, gy);
            const double f = 1 / std::sqrt(gx * gx + gy * gy + 1);
            put(p, static_cast<float>(-gx * f));
            put(p + 4, static_cast<float>(-gy * f));
            put(p + 8, static_cast<float>(f));
            p += 12;
        }
        if (parts & MeshWeights)
        {
            const std::uint8_t* w = t.layers > 1 ? t.weights(x, y) : nullptr;
            for (int l = 1; l < 4; l++)
                *p++ = l < t.layers ? w[l] : std::uint8_t(0);
            *p++ = 255;
        }
        if (parts & MeshTexcoord)
        {
            put(p, static_cast<float>(x));
            put(p + 4, static_cast<float>(y));
            p += 8;
        }
    };
    for (int y = 0; y < ny; y++)
        for (int x = 0; x < nx; x++)
        {
            if (!isOpen(x, y))
                continue;
            const int x0 = cells.x0 + x * step, y0 = cells.y0 + y * step, x1 = x0 + step, y1 = y0 + step;
            vertex(x0, y0);
            vertex(x1, y0);
            vertex(x0, y1);
            vertex(x1, y0);
            vertex(x1, y1);
            vertex(x0, y1);
        }
    return static_cast<int>(open * 6);
}

} // namespace gmterrain
