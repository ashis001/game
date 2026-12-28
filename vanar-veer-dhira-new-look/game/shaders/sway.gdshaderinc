// How far the wind bends a plant, in metres of the world. Trunk, crown, vines and shadow of a tree all ask here, so they move as one piece.
// foot = where it stands, y = height above the foot in metres, flex = 1 normal, less for old fat trees, more for thin young ones.
global uniform float wind;
vec3 sway_(vec3 foot, float y, float flex, float time){
	// slow like a real tree: it leans with the gust, stays there, eases back; a tall old one takes 9 s for one swing, a thin young one 5 s. Nothing here may be quick, or it looks like an earthquake.
	y = max(y, 0.0); float s = fract(sin(dot(floor(foot.xz * 3.0), vec2(12.9, 78.2))) * 43758.5); float ph = s * 6.283; float f = mix(0.62, 1.15, clamp((flex - 0.35) / 1.6, 0.0, 1.0)) * mix(0.9, 1.1, fract(s * 7.3)); float w = wind * (0.85 + 0.15 * sin(dot(foot.xz, vec2(0.87, 0.49)) * 0.12 - time * 0.45));
	float along = 0.010 + 0.012 * sin(time * f + ph) + w * (0.095 + 0.018 * sin(time * f * 1.3 + ph)); float across = 0.008 * sin(time * f * 0.7 + ph * 2.0) + w * 0.010 * sin(time * f * 0.9 + ph * 3.0);
	vec2 d = (vec2(0.87, 0.49) * along + vec2(-0.49, 0.87) * across) * flex * y * y / (y + 5.0); return vec3(d.x, -dot(d, d) / (2.0 * y + 0.5), d.y);
}
vec3 to_local(mat4 m, vec3 d){ mat3 b = mat3(m); return (transpose(b) * d) / max(dot(b[1], b[1]), 0.0001); }
