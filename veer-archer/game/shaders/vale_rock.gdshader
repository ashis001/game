shader_type spatial;
// Chiselled painted stone. COLOR: r edge between two faces, g light from above, b its own tone.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; global uniform vec3 lens;
#include "vale.gdshaderinc"
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment(){ if (length(w - lens) < 0.5) discard; ALBEDO = vale_rock(brush, w, normalize(wn), COLOR.g, COLOR.r, COLOR.b); AO = mix(0.45, 1.0, COLOR.g); AO_LIGHT_AFFECT = 0.35; ROUGHNESS = 1.0; SPECULAR = 0.0; }
void light(){ float w_ = smoothstep(-0.20, 0.80, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * w_; }
