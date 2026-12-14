precision highp float;
varying vec3 v_world;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec3 u_fog_colour;
void main()
{
    vec3 dir = normalize(v_world - u_eye);
    float up = clamp(dir.z, 0.0, 1.0);
    vec3 colour = mix(u_fog_colour, vec3(0.20, 0.42, 0.72), 1.0 - pow(1.0 - up, 3.0));
    float s = max(dot(dir, u_sun), 0.0);
    colour += vec3(1.0, 0.85, 0.6) * (0.25 * pow(s, 24.0) + smoothstep(0.9993, 0.9997, s));
    gl_FragColor = vec4(colour, 1.0);
}
