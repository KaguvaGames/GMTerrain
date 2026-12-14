// Demo: trees, rocks and grass. The colour's alpha says how much the wind moves a vertex
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;

uniform vec3 u_sun;
uniform vec3 u_sun_colour;
uniform vec3 u_ambient;
uniform float u_time;

varying vec3 v_colour;
varying vec3 v_world;

void main()
{
    vec3 p = in_Position;
    float gust = sin(u_time * 1.7 + p.x * 0.11 + p.y * 0.07) + 0.5 * sin(u_time * 4.1 + p.x * 0.9 + p.y * 1.3);
    p.xy += in_Colour.a * vec2(0.09, 0.05) * gust;
    v_world = p;
    v_colour = in_Colour.rgb * (u_sun_colour * (0.2 + 0.8 * max(dot(in_Normal, u_sun), 0.0)) + u_ambient * (0.65 + 0.35 * in_Normal.z));
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
}
