shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A beam of sunlight falling through the roof of the jungle. The card turns round its own length towards the camera.
uniform vec3 tone : source_color = vec3(1.0,0.88,0.58); uniform float power = 0.15; varying float soft; varying float seed;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; vec3 y = normalize(MODEL_MATRIX[1].xyz); vec3 to = normalize(CAMERA_POSITION_WORLD - o); vec3 x = normalize(cross(y, to)); float w = length(MODEL_MATRIX[0].xyz), l = length(MODEL_MATRIX[1].xyz);
	vec3 p = o + x * VERTEX.x * w + y * VERTEX.y * l; seed = fract(o.x * 0.37 + o.z * 0.71); VERTEX = (inverse(MODEL_MATRIX) * vec4(p,1.0)).xyz; float g = length(CAMERA_POSITION_WORLD - p); soft = smoothstep(1.5, 7.0, g) * (1.0 - smoothstep(28.0, 46.0, g));
}
void fragment(){ float x = UV.x * 2.0 - 1.0; float a = pow(max(1.0 - x*x, 0.0), 2.0) * (0.65 + 0.35 * sin(x * 9.0 + seed * 20.0 + TIME * 0.25)) * smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.35, UV.y); ALBEDO = tone; ALPHA = a * power * soft * (0.75 + 0.25 * sin(TIME * 0.6 + seed * 30.0)); FOG = vec4(0.0); }
