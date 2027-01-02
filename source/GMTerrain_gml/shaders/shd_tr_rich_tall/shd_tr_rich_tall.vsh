// Things seen from above: only how high they are. They throw shadows with that
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
uniform vec4 u_row; // what the thing's matrix does to z
varying float v_z;
void main() { v_z = dot(vec4(in_Position, 1.0), u_row); gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0); }
