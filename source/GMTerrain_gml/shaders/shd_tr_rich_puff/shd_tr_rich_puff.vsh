// Dust, fire, sparks and rain: squares that face the camera
attribute vec3 in_Position;    // the middle
attribute vec3 in_Normal;      // corner x, y; radius
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord; // what it is: 0 dust, 1 fire, 2 spark, 3 a streak of rain; a number of its own
uniform vec3 u_right;
uniform vec3 u_up;
varying vec3 v_world;
varying vec3 v_corner;
varying vec4 v_colour;
varying vec2 v_kind;
void main()
{
    vec3 tall = in_TextureCoord.x > 2.5 ? vec3(0.0, 0.0, 1.0) : u_up;
    float slim = in_TextureCoord.x > 2.5 ? 0.02 : 1.0;
    v_world = in_Position + (u_right * in_Normal.x * slim + tall * in_Normal.y) * in_Normal.z;
    v_corner = in_Normal;
    v_colour = in_Colour;
    v_kind = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(v_world, 1.0);
}
