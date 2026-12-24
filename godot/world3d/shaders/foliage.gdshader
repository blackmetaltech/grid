// Leaf and needle cards (trees, shrubs, ferns, grass). The normals come from the crown's volume (tools/forge/trees.py) and are never flipped on
// the back of a card, so light rolls over the tree as one body; a wrap term and a warm translucency light the rim against a low sun.
// COLOR = baked shade of the card (inside the crown is darker) x the instance's hue. Wind bends the tree and flutters the boughs.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D leaf : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint = vec3(1.0);
uniform vec3 glow = vec3(0.34, 0.42, 0.12);   // light through the leaves
uniform float sway = 1.0;
uniform float cut = 0.42;
uniform float night = 0.0;
uniform float tall = 20.0;     // the model's height: how far up the bend has grown
uniform float fade_d = 0.0;    // > 0: small cover sinks into the ground between 0.7 and 1.0 of this distance, so a meadow has no edge
varying vec3 vn;
varying float hue;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	if (fade_d > 0.0) { float d = distance(o, (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz); VERTEX *= 1.0 - smoothstep(fade_d * (0.55 + 0.3 * fract(o.x * 1.37 + o.z * 2.11)), fade_d, d); }
	float ph = o.x * 0.05 + o.z * 0.07;
	float k = clamp(VERTEX.y / tall, 0.0, 1.0);
	float gust = 0.6 + 0.4 * sin(TIME * 0.31 + ph * 0.6);
	vec2 b = vec2(sin(TIME * 0.9 + ph), cos(TIME * 0.7 + ph * 1.3)) * k * k * 0.012 * tall * gust * sway;
	float f = sin(TIME * 2.7 + VERTEX.x * 1.9 + VERTEX.z * 2.3 + ph) * 0.0022 * tall * UV.y * gust * sway;
	VERTEX.xz += b; VERTEX.y += f;
	vn = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	hue = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453);
}
void fragment() {
	vec4 t = texture(leaf, UV);
	// far off, a mip averages the gaps away and the crown thins out: hold the coverage
	vec2 tx = UV * vec2(textureSize(leaf, 0)); float mip = max(0.0, 0.5 * log2(max(dot(dFdx(tx), dFdx(tx)), dot(dFdy(tx), dFdy(tx)))));
	ALPHA = clamp(t.a * (1.0 + mip * 0.28), 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = cut;
	ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = tx;
	vec3 h = mix(vec3(0.90, 1.0, 0.94), vec3(1.12, 1.03, 0.86), hue);
	ALBEDO = t.rgb * tint * COLOR.rgb * h;
	NORMAL = normalize(vn);
	ROUGHNESS = 0.9;
	BACKLIGHT = t.rgb * glow * COLOR.rgb * 1.6 * (1.0 - 0.8 * night);
	AO = clamp(dot(COLOR.rgb, vec3(0.4)) + 0.25, 0.35, 1.0); AO_LIGHT_AFFECT = 0.25;
}
