// GRID 11-29: the Kenney City Kit (Industrial) buildings (CC0, docs/ASSETS.md) in the house style of the CC0 suburban kit.
// The file's colormap stays the albedo, but its purple-grey toy palette is pulled toward neutral concrete and steel (the orange trim keeps
// some colour), a world-space concrete grain breaks the flat walls up close, and the blue glass is a window: lit warm at night while the
// site has supply (`lit`, set by the stage from the engine), dark glass when it has none. Night is set by Look3D.grade.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float night = 0.0;
uniform float lit = 1.0;                      // 0 dead site .. 1 supplied
uniform vec3 lamp : source_color = vec3(1.0, 0.74, 0.42);
uniform vec3 wall_tint : source_color = vec3(0.86, 0.84, 0.80);

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec3 c = texture(alb, UV).rgb;
	float lum = dot(c, vec3(0.3, 0.55, 0.15));
	bool glass = (c.b - c.r) > 0.15 && (c.g - c.r) > 0.06 && c.b > 0.6;   // light blue glass; the pale lavender walls and tanks have g close to r
	bool warm = c.r > 0.75 && c.r - c.b > 0.35;   // the orange bands and doors
	vec3 aw = abs(wn);
	vec2 tuv = aw.y > 0.6 ? wp.xz : (aw.x > aw.z ? wp.zy : wp.xy);
	float g = texture(grain, tuv / 4.0).r;
	if (glass) {
		float pid = h21(floor(tuv / 3.0) + floor(wn.xz * 2.0) * 17.0);
		float on = step(0.3, pid) * lit;
		ALBEDO = vec3(0.05, 0.06, 0.075); ROUGHNESS = 0.15; SPECULAR = 0.6;
		EMISSION = lamp * on * (0.15 + 2.6 * smoothstep(0.2, 0.8, night)) * (0.8 + 0.4 * pid);
	} else {
		vec3 n = vec3(lum);
		vec3 base = warm ? mix(n, c, 0.55) * vec3(1.0, 0.92, 0.85) : mix(n, c, 0.12) * wall_tint;
		base *= 0.78 + 0.44 * g;
		if (aw.y > 0.6 && lum < 0.35) base *= 0.85;   // dark roofs: a touch darker so the hall shape reads from above
		ALBEDO = base * (1.0 - 0.35 * (1.0 - lit) * night);
		ROUGHNESS = 0.85; SPECULAR = 0.25;
		EMISSION = ALBEDO * 0.05 * night;   // moon and sky fill: the dark side of a hall is dim, not black
	}
}
