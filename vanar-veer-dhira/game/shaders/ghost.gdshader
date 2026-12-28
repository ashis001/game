shader_type spatial;
render_mode cull_disabled, unshaded;
// The plain shape of a tree that only throws the shadow; it bends with the tree.
#include "sway.gdshaderinc"
uniform sampler2D tex : filter_linear_mipmap; uniform float leafy = 0.0;
void vertex(){ VERTEX += to_local(MODEL_MATRIX, sway_(MODEL_MATRIX[3].xyz, VERTEX.y * length(MODEL_MATRIX[1].xyz), 1.0 + UV2.x, TIME)); }
void fragment(){ ALPHA = mix(1.0, texture(tex, UV).a, leafy); ALPHA_SCISSOR_THRESHOLD = 0.45; }
