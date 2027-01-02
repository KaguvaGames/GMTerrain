// Blurs what is bright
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
