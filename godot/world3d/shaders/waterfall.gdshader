// The falls: a sheet that breaks into strands and turns white with air as it drops. UV.x 0..1 across, UV.y 0 at the lip, 1 in the pool.
// Three layers of streaks at different speeds, torn edges, dark gaps where the rock shows, and a boil of foam at the foot.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
uniform sampler2D streaks : filter_linear_mipmap, repeat_enable;
uniform vec3 water : source_color = vec3(0.90, 0.95, 0.98);
uniform vec3 deep : source_color = vec3(0.30, 0.44, 0.48);
uniform float speed = 0.9;
uniform float night = 0.0;
void vertex() { float k = UV.y; VERTEX += NORMAL * (sin(UV.x * 19.0 + TIME * 3.0) * 0.10 + sin(UV.x * 41.0 - TIME * 5.0 + k * 9.0) * 0.06) * k; }
void fragment() {
	float v = UV.y; float fall = v * v * 0.75 + v * 0.25;
	float bend = (texture(streaks, vec2(UV.x * 0.8, fall * 0.4 - TIME * speed * 0.25)).r - 0.5) * 0.10 * v;
	float x = UV.x + bend;
	float a = texture(streaks, vec2(x * 5.0, fall * 0.55 - TIME * speed * 0.55)).r;
	float b = texture(streaks, vec2(x * 13.0 + 0.37, fall * 0.9 - TIME * speed * 0.8)).r;
	float c = texture(streaks, vec2(x * 29.0 + 0.71, fall * 1.7 - TIME * speed * 1.1)).r;
	float s = a * 0.45 + b * 0.35 + c * 0.20;
	float air = smoothstep(0.0, 0.35, v);                                    // glassy at the lip, white below
	float strand = smoothstep(0.34, 0.62, s);
	float side = min(UV.x, 1.0 - UV.x); float edge = smoothstep(0.02, 0.16, side + (b - 0.5) * 0.16);
	float foam = smoothstep(0.86, 1.0, v + (c - 0.5) * 0.12);
	vec3 col = mix(deep, water, clamp(air * (0.35 + 0.75 * strand) + foam, 0.0, 1.0));
	ALBEDO = col * (0.72 + 0.42 * s);
	ROUGHNESS = mix(0.12, 0.7, air); SPECULAR = mix(0.6, 0.2, air);
	BACKLIGHT = vec3(0.30, 0.34, 0.36) * air;
	EMISSION = col * 0.10 * night;
	ALPHA = clamp(edge * mix(0.72, 0.42 + 0.62 * strand, air) + foam * 0.4 * edge, 0.0, 0.98);
}
