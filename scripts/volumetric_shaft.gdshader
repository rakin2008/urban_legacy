shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 sun_color : source_color = vec4(1.0, 0.86, 0.62, 1.0);
uniform float shaft_intensity = 0.22;
uniform float mist_intensity = 0.16;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.8);
uniform float sunset = 0.0;
uniform float night = 0.0;
uniform float cloud = 0.0;
uniform bool is_mist = false;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float edge_fade = pow(max(abs(dot(n, v)), 0.0001), 1.6);
	float u_fade = smoothstep(0.0, 0.34, UV.x) * (1.0 - smoothstep(0.66, 1.0, UV.x));
	float v_fade = smoothstep(0.0, 0.22, UV.y) * (1.0 - smoothstep(0.72, 1.0, UV.y));

	if (is_mist) {
		float drift1 = vnoise(vec2(UV.x * 3.4 + TIME * 0.04, UV.y * 2.1 - TIME * 0.015));
		float drift2 = vnoise(vec2(UV.x * 6.8 - TIME * 0.06, UV.y * 4.2 + TIME * 0.02));
		float fbm = drift1 * 0.65 + drift2 * 0.35;
		vec3 day_mist = mix(vec3(0.66, 0.78, 0.88), vec3(0.95, 0.72, 0.48), sunset);
		vec3 mist_col = mix(day_mist, vec3(0.14, 0.22, 0.36), night * 0.85);
		float vis = u_fade * v_fade * edge_fade * fbm * mist_intensity * (1.0 + cloud * 0.65);
		ALBEDO = mist_col * clamp(vis, 0.0, 0.45);
		ALPHA = clamp(vis, 0.0, 0.45);
	} else {
		float ray_band = vnoise(vec2(UV.x * 5.2 + TIME * 0.03, UV.y * 1.1));
		float ray_fine = vnoise(vec2(UV.x * 11.0 - TIME * 0.02, UV.y * 1.7));
		float beam = (0.45 + 0.55 * (ray_band * 0.65 + ray_fine * 0.35)) * pow(max(1.0 - UV.y, 0.0001), 1.35);
		vec3 col = mix(sun_color.rgb, vec3(1.0, 0.58, 0.28), sunset * 0.78);
		float active = (1.0 - night * 0.92) * (1.0 - cloud * 0.72);
		float intensity = u_fade * v_fade * edge_fade * beam * shaft_intensity * active;
		ALBEDO = col * clamp(intensity, 0.0, 0.55);
		ALPHA = clamp(intensity, 0.0, 0.55);
	}
}
