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
varying vec3 v_grid;
varying float v_change;

uniform sampler2D u_ground1;      // gm_BaseTexture is layer 0
uniform sampler2D u_ground2;
uniform sampler2D u_ground3;
uniform sampler2D u_layers_near;
uniform sampler2D u_layers_far;
uniform sampler2D u_normals_near;
uniform sampler2D u_normals_far;
uniform vec3 u_middle;
uniform vec4 u_near;
uniform vec4 u_far;
uniform vec2 u_near_info;
uniform vec4 u_sizes;
uniform vec4 u_brush;

uniform vec3 u_tint0;     // colours of the four layers
uniform vec3 u_tint1;
uniform vec3 u_tint2;
uniform vec3 u_tint3;
uniform vec4 u_rock;      // stripes of stone: how strong, units of one; how large the bumps are; how deep
uniform vec4 u_hot;       // glowing ground: x, y, radius, how hot
uniform vec4 u_hot2;
uniform vec4 u_hot3;
uniform vec4 u_across;    // one pixel to the right in the picture, for something 1 unit away; units of a cell
uniform vec3 u_upward;    // one pixel up
uniform vec4 u_lines;     // the mesh as lines: x, y, and how far from there the finished land reaches; 1 = on

float soft3(vec3 p) // eight corners in two vectors: one dice for each takes minutes to compile on Windows
{
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float n = i.x + i.y * 57.0 + i.z * 113.0;
    vec4 a = fract(sin(vec4(n, n + 1.0, n + 57.0, n + 58.0)) * 43758.5453);
    vec4 b = fract(sin(vec4(n + 113.0, n + 114.0, n + 170.0, n + 171.0)) * 43758.5453);
    a = mix(a, b, f.z);
    vec2 c = mix(a.xz, a.yw, f.x);
    return mix(c.x, c.y, f.y);
}
float stone(vec3 p) // bumps of rock: wide ledges, and cracks between blocks
{
    vec3 q = p * vec3(1.0, 1.0, 1.9);
    float a = soft3(q);
    float b = soft3(q * 2.3 + 7.1);
    float c = soft3(q * 5.1 + 2.7);
    float d = soft3(q * 11.7 + 4.4);
    return a * 0.50 + (1.0 - abs(b * 2.0 - 1.0)) * 0.26 + c * 0.16 + d * 0.08;
}
vec3 ground(sampler2D tex, vec2 uv, float away)
{
    vec3 fine = texture2D(tex, uv).rgb;
    vec3 wide = texture2D(tex, uv * 0.137 + 0.31).rgb;
    return mix(fine * (0.55 + 0.9 * dot(wide, vec3(0.333))), wide, 0.15 + 0.75 * away);
}
vec3 ember(vec4 hot, vec3 p, float crack)
{
    float d = distance(p.xy, hot.xy) / max(hot.z, 0.01);
    float h = hot.w * smoothstep(1.0, 0.15, d + (crack - 0.5) * 0.7);
    float vein = smoothstep(0.55 + 0.3 * (1.0 - h), 0.35, crack);
    return (vec3(6.0, 1.15, 0.12) * vein * h * h + vec3(2.6, 0.9, 0.25) * max(h - 0.72, 0.0) * 9.0 * (0.4 + vein)) * step(0.001, hot.w);
}
void main()
{
#ifdef GL_ES
    modern();
    if (u_water.y > 0.5 && v_world.z < u_water.x) discard;
    vec2 from_camera = abs(v_world.xy - u_middle.xy) / u_middle.z;
    float use_near = clamp((u_near_info.x - max(from_camera.x, from_camera.y)) / max(1.0, u_near_info.x * 0.15), 0.0, 1.0);
    vec2 uv_near = v_world.xy * u_near.xy + u_near.zw;
    vec2 uv_far = clamp(v_world.xy * u_far.xy + u_far.zw, u_far.zw, 1.0 - u_far.zw);
    vec3 layers = mix(texture2D(u_layers_far, uv_far).rgb, texture2D(u_layers_near, uv_near).rgb, use_near);
    vec3 normal = mix(texture2D(u_normals_far, uv_far).rgb, texture2D(u_normals_near, uv_near).rgb, use_near);
    normal = normalize(normal * 255.0 - 128.0);

    vec3 even = normal;

    float eye = distance(u_eye, v_world);
    float away = clamp(eye / 380.0, 0.0, 1.0);
    vec4 around = hills(v_world.xy);
    float patch0 = cloudy(v_world.xy * 0.021);
    float patch1 = soft(v_world.xy * 0.23 + 5.0);

    vec3 c0 = pow(ground(gm_BaseTexture, v_world.xy * u_sizes.x, away), vec3(2.2)) * u_tint0;
    c0 *= mix(vec3(0.72, 0.86, 0.70), vec3(1.42, 1.16, 0.82), smoothstep(0.35, 0.68, patch0)) * (0.82 + 0.36 * patch1);
    vec3 c2 = pow(ground(u_ground2, v_world.xy * u_sizes.z, away), vec3(2.2)) * u_tint2 * (0.8 + 0.45 * patch0);
    vec3 c3 = pow(ground(u_ground3, v_world.xy * u_sizes.w, away), vec3(1.6)) * u_tint3;

    // rock: its own bumps, and stripes as the layers of old sea beds
    vec3 c1 = vec3(0.0);
    float crack = 0.5;
    float rocky = layers.r;
    float hot_any = u_hot.w + u_hot2.w + u_hot3.w;
    if (rocky > 0.004 || hot_any > 0.001)
    {
        vec3 q = v_world / u_rock.z;
        float e = 0.10 + 0.0016 * eye / u_rock.z;
        crack = stone(q);
        vec3 slope = vec3(stone(q + vec3(e, 0.0, 0.0)) - crack, stone(q + vec3(0.0, e, 0.0)) - crack, stone(q + vec3(0.0, 0.0, e)) - crack) / e;
        slope -= normal * dot(slope, normal);
        float strong = u_rock.w / (1.0 + eye / (u_rock.z * 38.0)); // small bumps far away would only flicker
        normal = normalize(normal - slope * strong * smoothstep(0.0, 0.5, rocky));
        float bend = v_world.z + 5.0 * (cloudy(v_world.xy * 0.012) - 0.5) + 1.6 * crack;
        float s1 = soft(vec2(bend / u_rock.y, 1.5));
        float s2 = soft(vec2(bend / u_rock.y * 3.7, 9.5));
        float stripes = s1 * 0.65 + s2 * 0.35;
        vec3 tone = mix(mix(vec3(0.62, 0.50, 0.50), vec3(1.30, 1.22, 1.06), smoothstep(0.25, 0.75, stripes)), vec3(1.0), 1.0 - u_rock.x);
        c1 = u_tint1 * tone * (0.66 + 0.55 * crack) * (0.86 + 0.28 * patch1);
    }
    vec4 w = vec4(clamp(1.0 - layers.r - layers.g - layers.b, 0.0, 1.0), layers);
    vec4 bright = vec4(patch1, crack, patch1, 0.4 + 0.6 * patch1);
    vec4 h = w + bright * 0.5 * step(0.004, w);
    float top = max(max(h.x, h.y), max(h.z, h.w)) - 0.38;
    h = max(h - top, 0.0) * step(0.004, w);
    h /= h.x + h.y + h.z + h.w + 0.00001;
    vec3 colour = c0 * h.x + c1 * h.y + c2 * h.z + c3 * h.w;

    // wet where the water reaches
    float wet = (1.0 - smoothstep(u_water.x + 0.2, u_water.x + 1.6, v_world.z + patch1)) * u_place.z;
    colour *= 1.0 - 0.55 * wet;

    float g = grain_at(gl_FragCoord.xy);
    float sun = max(dot(normal, u_sun), 0.0) * lit_by(v_world + vec3(0.0, 0.0, 0.45) + normal * 0.5, around) * sunny(v_world.xy);
    float hollow = mix(1.0, clamp(1.0 - (around.b - v_world.z) * 0.022, 0.30, 1.15), u_place.z);
    vec3 back = u_sun_colour * max(0.0, dot(normal, normalize(vec3(-u_sun.xy, 0.15)))) * 0.10; // light thrown back by the land
    colour *= u_sun_colour * sun + u_ambient * (0.55 + 0.45 * normal.z) * hollow + back * hollow + lamp(v_world, normal);
    // snow and wet ground shine a little against the sun
    vec3 to = (u_eye - v_world) / eye;
    float shine = pow(max(dot(normal, normalize(to + u_sun)), 0.0), 40.0);
    colour += u_sun_colour * sun * shine * (0.20 * h.w + 0.35 * wet);
    if (hot_any > 0.001)
    {
        float char0 = max(max(u_hot.w * smoothstep(1.5, 0.6, distance(v_world.xy, u_hot.xy) / max(u_hot.z, 0.01)), u_hot2.w * smoothstep(1.5, 0.6, distance(v_world.xy, u_hot2.xy) / max(u_hot2.z, 0.01))), u_hot3.w * smoothstep(1.5, 0.6, distance(v_world.xy, u_hot3.xy) / max(u_hot3.z, 0.01)));
        colour *= 1.0 - 0.6 * min(char0, 1.0);
        colour += ember(u_hot, v_world, crack) + ember(u_hot2, v_world, crack) + ember(u_hot3, v_world, crack);
    }
    if (u_brush.z > 0.0)
    {
        float r = distance(v_world.xy, u_brush.xy);
        float ring = exp(-pow((r - u_brush.z) / (0.006 * eye), 2.0)) + 0.10 * smoothstep(u_brush.z, 0.0, r);
        colour += vec3(0.25, 1.5, 2.6) * ring * u_brush.w;
    }
    colour = air(colour, v_world, g);
    if (u_lines.w > 0.5)
    {
        // the edges of the triangles: along x, along y and across. A pixel's own width keeps them thin
        float wave = distance(v_world.xy, u_lines.xy) - u_lines.z;
        float shows = smoothstep(-6.0, 10.0, wave);
        vec2 f = v_grid.xy;
        float across = f.x + f.y;
        float across2 = f.x - f.y;
        // how far from here the next pixel's ray meets the ground, to the right and up
        vec3 ray = v_world - u_eye;
        float deep = abs(dot(ray, normalize(cross(u_across.xyz, u_upward))));
        float meets = dot(ray, even);
        meets = (meets < 0.0 ? -1.0 : 1.0) * max(abs(meets), 0.01 * eye);
        vec3 right = deep * (u_across.xyz - ray * (dot(u_across.xyz, even) / meets));
        vec3 above = deep * (u_upward - ray * (dot(u_upward, even) / meets));
        // between two levels every second point slides to the one before it: one half of the cells gets narrow, the other wide
        vec2 cell = max(1.0 + (step(0.5, fract(f * 0.5)) * 2.0 - 1.0) * v_change, 0.02) * v_grid.z * u_across.w;
        vec2 wide = max((abs(right.xy) + abs(above.xy)) / cell, 0.0001);
        vec2 near2 = abs(fract(f + 0.5) - 0.5) / wide;
        float edge0 = 1.0 - smoothstep(0.5, 1.7, min(near2.x, near2.y));
        float cells = max(wide.x, wide.y);
        edge0 = mix(edge0, 0.35, smoothstep(0.25, 0.9, cells));
        float level = floor(log2(max(v_grid.z, 0.01)) + 0.5);
        vec3 hue = 0.5 + 0.5 * cos(6.2831 * (level * 0.155 + vec3(0.52, 0.20, 0.0)));
        hue = hue * hue;
        float shape = 0.35 + 0.65 * max(dot(normal, u_sun), 0.0);
        vec3 drawn = hue * (0.035 * shape + 1.5 * edge0) + vec3(0.004, 0.006, 0.014);
        drawn = mix(drawn, vec3(0.006, 0.010, 0.022), 1.0 - exp(-eye * 0.00022));
        colour = mix(colour, drawn, shows);
        colour += vec3(0.9, 2.4, 3.6) * exp(-pow(wave / (4.0 + 0.004 * eye), 2.0));
    }
    gl_FragColor = vec4(film(colour), 1.0);
#else
    gl_FragColor = vec4(1.0);
#endif
}
