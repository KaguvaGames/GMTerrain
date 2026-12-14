// GMTerrain core: the land itself.
//
// Points and cells: a map of W x H cells has (W + 1) x (H + 1) points with a height each. Point (x, y) is at x * cell, y * cell. A cell is two
// triangles, split from its right-top corner (x + 1, y) to its left-bottom corner (x, y + 1).
//
// Levels: level 0 has every point, level L every 2^L-th. Each level is cut into tiles of T x T of its own cells. A tile keeps its border points and
// one more point all around, so that it can be drawn, lit and questioned without its neighbours. What tiles share is written to all of them.
#pragma once

#include "tr_common.h"

#include <functional>
#include <unordered_map>

namespace gmterrain
{

constexpr int kMaxLayers = 8;
constexpr int kMaxCells = 65536;
constexpr int kBlock = 8; // cells along a block with its own lowest and highest point

struct Tile
{
    int level = 0, i = 0, j = 0;
    std::vector<float> z;           // (T + 3)^2, point (x, y) with -1 <= x, y <= T + 1 at (y + 1) * (T + 3) + x + 1
    std::vector<std::uint8_t> w;    // the same points, `layers` bytes each with the sum 255; empty with one layer
    std::vector<std::uint8_t> hole; // T x T bytes, 1 = hole; empty = no holes
    std::vector<float> blocks;      // lowest, highest of each block of kBlock x kBlock cells
    float minZ = 0, maxZ = 0;       // over the points 0..T that are on the map
    std::uint32_t version = 0;      // counts changes of the shape: meshes compare it
    std::uint32_t used = 0;         // the last frame somebody needed it
    bool edited = false;            // differs from the file, or from the last terrain_mark_saved
    int children = 0;               // loaded tiles below this one
};

class Source; // where a streamed map reads its tiles
struct LoadTask;
struct View;
struct Window;

struct Stroke // one step of undo
{
    struct Part
    {
        int i = 0, j = 0;               // a tile of level 0
        std::vector<float> z;           // (T + 1)^2 points
        std::vector<std::uint8_t> w;
        std::vector<std::uint8_t> hole; // T x T
        bool hadZ = false, hadW = false, hadHole = false;
        Rect zr, wr, hr;                // what changed, in points (cells for holes) of the map
    };
    std::vector<Part> parts;
    std::size_t bytes() const;
};

struct Rule
{
    int layer;
    double lowZ, highZ, fadeZ, lowSlope, highSlope, fadeSlope, wobble, wobbleSize, strength;
    std::uint32_t seed;
};

class Terrain
{
public:
    Terrain(int cellsX, int cellsY, int tile, int layers, double cell);
    ~Terrain();
    Terrain(const Terrain&) = delete;
    Terrain& operator=(const Terrain&) = delete;

    // --- size ---------------------------------------------------------------------------------------------------------
    const int W, H, T, P, layers, levels; // P = T + 3: points along a tile's arrays
    const double cell;
    int tilesX(int level) const { return (W + (T << level) - 1) / (T << level); }
    int tilesY(int level) const { return (H + (T << level) - 1) / (T << level); }
    std::size_t at(int x, int y) const { return static_cast<std::size_t>(y + 1) * static_cast<std::size_t>(P) + static_cast<std::size_t>(x + 1); }

    // --- tiles --------------------------------------------------------------------------------------------------------
    Tile* tile(int level, int i, int j) const
    {
        if (level < 0 || level >= levels || i < 0 || j < 0 || i >= tilesX(level) || j >= tilesY(level))
            return nullptr;
        return grid_[static_cast<std::size_t>(level)][slot(level, i, j)].get();
    }
    // A tile of level 0 with this point. Points on a border are in two or four: any that is loaded
    Tile* pointTile(int x, int y) const
    {
        const int i = std::min(x / T, tilesX(0) - 1), j = std::min(y / T, tilesY(0) - 1);
        if (Tile* t = tile(0, i, j))
            return t;
        const bool left = x == i * T && i > 0, top = y == j * T && j > 0;
        if (Tile* t = left ? tile(0, i - 1, j) : nullptr)
            return t;
        if (Tile* t = top ? tile(0, i, j - 1) : nullptr)
            return t;
        return left && top ? tile(0, i - 1, j - 1) : nullptr;
    }
    bool loaded(const Rect& points) const; // level 0 for all these points
    void createAll();                      // a flat land, everything in memory
    std::size_t tileBytes() const;
    int loadedTiles() const { return loadedTiles_; }
    int allTiles() const;
    std::size_t memory() const { return static_cast<std::size_t>(loadedTiles_) * tileBytes(); }
    void install(std::unique_ptr<Tile> t); // a tile that came from a file
    void drop(int level, int i, int j);
    void finishTile(Tile& t) const;        // points outside the map, lowest and highest

    float height(int x, int y) const
    {
        const Tile* t = pointTile(x, y);
        return t->z[at(x - t->i * T, y - t->j * T)];
    }
    const std::uint8_t* weights(int x, int y) const
    {
        const Tile* t = pointTile(x, y);
        return t->w.data() + at(x - t->i * T, y - t->j * T) * static_cast<std::size_t>(layers);
    }

    // --- reading and writing level 0; all levels are kept right ---------------------------------------------------------
    void readHeights(const Rect& points, float* out) const; // out: points.w() a row
    void writeHeights(const Rect& points, const float* in, bool undo);
    void readWeights(const Rect& points, std::uint8_t* out) const;
    void writeWeights(const Rect& points, const std::uint8_t* in, bool undo);
    void readHoles(const Rect& cells, std::uint8_t* out) const;
    void writeHoles(const Rect& cells, const std::uint8_t* in, bool undo);
    void range(float& low, float& high) const; // of the loaded tiles
    std::uint32_t checksum() const;

    // --- undo ----------------------------------------------------------------------------------------------------------
    void strokeBegin();
    void strokeEnd();
    bool undo(bool redo);
    void clearUndo();
    void trimUndo();
    std::size_t undoBytes() const;
    std::size_t undoCount(bool redo) const { return (redo ? redo_ : undo_).size(); }
    int strokeDepth = 0;
    std::size_t undoLimit = 64u << 20;
    Rect lastChange; // points: what the last call changed
    float boundLow = 0, boundHigh = 0; // no height is outside; only grows

    // --- files ---------------------------------------------------------------------------------------------------------
    std::shared_ptr<Source> source; // empty = the whole map lives in memory
    std::vector<std::shared_ptr<LoadTask>> loading;
    std::size_t memoryLimit = 0;    // streamed maps: above this, drop tiles that nobody needs
    std::uint32_t frame = 1;
    std::string streamError;
    bool request(int level, int i, int j, bool urgent); // true = it is there. Asks for the tiles above it first
    void finishLoads();                                 // the game's thread: installs what has arrived
    bool loadNow(int level, int i, int j);              // waits for it
    void evict();
    void markSaved();
    void patchFromEdits(Tile& t) const;                 // takes what t shares with edited tiles from them

    // --- who wants to know about changes -------------------------------------------------------------------------------
    std::unique_ptr<View> view;
    std::vector<std::unique_ptr<Window>> windows;
    std::vector<Rule> rules;

    template <class F> void eachLoaded(F f) const
    {
        for (const auto& level : grid_)
            for (const auto& t : level)
                if (t)
                    f(*t);
    }

private:
    std::vector<std::vector<std::unique_ptr<Tile>>> grid_;
    int loadedTiles_ = 0;
    std::vector<Stroke> undo_, redo_;
    Stroke now_;
    std::unordered_map<std::uint64_t, std::size_t> nowIndex_;
    std::uint32_t stamp_ = 0; // the last version that was given away

    std::size_t slot(int level, int i, int j) const { return static_cast<std::size_t>(j) * static_cast<std::size_t>(tilesX(level)) + static_cast<std::size_t>(i); }
    template <class F> void eachTile(const Rect& points, F f); // tiles of every level that have some of these points, on several threads
    void changed(const Rect& points, bool shape, bool paint);
    Stroke::Part& part(int i, int j);
    void remember(const Rect& r, int what);
    void updateBlocks(Tile& t, int x0, int y0, int x1, int y1) const;
    void fixOutside(Tile& t) const;
    LoadTask* findLoad(int level, int i, int j) const;
};

int levelsFor(int cellsX, int cellsY, int tile);

} // namespace gmterrain
