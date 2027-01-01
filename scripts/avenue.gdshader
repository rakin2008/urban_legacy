shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pbr_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_orm : filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_detail : filter_linear_mipmap, repeat_enable;
uniform float detail_level = 0.65;
uniform float wet = 0.0;
uniform float night = 0.0;
uniform float sunset = 0.0;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);
varying vec3 pos;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float grain(vec2 p) {
	return textureGrad(atlas, 0.007 + fract(p) * 0.485, dFdx(p) * 0.485, dFdy(p) * 0.485).r;
}

void fragment() {
	vec2 p = pos.xz;
	vec2 r = abs(mod(p + 50.0, 100.0) - 50.0);
	float lane = min(r.x, r.y);
	float verge = smoothstep(6.92, 8.1, lane);
	float dist = length(VERTEX);
	float fine = grain(p * 0.24);
	float stain = grain(vec2(p.y * 0.054, -p.x * 0.088));
	float faded = 1.0 - smoothstep(14.0, 74.0, dist);
	float tracks = smoothstep(0.1, 0.76, abs(mod(lane + 0.11, 1.86) - 0.93));
	float patch = smoothstep(0.25, 0.43, stain + sin(p.x * 0.72 + sin(p.y * 0.82)) * 0.04 + sin(p.y * 0.94) * 0.033);
	vec2 material_uv = p * 0.205;
	vec3 maps = texture(pbr_orm, material_uv).rgb;
	vec3 surface = texture(pbr_albedo, material_uv).rgb;
	// One packed sample supplies drainage, broken aggregate and cracks.
	vec3 detail_map = texture(pbr_detail, p * 0.071).rgb;
	float basin = detail_map.g * 0.68 + detail_map.r * 0.32 + (fine - 0.36) * 0.15;
	float puddle = smoothstep(0.61, 0.77, basin) * smoothstep(0.45, 0.95, wet);
	float coverage = detail_level * (1.0 - smoothstep(55.0, 145.0, dist));
	float shine = max(wet - 0.04, 0.0) * (0.19 + 0.84 * puddle);
	vec3 normal_world = vec3(0.0, 1.0, 0.0);

	if (coverage > 0.025) {
		vec2 bump = texture(pbr_normal, material_uv).xy * 2.0 - 1.0;
		bump *= 0.72;
		if (wet > 0.45) {
			vec2 cell = fract(p * 1.15) - 0.5;
			float rlen = length(cell);
			float drop_t = fract(TIME * 0.95 + fract(sin(dot(floor(p * 1.15), vec2(12.9898, 78.233))) * 43758.5453));
			float ring = sin((rlen - drop_t * 0.45) * 46.0) * exp(-abs(rlen - drop_t * 0.45) * 16.0) * (1.0 - drop_t);
			vec2 ripple = vec2(sin(p.x * 4.2 + TIME * 1.15), cos(p.y * 3.18 - TIME * 0.92)) * 0.024 + safe_norm(vec3(cell, 0.0)).xy * ring * 0.09;
			bump = mix(bump, ripple, shine);
		}
		bump *= coverage;
		normal_world = safe_norm(vec3(bump.x, 1.0, bump.y));
		NORMAL = safe_norm((VIEW_MATRIX * vec4(normal_world, 0.0)).xyz);
	}

	vec3 tarmac = vec3(0.956, 0.981, 1.04) * (0.056 + fine * 0.68 + stain * 0.15);
	tarmac = mix(tarmac, vec3(0.31, 0.325, 0.345), 0.52 * (1.0 - faded));
	tarmac = mix(tarmac, surface * 0.92, coverage * 0.78);
	float wear = texture(pbr_detail, p * 0.019 + vec2(0.23, 0.57)).r;
	float run = r.x < r.y ? p.y : p.x;
	float wheel = abs(mod(lane + 0.88, 3.4) - 1.7);
	float rubber = (1.0 - smoothstep(0.08, 0.38, wheel)) * smoothstep(9.0, 15.0, max(r.x, r.y));
	float joint = abs(fract((run + 0.11 * stain) / 8.0) - 0.5);
	float tar = (1.0 - smoothstep(0.001, 0.005, joint)) * smoothstep(0.24, 0.67, wear);
	tarmac *= vec3(0.82, 0.84, 0.88) * (0.86 + 0.26 * wear) * (1.0 - coverage * (rubber * 0.22 + tar * 0.48));
	float patchwork = smoothstep(0.47, 0.52, wear) * smoothstep(0.32, 0.55, stain);
	tarmac *= mix(vec3(1.0), vec3(0.70, 0.68, 0.64), patchwork * coverage);
	tarmac *= 1.0 - 0.20 * rubber * coverage;
	float cracks = smoothstep(0.06, 0.49, detail_map.b) * faded * detail_level;
	tarmac *= (1.0 - 0.62 * cracks) * (1.0 + (fine - 0.36) * 0.24 * coverage);
	shine = clamp(shine + wet * (patchwork * 0.12 + verge * 0.09 + cracks * 0.14), 0.0, 1.0);

	// Fade paint before intersections. Use the pixel footprint to soften distant stripes.
	float aa = clamp(fwidth(lane) * 0.6, 0.012, 0.17);
	float span = smoothstep(9.5, 10.0, max(r.x, r.y)) * (1.0 - smoothstep(54.0, 108.0, dist));
	float dash = 1.0 - smoothstep(2.35, 2.55, abs(mod(run, 12.0) - 6.0));
	float center_line = (1.0 - smoothstep(0.09-aa, 0.09+aa, lane)) * dash;
	float edge_line = 1.0 - smoothstep(0.065-aa, 0.065+aa, abs(lane - 6.86));
	float paint = span * (1.0 - cracks) * smoothstep(0.13, 0.34, fine + 0.14 * wear);
	tarmac = mix(tarmac, vec3(0.86, 0.76, 0.47), paint * center_line);
	tarmac = mix(tarmac, vec3(0.77, 0.78, 0.75), paint * edge_line);

	// Worn-tar roughness contrast: 0.42 glossy tracks vs 0.88 rough shoulder vs 0.045 puddles
	float worn_rough = mix(0.88, 0.42, clamp(rubber * 0.85 + tracks * 0.25, 0.0, 1.0));
	worn_rough = mix(worn_rough, 0.90, verge);
	ROUGHNESS = mix(mix(worn_rough, maps.g * 0.85 + 0.10, coverage * 0.45), 0.045, shine);

	float oil = rubber * wet * smoothstep(0.52, 0.78, basin);
	vec3 oil_tint = vec3(0.92, 1.04, 1.08) + vec3(0.12, -0.04, 0.16) * sin(p.x * 1.4 + p.y * 1.9);
	AO = mix(1.0, maps.r, coverage);
	vec3 road_alb = mix(tarmac, tarmac * oil_tint, oil * 0.38) * (0.94 + 0.077 * tracks - 0.243 * verge + 0.093 * patch) * (1.0 - 0.62 * shine);

	// Warm atmospheric depth haze on distant avenues
	float haze_amt = smoothstep(65.0, 280.0, dist) * (0.20 + 0.14 * sunset) * (1.0 - night * 0.68);
	vec3 haze_col = mix(vec3(0.76, 0.81, 0.86), vec3(0.94, 0.66, 0.42), sunset);
	ALBEDO = mix(road_alb, haze_col, haze_amt);
	SPECULAR = 0.24 + 0.72 * shine;

	EMISSION = vec3(0.0);
	if (wet > 0.045 || night > 0.001) {
		vec3 eye = safe_norm(CAMERA_POSITION_WORLD - pos);
		float grazing = pow(max(1.0 - max(eye.y, 0.0), 0.0001), 2.8);
		vec3 reflection = reflect(-eye, normal_world);
		vec2 uv = vec2(atan(reflection.x, abs(reflection.x) + abs(reflection.z) < 1e-5 ? 1.0 : -reflection.z) / 6.2831853 + 0.146, 0.648 - reflection.y * 0.326 + (0.362 - fine) * 0.085);
		vec3 sky = textureLod(panorama, uv, mix(3.4, 0.12, shine)).rgb;
		vec3 reflected = mix(sky, sky * vec3(1.38, 0.78, 0.44), sunset);
		// Sun glint along worn wet tracks
		vec3 sdir = safe_norm(sun_dir);
		vec3 hv = safe_norm(eye + sdir);
		float sun_glint = pow(max(dot(normal_world, hv), 0.0001), 140.0) * (0.78 * shine) * (1.0 - night * 0.9);
		vec3 glint_col = mix(vec3(1.0, 0.95, 0.84), vec3(1.25, 0.72, 0.36), sunset) * sun_glint;

		float along = r.x < r.y ? mod(p.y, 100.0) : mod(p.x, 100.0);
		float d1 = min(abs(along - 17.0), abs(along - 83.0));
		float d2 = min(abs(along - 36.0), abs(along - 64.0));
		float d3 = min(abs(along - 81.0), abs(along - 19.0));
		float delta = min(min(d1, d2), d3);
		float pool = max(0.0, 1.0 - length(vec2((lane - 5.92) * 0.135, delta * 0.112)));
		float strip = exp(-abs(lane - 6.0) * 1.05) * max(0.0, 1.0 - delta * 0.078);
		float wet_streak = exp(-abs(lane - 5.95) * 0.78) * max(0.0, 1.0 - delta * 0.040) * grazing;
		vec3 lantern = vec3(1.0, 0.66, 0.28) * (0.58 * pool * pool + shine * (strip * 0.84 + wet_streak * 1.10)) * (0.50 + fine * 1.42);
		float city = step(0.52, fract(uv.x * 119.0));
		vec3 windows = mix(vec3(0.14, 0.68, 0.96), vec3(0.98, 0.36, 0.16), step(0.43, fract(uv.x * 97.0)));
		vec3 neon = windows * city * shine * 0.56 * clamp(1.0 - eye.y, 0.0, 1.0);
		EMISSION = reflected * grazing * (0.84 * shine) * (1.0 - night * 0.70) + glint_col + night * (lantern * 1.04 + neon * 0.45);
	}
}
