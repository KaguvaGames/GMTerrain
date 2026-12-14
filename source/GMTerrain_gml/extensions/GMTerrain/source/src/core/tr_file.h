// GMTerrain core: files. docs/FILE_FORMAT.md describes them.
#pragma once

#include "tr_jobs.h"
#include "tr_terrain.h"

#include <cstdio>
#include <mutex>

namespace gmterrain
{

enum HeightFormat // how a file keeps heights
{
    Heights16 = 0, // 65536 steps between the map's lowest and highest point
    HeightsExact = 1
};

struct FileHead
{
    int cellsX = 0, cellsY = 0, tile = 0, levels = 0, layers = 0;
    double cell = 1;
    float low = 0, high = 0;
    std::uint64_t index = 0; // where the list of tiles is
    std::uint32_t indexCrc = 0;
};
constexpr std::size_t kHeadBytes = 64, kEntryBytes = 24;

struct Entry
{
    std::uint64_t offset = 0;
    std::uint32_t bytes = 0, crc = 0;
    float minZ = 0, maxZ = 0;
};

class Source
{
public:
    FileHead head;
    std::vector<std::vector<Entry>> entries; // per level, row by row
    std::string path;                        // empty = in memory
    int state = 1;                           // HTML5: 0 on its way, 1 there, -1 failed
    std::string failure;
    bool whole() const { return !data_.empty(); }

    const Entry& entry(int level, int i, int j) const;
    std::unique_ptr<Tile> read(int level, int i, int j, std::string& error); // from any thread
    std::unique_ptr<Tile> decode(const std::uint8_t* data, std::size_t size, int level, int i, int j, std::string& error) const;
    bool bytes(std::uint64_t offset, std::size_t size, std::uint8_t* out); // from any thread
    bool readHead(const std::uint8_t* data, std::string& error);
    std::size_t indexBytes() const;
    bool readIndex(const std::uint8_t* data, std::string& error);
    void close();

    static std::shared_ptr<Source> open(const std::string& path, std::string& error);
    static std::shared_ptr<Source> open(std::vector<std::uint8_t> data, std::string& error);
    static std::shared_ptr<Source> fetch(const std::string& path); // HTML5 only
    Source() = default;
    ~Source();
    std::vector<std::uint8_t> data_; // the whole file, if it is in memory

private:
    std::FILE* file_ = nullptr;
    std::mutex lock_;
    bool start(std::string& error);
};

struct LoadTask : Task
{
    std::shared_ptr<Source> source;
    int level = 0, i = 0, j = 0;
    std::unique_ptr<Tile> tile;
    std::string error;
    std::vector<std::uint8_t> given; // HTML5: the bytes, when they have been downloaded
    void run() override;
};

void startLoad(Terrain& t, int level, int i, int j, bool urgent);

// Writes the whole map; parts of a streamed map that are not loaded are copied. out(nullptr, 0) = go back to the start
bool writeMap(Terrain& t, HeightFormat format, const std::function<bool(const void*, std::size_t)>& out, std::uint64_t& bytes);
int saveFile(Terrain& t, const std::string& path, HeightFormat format);
std::unique_ptr<Terrain> terrainFor(const std::shared_ptr<Source>& source);
int loadAll(Terrain& t);

// Only what was edited since the map was loaded or marked as saved
std::vector<std::uint8_t> saveChanges(const Terrain& t);
int loadChanges(Terrain& t, const std::uint8_t* data, std::size_t size); // number of tiles, or an error

// 16 bit and 8 bit PNG
struct Grey
{
    int width = 0, height = 0, bits = 0;
    std::vector<std::uint16_t> values; // 0..65535 for 16 bit, 0..255 for 8 bit
};
bool decodePng(const std::uint8_t* data, std::size_t size, Grey& out, std::string& error);
std::vector<std::uint8_t> encodePng(const std::uint16_t* values, int width, int height);

std::vector<std::uint8_t> deflateBytes(const std::uint8_t* data, std::size_t size, bool zlibHeader);
bool inflateBytes(const std::uint8_t* data, std::size_t size, std::uint8_t* out, std::size_t outSize, bool zlibHeader);

} // namespace gmterrain
