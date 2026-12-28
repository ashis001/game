shader_type canvas_item;
// The jungle seen from above: tree tops as soft round spots, fixed to the ground while the map moves and turns.
uniform vec2 mid; uniform float yaw; uniform vec2 wide = vec2(180.0);
vec2 h2(vec2 p){ p = vec2(dot(p, vec2(127.1,311.7)), dot(p, vec2(269.5,183.3))); return fract(sin(p) * 43758.5453); }
void fragment(){
	vec2 p = (UV - 0.5) * wide; float c = cos(-yaw), s = sin(-yaw); p = vec2(p.x*c - p.y*s, p.x*s + p.y*c) + mid; vec2 q = p / 6.5; vec2 i = floor(q), f = fract(q); float d = 9.0; float id = 0.0; vec2 to = vec2(0.0);
	for (int y=-1; y<=1; y++) for (int x=-1; x<=1; x++){ vec2 g = vec2(float(x),float(y)); vec2 o = h2(i+g); vec2 r = g + o - f; float e = dot(r,r); if (e < d){ d = e; id = o.x; to = r; } }
	float big = h2(floor(p/70.0)).x * 0.0 + 0.5 + 0.5 * sin(p.x*0.031 + sin(p.y*0.023)*2.0); vec3 a = mix(vec3(0.045,0.095,0.035), vec3(0.13,0.21,0.065), id); a = mix(a, a * vec3(0.7,1.05,1.1), big); a *= 1.15 - d * 0.9 + to.x * 0.25 + to.y * 0.25; COLOR = vec4(a, 1.0);
}
