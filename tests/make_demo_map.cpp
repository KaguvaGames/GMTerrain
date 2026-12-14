// Makes the demo's island (datafiles/island.gmterrain) with the core itself: noise, rain, paint rules. Usage: make_demo_map <file>
#include "tr_edit.h"
#include "tr_file.h"
#include "tr_query.h"

#include <cstdio>

using namespace gmterrain;

int main(int argc, char** argv)
{
    const int N = 2048;
    Terrain t(N, N, 64, 4, 2.0);
    t.createAll();
    t.undoLimit = 0;
    std::vector<float> z(static_cast<std::size_t>(N + 1) * (N + 1));
    for (int y = 0; y <= N; y++)
        for (int x = 0; x <= N; x++)
        {
            const double u = x / double(N), v = y / double(N);
            // bend the plane a little, so that nothing looks like a grid
            const double bx = u * 6 + 0.35 * fractal2(u * 5, v * 5, 11, 3), by = v * 6 + 0.35 * fractal2(u * 5 + 9, v * 5, 12, 3);
            const double du = u * 2 - 1, dv = v * 2 - 1;
            const double coast = 1 - smooth((std::sqrt(du * du + dv * dv) + 0.16 * fractal2(u * 4, v * 4, 13, 4) - 0.55) / 0.38); // 1 inside, 0 in the sea
            double ridge = 0, amp = 0.5, f = 1, keep = 1;
            for (int o = 0; o < 6; o++)
            {
                double n = 1 - std::fabs(fractal2(bx * f, by * f, 20u + static_cast<unsigned>(o), 1)) * 1.6;
                n = std::max(0.0, n);
                n *= n * keep;
                keep = std::min(1.0, n * 1.8);
                ridge += n * amp;
                amp *= 0.5;
                f *= 2.03;
            }
            const double mountains = smooth((fractal2(u * 3.1 + 4, v * 3.1, 14, 2) + 0.18) / 0.55);
            const double hills = 26 + 22 * fractal2(bx * 1.3, by * 1.3, 15, 5);
            z[static_cast<std::size_t>(y) * (N + 1) + static_cast<std::size_t>(x)] = static_cast<float>(-40 + coast * (40 + hills + mountains * ridge * 430));
        }
    const Rect all = {0, 0, N, N};
    t.writeHeights(all, z.data(), false);
    Erosion e;
    e.drops = 1400000;
    e.life = 60;
    erode(t, all, e, nullptr);
    auto rule = [&](int layer, double lowZ, double highZ, double fadeZ, double lowS, double highS, double fadeS, double wobble, double strength) {
        t.rules.push_back({layer, lowZ, highZ, fadeZ, lowS, highS, fadeS, wobble, 60, strength, static_cast<std::uint32_t>(layer)});
    };
    rule(2, -1e9, 5, 4, -1e30, 1e30, 0, 3, 1);       // beaches and the bottom of the sea
    rule(3, 225, 1e9, 30, -1e30, 42, 8, 40, 1);      // snow
    rule(1, -1e9, 1e9, 0, 33, 1e30, 8, 0, 1);        // steep = rock
    applyRules(t, all);
    float low = 0, high = 0;
    t.range(low, high);
    std::printf("heights %.1f .. %.1f\n", static_cast<double>(low), static_cast<double>(high));
    const int r = saveFile(t, argc > 1 ? argv[1] : "island.gmterrain", Heights16);
    std::printf("saved: %d %s\n", r, lastError().text.c_str());
    return r;
}
