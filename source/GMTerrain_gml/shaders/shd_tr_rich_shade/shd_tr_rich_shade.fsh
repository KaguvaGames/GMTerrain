// For every place on the map: how high does the shadow reach there, and how far away is what throws it? The first pass looks one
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
