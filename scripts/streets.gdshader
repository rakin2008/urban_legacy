shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D shops : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D pbr_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pbr_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_orm : filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_detail : filter_linear_mipmap, repeat_enable;
uniform sampler2D surface14_albedo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D surface14_normal : filter_linear_mipmap, repeat_disable;
uniform sampler2D surface14_orm : filter_linear_mipmap, repeat_disable;
uniform float detail_level = 0.65;
uniform float night = 0.0;
uniform float sunset = 0.0;
uniform float phase = 0.0;
uniform float wet = 0.0;
uniform bool indoor = false;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.80);

varying vec3 wp;
varying vec3 wn;
varying float kind;

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = safe_norm(MODEL_NORMAL_MATRIX * NORMAL);
	kind = UV2.x;
}

vec3 part(vec2 uv, vec2 corner) {
	return textureGrad(atlas, corner + 0.008 + fract(uv) * 0.484, dFdx(uv) * 0.484, dFdy(uv) * 0.484).rgb;
}

float rand2(vec2 p) {
	vec3 h = fract(vec3(p.xyx) * vec3(0.103, 0.113, 0.138));
	h += dot(h, h.yzx + 19.19);
	return fract((h.x + h.y) * h.z);
}

void fragment() {
	vec3 ink = COLOR.rgb;
	float sat = dot(ink, vec3(0.285, 0.586, 0.129));
	vec3 c = mix(vec3(sat), ink, 0.84);
	vec3 glow = vec3(0.0);
	vec3 n_base = safe_norm(wn);
	vec3 sdir = safe_norm(sun_dir);
	vec3 eye = safe_norm(CAMERA_POSITION_WORLD - wp);
	float fresnel = pow(max(1.0 - abs(dot(eye, n_base)), 0.0001), 3.0);
	float dist = length(VERTEX);
	float bevel_edge_curve = clamp(length(fwidth(wn)) * 1.75, 0.0, 1.0);
	bool vertical = abs(n_base.y) < 0.56;
	bool horizontal = n_base.y > 0.87;
	vec2 co = vertical ? vec2(abs(n_base.z) > 0.53 ? wp.x : wp.z, -wp.y) : wp.xz;
	float stripe = rand2(floor(co * vec2(0.431, 0.307)));
	float warmth = clamp(0.12 + sunset * 0.64 + night * 0.4, 0.0, 1.0);
	vec3 ambient = mix(vec3(0.74, 0.834, 0.98), vec3(0.975, 0.665, 0.424), warmth);

	if (kind > 2.7) {
		float row = floor(kind + 0.2) - 3.0;
		vec2 coord = vec2(0.006 + 0.988 * UV.x, (row + 0.012 + 0.976 * UV.y) * 0.25);
		vec3 image = texture(shops, coord).rgb;
		float highlight = max(image.r, image.g);
		float open = 0.28 + 0.62 * night + 0.16 * sunset;
		c = image * 0.93;
		glow = image * open * (0.64 + 0.52 * highlight);
	} else if (kind > 0.6) {
		bool office = kind > 1.5;
		vec3 photo = part(UV, office ? vec2(0.5, 0.5) : vec2(0.0, 0.5));
		c = photo * (office ? vec3(1.0) : mix(vec3(1.18), ink, 0.54));
		float level = floor(wp.y * 0.3246 - 0.34);
		float room = rand2(vec2(floor(co.x * 0.382), level));
		float y = fract((wp.y - 4.36) / 3.08);
		float window = smoothstep(0.21, 0.28, y) * (1.0 - smoothstep(0.77, 0.85, y));
		float alive = step(0.58, room) * window * night;
		vec3 inside = mix(vec3(0.73, 0.91, 1.0), vec3(1.0, 0.65, 0.28), step(0.22, stripe));
		glow = (photo * 0.58 + 0.10) * alive * inside * (office ? 1.35 : 1.05);
		if (office) glow += ambient * (0.055 + 0.28 * fresnel) * (0.92 - 0.66 * night);
		c *= 0.85 + 0.15 * smoothstep(4.0, 15.0, wp.y);
	} else {
		vec3 grit = part(co * vec2(0.208, 0.17), vec2(0.5, 0.0));
		float gritv = grit.r;
		float coverage = 1.0 - smoothstep(43.0, 120.0, dist);
		c *= mix(0.95, 0.42 + gritv * 0.83, coverage);
		bool glass = ink.b > ink.r * 1.36 && ink.g > ink.r * 1.19 && ink.b > 0.30 && ink.b < 0.93 && ink.r < 0.65;
		bool brick = abs(ink.r - 0.725) < 0.028 && abs(ink.g - 0.365) < 0.035 && abs(ink.b - 0.251) < 0.036;
		if (brick && vertical) {
			vec2 brickuv = co * vec2(2.85, 8.4);
			brickuv.x += 0.5 * mod(floor(brickuv.y), 2.0);
			vec2 gap = abs(fract(brickuv) - 0.5);
			float seam = smoothstep(0.42, 0.504, max(gap.x, gap.y * 1.04)) * (1.0 - smoothstep(9.0, 30.0, dist));
			c = c * vec3(0.785, 0.74, 0.71) * (0.86 + 0.22 * rand2(floor(brickuv)));
			c = mix(c, vec3(0.565, 0.511, 0.46), seam * 0.69);
		}
		if (vertical && glass) {
			vec3 pane = part(co * vec2(0.09, 0.073), vec2(0.5));
			c = mix(c, pane, 0.68);
			glow = ambient * (0.058 + fresnel * 0.24) * (1.0 - 0.78 * night);
			glow += night * step(0.58, stripe) * vec3(0.38, 0.25, 0.13);
		}
		if (vertical) {
			c *= 0.56 + 0.44 * smoothstep(-0.14, 1.72, wp.y);
			if (wp.y > 3.29 && wp.y < 4.51 && !indoor) {
				bool red = abs(ink.r - 0.98) < 0.015 && abs(ink.g - 0.28) < 0.03;
				bool green = abs(ink.g - 0.929) < 0.015 && abs(ink.r - 0.27) < 0.02;
				if (red || green) {
					bool lit = (phase < 0.5) == (abs(n_base.z) > 0.5);
					float on = (red == lit) ? 1.0 : 0.09;
					c = ink * on;
					glow = ink * on * 1.12;
				} else if (sat > 0.244) {
					glow += ink * night * 0.48;
				}
			}
		}
		if (horizontal && wp.y < 0.084) {
			float road = min(abs(mod(wp.x + 50.0, 100.0) - 50.0), abs(mod(wp.z + 50.0, 100.0) - 50.0));
			vec3 earth = part(co * 0.284, vec2(0.0));
			if (ink.g > ink.r * 1.083 && ink.g > ink.b * 1.138) {
				c *= vec3(0.733, 0.823, 0.68) * (0.26 + earth.r * 1.67);
				c *= 0.94 + 0.083 * sin(co.x * 1.3) * sin(co.y * 0.63);
			} else if (road < 8.005 && !indoor) {
				c *= clamp(0.37 + earth.r * 1.49, 0.21, 0.98) * (1.0 - wet * 0.26);
			} else {
				vec2 tile = co * (indoor ? 1.0 : 1.84);
				if (!indoor) tile.y *= 1.13;
				vec2 seam = abs(fract(tile) - 0.5);
				float join = smoothstep(0.469, 0.499, max(seam.x, seam.y));
				float m = 1.0 - smoothstep(7.0, 24.0, dist);
				c = c * (indoor ? 0.93 : 0.826) * (0.91 + 0.16 * rand2(floor(tile))) * (1.0 - join * 0.36 * m);
				c *= indoor ? vec3(1.0) : (vec3(0.91, 0.96, 1.0) * (0.72 + 0.74 * earth.r) * (1.0 - 0.22 * wet));
				if (!indoor) {
					float b = abs(mod(max(abs(mod(wp.x + 50.0, 100.0) - 50.0), abs(mod(wp.z + 50.0, 100.0) - 50.0)) + 3.0, 32.0) - 15.0);
					float pool = max(0.0, 1.0 - b * 0.175) * max(0.0, 1.0 - abs(road - 10.0) * 0.22);
					glow += vec3(0.96, 0.58, 0.30) * night * pool * (0.25 + 0.35 * wet);
				}
			}
		}
		if (wp.y > 7.71 && wp.y < 8.096 && ink.r > 0.92 && ink.g > 0.872 && ink.b < 0.842) glow += vec3(1.0, 0.85, 0.54) * night * 1.25;
		if (wp.y > 2.77 && wp.y < 2.91 && ink.r > 0.972 && ink.g > 0.855) glow += vec3(0.94, 0.73, 0.44) * night * 1.12;
		if (indoor) {
			if (ink.r > 0.9 && ink.g > 0.86 && wp.y > 4.5) glow += vec3(0.22, 0.21, 0.19);
			if (ink.b > 0.782 && ink.g > 0.693 && ink.r < 0.789) glow += vec3(0.285, 0.304, 0.345);
		}
	}

	if (horizontal && wp.y < 0.045 && ink.b > ink.r * 1.55 && ink.g > ink.r * 1.5 && ink.r < 0.24) {
		float wave = sin(wp.x * 1.65 + wp.z * 0.67 + TIME * 1.9) * sin(wp.z * 1.2 - TIME * 1.25);
		c = mix(vec3(0.035, 0.225, 0.24), vec3(0.17, 0.45, 0.43), 0.56 + wave * 0.38);
		glow += vec3(0.34, 0.56, 0.59) * fresnel * 0.38 * (1.0 - night * 0.68);
	}

	float rough = 0.90;
	float ao = 1.0;
	float spec_amt = 0.24;
	float amount = detail_level * (1.0 - smoothstep(39.0, 100.0, dist));

	if (kind < 0.6 && amount > 0.025) {
		vec2 mat_uv = co * 0.29;
		vec3 mat_col = texture(pbr_albedo, mat_uv).rgb;
		vec3 orm = texture(pbr_orm, mat_uv).rgb;
		vec2 bump = texture(pbr_normal, mat_uv).xy * 2.0 - 1.0;
		bool glazing = ink.b > ink.r * 1.36 && ink.g > ink.r * 1.19 && ink.b > 0.30 && ink.r < 0.65;
		bool water = horizontal && wp.y < 0.045 && ink.b > ink.r * 1.55 && ink.g > ink.r * 1.5 && ink.r < 0.24;
		bool masonry = vertical && abs(ink.r - 0.725) < 0.06 && abs(ink.g - 0.365) < 0.07 && abs(ink.b - 0.251) < 0.07;
		bool paving = horizontal && wp.y < 0.13 && !water && ink.g < ink.r * 1.09 && ink.b < ink.r * 1.13 && !indoor;
		bool metal_trim = abs(ink.r - ink.g) < 0.06 && abs(ink.g - ink.b) < 0.06 && ink.r > 0.16 && ink.r < 0.42 && vertical && wp.y > 0.9;
		float slot = masonry ? 8.0 : (paving ? 9.0 : -1.0);
		if (slot > 0.0 && amount > 0.20 && !glazing && !water) {
			vec2 q = co * (masonry ? 0.38 : 0.71);
			vec2 corner = vec2(mod(slot, 4.0), floor(slot / 4.0));
			vec2 at = (corner + vec2(0.03125) + fract(q) * 0.9375) / vec2(4.0, 3.0);
			vec2 du = dFdx(q) * vec2(0.234375, 0.3125);
			vec2 dv = dFdy(q) * vec2(0.234375, 0.3125);
			mat_col = textureGrad(surface14_albedo, at, du, dv).rgb;
			orm = textureGrad(surface14_orm, at, du, dv).rgb;
			bump = textureGrad(surface14_normal, at, du, dv).xy * 2.0 - 1.0;
		}
		if (masonry) {
			vec2 b_uv = co * vec2(2.85, 8.4);
			b_uv.x += 0.5 * mod(floor(b_uv.y), 2.0);
			vec2 bf = fract(b_uv);
			float gx = smoothstep(0.02, 0.09, bf.x) - smoothstep(0.91, 0.98, bf.x);
			float gy = smoothstep(0.04, 0.12, bf.y) - smoothstep(0.88, 0.96, bf.y);
			bump += vec2((step(0.5, bf.x) * 2.0 - 1.0) * (1.0 - gx), (step(0.5, bf.y) * 2.0 - 1.0) * (1.0 - gy)) * 0.45;
		} else if (paving) {
			vec2 c_uv = co * 1.95;
			c_uv.x += 0.5 * mod(floor(c_uv.y), 2.0);
			vec2 cf = fract(c_uv) - 0.5;
			float bevel = smoothstep(0.32, 0.48, max(abs(cf.x), abs(cf.y)));
			bump += -cf * bevel * 0.65;
		}
		if (!glazing && !water) {
			c *= mix(vec3(1.0), mat_col * 1.53, amount * 0.58);
			ao = mix(1.0, orm.r, amount * 0.74);
			float puddle_h = paving ? wet * smoothstep(0.44, 0.74, texture(pbr_detail, co * 0.085).g) : 0.0;
			float base_rough = metal_trim ? 0.36 : 0.90;
			rough = mix(mix(base_rough, orm.g, amount) * (1.0 - wet * 0.34), 0.06, puddle_h);
			spec_amt = mix(metal_trim ? 0.50 : 0.24, 0.58, max(puddle_h, wet * 0.45));
			if (puddle_h > 0.05) glow += ambient * fresnel * puddle_h * 0.26 * (1.0 - night * 0.65);
			vec3 n = n_base;
			vec3 t = abs(n.y) > 0.8 ? vec3(1.0, 0.0, 0.0) : safe_norm(cross(vec3(0.0, 1.0, 0.0), n));
			vec3 b = safe_norm(cross(n, t));
			n = safe_norm(n + (t * bump.x + b * bump.y) * amount * 0.46);
			NORMAL = safe_norm((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		} else if (water) {
			rough = 0.13 + wet * 0.11;
			spec_amt = 0.55;
			vec2 waves = vec2(sin(dot(wp.xz,vec2(2.1,0.73)) + TIME * 1.1), cos(dot(wp.xz,vec2(-0.6,1.9)) - TIME * 1.32));
			vec2 tilt = (waves + bump * 0.38) * (0.043 + 0.033 * wet);
			vec3 n = safe_norm(vec3(tilt.x, 1.0, tilt.y));
			float sparkle = pow(max(dot(n, safe_norm(eye + sdir)),0.0001),100.0);
			glow += ambient * sparkle * (1.0 - night) * (1.0 - wet) * 0.58;
			NORMAL = safe_norm((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		} else {
			rough = 0.18;
			spec_amt = 0.65;
		}
	}

	if (vertical && !indoor && kind < 2.7) {
		float sill = fract((wp.y - 4.36) / 3.08);
		vec3 weather_map = texture(pbr_detail, co * vec2(0.28, 0.048)).rgb;
		float streak = weather_map.r;
		float grime = (1.0 - smoothstep(0.06, 1.42, wp.y)) * (0.16 + 0.49 * streak);
		float drip = (1.0 - smoothstep(0.0, 0.24, sill)) * smoothstep(0.44, 0.8, streak);
		float height_shadow = mix(0.68, 1.0, smoothstep(0.0, 6.8, wp.y));
		c *= height_shadow * (1.0 - grime - drip * 0.34 * amount);
		vec3 patina = texture(pbr_detail, co * 0.09).rgb;
		float fade = smoothstep(0.62, 0.90, patina.g);
		// Flaked limewash with exposed courses on the opaque bands between windows.
		if (kind > 0.6 && kind < 1.5 && dist < 32.0) {
			float band = smoothstep(0.29, 0.39, abs(sill - 0.5));
			float chip = smoothstep(0.61, 0.80, patina.g * 0.65 + weather_map.g * 0.35);
			float close_up = 1.0 - smoothstep(12.0, 32.0, dist);
			vec2 course = co * vec2(3.7, 10.5);
			course.x += 0.5 * mod(floor(course.y), 2.0);
			vec2 gap = abs(fract(course) - 0.5);
			float joint = smoothstep(0.415,0.50,max(gap.x,gap.y));
			vec3 clay = vec3(0.51,0.27,0.18) * (0.78 + 0.38 * rand2(floor(course)));
			c = mix(c, mix(clay,vec3(0.55,0.50,0.43),joint), chip * band * close_up * amount);
			c *= 1.0 - 0.25 * patina.b * band * amount;
		}
		c = mix(c, c * vec3(1.09, 1.04, 0.94), fade * amount * 0.20);
		c = mix(c, vec3(0.62, 0.70, 0.80) * c, wet * 0.26);
		// Bevel sunlight edge rim catch
		float sun_catch = pow(max(dot(n_base, sdir) * 0.5 + 0.5, 0.0001), 2.8);
		glow += mix(vec3(1.0, 0.92, 0.78), vec3(1.18, 0.74, 0.42), sunset) * bevel_edge_curve * sun_catch * (1.0 - night * 0.85) * 0.14 * amount;
		if (kind > 0.6) {
			float pane = smoothstep(0.24, 0.3, sill) * (1.0 - smoothstep(0.75, 0.81, sill));
			float blind = step(0.60, rand2(floor(co * vec2(0.39, 0.325)))) * pane;
			glow += night * blind * vec3(0.45, 0.26, 0.12) * (0.48 + 0.52 * stripe);
			rough = mix(rough, 0.22, pane * 0.80);
		}
		if (wet > 0.4) {
			float rain_streak = smoothstep(0.68, 0.92, sin(co.x * 14.0 + TIME * 0.1) * cos((co.y + TIME * 6.5) * 2.4));
			rough = mix(rough, 0.16, wet * 0.38 + rain_streak * 0.12);
		}
	}

	if (vertical && !indoor && kind < 2.7 && dist < 94.0) {
		vec2 cell = vec2(co.x * 0.37, (wp.y - 4.36) / 3.08);
		float room = rand2(floor(cell));
		float pane = step(0.17, fract(cell.x)) * step(fract(cell.x), 0.83) * step(0.3, fract(cell.y)) * step(fract(cell.y), 0.76);
		float glass = step(ink.r * 1.18, ink.b) * step(0.21, ink.b);
		float reflection = clamp(reflect(-eye, n_base).y * 0.8 + 0.45, 0.08, 0.94);
		vec3 tint = mix(vec3(0.106, 0.14, 0.15), mix(vec3(0.55, 0.61, 0.66), vec3(0.88, 0.62, 0.42), sunset * 0.5), reflection);
		c = mix(c, tint * (0.64 + 0.33 * room), glass * 0.61);
		rough = mix(rough, 0.14, glass);
		spec_amt = mix(spec_amt, 0.62, glass);
		float dust = texture(pbr_detail, co * vec2(0.127, 0.22)).g;
		c *= 1.0 - amount * (0.22 * (1.0 - dust) + 0.12 * (1.0 - smoothstep(0.0, 0.32, fract(cell.y))) * (1.0 - pane));
		glow += glass * fresnel * tint * 0.34 * (1.0 - night * 0.85);
	}

	vec3 final_c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, 0.90);
	if (!indoor) {
		float haze_amt = smoothstep(55.0, 260.0, dist) * (0.26 + 0.14 * sunset) * (1.0 - night * 0.65);
		vec3 haze_col = mix(vec3(0.74, 0.79, 0.82), vec3(0.92, 0.64, 0.42), sunset);
		final_c = mix(final_c, haze_col, haze_amt);
	}
	ALBEDO = final_c;
	EMISSION = glow;
	AO = ao;
	ROUGHNESS = rough;
	SPECULAR = spec_amt;
}
