// Compares ways to draw a large height map with GameMaker vertex buffers (no index buffers, no instancing). Standalone: no GMTerrain code.
//     clang++ -O2 -std=c++17 tests/lod_bench.cpp -o lod_bench && ./lod_bench
// docs/LOD.md has the results and the choice. Every method is tuned to the same quality: 99.9% of the land less than `kPixels` away from its
// true place on a 1280x720 screen with a 60 degree view.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdint>
#include <functional>
#include <vector>

static const int N = 4096;        // cells
static const int LEVELS = 7;
static const double K = 360 / std::tan(30 * 3.14159265358979 / 180); // pixels of one unit at distance 1
static const double kPixels = 2.0;
static std::vector<float> H;
static float h(int x, int y) { return H[size_t(std::min(std::max(y, 0), N)) * (N + 1) + std::min(std::max(x, 0), N)]; }

static uint32_t hash(int x, int y, int s) { uint32_t v = uint32_t(x) * 374761393u + uint32_t(y) * 668265263u + uint32_t(s) * 2246822519u; v = (v ^ (v >> 13)) * 1274126177u; return v ^ (v >> 16); }
static double value(double x, double y, int s)
{
    const int ix = int(std::floor(x)), iy = int(std::floor(y));
    double fx = x - ix, fy = y - iy;
    fx = fx * fx * fx * (fx * (fx * 6 - 15) + 10); fy = fy * fy * fy * (fy * (fy * 6 - 15) + 10);
    auto v = [&](int a, int b) { return hash(ix + a, iy + b, s) / 4294967295.0 * 2 - 1; };
    return (v(0, 0) * (1 - fx) + v(1, 0) * fx) * (1 - fy) + (v(0, 1) * (1 - fx) + v(1, 1) * fx) * fy;
}
static void makeLand()
{
    H.resize(size_t(N + 1) * (N + 1));
    for (int y = 0; y <= N; y++) for (int x = 0; x <= N; x++)
    {
        double f = 1 / 700.0, a = 1, sum = 0, ridge = 0;
        for (int o = 0; o < 9; o++) { const double n = value(x * f, y * f, o); sum += n * a; ridge += (1 - std::fabs(n)) * a; f *= 2.03; a *= 0.47; }
        H[size_t(y) * (N + 1) + x] = float(130 * ridge + 90 * sum); // mountains of some 350 units, 1 unit per cell
    }
}

// |true height of a point of level L - the coarser level's triangle there|: what one step of detail costs
static double levelError(int L, double part)
{
    const int s = 1 << L, b = s * 2;
    std::vector<float> e;
    for (int y = 0; y + b <= N; y += b * (L < 3 ? 3 : 1)) for (int x = 0; x + b <= N; x += b)
    {
        const float a = h(x, y), bb = h(x + b, y), c = h(x, y + b), d = h(x + b, y + b);
        e.push_back(std::fabs(h(x + s, y) - (a + bb) / 2));
        e.push_back(std::fabs(h(x, y + s) - (a + c) / 2));
        e.push_back(std::fabs(h(x + s, y + s) - (bb + c) / 2));
        (void)d;
    }
    const size_t i = size_t(double(e.size() - 1) * part);
    std::nth_element(e.begin(), e.begin() + i, e.end());
    return e[i];
}

struct Result { double triangles = 0, draws = 0, meshes = 0, vertexMb = 0, newMbPerSecond = 0; };
struct Cam { double x, y, a; };
static bool seen(const Cam& c, double x0, double y0, double s) // a box against the sides of a 91 degree wide view, seen from above
{
    const double half = std::atan(std::tan(30 * 3.14159265 / 180) * 16 / 9);
    for (int side = -1; side <= 1; side += 2)
    {
        const double nx = -std::sin(c.a + side * half) * -side, ny = std::cos(c.a + side * half) * -side;
        const double far = std::max(nx * (x0 - c.x), nx * (x0 + s - c.x)) + std::max(ny * (y0 - c.y), ny * (y0 + s - c.y));
        if (far < 0) return false;
    }
    return true;
}
static double distanceTo(const Cam& c, double x0, double y0, double s)
{
    const double dx = std::max({x0 - c.x, 0.0, c.x - x0 - s}), dy = std::max({y0 - c.y, 0.0, c.y - y0 - s});
    return std::sqrt(dx * dx + dy * dy);
}
// A quadtree of T x T cell meshes. `quarters`: a mesh may draw one quarter of itself. range: where level 0 ends
static Result quadtree(int T, double range, bool quarters, double trisPerCell, double bytesPerMesh)
{
    Result r;
    std::vector<uint8_t> known(size_t(16) * 1024 * 1024, 0);
    int views = 0;
    size_t meshesNow = 0, made = 0;
    const double length = 1200; // units flown, 30 a second
    for (int step = 0; step < 120; step++)
    {
        const Cam c = {1000 + step * length / 120, 1400 + step * length / 240, step * 0.37};
        size_t meshes = 0;
        std::function<bool(int, int, int)> node = [&](int L, int i, int j) -> bool {
            const double s = double(T << L);
            if (i * s >= N || j * s >= N) return true;
            const double d = distanceTo(c, i * s, j * s, s);
            const bool refine = L > 0 && d < range * double(1 << (L - 1));
            int pieces = 4;
            if (refine)
            {
                pieces = 0;
                for (int q = 0; q < 4; q++)
                {
                    const double cd = distanceTo(c, (2 * i + (q & 1)) * s / 2, (2 * j + (q >> 1)) * s / 2, s / 2);
                    if (quarters && cd >= range * double(1 << (L - 1)))
                    {
                        pieces++;
                        if (seen(c, (2 * i + (q & 1)) * s / 2, (2 * j + (q >> 1)) * s / 2, s / 2)) { r.draws++; r.triangles += trisPerCell * T * T / 4; }
                    }
                    else node(L - 1, 2 * i + (q & 1), 2 * j + (q >> 1));
                }
            }
            else if (seen(c, i * s, j * s, s)) { r.draws++; r.triangles += trisPerCell * T * T; }
            if (pieces)
            {
                meshes++;
                uint8_t& k = known[(size_t(L) << 20) + size_t(j) * 1024 + i];
                if (!k) { k = 1; if (step) made++; }
            }
            return true;
        };
        const int top = std::min(LEVELS - 1, int(std::log2(N / T)));
        for (int j = 0; j * (T << top) < N; j++) for (int i = 0; i * (T << top) < N; i++) node(top, i, j);
        meshesNow = std::max(meshesNow, meshes);
        views++;
    }
    r.triangles /= views; r.draws /= views;
    r.meshes = double(meshesNow);
    r.vertexMb = double(meshesNow) * bytesPerMesh / 1048576;
    r.newMbPerSecond = double(made) * bytesPerMesh / 1048576 / (length / 30);
    return r;
}

// Right-triangulated irregular network (the "Martini" method): triangles of a T x T tile for a largest error
static int rtin(int tx, int ty, int T, int s, double allowed, std::vector<float>& err)
{
    const int G = T + 1;
    err.assign(size_t(G) * G, 0);
    auto z = [&](int x, int y) { return h((tx * T + x) * s, (ty * T + y) * s); };
    const int all = T * T * 2 - 2, last = all - T * T;
    for (int pass = 0; pass < 2; pass++)
    {
        for (int i = all - 1; i >= 0 && pass == 0; i--)
        {
            int id = i + 2, ax = 0, ay = 0, bx = 0, by = 0, cx = 0, cy = 0;
            if (id & 1) bx = by = cx = T; else ax = ay = cy = T;
            while ((id >>= 1) > 1) { const int mx = (ax + bx) >> 1, my = (ay + by) >> 1; if (id & 1) { bx = ax; by = ay; ax = cx; ay = cy; } else { ax = bx; ay = by; bx = cx; by = cy; } cx = mx; cy = my; }
            const int mx = (ax + bx) >> 1, my = (ay + by) >> 1;
            float& m = err[size_t(my) * G + mx];
            m = std::max(m, std::fabs((z(ax, ay) + z(bx, by)) / 2 - z(mx, my)));
            if (i < last) m = std::max(m, std::max(err[size_t((ay + cy) >> 1) * G + ((ax + cx) >> 1)], err[size_t((by + cy) >> 1) * G + ((bx + cx) >> 1)]));
        }
    }
    int count = 0;
    std::function<void(int, int, int, int, int, int)> walk = [&](int ax, int ay, int bx, int by, int cx, int cy) {
        const int mx = (ax + bx) >> 1, my = (ay + by) >> 1;
        if (std::abs(ax - cx) + std::abs(ay - cy) > 1 && err[size_t(my) * G + mx] > allowed) { walk(cx, cy, ax, ay, mx, my); walk(bx, by, cx, cy, mx, my); }
        else count++;
    };
    walk(0, 0, T, T, T, 0);
    walk(T, T, 0, 0, 0, T);
    return count;
}

int main()
{
    makeLand();
    double worst = 0, biggest[LEVELS] = {}, usual[LEVELS] = {};
    printf("levels: error of drawing level L+1 instead of L, units (99.9%% of points / worst)\n");
    for (int L = 0; L < LEVELS - 1; L++)
    {
        usual[L] = levelError(L, 0.999); biggest[L] = levelError(L, 1);
        printf("  %d -> %d: %.2f / %.2f\n", L, L + 1, usual[L], biggest[L]);
        worst = std::max(worst, usual[L] / double(1 << L)); // the same range per level must hold for all
    }
    const double range = worst * K / kPixels;
    printf("level 0 must reach %.0f cells for %.0f pixels\n\n", range, kPixels);
    printf("%-44s %9s %6s %7s %9s %11s %s\n", "method", "triangles", "draws", "meshes", "vertex MB", "new MB/s", "largest jump in one frame, pixels");
    auto row = [&](const char* name, const Result& r, double jump) { printf("%-44s %9.0f %6.0f %7.0f %9.1f %11.2f %.3f\n", name, r.triangles, r.draws, r.meshes, r.vertexMb, r.newMbPerSecond, jump); };
    const double popUsual = worst * K / range;
    // morph: the change is spread over a part of the range; the camera flies 30 units a second at 60 frames
    auto morphJump = [&](double zone) { double m = 0; for (int L = 0; L < LEVELS - 1; L++) m = std::max(m, usual[L] * K / (range * (1 << L)) * (0.5 / (zone * range * (1 << L)))); return m; };
    for (int T : {32, 64, 128})
    {
        char name[96];
        const double list = T * T * 6.0 * 16, strip = (T * (2.0 * (T + 1) + 2)) * 16, skirts = 4 * (2.0 * (T + 1) + 2) * 16;
        snprintf(name, sizeof name, "tiles %d, skirts, no morph, triangle list", T);
        if (range >= 1.5 * T) row(name, quadtree(T, range, true, 2, list + 4 * T * 6.0 * 16), popUsual);
        snprintf(name, sizeof name, "tiles %d, skirts, no morph, strips", T);
        if (range >= 1.5 * T) row(name, quadtree(T, range, true, 2, strip + skirts), popUsual);
        snprintf(name, sizeof name, "tiles %d, morph, whole tiles, strips", T);
        const double w = std::max(range, 3.2 * T), q = std::max(range, 1.9 * T);
        row(name, quadtree(T, w, false, 2, strip + skirts), morphJump(0.5 - 1.4142 * T / w));
        snprintf(name, sizeof name, "tiles %d, morph, quarters, strips", T);
        row(name, quadtree(T, q, true, 2, strip + 2 * skirts), morphJump(0.5 - 0.7071 * T / q));
    }
    // RTIN: the triangles a tile needs for the same error at its distance, tiles of 64 with the same quadtree
    for (int T : {64, 128})
    {
        std::vector<float> err;
        double tris = 0; int n = 0, views = 0;
        size_t bytes = 0;
        double ms = 0;
        for (int step = 0; step < 6; step++)
        {
            const Cam c = {1200.0 + step * 150, 1400.0 + step * 90, step * 1.1};
            views++;
            std::function<void(int, int, int)> node = [&](int L, int i, int j) {
                const double s = double(T << L);
                if (i * s >= N || j * s >= N) return;
                const double d = distanceTo(c, i * s, j * s, s);
                if (L > 0 && d < range * double(1 << (L - 1))) { for (int k = 0; k < 4; k++) node(L - 1, 2 * i + (k & 1), 2 * j + (k >> 1)); return; }
                const auto t0 = std::chrono::steady_clock::now();
                const int t = rtin(i, j, T, 1 << L, std::max(d, 1.0) * kPixels / K, err);
                ms += std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
                bytes += size_t(t) * 3 * 16 + size_t(T) * 4 * 6 * 16;
                if (seen(c, i * s, j * s, s)) tris += t;
                n++;
            };
            const int top = std::min(LEVELS - 1, int(std::log2(N / T)));
            for (int j = 0; j * (T << top) < N; j++) for (int i = 0; i * (T << top) < N; i++) node(top, i, j);
        }
        printf("tiles %d, adaptive triangles (RTIN), skirts      %9.0f      - %7.0f %9.1f   %.2f ms to make one mesh, jumps up to %.0f pixels, again whenever the distance changes\n", T, tris / views, double(n) / views, double(bytes) / views / 1048576, ms / n, kPixels);
    }
    // the time to write one strip mesh
    {
        const int T = 64;
        std::vector<float> out(size_t(T) * (2 * (T + 1) + 2) * 4);
        float sum = 0;
        const auto t0 = std::chrono::steady_clock::now();
        for (int k = 0; k < 2000; k++)
        {
            float* p = out.data();
            const int bx = (k * 37) % (N - T), by = (k * 91) % (N - T);
            for (int y = 0; y < T; y++) for (int x = 0; x <= T; x++) for (int v = 0; v < 2; v++) { p[0] = float(bx + x); p[1] = float(by + y + v); p[2] = h(bx + x, by + y + v); p[3] = h(bx + (x & ~1), by + ((y + v) & ~1)); p += 4; }
            sum += out[size_t(k) % out.size()];
        }
        printf("\none strip mesh of 64 x 64 cells: %.3f ms (%g)\n", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() / 2000, double(sum));
    }
}
