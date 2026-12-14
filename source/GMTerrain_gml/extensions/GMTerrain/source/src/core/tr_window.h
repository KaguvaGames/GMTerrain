// GMTerrain core: what the shader reads from textures: the weights of the ground layers and the normals, one texel a point.
//
// A texture is either as large as the whole map (at some level), or a square window that follows the camera. The window scrolls by
// wrapping around: a point always lands on the same texel (its number modulo the size), so moving only fills what came into view.
#pragma once

#include "tr_terrain.h"

namespace gmterrain
{

constexpr int kTexBlock = 64; // textures are filled in blocks of this many texels a side

enum TextureKind
{
    TexNormals = 0, // x, y, z from -1..1 to 0..255
    TexLayers1 = 1, // layers 1, 2, 3 in red, green, blue. Layer 0 is the rest
    TexLayers4 = 2, // layers 4, 5, 6
    TexLayers7 = 3  // layer 7
};

struct Window
{
    Window(Terrain& terrain, int kind, int size, int level); // size 0: the whole map
    Terrain& t;
    const int kind, level;
    bool whole;
    int width, height; // texels
    int bx = 0, by = 0; // the first block in view
    double cx = 0, cy = 0; // the middle, in points of the level

    void move(double x, double y); // points of level 0
    void refresh();                // everything again
    int dirty() const { return dirty_; }
    // Fills the next block that needs it, the nearest first: w x h texels of 4 bytes. false = nothing to do
    bool take(std::uint8_t* out, int& x, int& y, int& w, int& h);
    void takeAll(std::uint8_t* out); // the whole texture, row by row
    double radius() const;           // points of level 0 around the middle that are right
    void touch(const Rect& points, bool shape, bool paint);
    void arrived(const Rect& points, int fromLevel);

private:
    struct Block
    {
        bool dirty = true;
        bool wrong = true; // still shows another place. Dirty but not wrong: the land changed a little, the old texels do for a frame or two
        int from = 0; // the level it was filled from: higher than `level` while finer tiles are on their way
    };
    std::vector<Block> blocks_; // by place in the texture
    int dirty_ = 0;
    int bw() const { return width / kTexBlock; }
    int bh() const { return height / kTexBlock; }
    Block& block(int gx, int gy) { return blocks_[static_cast<std::size_t>((gy % bh()) * bw() + gx % bw())]; }
    const Block& block(int gx, int gy) const { return blocks_[static_cast<std::size_t>((gy % bh()) * bw() + gx % bw())]; }
    void soil(Block& b);
    int fill(int gx, int gy, std::uint8_t* out, std::size_t row); // returns the level it used
};

} // namespace gmterrain
