// The land of GMTerrain: four ground textures blended by the painted weights, cliffs textured from the side, sun, sky light and fog.
precision highp float;

varying vec3 v_world;

uniform sampler2D u_ground1;      // gm_BaseTexture is layer 0
uniform sampler2D u_ground2;
uniform sampler2D u_ground3;
uniform sampler2D u_layers_near;  // weights of layers 1, 2, 3: follows the camera
uniform sampler2D u_layers_far;   // the whole map, coarser
uniform sampler2D u_normals_near;
uniform sampler2D u_normals_far;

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

// A ground texture at two sizes: the large one hides the repetition, and far away only it is left
vec3 ground(sampler2D tex, vec2 uv, float away)
{
    vec3 fine = texture2D(tex, uv).rgb, wide = texture2D(tex, uv * 0.137 + 0.31).rgb;
    return mix(fine * (0.55 + 0.9 * dot(wide, vec3(0.333))), wide, 0.15 + 0.75 * away);
}

void main()
{
    // weights and normal: the near textures, and the far ones where those end
    vec2 from_camera = abs(v_world.xy - u_middle.xy) / u_middle.z;
    float use_near = clamp((u_near_info.x - max(from_camera.x, from_camera.y)) / max(1.0, u_near_info.x * 0.15), 0.0, 1.0); // 0 everywhere on a small map
    vec2 uv_near = v_world.xy * u_near.xy + u_near.zw;                                             // goes around: the texture repeats
    vec2 uv_far = clamp(v_world.xy * u_far.xy + u_far.zw, u_far.zw, 1.0 - u_far.zw);               // ends half a texel before the border
    vec3 layers = mix(texture2D(u_layers_far, uv_far).rgb, texture2D(u_layers_near, uv_near).rgb, use_near);
    vec3 normal = mix(texture2D(u_normals_far, uv_far).rgb, texture2D(u_normals_near, uv_near).rgb, use_near);
    normal = normalize(normal * 255.0 - 128.0);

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

    float sun = max(dot(normal, u_sun), 0.0);
    colour *= u_sun_colour * sun + u_ambient * (0.65 + 0.35 * normal.z);

    // the ring of a brush
    if (u_brush.z > 0.0)
    {
        float d = abs(distance(v_world.xy, u_brush.xy) - u_brush.z) / max(u_brush.z * 0.03, 0.0025 * distance(u_eye, v_world));
        colour = mix(colour, vec3(1.0, 0.95, 0.6), clamp(1.5 - d, 0.0, 1.0) * u_brush.w);
    }
    float fog = clamp((distance(u_eye, v_world) - u_fog.x) * u_fog.y, 0.0, 1.0);
    gl_FragColor = vec4(mix(colour, u_fog_colour, fog * fog * (3.0 - 2.0 * fog)), 1.0);
}
