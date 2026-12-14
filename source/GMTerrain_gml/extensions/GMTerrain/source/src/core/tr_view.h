// GMTerrain core: what a camera has to draw. docs/LOD.md explains the method and the measurements behind it.
//
// Each tile of each level has one mesh: a triangle strip in four quarters, with skirts. Near the camera level 0 is drawn, further away
// the coarser ones. Before a level ends, its vertices slide into the shape of the next one, so nothing pops and nothing cracks.
#pragma once

#include "tr_jobs.h"
#include "tr_terrain.h"

#include <array>
#include <map>

namespace gmterrain
{

struct MeshVertex
{
    float x, y, z, z2; // x, y: point of the level. z2: the height where the vertex goes as it becomes part of the next level
};

struct MeshData
{
    std::vector<MeshVertex> v;
    std::array<int, 5> first{}; // quarter q = first[q] .. first[q + 1]
};

// Everything a mesh is made of, copied, so that any thread can make it
struct MeshTask : Task
{
    int T = 0, level = 0, i = 0, j = 0, lastX = 0, lastY = 0;
    double cell = 1;
    std::uint32_t version = 0;
    std::vector<float> z; // (T + 1)^2
    std::vector<std::uint8_t> hole;
    MeshData made;
    void run() override;
};

struct Draw
{
    std::int32_t slot, level, first, count;
};

struct Camera
{
    double x = 0, y = 0, z = 0;
    double planes[6][4] = {}; // inside: ax + by + cz + d >= 0
    void look(const double view[16], const double projection[16]);
    bool sees(double x0, double y0, double z0, double x1, double y1, double z1) const;
};

struct View
{
    double range = 0; // cells around the camera in full detail; 0 = 4 tiles
    struct Mesh
    {
        int slot = -1; // -1: not made yet
        std::uint32_t version = 0, used = 0;
        std::array<int, 5> first{};
        std::shared_ptr<MeshTask> task;
    };
    std::map<std::uint64_t, Mesh> meshes;
    std::vector<int> freeSlots, dropped;
    int slots = 0;
    struct Upload
    {
        int slot;
        MeshData data;
    };
    std::vector<Upload> uploads;

    double levelRange(const Terrain& t, int level) const;
    double morphStart(const Terrain& t, int level) const;
    double cameraHeight(const Terrain& t, double x, double y, double z) const; // above the ground, in cells

    // The meshes to draw, near ones first within each level. wait: make and load everything now
    void select(Terrain& t, const Camera& c, bool wait, std::vector<Draw>& out);
    void finish(Terrain& t); // takes over what other threads made; forgets meshes nobody drew for a while
    void forget();           // the game lost its vertex buffers, or starts again
    int working = 0;         // meshes that other threads are making
    int missing = 0;         // the last select drew this many tiles coarser than it should
    double lastHeight = 0;   // camera height of the last select, for the shader

private:
    struct Walk;
    void place(Mesh& m, MeshData&& data, std::uint32_t version);
    void dropSlot(Mesh& m);
    std::shared_ptr<MeshTask> taskFor(const Terrain& t, const Tile& tile) const;
};

} // namespace gmterrain
