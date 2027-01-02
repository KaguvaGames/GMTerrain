precision highp float;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec3 u_sun_colour;
uniform vec3 u_ambient;
uniform float u_time;
uniform sampler2D u_hills; // what the stage works out on the graphics card: height of the shadow, how far away the thing is that throws it, mean height of the land around, height of the land
uniform vec4 u_place;      // 1 / size of the map, half a texel, 1: there is such a picture, how strong the shadows of clouds are
uniform vec4 u_air;        // how thick the mist is, how fast it thins with height, where it begins, haze everywhere
uniform vec3 u_sky_low;
uniform vec3 u_sky_high;
uniform vec4 u_lamp;       // a light in the scene: place, reach
uniform vec3 u_lamp_colour;
uniform vec2 u_water;      // height of the water; 1: this is the picture in the water, what is below is left out

float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    vec4 x = fract(vec4(i.x, i.x + 1.0, i.x, i.x + 1.0) * 0.1031);
    vec4 y = fract(vec4(i.y, i.y, i.y + 1.0, i.y + 1.0) * 0.1031);
    vec4 d = x * (y + 33.33) + y * (x + 33.33) + x * (x + 33.33);
    vec4 h = fract((x + y + d * 2.0) * (x + d));
    vec2 c = mix(h.xz, h.yw, f.x);
    return mix(c.x, c.y, f.y);
}
float cloudy(vec2 p) { return soft(p) * 0.52 + soft(p * 2.07 + 3.1) * 0.26 + soft(p * 4.3 + 7.7) * 0.14 + soft(p * 8.9 + 1.3) * 0.08; }
vec4 hills(vec2 p) { return texture2D(u_hills, p * u_place.x + u_place.y); }
float inside(vec2 p) { vec2 q = abs(p * u_place.x - 0.5); return step(max(q.x, q.y), 0.498) * u_place.z; }
float lit_by(vec3 p, vec4 h) // 1 in the sun, 0 in a shadow; softer the further away the thing is that throws it
{
    float wide = 0.35 + h.g * 0.03;
    return mix(1.0, smoothstep(-wide, wide, p.z - h.r), inside(p.xy));
}
float sunny(vec2 p) { return 1.0 - u_place.w * smoothstep(0.48, 0.66, cloudy(p * 0.0032 + vec2(u_time * 0.006, 3.0))); }
float mist(float z) { return exp(-max(z - u_air.z, 0.0) * u_air.y) * u_air.x + u_air.w; }
vec3 heaven(vec3 d)
{
    float up = max(d.z, 0.0);
    float s = max(dot(d, u_sun), 0.0);
    float warm = pow(0.5 + 0.5 * dot(normalize(vec3(d.xy, 0.001)), normalize(vec3(u_sun.xy, 0.001))), 2.5);
    vec3 low = mix(mix(u_sky_low, u_sky_high, 0.55), u_sky_low, warm);
    return mix(low, u_sky_high, 1.0 - exp(-up * 4.2)) + u_sun_colour * (0.035 * pow(s, 8.0) + 0.14 * pow(s, 90.0));
}
vec3 air(vec3 c, vec3 p, float grain) // the light that the mist between the eye and p adds, in the sun and in shadow
{
    vec3 way = p - u_eye;
    float far = min(length(way), 9000.0);
    float left = 1.0;
    float before = 0.0;
    way = normalize(way);
    float s = max(dot(way, u_sun), 0.0);
    vec3 base = mix(u_sky_high, u_sky_low, 0.45) * 0.42;
    vec3 bright = u_sun_colour * (0.045 + 0.26 * pow(s, 7.0)) + base;
    vec3 dark = base * 0.72;
    vec3 add = vec3(0.0);
    for (int i = 0; i < 16; i++)
    {
        float t = (float(i) + grain) / 16.0;
        t = far * t * t;
        vec3 q = u_eye + way * t;
        float gone = exp(-mist(q.z) * (t - before));
        add += left * (1.0 - gone) * mix(dark, bright, lit_by(q, hills(q.xy)));
        left *= gone;
        before = t;
    }
    left *= exp(-mist(u_eye.z + way.z * far) * (far - before));
    return c * left + add + bright * 0.0;
}
vec3 lamp(vec3 p, vec3 n)
{
    vec3 to = u_lamp.xyz - p;
    float d = length(to);
    return u_lamp_colour * (0.25 + 0.75 * max(dot(n, to / d), 0.0)) / (1.0 + d * d / (u_lamp.w * u_lamp.w));
}
// Ends at its first turn and changes nothing. But Windows' compiler tries to fit every shader into an older model first, for many minutes
// with one this long. A loop that it can't unroll there tells it at once that this one needs the newer model
void modern()
{
    float k = 0.0;
    for (int i = 0; i < 1024; i++)
    {
        if (float(i) > -u_time) break;
        k = fract(sin(k + float(i)) * 437.5);
    }
    if (k > 2.0) discard;
}
vec3 film(vec3 c)
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}
float grain_at(vec2 p) { return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }

varying vec4 v_colour;
varying vec3 v_normal;
varying vec3 v_world;
uniform vec3 u_fade;  // things disappear bit by bit between these distances; how much they shine
uniform vec4 u_leaf;  // colour that green leaves turn to, how far
uniform vec2 u_snow;  // above this height there is snow on them, how much
uniform vec4 u_dry;   // as u_lines of the land: things stand only where the land is finished
void main()
{
    modern();
    if (u_dry.w > 0.5 && distance(v_world.xy, u_dry.xy) > u_dry.z) discard;
    if (u_water.y > 0.5 && v_world.z < u_water.x) discard;
    float d = distance(u_eye, v_world);
    float g = grain_at(gl_FragCoord.xy);
    if (g < (d - u_fade.x) / (u_fade.y - u_fade.x)) discard;
    vec3 n = normalize(v_normal);
    vec3 way = (v_world - u_eye) / d;
    vec3 base = pow(v_colour.rgb, vec3(2.2));
    float leafy = clamp((v_colour.g - max(v_colour.r, v_colour.b)) * 9.0, 0.0, 1.0);
    if (v_colour.a > 0.9) leafy = 0.0;
    float one = soft(floor(v_world.xy * 0.16) + 0.5);  // neighbours are not the same
    float mottled = soft(v_world.xy * 2.3 + v_world.z * 3.1);
    base *= mix(1.0, (0.70 + 0.6 * one) * (0.72 + 0.56 * mottled), leafy);
    vec3 turned = mix(u_leaf.rgb, u_leaf.rgb * vec3(0.95, 1.9, 1.0), one) * (0.65 + 0.7 * mottled);
    base = mix(base, turned, leafy * u_leaf.w * step(1.0 - u_leaf.w, 0.15 + 0.85 * soft(floor(v_world.xy * 0.16) + 7.5)));
    float white = u_snow.y * smoothstep(-0.12, 0.38, n.z + 0.35 * (mottled - 0.5)) * smoothstep(u_snow.x - 12.0, u_snow.x + 12.0, v_world.z + 14.0 * (one - 0.5));
    base = mix(base, vec3(0.80, 0.86, 0.95), white * step(u_fade.z, 0.0)); // not on a balloon
    vec4 around = hills(v_world.xy);
    float above = v_world.z - around.a;
    float shade = lit_by(v_world + n * 0.8 + vec3(0.0, 0.0, 0.7), around) * sunny(v_world.xy);
    float sun = max(dot(n, u_sun), 0.0) + leafy * 0.45 * pow(max(dot(way, u_sun), 0.0), 4.0);
    float low = mix(1.0, clamp(0.42 + above * 0.13, 0.42, 1.0), u_place.z * step(0.02, 1.0 - u_fade.z));
    vec3 c = base * (u_sun_colour * sun * shade + u_ambient * (0.62 + 0.38 * n.z) * low + lamp(v_world, n));
    if (u_fade.z > 0.0)
    {
        float shine = pow(max(dot(n, normalize(u_sun - way)), 0.0), 60.0);
        float edge = pow(1.0 - max(dot(n, -way), 0.0), 4.0);
        c += u_fade.z * (u_sun_colour * shine * shade * 0.9 + heaven(reflect(way, n)) * (0.05 + 0.5 * edge));
    }
    gl_FragColor = vec4(film(air(c, v_world, g)), 1.0);
}
