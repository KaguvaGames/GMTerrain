# The .gmterrain file

A map cut into tiles, at every level of detail, so that a game can read only what is near the camera. All numbers are
little-endian. `f32`, `f64` are IEEE 754 floats, CRC-32 is the one of zip and PNG, deflate is raw (RFC 1951).

## Header: 64 bytes

| Offset | Type | What |
|---|---|---|
| 0 | 4 bytes | `GMTR` |
| 4 | u8, 3 x 0 | version, 1 |
| 8 | u32 | cells along x: a multiple of the tile, at most 65536 |
| 12 | u32 | cells along y |
| 16 | u32 | cells along a tile, `T`: 32, 64 or 128 |
| 20 | u32 | levels of detail: until one tile covers the map |
| 24 | u32 | ground layers, 1 to 8 |
| 28 | u32 | 0 |
| 32 | f64 | size of a cell in units |
| 40 | f32 | low, the height of the number 0 in 16-bit tiles |
| 44 | f32 | high, the height of 65535 |
| 48 | u64 | where the list of tiles starts |
| 56 | u32 | CRC-32 of the list |
| 60 | u32 | CRC-32 of the 60 bytes before |

## List of tiles: 24 bytes each

For level 0, then 1, and so on, row by row. Level `L` has `ceil(cells_x / (T * 2^L))` tiles along x, and the same for y.

| Offset | Type | What |
|---|---|---|
| 0 | u64 | where the tile is |
| 8 | u32 | its bytes |
| 12 | u32 | their CRC-32 |
| 16 | f32, f32 | lowest and highest point |

## A tile

A tile of level `L` has every `2^L`-th point: `(T + 3) x (T + 3)` of them, row by row. Those are its own `T + 1`, and one more
on each side, so that it can be lit and drawn without its neighbours.

| Offset | Type | What |
|---|---|---|
| 0 | u8 | heights: 0 = all the same, 1 = 16 bit, 2 = exact |
| 1 | u8 | 1 = there are holes |
| 2 | u8 | 1 = there are weights; 0 = only layer 0 |
| 3 | u8 | 0 |
| 4 | u32 | size of the data once it is inflated |
| 8 | | the data, deflated |

The data, with `n = (T + 3)^2`, one part after the other:

1. **Heights**
   - all the same: one f32.
   - 16 bit: `n` high bytes, then `n` low bytes of 16-bit differences. The number of a point is the difference plus a
     guess from the numbers before it, modulo 65536: `left + above - above_left`; in the first row `left`, in the first
     column `above`, for the first point 0. Height = `low + number * (high - low) / 65535`.
   - exact: the bits of each f32 as a u32, minus those of the point before (modulo 2^32), in four groups of `n` bytes,
     the highest bytes first.
2. **Weights**, layer 1 to the last: `n` bytes each, every byte minus the one before it (modulo 256). Layer 0 is what is
   missing to 255.
3. **Holes**: one bit for each of the `T x T` cells, the lowest bit first. 1 = hole.

Tiles that reach outside `low..high` (land that was edited later) are written exactly, also in a 16-bit file.

# Changes only (terrain_changes_save)

`GMTC`, then u32: version 1, cells along x, cells along y, `T`, layers, number of tiles. For each tile u32: its number along
x and y, 1 = has holes, bytes, CRC-32; then its deflated data: exact heights, weights and holes as above, but for
`(T + 1)^2` points, without the extra ones. Only tiles of level 0 are in it: the others are made from them.
