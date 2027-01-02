// The heights of the land as they come from the extension
precision highp float;
varying vec2 v_uv;
void main() { float h = texture2D(gm_BaseTexture, v_uv).r; gl_FragColor = vec4(h, h, 0.0, 1.0); }
