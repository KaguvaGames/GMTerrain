precision highp float;
varying vec3 v_world;
uniform vec2 u_span; // lowest height, 1 / (highest - lowest)
void main()
{
    float h = clamp((v_world.z - u_span.x) * u_span.y, 0.0, 1.0) * 255.0;
    float a = floor(h), b = floor((h - a) * 255.0 + 0.5);
    gl_FragColor = vec4(a / 255.0, b / 255.0, 1.0, 1.0);
}
