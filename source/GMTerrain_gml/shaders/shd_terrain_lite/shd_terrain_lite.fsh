// The land of GMTerrain with half the work for the graphics chip, for phones: each ground texture once, from above.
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

void main()
{
    vec2 from_camera = abs(v_world.xy - u_middle.xy) / u_middle.z;
    float use_near = clamp((u_near_info.x - max(from_camera.x, from_camera.y)) / max(1.0, u_near_info.x * 0.15), 0.0, 1.0); // 0 everywhere on a small map
    vec2 uv_near = v_world.xy * u_near.xy + u_near.zw;                                             // goes around: the texture repeats
    vec2 uv_far = clamp(v_world.xy * u_far.xy + u_far.zw, u_far.zw, 1.0 - u_far.zw);               // ends half a texel before the border
    vec3 layers = mix(texture2D(u_layers_far, uv_far).rgb, texture2D(u_layers_near, uv_near).rgb, use_near);
    vec3 normal = mix(texture2D(u_normals_far, uv_far).rgb, texture2D(u_normals_near, uv_near).rgb, use_near);
    normal = normalize(normal * 255.0 - 128.0);

    vec3 colour = texture2D(gm_BaseTexture, v_world.xy * u_sizes.x).rgb * clamp(1.0 - layers.r - layers.g - layers.b, 0.0, 1.0)
                + texture2D(u_ground1, v_world.xy * u_sizes.y).rgb * layers.r
                + texture2D(u_ground2, v_world.xy * u_sizes.z).rgb * layers.g
                + texture2D(u_ground3, v_world.xy * u_sizes.w).rgb * layers.b;
    colour *= u_sun_colour * max(dot(normal, u_sun), 0.0) + u_ambient * (0.65 + 0.35 * normal.z);

    // the ring of a brush
    if (u_brush.z > 0.0)
    {
        float d = abs(distance(v_world.xy, u_brush.xy) - u_brush.z) / max(u_brush.z * 0.03, 0.0025 * distance(u_eye, v_world));
        colour = mix(colour, vec3(1.0, 0.95, 0.6), clamp(1.5 - d, 0.0, 1.0) * u_brush.w);
    }
    float fog = clamp((distance(u_eye, v_world) - u_fog.x) * u_fog.y, 0.0, 1.0);
    gl_FragColor = vec4(mix(colour, u_fog_colour, fog * fog * (3.0 - 2.0 * fog)), 1.0);
}
