// GRID 11-28b: weathered poured concrete for cooling towers and chimneys. Vertex colour carries the foot-to-lip grade
// (Province3D's lathe); on top: horizontal pour lifts every 1.5 m, vertical rain streaks, a soot band under the lip and a
// sky-facing sheen kept low so it never reads as porcelain. World space, so any mesh works.
shader_type spatial;
render_mode diffuse_burley, cull_disabled;

uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform float top_y = 115.0;      // local height of the lip (soot band below it)
uniform float y_off = 0.0;          // a mesh centred on its middle (the chimney's cylinder) passes half its height, so heights count from the foot
uniform float inlet_h = 9.0;        // the cooling tower's air inlet ring; 0 on a chimney (it had the diagonal columns over its whole lower half)
uniform vec3 tint : source_color = vec3(1.0);

varying vec3 wp;
varying vec3 lp;
varying vec3 wn;
uniform float night = 0.0;                     // 0 day .. 1 night (Province3D sets it with the clock)
uniform float night_fill = 0.13;               // Q02/B09: a faint moon and site-light fill, so the form of a tower, a chimney or a hall reads at night instead of a black cut-out
uniform vec3 moon_dir = vec3(-0.45, 0.40, -0.80);
vec3 night_light(vec3 c, vec3 nw) {
	float k = 0.30 + 1.0 * max(dot(nw, normalize(moon_dir)), 0.0) + 0.30 * max(nw.y, 0.0) + 0.10 * max(-nw.y, 0.0);
	return c * night * night_fill * k;
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lp = VERTEX;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float ly = lp.y + y_off;
	float near = 1.0 - smoothstep(200.0, 2500.0, length(VERTEX));
	float ang = atan(lp.z, lp.x);
	float u = ang * 30.0;                                   // ~ metres round a 30 m radius
	float streak = texture(grime, vec2(u / 11.0, ly / 90.0)).r;
	float lift = smoothstep(0.85, 1.0, fract(ly / 1.5)) * near;
	float soot = smoothstep(top_y - 14.0, top_y, ly);
	float blot = texture(grime, vec2(u / 37.0, ly / 23.0) + 0.3).r;
	vec3 c = COLOR.rgb * tint * 0.86 * (0.66 + 0.5 * streak) * (0.88 + 0.2 * blot);
	c *= 1.0 - 0.10 * lift;
	c = mix(c, c * 0.45, soot * 0.7);
	// 1128c (art review: smooth plastic towers): rain streaks in vertical runs, pour lifts at every distance, the open foot
	float run = fract(sin(floor(u / 1.4) * 91.7) * 4375.5);
	float rain = smoothstep(0.55, 1.0, run) * (0.6 + 0.4 * texture(grime, vec2(u / 3.0, ly / 40.0)).r) * smoothstep(top_y, top_y * 0.3, ly);
	c *= 1.0 - 0.28 * rain;
	c *= 1.0 - 0.06 * smoothstep(0.9, 1.0, fract(ly / 1.5));
	if (ly < inlet_h) {   // the air inlet: a dark ring behind diagonal columns
		// 11-29 (art review: the foot read as white teeth on black): soft-edged columns a shade darker than the shell, the inside a dim grey (the far wall and the steam, not a void)
		float d1 = abs(fract(u / 4.0 + ly / 9.0 * 0.5) - 0.5); float d2 = abs(fract(u / 4.0 - ly / 9.0 * 0.5) - 0.5);
		float aa = max(fwidth(u / 4.0), 0.01);
		float col = max(1.0 - smoothstep(0.09 - aa, 0.09 + aa, d1), 1.0 - smoothstep(0.09 - aa, 0.09 + aa, d2));
		c = mix(c * 0.22 + vec3(0.02), c * 0.62, col);
	}
	c *= 0.85;
	ALBEDO = c;
	EMISSION = night_light(c, wn);
	ROUGHNESS = 0.95; SPECULAR = 0.12;
}
