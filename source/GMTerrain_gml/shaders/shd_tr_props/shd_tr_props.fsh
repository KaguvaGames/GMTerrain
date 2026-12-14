precision highp float;
varying vec3 v_colour;
varying vec3 v_world;

uniform vec3 u_eye;
uniform vec3 u_fog_colour;
uniform vec2 u_fog;
uniform vec2 u_fade; // things disappear bit by bit between these distances

void main()
{
    float d = distance(u_eye, v_world);
    float grain = fract(52.9829189 * fract(dot(floor(gl_FragCoord.xy), vec2(0.06711056, 0.00583715))));
    if (grain < (d - u_fade.x) / (u_fade.y - u_fade.x)) discard;
    float fog = clamp((d - u_fog.x) * u_fog.y, 0.0, 1.0);
    gl_FragColor = vec4(mix(v_colour, u_fog_colour, fog * fog * (3.0 - 2.0 * fog)), 1.0);
}
