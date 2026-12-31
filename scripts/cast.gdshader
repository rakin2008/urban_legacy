shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

uniform sampler2D portraits : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D fabric : filter_linear_mipmap, repeat_enable;
uniform sampler2D skin_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D cloth_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D cloth_orm : filter_linear_mipmap, repeat_enable;
uniform sampler2D leather_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D leather_orm : filter_linear_mipmap, repeat_enable;
uniform sampler2D hair_strand : filter_linear_mipmap, repeat_enable;

uniform vec2 tile;
uniform vec4 complexion : source_color = vec4(0.68, 0.48, 0.34, 1.0);
uniform vec4 shirt : source_color = vec4(0.22, 0.32, 0.42, 1.0);
uniform vec4 denim : source_color = vec4(0.14, 0.18, 0.26, 1.0);
uniform vec4 trim : source_color = vec4(0.18, 0.24, 0.30, 1.0);
uniform vec4 leather_tint : source_color = vec4(0.14, 0.09, 0.06, 1.0);
uniform bool uniformed = false;
uniform float speech = 0.0;
uniform float growth = 0.0;
uniform float style_seed = 0.0;
uniform int garment_pattern = 0;
uniform float warmth = 1.0;
uniform bool close_detail = true;
uniform float wet = 0.0;
uniform float night = 0.0;
uniform float sunset = 0.0;
uniform bool hide_shirt = false;
uniform bool hide_pants = false;
uniform bool hide_shoes = false;

varying float rest_y;
varying float v_part;
varying float v_hair_jitter;
varying vec3 v_tangent_view;

vec3 perturb_normal(vec3 n, vec3 pos_dx, vec3 pos_dy, vec2 uv_dx, vec2 uv_dy, vec3 map_n, float strength) {
	vec3 r1 = cross(pos_dy, n);
	vec3 r2 = cross(n, pos_dx);
	float det = dot(pos_dx, r1);
	if (abs(det) < 1e-8) {
		return n;
	}
	float sgn = sign(det);
	vec3 t = sgn * (r1 * uv_dx.x + r2 * uv_dy.x);
	vec3 b = sgn * (r1 * uv_dx.y + r2 * uv_dy.y);
	float invmax = inversesqrt(max(max(dot(t, t), dot(b, b)), 1e-8));
	mat3 tbn = mat3(t * invmax, b * invmax, n);
	vec3 tn = vec3(map_n.xy * strength, map_n.z);
	return normalize(tbn * tn);
}

void vertex() {
	rest_y = VERTEX.y;
	v_part = UV2.x;
	v_hair_jitter = sin(VERTEX.x * 92.0 + UV.x * 26.0 + VERTEX.z * 55.0) * 0.14;
	// Subtle jaw speech motion on face region
	if (abs(UV2.x - 1.0) < 0.25) {
		float jaw = smoothstep(0.74, 0.88, UV.y) * (1.0 - smoothstep(0.05, 0.23, abs(UV.x - 0.5)));
		VERTEX.y -= speech * 0.008 * jaw;
	}
	// Hair growth scaling (salon_j / life.gd)
	if (abs(UV2.x - 2.0) < 0.25) {
		VERTEX += NORMAL * growth * 0.003;
		VERTEX.y += growth * 0.006 * max(0.0, NORMAL.y);
	}
	// Hair strand direction in view space (downward along local -Y projected onto surface)
	vec3 up_v = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 n_v = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 t_v = up_v - n_v * dot(up_v, n_v);
	if (dot(t_v, t_v) < 1e-4) {
		t_v = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
	}
	v_tangent_view = normalize(t_v);
}

void fragment() {
	float part = UV2.x;
	if (hide_shirt && part >= 2.5 && part < 4.5) { discard; }
	if (hide_pants && part >= 4.5 && part < 5.5) { discard; }
	if (hide_shoes && ((part >= 5.5 && part < 7.5) || (part >= 9.5 && part < 10.5))) { discard; }
	float shade = clamp(UV2.y, 0.0, 1.25);
	vec3 pigment = complexion.rgb;
	float rough = 0.60;
	float metal = 0.0;
	float spec = 0.30;
	float ao_val = 1.0;

	vec3 pos_dx = vec3(0.0);
	vec3 pos_dy = vec3(0.0);
	vec2 uv_dx = vec2(0.0);
	vec2 uv_dy = vec2(0.0);
	if (close_detail) {
		pos_dx = dFdx(VERTEX);
		pos_dy = dFdy(VERTEX);
		uv_dx = dFdx(UV);
		uv_dy = dFdy(UV);
	}

	if (part < 0.5) {
		// MAT 0: Skin (body, neck, ears, arms, hands)
		pigment = complexion.rgb * mix(0.84, 1.02, clamp(shade, 0.0, 1.0));
		if (close_detail) {
			vec3 sn = texture(skin_normal, UV * vec2(7.0, 7.0)).rgb * 2.0 - 1.0;
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, sn, 0.28);
		}
		rough = mix(0.54, 0.24, wet);
		spec = mix(0.32, 0.55, wet);
		ao_val = clamp(shade, 0.72, 1.0);
	} else if (part < 1.5) {
		// MAT 1: Face (4x4 portrait atlas + skin micro-pores + eye/lip gloss)
		vec3 skin = texture(portraits, (tile + UV) * 0.25).rgb;
		pigment = mix(complexion.rgb, skin * warmth, clamp(shade, 0.0, 1.0));
		vec2 lip_d = vec2((UV.x - 0.5) * 8.5, (UV.y - 0.804) * 28.0);
		float lip_gloss = 1.0 - smoothstep(0.55, 1.15, length(lip_d));
		vec2 eye_d = vec2((abs(UV.x - 0.5) - 0.169) * 17.0, (UV.y - 0.448) * 34.0);
		float tear = 1.0 - smoothstep(0.5, 1.05, length(eye_d));
		if (close_detail) {
			vec3 sn = texture(skin_normal, UV * vec2(4.5, 4.5)).rgb * 2.0 - 1.0;
			float pore_mod = mix(0.32, 0.08, max(tear, lip_gloss));
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, sn, pore_mod);
			pigment *= 0.96 + 0.08 * texture(skin_normal, UV * vec2(4.5, 4.5)).b;
		}
		rough = mix(0.52, 0.28, max(lip_gloss * 0.75, tear));
		rough = mix(rough, 0.22, wet);
		spec = mix(0.32, 0.54, max(lip_gloss * 0.7, tear));
		ao_val = 1.0;
	} else if (part < 2.5) {
		// MAT 2: Sculpted hair shell & directional ribbon locks
		vec3 hs = texture(hair_strand, UV * vec2(2.2, 1.0)).rgb;
		vec3 base_hair = vec3(0.032, 0.022, 0.018);
		pigment = base_hair * clamp(shade, 0.55, 1.15) * (0.68 + 0.62 * hs.r);
		if (close_detail) {
			vec3 hn = vec3((hs.r - 0.5) * 0.28, (hs.g - 0.5) * 0.08, 1.0);
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, normalize(hn), 0.35);
		}
		rough = mix(0.42, 0.18, wet);
		spec = mix(0.38, 0.65, wet);
		ao_val = clamp(hs.g * shade, 0.58, 1.0);
	} else if (part < 5.5) {
		// MAT 3 (shirt/jacket), 4 (trim/collar/cuffs/hood), 5 (denim/trousers)
		pigment = part < 3.5 ? shirt.rgb : (part < 4.5 ? trim.rgb : denim.rgb);
		vec2 uv_scale = part < 4.5 ? vec2(3.6, 3.0) : vec2(4.2, 4.8);
		vec3 orm = texture(cloth_orm, UV * uv_scale).rgb;
		float folds = sin(UV.y * 52.0 + sin(UV.x * 13.0) * 2.2 + style_seed) * sin(UV.x * 11.0 + UV.y * 19.0);
		pigment *= clamp(shade, 0.65, 1.08) * (0.86 + 0.24 * orm.r) * (1.0 + folds * 0.065);
		if (close_detail) {
			vec3 cn = texture(cloth_normal, UV * uv_scale).rgb * 2.0 - 1.0;
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, cn, part < 4.5 ? 0.58 : 0.72);
		}
		if (part < 3.5) {
			float pattern = 0.0;
			vec2 puv = UV * vec2(9.0, 8.0);
			float x = abs(fract(puv.x) - 0.5);
			float y = abs(fract(puv.y) - 0.5);
			if (garment_pattern == 1) { pattern = smoothstep(0.40, 0.47, x); }
			else if (garment_pattern == 2) { pattern = max(smoothstep(0.40, 0.48, x), smoothstep(0.40, 0.48, y)); }
			else if (garment_pattern == 3) { pattern = smoothstep(0.30, 0.45, y); }
			else if (garment_pattern == 4) { pattern = smoothstep(0.25, 0.40, abs(fract((UV.x + UV.y) * 5.0) - 0.5)); }
			else if (garment_pattern == 5) { pattern = smoothstep(0.37, 0.47, abs(fract(UV.x * 4.0) - 0.5)); }
			pigment = mix(pigment, trim.rgb, 0.44 * pattern);
		}
		// Police/guard high-vis reflective bands
		if (uniformed && part < 3.5 && min(abs(rest_y - 1.145), abs(rest_y - 1.32)) < 0.019) {
			pigment = vec3(0.76, 0.84, 0.30);
			rough = 0.30;
			spec = 0.75;
		} else {
			rough = mix(clamp(orm.g, 0.70, 0.96), 0.38, wet);
			spec = mix(0.20, 0.45, wet);
		}
		// Wet fabric darkens visibly
		pigment *= mix(1.0, 0.82, wet);
		ao_val = clamp(orm.r * shade, 0.62, 1.0);
	} else if (part < 6.5) {
		// MAT 6: Athletic sneaker upper
		vec3 orm = texture(leather_orm, UV * vec2(4.0, 4.0)).rgb;
		pigment = vec3(0.065, 0.068, 0.078) * (0.85 + 0.25 * orm.r) * clamp(shade, 0.68, 1.05);
		if (close_detail) {
			vec3 ln = texture(leather_normal, UV * vec2(4.0, 4.0)).rgb * 2.0 - 1.0;
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, ln, 0.38);
		}
		rough = mix(0.58, 0.24, wet);
		spec = mix(0.32, 0.58, wet);
		ao_val = clamp(orm.r * shade, 0.62, 1.0);
	} else if (part < 7.5) {
		// MAT 7: Shoe midsole / lace accent
		pigment = vec3(0.74, 0.71, 0.66) * clamp(shade, 0.72, 1.04);
		rough = mix(0.72, 0.34, wet);
		spec = mix(0.26, 0.48, wet);
		ao_val = clamp(shade, 0.70, 1.0);
	} else if (part < 8.5) {
		// MAT 8: Glossy eye cornea / sclera / iris / pupil
		vec2 ec = (UV - vec2(0.5, 0.5)) * vec2(2.0, 2.0);
		float r = length(ec);
		vec3 sclera = vec3(0.90, 0.88, 0.86) * mix(1.0, 0.72, smoothstep(0.45, 0.95, r));
		float ec_ang = (dot(ec, ec) > 1e-8) ? atan(ec.y, ec.x) : 0.0;
		vec3 iris_col = vec3(0.18, 0.11, 0.06) * (0.78 + 0.35 * sin(ec_ang * 18.0));
		float iris_m = 1.0 - smoothstep(0.31, 0.37, r);
		float limbal = smoothstep(0.25, 0.33, r) * (1.0 - smoothstep(0.33, 0.40, r));
		float pupil_m = 1.0 - smoothstep(0.12, 0.16, r);
		pigment = mix(sclera, iris_col, iris_m);
		pigment = mix(pigment, vec3(0.03, 0.02, 0.015), max(pupil_m, limbal * 0.72));
		// Tiny crisp cornea catchlight glint offset upper-right
		float glint = 1.0 - smoothstep(0.035, 0.08, length(ec - vec2(0.10, -0.11)));
		pigment = mix(pigment, vec3(1.0), glint * 0.85);
		rough = 0.04;
		spec = 0.95;
		ao_val = 1.0;
	} else if (part < 9.5) {
		// MAT 9: Brushed metal (belt buckle, watch bezel, zipper track, buttons, chain)
		float brush = 0.90 + 0.10 * sin(UV.y * 120.0);
		pigment = vec3(0.76, 0.74, 0.70) * brush * clamp(shade, 0.82, 1.08);
		metal = 0.90;
		rough = mix(0.24, 0.12, wet);
		spec = 0.82;
		ao_val = clamp(shade, 0.78, 1.0);
	} else if (part < 10.5) {
		// MAT 10: Matte rubber shoe outsole
		pigment = vec3(0.05, 0.05, 0.055) * clamp(shade, 0.72, 1.02);
		rough = mix(0.90, 0.45, wet);
		spec = mix(0.20, 0.42, wet);
		ao_val = clamp(shade, 0.65, 1.0);
	} else {
		// MAT 11: Full-grain leather (belt, watch strap, leather shoes, jacket collar)
		vec3 orm = texture(leather_orm, UV * vec2(3.5, 3.5)).rgb;
		pigment = leather_tint.rgb * (0.80 + 0.36 * orm.r) * clamp(shade, 0.72, 1.06);
		if (close_detail) {
			vec3 ln = texture(leather_normal, UV * vec2(3.5, 3.5)).rgb * 2.0 - 1.0;
			NORMAL = perturb_normal(NORMAL, pos_dx, pos_dy, uv_dx, uv_dy, ln, 0.62);
		}
		rough = mix(clamp(orm.g, 0.34, 0.56), 0.16, wet);
		spec = mix(0.46, 0.74, wet);
		pigment *= mix(1.0, 0.86, wet);
		ao_val = clamp(orm.r * shade, 0.64, 1.0);
	}

	// Fresnel rim + subtle ground-bounce fill tinted by sunset / night cycle
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(max(1.0 - ndv, 0.0001), 3.6);
	vec3 rim_col = mix(vec3(0.70, 0.78, 0.90), vec3(1.00, 0.62, 0.36), sunset);
	rim_col = mix(rim_col, vec3(0.32, 0.44, 0.68), night);
	float rim_amt = (0.09 + 0.10 * wet) * fres * (part > 1.5 && part < 2.5 ? 1.45 : 1.0);

	// Ground bounce (up-facing vs down-facing in world/view space)
	vec3 world_n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float down_fac = clamp(-world_n.y * 0.5 + 0.5, 0.0, 1.0);
	vec3 bounce_col = mix(vec3(0.10, 0.09, 0.08), vec3(0.03, 0.04, 0.06), night) * down_fac * 0.28;

	ALBEDO = pigment;
	ROUGHNESS = clamp(rough, 0.03, 0.98);
	METALLIC = metal;
	SPECULAR = spec;
	AO = ao_val;
	EMISSION = rim_col * rim_amt * pigment + bounce_col * pigment;
}

void light() {
	vec3 n = normalize(NORMAL);
	vec3 l = normalize(LIGHT);
	vec3 v = normalize(VIEW);
	vec3 h = normalize(l + v);
	float ndl = dot(n, l);
	float ndh = max(0.0, dot(n, h));
	float ndv = max(0.001, dot(n, v));
	vec3 lc = LIGHT_COLOR * ATTENUATION;

	if (v_part < 1.5) {
		// Fake Subsurface Scattering: wrap diffuse + warm reddish terminator band on skin
		float wrap = clamp((ndl + 0.42) / 1.42, 0.0, 1.0);
		float sss_band = smoothstep(-0.32, 0.10, ndl) * smoothstep(0.62, 0.04, ndl);
		vec3 sss_tint = vec3(1.0, 0.34, 0.18) * (0.24 * sss_band);
		DIFFUSE_LIGHT += lc * (wrap + sss_tint) * (1.0 / PI);
		float exp_p = mix(64.0, 8.0, ROUGHNESS * ROUGHNESS);
		float norm_f = (exp_p + 2.0) * 0.125;
		float fres = 0.04 + 0.96 * pow(max(1.0 - max(0.0, dot(v, h)), 0.0001), 5.0);
		SPECULAR_LIGHT += lc * max(0.0, ndl) * pow(max(ndh, 0.0001), exp_p) * norm_f * fres * (SPECULAR_AMOUNT * 1.4) * (1.0 / PI);
	} else if (v_part < 2.5) {
		// Kajiya-Kay dual-highlight anisotropic sheen on hair
		float wrap = clamp((ndl + 0.25) / 1.25, 0.0, 1.0);
		DIFFUSE_LIGHT += lc * wrap * (1.0 / PI);
		vec3 t_base = normalize(v_tangent_view);
		vec3 t1 = normalize(t_base + n * (-0.12 + v_hair_jitter));
		vec3 t2 = normalize(t_base + n * (0.24 + v_hair_jitter));
		float th1 = dot(t1, h);
		float th2 = dot(t2, h);
		float sin1 = sqrt(max(0.0, 1.0 - th1 * th1));
		float sin2 = sqrt(max(0.0, 1.0 - th2 * th2));
		float spec1 = pow(max(sin1, 0.0001), 64.0) * 0.48;
		float spec2 = pow(max(sin2, 0.0001), 20.0) * 0.32;
		float att = smoothstep(-0.15, 0.35, ndl);
		SPECULAR_LIGHT += lc * att * (vec3(1.0, 0.97, 0.94) * spec1 + vec3(0.45, 0.28, 0.18) * spec2) * (0.65 + 0.9 * wet) * (1.0 / PI);
	} else {
		// Energy-conserving PBR diffuse + specular for cloth, leather, rubber, eyes, metal
		float diff = max(0.0, ndl);
		DIFFUSE_LIGHT += lc * diff * (1.0 - METALLIC) * (1.0 / PI);
		float alpha = max(0.04, ROUGHNESS * ROUGHNESS);
		float exp_p = clamp(2.0 / (alpha * alpha) - 2.0, 4.0, 256.0);
		float norm_f = (exp_p + 2.0) * 0.125;
		vec3 f0 = mix(vec3(0.04 * (SPECULAR_AMOUNT * 2.0)), ALBEDO, METALLIC);
		vec3 fres = f0 + (vec3(1.0) - f0) * pow(max(1.0 - max(0.0, dot(v, h)), 0.0001), 5.0);
		float g_vis = 1.0 / (4.0 * max(0.25, ndv * max(0.1, diff)));
		SPECULAR_LIGHT += lc * diff * pow(max(ndh, 0.0001), exp_p) * norm_f * fres * min(g_vis * 2.0, 1.6) * (1.0 / PI);
	}
}
