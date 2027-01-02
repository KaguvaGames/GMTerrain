// New land: two heights in each pixel, 16 bits each, in the order that terrain_import reads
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
