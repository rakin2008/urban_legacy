shader_type spatial;
render_mode cull_disabled;
uniform float coast = 1.0;
uniform sampler2D reflection_sky : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);
uniform float sunset = 0.0;
uniform float night = 0.0;
uniform float cloud = 0.0;

varying vec2 p;
varying vec3 wp;
varying vec3 gerstner_n;
varying float crest;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void gwave(vec2 xz, vec2 dir, float amp, float freq, float speed, float steep, inout vec3 disp, inout vec3 d_dx, inout vec3 d_dz) {
	float ph = dot(xz, dir) * freq + TIME * speed;
	float s = sin(ph);
	float c = cos(ph);
	float q = min(steep / max(freq * amp * 4.0, 0.001), 0.82);
	disp.x += q * amp * dir.x * c;
	disp.z += q * amp * dir.y * c;
	disp.y += amp * s;
	float wa = freq * amp;
	d_dx.x -= q * dir.x * dir.x * wa * s;
	d_dx.y += dir.x * wa * c;
	d_dx.z -= q * dir.x * dir.y * wa * s;
	d_dz.x -= q * dir.x * dir.y * wa * s;
	d_dz.y += dir.y * wa * c;
	d_dz.z -= q * dir.y * dir.y * wa * s;
}

void vertex() {
	p = VERTEX.xz;
	vec3 disp = vec3(0.0);
	vec3 d_dx = vec3(1.0, 0.0, 0.0);
	vec3 d_dz = vec3(0.0, 0.0, 1.0);
	gwave(p, normalize(vec2(0.18, -0.98)), 0.068, 1.08, 2.25, 0.36, disp, d_dx, d_dz);
	gwave(p, normalize(vec2(0.62, 0.78)), 0.040, 1.65, 1.95, 0.28, disp, d_dx, d_dz);
	gwave(p, normalize(vec2(-0.84, 0.54)), 0.028, 2.45, 2.70, 0.24, disp, d_dx, d_dz);
	gwave(p, normalize(vec2(0.95, -0.31)), 0.018, 3.85, 3.25, 0.20, disp, d_dx, d_dz);
	disp.y = clamp(disp.y, -0.16, 0.16);
	VERTEX += disp * vec3(0.32, 1.0, 0.32);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	gerstner_n = safe_norm(cross(d_dz, d_dx));
	crest = clamp((disp.y + 0.03) * 6.5, 0.0, 1.0);
}

void fragment() {
	float a = sin(p.y * 1.14 - TIME * 2.3) + 0.35 * sin(p.x * 0.74 + p.y * 1.6 - TIME * 2.0);
	float b = sin(p.x * 4.0 + sin(p.y * 6.0 + TIME) + TIME * 1.7) * cos(p.y * 8.0 - TIME);
	float nearshore = smoothstep(0.0, 13.0, p.y + 1.4 * sin(p.x * 0.11));
	float foam = smoothstep(0.76, 1.24, a + b * 0.20 + crest * 0.28) * nearshore * coast;

	vec3 wn = safe_norm(gerstner_n + vec3(0.075 * b, 0.035 * b, 0.065 * a));
	NORMAL = safe_norm((VIEW_MATRIX * vec4(wn, 0.0)).xyz);

	vec3 eye = safe_norm(CAMERA_POSITION_WORLD - wp);
	vec3 sdir = safe_norm(sun_dir);
	float fresnel = 0.02 + 0.98 * pow(max(1.0 - max(dot(eye, wn), 0.0), 0.0001), 4.0);
	float daylight = clamp(1.0 - night, 0.0, 1.0);

	// Subsurface volumetric crest glow & shallow caustics
	float caustic = smoothstep(0.45, 0.95, 0.5 + 0.5 * sin(p.x * 2.7 + TIME * 1.3) * cos(p.y * 2.9 - TIME * 1.1)) * nearshore * daylight;
	float sss = pow(max(dot(eye, -sdir), 0.0001), 2.8) * crest * daylight;
	vec3 deep_col = mix(vec3(0.020, 0.15, 0.22), vec3(0.012, 0.048, 0.095), night);
	vec3 shallow_col = mix(vec3(0.14, 0.48, 0.48), vec3(0.18, 0.34, 0.40), sunset);
	vec3 water_col = mix(deep_col, shallow_col, nearshore) + vec3(0.07, 0.20, 0.19) * caustic * 0.38;
	water_col = mix(water_col, vec3(0.86, 0.92, 0.90), foam * 0.85) + b * 0.018;

	// Sky reflection + procedural fallback + sun glitter
	vec3 refl = reflect(-eye, wn);
	vec2 env_uv = vec2(atan(refl.x, abs(refl.x) + abs(refl.z) < 1e-5 ? 1.0 : -refl.z) / 6.2831853 + 0.146, 0.648 - refl.y * 0.326);
	vec3 tex_sky = textureLod(reflection_sky, env_uv, mix(1.5, 0.5, fresnel)).rgb;
	vec3 proc_sky = mix(vec3(0.42, 0.66, 0.88), vec3(1.02, 0.60, 0.34), sunset) * (1.0 - night * 0.82);
	float tex_luma = dot(tex_sky, vec3(0.333));
	vec3 sky = mix(proc_sky, tex_sky * mix(vec3(1.0), vec3(1.24, 0.78, 0.48), sunset), step(0.005, tex_luma) * (1.0 - night * 0.65));

	vec3 hv = safe_norm(eye + sdir);
	float sun_glit = pow(max(dot(wn, hv), 0.0001), 160.0) * daylight * (1.0 - cloud * 0.68);
	vec3 sss_glow = vec3(0.07, 0.52, 0.48) * sss * 0.62;
	vec3 sun_col = mix(vec3(1.0, 0.94, 0.80), vec3(1.25, 0.70, 0.35), sunset) * sun_glit * 1.8;

	ALBEDO = water_col;
	EMISSION = sky * fresnel * 0.46 + sss_glow + sun_col;
	ROUGHNESS = 0.12 + foam * 0.52;
	SPECULAR = 0.78;
}
