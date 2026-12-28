# Drawing the land yourself

`terrain_view_create` / `_update` / `_draw` in `GMTerrain_Tools` do all of this. Read on only to write your own shader, or to
draw in a way they don't know.

## Your own ground shader

Copy `shd_terrain`, keep its vertex shader, change the fragment shader, and set `view.shader = shd_mine`. The vertex shader
must stay as it is: the levels of detail only fit together when every vertex moves as it says. A uniform that your shader
doesn't have is skipped. `view.prepare` can hold a function that is called right after the shader is set: set uniforms and textures
of your own there. Never use one name in both the vertex and the fragment shader: a Windows game only sets one of them.

| Uniform | What |
|---|---|
| `u_lod` | units between two points of this level; where it starts to change, in cells; 1 / cells until it has changed |
| `u_camera` | vertex shader: x, y; height above the ground in cells; units of a cell |
| `u_middle` | fragment shader: x, y of the camera; units of a cell |
| `u_eye` | the camera's place |
| `u_near`, `u_far` | place in units -> texture coordinates of the near and far textures: scale x, y, offset x, y |
| `u_near_info` | cells around the camera where the near textures are right; `view.cliff` |
| `u_sizes` | 1 / `view.sizes` |
| `u_sun`, `u_sun_colour`, `u_ambient`, `u_fog_colour` | from the view's fields; `u_sun` has length 1 |
| `u_fog` | start, 1 / length; 0 = no fog |
| `u_brush` | x, y, radius, strength |
| `gm_BaseTexture`, `u_ground1..3` | the grounds of layers 0 to 3 |
| `u_layers_near`, `u_layers_far` | weights of layers 1, 2, 3 as red, green, blue. Layer 0 is what is left of 1 |
| `u_normals_near`, `u_normals_far` | the normal: `rgb * 255 - 128`, normalized |

The near textures go around with the camera, so they must repeat. The far ones hold the whole map: clamp their coordinates in the
shader, as `shd_terrain` does. `gpu_set_texrepeat_ext` is no help here: on OpenGL platforms it changed other textures than the one named.
Two things that only a real Android phone (a Pixel 9, Mali graphics) showed, both handled in `GMTerrain_Tools`:
- After drawing, set every stage back to no texture (`texture_set_stage(stage, -1)`) before you switch repeat off (not on HTML5,
  where -1 stops the game; WebGL doesn't need it). A ground texture that
  stayed bound kept "no repeat" in the next frame there, and the edge of the texture showed instead of the ground repeating.
- Keep a buffer for a few frames after `buffer_set_surface`: the phone read the bytes after the call had returned, so a buffer deleted
  at once left the surface black.

That is 8 textures, the most that every phone and browser has. Layers 4 to 7 are kept in the map and answer
`terrain_get_weight`, but the shaders here don't draw them: use `terrain_texture_create` with `TerrainTexture.Layers4` and
`Layers7`, and put your grounds together in one texture.

For shadows, draw the view with a shader that only writes depth: `view.shader = shd_depth; terrain_view_draw(view)`, after
`terrain_view_update` with the **player's** camera, so that the shadow has the shape that is on the screen.

## The camera

`matrix_build_lookat(x, y, z, to_x, to_y, to_z, 0, 0, 1)` and `terrain_projection(fov, aspect, near, far)`. The same numbers in
`matrix_build_projection_perspective_fov` are upside down on some platforms: a Windows game needs a positive fov and aspect, all others
negative ones. `terrain_projection` takes care of it. The land's upper side is what `cull_counterclockwise` leaves.

## What happens in a frame

1. `terrain_update(terrain, ms)`
2. `terrain_lod_select(terrain, x, y, z, buffer, wait)`: the buffer starts with the view and projection matrices. Behind
   them it writes the list of draws and the numbers for `u_lod` (the layout is in the function's description).
3. `terrain_lod_take_dropped` until -1: these vertex buffers can be deleted.
4. `terrain_lod_take(terrain, buffer)` until false: make a vertex buffer with
   `vertex_create_buffer_from_buffer_ext(buffer, format, 16, vertices)`. The format is position 3D and one
   `vertex_type_float1` as a texture coordinate, 16 bytes. Take all of them in the same frame: the next list of draws
   needs them.
5. `terrain_texture_move`, and `terrain_texture_take` for the blocks to copy into the textures.
6. For each draw: `u_lod` of its level, then `vertex_submit_ext(mesh, pr_trianglestrip, texture, first, count)`.

A buffer that the extension writes into must have been filled once (`buffer_fill`), or GameMaker thinks it is empty and
makes empty vertex buffers from it.

## Up is -z in my game

GMTerrain's heights go up with +z, and looking along +x, +y is on the right, as in a room seen from above. Draw everything from GMTerrain with the world matrix
`matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1)`, turn the culling around, and turn the z of positions and directions around when
you ask something. Pass `terrain_view_update` the camera with its z turned around, and as view matrix
`matrix_multiply(that world matrix, your view matrix)`. This has not been tried in a game yet.
