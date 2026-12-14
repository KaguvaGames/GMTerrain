// GMTerrain core: changing the land.
#pragma once

#include "tr_terrain.h"

namespace gmterrain
{

struct Brush
{
    double x = 0, y = 0, radius = 1; // the game's units
    double hardness = 0;             // 0..1: how much of the radius has the full effect
    double weight(double px, double py) const; // 0..1
    Rect points(const Terrain& t) const;       // may be empty
    Rect cells(const Terrain& t) const;
};

enum StampMode
{
    StampAdd = 0,
    StampHighest = 1,
    StampLowest = 2,
    StampReplace = 3
};

// All return the number of points (or cells) in reach of the brush, or an error
int raise(Terrain& t, const Brush& b, double amount);
int flatten(Terrain& t, const Brush& b, double height, double strength);
int smoothen(Terrain& t, const Brush& b, double strength);
int roughen(Terrain& t, const Brush& b, double amount, double size, std::uint32_t seed);
int paint(Terrain& t, const Brush& b, int layer, double strength);
int dig(Terrain& t, const Brush& b, bool hole);
// shape: w x h heights, 0..1 as a rule, stretched to sizeX x sizeY around x, y, turned by angle degrees, times amount
int stamp(Terrain& t, const float* shape, int w, int h, double x, double y, double sizeX, double sizeY, double angle, double amount, StampMode mode);

struct Erosion
{
    int drops = 50000, life = 40;
    double inertia = 0.05, capacity = 4, erode = 0.3, deposit = 0.3, evaporate = 0.02, gravity = 4, least = 0.01;
    int radius = 3;
    std::uint32_t seed = 1;
};
int erode(Terrain& t, const Rect& points, const Erosion& e, const Brush* only); // rain that carries soil downhill

int applyRules(Terrain& t, const Rect& points);

enum ValueFormat
{
    ValueF32 = 0,
    ValueU16 = 1,
    ValueS16 = 2,
    ValueU16Big = 3, // high byte first
    ValueU8 = 4
};
std::size_t valueBytes(int format);
// A grid of w x h values becomes these points, stretched if the sizes differ. Whole numbers go from 0 = low to their largest = high,
// floats from 0 = low to 1 = high
int importHeights(Terrain& t, const std::uint8_t* data, ValueFormat format, int w, int h, double low, double high, const Rect& points);

void addLayer(std::uint8_t* w, int layers, int layer, double strength); // the sum stays 255

} // namespace gmterrain
