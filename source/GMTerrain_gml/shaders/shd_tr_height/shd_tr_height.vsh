// For the tests: draws the land exactly as shd_terrain does, but the colour says how high each pixel is.
// The land of GMTerrain. A vertex knows its point in the grid of its level of detail, its height, and the height it has in the next,
// coarser level. Near the end of a level it slides into that next level's shape: nothing pops, and the levels fit together.
attribute vec3 in_Position;       // x, y: point of the level; z: height
attribute float in_TextureCoord;  // height in the next level

uniform vec3 u_lod;    // units between two points of this level; where it starts to change, in cells; 1 / cells until it has changed
uniform vec4 u_camera; // x, y; height above the ground in cells; units of a cell

varying vec3 v_world;  // where the pixel is, in units

void main()
{
    vec2 from_camera = (in_Position.xy * u_lod.x - u_camera.xy) / u_camera.w;
    float change = clamp((length(vec3(from_camera, u_camera.z)) - u_lod.y) * u_lod.z, 0.0, 1.0);
    vec2 odd = in_Position.xy - 2.0 * floor(in_Position.xy * 0.5 + 0.25); // 0 or 1: points with an odd number aren't in the next level
    v_world = vec3((in_Position.xy - odd * change) * u_lod.x, mix(in_Position.z, in_TextureCoord, change));
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(v_world, 1.0);
}
