// The showcase: shd_terrain in the evening sun, with the shadows of mountains and mist in the valleys.
// The land of GMTerrain: four ground textures blended by the painted weights, cliffs textured from the side, sun, sky light and fog.
precision highp float;

varying vec3 v_world;

uniform sampler2D u_ground1;      // gm_BaseTexture is layer 0
uniform sampler2D u_ground2;
uniform sampler2D u_ground3;
uniform sampler2D u_layers_near;  // weights of layers 1, 2, 3: follows the camera
uniform sampler2D u_layers_far;   // the whole map, coarser
uniform sampler2D u_normals_near;
uniform sampler2D u_normals_far; // not used: see u_hills

uniform vec3 u_eye;
uniform vec3 u_middle;    // the camera's x, y; units of a cell. Not u_camera: on Windows a name in both shaders is only set in one
uniform vec4 u_near;      // units -> texture coordinates: scale x, y, offset x, y
uniform vec4 u_far;
uniform vec2 u_near_info; // cells around the camera where the near textures are right; how much steep land shows layer 1 from the side
uniform vec4 u_sizes;     // 1 / units that each ground texture covers
uniform vec3 u_sun;
uniform vec3 u_sun_colour;
uniform vec3 u_ambient;
uniform vec3 u_fog_colour;
uniform vec2 u_fog;       // start, 1 / length. 0 = no fog
uniform vec4 u_brush;     // x, y, radius, strength of the ring that shows an editor's brush

uniform sampler2D u_hills; // shadow's height, land's height, the far normal's x and y: a ninth texture would stop all drawing to surfaces on Linux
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

// A ground texture at two sizes: the large one hides the repetition, and far away only it is left
vec3 ground(sampler2D tex, vec2 uv, float away)
{
    vec3 fine = texture2D(tex, uv).rgb, wide = texture2D(tex, uv * 0.137 + 0.31).rgb;
    return mix(fine * (0.55 + 0.9 * dot(wide, vec3(0.333))), wide, 0.15 + 0.75 * away);
}

void main()
{
    if (u_mist.w > 0.5 && v_world.z < 0.0) discard;
    // weights and normal: the near textures, and the far ones where those end
    vec2 from_camera = abs(v_world.xy - u_middle.xy) / u_middle.z;
    float use_near = clamp((u_near_info.x - max(from_camera.x, from_camera.y)) / max(1.0, u_near_info.x * 0.15), 0.0, 1.0); // 0 everywhere on a small map
    vec2 uv_near = v_world.xy * u_near.xy + u_near.zw;                                             // goes around: the texture repeats
    vec2 uv_far = clamp(v_world.xy * u_far.xy + u_far.zw, u_far.zw, 1.0 - u_far.zw);               // ends half a texel before the border
    vec3 layers = mix(texture2D(u_layers_far, uv_far).rgb, texture2D(u_layers_near, uv_near).rgb, use_near);
    vec2 lean = (texture2D(u_hills, v_world.xy * u_place.x + 0.5 / 512.0).ba * 255.0 - 128.0) / 127.0;
    vec3 normal = mix(vec3(lean, sqrt(max(0.0, 1.0 - dot(lean, lean)))) * 127.0, texture2D(u_normals_near, uv_near).rgb * 255.0 - 128.0, use_near);
    normal = normalize(normal);

    float eye = distance(u_eye, v_world);
    float away = clamp(eye / (u_middle.z * 400.0), 0.0, 1.0);
    vec3 c0 = ground(gm_BaseTexture, v_world.xy * u_sizes.x, away);
    vec3 c1 = ground(u_ground1, v_world.xy * u_sizes.y, away);
    vec3 c2 = ground(u_ground2, v_world.xy * u_sizes.z, away);
    vec3 c3 = ground(u_ground3, v_world.xy * u_sizes.w, away);

    // seen from above, a texture is stretched on steep land: layer 1 (rock) is projected from the sides there
    float steep = u_near_info.y > 0.0 ? clamp((1.0 - normal.z) * 4.0 * u_near_info.y, 0.0, 1.0) : 0.0;
    float side = clamp((abs(normal.x) - abs(normal.y)) * 3.0 + 0.5, 0.0, 1.0);
    vec3 wall = mix(ground(u_ground1, v_world.xz * u_sizes.y, away), ground(u_ground1, v_world.yz * u_sizes.y, away), side);
    c1 = mix(c1, wall, steep);

    // where layers meet, the brighter parts of each texture come through first (stones out of sand), instead of one fading into the other
    vec4 w = vec4(clamp(1.0 - layers.r - layers.g - layers.b, 0.0, 1.0), layers);
    vec4 bright = vec4(dot(c0, vec3(0.333)), dot(c1, vec3(0.333)), dot(c2, vec3(0.333)), dot(c3, vec3(0.333)));
    vec4 h = w + bright * 0.6 * step(0.004, w);
    float top = max(max(h.x, h.y), max(h.z, h.w)) - 0.22;
    h = max(h - top, 0.0) * step(0.004, w);
    h /= h.x + h.y + h.z + h.w + 0.00001;
    vec3 colour = c0 * h.x + c1 * h.y + c2 * h.z + c3 * h.w;

    colour = pow(colour, vec3(2.2));
    float g = grain_at(gl_FragCoord.xy), sun = max(dot(normal, u_sun), 0.0) * lit(v_world + vec3(0.0, 0.0, 1.0));
    float hollow = clamp(1.0 - (texture2D(u_hills, v_world.xy * u_place.x).g * u_place.y - v_world.z) * 0.03, 0.55, 1.0);
    vec3 back = vec3(0.16, 0.13, 0.10) * u_sun_colour * max(0.0, dot(normal, vec3(-u_sun.xy, 0.25))) * 0.35; // light thrown back by the land
    colour = colour * (u_sun_colour * sun + u_ambient * (0.55 + 0.45 * normal.z) * hollow + back);
    gl_FragColor = vec4(film(air(colour, v_world, g)), 1.0);
}
