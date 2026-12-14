#include "tr_view.h"

#include "tr_query.h"

namespace gmterrain
{
namespace
{
std::uint64_t keyOf(int l, int i, int j) { return static_cast<std::uint64_t>(l) << 48 | static_cast<std::uint64_t>(j) << 24 | static_cast<std::uint64_t>(i); }
constexpr int kMostTasks = 32;
constexpr std::uint32_t kKeepFrames = 120;
} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// The mesh of a tile
// ---------------------------------------------------------------------------------------------------------------------

void MeshTask::run()
{
    const int row = T + 1, half = T / 2;
    auto height = [&](int x, int y) { return z[static_cast<std::size_t>(y * row + x)]; };
    auto open = [&](int x, int y) { return x >= 0 && y >= 0 && x < lastX && y < lastY && (hole.empty() || !hole[static_cast<std::size_t>(y * T + x)]); };
    auto vertex = [&](int x, int y, float down) {
        return MeshVertex{static_cast<float>(i * T + x), static_cast<float>(j * T + y), height(x, y) - down, height(x & ~1, y & ~1) - down};
    };
    // how far a border may be from the same border of the next level, with room to spare
    float off = 0;
    for (int k = 0; k <= T; k++)
        for (const auto& p : {std::array<int, 2>{k, 0}, {k, lastY}, {0, k}, {lastX, k}})
            if (p[0] <= lastX && p[1] <= lastY)
                off = std::max(off, std::abs(height(p[0], p[1]) - height(p[0] & ~1, p[1] & ~1)));
    const float skirt = static_cast<float>(off * 2 + std::ldexp(cell, level) * 0.25);

    std::vector<MeshVertex>& v = made.v;
    v.reserve(static_cast<std::size_t>(4 * half * (2 * half + 4) + 16 * (half + 2)));
    for (int q = 0; q < 4; q++)
    {

        made.first[static_cast<std::size_t>(q)] = static_cast<int>(v.size());
        bool gap = false;
        auto add = [&](const MeshVertex& a, const MeshVertex& b) {
            if (gap && !v.empty()) // two invisible triangles lead to the next strip, also from quarter to quarter. Strips have an even length, so the winding stays right
            {
                v.push_back(v.back());
                v.push_back(a);
            }
            gap = false;
            v.push_back(a);
            v.push_back(b);
        };
        const int x0 = q & 1 ? half : 0, y0 = q & 2 ? half : 0, x1 = std::min(lastX, x0 + half), y1 = std::min(lastY, y0 + half);
        for (int x = x0; x < x1; x++)
        {
            gap = true;
            for (int y = y0; y < y1; y++)
            {
                if (!open(x, y))
                {
                    gap = true;
                    continue;
                }
                if (gap)
                    add(vertex(x, y, 0), vertex(x + 1, y, 0));
                add(vertex(x, y + 1, 0), vertex(x + 1, y + 1, 0));
            }
        }
        // skirts on the two outer sides, seen from outside
        auto side = [&](int from, int to, bool flip, auto point, auto inside) {
            gap = true;
            for (int k = from; k < to; k++)
            {
                if (!inside(k))
                {
                    gap = true;
                    continue;
                }
                auto pair = [&](int n) {
                    const std::array<int, 2> p = point(n);
                    const MeshVertex top = vertex(p[0], p[1], 0), low = vertex(p[0], p[1], skirt);
                    flip ? add(low, top) : add(top, low);
                };
                if (gap)
                    pair(k);
                pair(k + 1);
            }
        };
        const int ex = q & 1 ? lastX : 0, ey = q & 2 ? lastY : 0;
        if (x1 > x0 && y1 > y0)
        {
            side(x0, x1, (q & 2) != 0, [&](int k) { return std::array<int, 2>{k, ey}; }, [&](int k) { return open(k, q & 2 ? lastY - 1 : 0); });
            side(y0, y1, (q & 1) == 0, [&](int k) { return std::array<int, 2>{ex, k}; }, [&](int k) { return open(q & 1 ? lastX - 1 : 0, k); });
        }
    }
    made.first[4] = static_cast<int>(v.size());
}

std::shared_ptr<MeshTask> View::taskFor(const Terrain& t, const Tile& tile) const
{
    auto m = std::make_shared<MeshTask>();
    const int s = 1 << tile.level;
    m->T = t.T;
    m->level = tile.level;
    m->i = tile.i;
    m->j = tile.j;
    m->lastX = std::min(t.T, t.W / s - tile.i * t.T);
    m->lastY = std::min(t.T, t.H / s - tile.j * t.T);
    m->cell = t.cell;
    m->version = tile.version;
    const std::size_t row = static_cast<std::size_t>(t.T + 1);
    m->z.resize(row * row);
    for (int y = 0; y <= t.T; y++)
        std::memcpy(&m->z[static_cast<std::size_t>(y) * row], &tile.z[t.at(0, y)], row * 4);
    m->hole = tile.hole;
    return m;
}

// ---------------------------------------------------------------------------------------------------------------------
// Camera
// ---------------------------------------------------------------------------------------------------------------------

void Camera::look(const double a[16], const double b[16])
{
    double m[16];
    for (int r = 0; r < 4; r++)
        for (int c = 0; c < 4; c++)
        {
            m[r * 4 + c] = 0;
            for (int k = 0; k < 4; k++)
                m[r * 4 + c] += a[r * 4 + k] * b[k * 4 + c];
        }
    // a point is a row: clip = (x, y, z, 1) * m. Near is z >= -w, right for OpenGL and a little generous for Direct3D
    for (int p = 0; p < 6; p++)
        for (int r = 0; r < 4; r++)
            planes[p][r] = m[r * 4 + 3] + (p & 1 ? -1 : 1) * m[r * 4 + p / 2];
}

bool Camera::sees(double x0, double y0, double z0, double x1, double y1, double z1) const
{
    for (const auto& p : planes)
        if (p[0] * (p[0] > 0 ? x1 : x0) + p[1] * (p[1] > 0 ? y1 : y0) + p[2] * (p[2] > 0 ? z1 : z0) + p[3] < 0)
            return false;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Levels
// ---------------------------------------------------------------------------------------------------------------------

double View::levelRange(const Terrain& t, int level) const
{
    // below 1.5 tiles a level would have no room to change into the next one
    return std::ldexp(std::max(range > 0 ? range : 4.0 * t.T, 1.5 * t.T), level);
}

// A tile of this level can reach as far into the range of the level below as its diagonal: up to there it must keep its own shape
double View::morphStart(const Terrain& t, int level) const { return levelRange(t, level) * 0.5 + 1.41421357 * std::ldexp(0.5 * t.T, level); }

double View::cameraHeight(const Terrain& t, double x, double y, double z) const
{
    double ground = 0;
    heightAt(t, std::min(std::max(x, 0.0), t.W * t.cell), std::min(std::max(y, 0.0), t.H * t.cell), ground);
    return std::max(0.0, z - ground) / t.cell;
}

void View::dropSlot(Mesh& m)
{
    if (m.slot < 0)
        return;
    uploads.erase(std::remove_if(uploads.begin(), uploads.end(), [&](const Upload& u) { return u.slot == m.slot; }), uploads.end());
    freeSlots.push_back(m.slot);
    dropped.push_back(m.slot);
    m.slot = -1;
}

void View::place(Mesh& m, MeshData&& data, std::uint32_t version)
{
    if (m.slot < 0)
    {
        if (freeSlots.empty())
            m.slot = slots++;
        else
        {
            m.slot = freeSlots.back();
            freeSlots.pop_back();
            dropped.erase(std::remove(dropped.begin(), dropped.end(), m.slot), dropped.end());
        }
    }
    m.version = version;
    m.first = data.first;
    for (Upload& u : uploads)
        if (u.slot == m.slot)
        {
            u.data = std::move(data);
            return;
        }
    uploads.push_back({m.slot, std::move(data)});
}

void View::finish(Terrain& t)
{
    working = 0;
    for (auto it = meshes.begin(); it != meshes.end();)
    {
        Mesh& m = it->second;
        if (m.task && m.task->ended())
        {
            if (m.task->ran())
                place(m, std::move(m.task->made), m.task->version);
            m.task.reset();
        }
        if (!m.task && m.used + kKeepFrames < t.frame)
        {
            dropSlot(m);
            it = meshes.erase(it);
            continue;
        }
        working += m.task ? 1 : 0;
        ++it;
    }
}

void View::forget()
{
    for (auto& m : meshes)
        if (m.second.task)
            cancelTask(*m.second.task);
    meshes.clear();
    uploads.clear();
    freeSlots.clear();
    dropped.clear();
    slots = 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Choosing what to draw
// ---------------------------------------------------------------------------------------------------------------------

struct View::Walk
{
    Terrain& t;
    View& v;
    const Camera& cam;
    bool wait;
    double px, py, h2; // the camera in cells
    std::vector<std::shared_ptr<MeshTask>> now; // to make before drawing
    struct Pick
    {
        double d;
        int level, first, count;
        std::uint64_t key;
    };
    std::vector<Pick> picks;

    double distance(int s, int i, int j) const // to the tile with sides of s cells, as the shader measures it
    {
        const double x0 = static_cast<double>(i) * s, y0 = static_cast<double>(j) * s;
        const double x1 = std::min<double>(t.W, x0 + s), y1 = std::min<double>(t.H, y0 + s);
        const double dx = px < x0 ? x0 - px : px > x1 ? px - x1 : 0, dy = py < y0 ? y0 - py : py > y1 ? py - y1 : 0;
        return std::sqrt(dx * dx + dy * dy + h2);
    }
    bool seen(int s, int i, int j) const // only the area: a coarse tile doesn't know how high the finer ones reach
    {
        const double c = t.cell * s;
        return cam.sees(i * c, j * c, t.boundLow, (i + 1) * c, (j + 1) * c, t.boundHigh);
    }
    // Is there a mesh to draw? If not it is on its way
    bool ready(int l, int i, int j, bool urgent)
    {
        const bool force = wait && urgent;
        const bool there = force ? t.loadNow(l, i, j) : t.request(l, i, j, urgent);
        Mesh& m = v.meshes[keyOf(l, i, j)];
        m.used = t.frame;
        const Tile* tile = t.tile(l, i, j);
        if (!there || !tile)
            return m.slot >= 0;
        if (m.slot >= 0 && (!urgent || m.version == tile->version))
            return true;
        if (m.slot >= 0 || force) // changed: the new shape must be seen at once
        {
            if (m.task && m.task->version == tile->version && std::find(now.begin(), now.end(), m.task) != now.end())
                return true;
            if (m.task)
            {
                cancelTask(*m.task);
                v.working--;
            }
            m.task = v.taskFor(t, *tile);
            now.push_back(m.task);
            return true;
        }
        if (!m.task && v.working < (urgent ? 2 : 1) * kMostTasks)
        {
            m.task = v.taskFor(t, *tile);
            v.working++;
            submitTask(m.task, urgent);
        }
        return false;
    }
    void draw(int l, int i, int j, int quarters) // bits
    {
        const Tile* tile = t.tile(l, i, j);
        const int n = t.T / kBlock, half = n / 2, s = t.T << l;
        const double c = std::ldexp(t.cell, l) * kBlock;
        for (int q = 0; tile && q < 4; q++)
        {
            if (!(quarters >> q & 1))
                continue;
            float lo = INFINITY, hi = -INFINITY;
            const int bx = q & 1 ? half : 0, by = q & 2 ? half : 0;
            for (int y = by; y < by + half; y++)
                for (int x = bx; x < bx + half; x++)
                {
                    lo = std::min(lo, tile->blocks[static_cast<std::size_t>(y * n + x) * 2]);
                    hi = std::max(hi, tile->blocks[static_cast<std::size_t>(y * n + x) * 2 + 1]);
                }
            const double x0 = (i * n + bx) * c, y0 = (j * n + by) * c;
            if (lo > hi || !cam.sees(x0, y0, static_cast<double>(lo), x0 + half * c, y0 + half * c, static_cast<double>(hi)))
                quarters &= ~(1 << q);
        }
        const double d = distance(s, i, j);
        for (int q = 0; q < 4; q++) // quarters that follow each other in the mesh are one draw
        {
            if (!(quarters >> q & 1))
                continue;
            int end = q + 1;
            while (end < 4 && (quarters >> end & 1))
                end++;
            picks.push_back({d, l, q, end, keyOf(l, i, j)});
            q = end;
        }
    }
    void visit(int l, int i, int j, bool visible) // it has a mesh. What is not visible is only prepared, for when the camera turns
    {
        const int s = t.T << l;
        if (l == 0)
            return visible ? draw(l, i, j, 15) : void();
        const double r = v.levelRange(t, l - 1);
        int go = 0, stay = 0, later = 0;
        bool all = true;
        for (int q = 0; q < 4; q++)
        {
            const int ci = i * 2 + (q & 1), cj = j * 2 + (q >> 1);
            if (ci >= t.tilesX(l - 1) || cj >= t.tilesY(l - 1))
                continue;
            const double d = distance(s / 2, ci, cj);
            const bool need = d < r, see = visible && need && seen(s / 2, ci, cj);
            bool is = false;
            if (d < r * 1.25)
            {
                is = ready(l - 1, ci, cj, see);
                all = all && (is || !see);
            }
            if (!need)
                stay |= 1 << q;
            else if (see)
                go |= 1 << q;
            else if (is)
                later |= 1 << q;
        }
        for (int q = 0; q < 4; q++)
            if (later >> q & 1)
                visit(l - 1, i * 2 + (q & 1), j * 2 + (q >> 1), false);
        if (!visible)
            return;
        if (!all)
        {
            v.missing++;
            return draw(l, i, j, 15);
        }
        if (stay)
            draw(l, i, j, stay);
        for (int q = 0; q < 4; q++)
            if (go >> q & 1)
                visit(l - 1, i * 2 + (q & 1), j * 2 + (q >> 1), true);
    }
};

void View::select(Terrain& t, const Camera& c, bool wait, std::vector<Draw>& out)
{
    finish(t);
    missing = 0;
    lastHeight = cameraHeight(t, c.x, c.y, c.z);
    Walk w{t, *this, c, wait, c.x / t.cell, c.y / t.cell, lastHeight * lastHeight, {}, {}};
    const int top = t.levels - 1;
    for (int j = 0; j < t.tilesY(top); j++)
        for (int i = 0; i < t.tilesX(top); i++)
            if (w.ready(top, i, j, true))
                w.visit(top, i, j, w.seen(t.T << top, i, j));
            else
                missing++;
    parallelFor(static_cast<int>(w.now.size()), [&](int k) { w.now[static_cast<std::size_t>(k)]->run(); });
    for (auto& m : w.now)
    {
        Mesh& mesh = meshes[keyOf(m->level, m->i, m->j)];
        place(mesh, std::move(m->made), m->version);
        mesh.task.reset();
    }
    std::stable_sort(w.picks.begin(), w.picks.end(), [](const Walk::Pick& a, const Walk::Pick& b) { return a.level != b.level ? a.level < b.level : a.d < b.d; });
    out.clear();
    for (const Walk::Pick& p : w.picks)
    {
        const Mesh& m = meshes[p.key];
        const int first = m.first[static_cast<std::size_t>(p.first)], count = m.first[static_cast<std::size_t>(p.count)] - first;
        if (m.slot >= 0 && count > 0)
            out.push_back({m.slot, p.level, first, count});
    }
}

} // namespace gmterrain
