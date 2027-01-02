"""Writes the shaders of the demo's rich pages (canyon, meteors, valley, levels). They share one block: light, shadow, air and film.
python tools/make_rich_shaders.py, then python tools/gen_demo_yy.py"""
import os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'source', 'GMTerrain_gml', 'shaders')

COMMON = r'''precision highp float;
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
'''

S = {}
# ---------------------------------------------------------------------------------------------------------------- the land
LAND_V = r'''// The land, as shd_terrain: this must stay as it is. For the lines of the levels it also hands over the point and the level
attribute vec3 in_Position;       // x, y: point of the level; z: height
attribute float in_TextureCoord;  // height in the next level

uniform vec3 u_lod;    // units between two points of this level; where it starts to change, in cells; 1 / cells until it has changed
uniform vec4 u_camera; // x, y; height above the ground in cells; units of a cell

varying vec3 v_world;
varying vec3 v_grid;   // the point's numbers, units between two points

void main()
{
    vec2 from_camera = (in_Position.xy * u_lod.x - u_camera.xy) / u_camera.w;
    float change = clamp((length(vec3(from_camera, u_camera.z)) - u_lod.y) * u_lod.z, 0.0, 1.0);
    vec2 odd = in_Position.xy - 2.0 * floor(in_Position.xy * 0.5 + 0.25);
    v_world = vec3((in_Position.xy - odd * change) * u_lod.x, mix(in_Position.z, in_TextureCoord, change));
    v_grid = vec3(in_Position.xy, u_lod.x / u_camera.w);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(v_world, 1.0);
}
'''
LAND_F = '#ifdef GL_OES_standard_derivatives\n#extension GL_OES_standard_derivatives : enable\n#endif\n' + COMMON + r'''
varying vec3 v_world;
varying vec3 v_grid;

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
    modern();
    if (u_water.y > 0.5 && v_world.z < u_water.x) discard;
    vec2 from_camera = abs(v_world.xy - u_middle.xy) / u_middle.z;
    float use_near = clamp((u_near_info.x - max(from_camera.x, from_camera.y)) / max(1.0, u_near_info.x * 0.15), 0.0, 1.0);
    vec2 uv_near = v_world.xy * u_near.xy + u_near.zw;
    vec2 uv_far = clamp(v_world.xy * u_far.xy + u_far.zw, u_far.zw, 1.0 - u_far.zw);
    vec3 layers = mix(texture2D(u_layers_far, uv_far).rgb, texture2D(u_layers_near, uv_near).rgb, use_near);
    vec3 normal = mix(texture2D(u_normals_far, uv_far).rgb, texture2D(u_normals_near, uv_near).rgb, use_near);
    normal = normalize(normal * 255.0 - 128.0);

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
        vec2 wide = max(fwidth(f), 0.0001);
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
}
'''
S['shd_tr_rich'] = (LAND_V, LAND_F)

def phone(text, changes, other):
    """The same shader for Android and iOS. The Android emulator refuses fwidth, with an #extension line and without. The iPhone refuses the
    #extension line: GameMaker puts its own lines before it. So this one works out a pixel's width itself. Desktop computers don't use it: an empty main() saves them the work."""
    for a, b in changes:
        assert text.count(a) == 1, a
        text = text.replace(a, b)
    at = text.rindex('void main()\n{\n') + 14
    return text[:at] + '#ifdef GL_ES\n' + text[at:].rstrip()[:-1] + '#else\n    ' + other + '\n#endif\n}\n'

S['shd_tr_rich_phone'] = (phone(LAND_V, [
    ('units between two points\n\nvoid', 'units between two points\nvarying float v_change; // how far this level has become the next one\n\nvoid'),
    ('    gl_Position =', '    v_change = change;\n    gl_Position ='),
], 'gl_Position = vec4(in_Position, in_TextureCoord);'), phone(LAND_F[LAND_F.index('precision'):], [
    ('varying vec3 v_grid;\n', 'varying vec3 v_grid;\nvarying float v_change;\n'),
    ('uniform vec4 u_lines; ', 'uniform vec4 u_across;    // one pixel to the right in the picture, for something 1 unit away; units of a cell\n'
                               'uniform vec3 u_upward;    // one pixel up\nuniform vec4 u_lines; '),
    ('    float eye = distance(u_eye, v_world);\n    float away', '    vec3 even = normal;\n\n    float eye = distance(u_eye, v_world);\n    float away'),
    ('        vec2 wide = max(fwidth(f), 0.0001);\n', '''        // how far from here the next pixel's ray meets the ground, to the right and up
        vec3 ray = v_world - u_eye;
        float deep = abs(dot(ray, normalize(cross(u_across.xyz, u_upward))));
        float meets = dot(ray, even);
        meets = (meets < 0.0 ? -1.0 : 1.0) * max(abs(meets), 0.01 * eye);
        vec3 right = deep * (u_across.xyz - ray * (dot(u_across.xyz, even) / meets));
        vec3 above = deep * (u_upward - ray * (dot(u_upward, even) / meets));
        // between two levels every second point slides to the one before it: one half of the cells gets narrow, the other wide
        vec2 cell = max(1.0 + (step(0.5, fract(f * 0.5)) * 2.0 - 1.0) * v_change, 0.02) * v_grid.z * u_across.w;
        vec2 wide = max((abs(right.xy) + abs(above.xy)) / cell, 0.0001);
'''),
], 'gl_FragColor = vec4(1.0);'))
# ---------------------------------------------------------------------------------------------------------------- trees, models
S['shd_tr_rich_props'] = (r'''// Trees, rocks, grass and models. The colour's alpha says how much the wind moves a vertex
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
''', COMMON + r'''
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
''')
# ---------------------------------------------------------------------------------------------------------------- sky
FLAT_V = r'''attribute vec3 in_Position;
varying vec3 v_world;
void main()
{
    v_world = (gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
'''
S['shd_tr_rich_sky'] = ('// The sky, a box around the camera\n' + FLAT_V, COMMON + r'''
varying vec3 v_world;
uniform vec4 u_clouds; // how many, how bright, stars, dark (the page with lines)
void main()
{
    modern();
    vec3 d = normalize(v_world - u_eye);
    vec3 c = heaven(d);
    float s = max(dot(d, u_sun), 0.0);
    if (d.z > 0.01)
    {
        vec2 p = d.xy / (d.z + 0.09) * 0.85 + u_time * 0.007;
        p += 0.35 * vec2(soft(p * 1.7), soft(p * 1.7 + 9.0));
        float fine = soft(p * 19.0) * 0.06;
        float here = cloudy(p) + fine;
        float toward = cloudy(p + normalize(u_sun.xy) * 0.10) + fine;
        float much = smoothstep(u_clouds.x, u_clouds.x + 0.24, here);
        float light = clamp(0.5 + (here - toward) * 4.0, 0.0, 1.0);
        vec3 shade = mix(u_sky_high, u_sky_low, 0.45) * 0.75 + 0.02;
        vec3 tone = mix(shade, u_sun_colour * 0.26 + u_sky_low * 0.35, light) * u_clouds.y + u_sun_colour * (0.10 * pow(s, 4.0) + 0.55 * pow(s, 24.0)) * (1.0 - 0.75 * much);
        c = mix(c, tone, much * 0.93 * smoothstep(0.01, 0.13, d.z));
        float star = smoothstep(0.9965, 0.9995, dice(floor(d.xy / (d.z + 0.4) * 240.0)));
        c += star * u_clouds.z * (1.0 - much) * smoothstep(0.05, 0.4, d.z);
    }
    c += u_sun_colour * 9.0 * smoothstep(0.99962, 0.99984, s);
    c = air(c, u_eye + d * 9000.0, grain_at(gl_FragCoord.xy));
    c = mix(c, mix(vec3(0.006, 0.010, 0.022), vec3(0.002, 0.003, 0.008), smoothstep(0.0, 0.3, d.z)), u_clouds.w);
    gl_FragColor = vec4(film(c), 1.0);
}
''')
# ---------------------------------------------------------------------------------------------------------------- water
S['shd_tr_rich_sea'] = ('// Water, one large flat square\n' + FLAT_V, COMMON + r'''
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
''')
# ---------------------------------------------------------------------------------------------------------------- dust, fire, rain
S['shd_tr_rich_puff'] = (r'''// Dust, fire, sparks and rain: squares that face the camera
attribute vec3 in_Position;    // the middle
attribute vec3 in_Normal;      // corner x, y; radius
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord; // what it is: 0 dust, 1 fire, 2 spark, 3 a streak of rain; a number of its own
uniform vec3 u_right;
uniform vec3 u_up;
varying vec3 v_world;
varying vec3 v_corner;
varying vec4 v_colour;
varying vec2 v_kind;
void main()
{
    vec3 tall = in_TextureCoord.x > 2.5 ? vec3(0.0, 0.0, 1.0) : u_up;
    float slim = in_TextureCoord.x > 2.5 ? 0.02 : 1.0;
    v_world = in_Position + (u_right * in_Normal.x * slim + tall * in_Normal.y) * in_Normal.z;
    v_corner = in_Normal;
    v_colour = in_Colour;
    v_kind = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(v_world, 1.0);
}
''', COMMON + r'''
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
''')
# ---------------------------------------------------------------------------------------------------------------- the picture of heights and shadows
PASS_V = r'''attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec2 v_uv;
void main() { v_uv = in_TextureCoord; gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0); }
'''
S['shd_tr_rich_tall'] = (r'''// Things seen from above: only how high they are. They throw shadows with that
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
uniform vec4 u_row; // what the thing's matrix does to z
varying float v_z;
void main() { v_z = dot(vec4(in_Position, 1.0), u_row); gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0); }
''', r'''precision highp float;
varying float v_z;
void main() { gl_FragColor = vec4(v_z, v_z, 0.0, 1.0); }
''')
S['shd_tr_rich_copy'] = (PASS_V, r'''// The heights of the land as they come from the extension
precision highp float;
varying vec2 v_uv;
void main() { float h = texture2D(gm_BaseTexture, v_uv).r; gl_FragColor = vec4(h, h, 0.0, 1.0); }
''')
S['shd_tr_rich_shade'] = (PASS_V, r'''// For every place on the map: how high does the shadow reach there, and how far away is what throws it? The first pass looks one
// step towards the sun. Each next pass puts two looks together and so looks twice as far: eleven passes see the whole map
precision highp float;
varying vec2 v_uv;
uniform vec4 u_way;  // the step, how much lower the shadow is after it, its length in units
uniform vec2 u_pass; // 0 first, 1 next, 2 last: the mean height around; 1 / size of the map
void main()
{
    vec4 here = texture2D(gm_BaseTexture, v_uv);
    vec2 q = v_uv + u_way.xy;
    float in_map = step(max(abs(q.x - 0.5), abs(q.y - 0.5)), 0.5);
    vec4 there = texture2D(gm_BaseTexture, q);
    vec4 c = here;
    if (u_pass.x < 0.5) c = vec4(mix(-1000.0, there.g - u_way.z, in_map), u_way.w, 0.0, here.r);
    else if (u_pass.x < 1.5)
    {
        float top = mix(-1000.0, there.r - u_way.z, in_map);
        if (top > here.r) c.rg = vec2(top, there.g + u_way.w);
    }
    else
    {
        float mean = 0.0;
        for (int k = 0; k < 20; k++)
        {
            float a = float(k) * 2.399963;
            vec2 o = vec2(cos(a), sin(a)) * (4.0 + 2.2 * float(k)) * u_pass.y;
            mean += texture2D(gm_BaseTexture, clamp(v_uv + o, 0.0, 1.0)).a;
        }
        c.b = mean / 20.0;
    }
    gl_FragColor = c;
}
''')
# ---------------------------------------------------------------------------------------------------------------- new land
S['shd_tr_rich_make'] = (PASS_V, r'''// New land: two heights in each pixel, 16 bits each, in the order that terrain_import reads
precision highp float;
varying vec2 v_uv;
uniform vec3 u_make; // which land, points of a side, half of that
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}
float hill(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 6; i++) { s += a * soft(p); p = mat2(0.8, -0.6, 0.6, 0.8) * p * 2.03 + 11.3; a *= 0.5; } return s; }
float ridge(vec2 p) { float s = 0.0; float a = 0.5; float k = 1.0; for (int i = 0; i < 6; i++) { float n = 1.0 - abs(soft(p) * 2.0 - 1.0); n *= n * k; k = min(1.0, n * 1.7); s += a * n; p = mat2(0.8, -0.6, 0.6, 0.8) * p * 2.05 + 7.7; a *= 0.5; } return s; }
float canyon_way(float x) { return 512.0 + 92.0 * sin(x * 0.0115) + 38.0 * sin(x * 0.024 + 1.0); }
float stairs(float h, float one, float sharp) { float k = h / one; float f = fract(k); return (floor(k) + smoothstep(0.5 - sharp, 0.5 + sharp, f)) * one; }
float land(vec2 p) // 0 to 1
{
    if (u_make.x < 0.5) // a canyon. 1.0 = 160 units, the river is at 8
    {
        vec2 q = p + 26.0 * vec2(hill(p * 0.012) - 0.5, hill(p * 0.012 + 50.0) - 0.5) + 7.0 * vec2(hill(p * 0.06) - 0.5, hill(p * 0.06 + 20.0) - 0.5);
        float way = canyon_way(p.x);
        float lean = 92.0 * 0.0115 * cos(p.x * 0.0115) + 38.0 * 0.024 * cos(p.x * 0.024 + 1.0);
        float d = abs(q.y - way) / sqrt(1.0 + lean * lean);
        float wide = 19.0 + 15.0 * soft(vec2(p.x * 0.013, 3.0));
        float side = ridge(q * 0.0065 + 3.0);                       // side valleys
        float up = (d - wide) / 46.0;
        float wall = clamp(up, 0.0, 1.0);
        wall = wall * (1.0 - 0.75 * smoothstep(0.42, 0.75, side) * smoothstep(0.15, 1.2, up));
        float high = 88.0 + 34.0 * (hill(p * 0.006 + 9.0) - 0.5) + 30.0 * smoothstep(70.0, 260.0, d) * smoothstep(0.45, 0.6, hill(p * 0.011 + 31.0));
        float h = wall * high;
        h = mix(h, stairs(h, 19.0, 0.19), 0.80 * smoothstep(0.02, 0.2, wall));
        h += 7.0 * (hill(p * 0.035) - 0.5) * smoothstep(0.0, 0.3, wall) + 2.4 * (hill(p * 0.11) - 0.5);
        float bed = smoothstep(7.0, 17.0, d + 5.0 * (soft(p * 0.07) - 0.5));
        return (11.0 + h - 7.0 * (1.0 - bed)) / 160.0;
    }
    vec2 c = p - 512.0;
    float r = length(c);
    if (u_make.x < 1.5) // a plain between far mountains, for the meteors. 1.0 = 260 units
    {
        float far = smoothstep(190.0, 470.0, r + 120.0 * (hill(p * 0.008) - 0.5));
        return (22.0 + 15.0 * (hill(p * 0.0075 + 4.0) - 0.45) + 7.0 * (hill(p * 0.024) - 0.5) + far * (26.0 + 205.0 * ridge(p * 0.0068 + 1.7)) * (0.55 + 0.45 * smoothstep(-200.0, 300.0, c.x))) / 260.0;
    }
    // a valley with a lake between mountains. 1.0 = 300 units, the lake is at 20
    float ring = smoothstep(150.0, 430.0, r + 130.0 * (hill(p * 0.0065 + 2.0) - 0.5));
    float h = 27.0 + 17.0 * (hill(p * 0.009 + 8.0) - 0.45) + 5.0 * (hill(p * 0.03) - 0.5) + ring * (20.0 + 245.0 * ridge(p * 0.0058 + 4.1));
    vec2 l = (c - vec2(-70.0, 95.0)) * mat2(0.86, 0.5, -0.5, 0.86) / vec2(150.0, 84.0);
    float lake = smoothstep(1.25, 0.35, length(l) + 0.5 * (hill(p * 0.016 + 1.0) - 0.5));
    h = mix(h, 9.0, lake);
    return h / 300.0;
}
void main()
{
    // one turn, changes nothing: see modern() in the other shaders
    float k = 0.0;
    for (int i = 0; i < 1024; i++)
    {
        if (float(i) > -u_make.x) break;
        k = fract(sin(k + float(i)) * 437.5);
    }
    if (k > 2.0) discard;
    vec2 at = floor(v_uv * vec2(u_make.z, u_make.y));
    float a = floor(clamp(land(vec2(at.x * 2.0, at.y)), 0.0, 1.0) * 65535.0 + 0.5);
    float b = floor(clamp(land(vec2(at.x * 2.0 + 1.0, at.y)), 0.0, 1.0) * 65535.0 + 0.5);
    gl_FragColor = vec4(mod(a, 256.0), floor(a / 256.0), mod(b, 256.0), floor(b / 256.0)) / 255.0;
}
''')
# ---------------------------------------------------------------------------------------------------------------- light that spills over
S['shd_tr_rich_glow'] = (PASS_V, r'''// Blurs what is bright
precision highp float;
varying vec2 v_uv;
uniform vec3 u_dir; // step; 1: only what is bright
void main()
{
    vec3 c = vec3(0.0);
    float all0 = 0.0;
    for (int i = -7; i <= 7; i++)
    {
        float w = exp(-float(i * i) * 0.055);
        vec3 s = texture2D(gm_BaseTexture, clamp(v_uv + u_dir.xy * float(i), 0.001, 0.999)).rgb;
        if (u_dir.z > 0.5) { float l = max(s.r, max(s.g, s.b)); s *= smoothstep(0.78, 1.0, l); }
        c += s * w;
        all0 += w;
    }
    gl_FragColor = vec4(c / all0, 1.0);
}
''')

for name, (v, f) in S.items():
    d = os.path.join(ROOT, name)
    os.makedirs(d, exist_ok=True)
    for ext, text in (('.vsh', v), ('.fsh', f)):
        with open(os.path.join(d, name + ext), 'w', newline='\n') as o: o.write(text)
print('ok', len(S), 'shaders')
