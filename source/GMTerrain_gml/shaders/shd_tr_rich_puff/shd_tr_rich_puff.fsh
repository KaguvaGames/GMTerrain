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
varying vec3 v_corner;
varying vec4 v_colour;
varying vec2 v_kind;
uniform vec3 u_side;
uniform vec3 u_tall;
void main()
{
    modern();
    float r = length(v_corner.xy);
    float d = distance(u_eye, v_world);
    float kind = v_kind.x;
    if (kind > 2.5)
    {
        float a = (1.0 - abs(v_corner.x)) * (1.0 - abs(v_corner.y)) * v_colour.a;
        gl_FragColor = vec4(v_colour.rgb * a, a);
        return;
    }
    if (r > 1.0) discard;
    if (kind > 1.5)
    {
        float a = pow(1.0 - r, 2.0) * v_colour.a;
        gl_FragColor = vec4((v_colour.rgb + vec3(1.0, 0.8, 0.5) * pow(1.0 - r, 8.0)) * a, a * 0.15);
        return;
    }
    vec2 q = v_corner.xy * 1.35 + v_kind.y * 37.0;
    float lump = cloudy(q * 1.6) + 0.15 * (soft(q * 9.0) - 0.5);
    float body = smoothstep(0.0, 0.55, 1.0 - r - (1.0 - lump) * 0.62);
    vec4 around = hills(v_world.xy);
    body *= mix(1.0, clamp((v_world.z - around.a) / (v_corner.z * 0.35) + 0.15, 0.0, 1.0), inside(v_world.xy));
    body *= clamp(d / (v_corner.z * 2.0) - 0.3, 0.0, 1.0);
    float a = body * v_colour.a;
    vec3 n = normalize(u_side * v_corner.x + u_tall * v_corner.y - normalize(v_world - u_eye) * sqrt(max(1.0 - r * r, 0.0)) + vec3(lump - 0.5) * 1.2);
    vec3 base = pow(v_colour.rgb, vec3(2.2));
    if (kind > 0.5)
    {
        vec3 fire = mix(vec3(1.6, 0.16, 0.02), vec3(7.0, 3.4, 0.9), smoothstep(0.35, 0.95, body * (0.6 + 0.8 * lump)));
        gl_FragColor = vec4(film(fire * base) * a, a * 0.75);
        return;
    }
    float sun = (0.35 + 0.65 * max(dot(n, u_sun), 0.0)) * lit_by(v_world, around);
    float through = pow(max(dot(normalize(v_world - u_eye), u_sun), 0.0), 6.0) * (1.0 - body) * 1.6;
    vec3 c = base * (u_sun_colour * (sun + through) * 0.62 + u_ambient * (0.75 + 0.25 * n.z) + lamp(v_world, n));
    gl_FragColor = vec4(film(air(c, v_world, 0.5)) * a, a);
}
