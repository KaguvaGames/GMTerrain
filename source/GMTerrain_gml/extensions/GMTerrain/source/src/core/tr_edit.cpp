#include "tr_edit.h"

#include "tr_jobs.h"

#include <atomic>

namespace gmterrain
{
namespace
{

// true: there is something to do and it is loaded. Otherwise `result` is the answer
bool reach(Terrain& t, const Rect& points, int& result)
{
    result = 0;
    if (points.empty())
        return false;
    if (t.loaded(points))
        return true;
    for (int j = points.y0 / t.T; j <= std::min(points.y1 / t.T, t.tilesY(0) - 1); j++)
        for (int i = points.x0 / t.T; i <= std::min(points.x1 / t.T, t.tilesX(0) - 1); i++)
            t.request(0, i, j, true);
    result = fail(NotLoaded, "this part of the map is not loaded yet");
    return false;
}

struct Patch // heights to work on
{
    Rect r;
    std::vector<float> z;
    Patch(const Terrain& t, const Rect& points) : r(points), z(static_cast<std::size_t>(points.w()) * static_cast<std::size_t>(points.h())) { t.readHeights(r, z.data()); }
    float& at(int x, int y) { return z[static_cast<std::size_t>(y - r.y0) * static_cast<std::size_t>(r.w()) + static_cast<std::size_t>(x - r.x0)]; }
};

float bounded(double z) { return static_cast<float>(std::min(1e30, std::max(-1e30, z))); }

// f(x, y, weight, height) -> new height
template <class F> int each(Terrain& t, const Brush& b, F f)
{
    const Rect r = b.points(t);
    int result;
    if (!reach(t, r, result))
        return result;
    Patch p(t, r);
    for (int y = r.y0; y <= r.y1; y++)
        for (int x = r.x0; x <= r.x1; x++)
            if (const double w = b.weight(x * t.cell, y * t.cell); w > 0)
            {
                float& z = p.at(x, y);
                z = bounded(f(x, y, w, static_cast<double>(z)));
                result++;
            }
    t.writeHeights(r, p.z.data(), true);
    return result;
}

double band(double v, double low, double high, double fade)
{
    if (fade <= 0)
        return v >= low && v <= high ? 1 : 0;
    return smooth((v - low) / fade + 0.5) * smooth((high - v) / fade + 0.5);
}

} // namespace

double Brush::weight(double px, double py) const
{
    const double dx = px - x, dy = py - y, q = std::sqrt(dx * dx + dy * dy) / radius;
    if (q >= 1)
        return 0;
    return q <= hardness ? 1 : 1 - smooth((q - hardness) / (1 - hardness));
}

Rect Brush::points(const Terrain& t) const
{
    auto whole = [](double v) { return static_cast<int>(std::min(1e9, std::max(-1e9, v))); };
    return Rect{whole(std::ceil((x - radius) / t.cell)), whole(std::ceil((y - radius) / t.cell)), whole(std::floor((x + radius) / t.cell)), whole(std::floor((y + radius) / t.cell))}.clipped(0, 0, t.W, t.H);
}

Rect Brush::cells(const Terrain& t) const
{
    auto whole = [](double v) { return static_cast<int>(std::min(1e9, std::max(-1e9, std::floor(v)))); };
    return Rect{whole((x - radius) / t.cell), whole((y - radius) / t.cell), whole((x + radius) / t.cell), whole((y + radius) / t.cell)}.clipped(0, 0, t.W - 1, t.H - 1);
}

int raise(Terrain& t, const Brush& b, double amount)
{
    return each(t, b, [=](int, int, double w, double z) { return z + w * amount; });
}

int flatten(Terrain& t, const Brush& b, double height, double strength)
{
    return each(t, b, [=](int, int, double w, double z) { return z + (height - z) * (w * strength); });
}

int roughen(Terrain& t, const Brush& b, double amount, double size, std::uint32_t seed)
{
    const double per = t.cell / size;
    return each(t, b, [=](int x, int y, double w, double z) { return z + fractal2(x * per, y * per, seed, 4) * w * amount; });
}

int smoothen(Terrain& t, const Brush& b, double strength)
{
    const Rect r = b.points(t);
    const int k = std::max(1, std::min(16, static_cast<int>(b.radius / t.cell / 8)));
    const Rect wide = r.empty() ? r : r.grown(k).clipped(0, 0, t.W, t.H);
    int result;
    if (!reach(t, wide, result))
        return result;
    // the mean of the square around each point, first along x, then along y
    Patch from(t, wide);
    const std::ptrdiff_t w = wide.w(), h = wide.h();
    std::vector<double> line(from.z.size()), mean(from.z.size());
    auto blur = [k](auto read, auto write, std::ptrdiff_t n) {
        for (std::ptrdiff_t i = 0; i < n; i++)
        {
            double sum = 0;
            const std::ptrdiff_t a = std::max<std::ptrdiff_t>(0, i - k), e = std::min(n - 1, i + k);
            for (std::ptrdiff_t m = a; m <= e; m++)
                sum += read(m);
            write(i, sum / static_cast<double>(e - a + 1));
        }
    };
    for (std::ptrdiff_t y = 0; y < h; y++)
    {
        const float* in = from.z.data() + y * w;
        double* out = line.data() + y * w;
        blur([in](std::ptrdiff_t x) { return static_cast<double>(in[x]); }, [out](std::ptrdiff_t x, double v) { out[x] = v; }, w);
    }
    for (std::ptrdiff_t x = 0; x < w; x++)
    {
        const double* in = line.data() + x;
        double* out = mean.data() + x;
        blur([in, w](std::ptrdiff_t y) { return in[y * w]; }, [out, w](std::ptrdiff_t y, double v) { out[y * w] = v; }, h);
    }
    return each(t, b, [&](int x, int y, double f, double z) { return z + (mean[static_cast<std::size_t>((y - wide.y0) * w + x - wide.x0)] - z) * (f * strength); });
}

void addLayer(std::uint8_t* w, int layers, int layer, double strength)
{
    const int old = w[layer], rest = 255 - old;
    const int now = rest - std::min(rest, static_cast<int>(std::ceil(rest * strength - 1e-9))); // at least one step, so that soft strokes arrive
    if (now >= rest)
        return;
    int sum = 0, given = 0;
    for (int l = 0; l < layers; l++)
        if (l != layer)
        {
            sum += w[l];
            const int part = sum * now / rest;
            w[l] = static_cast<std::uint8_t>(part - given);
            given = part;
        }
    w[layer] = static_cast<std::uint8_t>(255 - now);
}

int paint(Terrain& t, const Brush& b, int layer, double strength)
{
    const Rect r = b.points(t);
    int result;
    if (!reach(t, r, result))
        return result;
    std::vector<std::uint8_t> w(static_cast<std::size_t>(r.w()) * static_cast<std::size_t>(r.h()) * static_cast<std::size_t>(t.layers));
    t.readWeights(r, w.data());
    std::uint8_t* p = w.data();
    for (int y = r.y0; y <= r.y1; y++)
        for (int x = r.x0; x <= r.x1; x++, p += t.layers)
            if (const double f = b.weight(x * t.cell, y * t.cell); f > 0)
            {
                addLayer(p, t.layers, layer, f * strength);
                result++;
            }
    t.writeWeights(r, w.data(), true);
    return result;
}

int dig(Terrain& t, const Brush& b, bool hole)
{
    const Rect r = b.cells(t);
    int result;
    if (!reach(t, r, result))
        return result;
    std::vector<std::uint8_t> h(static_cast<std::size_t>(r.w()) * static_cast<std::size_t>(r.h()));
    t.readHoles(r, h.data());
    std::uint8_t* p = h.data();
    bool any = false;
    for (int y = r.y0; y <= r.y1; y++)
        for (int x = r.x0; x <= r.x1; x++, p++)
            if (b.weight((x + 0.5) * t.cell, (y + 0.5) * t.cell) > 0)
            {
                result++;
                any = any || *p != (hole ? 1 : 0);
                *p = hole ? 1 : 0;
            }
    if (any)
        t.writeHoles(r, h.data(), true);
    return result;
}

int stamp(Terrain& t, const float* shape, int w, int h, double x, double y, double sizeX, double sizeY, double angle, double amount, StampMode mode)
{
    const double a = angle * (kPi / 180), c = det_cos(a), s = det_sin(a);
    Brush box;
    box.x = x;
    box.y = y;
    box.radius = (std::abs(c) * sizeX + std::abs(s) * sizeY) / 2;
    Rect r = box.points(t);
    box.radius = (std::abs(s) * sizeX + std::abs(c) * sizeY) / 2;
    const Rect ry = box.points(t);
    r.y0 = ry.y0;
    r.y1 = ry.y1;
    int result;
    if (!reach(t, r, result))
        return result;
    Patch p(t, r);
    auto at = [&](int i, int j) { return static_cast<double>(shape[static_cast<std::size_t>(std::min(j, h - 1)) * static_cast<std::size_t>(w) + static_cast<std::size_t>(std::min(i, w - 1))]); };
    for (int py = r.y0; py <= r.y1; py++)
        for (int px = r.x0; px <= r.x1; px++)
        {
            const double dx = px * t.cell - x, dy = py * t.cell - y;
            const double u = ((dx * c + dy * s) / sizeX + 0.5) * (w - 1), v = ((dy * c - dx * s) / sizeY + 0.5) * (h - 1);
            if (u < 0 || v < 0 || u > w - 1 || v > h - 1)
                continue;
            const int iu = static_cast<int>(u), iv = static_cast<int>(v);
            const double fu = u - iu, fv = v - iv;
            const double top = at(iu, iv) + (at(iu + 1, iv) - at(iu, iv)) * fu, low = at(iu, iv + 1) + (at(iu + 1, iv + 1) - at(iu, iv + 1)) * fu;
            const double value = (top + (low - top) * fv) * amount;
            float& z = p.at(px, py);
            const double old = static_cast<double>(z);
            z = bounded(mode == StampAdd ? old + value : mode == StampHighest ? std::max(old, value) : mode == StampLowest ? std::min(old, value) : value);
            result++;
        }
    t.writeHeights(r, p.z.data(), true);
    return result;
}

// ---------------------------------------------------------------------------------------------------------------------
// Erosion by rain: each drop runs downhill, takes soil where it is fast and leaves it where it slows down
// ---------------------------------------------------------------------------------------------------------------------

int erode(Terrain& t, const Rect& r, const Erosion& e, const Brush* only)
{
    int result;
    if (!reach(t, r, result))
        return result;
    const int w = r.w(), h = r.h();
    if (w < 4 || h < 4)
        return 0;
    Patch p(t, r);
    std::vector<double> z(p.z.size());
    for (std::size_t k = 0; k < z.size(); k++)
        z[k] = static_cast<double>(p.z[k]) / t.cell;
    // what a drop takes comes from a round area, so that it doesn't cut lines of one point
    struct Near
    {
        int x, y;
        double w;
    };
    std::vector<Near> near;
    double all = 0;
    for (int y = -e.radius; y <= e.radius; y++)
        for (int x = -e.radius; x <= e.radius; x++)
            if (const double f = e.radius + 1 - std::sqrt(static_cast<double>(x * x + y * y)); f > 0)
            {
                near.push_back({x, y, f});
                all += f;
            }
    for (Near& n : near)
        n.w /= all;
    auto at = [&](int x, int y) -> double& { return z[static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x)]; };
    struct Look
    {
        double z, gx, gy;
    };
    auto look = [&](double x, double y) {
        const int ix = static_cast<int>(x), iy = static_cast<int>(y);
        const double fx = x - ix, fy = y - iy, a = at(ix, iy), b = at(ix + 1, iy), c = at(ix, iy + 1), d = at(ix + 1, iy + 1);
        return Look{a * (1 - fx) * (1 - fy) + b * fx * (1 - fy) + c * (1 - fx) * fy + d * fx * fy, (b - a) * (1 - fy) + (d - c) * fy, (c - a) * (1 - fx) + (d - b) * fx};
    };
    for (int n = 0; n < e.drops; n++)
    {
        double x = unit(hash32(e.seed, n, 1)) * (w - 1.001), y = unit(hash32(e.seed, n, 2)) * (h - 1.001);
        if (only && only->weight((r.x0 + x) * t.cell, (r.y0 + y) * t.cell) <= 0)
            continue;
        double dx = 0, dy = 0, fast = 1, water = 1, soil = 0;
        for (int k = 0; k < e.life; k++)
        {
            const int ix = static_cast<int>(x), iy = static_cast<int>(y);
            const double fx = x - ix, fy = y - iy;
            const Look here = look(x, y);
            dx = dx * e.inertia - here.gx * (1 - e.inertia);
            dy = dy * e.inertia - here.gy * (1 - e.inertia);
            const double len = std::sqrt(dx * dx + dy * dy);
            if (len < 1e-9)
                break;
            dx /= len;
            dy /= len;
            x += dx;
            y += dy;
            if (x < 0 || y < 0 || x >= w - 1.001 || y >= h - 1.001)
                break;
            const double drop = look(x, y).z - here.z; // < 0 downhill
            const double room = std::max(-drop, e.least) * fast * water * e.capacity;
            if (soil > room || drop > 0)
            {
                const double leave = drop > 0 ? std::min(drop, soil) : (soil - room) * e.deposit; // fills the pit it would have to climb out of
                soil -= leave;
                at(ix, iy) += leave * (1 - fx) * (1 - fy);
                at(ix + 1, iy) += leave * fx * (1 - fy);
                at(ix, iy + 1) += leave * (1 - fx) * fy;
                at(ix + 1, iy + 1) += leave * fx * fy;
            }
            else
            {
                const double take = std::min((room - soil) * e.erode, -drop);
                for (const Near& m : near)
                {
                    const int ax = ix + m.x, ay = iy + m.y;
                    if (ax >= 0 && ay >= 0 && ax < w && ay < h)
                    {
                        at(ax, ay) -= take * m.w;
                        soil += take * m.w;
                    }
                }
            }
            fast = std::sqrt(std::max(0.0, fast * fast - drop * e.gravity));
            water *= 1 - e.evaporate;
        }
    }
    // softly into the land around it; the borders of the map itself need no fade
    const int fade = std::max(1, std::min(16, std::min(w, h) / 8));
    for (int y = 0; y < h; y++)
        for (int x = 0; x < w; x++)
        {
            int d = fade;
            if (r.x0 > 0)
                d = std::min(d, x);
            if (r.y0 > 0)
                d = std::min(d, y);
            if (r.x1 < t.W)
                d = std::min(d, w - 1 - x);
            if (r.y1 < t.H)
                d = std::min(d, h - 1 - y);
            const double f = only ? only->weight((r.x0 + x) * t.cell, (r.y0 + y) * t.cell) : smooth(static_cast<double>(d) / fade);
            float& height = p.at(r.x0 + x, r.y0 + y);
            const double old = static_cast<double>(height);
            height = bounded(old + (at(x, y) * t.cell - old) * f);
        }
    t.writeHeights(r, p.z.data(), true);
    return w * h;
}

// ---------------------------------------------------------------------------------------------------------------------
// Rules
// ---------------------------------------------------------------------------------------------------------------------

int applyRules(Terrain& t, const Rect& r)
{
    int result;
    if (!reach(t, r, result))
        return result;
    if (t.layers < 2)
        return fail(InvalidArgument, "this map has only one layer: create it with more to paint");
    const std::size_t L = static_cast<std::size_t>(t.layers);
    std::vector<std::uint8_t> out(static_cast<std::size_t>(r.w()) * static_cast<std::size_t>(r.h()) * L);
    const double per = 1 / (2 * t.cell);
    parallelFor(r.h(), [&](int row) {
        const int y = r.y0 + row;
        std::uint8_t* w = &out[static_cast<std::size_t>(row) * static_cast<std::size_t>(r.w()) * L];
        for (int x = r.x0; x <= r.x1; x++, w += L)
        {
            const Tile* tile = t.pointTile(x, y);
            const float* z = &tile->z[t.at(x - tile->i * t.T, y - tile->j * t.T)];
            const double gx = (static_cast<double>(z[1]) - static_cast<double>(z[-1])) * per, gy = (static_cast<double>(z[t.P]) - static_cast<double>(z[-t.P])) * per;
            const double slope = det_atan2(std::sqrt(gx * gx + gy * gy), 1) * (180 / kPi);
            w[0] = 255;
            for (const Rule& u : t.rules)
            {
                const double wobble = u.wobble != 0 ? fractal2(x * t.cell / u.wobbleSize, y * t.cell / u.wobbleSize, u.seed, 3) * u.wobble : 0;
                const double f = u.strength * band(static_cast<double>(*z) + wobble, u.lowZ, u.highZ, u.fadeZ) * band(slope, u.lowSlope, u.highSlope, u.fadeSlope);
                if (f > 0)
                    addLayer(w, t.layers, u.layer, std::min(1.0, f));
            }
        }
    });
    t.writeWeights(r, out.data(), true);
    return r.w() * r.h();
}

// ---------------------------------------------------------------------------------------------------------------------
// Height maps from elsewhere
// ---------------------------------------------------------------------------------------------------------------------

std::size_t valueBytes(int format) { return format == ValueF32 ? 4 : format == ValueU8 ? 1 : 2; }

int importHeights(Terrain& t, const std::uint8_t* d, ValueFormat format, int w, int h, double low, double high, const Rect& r)
{
    int result;
    if (!reach(t, r, result))
        return result;
    const double scale = (high - low) / (format == ValueF32 ? 1 : format == ValueU8 ? 255 : format == ValueS16 ? 32767 : 65535);
    auto value = [&](int x, int y) {
        const std::size_t k = static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x);
        switch (format)
        {
        case ValueF32: return static_cast<double>(get<float>(d + k * 4));
        case ValueU16: return static_cast<double>(get<std::uint16_t>(d + k * 2));
        case ValueS16: return static_cast<double>(get<std::int16_t>(d + k * 2));
        case ValueU16Big: return static_cast<double>(d[k * 2] << 8 | d[k * 2 + 1]);
        case ValueU8: break;
        }
        return static_cast<double>(d[k]);
    };
    std::vector<float> z(static_cast<std::size_t>(r.w()) * static_cast<std::size_t>(r.h()));
    const double sx = r.w() > 1 ? static_cast<double>(w - 1) / (r.w() - 1) : 0, sy = r.h() > 1 ? static_cast<double>(h - 1) / (r.h() - 1) : 0;
    std::atomic<bool> bad{false};
    parallelFor(r.h(), [&](int row) {
        const double v = row * sy;
        const int iv = std::min(static_cast<int>(v), h - 1), jv = std::min(iv + 1, h - 1);
        float* out = &z[static_cast<std::size_t>(row) * static_cast<std::size_t>(r.w())];
        for (int x = 0; x < r.w(); x++)
        {
            const double u = x * sx;
            const int iu = std::min(static_cast<int>(u), w - 1), ju = std::min(iu + 1, w - 1);
            const double fu = u - iu, fv = v - iv;
            double n = value(iu, iv);
            if (fu > 0 || fv > 0)
            {
                const double b = value(ju, iv), c = value(iu, jv), e = value(ju, jv);
                const double top = n + (b - n) * fu, bottom = c + (e - c) * fu;
                n = top + (bottom - top) * fv;
            }
            out[x] = static_cast<float>(low + n * scale);
            if (!std::isfinite(out[x]))
                bad = true;
        }
    });
    if (bad)
        return fail(InvalidData, "the heights contain values that are not numbers");
    t.writeHeights(r, z.data(), true);
    return r.w() * r.h();
}

} // namespace gmterrain
