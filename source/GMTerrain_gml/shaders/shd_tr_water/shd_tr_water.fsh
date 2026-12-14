precision highp float;
varying vec3 v_world;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec3 u_fog_colour;
uniform vec2 u_fog;
uniform float u_time;

vec2 wave(vec2 p, vec2 dir, float len, float spd) { return dir * cos(dot(p, dir) * 6.2831 / len + u_time * spd); }

void main()
{
    vec3 to_eye = u_eye - v_world;
    float d = length(to_eye);
    to_eye /= d;
    vec2 p = v_world.xy;
    vec2 n = wave(p, vec2(0.8, 0.6), 23.0, 1.1) + wave(p, vec2(-0.5, 0.87), 14.0, 1.6) + 0.7 * wave(p, vec2(0.2, -0.98), 7.3, 2.3) + 0.5 * wave(p, vec2(-0.95, -0.3), 4.1, 3.1);
    vec3 normal = normalize(vec3(n * 0.045 / (1.0 + d * 0.004), 1.0));
    float face = max(dot(normal, to_eye), 0.0);
    float mirror = 0.04 + 0.96 * pow(1.0 - face, 5.0);
    vec3 colour = mix(vec3(0.03, 0.20, 0.27), u_fog_colour * 1.02, mirror);
    colour += vec3(1.0, 0.93, 0.78) * pow(max(dot(normal, normalize(u_sun + to_eye)), 0.0), 220.0) * 0.8;
    float fog = clamp((d - u_fog.x) * u_fog.y, 0.0, 1.0);
    fog = fog * fog * (3.0 - 2.0 * fog);
    gl_FragColor = vec4(mix(colour, u_fog_colour, fog), mix(0.80 + 0.2 * mirror, 1.0, fog));
}
