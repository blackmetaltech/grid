// GRID LOOK2 terrain: six splat-mapped CC0 materials (Poly Haven, docs/ASSETS.md), world-space UVs at two scales with a rotated second
// sample (no visible tile), a macro noise for large-scale colour drift, a field patchwork (plots with hedgerows) on farmland, slope rock.
// COLOR = (grass/field, forest floor, rock, sand) weights, UV2 = (mud/salt-marsh, paved/town) weights, written per vertex from the engine's tile kinds.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D field_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D macro_noise : filter_linear_mipmap, repeat_enable;
uniform float tile_m = 22.0;
uniform float night = 0.0;
uniform vec3 grass_tint = vec3(1.0);
uniform vec3 grass_hue = vec3(1.0);   // 1128c r3: the CC0 grass is yellow-olive (hue 47 deg); the province pulls it to a fresh green
uniform vec3 warm_drift = vec3(1.10, 1.04, 0.92);   // the macro colour drift's dry end (the province keeps it nearer to neutral: olive at noon)
uniform vec3 crop_hue = vec3(1.0);    // multiplies the pasture and green-crop colours (the province: greener)
uniform vec3 wheat_c = vec3(0.60, 0.51, 0.28);      // ripe grain and stubble (the province: a paler wheat)
uniform vec3 stubble_c = vec3(0.52, 0.47, 0.33);
uniform vec3 sand_tint = vec3(1.0);   // 1.18: the bay's beach is pale coral sand, not the province's grey shore
uniform float fields = 1.0;    // 1.18: the island bay has no farm plots (0)
uniform float wet_top = 2.2;   // 1.18: height (m) where wet sand ends; the bay's beach sits at 1 m
uniform float clouds = 1.0;   // 1.17: cloud shadows drift over the land by day (0 turns them off)
uniform float cloud_scale = 1.0;   // 1.18: the bay is 400 m across, so its clouds are drawn at a tenth of the province's size
float cloud_shade(vec2 xz) {   // a soft shadow from slow clouds: two octaves of the macro noise, drifting west to east at about 9 m/s
	xz /= cloud_scale;
	float c = texture(macro_noise, xz / 7000.0 + TIME * vec2(0.0013, 0.0004)).r * 0.65 + texture(macro_noise, xz / 2600.0 + TIME * vec2(0.0031, 0.0011)).r * 0.35;
	return 1.0 - 0.34 * smoothstep(0.52, 0.7, c) * (1.0 - night) * clouds;
}
uniform float isle = 0.0;     // 1 = the island: coral sand with wind ripples and a wrack line, no scan of a beach laid out in tiles
uniform float alp_s = 1.0;     // the far ranges: their height times this is what the treeline and the snow line read
uniform float alpine = 0.0;   // 1 = a mountain valley: the far slopes carry forest, bare rock over the treeline, snow on the heights
uniform bool cheap = false;   // low tier: one sample per kind, no field plots, no normal maps   // the generated province: greener farmland

varying vec3 wpos;
varying vec3 wnrm;
varying vec2 w2;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	w2 = UV2;
}

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// two samples at different scales and rotations, blended by a macro noise: kills the grid of repeats
// detail fades with distance (the owner saw grain: a 22 m tile seen from kilometres is noise): near = two rotated samples,
// mid = an 8x larger tiling, far = the texture's mean colour (its last mip), so the land reads as colour, not sparkle
vec3 tex2f(sampler2D t, vec2 p, float m, float g_mid, float g_far) {
	vec2 q = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * p * 0.37 + vec2(0.31, 0.17);
	vec3 nearc = mix(texture(t, p).rgb, texture(t, q).rgb, 0.35 + 0.3 * m);
	vec3 midc = texture(t, q * 0.125).rgb;
	vec3 farc = textureLod(t, p, 10.0).rgb;
	return mix(mix(nearc, midc, g_mid), farc, g_far);
}
vec3 nrm2(sampler2D t, vec2 p) { return texture(t, p).rgb; }

uniform sampler2D gravel_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;   // CC0 pass: ambientCG Gravel023 for the substation yards
uniform sampler2D gravel_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool real_gravel = false;
uniform float yard_gravel = 0.0;   // 1128c: 1 = paved areas are a gravel substation yard (crushed stone, tyre tracks, damp patches)
// paved ground: town gardens (dark green-grey) or a gravel yard: rock texture desaturated to stone grey, a fine speckle, wheel tracks
vec3 yard(vec2 xz, vec2 p, float m, float m2, float g_mid, float g_far) {
	vec3 town = mix(vec3(0.22, 0.27, 0.16), vec3(0.33, 0.32, 0.29), m2 * 0.6);
	if (yard_gravel < 0.5) return town;
	if (real_gravel) {
		vec3 gr = tex2f(gravel_a, p * 4.0, m, g_mid, g_far);
		float sp2 = h21(floor(xz * 3.0));
		vec3 gg = gr * vec3(0.40, 0.395, 0.385) * (0.85 + 0.3 * sp2);
		gg *= 1.0 - 0.25 * smoothstep(0.55, 0.75, texture(macro_noise, xz / 30.0).r);
		return gg;
	}
	vec3 r = tex2f(rock_a, p * 2.4, m, g_mid, g_far);
	float l = dot(r, vec3(0.333));
	float sp = h21(floor(xz * 9.0));
	vec3 g = vec3(0.30, 0.298, 0.29) * (0.65 + 0.7 * l) * (0.8 + 0.4 * sp);
	float damp = smoothstep(0.55, 0.75, texture(macro_noise, xz / 30.0).r);
	g *= 1.0 - 0.25 * damp;
	return g;
}
// A cliff in the world's own axes (the ground's map from above smears on a wall): slabs and beds, damp streaks, moss on the ledges.
vec3 cliff(vec3 w, vec3 nr, float vd) {
	vec3 b = pow(abs(nr), vec3(3.0)); b /= b.x + b.y + b.z;
	vec3 r = texture(rock_a, w.zy * 0.10).rgb * b.x + texture(rock_a, w.xz * 0.10).rgb * b.y + texture(rock_a, w.xy * 0.10).rgb * b.z;
	vec3 r2 = texture(rock_a, w.zy * 0.43).rgb * b.x + texture(rock_a, w.xz * 0.43).rgb * b.y + texture(rock_a, w.xy * 0.43).rgb * b.z;
	float l = dot(r * 0.55 + r2 * 0.45, vec3(0.333)) * 2.3;
	float bed = texture(macro_noise, vec2(w.y * 0.045 + dot(w.xz, vec2(0.004, 0.003)), dot(w.xz, vec2(0.0021)))).r; float streak = texture(macro_noise, vec2((w.x + w.z) * 0.03, w.y * 0.004)).r;
	vec3 c = mix(vec3(0.23, 0.225, 0.215), vec3(0.42, 0.40, 0.37), smoothstep(0.35, 0.65, bed)) * (0.35 + 0.75 * l) * mix(0.62, 1.08, smoothstep(0.38, 0.60, streak));
	float mo = smoothstep(0.55, 0.85, nr.y + (l - 0.8) * 0.3 + (streak - 0.5) * 0.4);
	return mix(c, vec3(0.13, 0.165, 0.06) * (0.6 + 0.6 * l), mo * 0.8);
}
// The floor of a conifer wood: moss and needles, dark, not the scan's straw colour.
vec3 moss_floor(vec3 t, vec3 w) { float n = texture(macro_noise, w.xz / 33.0).r * 0.6 + texture(macro_noise, w.xz / 7.0).r * 0.4; return mix(vec3(0.062, 0.098, 0.030), vec3(0.120, 0.112, 0.058), smoothstep(0.42, 0.62, n)) * (0.45 + 2.2 * dot(t, vec3(0.333))); }
// Coral sand: pale, a little warmer in drifts, fine wind ripples up close, shell and weed grit, damp and darker at the water.
vec3 coral(vec3 w, float vd) {
	float a = texture(macro_noise, w.xz / 95.0).r, b = texture(macro_noise, w.xz / 23.0 + 0.4).r, c = texture(macro_noise, w.xz / 3.1).r;
	vec2 r = w.xz + (vec2(a, b) - 0.5) * 9.0; float rp = sin(dot(r, vec2(2.6, 1.5)) + c * 5.0) * (1.0 - smoothstep(25.0, 110.0, vd)) * smoothstep(0.35, 0.6, b);
	vec3 s = mix(vec3(0.60, 0.51, 0.375), vec3(0.76, 0.68, 0.535), smoothstep(0.35, 0.65, a * 0.6 + b * 0.4)) * (0.93 + 0.14 * c + 0.05 * rp);
	float grit = step(0.93, h21(floor(w.xz * 9.0))) * (1.0 - smoothstep(20.0, 80.0, vd)); s *= 1.0 - 0.30 * grit;
	float wr = (1.0 - smoothstep(0.0, 0.10, abs(w.y - 0.95 - (b - 0.5) * 0.7))) * smoothstep(0.45, 0.6, c); return mix(s, vec3(0.27, 0.22, 0.13), wr * 0.55);
}
// River shingle: grey stones of many sizes with dark gaps, silt between them.
vec3 shingle(vec3 w, float vd) {
	vec3 c = vec3(0.0); float cov = 0.0; float px = length(fwidth(w.xz));
	for (int k = 0; k < 3; k++) {
		float sc = k == 0 ? 1.7 : (k == 1 ? 4.3 : 9.7); vec2 q = w.xz * sc + float(k) * 7.3; vec2 ip = floor(q), f = fract(q); float d1 = 9.0; float id = 0.0; vec2 dv = vec2(0.0);
		for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = vec2(float(i), float(j)); vec2 h = vec2(h21(ip + g), h21(ip + g + 31.7)); vec2 r = g + 0.15 + 0.7 * h - f; float d = dot(r, r) * (0.8 + 0.9 * h.x); if (d < d1) { d1 = d; id = h.y; dv = r; } }
		float st = (1.0 - smoothstep(0.10, 0.17, d1)) * step(0.25 + 0.15 * float(2 - k), id + 0.15) * (1.0 - cov);
		float lit = 0.62 + 0.5 * (1.0 - smoothstep(0.0, 0.16, d1)) - dv.x * 0.35 - dv.y * 0.2;
		c += st * mix(vec3(0.20, 0.205, 0.21), vec3(0.46, 0.44, 0.41), fract(id * 7.7)) * lit; cov += st;
	}
	c += (1.0 - cov) * vec3(0.135, 0.125, 0.105);
	return mix(c, vec3(0.245, 0.24, 0.23), smoothstep(0.10, 0.5, px));
}
// The slopes the tree cards do not reach: a canopy drawn by noise (dark gaps, lit crowns), then scree and rock, then snow lying where it is not too steep.
vec4 alps(vec3 w, float slope, float vd) {
	float n1 = texture(macro_noise, w.xz / 900.0).r, n2 = texture(macro_noise, w.xz / 210.0 + 0.3).r, n3 = texture(macro_noise, w.xz / 46.0).r;
	float crowns = mix(0.5, n3, exp(-vd / 3500.0));
	vec3 wood = mix(vec3(0.028, 0.050, 0.030), vec3(0.085, 0.120, 0.055), smoothstep(0.35, 0.65, crowns * 0.7 + n2 * 0.3));
	vec3 alp = mix(mix(vec3(0.095, 0.145, 0.045), vec3(0.165, 0.185, 0.075), n2), mix(vec3(0.15, 0.16, 0.075), vec3(0.23, 0.21, 0.11), n2), smoothstep(120.0, 420.0, w.y));
	float gully = texture(macro_noise, vec2(w.x + w.z, w.y * 0.35) / 260.0).r;
	vec3 rock = mix(vec3(0.17, 0.165, 0.165), vec3(0.36, 0.345, 0.33), gully * 0.6 + n3 * 0.4);
	float tl = w.y * alp_s + (n2 - 0.5) * 260.0 + (n1 - 0.5) * 160.0;
	vec3 c = mix(wood, alp, smoothstep(360.0, 470.0, tl));
	c = mix(c, alp, smoothstep(0.56, 0.66, n2 * 0.6 + n1 * 0.4) * 0.55 * (1.0 - smoothstep(330.0, 460.0, tl)));   // clearings
	c = mix(c, rock, max(smoothstep(480.0, 720.0, tl), smoothstep(0.24, 0.44, slope) * 0.85));
	float sn = smoothstep(820.0, 1050.0, tl) * (1.0 - smoothstep(0.30, 0.55, slope + (gully - 0.5) * 0.25));
	c = mix(c, vec3(0.80, 0.84, 0.90), sn);
	return vec4(c, smoothstep(380.0, 760.0, vd));
}
void fragment() {
	float vd = length(VERTEX);
	float g_mid = smoothstep(250.0, 1400.0, vd) * 0.7; float g_far = smoothstep(1800.0, 6000.0, vd);
	vec2 p = wpos.xz / tile_m;
	float m1 = texture(macro_noise, wpos.xz / 1900.0).r;
	float m2 = texture(macro_noise, wpos.xz / 420.0 + vec2(0.37, 0.71)).r;
	float m = m1 * 0.7 + m2 * 0.3;
	vec4 w = COLOR;
	float mud = w2.x, paved = w2.y;
	// slope: steep ground shows rock whatever the map says
	float slope = 1.0 - clamp(wnrm.y, 0.0, 1.0);
	float rk = smoothstep(0.22, 0.42, slope);
	w.b = max(w.b, rk);
	// break the splat edges with noise so kinds do not meet on straight tile lines
	float jit = (m2 - 0.5) * 0.5;
	w = max(w + vec4(jit, -jit, 0.0, 0.0) * 0.6, vec4(0.0));
	float sum = w.r + w.g + w.b + w.a + mud + paved + 1e-4;
	w /= sum; mud /= sum; paved /= sum;

	if (cheap) {
		// phones and small GPUs: one noise fetch gives the drift, the scans give only light and dark and fade out before their tiles can show
		float far_k = smoothstep(60.0, 420.0, vd); float gl = mix(dot(texture(grass_a, p).rgb, vec3(0.30, 0.55, 0.15)), 0.30, far_k);
		vec3 cg;
		if (alpine > 0.5 || isle > 0.5) cg = mix(vec3(0.092, 0.158, 0.042), vec3(0.158, 0.180, 0.064), smoothstep(0.42, 0.66, m2)) * (0.42 + 2.3 * gl);
		else {   // the province: strips of field, tinted by a hash, without rows or hedges
			vec2 fq = mat2(vec2(0.88, -0.47), vec2(0.47, 0.88)) * wpos.xz / vec2(150.0, 330.0); fq.y += h21(vec2(floor(fq.x), 3.0)); vec2 fc = floor(fq), ff = fract(fq); float cr = h21(fc);
			cg = cr < 0.55 ? mix(vec3(0.13, 0.22, 0.06), vec3(0.20, 0.27, 0.09), cr * 1.8) : (cr < 0.75 ? wheat_c * 0.62 : (cr < 0.87 ? vec3(0.19, 0.145, 0.10) : stubble_c * 0.62));
			float he = min(min(ff.x, 1.0 - ff.x) * 150.0, min(ff.y, 1.0 - ff.y) * 330.0); cg = mix(vec3(0.09, 0.135, 0.045), cg, smoothstep(2.0, 6.0, he)); cg = mix(vec3(0.12, 0.19, 0.06), cg, 0.75 * fields) * (0.55 + 2.6 * gl);
		}
		vec3 cc = cg * w.r + mix(vec3(0.062, 0.098, 0.030), vec3(0.120, 0.112, 0.058), m2) * (0.6 + 1.3 * gl) * w.g + mix(texture(rock_a, p * 0.6).rgb, vec3(0.30, 0.29, 0.27), far_k * 0.6) * w.b
			+ (isle > 0.5 ? mix(vec3(0.60, 0.51, 0.375), vec3(0.76, 0.68, 0.535), m2) : (alpine > 0.5 ? vec3(0.245, 0.24, 0.23) * (0.6 + 2.0 * gl) : texture(sand_a, p * 1.5).rgb * sand_tint)) * w.a + texture(mud_a, p).rgb * mud + vec3(0.26, 0.29, 0.20) * paved;
		cc *= mix(vec3(0.90, 0.94, 0.86), vec3(1.04, 1.03, 0.95), m1);
		if (alpine > 0.5) { vec4 al = alps(wpos, slope, vd); cc = mix(cc, al.rgb, al.a); }
		if (isle < 0.5) cc *= 1.5; else cc *= mix(1.45, 1.0, w.a);   // the small renderer has less fill light
		ALBEDO = cc * mix(0.62, 1.0, smoothstep(0.2, wet_top, wpos.y)) * cloud_shade(wpos.xz); ROUGHNESS = 0.92; SPECULAR = 0.25;
	} else {
	// 11-28b (audit: the Voronoi plots read as the old low-poly map): farmland as rectangular strip fields, the way a field system looks
	// from the air. Each ~0.7 km block (warped edges) has one heading; inside it, staggered rectangles 75-150 m wide and 260-420 m long,
	// tramlines every 24 m and crop rows along the long side, grass headlands and broken hedges at every edge.
	vec2 bq = wpos.xz / 720.0 + 0.05 * vec2(sin(wpos.z / 900.0), cos(wpos.x / 1100.0));   // a slight wobble: curved block edges read as ring roads
	vec2 bc = floor(bq);
	float bang = (h21(bc * 1.7 + 4.0) - 0.5) * 1.6 + step(0.5, h21(bc)) * 1.5708;
	mat2 R = mat2(vec2(cos(bang), -sin(bang)), vec2(sin(bang), cos(bang)));
	vec2 r = R * wpos.xz;
	float colw = mix(110.0, 170.0, h21(bc + 2.0));   // each block its own field width
	float ci = floor(r.x / colw);
	float rowl = 260.0 + 160.0 * h21(vec2(ci, bc.x * 3.0 + bc.y));
	float ry = r.y + h21(vec2(ci, 9.0)) * rowl;
	float ri = floor(ry / rowl);
	vec2 cell = vec2(ci, ri) + bc * 131.0;
	float fx = fract(r.x / colw);
	if (h21(cell + 5.0) < 0.45) { cell.x += step(0.5, fx) * 0.5; fx = fract(fx * 2.0); colw *= 0.5; }   // some fields split in two strips
	float fy = fract(ry / rowl);
	vec2 bf = fract(bq);
	float edge = min(min(min(fx, 1.0 - fx) * colw, min(fy, 1.0 - fy) * rowl), min(min(bf.x, 1.0 - bf.x), min(bf.y, 1.0 - bf.y)) * 720.0);   // metres to the nearest field edge
	float crop = h21(cell * 1.31);
	float px = max(fwidth(r.x), 1e-3);                       // metres per pixel across the rows
	float tram_d = abs(fract(r.x / 24.0 + 0.5) - 0.5) * 24.0;  // metres to the nearest tramline
	float tram = clamp((0.9 - tram_d) / px + 0.5, 0.0, 1.0) * min(1.0, 1.8 / px) * (1.0 - smoothstep(1500.0, 4500.0, vd));
	float rows = (0.5 + 0.5 * sin(r.x * 6.2832 / 2.5)) * (1.0 - smoothstep(0.25, 1.0, px));   // crop rows, only where a pixel is smaller than a row
	vec3 g = tex2f(grass_a, p, m, g_mid, g_far) * grass_hue;
	vec3 plot = g;
	float lum = dot(g, vec3(0.33));
	// 1128c: an aerial-photo palette (the pastel creams read as a board game): deeper greens, honest soil browns, muted gold;
	// inside each field a sprayer/moisture streak along the rows and a colour drift, so a field is not one flat swatch
	vec2 rr = vec2(r.x / 9.0, ry / 140.0);
	float streak = texture(macro_noise, rr * 0.11 + cell * 0.21).r;
	float drift = texture(macro_noise, wpos.xz / 160.0 + cell * 0.13).r;
	if (crop < 0.26) plot = vec3(0.25, 0.38, 0.14) * crop_hue * (0.8 + 0.7 * lum);                                                 // pasture
	else if (crop < 0.42) plot = wheat_c * (0.75 + 0.6 * lum) * (1.0 - 0.12 * rows - 0.22 * tram);   // ripe grain
	else if (crop < 0.58) plot = mix(vec3(0.30, 0.23, 0.16), tex2f(field_a, r / 14.0, m, g_mid, g_far) * vec3(0.72, 0.58, 0.44), 0.55) * (1.0 - 0.25 * rows - 0.15 * tram);   // plough
	else if (crop < 0.86) plot = mix(vec3(0.20, 0.34, 0.11), vec3(0.30, 0.42, 0.13), h21(cell + 3.0)) * crop_hue * (0.8 + 0.7 * lum) * (1.0 - 0.14 * rows - 0.25 * tram);   // green crops
	else plot = stubble_c * (0.8 + 0.6 * lum) * (1.0 - 0.1 * rows - 0.2 * tram);                       // stubble
	plot *= 0.84 + 0.3 * streak;
	plot *= mix(vec3(0.94, 1.0, 0.94), vec3(1.05, 0.98, 0.92), drift);
	plot = mix(vec3(dot(plot, vec3(0.3, 0.55, 0.15))), plot, 0.86) * 0.74;   // 1128c (art review): the quilt was loud; a third less saturation
	float en = texture(macro_noise, wpos.xz / 55.0).r;
	plot *= 0.9 + 0.22 * texture(macro_noise, wpos.xz / 23.0 + cell * 0.37).r;
	plot = mix(g * grass_tint * 1.05, plot, smoothstep(2.0, 5.0 + 7.0 * en, edge));   // a grass headland of uneven width
	vec3 hedge_c = vec3(0.10, 0.18, 0.07) * (0.8 + lum);
	float tuft = smoothstep(0.3, 0.6, texture(macro_noise, wpos.xz / 9.0).r);
	plot = mix(plot, hedge_c, (1.0 - smoothstep(0.0, 2.6, edge)) * 0.75 * tuft);   // hedges with gaps
	vec3 grass = mix(g * grass_tint, plot, 0.85 * fields * (1.0 - 0.5 * g_far) * (1.0 - 0.7 * night));   // 11-28b: calmer at night (the quilt was loud under the moon)   // field colours calm down with distance and at night: no quilt from the air

	if (alpine > 0.5 || isle > 0.5) {   // a mountain meadow: the scan gives only its light and dark, the colour runs from lush to dry in soft patches, as the tufts that stand on it do
		float mt = texture(macro_noise, wpos.xz / 74.0).r * 0.6 + texture(macro_noise, wpos.xz / 17.0 + 0.4).r * 0.4;
		vec3 mead = mix(vec3(0.092, 0.158, 0.042), vec3(0.158, 0.180, 0.064), smoothstep(0.46, 0.72, mt)) * (0.42 + 2.3 * dot(g / grass_hue, vec3(0.30, 0.55, 0.15)));
		grass = mix(mead, grass, 0.65 * fields * smoothstep(120.0, 420.0, vd));
	}
	vec3 col = grass * w.r
		+ (alpine > 0.5 || isle > 0.5 ? moss_floor(tex2f(forest_a, p * 1.3, m, g_mid, g_far), wpos) : tex2f(forest_a, p * 1.3, m, g_mid, g_far) * vec3(0.55, 0.62, 0.45)) * w.g
		+ (alpine > 0.5 ? cliff(wpos, wnrm, vd) : tex2f(rock_a, p * 0.6, m, g_mid, g_far)) * w.b
		+ (alpine > 0.5 ? shingle(wpos, vd) : isle > 0.5 ? coral(wpos, vd) : tex2f(sand_a, p * 1.5, m, g_mid, g_far) * sand_tint) * w.a
		+ tex2f(mud_a, p, m, g_mid, g_far) * vec3(0.85, 0.9, 0.8) * mud
		+ yard(wpos.xz, p, m, m2, g_mid, g_far) * paved;   // gardens and yards between the houses: a town reads darker than the fields around it, not as a pale disc
	// macro colour drift: some hillsides drier, some lusher
	col *= mix(vec3(0.86, 0.92, 0.80), warm_drift, m1);
	if (alpine > 0.5) { vec4 al = alps(wpos, slope, vd); col = mix(col, al.rgb, al.a * (1.0 - paved)); }
	// wet sand / mud darkens near the waterline
	col *= mix(0.62, 1.0, smoothstep(0.2, wet_top, wpos.y));

	vec3 pn = real_gravel && yard_gravel > 0.5 ? nrm2(gravel_n, p * 4.0) : nrm2(grass_n, p);
	vec3 n = nrm2(grass_n, p) * w.r + pn * paved + nrm2(forest_n, p * 1.3) * (w.g + mud) + nrm2(rock_n, p * 0.6) * w.b + nrm2(sand_n, p * 1.5) * w.a;
	if (isle > 0.5) n = mix(n, vec3(0.5, 0.5, 1.0), 0.75 * w.a);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.9 * (1.0 - smoothstep(150.0, 1500.0, vd));   // normal detail only up close: no specular sparkle far away
	col *= mix(vec3(1.0), vec3(0.80, 0.96, 1.06), smoothstep(0.3, 0.9, night));   // 11-29 class 1: the yellow-olive grass read as khaki under the moon; cooler at night
	ALBEDO = col * cloud_shade(wpos.xz);
	ROUGHNESS = max(mix(0.95, 0.75, w.b) * mix(1.0, 0.5, mud), mix(0.0, 0.97, smoothstep(300.0, 2500.0, vd)));
	SPECULAR = 0.3;
	}
}
