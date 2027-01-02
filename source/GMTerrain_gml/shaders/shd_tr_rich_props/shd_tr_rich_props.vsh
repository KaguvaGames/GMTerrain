// Trees, rocks, grass and models. The colour's alpha says how much the wind moves a vertex
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
uniform float u_clock;
varying vec4 v_colour;
varying vec3 v_normal;
varying vec3 v_world;
void main()
{
    vec3 p = (gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz;
    float gust = sin(u_clock * 1.7 + p.x * 0.11 + p.y * 0.07) + 0.5 * sin(u_clock * 4.1 + p.x * 0.9 + p.y * 1.3);
    p.xy += in_Colour.a * vec2(0.11, 0.06) * gust;
    v_world = p;
    v_colour = in_Colour;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * vec4(p, 1.0);
}
