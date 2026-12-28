precision highp float;
varying vec3 v_colour;
varying vec3 v_normal;
varying vec3 v_world;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec3 u_sun_colour;
uniform vec3 u_ambient;
uniform vec2 u_fade; // things disappear bit by bit between these distances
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

void main()
{
    if (u_mist.w > 0.5 && v_world.z < 0.0) discard;
    float d = distance(u_eye, v_world), g = grain_at(gl_FragCoord.xy);
    if (g < (d - u_fade.x) / (u_fade.y - u_fade.x)) discard;
    vec3 n = normalize(v_normal), base = pow(v_colour, vec3(2.2)) * (v_colour.g > v_colour.r + 0.02 ? vec3(0.95, 0.62, 0.55) : vec3(0.8)), way = normalize(v_world - u_eye);
    float sun = max(dot(n, u_sun), 0.0) + 0.35 * pow(max(dot(way, u_sun), 0.0), 3.0); // needles let some light through
    vec3 c = base * (u_sun_colour * sun * lit(v_world) + u_ambient * (0.6 + 0.4 * n.z));
    gl_FragColor = vec4(film(air(c, v_world, g)), 1.0);
}
