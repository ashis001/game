shader_type spatial;
render_mode cull_back, depth_draw_opaque;
// Stylized character shading: a two-tone light/shadow split with cool-tinted shadows,
// a crisp rim light that is brightest on the sun side, a small toon highlight, and
// lighter fog than the scenery so heroes and enemies always read against the world.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_tex = true;
uniform vec4 albedo : source_color = vec4(1.0);
uniform vec4 shadow_tint : source_color = vec4(0.62, 0.6, 0.86, 1.0);
uniform float shade_floor : hint_range(0.0, 1.0) = 0.52;
uniform float band_edge = 0.02;
uniform float band_soft = 0.06;
uniform float spec_strength = 0.35;
uniform vec4 rim_color : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float rim_strength = 0.55;
uniform float rim_width : hint_range(0.0, 1.0) = 0.62;
uniform vec3 sun_dir = vec3(0.3, 0.8, 0.4);  // world direction toward the sun
uniform vec4 fog_color : source_color = vec4(0.5, 0.55, 0.6, 1.0);
uniform float fog_density = 0.01;
uniform vec4 emission_add : source_color = vec4(0.0);
uniform float saturation = 1.08;
uniform float light_gain = 1.0;      // per renderer: the mobile renderer clips bright toon light sooner
uniform float metal_amount = 1.0;     // how much grey/steel surfaces behave like polished metal
uniform vec4 sky_tint : source_color = vec4(0.72, 0.84, 1.0, 1.0);
uniform vec4 ground_tint : source_color = vec4(0.42, 0.36, 0.30, 1.0);

void fragment() {
	vec4 c = albedo;
	if (has_tex) {
		c *= texture(albedo_tex, UV);
	}
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 col = mix(vec3(lum), c.rgb, saturation);
	// steel: low-saturation, mid-to-bright surfaces (armour, blades, helmets)
	float mx = max(col.r, max(col.g, col.b));
	float mn = min(col.r, min(col.g, col.b));
	float sat = (mx - mn) / max(mx, 0.001);
	float metal = (1.0 - smoothstep(0.08, 0.22, sat)) * smoothstep(0.18, 0.4, lum) * metal_amount;
	// sky above, bounce from the ground below
	vec3 nw = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float up = nw.y * 0.5 + 0.5;
	col *= mix(vec3(0.84, 0.85, 0.92), vec3(1.0), up);
	// steel is lit mostly by blue sky: warm it slightly so it stays silver, not plastic blue
	col *= mix(vec3(1.0), vec3(1.02, 1.0, 0.97), metal);
	ALBEDO = col;
	METALLIC = metal * 0.15;
	ROUGHNESS = mix(0.85, 0.4, metal);
	SPECULAR = 0.0;
	// polished metal: a crisp sky-over-ground reflection band, like chrome in toon form
	vec3 rw = reflect(-(INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, nw);
	float horizon = smoothstep(-0.05, 0.12, rw.y);
	vec3 env = mix(ground_tint.rgb * 0.55, sky_tint.rgb, horizon);
	env += vec3(1.0) * smoothstep(0.55, 0.62, rw.y) * smoothstep(0.85, 0.7, rw.y) * 0.35;
	float fres = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = smoothstep(rim_width, rim_width + 0.1, fres);
	vec3 sd = normalize((VIEW_MATRIX * vec4(sun_dir, 0.0)).xyz);
	rim *= mix(0.4, 1.0, clamp(dot(NORMAL, sd) * 0.5 + 0.5, 0.0, 1.0));
	EMISSION = rim_color.rgb * rim * rim_strength + emission_add.rgb + env * col * metal * 0.12;
	// characters take a lighter share of the scene's depth fog than the scenery does
	float d = length(VERTEX);
	FOG = vec4(fog_color.rgb, clamp(1.0 - exp(-d * fog_density), 0.0, 0.85));
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float band = smoothstep(band_edge - band_soft, band_edge + band_soft, ndl);
	float att = ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) {
		// cast shadows land as a clean step too
		att = smoothstep(0.3, 0.7, ATTENUATION);
	}
	float lit = band * att;
	vec3 shade = mix(shadow_tint.rgb * shade_floor, vec3(1.0), lit);
	// soft falloff inside the lit band keeps form and stops flat-on faces clipping to white
	float form = mix(0.6, 1.0, clamp(ndl, 0.0, 1.0));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * shade * form * light_gain * (LIGHT_IS_DIRECTIONAL ? 1.0 : att);
	vec3 h = normalize(LIGHT + VIEW);
	// metal (low roughness) gets a bigger, brighter toon glint
	float shiny = 1.0 - smoothstep(0.32, 0.85, ROUGHNESS);
	float edge = mix(0.95, 0.86, shiny);
	float spec = smoothstep(edge, edge + 0.025, dot(NORMAL, h)) * lit;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * spec * spec_strength * (1.0 + shiny * 3.0);
}
