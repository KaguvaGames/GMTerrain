// Checks src/core against a slow reference that keeps the whole land in plain arrays and looks at every triangle.
// tests/build_core_test.sh builds and runs it. The last lines are checksums: they must be the same on every platform.
#include "tr_edit.h"
#include "tr_file.h"
#include "tr_jobs.h"
#include "tr_query.h"
#include "tr_view.h"
#include "tr_window.h"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <set>

using namespace gmterrain;

static int gPass = 0, gFail = 0;
static void check(bool ok, const std::string& what)
{
    (ok ? gPass : gFail)++;
    if (!ok)
        std::printf("FAIL %s   [%s]\n", what.c_str(), lastError().text.c_str());
}
static double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static std::uint32_t gRandom = 12345;
static double rnd() { return unit(gRandom = hash32(gRandom, 1, 2)); }
static double rnd(double a, double b) { return a + (b - a) * rnd(); }

struct Ref
{
    int W, H, L;
    double cell;
    std::vector<float> z;
    std::vector<std::uint8_t> w, hole;
    Ref(int a, int b, int l, double c) : W(a), H(b), L(l), cell(c), z(size_t((a + 1) * (b + 1))), w(z.size() * size_t(l)), hole(size_t(a * b))
    {
        for (size_t k = 0; k < z.size(); k++)
            w[k * size_t(l)] = 255;
    }
    float& at(int x, int y) { return z[size_t(y * (W + 1) + x)]; }
    std::uint8_t* wat(int x, int y) { return &w[size_t(y * (W + 1) + x) * size_t(L)]; }
};

// every copy of every point in every tile
static bool same(Terrain& t, Ref& r, const char* what)
{
    int bad = 0;
    t.eachLoaded([&](const Tile& k) {
        const int s = 1 << k.level;
        float lo = INFINITY, hi = -INFINITY;
        for (int y = -1; y <= t.T + 1; y++)
            for (int x = -1; x <= t.T + 1; x++)
            {
                const int gx = (k.i * t.T + x) * s, gy = (k.j * t.T + y) * s;
                if (gx < 0 || gy < 0 || gx > t.W || gy > t.H)
                    continue;
                const float z = k.z[t.at(x, y)];
                bad += z != r.at(gx, gy);
                if (t.layers > 1)
                    bad += std::memcmp(&k.w[t.at(x, y) * size_t(t.layers)], r.wat(gx, gy), size_t(t.layers)) != 0;
                if (x >= 0 && y >= 0 && x <= t.T && y <= t.T)
                {
                    lo = std::min(lo, z);
                    hi = std::max(hi, z);
                    if (x < t.T && y < t.T && gx < t.W && gy < t.H)
                        bad += (k.hole.empty() ? 0 : k.hole[size_t(y * t.T + x)]) != r.hole[size_t((gy + s - 1) * r.W + gx + s - 1)];
                }
            }
        bad += lo != k.minZ || hi != k.maxZ || lo < t.boundLow || hi > t.boundHigh;
    });
    check(bad == 0, std::string("all tiles are right: ") + what + " (" + std::to_string(bad) + " wrong)");
    return bad == 0;
}

static void fillNoise(Terrain& t, Ref& r, double high, double size)
{
    for (int y = 0; y <= r.H; y++)
        for (int x = 0; x <= r.W; x++)
            r.at(x, y) = float(fractal2(x * r.cell / size, y * r.cell / size, 7, 6) * high);
    check(importHeights(t, reinterpret_cast<const std::uint8_t*>(r.z.data()), ValueF32, r.W + 1, r.H + 1, 0, 1, {0, 0, r.W, r.H}) == int(r.z.size()), "import of heights");
}

static void testEdits(int W, int H, int T, int L)
{
    Terrain t(W, H, T, L, 1.5);
    t.createAll();
    Ref r(W, H, L, 1.5);
    same(t, r, "new");
    fillNoise(t, r, 60, 90);
    same(t, r, "after the import");
    const std::uint32_t clean = t.checksum();
    std::vector<std::uint32_t> sums = {clean};
    for (int n = 0; n < 60; n++)
    {
        Brush b;
        b.x = rnd(-10, W * 1.5 + 10);
        b.y = rnd(-10, H * 1.5 + 10);
        b.radius = rnd(1, 40);
        b.hardness = n % 3 ? rnd() : 0;
        t.strokeBegin();
        for (int part = 0; part < 2; part++, b.x += 9)
        {
            const double amount = rnd(-10, 10);
            const int kind = n % 5, layer = L > 1 ? int(rnd() * L) : 0;
            int got = 0, want = 0;
            const Ref old = r;
            auto each = [&](auto f) {
                for (int y = 0; y <= H; y++)
                    for (int x = 0; x <= W; x++)
                    {
                        const double d = std::sqrt((x * 1.5 - b.x) * (x * 1.5 - b.x) + (y * 1.5 - b.y) * (y * 1.5 - b.y)) / b.radius;
                        if (d >= 1)
                            continue;
                        const double e = (d - b.hardness) / (1 - b.hardness), f2 = d <= b.hardness ? 1 : 1 - e * e * (3 - 2 * e);
                        f(x, y, f2);
                        want++;
                    }
            };
            if (kind == 0)
            {
                got = raise(t, b, amount);
                each([&](int x, int y, double f) { r.at(x, y) = float(double(r.at(x, y)) + f * amount); });
            }
            else if (kind == 1)
            {
                got = flatten(t, b, amount, 0.7);
                each([&](int x, int y, double f) { r.at(x, y) = float(double(r.at(x, y)) + (amount - double(r.at(x, y))) * (f * 0.7)); });
            }
            else if (kind == 2)
            {
                got = smoothen(t, b, 0.8);
                const int k = std::max(1, std::min(16, int(b.radius / 1.5 / 8)));
                double off = 0;
                each([&](int x, int y, double f) {
                    double sum = 0;
                    int c = 0;
                    for (int v = std::max(0, y - k); v <= std::min(H, y + k); v++)
                        for (int u = std::max(0, x - k); u <= std::min(W, x + k); u++, c++)
                            sum += double(old.z[size_t(v * (W + 1) + u)]);
                    const double z = double(old.z[size_t(y * (W + 1) + x)]), mean = z + (sum / c - z) * f * 0.8;
                    if (!t.pointTile(x, y))
                        return;
                    off = std::max(off, std::abs(double(t.height(x, y)) - mean));
                    r.at(x, y) = t.height(x, y);
                });
                check(off < 0.2, "smooth is close to the mean of the square (" + std::to_string(off) + ")"); // near the brush's border its square is cut
            }
            else if (kind == 3 && L > 1)
            {
                got = paint(t, b, layer, 0.5);
                each([&](int x, int y, double f) { addLayer(r.wat(x, y), L, layer, f * 0.5); });
            }
            else
            {
                const bool hole = n % 2 == 0;
                got = dig(t, b, hole);
                for (int y = 0; y < H; y++)
                    for (int x = 0; x < W; x++)
                        if (std::sqrt(((x + 0.5) * 1.5 - b.x) * ((x + 0.5) * 1.5 - b.x) + ((y + 0.5) * 1.5 - b.y) * ((y + 0.5) * 1.5 - b.y)) < b.radius && ++want)
                            r.hole[size_t(y * W + x)] = hole;
            }
            check(got == want, "brush " + std::to_string(kind) + " reaches " + std::to_string(want) + " points, got " + std::to_string(got));
        }
        t.strokeEnd();
        if (t.undoCount(false) + 1 > sums.size())
            sums.push_back(t.checksum());
        else
            sums.back() = t.checksum();
        if (n % 12 == 11 && !same(t, r, "after brushes"))
            return;
    }
    for (int x = 0; x <= W; x++)
    {
        int sum = 0;
        for (int l = 0; l < L; l++)
            sum += r.wat(x, H / 2)[l];
        if (sum != 255)
            check(false, "weights add up to 255");
    }
    const std::uint32_t last = t.checksum();
    size_t n = sums.size() - 1;
    bool ok = true;
    while (t.undo(false))
        ok = ok && n > 0 && t.checksum() == sums[--n];
    check(ok && n == 0 && t.checksum() == clean, "undo goes back step by step");
    while (t.undo(true))
        ok = ok && t.checksum() == sums[++n];
    check(ok && t.checksum() == last, "redo goes forward again");
    same(t, r, "after undo and redo");
    t.undoLimit = t.undoBytes() / 2;
    t.trimUndo();
    check(t.undoBytes() <= t.undoLimit && t.undoCount(false) > 0, "the limit of undo holds");

    // stamps
    Terrain s(64, 64, 32, 1, 1);
    s.createAll();
    const float shape[4] = {0, 1, 2, 3};
    stamp(s, shape, 2, 2, 32, 32, 16, 8, 0, 2, StampAdd);
    double z;
    heightAt(s, 32, 32, z);
    check(z == 3, "the middle of a stamp");
    heightAt(s, 40, 36, z);
    check(z == 6, "the corner of a stamp");
    heightAt(s, 41, 36, z);
    check(z == 0, "nothing outside a stamp");
    stamp(s, shape, 2, 2, 32, 32, 16, 8, 90, 10, StampHighest);
    heightAt(s, 28, 40, z);
    check(std::abs(z - 30) < 1e-4, "a turned stamp: its x points along y (" + std::to_string(z) + ")");
}

static double slowHeight(Ref& r, double x, double y)
{
    const double u = x / r.cell, v = y / r.cell;
    const int ix = std::min(int(u), r.W - 1), iy = std::min(int(v), r.H - 1);
    const double fx = u - ix, fy = v - iy, a = double(r.at(ix, iy)), b = double(r.at(ix + 1, iy)), c = double(r.at(ix, iy + 1)), d = double(r.at(ix + 1, iy + 1));
    return fx + fy <= 1 ? a + fx * (b - a) + fy * (c - a) : d + (1 - fx) * (c - d) + (1 - fy) * (b - d);
}

static bool slowRay(Ref& r, const Ray& q, double& best) // every triangle (Moeller-Trumbore)
{
    best = 1e30;
    for (int y = 0; y < r.H; y++)
        for (int x = 0; x < r.W; x++)
        {
            if (r.hole[size_t(y * r.W + x)])
                continue;
            for (int k = 0; k < 2; k++)
            {
                const int px[3] = {k ? x + 1 : x, x + 1, x}, py[3] = {k ? y + 1 : y, y, y + 1};
                double p[3][3];
                for (int n = 0; n < 3; n++)
                {
                    p[n][0] = px[n] * r.cell;
                    p[n][1] = py[n] * r.cell;
                    p[n][2] = double(r.at(px[n], py[n]));
                }
                const double e1[3] = {p[1][0] - p[0][0], p[1][1] - p[0][1], p[1][2] - p[0][2]}, e2[3] = {p[2][0] - p[0][0], p[2][1] - p[0][1], p[2][2] - p[0][2]};
                const double h[3] = {q.dy * e2[2] - q.dz * e2[1], q.dz * e2[0] - q.dx * e2[2], q.dx * e2[1] - q.dy * e2[0]};
                const double a = e1[0] * h[0] + e1[1] * h[1] + e1[2] * h[2];
                if (std::abs(a) < 1e-14)
                    continue;
                const double s[3] = {q.x - p[0][0], q.y - p[0][1], q.z - p[0][2]}, u = (s[0] * h[0] + s[1] * h[1] + s[2] * h[2]) / a;
                const double c[3] = {s[1] * e1[2] - s[2] * e1[1], s[2] * e1[0] - s[0] * e1[2], s[0] * e1[1] - s[1] * e1[0]}, v = (q.dx * c[0] + q.dy * c[1] + q.dz * c[2]) / a;
                if (u < -1e-12 || v < -1e-12 || u + v > 1 + 1e-12)
                    continue;
                const double d = (e2[0] * c[0] + e2[1] * c[1] + e2[2] * c[2]) / a;
                if (d >= 0 && d <= q.length)
                    best = std::min(best, d);
            }
        }
    return best < 1e30;
}

static void testQueries()
{
    Terrain t(96, 64, 32, 4, 2);
    t.createAll();
    Ref r(96, 64, 4, 2);
    fillNoise(t, r, 50, 60);
    double worst = 0;
    for (int n = 0; n < 5000; n++)
    {
        const double x = n % 7 ? rnd(0, 192) : int(rnd(0, 97)) * 2.0, y = n % 5 ? rnd(0, 128) : int(rnd(0, 65)) * 2.0;
        double z = 0;
        if (heightAt(t, x, y, z) != 0)
            worst = 1e9;
        worst = std::max(worst, std::abs(z - slowHeight(r, x, y)));
    }
    check(worst < 1e-12, "heights are those of the reference");
    double z;
    check(heightAt(t, -0.01, 5, z) == -1 && heightAt(t, 5, 128.01, z) == -1 && heightAt(t, NAN, 5, z) == -1, "no height outside the map");
    worst = 0;
    for (int n = 0; n < 500; n++)
    {
        const int x = 1 + int(rnd(0, 94)), y = 1 + int(rnd(0, 62));
        Spot s;
        spotAt(t, x * 2, y * 2, s);
        const double gx = (double(r.at(x + 1, y)) - double(r.at(x - 1, y))) / 4, gy = (double(r.at(x, y + 1)) - double(r.at(x, y - 1))) / 4, f = std::sqrt(gx * gx + gy * gy + 1);
        worst = std::max({worst, std::abs(s.nx + gx / f), std::abs(s.ny + gy / f), std::abs(s.nz - 1 / f), std::abs(s.slope - std::acos(1 / f) * 180 / 3.14159265358979)});
    }
    check(worst < 1e-6, "normals are those of the reference (" + std::to_string(worst) + ")");

    for (int round = 0; round < 2; round++)
    {
        int hits = 0, wrong = 0;
        for (int n = 0; n < 1500; n++)
        {
            Ray q;
            const double x = rnd(-30, 220), y = rnd(-30, 160), h = rnd(-60, 90);
            double tx = rnd(0, 192), ty = rnd(0, 128), tz = rnd(-40, 40);
            q.x = x;
            q.y = y;
            q.z = h;
            if (n % 6 == 0)
                tx = x; // straight along y
            if (n % 6 == 1)
                ty = y;
            if (n % 6 == 2)
                tx = x, ty = y; // straight down or up
            if (n % 6 == 3) // through points and along the lines of the grid
            {
                q.x = int(x / 2) * 2;
                q.y = int(y / 2) * 2;
                tx = q.x + (n % 4 - 1) * 64;
                ty = q.y + (n % 3 - 1) * 64;
            }
            const double dx = tx - q.x, dy = ty - q.y, dz = tz - q.z, len = std::sqrt(dx * dx + dy * dy + dz * dz);
            if (len < 1)
                continue;
            q.dx = dx / len;
            q.dy = dy / len;
            q.dz = dz / len;
            q.length = n % 4 ? 1000 : rnd(1, 100);
            Hit hit;
            double d = 0;
            const bool a = rayCast(t, q, hit), b = slowRay(r, q, d);
            hits += b;
            if (a != b || (a && std::abs(hit.distance - d) > 1e-6))
            {
                // exactly along a line of the grid both answers can be right
                if (wrong++ < 5)
                    std::printf("  ray %d: %.17g %.17g %.17g to %.17g %.17g %.17g, %d %.17g, reference %d %.17g\n", n, q.x, q.y, q.z, q.dx, q.dy, q.dz, a, hit.distance, b, d);
            }
        }
        check(wrong == 0, std::string("rays hit what the reference hits") + (round ? ", with holes" : "") + " (" + std::to_string(wrong) + " wrong, " + std::to_string(hits) + " hits)");
        Brush b;
        for (int k = 0; k < 8; k++)
        {
            b.x = rnd(0, 192);
            b.y = rnd(0, 128);
            b.radius = rnd(4, 20);
            dig(t, b, true);
        }
        t.readHoles({0, 0, 95, 63}, r.hole.data());
    }

    // scatter: cut into parts it gives the same things
    Scatter s;
    s.spacing = 3;
    s.density = 0.8;
    s.highSlope = 30;
    s.clump = 0.5;
    s.lowZ = -10;
    std::vector<Thing> whole, part;
    check(scatter(t, 0, 0, 192, 128, s, 1u << 20, whole) && whole.size() > 100, "scatter finds places (" + std::to_string(whole.size()) + ")");
    std::multiset<std::pair<float, float>> a, b;
    bool good = true;
    for (const Thing& k : whole)
    {
        a.insert({k.x, k.y});
        Spot p;
        spotAt(t, double(k.x), double(k.y), p);
        good = good && !p.hole && p.z >= -10.001 && p.slope <= 30.01 && std::abs(p.z - double(k.z)) < 1e-3;
    }
    check(good, "scattered things keep the rules");
    for (double y = 0; y < 128; y += 17.3)
        for (double x = 0; x < 192; x += 23.1)
        {
            scatter(t, x, y, std::min(192.0, x + 23.1), std::min(128.0, y + 17.3), s, 1u << 20, part);
            for (const Thing& k : part)
                b.insert({k.x, k.y});
        }
    check(a == b, "scatter gives the same in parts");
    const float model[9] = {1, 0, 0, 0, 2, 0, 0, 0, 3};
    const Thing th = {10, 20, 30, 2, 90, 0, 0, 0};
    std::vector<std::uint8_t> baked;
    bake(reinterpret_cast<const std::uint8_t*>(model), 3, 12, false, reinterpret_cast<const std::uint8_t*>(&th), 1, 1, baked);
    const float want[9] = {10, 22, 30, 6, 20, 30, 10, 20, 36};
    double off = 0;
    for (size_t k = 0; k < 9; k++)
        off = std::max(off, double(std::abs(get<float>(&baked[k * 4]) - want[k])));
    check(off < 1e-5, "bake turns, scales and moves");
    std::vector<std::uint8_t> mesh;
    int open = 0;
    for (const std::uint8_t h : r.hole)
        open += !h;
    check(landMesh(t, {0, 0, 95, 63}, 1, 7, mesh) == open * 6 && mesh.size() == size_t(open) * 6 * 36, "the mesh has the cells without holes");
}

// ---------------------------------------------------------------------------------------------------------------------
// Level of detail: draws what the game would draw, with the shader's arithmetic, and looks for gaps
// ---------------------------------------------------------------------------------------------------------------------

struct Scene
{
    std::map<int, MeshData> gpu;
    void upload(View& v)
    {
        for (int s : v.dropped)
            gpu.erase(s);
        v.dropped.clear();
        for (auto& u : v.uploads)
            gpu[u.slot] = std::move(u.data);
        v.uploads.clear();
    }
};
struct Vec
{
    float x, y, z;
    bool operator<(const Vec& o) const { return x != o.x ? x < o.x : y != o.y ? y < o.y : z < o.z; }
    bool operator==(const Vec& o) const { return x == o.x && y == o.y && z == o.z; }
};

static Vec shade(const Terrain& t, const View& v, const MeshVertex& m, int level, double cx, double cy)
{
    const float step = float(std::ldexp(t.cell, level)), px = m.x * step, py = m.y * step;
    const float dx = (px - float(cx)) / float(t.cell), dy = (py - float(cy)) / float(t.cell), h = float(v.lastHeight);
    const float r = float(v.levelRange(t, level) * 0.999), s = float(v.morphStart(t, level) * 1.001);
    float k = level == t.levels - 1 ? 0 : std::min(1.0f, std::max(0.0f, (std::sqrt(dx * dx + dy * dy + h * h) - s) / (r - s)));
    const float ox = std::fmod(m.x, 2.0f), oy = std::fmod(m.y, 2.0f);
    return {(m.x - ox * k) * step, (m.y - oy * k) * step, m.z * (1 - k) + m.z2 * k};
}

static void testLod(int W, int H, int T, bool holes)
{
    const std::string name = "lod " + std::to_string(W) + "x" + std::to_string(H) + " tiles " + std::to_string(T) + (holes ? " with holes" : "");
    Terrain t(W, H, T, 1, 2);
    t.createAll();
    Ref r(W, H, 1, 2);
    fillNoise(t, r, 120, 300);
    if (holes)
        for (int k = 0; k < 30; k++)
        {
            Brush b;
            b.x = rnd(0, W * 2);
            b.y = rnd(0, H * 2);
            b.radius = rnd(4, 60);
            dig(t, b, true);
        }
    Scene scene;
    View& v = *t.view;
    v.range = 1.5 * T;
    int gaps = 0, levels = 0;
    double area = 0, open = 0, jump = 0;
    std::vector<float> before;
    for (int n = 0; n < 12; n++)
    {
        t.frame++;
        Camera c; // sees everything
        for (auto& p : c.planes)
            p[3] = 1;
        // the last ones move a little: what is drawn may only change a little
        static double baseX, baseY, baseZ;
        if (n < 8)
        {
            baseX = rnd(-20, W * 2 + 20);
            baseY = rnd(-20, H * 2 + 20);
            baseZ = n % 2 ? rnd(0, 400) : 0;
        }
        c.x = baseX + (n >= 8 ? (n - 7) * 0.02 : 0);
        c.y = baseY;
        double g = 0;
        heightAt(t, std::min(std::max(c.x, 0.0), W * 2.0), std::min(std::max(c.y, 0.0), H * 2.0), g);
        c.z = g + baseZ;
        std::vector<Draw> draws;
        v.select(t, c, true, draws);
        scene.upload(v);
        check(v.missing == 0 && !draws.empty(), name + ": everything is there when asked to wait");
        std::map<std::pair<Vec, Vec>, int> edges;
        std::vector<float> surface(size_t((W / 4 + 1) * (H / 4 + 1)), -1e9f);
        for (const Draw& d : draws)
        {
            levels = std::max(levels, d.level);
            const MeshData& m = scene.gpu.at(d.slot);
            for (int k = d.first; k + 2 < d.first + d.count; k++)
            {
                const int o = (k - d.first) & 1;
                const MeshVertex &a = m.v[size_t(k + o)], &b = m.v[size_t(k + 1 - o)], &e = m.v[size_t(k + 2)];
                // skirts: two vertices at the same place, one lower
                auto flat = [](const MeshVertex& p, const MeshVertex& q) { return p.x == q.x && p.y == q.y; };
                if (flat(a, b) || flat(b, e) || flat(a, e))
                    continue;
                const Vec p[3] = {shade(t, v, a, d.level, c.x, c.y), shade(t, v, b, d.level, c.x, c.y), shade(t, v, e, d.level, c.x, c.y)};
                const double s = double(p[1].x - p[0].x) * double(p[2].y - p[0].y) - double(p[1].y - p[0].y) * double(p[2].x - p[0].x);
                if (p[0] == p[1] || p[1] == p[2] || p[0] == p[2])
                    continue; // shrunk to nothing on its way to the next level
                area += s / 2;
                for (int i = 0; i < 3; i++)
                {
                    const Vec &x = p[i], &y = p[(i + 1) % 3];
                    x < y ? edges[{x, y}]++ : edges[{y, x}]--; // neighbours go along their edge in opposite directions
                }
                if (n >= 7 && s > 0) // heights at some points
                    for (int gy = int(std::ceil(double(std::min({p[0].y, p[1].y, p[2].y})) / 8)); gy * 8 <= double(std::max({p[0].y, p[1].y, p[2].y})); gy++)
                        for (int gx = int(std::ceil(double(std::min({p[0].x, p[1].x, p[2].x})) / 8)); gx * 8 <= double(std::max({p[0].x, p[1].x, p[2].x})); gx++)
                        {
                            const double X = gx * 8, Y = gy * 8;
                            const double u = (double(p[1].x) - X) * (double(p[2].y) - Y) - (double(p[1].y) - Y) * (double(p[2].x) - X);
                            const double w = (double(p[2].x) - X) * (double(p[0].y) - Y) - (double(p[2].y) - Y) * (double(p[0].x) - X), q = s - u - w;
                            if (u >= 0 && w >= 0 && q >= 0)
                                surface[size_t(gy * (W / 4 + 1) + gx)] = float((u * double(p[0].z) + w * double(p[1].z) + q * double(p[2].z)) / s);
                        }
            }
        }
        if (n > 7)
            for (size_t k = 0; k < surface.size(); k++)
                jump = std::max(jump, double(std::abs(surface[k] - before[k])));
        before = surface;
        open += W * 2.0 * H * 2.0;
        for (const auto& e : edges)
        {
            const Vec &a = e.first.first, &b = e.first.second;
            const bool border = (a.x == b.x && (a.x == 0 || a.x == float(W * 2))) || (a.y == b.y && (a.y == 0 || a.y == float(H * 2)));
            if (e.second && !border && gaps++ < 3 && !holes)
                std::printf("  gap, camera %g %g %g: %g %g %g  %g %g %g  %d\n", c.x, c.y, c.z, double(a.x), double(a.y), double(a.z), double(b.x), double(b.y), double(b.z), e.second);
        }
    }
    if (!holes)
    {
        check(gaps == 0, name + ": no gaps, no edge without its neighbour (" + std::to_string(gaps) + ")");
        check(std::abs(area / open - 1) < 1e-6, name + ": the land is covered once (" + std::to_string(area / open) + ")");
        check(jump < 0.5, name + ": nothing pops when the camera moves 0.02 (" + std::to_string(jump) + ")");
    }
    check(levels > 0, name + ": several levels are used (" + std::to_string(levels) + ")");
}

static void testViewOverTime()
{
    Terrain t(1024, 1024, 64, 1, 1);
    t.createAll();
    Ref r(1024, 1024, 1, 1);
    fillNoise(t, r, 80, 200);
    Camera c;
    // looks along x from the middle, 60 degrees, 16:9, up is +z
    const double f = 1 / std::tan(30 * kPi / 180), view[16] = {0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, -512, -60, -512, 1};
    const double far = 4000, near = 1, proj[16] = {f * 9 / 16, 0, 0, 0, 0, f, 0, 0, 0, 0, far / (far - near), 1, 0, 0, -near * far / (far - near), 0};
    c.look(view, proj);
    c.x = c.y = 512;
    c.z = 60;
    check(c.sees(600, 510, 50, 610, 520, 60) && !c.sees(400, 510, 50, 410, 520, 60) && !c.sees(600, 900, 50, 610, 910, 60), "the camera sees what is in front of it");
    std::vector<Draw> draws;
    Scene scene;
    int frames = 0;
    do
    {
        t.frame++;
        pumpTasks(2);
        t.view->select(t, c, false, draws);
        scene.upload(*t.view);
    } while ((t.view->missing || t.view->working) && ++frames < 1000);
    check(frames < 1000 && frames > 0, "without waiting the meshes arrive after some frames (" + std::to_string(frames) + ")");
    std::vector<Draw> again;
    t.view->select(t, c, true, again);
    check(draws.size() == again.size() && std::memcmp(draws.data(), again.data(), draws.size() * sizeof(Draw)) == 0, "and are then the same as with waiting");
    int triangles = 0;
    for (const Draw& d : draws)
        triangles += d.count - 2;
    std::printf("  1024 x 1024: %d draws, %d triangles, %d meshes\n", int(draws.size()), triangles, t.view->slots);
    Brush b;
    b.x = 600;
    b.y = 512;
    b.radius = 10;
    raise(t, b, 5);
    const double t0 = now();
    t.view->select(t, c, false, draws);
    std::printf("  after a brush: %d meshes made again in %.2f ms\n", int(t.view->uploads.size()), now() - t0);
    check(!t.view->uploads.empty() && t.view->uploads.size() < 20 && t.view->missing == 0, "sculpting remakes just the meshes it touched, at once");
    scene.upload(*t.view);
    for (int k = 0; k < 200; k++)
    {
        t.frame++;
        c.x = c.y = 100;
        t.view->select(t, c, true, draws);
        scene.upload(*t.view);
    }
    check(int(scene.gpu.size()) == int(std::count_if(t.view->meshes.begin(), t.view->meshes.end(), [](const auto& m) { return m.second.slot >= 0; })), "meshes far away are dropped");
}

static void testWindows()
{
    Terrain t(512, 256, 64, 4, 1);
    t.createAll();
    Ref r(512, 256, 4, 1);
    fillNoise(t, r, 50, 80);
    Brush b;
    b.x = 100;
    b.y = 100;
    b.radius = 60;
    paint(t, b, 2, 1);
    t.readWeights({0, 0, 512, 256}, r.w.data());
    for (int kind = 0; kind < 2; kind++)
    {
        t.windows.clear();
        t.windows.push_back(std::make_unique<Window>(t, kind, 128, 0));
        Window& w = *t.windows[0];
        std::vector<std::uint8_t> tex(128 * 128 * 4), part(64 * 64 * 4);
        auto pull = [&] {
            int x, y, ww, hh, n = 0;
            for (; w.take(part.data(), x, y, ww, hh); n++)
                for (int k = 0; k < hh; k++)
                    std::memcpy(&tex[size_t((y + k) * 128 + x) * 4], &part[size_t(k * ww) * 4], size_t(ww) * 4);
            return n;
        };
        auto right = [&] {
            int bad = 0;
            const int rad = int(std::min(w.radius(), 64.0)), cx = int(w.cx), cy = int(w.cy);
            for (int y = std::max(0, cy - rad + 1); y < std::min(256, cy + rad); y++)
                for (int x = std::max(0, cx - rad + 1); x < std::min(512, cx + rad); x++)
                {
                    const std::uint8_t* p = &tex[size_t((y & 127) * 128 + (x & 127)) * 4];
                    if (kind == 1)
                        bad += p[0] != r.wat(x, y)[1] || p[1] != r.wat(x, y)[2] || p[2] != r.wat(x, y)[3] || p[3] != 255;
                    else
                    {
                        Spot s;
                        spotAt(t, x, y, s);
                        bad += std::abs(p[0] - 128 - s.nx * 127) > 1.01 || std::abs(p[1] - 128 - s.ny * 127) > 1.01 || std::abs(p[2] - 128 - s.nz * 127) > 1.01;
                    }
                }
            return bad;
        };
        check(w.radius() == 0, "a new texture is empty");
        check(pull() == 4 && right() == 0 && w.radius() >= 32, "a texture around the middle");
        w.move(60, 60);
        pull();
        check(right() == 0 && w.radius() > 60, "moved to the corner: the border of the map is no border of the texture");
        w.move(130, 60);
        check(pull() == 2 && right() == 0, "moving fills only what came into view");
        b.x = 120;
        b.y = 70;
        b.radius = 8;
        raise(t, b, 4);
        paint(t, b, 1, 0.7);
        t.readHeights({0, 0, 512, 256}, r.z.data());
        t.readWeights({0, 0, 512, 256}, r.w.data());
        const int n = pull();
        check(n >= 1 && n <= 4 && right() == 0, "a brush fills its blocks again (" + std::to_string(n) + ")");
    }
    Window all(t, TexLayers1, 0, 1);
    check(all.width == 256 && all.height == 128, "a texture of the whole map");
    std::vector<std::uint8_t> tex(256 * 128 * 4);
    all.takeAll(tex.data());
    int bad = 0;
    for (int y = 0; y < 128; y++)
        for (int x = 0; x < 256; x++)
            bad += std::memcmp(&tex[size_t(y * 256 + x) * 4], r.wat(x * 2, y * 2) + 1, 3) != 0;
    check(bad == 0 && all.dirty() == 0, "its texels");
}

// ---------------------------------------------------------------------------------------------------------------------
// Files
// ---------------------------------------------------------------------------------------------------------------------

static std::vector<std::uint8_t> toBytes(Terrain& t, HeightFormat f)
{
    std::vector<std::uint8_t> out;
    size_t at = 0;
    std::uint64_t n = 0;
    const bool ok = writeMap(t, f, [&](const void* p, size_t size) {
        if (!p)
            at = 0;
        else
        {
            if (out.size() < at + size)
                out.resize(at + size);
            std::memcpy(&out[at], p, size);
            at += size;
        }
        return true;
    }, n);
    check(ok && n == out.size(), "a map becomes a file");
    return out;
}

static void testFiles(const std::string& folder)
{
    Terrain t(256, 192, 32, 5, 1.25);
    t.createAll();
    Ref r(256, 192, 5, 1.25);
    fillNoise(t, r, 70, 80);
    t.rules = {{1, 5, 1e30, 4, 0, 90, 0, 2, 20, 1, 3}, {2, -1e30, 1e30, 0, 25, 90, 10, 0, 1, 1, 0}};
    check(applyRules(t, {0, 0, 256, 192}) == 257 * 193, "rules paint");
    Brush b;
    b.x = 100;
    b.y = 100;
    b.radius = 30;
    dig(t, b, true);
    const std::uint32_t sum = t.checksum();
    std::vector<std::uint8_t> exact = toBytes(t, HeightsExact), small = toBytes(t, Heights16);
    std::printf("  257 x 193 points: exact %d bytes, 16 bit %d bytes, raw %d\n", int(exact.size()), int(small.size()), int(r.z.size() * 4 + r.w.size()));
    std::string error;
    auto open = [&](const std::vector<std::uint8_t>& d) -> std::unique_ptr<Terrain> {
        auto s = Source::open(d, error);
        return s ? terrainFor(s) : nullptr;
    };
    auto u = open(exact);
    check(u && loadAll(*u) == Ok && u->checksum() == sum, "exact: loaded as it was saved");
    check(u && toBytes(*u, HeightsExact) == exact, "saving a loaded map gives the same bytes");
    u = open(small);
    check(u && loadAll(*u) == Ok, "16 bit: loaded");
    double off = 0, low = double(t.boundLow), high = double(t.boundHigh);
    for (int y = 0; y <= 192; y++)
        for (int x = 0; x <= 256; x++)
            off = std::max(off, std::abs(double(u->height(x, y)) - double(t.height(x, y))));
    check(off <= (high - low) / 65535 * 0.51, "16 bit: at most half a step off");
    const std::uint32_t sum16 = u->checksum();
    check(toBytes(*u, Heights16) == small, "16 bit: saving again changes nothing");

    // textures that fill while the land under them comes: every block is made again when finer land arrives
    for (int kind = 0; kind < 2; kind++)
        for (int level = 0; level < 2; level++)
            for (int perStep = 1; perStep < 8; perStep += 3)
            {
                auto s = open(small);
                s->windows.push_back(std::make_unique<Window>(*s, kind, 0, level));
                Window& win = *s->windows[0];
                std::vector<std::uint8_t> got(size_t(win.width) * size_t(win.height) * 4), part(64 * 64 * 4), want(got.size());
                int x, y, w, h, early = 0;
                auto pull = [&](int n) {
                    for (; n > 0 && win.take(part.data(), x, y, w, h); n--, early++)
                        for (int k = 0; k < h; k++)
                            std::memcpy(&got[(size_t(y + k) * size_t(win.width) + size_t(x)) * 4], &part[size_t(k * w) * 4], size_t(w) * 4);
                };
                pull(1000);
                for (int l = s->levels - 1; l >= 0; l--)
                    for (int j = 0; j < s->tilesY(l); j++)
                        for (int i = 0; i < s->tilesX(l); i++)
                        {
                            s->loadNow(l, i, j);
                            pull(perStep);
                        }
                pull(100000);
                check(win.dirty() == 0 && early > 0, "a texture of land that is coming: all blocks taken");
                win.takeAll(want.data());
                check(got == want, "a texture of land that is coming: the same as made at once");
            }

    // streaming: parts come, edits mix with parts that were not loaded, saving keeps both
    u = open(small);
    auto whole = open(small);
    loadAll(*whole);
    check(u->loadedTiles() == 0, "a streamed map starts empty");
    Ref big(256, 192, 5, 1.25);
    for (int k = 0; k < 6; k++)
    {
        b.x = 40 + k * 45;
        b.y = 30 + k * 25;
        b.radius = 22;
        check(raise(*u, b, 8) == NotLoaded, "brushes need loaded land");
        for (int i = 0; i < 400 && raise(*u, b, 0) < 0; i++)
        {
            pumpTasks(5);
            u->finishLoads();
            u->frame++;
        }
        check(raise(*u, b, 8) == raise(*whole, b, 8), "the land arrived");
        paint(*u, b, 3, 0.8);
        paint(*whole, b, 3, 0.8);
        dig(*u, b, k % 2);
        dig(*whole, b, k % 2);
    }
    const int some = u->loadedTiles();
    check(some < u->allTiles(), "only a part is loaded (" + std::to_string(some) + " of " + std::to_string(u->allTiles()) + ")");
    whole->readHeights({0, 0, 256, 192}, big.z.data());
    whole->readWeights({0, 0, 256, 192}, big.w.data());
    whole->readHoles({0, 0, 255, 191}, big.hole.data());
    same(*u, big, "a streamed map with edits");
    const std::vector<std::uint8_t> changes = saveChanges(*u), mixed = toBytes(*u, HeightsExact);
    auto v = open(mixed);
    loadAll(*v);
    same(*v, big, "saved from a streamed map with edits");
    v = open(small);
    const int tiles = loadChanges(*v, changes.data(), changes.size());
    check(tiles > 0 && loadAll(*v) == Ok, "changes load over the original map (" + std::to_string(tiles) + " tiles, " + std::to_string(changes.size()) + " bytes)");
    same(*v, big, "changes over the original map");
    check(u->loadNow(0, 7, 0) && u->loadedTiles() > some, "one more tile");
    const int more = u->loadedTiles();
    u->memoryLimit = 1;
    u->frame += 100;
    u->evict();
    check(u->loadedTiles() < more, "tiles nobody needs go away");
    loadAll(*u);
    same(*u, big, "tiles that went away come back with the edits");
    // only edited tiles stay when the rest goes: edits don't spread
    int edited = 0;
    u->eachLoaded([&](const Tile& k) { edited += k.edited && k.level == 0; });
    check(edited < u->tilesX(0) * u->tilesY(0) && edited >= tiles, "edits don't spread to tiles around (" + std::to_string(edited) + ")");

    // damaged files
    int crashed = 0, opened = 0;
    for (int n = 0; n < 400; n++)
    {
        std::vector<std::uint8_t> d = small;
        if (n % 4 == 0)
            d.resize(size_t(rnd() * double(d.size())));
        else
            for (int k = 0; k < 1 + n % 5; k++)
                d[n % 4 == 1 ? size_t(rnd() * 64) : size_t(rnd() * double(d.size()))] = std::uint8_t(rnd() * 256);
        auto x = open(d);
        if (!x)
            continue;
        opened++;
        if (loadAll(*x) == Ok && x->checksum() != sum16)
            crashed++;
    }
    check(crashed == 0, "damaged files are noticed (" + std::to_string(opened) + " opened)");
    for (int n = 0; n < 200; n++)
    {
        std::vector<std::uint8_t> d = changes;
        d[size_t(rnd() * double(d.size()))] ^= std::uint8_t(1 + rnd() * 254);
        if (n % 3 == 0)
            d.resize(size_t(rnd() * double(d.size())));
        auto x = open(small);
        loadChanges(*x, d.data(), d.size());
    }
    check(true, "damaged changes don't crash");

    // on disk
    const std::string path = folder + "/gmterrain_t\xC3\xA9st.gmt";
    check(saveFile(t, path, HeightsExact) == Ok, "saved to disk");
    auto s = Source::open(path, error);
    check(s != nullptr, "opened from disk: " + error);
    auto f = terrainFor(s);
    f->loadNow(0, 2, 2);
    b.x = 100;
    b.y = 100;
    raise(*f, b, 3);
    raise(t, b, 3);
    std::unique_ptr<Terrain> g;
    if (f->checksum() != 0)
    {
        for (int j = 0; j < 6; j++)
            for (int i = 0; i < 8; i++)
                f->loadNow(0, i, j);
        raise(*f, b, 3);
        raise(t, b, 3);
    }
    f->request(0, 7, 5, true);
    check(saveFile(*f, path, HeightsExact) == Ok, "saved over the file it is streaming from");
    check(Source::open(folder + "/nothing.gmt", error) == nullptr && !error.empty(), "no file, no map");
    auto s2 = Source::open(path, error);
    g = terrainFor(s2);
    check(loadAll(*g) == Ok && loadAll(*f) == Ok && f->checksum() == g->checksum(), "and the file has the edits");
    check(saveFile(t, folder + "/no/such/folder.gmt", HeightsExact) == Ok && Source::open(folder + "/no/such/folder.gmt", error) != nullptr, "folders that aren't there are made");
    check(saveFile(t, path + "/folder.gmt", HeightsExact) == FileError, "a file is no folder");
    std::remove((folder + "/no/such/folder.gmt").c_str());
    std::remove(path.c_str());

    Grey p;
    std::vector<std::uint16_t> v16(37 * 23);
    for (size_t k = 0; k < v16.size(); k++)
        v16[k] = std::uint16_t(k * 77 + (k % 5) * 9000);
    const std::vector<std::uint8_t> png = encodePng(v16.data(), 37, 23);
    check(decodePng(png.data(), png.size(), p, error) && p.width == 37 && p.height == 23 && p.bits == 16 && p.values == v16, "PNG there and back: " + error);
    for (int n = 0; n < 300; n++)
    {
        auto d = png;
        d[size_t(rnd() * double(d.size()))] = std::uint8_t(rnd() * 256);
        if (n % 3 == 0)
            d.resize(size_t(rnd() * double(d.size())));
        decodePng(d.data(), d.size(), p, error);
    }
    if (std::FILE* out = std::fopen((folder + "/gmterrain_test.png").c_str(), "wb"))
    {
        std::fwrite(png.data(), 1, png.size(), out);
        std::fclose(out);
    }
}

static std::uint32_t crcOf(const std::vector<std::uint8_t>& v) { return crc32(v.data(), v.size()); }

static void numbers() // the same work on every platform must give the same bits
{
    Terrain t(512, 512, 64, 4, 1);
    t.createAll();
    Ref r(512, 512, 4, 1);
    fillNoise(t, r, 90, 200);
    std::printf("sum heights  %08x\n", t.checksum());
    double t0 = now();
    Erosion e;
    e.drops = 60000;
    erode(t, {0, 0, 512, 512}, e, nullptr);
    std::printf("sum erosion  %08x  (%.0f ms)\n", t.checksum(), now() - t0);
    t.rules = {{1, 10, 1e30, 6, 0, 90, 0, 3, 30, 1, 3}, {2, -1e30, 1e30, 0, 28, 90, 12, 0, 1, 0.9, 0}, {3, -1e30, -20, 5, 0, 30, 4, 2, 10, 1, 9}};
    t0 = now();
    applyRules(t, {0, 0, 512, 512});
    std::printf("sum rules    %08x  (%.0f ms)\n", t.checksum(), now() - t0);
    const float shape[9] = {0, 0.5f, 0, 0.5f, 1, 0.5f, 0, 0.5f, 0};
    stamp(t, shape, 3, 3, 200, 200, 90, 60, 33, 25, StampAdd);
    Brush b;
    b.x = 222;
    b.y = 300;
    b.radius = 50;
    roughen(t, b, 5, 12, 4);
    smoothen(t, b, 0.5);
    std::printf("sum brushes  %08x\n", t.checksum());
    Scatter s;
    s.clump = 0.6;
    s.layer = 0;
    std::vector<Thing> things;
    scatter(t, 0, 0, 512, 512, s, 1u << 22, things);
    std::printf("sum scatter  %08x  (%d)\n", crc32(things.data(), things.size() * sizeof(Thing)), int(things.size()));
    std::uint32_t c = 0;
    t0 = now();
    int hits = 0;
    for (int n = 0; n < 20000; n++)
    {
        const double a = unit(hash32(5, n, 0)) * 6.28, down = unit(hash32(5, n, 1)) * 0.4;
        const double h = std::sqrt(1 - down * down);
        Hit hit;
        if (rayCast(t, {256, 256, 100, det_cos(a) * h, det_sin(a) * h, -down, 1000}, hit))
        {
            hits++;
            const double d[4] = {hit.distance, hit.nx, hit.fx, hit.slope};
            c = crc32(d, sizeof d, c);
        }
    }
    std::printf("sum rays     %08x  (%d hits, %.2f us each)\n", c, hits, (now() - t0) / 20);
    std::vector<std::uint8_t> mesh;
    landMesh(t, {0, 0, 511, 511}, 2, 7, mesh);
    std::printf("sum mesh     %08x\n", crcOf(mesh));
    Camera cam;
    for (auto& p : cam.planes)
        p[3] = 1;
    cam.x = 200;
    cam.y = 220;
    cam.z = 80;
    std::vector<Draw> draws;
    t.view->range = 100;
    t.view->select(t, cam, true, draws);
    c = crc32(draws.data(), draws.size() * sizeof(Draw));
    for (auto& u : t.view->uploads)
        c = crc32(u.data.v.data(), u.data.v.size() * sizeof(MeshVertex), c);
    std::printf("sum lod      %08x\n", c);
    Window w(t, 0, 256, 0);
    std::vector<std::uint8_t> tex(256 * 256 * 4);
    w.takeAll(tex.data());
    std::printf("sum normals  %08x\n", crcOf(tex));
    std::printf("sum file     %08x\n", crcOf(toBytes(t, Heights16)));
}

int main(int argc, char** argv)
{
    const std::string folder = argc > 1 ? argv[1] : ".";
    testEdits(96, 64, 32, 3);
    testEdits(256, 128, 64, 1);
    testEdits(128, 384, 128, 8);
    testQueries();
    testLod(256, 256, 32, false);
    testLod(512, 320, 64, false);
    testLod(1024, 128, 32, false);
    testLod(256, 256, 128, false);
    testLod(512, 320, 32, true);
    testViewOverTime();
    testWindows();
    testFiles(folder);
    numbers();
    waitAllTasks();
    std::printf("%s %d passed, %d failed\n", gFail ? "FAIL" : "PASS", gPass, gFail);
    return gFail ? 1 : 0;
}
