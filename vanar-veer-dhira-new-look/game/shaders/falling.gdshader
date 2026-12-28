shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, ambient_light_disabled, shadows_disabled;
// One leaf on its way down from a treetop: lets go, rocks from side to side, rides on the wind, settles on the ground and lies there for a while.
// The matrix of each leaf carries numbers: [0] = wind x, start time, wind z; [1] = fall speed, time until the ground, seed; [2] = size, width of the swing, tumbling.
global uniform vec3 amb; uniform sampler2D tex : source_color, filter_linear_mipmap; uniform float clock = 0.0;
varying vec3 col;
void vertex(){
	vec3 a = MODEL_MATRIX[0].xyz; vec3 b = MODEL_MATRIX[1].xyz; vec3 c = MODEL_MATRIX[2].xyz; float age = clock - a.y; float land = b.y; float u = clamp(age, 0.0, land); float ph = b.z * 6.283; float rest = smoothstep(land - 0.7, land, age); float w = 2.1 + fract(b.z * 7.0) * 1.3; float loose = smoothstep(0.0, 1.2, u) * (1.0 - rest);
	vec3 p = MODEL_MATRIX[3].xyz; p.xz += a.xz * (u + 0.8 * sin(u * 0.8 + ph) * loose); p.y -= b.x * (u - 0.5 * (1.0 - exp(-2.0 * u))); float s = sin(u * w + ph); vec2 side = vec2(cos(ph * 3.0), sin(ph * 3.0)); p.xz += side * s * c.y * loose; p.y += (s * s - 0.5) * c.y * 0.45 * loose;
	float size = c.x * smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(land + 4.0, land + 6.0, age)) * step(0.0, age);
	float roll = (cos(u * w + ph) * 0.95 + c.z * u * 3.5) * (1.0 - rest); float yaw = ph + u * (fract(b.z * 13.0) - 0.5) * 2.4; vec3 v = VERTEX * size; v.y += abs(VERTEX.x) * size * 0.25; vec3 n = vec3(0.0, 1.0, 0.0);
	mat2 r = mat2(vec2(cos(roll), sin(roll)), vec2(-sin(roll), cos(roll))); v.xy = r * v.xy; n.xy = r * n.xy; mat2 y = mat2(vec2(cos(yaw), sin(yaw)), vec2(-sin(yaw), cos(yaw))); v.xz = y * v.xz; n.xz = y * n.xz;
	VERTEX = (VIEW_MATRIX * vec4(p + v, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); col = COLOR.rgb;
}
void fragment(){ vec4 c = texture(tex, UV); if (c.a < 0.45 || length(VERTEX) < 0.6) discard; ALBEDO = col * c.rgb; ROUGHNESS = 0.9; SPECULAR = 0.1; EMISSION = ALBEDO * amb; }
void light(){ DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.45, 1.0, ATTENUATION) * (0.35 + 0.45 * abs(dot(NORMAL, LIGHT))); }
