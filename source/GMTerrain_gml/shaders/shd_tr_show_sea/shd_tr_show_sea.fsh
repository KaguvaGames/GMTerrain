precision highp float;
varying vec3 v_world;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec3 u_sun_colour;
uniform float u_time;
uniform vec3 u_view;        // 1 / size of the picture; 1: there is a picture of the mirrored world
uniform sampler2D u_mirror;
uniform sampler2D u_hills; // shadow's height, land's height
uniform vec4 u_place;      // 1 / size of the map, height of 1.0 in u_hills, where the mist drifts
uniform vec4 u_mist;       // how thick, how fast it thins with height, haze everywhere, the picture in the sea: heights below 0 are left out

float lit(vec3 p) // 1 in the sun, 0 behind a mountain. u_hills: how high the shadow reaches at every place, and the land itself
{
    float s = texture2D(u_hills, p.xy * u_place.x).r * u_place.y;
    return smoothstep(-5.0, 7.0, p.z - s);
}
float mist(vec3 p) // thick in the valleys, gone on the mountains
{
    vec2 q = p.xy * 0.006 + u_place.zw;
    float wave = sin(q.x * 1.7 + sin(q.y * 1.3)) * sin(q.y * 1.9 + sin(q.x * 0.9 + 1.0));
    return exp(-max(p.z, 0.0) * u_mist.y) * (0.75 + 0.5 * wave) * u_mist.x + u_mist.z;
}
vec3 heaven(vec3 d)
{
    float up = max(d.z, 0.0), s = max(dot(d, u_sun), 0.0);
    float warm = pow(0.5 + 0.5 * dot(normalize(vec3(d.xy, 0.001)), normalize(vec3(u_sun.xy, 0.001))), 3.0);
    vec3 low = mix(vec3(0.24, 0.28, 0.44), vec3(0.92, 0.43, 0.19), warm);
    return mix(low, vec3(0.045, 0.115, 0.33), 1.0 - exp(-up * 3.6)) + u_sun_colour * (0.045 * pow(s, 8.0) + 0.16 * pow(s, 90.0));
}
vec3 air(vec3 c, vec3 p, float grain) // the light that the mist between the eye and p adds, in the sun and in shadow
{
    vec3 way = p - u_eye;
    float far = min(length(way), 7000.0), left = 1.0, before = 0.0;
    way = normalize(way);
    float s = max(dot(way, u_sun), 0.0);
    vec3 bright = u_sun_colour * (0.065 + 0.27 * pow(s, 6.0)) + vec3(0.075, 0.10, 0.17), dark = vec3(0.060, 0.085, 0.16), add = vec3(0.0);
    for (int i = 0; i < 18; i++)
    {
        float t = (float(i) + grain) / 18.0;
        t = far * t * t; // short steps near the eye
        vec3 q = u_eye + way * t;
        float gone = exp(-mist(q) * (t - before));
        add += left * (1.0 - gone) * mix(dark, bright, lit(q));
        left *= gone;
        before = t;
    }
    left *= exp(-mist(u_eye + way * far) * (far - before));
    return c * left + add;
}
vec3 film(vec3 c)
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}
float grain_at(vec2 p) { return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }

vec2 wave(vec2 p, vec2 dir, float len, float spd) { return dir * cos(dot(p, dir) * 6.2831 / len + u_time * spd); }
void main()
{
    vec3 to = u_eye - v_world;
    float d = length(to), g = grain_at(gl_FragCoord.xy);
    to /= d;
    vec2 p = v_world.xy, n = wave(p, vec2(0.8, 0.6), 31.0, 0.9) + wave(p, vec2(-0.5, 0.87), 17.0, 1.3) + 0.7 * wave(p, vec2(0.2, -0.98), 7.3, 2.1) + 0.6 * wave(p, vec2(-0.95, -0.3), 3.9, 2.9) + 0.4 * wave(p, vec2(0.62, 0.78), 1.9, 4.0);
    vec3 normal = normalize(vec3(n * 0.030 / (1.0 + d * 0.0012), 1.0));
    float face = max(dot(normal, to), 0.0), f = 0.025 + 0.975 * pow(1.0 - face, 5.0), sun = lit(v_world);
    vec3 seen = heaven(reflect(-to, normal));
    if (u_view.z > 0.5)
    {
        seen = texture2D(u_mirror, clamp(gl_FragCoord.xy * u_view.xy + normal.xy * 0.45, 0.002, 0.998)).rgb;
        seen = seen * seen / (1.02 - seen * 0.9) * 0.62;
    }
    float shallow = smoothstep(-14.0, 0.0, texture2D(u_hills, p * u_place.x).g * u_place.y - 14.0) * step(abs(p.x * u_place.x - 0.5), 0.5) * step(abs(p.y * u_place.x - 0.5), 0.5);
    vec3 deep = mix(vec3(0.004, 0.030, 0.050), vec3(0.02, 0.13, 0.13), shallow) * (0.5 + 0.8 * sun);
    vec3 c = mix(deep, seen, f);
    vec3 h = normalize(to + u_sun);
    c += u_sun_colour * (pow(max(dot(normal, h), 0.0), 260.0) * 2.2 + pow(max(dot(normal, h), 0.0), 40.0) * 0.05) * sun;
    gl_FragColor = vec4(film(air(c, v_world, g)), 1.0);
}
