shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D world_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D world_normal_map : filter_linear_mipmap, repeat_disable;
uniform sampler2D world_orm : filter_linear_mipmap, repeat_disable;
uniform sampler2D weathering : filter_linear_mipmap, repeat_enable;
uniform sampler2D reflection_sky : source_color, filter_linear_mipmap, repeat_enable;
uniform float sunset = 0.0;
uniform float cloud = 0.0;
uniform float detail_level = 0.65;
uniform float wet = 0.0;
uniform float night = 0.0;
uniform bool water_surface = false;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);
uniform float daylight = 1.0;

varying vec3 world_pos;
varying vec3 world_normal;
varying flat float material_kind;
varying flat float window_id;
varying vec3 water_gerstner_n;
varying float water_crest;
varying float depth_mask;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void gerstner_wave(vec2 xz, vec2 dir, float amp, float freq, float speed, float steep, inout vec3 disp, inout vec3 d_dx, inout vec3 d_dz) {
	float ph = dot(xz, dir) * freq + TIME * speed;
	float s = sin(ph);
	float c = cos(ph);
	float q = steep / max(freq * amp * 4.0, 0.001);
	q = min(q, 0.85);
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
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	water_gerstner_n = vec3(0.0, 1.0, 0.0);
	water_crest = 0.0;
	depth_mask = UV2.y;
	if (water_surface) {
		vec3 disp = vec3(0.0);
		vec3 d_dx = vec3(1.0, 0.0, 0.0);
		vec3 d_dz = vec3(0.0, 0.0, 1.0);
		gerstner_wave(wp.xz, normalize(vec2(0.84, 0.54)), 0.045, 0.85, 1.35, 0.34, disp, d_dx, d_dz);
		gerstner_wave(wp.xz, normalize(vec2(-0.42, 0.91)), 0.032, 1.48, 1.92, 0.28, disp, d_dx, d_dz);
		gerstner_wave(wp.xz, normalize(vec2(0.28, -0.96)), 0.024, 2.35, 2.45, 0.24, disp, d_dx, d_dz);
		gerstner_wave(wp.xz, normalize(vec2(-0.92, -0.39)), 0.016, 3.60, 3.05, 0.20, disp, d_dx, d_dz);
		disp.y = clamp(disp.y, -0.13, 0.13);
		VERTEX += disp * vec3(0.35, 1.0, 0.35);
		wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		water_gerstner_n = safe_norm(cross(d_dz, d_dx));
		water_crest = clamp((disp.y + 0.02) * 8.0, 0.0, 1.0);
	}
	world_pos = wp;
	world_normal = safe_norm(MODEL_NORMAL_MATRIX * NORMAL);
	material_kind = UV2.x;
	window_id = UV2.y;
}

vec2 atlas_uv(vec2 p, float kind) {
	vec2 tile = vec2(mod(kind, 4.0), floor(kind / 4.0));
	return (tile + vec2(0.03125) + fract(p) * 0.9375) / vec2(4.0, 3.0);
}

void fragment() {
	vec3 n = safe_norm(world_normal);
	vec3 sdir = safe_norm(sun_dir);
	float distance_to_camera = length(VERTEX);
	float detail = min(detail_level, 1.0) * (1.0 - smoothstep(30.0, 125.0, distance_to_camera));
	if (water_surface) {
		vec2 q = world_pos.xz;
		// Water bypasses all land atlas, masonry and window work.
		float shallows = 1.0 - smoothstep(0.41, 0.92, depth_mask);
		float chop = 0.045 + 0.035 * wet;
		vec2 swell = vec2(sin(dot(q,vec2(1.31,0.54)) + TIME*1.08),
			cos(dot(q,vec2(-0.58,1.65)) - TIME*1.32));
		vec2 ripple = vec2(0.0);
		if (detail > 0.02) {
			vec2 drift = q * 0.21 + TIME * vec2(0.026, -0.018);
			ripple = textureLod(world_normal_map, atlas_uv(drift,1.0), 1.0).xy * 2.0 - 1.0;
		}
		vec2 tilt = (swell * chop + ripple * detail * 0.13) * (0.32 + 0.68 * detail);
		n = safe_norm(water_gerstner_n + vec3(tilt.x, 0.0, tilt.y));
		NORMAL = safe_norm((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		vec3 eye = safe_norm(CAMERA_POSITION_WORLD - world_pos);
		float ndv = max(dot(eye, n), 0.0);
		float fresnel = 0.02 + 0.98 * pow(max(1.0 - ndv, 0.0001), 4.2);

		// Subsurface crest glow + caustics + delicate foam
		float sss = pow(max(dot(eye, -sdir), 0.0001), 3.0) * water_crest * daylight;
		float fleck = swell.x * swell.y + ripple.x * 0.55;
		float caustic = smoothstep(0.53,1.0,fleck) * shallows * detail * daylight;
		float shore = 1.0 - smoothstep(0.43,0.56,depth_mask + fleck * 0.045);
		float foam = (shore * smoothstep(-0.42,0.62,fleck) + 0.22 * smoothstep(0.82,1.0,water_crest)) * detail;
		vec3 deep_c = mix(vec3(0.035, 0.16, 0.22), vec3(0.018, 0.065, 0.12), night);
		vec3 shallow_c = mix(vec3(0.18, 0.37, 0.32), vec3(0.24, 0.34, 0.30), sunset);
		vec3 water_alb = mix(deep_c, shallow_c, shallows * (1.0 - fresnel));
		water_alb += vec3(0.06, 0.18, 0.17) * caustic * 0.45;
		water_alb = mix(water_alb, vec3(0.84, 0.91, 0.93), foam * 0.48);
		ALBEDO = water_alb * (1.0 - night * 0.28);

		// Sample the existing sky panorama, softened by rain and distance
		vec3 reflected = reflect(-eye, n);
		vec2 env_uv = vec2(atan(reflected.x, abs(reflected.x) + abs(reflected.z) < 1e-5 ? 1.0 : -reflected.z) / 6.2831853 + 0.146, 0.648 - reflected.y * 0.326);
		vec3 sky = textureLod(reflection_sky, env_uv, 2.3 - 1.35 * detail + wet * 0.65).rgb * mix(vec3(1.0), vec3(1.26, 0.78, 0.48), sunset);
		vec3 half_v = safe_norm(eye + sdir);
		float sun_spec = pow(max(dot(n, half_v), 0.0001), mix(155.0, 62.0, wet)) * daylight * (1.0 - cloud * 0.94);
		vec3 sss_col = vec3(0.08, 0.48, 0.46) * sss * 0.55;
		vec3 sun_col = mix(vec3(1.0, 0.95, 0.84), vec3(1.22, 0.70, 0.36), sunset) * sun_spec * 1.65;
		EMISSION = sky * fresnel * (0.42 + 0.14 * wet) * (1.0 - night * 0.76) + sss_col + sun_col;
		ROUGHNESS = mix(0.17, 0.09, detail) + 0.12 * wet + foam * 0.24;
		METALLIC = 0.0;
		SPECULAR = 0.72;
		AO = 1.0;
	} else {
		vec3 base = pow(clamp(COLOR.rgb, vec3(0.0001), vec3(1.0)), vec3(1.62)) * 0.85;
		float kind = clamp(floor(material_kind + 0.5), 0.0, 11.0);
		float bevel_edge_curve = clamp(length(fwidth(world_normal)) * 1.8, 0.0, 1.0);

		vec3 tangent = abs(n.y) > 0.65 ? vec3(1.0, 0.0, 0.0) : safe_norm(cross(vec3(0.0, 1.0, 0.0), n));
		vec3 bitangent = safe_norm(cross(n, tangent));
		tangent = safe_norm(cross(bitangent, n));
		vec2 p = vec2(dot(world_pos, tangent), dot(world_pos, bitangent));
		float scale = kind == 1.0 ? 0.5 : (kind == 4.0 ? 0.9 : (kind == 6.0 ? 0.35 : (kind == 8.0 ? 0.38 : (kind == 9.0 ? 0.71 : (kind == 10.0 ? 0.23 : 0.58)))));
		vec2 sample_p = p * scale;
		vec2 uv = atlas_uv(sample_p, kind);
		vec2 dx = dFdx(sample_p) * vec2(0.234375, 0.3125);
		vec2 dy = dFdy(sample_p) * vec2(0.234375, 0.3125);
		vec3 pixel = textureGrad(world_albedo, uv, dx, dy).rgb;
		vec3 maps = textureGrad(world_orm, uv, dx, dy).rgb;
		vec4 wear = vec4(0.0);
		if (detail > 0.025) {
			wear = texture(weathering, p * 0.075);
		}

		float road_mask = (kind == 1.0 || kind == 9.0) ? 1.0 : 0.0;
		float puddle = wet * road_mask * detail * smoothstep(0.35, 0.72, wear.b);
		if (kind == 1.0 && !water_surface) {
			float basin = wear.b + (wear.g - 0.45) * 0.18;
			puddle = smoothstep(0.45, 0.95, wet) * smoothstep(0.27, 0.57, basin) * min(1.0, detail * 1.48);
		}
		float crack = wear.r * detail * (kind == 1.0 ? 1.0 : 0.25) * mix(1.0, 1.14, step(1.1, detail_level));
		float dust = wear.g * detail * (1.0 - wet * 0.86);
		float dampness = min(1.0, wet * (kind == 6.0 ? 0.08 : 0.62) + puddle * 0.46);

		// Roughness variation: matte plaster (0.86-0.95), satin railings (0.30-0.42), worn tar
		float rough = kind == 6.0 ? 0.20 : (kind == 10.0 ? 0.50 : (kind == 2.0 ? 0.90 : (kind == 7.0 ? 0.35 : 0.87)));
		float macro = 0.97 + 0.035 * sin(world_pos.x * 0.24 + sin(world_pos.z * 0.18)) * sin(world_pos.z * 0.15);
		ALBEDO = base * mix(vec3(1.0), pixel * 1.18, 0.38 + detail * 0.58) * macro * (1.0 - dampness * 0.28);

		// 4-layer slope/altitude Splat Mapping for terrain surfaces (grass/mud/sand/triplanar rock)
		if (!water_surface && (kind == 0.0 || kind == 4.0 || kind == 5.0)) {
			float slope = 1.0 - clamp(n.y, 0.0, 1.0);
			float w_rock = smoothstep(0.20, 0.48, slope);
			float w_sand = (1.0 - smoothstep(-0.35, 0.65, world_pos.y)) * (1.0 - w_rock);
			float w_mud = smoothstep(0.35, 0.68, wear.r) * (1.0 - w_rock) * (0.35 + wet * 0.65);
			vec3 rock_xy = texture(weathering, world_pos.xy * 0.16).rrr;
			vec3 rock_zy = texture(weathering, world_pos.zy * 0.16).rrr;
			vec3 rock_tri = mix(rock_xy, rock_zy, abs(n.x)) * vec3(0.40, 0.38, 0.36) + vec3(0.10, 0.09, 0.08);
			vec3 sand_col = vec3(0.68, 0.60, 0.44) * (0.88 + 0.24 * wear.g);
			vec3 mud_col = vec3(0.26, 0.20, 0.14) * (1.0 - wet * 0.25);
			ALBEDO = mix(ALBEDO, sand_col, w_sand * 0.58 * max(detail, 0.25));
			ALBEDO = mix(ALBEDO, mud_col, w_mud * 0.42 * detail);
			ALBEDO = mix(ALBEDO, rock_tri, w_rock * 0.65 * max(detail, 0.35));
			rough = mix(rough, 0.94, w_rock * 0.5);
			rough = mix(rough, 0.68 - wet * 0.24, w_mud * 0.5);
		}

		// Worn tar sheen variation on roads (kind == 1.0)
		if (kind == 1.0) {
			float tar_wear = smoothstep(0.32, 0.72, wear.g);
			rough = mix(0.88, 0.48, tar_wear * detail);
			if (!water_surface) {
				crack = smoothstep(0.04, 0.48, wear.r) * detail;
				ALBEDO *= 1.0 + (pixel.g - 0.32) * 0.38 * detail;
			}
		}

		// Faded plaster patches & cracks
		ALBEDO *= 1.0 - crack * 0.65;
		if (kind == 2.0 && detail > 0.04) {
			float fade_patch = smoothstep(0.56, 0.88, wear.b);
			ALBEDO = mix(ALBEDO, ALBEDO * vec3(1.12, 1.06, 0.94), fade_patch * 0.22);
		}
		ALBEDO = mix(ALBEDO, ALBEDO * vec3(1.25, 1.10, 0.83), dust * 0.36 * (kind == 1.0 || kind == 2.0 ? 1.0 : 0.35));

		float oxide = wear.a * detail * (kind == 7.0 && window_id < 1.5 ? 1.0 : 0.0);
		ALBEDO = mix(ALBEDO, vec3(0.27, 0.10, 0.037), oxide * 0.26);

		float contact = 1.0;
		if ((kind == 2.0 || kind == 8.0) && window_id > 9000.0) {
			contact = mix(0.64, 1.0, smoothstep(0.0, 1.45, world_pos.y - (window_id - 10000.0)));
		}
		if ((kind == 2.0 || kind == 8.0) && detail > 0.04 && abs(n.y) < 0.4) {
			vec3 wall_wear = texture(weathering, p * vec2(0.15, 0.026)).rgb;
			float drip = wall_wear.g;
			if (window_id > 9000.0) {
				float height_above_base = world_pos.y - (window_id - 10000.0);
				float damp = 1.0 - smoothstep(0.1, 0.85 + wear.g, height_above_base);
				float flakes = smoothstep(0.55, 0.78, wall_wear.b * 0.65 + wear.g * 0.35);
				ALBEDO *= mix(vec3(1.0), vec3(0.68,0.72,0.60), damp * detail);
				ALBEDO = mix(ALBEDO, vec3(0.32,0.29,0.245), flakes * detail * 0.38);
			}
			ALBEDO *= 1.0 - smoothstep(0.46, 0.84, drip) * detail * (0.14 + wet * 0.10);
		}
		ALBEDO *= contact;

		// Brick mortar groove bump (kind == 8.0) & raised cobble normals (kind == 9.0)
		vec2 proc_bump = vec2(0.0);
		if (kind == 8.0 && detail > 0.04) {
			vec2 b_uv = p * vec2(2.6, 7.2);
			b_uv.x += 0.5 * mod(floor(b_uv.y), 2.0);
			vec2 bf = fract(b_uv);
			float gx = smoothstep(0.02, 0.09, bf.x) - smoothstep(0.91, 0.98, bf.x);
			float gy = smoothstep(0.04, 0.13, bf.y) - smoothstep(0.87, 0.96, bf.y);
			float mortar = 1.0 - min(gx, gy);
			float close_up = 1.0 - smoothstep(9.0, 28.0, distance_to_camera);
			float kiln = fract(dot(floor(b_uv), vec2(0.38197, 0.61847)));
			ALBEDO *= 1.0 + (kiln - 0.5) * 0.24 * close_up * detail;
			ALBEDO = mix(ALBEDO, vec3(0.40,0.36,0.30), mortar * detail * 0.52 * close_up);
			proc_bump = vec2((step(0.5, bf.x) * 2.0 - 1.0) * (1.0 - gx), (step(0.5, bf.y) * 2.0 - 1.0) * (1.0 - gy)) * 0.42 * close_up;
		} else if (kind == 9.0 && detail > 0.04) {
			vec2 c_uv = p * 2.2;
			c_uv.x += 0.5 * mod(floor(c_uv.y), 2.0);
			vec2 cf = fract(c_uv) - 0.5;
			float edge_d = max(abs(cf.x), abs(cf.y));
			float bevel = smoothstep(0.32, 0.48, edge_d);
			ALBEDO *= mix(1.04, 0.76, bevel * detail * 0.6);
			proc_bump = -cf * bevel * 0.72;
		}

		AO = mix(1.0, maps.r, detail) * contact * (1.0 - crack * 0.19);
		float mapped_rough = kind == 7.0 ? mix(0.30, 0.42, maps.g) : (kind == 2.0 ? clamp(mix(0.86, 0.95, maps.g), 0.86, 0.95) : mix(rough, maps.g, detail));
		ROUGHNESS = mix(mapped_rough, 0.26, dampness);
		ROUGHNESS = mix(clamp(ROUGHNESS + dust * 0.12 + oxide * 0.22, 0.0, 1.0), 0.065, puddle);
		METALLIC = mix(kind == 7.0 ? 0.58 : 0.0, maps.b, detail) * (1.0 - oxide * 0.65);
		SPECULAR = kind == 6.0 ? 0.56 : (kind == 7.0 ? 0.52 : 0.24 + dampness * 0.26);

		if (detail > 0.03) {
			vec2 bump = textureGrad(world_normal_map, uv, dx, dy).xy * 2.0 - 1.0 + proc_bump;
			if (puddle > 0.0) {
				vec2 cell = fract(p * 1.1) - 0.5;
				float rlen = length(cell);
				float dt = fract(TIME * 0.9 + fract(sin(dot(floor(p * 1.1), vec2(12.9, 78.2))) * 4375.5));
				float ring = sin((rlen - dt * 0.44) * 40.0) * exp(-abs(rlen - dt * 0.44) * 14.0) * (1.0 - dt);
				vec2 ripple = vec2(sin(p.x * 3.7 + TIME * 1.7), cos(p.y * 4.2 - TIME * 1.3)) * 0.022 + safe_norm(vec3(cell, 0.0)).xy * ring * 0.075;
				bump = mix(bump, ripple, puddle);
			}
			n = safe_norm(n + (tangent * bump.x + bitangent * bump.y) * detail * 0.44);
			NORMAL = safe_norm((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		}

		// Bevel sunlight edge rim catch (highlights crisp architectural chamfers)
		vec3 rim_glow = vec3(0.0);
		if (!water_surface && detail > 0.05 && (kind == 2.0 || kind == 7.0 || kind == 8.0)) {
			float sun_catch = pow(max(dot(n, sdir) * 0.5 + 0.5, 0.0001), 3.0);
			vec3 rim_col = mix(vec3(1.0, 0.92, 0.78), vec3(1.18, 0.74, 0.42), sunset);
			rim_glow = rim_col * bevel_edge_curve * sun_catch * daylight * 0.16 * detail;
		}

		EMISSION = rim_glow;

		if (puddle > 0.01) {
			vec3 eye = safe_norm(CAMERA_POSITION_WORLD - world_pos);
			vec3 reflected = reflect(-eye, n);
			vec2 env_uv = vec2(atan(reflected.x, abs(reflected.x) + abs(reflected.z) < 1e-5 ? 1.0 : -reflected.z) / 6.2831853 + 0.146, 0.648 - reflected.y * 0.326);
			vec3 sky = textureLod(reflection_sky, env_uv, 1.1).rgb;
			sky *= mix(vec3(1.0), vec3(1.28, 0.77, 0.46), sunset) * (1.0 - night * 0.76);
			float grazing = pow(max(1.0 - max(dot(eye, n), 0.0), 0.0001), 2.4);
			EMISSION += sky * puddle * (0.10 + 0.52 * grazing) * (1.0 - cloud * 0.18);
		}
		if (kind == 6.0) {
			float lit = step(0.64, fract(window_id));
			EMISSION += vec3(0.88, 0.62, 0.32) * lit * night * 0.85;
			ALBEDO *= mix(vec3(1.0), vec3(0.76, 0.88, 0.98), night);
			if (detail > 0.04) {
				vec3 eye = safe_norm(CAMERA_POSITION_WORLD - world_pos);
				vec3 ray = reflect(-eye, n);
				vec2 uv_sky = vec2(atan(ray.x, abs(ray.x) + abs(ray.z) < 1e-5 ? 1.0 : -ray.z) / 6.2831853 + 0.146, 0.648 - ray.y * 0.326);
				float edge = pow(max(1.0 - abs(dot(eye, n)), 0.0001), 2.0);
				vec3 env_c = mix(vec3(1.0), vec3(1.25, 0.82, 0.55), sunset * 0.65);
				EMISSION += textureLod(reflection_sky, uv_sky, 1.8).rgb * env_c * (0.03 + 0.16 * edge) * detail * (1.0 - night * 0.76);
			}
		}
		if (kind == 7.0 && window_id > 1.5) {
			EMISSION += vec3(1.0, 0.75, 0.40) * night * 3.0;
		}

		// Warm atmospheric depth haze separating distant roofs and skyline
		float haze_amt = smoothstep(55.0, 260.0, distance_to_camera) * (0.28 + 0.14 * sunset) * (1.0 - night * 0.65);
		vec3 haze_col = mix(vec3(0.74, 0.79, 0.82), vec3(0.92, 0.64, 0.42), sunset);
		ALBEDO = mix(ALBEDO, haze_col, haze_amt);
	}
}
