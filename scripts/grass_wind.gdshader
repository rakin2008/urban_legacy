shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float wind = 0.25;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);
uniform float daylight = 1.0;
uniform float sunset = 0.0;
uniform float wet = 0.0;

varying float tip_h;
varying vec3 world_p;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_p = wp;
	// UV.y = 0 at tip (or 1 at base in QuadMesh); clamp root-to-tip bend safely
	float h = clamp(1.0 - UV.y, 0.0, 1.0);
	tip_h = h;
	float bend = h * h;
	float wave = sin(wp.x * 0.22 + wp.z * 0.17 - TIME * (1.6 + wind * 1.4));
	float gust = sin(wp.x * 0.72 - wp.z * 0.54 + TIME * (2.6 + wind * 1.8)) * 0.35;
	float amp = (0.045 + 0.115 * wind) * bend;
	VERTEX.x += (wave + gust) * amp;
	VERTEX.z += (wave * 0.45 - gust * 0.35) * amp;
	VERTEX.y -= wet * 0.025 * bend;
}

void fragment() {
	vec3 root_c = vec3(0.11, 0.22, 0.08);
	vec3 tip_c = mix(vec3(0.28, 0.48, 0.16), vec3(0.42, 0.46, 0.18), sunset * 0.45);
	vec3 base = mix(root_c, tip_c, tip_h) * (1.0 - wet * 0.20);
	float ao = mix(0.55, 1.0, smoothstep(0.0, 0.85, tip_h));
	ALBEDO = base * ao;
	AO = ao;
	ROUGHNESS = mix(0.88, 0.46, wet);
	vec3 eye = safe_norm(CAMERA_POSITION_WORLD - world_p);
	vec3 sdir = safe_norm(sun_dir);
	float backlit = pow(max(0.0001, -dot(eye, sdir)), 2.6) * smoothstep(0.35, 1.0, tip_h);
	vec3 sss_col = mix(vec3(1.0, 0.96, 0.48), vec3(1.22, 0.68, 0.26), sunset);
	EMISSION = base * sss_col * backlit * daylight * 0.32;
}
