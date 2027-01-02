# GMTerrain

![An evening flight over the island, in the demo](docs/flight.jpg)

Large 3D landscapes from height maps for GameMaker, in native code. One `terrain_*` API on Windows, macOS, Linux, Android, iOS
and HTML5 (the same C++, compiled to WebAssembly), with the same heights, meshes and answers on all of them.

- **Maps** of up to 65,536 x 65,536 cells, from numbers in a buffer, 16-bit PNG, RAW files or any noise. The
  `.gmterrain` file keeps them in tiles, so that a big map streams in around the player.
- **Drawing** with levels of detail that slide into each other: no cracks, no popping. Frustum culling, few draw calls.
- **Ground** of up to 8 layers, painted by hand or by rules for height, slope and noise. Shaders for 4 of them that also
  work in WebGL, with steep rock projected from the side.
- **Sculpting** while the game runs: raise, lower, flatten, smooth, roughen, stamp, paint, dig holes, rain; undo and redo.
  Only what changed is made again.
- **Questions:** height, slope, normal, layer, hole, ray casts; one by one, or thousands in a call.
- **Grass, trees and rocks** by rule, drawn as a few large vertex buffers, and they follow the sculpting.
- **Path finding and physics:** the land as triangles, ready for [GMRecast](#path-finding-with-gmrecast).

## When to use it

**A good choice for:**

- Large 3D landscapes from height maps, with more detail near the player and parts loaded while walking.
- Games where the player raises, digs or paints the ground while playing.
- Grass, trees and rocks placed by rules, such as only on flat ground above the water.

**Better with something else:**

- Small land that never changes: one plain vertex buffer of 512 x 512 cells, without ground textures, took 4.4 ms a frame on a Mac mini.
- Caves, overhangs and tunnels: a height map has one height at each place, so use GMVoxel or your own models.
- Houses and rooms: GMTrenchBroom is made for building levels with walls, stairs and doors.

## Status

Verified with GameMaker runtime 2024.14.4.268 (VM): Windows, macOS, Linux and HTML5 on 2027-01-01, the iPhone 13 and the Pixel 9 on 2027-01-02. The autotest has 196 checks (195 on the iPhone, 194 on Android). The 21 newest, added on 2027-01-01, are that every shader of the demo compiles; before, it had 175 (170 on HTML5). The others: heights, normals,
rays and meshes against a slow, simple version written in GML, pictures of the land against what they must show (no cracks,
the right ground in the right place), and eight checksums that must be the same on every platform. They are.

| Platform | Built | Verified |
|---|---|---|
| Windows x64 | yes | autotest **PASS**, 196 checks |
| macOS (arm64 + x86_64) | yes | autotest **PASS**, 196 checks, on an M1; 175 checks also together with GMJobs, GMProcGen and GMRecast; x86_64 not run |
| Linux x64 | yes (Ubuntu 22.04 or newer) | autotest **PASS**, 196 checks, in an Ubuntu 24.04 virtual machine, drawn in software |
| HTML5 | yes (WebAssembly, 103 KB gzipped) | autotest **PASS**, 170 checks, in headless Edge on Windows, before the shader checks; with them, the page Tests gave 147 passed, 0 failed, and the whole autotest showed no failure but was stopped by its time limit before the total; other browsers and phone browsers not tried |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes (NDK r27, 16 KB pages) | autotest **PASS** on a real Pixel 9 (Android 17, arm64, 194 checks, 2027-01-02) and on the Android 15 emulator (arm64, 194 checks); armeabi-v7a and x86_64 not tried |
| iOS 15 or newer (device + simulator) | yes (xcframework) | autotest **PASS** on a real iPhone 13 (iOS 27, 195 checks, 2027-01-02) and, before the shader checks, in the iOS 27 simulator (arm64) |

The C++ core alone passes 662 checks on Linux and macOS (638 of them also under the address and undefined behaviour sanitizers). Threads (GMJobs) were tried on macOS only.

The Pixel 9 found two drawing faults that no other platform showed (both fixed, see [docs/DRAWING.md](docs/DRAWING.md)): ground textures
that stopped repeating after the first frame, and texture parts that stayed black. On that phone the land takes about 3.8 ms a frame and
the demo runs at 57 to 60 fps. The iPhone 13 draws right with those fixes too.

The showcase pages are heavy in a browser: on an Intel HD Graphics 630, in Edge, the canyon ran at 1 to 5 frames a second, the evening
at 6 and the island at 54.

Pages 1 to 4 draw their land with a shader that measures the width of a pixel with `fwidth`. The Android emulator refuses that, and the
iPhone 13 refuses the `#extension` line it needs: the land was missing there. Phones now use a second shader, `shd_tr_rich_phone`, without it.
With it, all pages show right on the iPhone 13 (2027-01-02) and on the Android emulator (2027-01-01). On the iPhone the canyon ran at 57 frames
a second, the meteors at 55, the valley at 45, the levels at 49, and the evening, the island and the sculpting at 60. All
pages show right on the Pixel 9 too (2027-01-02), at its full screen size (2424 x 1080): the canyon, the meteors and the levels ran at 30
frames a second there, the valley at 28, the evening at 39, and the island and the sculpting at 60. The iPhone 13 can't draw on pictures
of floating point numbers, so the mountains of pages 1 to 4 throw no shadows there. On the Pixel 9 they do.

Never tried: YYC, other Android and iOS phones, armeabi-v7a and x86_64 Android, threads on anything but macOS, browsers other than
Edge, playing the demo by hand for long.

## Quick start

```gml
// Create: an empty map of 1024 x 1024 cells, 2 units each, 4 ground layers, tiles of 64
land = terrain_create(1024, 1024, 2, 4, 64);
terrain_load_png(land, "heights.png", 0, 300);          // black = 0 units high, white = 300

var _rule = new TerrainRule();                          // layer 1 (rock) where it is steep
_rule.slope_low = 32; _rule.slope_high = 90; _rule.slope_fade = 8;
terrain_rule_add(land, 1, _rule);
terrain_rules_apply(land, 0, 0, 2048, 2048);

view = terrain_view_create(land, [sprite_get_texture(spr_grass, 0), sprite_get_texture(spr_rock, 0),
                                  sprite_get_texture(spr_sand, 0), sprite_get_texture(spr_snow, 0)]);

// Step
z = terrain_get_height(land, x, y);                     // stand on it
view_matrix = matrix_build_lookat(x, y, z + 1.8, x + dcos(yaw), y + dsin(yaw), z + 1.8, 0, 0, 1);
projection  = terrain_projection(60, window_get_width() / window_get_height(), 0.2, 6000);   // the right way up on every platform
terrain_view_update(view, x, y, z + 1.8, view_matrix, projection);

// Draw
matrix_set(matrix_view, view_matrix);
matrix_set(matrix_projection, projection);
gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
terrain_view_draw(view);

// Clean Up
terrain_view_destroy(view);
terrain_destroy(land);
```

Tick **Separate texture page** for the ground sprites and make them 256, 512 or 1024 wide: they repeat. Put them in a texture
group that generates mipmaps, or the land far away is grainy.

A map from a file, streamed:

```gml
land = terrain_open(terrain_included_file("island.gmterrain"), true);   // true: read only what is near, while the game runs
```

## Units

- `x` and `y` run along the map from 0, **heights go up with +z**. A game where up is -z: see
  [docs/DRAWING.md](docs/DRAWING.md#up-is--z-in-my-game).
- Positions are in the game's units, except where a parameter says cells or points. A map of `w x h` cells has
  `(w + 1) x (h + 1)` points. Between the points the land is two flat triangles per cell, and every answer
  (`terrain_get_height`, ray casts, normals of `terrain_sample`) is about exactly those.
- **Errors:** a function that failed answers with a negative `TerrainError`, 0, false or undefined, and `terrain_last_error()` says
  why in words.
- **Results without a fixed size** (scattered things, triangles, files) stay in native memory until the next one. Take them with
  `terrain_result_buffer()`, or `terrain_result_read(buffer, offset)` into a buffer of yours.

## Where heights come from

| From | With |
|---|---|
| 8 or 16 bit grey PNG | `terrain_load_png(land, file, low, high)`. 8 bit gives steps: use 16 |
| RAW, R16 | `terrain_load_raw(land, file, TerrainFormat.U16, width, height, low, high)` |
| a buffer | `terrain_import(land, buffer, offset, format, width, height, low, high)`. Another size than the map's is stretched |
| points of your own | `terrain_write_heights(land, px, py, width, height, buffer, offset)` |
| GMProcGen | see below |

```gml
// GMProcGen: hills from noise, then a few thousand years of rain
var _n = 1025, _b = buffer_create(_n * _n * 4, buffer_fixed, 1);
var _noise = procgen_noise_create(7);
procgen_noise_set_frequency(_noise, 0.004);
procgen_noise_set_fractal(_noise, ProcGenFractal.Fbm, 6, 2, 0.5, 0, 2);
procgen_noise_fill2(_noise, _b, 0, ProcGenFormat.F32, 0, 0, 1, 1, _n, _n);          // -1 to 1
terrain_import(land, _b, 0, TerrainFormat.F32, _n, _n, 100, 300);                    // 0 -> 100, 1 -> 300
terrain_erode(land, 0, 0, 2048, 2048, undefined);
```

## Ground layers

Each point has a weight for each layer, 255 in all. Layer 0 is what the others leave.

- **By rule:** `terrain_rule_add(land, layer, rule)`, then `terrain_rules_apply` for an area. Rules go on top of each other in
  the order they were added. Apply them again after sculpting, for the area that changed.
- **By hand:** `terrain_paint`, or `terrain_write_weights` from a picture.
- The shaders draw layers 0 to 3. **Layer 1 is the one projected from the side** where it is steep, so make it the rock.
  Layers 4 to 7 are for your own rules (wetness, snow depth, danger) or [your own shader](docs/DRAWING.md).

## Sculpting

```gml
var _hit = terrain_raycast(land, cam_x, cam_y, cam_z, dir_x, dir_y, dir_z, 5000);
if (_hit.hit)   // false: the sky
{
    if (mouse_check_button_pressed(mb_left)) terrain_undo_begin(land);
    if (mouse_check_button(mb_left)) terrain_raise(land, _hit.x, _hit.y, 30, 0.2, 12 * dt);   // radius 30, 12 units a second
    if (mouse_check_button_released(mb_left)) terrain_undo_end(land);
}
```

- All that happens between `terrain_undo_begin` and `_end` is one step for `terrain_undo`. `terrain_undo_limit` sets its memory.
- `view.changes` holds the area that changed in the last update (or undefined): move things that stood there.
- Save the whole map with `terrain_save`, or only what the player changed with `terrain_changes_save` (a few KB for a savegame).
- `terrain_checksum` is equal in two games whose land is equal. Brushes give the same bits on every platform, so a multiplayer game
  can send the strokes instead of the land.

## Streaming

A map opened with `stream = true` reads its coarsest levels first and the rest while the camera moves. Until a tile is there, the
coarser one is drawn.

- **Questions and brushes need the finest tiles.** Where they aren't loaded yet, `terrain_get_height` answers from the finest level that
  is there, and brushes are refused with `NotLoaded`. `terrain_keep(land, x, y, radius)` holds an area in memory: call it each frame for
  the player and for everything that walks far from the camera. `terrain_is_loaded` tells if an area is there.
- `terrain_set_memory_limit`: 256 MB unless you say otherwise. Tiles that were changed always stay.
- **HTML5** asks the server for parts of the file (HTTP Range). If the server doesn't do that, the whole file is downloaded once.
- **Android:** included files are inside the package, where only GameMaker can read them. `terrain_included_file` copies
  one to the save area, the whole of it in memory for a moment. Download very large maps instead.

## Grass, trees, rocks

```gml
var _o = new TerrainScatter();
_o.spacing = 9; _o.layer = 0; _o.slope_high = 30; _o.low = 10; _o.scale_low = 0.8; _o.scale_high = 1.6;
trees = terrain_props_create(view, tree_model, 28, tree_format, _o, 900);   // a triangle list, 28 bytes a vertex, up to 900 units away

trees.update(x, y);                                          // Step
trees.draw(tree_texture, x, y, dcos(yaw), dsin(yaw));        // Draw, with your shader set
```

The same rule gives the same places everywhere, so nothing has to be saved. `terrain_scatter` gives you the places themselves, for
objects or for the server.

## Path finding with GMRecast

```gml
var _triangles = terrain_mesh_build(land, x1, y1, x2, y2, 2, 0);        // every 2nd point; holes are left out. Gives vertices
var _b = terrain_result_buffer();
recast_geom_set_axes(geom, RecastAxes.ZUp);
recast_geom_add_triangles(geom, _b, 0, _triangles, 12, 1);
buffer_delete(_b);
```

## Threads

Making meshes, reading tiles, rules, brushes and erosion run on several threads when the game also has
GMJobs (nothing to set up), otherwise on the game's thread, `view.work_ms` milliseconds a frame. The results are the same.
On HTML5 the work always runs in slices on the game's thread. `terrain_set_threads(false)` turns threads off.

## How fast

Page 9 of the demo, on a Mac mini with an M1, 1280 x 720, without GMJobs. Frames are from a flight over the demo's island
(2048 x 2048 cells, 450,000 triangles, 63 draws), streaming included.

| A frame | Time |
|---|---|
| land, trees, rocks and grass | 9.0 ms (111 fps) |
| only the land | 6.0 ms (166 fps) |
| the same with `shd_terrain_lite` | 6.0 ms (168 fps) |
| for comparison: 512 x 512 cells in one vertex buffer, no levels of detail, no ground textures | 4.4 ms (230 fps) |

| Function | Time |
|---|---|
| `terrain_get_height` | 0.1 us |
| `terrain_get_heights`, 10,000 points | 0.11 ms |
| `terrain_raycast_distance`, `terrain_raycast` | 1.0 us, 4.6 us |
| `terrain_raise`, radius 20 and 100 cells | 0.03 ms, 0.42 ms |
| `terrain_rules_apply`, 1024 x 1024 cells | 31 ms |
| `terrain_erode`, 50,000 drops | 134 ms |
| `terrain_scatter`, 65,536 things | 4.2 ms |
| `terrain_save`, `terrain_open`, 1024 x 1024 cells | 134 ms, 31 ms |

- **Android:** calling any extension costs time there, about 0.18 ms a call on the emulator. Ask for many points at once
  (`terrain_get_heights`), not one by one.
- **HTML5:** the functions took 2 to 8 times as long, on a slower laptop. Frame rates in a browser with a real graphics card were not measured.

[docs/LOD.md](docs/LOD.md) compares the ways to draw a landscape that were measured before this one was chosen.

## Things to know

- **8 textures** are used at once, the most that WebGL and every phone have.
- `shd_terrain_lite` is for phones: it reads each ground texture once instead of twice, and has no projection from the side.
- A hole takes out a whole cell, and its edge moves by up to a cell where the level of detail changes. Line it with a model of your own (rocks, a cave mouth).
- A cave is a hole with your own model below it: a height map has one height at each place.
- Sculpt in fixed steps in a multiplayer game: the result of a stroke depends on the number and size of the steps.

## Files to copy into a game

The extensions `GMTerrain` and `ExtensionCore`; the scripts `GMTerrain_API`, `GMTerrain_Tools`, `ExtensionCore_api` and
`ExtensionCore_exports`; the shaders `shd_terrain` and `shd_terrain_lite`.

## Demo

[source/GMTerrain_gml/GMTerrain.yyp](source/GMTerrain_gml/GMTerrain.yyp). Press a number, or a name at the top:

| Page | What it shows | Functions |
| --- | --- | --- |
| 1 Canyon | fly a small plane through a canyon at sunrise | `terrain_import`, `terrain_erode`, `terrain_get_height` |
| 2 Meteors | click the land and a meteor digs a crater there | `terrain_stamp`, `terrain_roughen`, `terrain_paint`, `terrain_raycast` |
| 3 Valley | raise mountains, let rain wash them out, bring the winter | `terrain_raise`, `terrain_rain`, `terrain_rules_apply` |
| 4 Levels | the whole island from above; L shows the triangles, one colour for each level of detail | the level of detail, streaming |
| 5 Evening | an evening flight over the island | `view.shader`, `view.prepare` |
| 6 Island, 7 Sculpt | walk around; every tool of the brush | |
| 8 Tests, 9 Speed | the self-test and the benchmark | |

The looks of pages 1 to 5 (shadows, mist, water, rock, trees, dust) are the demo's own shaders and scripts, `shd_tr_*` and `scr_tr_*`, and
not functions of the extension: copy them if you like them. `tools/make_rich_shaders.py` writes the shaders of pages 1 to 4.

`GMTERRAIN_SHOW=canyon` (or `meteor`, `sculpt`, `rain`, `seasons`, `lines`, `dive`, `evening`) saves a film as raw pictures of 1920 x 1080,
60 for each second, in the folder `gmterrain_show` of the save folder. With `GMTERRAIN_QUICK=1` it saves only twelve small ones.

`GMTERRAIN_AUTOTEST=1`, the argument `-autotest`, or `?autotest=1` in a browser runs everything, writes `gmterrain_autotest_log.txt` and
pictures to the save folder, and quits. The log ends with `RESULT=PASS` or `RESULT=FAIL`.

- Windows: `tools/windows/tr_task.ps1`. macOS: `bash tools/mac/tr_run_mac.sh`. HTML5: `bash tools/web/run_web.sh`. Android:
  `tools/windows/tr_apk.ps1 -Autotest`, then `tools/mac/tr_run_emu.sh`.
- iOS simulator: `AUTOTEST=1 bash tools/mac/tr_ios_build.sh`, then `bash tools/mac/tr_ios_sim.sh` (very slow: it draws in software).
- With GMJobs, GMProcGen and GMRecast: `python tests/crossover/make.py <new folder>` makes the project.
- C++ alone: `tools/linux/core_test.sh`, also with the address and undefined-behaviour sanitizers.

## Building

extgen makes the glue code. Edit `spec.gmidl` and `source/src`, then run `bash tools/mac/extgen.sh`.

- Windows `tools/windows/tr_build.ps1`, Linux `tools/linux/tr_build.sh` (in Ubuntu 22.04), macOS preset `macos-release`.
- Android `tools/windows/tr_android.ps1`, iOS `tools/mac/tr_ios_build.sh`, HTML5 `tools/web/build_wasm.sh`.

More: [the file format](docs/FILE_FORMAT.md), [drawing and your own shaders](docs/DRAWING.md), every function in
[docs/extgen_docs.js](docs/extgen_docs.js) and [spec.gmidl](source/GMTerrain_gml/extensions/GMTerrain/source/spec.gmidl).

## Support

GMTerrain is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMTerrain: free to use, also in games you sell. Your game's credits must say "Uses GMTerrain by Kaguva". See [LICENSE](LICENSE). [miniz](https://github.com/richgel999/miniz): MIT. See [LICENSE](LICENSE): a game that ships the extension must include
miniz's notice.
