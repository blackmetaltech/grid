// Boulders and outcrops: the CC0 rock scan in the world's own axes (no stretched seams), greyed to slate with bedding streaks, moss on the
// upper faces, and a dark wet band at the waterline.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 stone : source_color = vec3(0.60, 0.61, 0.60);
uniform float moss = 0.8;
uniform float water_y = -1000.0;
uniform float night = 0.0;
varying vec3 wp; varying vec3 wn; varying float hue;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); vec3 o = MODEL_MATRIX[3].xyz; hue = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 tri(sampler2D t, vec3 p, vec3 b) { return texture(t, p.zy).rgb * b.x + texture(t, p.xz).rgb * b.y + texture(t, p.xy).rgb * b.z; }
void fragment() {
	vec3 b = pow(abs(normalize(wn)), vec3(4.0)); b /= b.x + b.y + b.z;
	vec3 r = tri(rock_a, wp * 0.33, b); vec3 r2 = tri(rock_a, wp * 1.3 + 0.37, b);
	float l = dot(r * 0.6 + r2 * 0.4, vec3(0.333)) * 2.3;
	float bed = texture(noise, vec2(dot(wp, vec3(0.05, 0.9, 0.12)) * 0.6, dot(wp.xz, vec2(0.05)))).r;
	vec3 c = stone * mix(vec3(0.92, 0.95, 1.0), vec3(1.10, 1.0, 0.86), hue) * (0.38 + 0.62 * l) * (0.78 + 0.44 * bed);
	float mn = texture(noise, wp.xz * 0.21 + wp.y * 0.13).r;
	float up = smoothstep(0.45, 0.85, normalize(wn).y + (mn - 0.5) * 0.7 + (l - 0.8) * 0.15) * moss * step(water_y + 0.5, wp.y + mn);
	c = mix(c, tri(moss_a, wp * 0.6, b) * vec3(0.66, 0.82, 0.42), up * 0.85);
	float wet = 1.0 - smoothstep(water_y + 0.05, water_y + 0.55 + 0.3 * mn, wp.y);
	ALBEDO = c * COLOR.rgb * mix(1.0, 0.42, wet) * mix(vec3(1.0), vec3(0.88, 0.96, 1.05), night);
	vec3 n = tri(rock_n, wp * 0.33, b) * 2.0 - 1.0; vec3 vnm = normalize(NORMAL + (VIEW_MATRIX * vec4(n.x, 0.0, n.y, 0.0)).xyz * 0.55 * (1.0 - up * 0.6)); NORMAL = vnm;
	ROUGHNESS = mix(mix(0.82, 0.95, up), 0.22, wet); SPECULAR = mix(0.3, 0.55, wet); AO = COLOR.r;
}
