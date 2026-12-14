# Level of detail: the method, and why this one

A map of 4096 x 4096 cells has 33.5 million triangles. A camera needs about half a million of them.

## What GMTerrain does

- The map is a quadtree. Level 0 has tiles of 64 x 64 cells; each level above it is twice as wide with half the points.
- Level `L` is drawn up to `R * 2^L` cells from the camera. `R` is 4 tiles unless `terrain_lod_set_range` says
  otherwise. What is outside the view is left out, whole branches at a time.
- **No popping:** each vertex also knows the height the land has there in the next level. In the second half of a
  level's range the vertex shader slides it into that shape (CDLOD, a method by Filip Strugar). Where a level ends, its
  mesh has already become the next one, so the two fit.
- Meshes are **triangle strips in four quarters**: a tile that is half in one level and half in the next draws only the
  quarters it needs, from the same vertex buffer.
- **Skirts**, a short wall down from each border, hide the rounding of the last bit between two levels.
- A vertex is 16 bytes: grid x, grid y, height, height in the next level. Normals and layers come from textures, so they
  don't get coarser with the mesh.

## What was measured

`tests/lod_bench.cpp` (all results: `tests/lod_bench_results.txt`): a flight over 4096 x 4096 cells of fractal hills, with
the range chosen so that no point is more than 2 pixels off at 1080p.

| Method | Triangles | Draws | Vertex memory | Largest jump in a frame |
|---|---|---|---|---|
| tiles of 32, morph, quarters, strips | 409,673 | 225 | 30.6 MB | 0.008 pixels |
| **tiles of 64, morph, quarters, strips** | **515,072** | **77** | **32.3 MB** | **0.010 pixels** |
| tiles of 128, morph, quarters, strips | 750,592 | 31 | 38.8 MB | 0.026 pixels |
| tiles of 64, no morph, strips | 515,072 | 77 | 30.5 MB | 2.0 pixels |
| tiles of 64, no morph, triangle lists | 515,072 | 77 | 88.9 MB | 2.0 pixels |
| tiles of 64, morph, whole tiles, strips | 632,627 | 77 | 35.5 MB | 0.026 pixels |
| adaptive triangles (RTIN), tiles of 64 | 76,135 | not measured | 15.0 MB | 2.0 pixels |

- **Tiles of 64** are the middle: tiles of 32 need three times the draw calls, which GameMaker pays for one by one, most
  of all on HTML5. Tiles of 128 need half as many triangles again. All three can be chosen in `terrain_create`.
- **Adaptive triangles** need far fewer triangles, but one mesh takes 6.3 ms to make instead of 0.3 ms, and has to be
  made again when the distance changes and at every stroke of a brush. They also jump.
- GameMaker has no index buffers for vertex buffers. Strips need about a third of the memory of lists.

## The numbers of a level

In cells of the map, with `T` = cells of a tile and `R` = range (at least 1.5 `T`):

    ends at      R * 2^L
    starts at    (R / 2 + 0.71 * T) * 2^L

The distance is measured in three dimensions, with the camera's height above the ground below it. The last level doesn't
change its shape.
