// GRID LOOK2 sky: gradient by time of day (colours set from GDScript), sun disc and glow from the directional light, a moon, stars at night,
// a thin drifting cloud layer. Cheap, no textures beyond one noise.
shader_type sky;
render_mode use_debanding;

uniform vec3 zenith : source_color = vec3(0.2, 0.4, 0.75);
uniform vec3 horizon : source_color = vec3(0.7, 0.8, 0.9);
uniform vec3 ground : source_color = vec3(0.15, 0.16, 0.18);
uniform vec3 sun_glow : source_color = vec3(1.0, 0.6, 0.3);
uniform float night = 0.0;
uniform float dusk = 0.0;
uniform float cloud_cover = 0.45;
uniform vec3 cloud_lit : source_color = vec3(1.0, 0.85, 0.7);
uniform vec3 cloud_dark : source_color = vec3(0.3, 0.32, 0.4);
uniform vec3 moon_dir = vec3(0.3, 0.5, -0.8);
uniform sampler2D pano : filter_linear_mipmap, repeat_enable;   // CC0 pass: Poly Haven Kloppenheim 02 (Pure Sky), a night sky with its own moon and stars
uniform float pano_k = 0.0;        // 0 = the generated sky only
uniform float pano_gain = 0.35;
uniform vec2 pano_moon = vec2(0.62, 0.295);   // where the moon sits in the file: longitude and elevation (radians)
uniform sampler2D pano_day : filter_linear_mipmap, repeat_enable;   // Poly Haven Kloofendal 48d Partly Cloudy (Pure Sky): midday, its sun turned to the scene's sun
uniform float pano_day_k = 0.0;
uniform float pano_day_gain = 0.8;
uniform vec2 pano_sun = vec2(0.595, 0.838);   // the sun in the day file: longitude and elevation (radians)
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;

float h31(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, -1.0, 1.0);
	vec3 col = mix(horizon, zenith, pow(clamp(up, 0.0, 1.0), 0.45));
	if (up < 0.0) col = mix(horizon, ground, clamp(-up * 4.0, 0.0, 1.0));
	if (LIGHT0_ENABLED) {
		vec3 sd = LIGHT0_DIRECTION;
		float c = clamp(dot(d, sd), 0.0, 1.0);
		col += sun_glow * (pow(c, 6.0) * 0.45 + pow(c, 64.0) * 0.8) * (0.4 + dusk);
		col += sun_glow * pow(c, 3.0) * 0.25 * dusk * (1.0 - clamp(up * 2.5, 0.0, 1.0));
		if (c > 0.99965 && up > -0.02) col += LIGHT0_COLOR * 3.0 * (1.0 - night);
	}
	// the night panorama, turned in azimuth and tilted so its moon sits where the scene's moon light comes from
	if (pano_k > 0.0 && night > 0.02 && up > -0.05) {
		vec3 md = normalize(moon_dir);
		float lon = atan(d.x, -d.z) - atan(md.x, -md.z) + pano_moon.x;
		float el = asin(clamp(d.y, -1.0, 1.0)) - (asin(md.y) - pano_moon.y);
		vec2 uv = vec2(lon / 6.2831853 + 0.5, 0.5 - el / 3.1415927);
		vec3 pc = min(textureLod(pano, uv, 0.0).rgb, vec3(6.0)) * pano_gain;
		col = mix(col, pc, night * pano_k * smoothstep(-0.05, 0.03, up));
	}
	// the day panorama, turned in azimuth and tilted so its sun sits at the light's direction; golden hour keeps the generated gradient and its warm glow
	if (pano_day_k > 0.0 && night < 0.98 && up > -0.05 && LIGHT0_ENABLED) {
		vec3 sd2 = normalize(LIGHT0_DIRECTION);
		float lon = atan(d.x, -d.z) - atan(sd2.x, -sd2.z) + pano_sun.x;
		float el = asin(clamp(d.y, -1.0, 1.0)) - (asin(clamp(sd2.y, -1.0, 1.0)) - pano_sun.y);
		vec2 uv = vec2(lon / 6.2831853 + 0.5, 0.5 - el / 3.1415927);
		vec3 dc = min(textureLod(pano_day, uv, 0.0).rgb, vec3(4.0)) * pano_day_gain;
		col = mix(col, dc, (1.0 - night) * (1.0 - clamp(dusk * 1.4, 0.0, 1.0)) * pano_day_k * smoothstep(-0.05, 0.03, up));
	}
	// stars and the moon
	if (night > 0.05 && up > 0.0 && pano_k < 0.5) {
		vec3 q = floor(d * 380.0);
		float s = h31(q);
		float star = step(0.9975, s) * (0.4 + 0.6 * h31(q + 1.7));
		col += vec3(0.85, 0.9, 1.0) * star * smoothstep(0.55, 0.95, night) * smoothstep(0.0, 0.25, up) * 1.6;   // stars only after civil dusk (they read as dust in a pink sky)
		float mc = dot(d, normalize(moon_dir));
		col += vec3(0.9, 0.93, 1.0) * (smoothstep(0.9993, 0.9996, mc) * 1.4 + pow(max(mc, 0.0), 80.0) * 0.08) * night;
	}
	// clouds, two decks, both drifting (the day panorama has its own). High: a mackerel sky, rows of ripples combed by the wind and torn into
	// patches, thin enough for the blue to show. Low: a few soft heaps near the horizon. Lit from the sun's side, with a silver edge close to it.
	if (up > 0.005 && pano_day_k < 0.5) {
		vec3 sd = LIGHT0_ENABLED ? normalize(LIGHT0_DIRECTION) : normalize(moon_dir); float cs = clamp(dot(d, sd), 0.0, 1.0);
		vec2 p = d.xz / (d.y + 0.13) + vec2(TIME * 0.0011, TIME * 0.0005);
		vec2 q = mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86)) * p;
		float big = texture(noise, q * 0.16 + 0.1).r;
		vec2 wv = (vec2(texture(noise, q * 0.31).r, texture(noise, q * 0.31 + 0.47).r) - 0.5) * 0.16;
		vec2 r = q + wv;
		float fine = texture(noise, r * vec2(0.95, 2.3)).r * 0.55 + texture(noise, r * vec2(2.3, 5.2) + 0.21).r * 0.30 + texture(noise, r * vec2(6.1, 11.0) + 0.6).r * 0.15;
		float rip = 0.5 + 0.5 * sin((r.y * 1.0 + texture(noise, r * 0.8).r * 1.3) * 26.0);
		float th = mix(0.60, 0.40, cloud_cover) ;
		float body = fine * 0.72 + big * 0.42 - 0.07 + (rip - 0.5) * 0.085;
		float a = smoothstep(th, th + 0.24, body);
		float shade = smoothstep(th + 0.10, th + 0.42, body - 0.35 * (texture(noise, r * vec2(0.95, 2.3) + sd.xz * 0.05).r - 0.5));
		vec3 cc = mix(cloud_lit, cloud_dark, shade * 0.62);
		cc += sun_glow * (pow(cs, 9.0) * 0.55 + pow(cs, 70.0) * 1.2) * (1.0 - night) * (1.0 - 0.6 * shade);
		col = mix(col, cc, a * 0.86 * smoothstep(0.02, 0.20, up));
		// the low deck
		vec2 lp = d.xz / (d.y + 0.05) * 0.20 + vec2(TIME * 0.0016, 0.0);
		float ln = texture(noise, lp).r * 0.6 + texture(noise, lp * 2.7 + 0.3).r * 0.28 + texture(noise, lp * 7.0).r * 0.12;
		float la = smoothstep(0.55, 0.70, ln) * smoothstep(0.015, 0.06, up) * (1.0 - smoothstep(0.16, 0.34, up));
		float ls = smoothstep(0.55, 0.78, texture(noise, lp + vec2(0.0, 0.018)).r * 0.6 + ln * 0.4);
		col = mix(col, mix(cloud_lit, mix(cloud_dark, horizon, 0.4), ls * 0.7) + sun_glow * pow(cs, 7.0) * 0.35 * (1.0 - night), la * 0.80);
		// haze: the last degrees over the ridges go to the horizon's own colour
		col = mix(col, horizon, (1.0 - smoothstep(0.0, 0.10, up)) * 0.55);
	}
	COLOR = col;
}
