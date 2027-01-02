// The land, as shd_terrain: this must stay as it is. For the lines of the levels it also hands over the point and the level
attribute vec3 in_Position;       // x, y: point of the level; z: height
attribute float in_TextureCoord;  // height in the next level

uniform vec3 u_lod;    // units between two points of this level; where it starts to change, in cells; 1 / cells until it has changed
uniform vec4 u_camera; // x, y; height above the ground in cells; units of a cell

varying vec3 v_world;
varying vec3 v_grid;   // the point's numbers, units between two points
varying float v_change; // how far this level has become the next one

void main()
{
#ifdef GL_ES
    vec2 from_camera = (in_Position.xy * u_lod.x - u_camera.xy) / u_camera.w;
    float change = clamp((length(vec3(from_camera, u_camera.z)) - u_lod.y) * u_lod.z, 0.0, 1.0);
    vec2 odd = in_Position.xy - 2.0 * floor(in_Position.xy * 0.5 + 0.25);
    v_world = vec3((in_Position.xy - odd * change) * u_lod.x, mix(in_Position.z, in_TextureCoord, change));
    v_grid = vec3(in_Position.xy, u_lod.x / u_camera.w);
    v_change = change;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(v_world, 1.0);
#else
    gl_Position = vec4(in_Position, in_TextureCoord);
#endif
}
