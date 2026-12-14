// GMTerrain core: questions about the land, and things to put on it. Positions are in the game's units (cells * cell size), heights go up.
#pragma once

#include "tr_terrain.h"

namespace gmterrain
{

struct Spot
{
    double x = 0, y = 0, z = 0;
    double nx = 0, ny = 0, nz = 1; // smooth
    double slope = 0;              // degrees
    int layer = 0;                 // the strongest one
    double weights[kMaxLayers] = {}; // 0..1
    bool hole = false;
    int level = -1; // the finest level that was there; 0 = exact, -1 = outside the map or nothing loaded
};

// The height on the triangle below or above the point. Returns the level that answered, -1 outside the map or if nothing is loaded
int heightAt(const Terrain& t, double x, double y, double& z);
int slopeAt(const Terrain& t, double x, double y, double& gx, double& gy); // how much the land rises per unit, smooth
bool spotAt(const Terrain& t, double x, double y, Spot& out);

struct Ray
{
    double x, y, z, dx, dy, dz; // the direction has length 1
    double length;
};
struct Hit : Spot
{
    double distance = 0;
    bool below = false; // hit from underneath
    double fx = 0, fy = 0, fz = 1; // the triangle's own normal
};
bool rayCast(const Terrain& t, const Ray& r, Hit& hit);

struct Scatter
{
    double spacing = 1, jitter = 1, density = 1;
    double lowZ = -1e30, highZ = 1e30, lowSlope = 0, highSlope = 90;
    int layer = -1;
    double least = 0.5; // weight of the layer, 0..1
    double lowScale = 1, highScale = 1;
    double clump = 0, clumpSize = 20, sink = 0;
    std::uint32_t seed = 1;
};
struct Thing // what terrain_scatter writes: 32 bytes
{
    float x, y, z, scale, angle, nx, ny, random;
};
// Things in x0 <= x < x1, y0 <= y < y1: the same ones however an area is cut into parts. false = a part is not loaded
bool scatter(const Terrain& t, double x0, double y0, double x1, double y1, const Scatter& s, std::size_t most, std::vector<Thing>& out);

// Copies of a model, one for each thing, as one list of vertices. The model: position (3 floats), normal (3 floats), the rest is copied
void bake(const std::uint8_t* model, std::size_t vertices, std::size_t stride, bool normals, const std::uint8_t* things, std::size_t count, double lean, std::vector<std::uint8_t>& out);

enum MeshPart
{
    MeshNormal = 1,
    MeshWeights = 2, // layers 1, 2, 3 in red, green, blue
    MeshTexcoord = 4 // points
};
// A list of triangles of these cells, every `step`-th point. Holes are left out. Returns the number of vertices, or an error
int landMesh(const Terrain& t, const Rect& cells, int step, int parts, std::vector<std::uint8_t>& out);

} // namespace gmterrain
