shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
uniform float storm = 0.0;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);
uniform float daylight = 1.0;
uniform float sunset = 0.0;
uniform float wet = 0.0;

varying vec3 world_p;
varying float leaf_mask;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_p = p;
	leaf_mask = COLOR.a < 0.75 ? 1.0 : 0.0;
	if (COLOR.a < 0.75) {
		float pin = clamp(1.0 - UV.y, 0.08, 1.0);
		float travel = sin(p.x * 0.14 + p.z * 0.11 - TIME * (1.5 + storm * 1.9));
		float sway = (0.042 + 0.155 * storm) * sin(p.z * 0.53 + TIME * (1.6 + storm * 2.0)) * (0.65 + 0.35 * travel);
		float flutter = (0.016 + 0.048 * storm) * sin(TIME * (2.8 + storm * 2.2) + p.y * 1.4 + p.x * 0.8);
		VERTEX.x += (sway + flutter) * pin;
		VERTEX.z += (sway * 0.45 + flutter * 0.6) * pin;
		VERTEX.y -= wet * 0.045 * pin;
	}
}

void fragment() {
	if (leaf_mask > 0.5) {
		vec4 t = texture(leaves, UV);
		if (t.a < 0.47) {
			discard;
		}
		vec3 col = t.rgb * COLOR.rgb * (1.0 - wet * 0.18);
		ALBEDO = col;
		vec3 eye = safe_norm(CAMERA_POSITION_WORLD - world_p);
		vec3 sdir = safe_norm(sun_dir);
		float backlit = pow(max(0.0001, -dot(eye, sdir)), 2.5);
		vec3 sss_col = mix(vec3(1.0, 0.94, 0.48), vec3(1.22, 0.66, 0.24), sunset);
		EMISSION = col * sss_col * backlit * daylight * 0.26;
		ROUGHNESS = mix(0.89, 0.42, wet);
		NORMAL = safe_norm((VIEW_MATRIX * vec4(0.11, 0.84, 0.19, 0.0)).xyz);
	} else {
		ALBEDO = COLOR.rgb * (1.0 - wet * 0.14);
		ROUGHNESS = mix(0.89, 0.52, wet);
	}
}
