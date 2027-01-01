shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D leaf : source_color, filter_linear_mipmap, repeat_disable;
uniform float wind = 0.0;
uniform vec3 sun_dir = vec3(0.5, 0.5, 0.5);
uniform float daylight = 1.0;
uniform float sunset = 0.0;
uniform float wet = 0.0;
varying vec3 world_p;
varying float ao_tint;
varying vec3 crown_normal;
varying float canopy_tint;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_p = wp;
	float near_tree = 1.0 - smoothstep(26.0,85.0,distance(CAMERA_POSITION_WORLD,wp));
	float pin = clamp(1.0 - UV.y * 0.85, 0.12, 1.0);
	float gust_wave = sin(wp.x * 0.11 + wp.z * 0.08 - TIME * (1.25 + wind * 0.9));
	float gust = sin(TIME * (0.9 + wind * 0.7) + wp.x * 0.16 + wp.z * 0.19) * (0.65 + 0.35 * gust_wave);
	float flutter = near_tree * sin(TIME * (2.3 + wind * 1.5) + wp.y * 1.35 + wp.x * 0.72);
	float droop = wet * 0.048 * pin;
	VERTEX.x += (gust * (0.068 + 0.115 * wind) + flutter * (0.022 + 0.036 * wind)) * pin;
	VERTEX.y -= droop;
	VERTEX.z += (sin(TIME * 1.45 + wp.y * 0.88 + wp.z * 0.52) * (0.034 + 0.052 * wind) + flutter * 0.016) * pin;
	ao_tint = clamp(COLOR.r, 0.38, 1.0) * (0.93 + 0.07 * sin(wp.x * 0.65 + wp.y * 0.42));
	canopy_tint = 0.5 + 0.5 * sin(wp.x * 0.33 + wp.z * 0.24 + wp.y * 0.28);
	vec3 branch = MODEL_NORMAL_MATRIX * NORMAL;
	crown_normal = safe_norm(vec3(branch.x * 0.56, 0.78 + branch.y * 0.34, branch.z * 0.56));
}

void fragment() {
	vec4 tex = texture(leaf, UV);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = mix(0.38,0.46,ao_tint);
	vec3 base = tex.rgb * vec3(0.78, 0.86, 0.88) + vec3(0.025, 0.032, 0.024);
	vec3 hue = base * (1.0 - wet * 0.18);
	vec3 pigment = mix(vec3(0.86,0.94,1.02), vec3(1.12,1.045,0.84),canopy_tint);
	ALBEDO = hue * pigment * ao_tint;
	ROUGHNESS = mix(0.92, 0.38, wet);
	vec3 view_dir = safe_norm(CAMERA_POSITION_WORLD - world_p);
	vec3 sdir = safe_norm(sun_dir);
	float backlit = pow(max(0.0001, -dot(view_dir, sdir)), 2.4);
	float edge_glow = smoothstep(0.25, 0.95, ao_tint);
	vec3 sss_col = mix(vec3(1.02, 0.96, 0.48), vec3(1.22, 0.68, 0.26), sunset);
	EMISSION = hue * sss_col * backlit * daylight * edge_glow * (0.32 - 0.19 * wet);
	vec3 ln = safe_norm(crown_normal);
	NORMAL = safe_norm((VIEW_MATRIX * vec4(ln, 0.0)).xyz);
}
