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

varying vec3 v_world;
uniform vec4 u_view;        // 1 / size of the picture; 1: there is a picture of the mirrored world; 1: a river that runs along x
uniform vec3 u_deep;
uniform vec3 u_shallow;
uniform vec4 u_dry;         // as u_lines of the land: water only where the land is finished
uniform sampler2D u_mirror;
uniform float u_fine;       // size of a pixel, one unit away from the eye
// Far away a short wave is smaller than a pixel. Each pixel would then show one place of it by chance, and mirror another part of the
// world than its neighbour: coloured specks. So a wave fades before that, and what it did to the mirror is gathered in rough
float seen_of(float cycles) { return 1.0 - smoothstep(0.07, 0.30, cycles); } // cycles: waves in a pixel
vec2 wave(vec2 p, vec2 dir, float len, float spd, float high, vec4 pixel, inout float rough)
{
    float k = seen_of(length(vec2(dot(dir, pixel.xy), dot(dir, pixel.zw))) / len);
    rough += high * high * (1.0 - k * k) * 0.5;
    return dir * (high * k * cos(dot(p, dir) * 6.2831 / len + u_time * spd));
}
void main()
{
    modern();
    if (u_dry.w > 0.5 && distance(v_world.xy, u_dry.xy) > u_dry.z) discard;
    vec3 to = u_eye - v_world;
    float d = length(to);
    float g = grain_at(gl_FragCoord.xy);
    to /= d;
    vec2 p = v_world.xy;
    vec2 q = p + 3.0 * vec2(soft(p * 0.05 + u_time * 0.05), soft(p * 0.05 + 40.0 - u_time * 0.04));
    // a pixel on the water: across the view, and along it, where it is longer
    vec2 along = to.xy / max(length(to.xy), 0.001);
    vec4 pixel = d * u_fine * vec4(-along.y, along.x, along / max(to.z, 0.02));
    float rough = 0.0;
    vec2 n = wave(q, vec2(0.8, 0.6), 23.0, 0.9, 1.0, pixel, rough) + wave(q, vec2(-0.5, 0.87), 13.0, 1.3, 1.0, pixel, rough) + wave(q, vec2(0.2, -0.98), 6.3, 2.1, 0.8, pixel, rough)
        + wave(q, vec2(-0.95, -0.3), 3.1, 2.9, 0.7, pixel, rough) + wave(q, vec2(0.62, 0.78), 1.7, 4.0, 0.5, pixel, rough);
    vec2 s = p * 0.9 + vec2(-u_time * 3.0 * u_view.w, u_time * 0.5);
    float big = seen_of(length(pixel.zw) * 0.45), little = seen_of(length(pixel.zw) * 1.2);
    n += big * 1.6 * vec2(soft(s) - 0.5, soft(s + 30.0) - 0.5) + little * 1.2 * vec2(soft(s * 2.7) - 0.5, soft(s * 2.7 + 30.0) - 0.5);
    rough += (1.0 - big * big) * 0.11 + (1.0 - little * little) * 0.06;
    vec3 normal = normalize(vec3(n * 0.028 / (1.0 + d * 0.0016), 1.0));
    float face = max(dot(normal, to), 0.0);
    float f = 0.025 + 0.975 * pow(1.0 - face, 5.0);
    vec4 around = hills(p);
    float in_map = inside(p);
    float sun = lit_by(v_world + vec3(0.0, 0.0, 0.4), around) * sunny(p);
    vec3 seen = heaven(reflect(-to, normal));
    if (u_view.z > 0.5)
    {
        // the long waves too: far away the mirror hardly moves, or an edge in it would curl like oil on water. What they lose goes into
        // the blur as well (1.86 is rough when no wave is left)
        float calm = 1.0 / (1.0 + d * d / 40000.0);
        calm *= calm;
        vec2 at = gl_FragCoord.xy * u_view.xy + normal.xy * vec2(0.55, 0.9) * calm;
        vec2 by = vec2(0.45, 1.3) * mix(0.2, 1.0, smoothstep(20.0, 75.0, d)) * sqrt(mix(1.86, rough, calm * calm)) * 0.028 / (1.0 + d * 0.0016);
        seen = vec3(0.0);
        for (int i = 0; i < 7; i++)
        {
            vec3 m = texture2D(u_mirror, clamp(at + by * (vec2(fract(float(i) * 0.4286 + g), (float(i) + g) / 7.0) * 2.0 - 1.0), 0.002, 0.998)).rgb;
            seen += m * m / (1.02 - m * 0.9);
        }
        seen *= 0.62 / 7.0;
    }
    float deep = mix(40.0, max(v_world.z - around.a, 0.0), in_map);
    vec3 body = mix(u_shallow, u_deep, 1.0 - exp(-deep * 0.16)) * (u_ambient * 0.9 + u_sun_colour * 0.34 * sun);
    vec3 c = mix(body, seen, f);
    vec3 h = normalize(to + u_sun);
    float shine = max(dot(normal, h), 0.0);
    c += u_sun_colour * (pow(shine, 420.0) * 2.6 + pow(shine, 60.0) * 0.05) * sun;
    float lace = soft(p * 0.8 + u_time * 0.25) * 0.6 + soft(p * 2.3 - u_time * 0.3) * 0.4;
    float edge = deep * 0.55 + 0.35 * sin(u_time * 1.1 - deep * 2.4 + 5.0 * soft(p * 0.06));
    float foam = in_map * smoothstep(0.50, 0.05, edge + lace * 0.75 - 0.20);
    c = mix(c, vec3(0.85) * (u_ambient + u_sun_colour * 0.33 * sun), foam * 0.6 * clamp(1.0 - d / 2600.0, 0.0, 1.0));
    gl_FragColor = vec4(film(air(c, v_world, g)), 1.0);
}
