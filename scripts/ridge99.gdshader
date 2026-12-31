shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D detail : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float wet = 0.0;
uniform float sunset = 0.0;
uniform float night = 0.0;
uniform float cloud = 0.0;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);

varying vec3 wp;
varying vec3 wn;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = safe_norm(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = safe_norm(wn);
	float slope = 1.0 - clamp(n.y, 0.0, 1.0);
	vec2 q = UV * 0.24;
	float rock_tex = texture(grain, q).r;
	float macro_n = texture(grain, q * 0.19).g;
	float dist = length(VERTEX);

	// 4-layer slope/altitude Splat Mapping with triplanar cliff strata
	float w_rock = smoothstep(0.22, 0.52, slope);
	float w_alpine = smoothstep(10.0, 22.0, wp.y);
	float w_mud = smoothstep(0.38, 0.70, macro_n) * (1.0 - w_rock) * (0.30 + wet * 0.65);

	float tri_x = texture(grain, wp.zy * 0.11).r;
	float tri_z = texture(grain, wp.xy * 0.11).r;
	float strata = 0.85 + 0.15 * sin(wp.y * 1.4 + tri_x * 2.5);
	vec3 cliff_col = mix(vec3(0.28, 0.26, 0.24), vec3(0.42, 0.39, 0.36), mix(tri_x, tri_z, abs(n.x))) * strata;
	vec3 grass_col = COLOR.rgb * clamp(0.32 + rock_tex * 0.68 + macro_n * 0.62, 0.58, 1.42);
	vec3 mud_col = vec3(0.24, 0.19, 0.13) * (1.0 - wet * 0.28);
	vec3 alpine_col = mix(vec3(0.46, 0.48, 0.42), vec3(0.68, 0.70, 0.72), smoothstep(16.0, 28.0, wp.y));

	vec3 alb = mix(grass_col, mud_col, w_mud * 0.45);
	alb = mix(alb, alpine_col, w_alpine * 0.42);
	alb = mix(alb, cliff_col, w_rock * 0.76);
	alb *= (1.0 - wet * 0.20);

	// Warm valley atmospheric haze separating mountain ridges
	float haze_amt = smoothstep(42.0, 220.0, dist) * (0.32 + 0.14 * sunset + 0.12 * cloud) * (1.0 - night * 0.60);
	vec3 haze_col = mix(vec3(0.68, 0.77, 0.86), vec3(0.92, 0.60, 0.38), sunset);
	alb = mix(alb, haze_col, haze_amt);

	// Subtle wet sheen reflection on rain-slick cliff rock
	vec3 eye = safe_norm(CAMERA_POSITION_WORLD - wp);
	vec3 sdir = safe_norm(sun_dir);
	vec3 hv = safe_norm(eye + sdir);
	float wet_spec = pow(max(dot(n, hv), 0.0001), 64.0) * wet * (0.25 + 0.55 * w_rock) * (1.0 - night * 0.85);

	ALBEDO = alb;
	EMISSION = mix(vec3(0.95, 0.98, 1.0), vec3(1.15, 0.72, 0.42), sunset) * wet_spec * 0.32;
	NORMAL_MAP = texture(detail, q).rgb;
	NORMAL_MAP_DEPTH = mix(0.76, 1.05, w_rock);
	ROUGHNESS = mix(mix(0.91, 0.78, w_rock), 0.34, wet * (0.45 + 0.35 * w_rock));
	SPECULAR = 0.20 + wet * 0.38;
}
