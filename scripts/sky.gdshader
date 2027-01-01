shader_type sky;
uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform float sunset = 0.0;
uniform float lightness = 1.0;
uniform float clouds = 0.1;
uniform float rural_mix = 0.0;
uniform vec3 sun_dir = vec3(-0.44, 0.41, -0.8);

vec3 safe_norm(vec3 v) {
	float len2 = dot(v, v);
	return len2 > 0.000001 ? v * inversesqrt(len2) : vec3(0.0, 1.0, 0.0);
}

float hash21(highp vec2 p) {
	highp vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(highp vec2 p) {
	highp vec2 i = mod(floor(p), 289.0);
	highp vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm2(highp vec2 p) {
	float v = 0.62 * vnoise(p);
	v += 0.38 * vnoise(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.13 + vec2(3.7, -2.1));
	return v;
}

// Henyey-Greenstein Mie phase function (g = 0.76)
float hg_phase(float mu, float g) {
	float g2 = g * g;
	float denom = max(1.0 + g2 - 2.0 * g * mu, 0.025);
	return (1.0 - g2) / (4.0 * 3.14159265 * pow(denom, 1.5));
}

void sky() {
	vec3 dir = safe_norm(EYEDIR);
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 sdir = safe_norm(sun_dir);
	float az = atan(dir.x, abs(dir.x) + abs(dir.z) < 1e-5 ? 1.0 : -dir.z);
	vec2 uv = vec2(az / 6.2831853 + 0.146, clamp(0.57 - asin(clamp(dir.y, -1.0, 1.0)) * 0.367, 0.019, 0.973));
	// Explicit LOD avoids a coarse mip stripe at atan's +/-PI discontinuity.
	// Crossfade overlapping ends of the non-tileable photograph in sky only.
	float u = fract(uv.x);
	float overlap = 0.045;
	vec3 photo = textureLod(panorama, vec2(u * (1.0 - overlap), uv.y), 0.0).rgb;
	if (u < overlap) {
		vec3 tail = textureLod(panorama, vec2(1.0 - overlap + u * (1.0 - overlap), uv.y), 0.0).rgb;
		photo = mix(tail, photo, smoothstep(0.0, overlap, u));
	}

	// Beyond urban hubs, blend city skyline smoothly into open Rayleigh horizon haze.
	float band = 1.0 - smoothstep(0.055, 0.245, h);
	vec3 open_horizon = mix(vec3(0.74, 0.82, 0.88), vec3(0.44, 0.66, 0.86), smoothstep(0.0, 0.26, h));
	photo = mix(photo, open_horizon, band * rural_mix);

	// Rayleigh + Henyey-Greenstein Mie optical-depth atmospheric scattering
	float mu = dot(dir, sdir);
	float illumination = clamp(mu, 0.0, 1.0);
	float optical_depth = exp(-h * 3.1);
	float rayleigh_phase = 0.75 * (1.0 + mu * mu);
	vec3 rayleigh_beta = vec3(0.24, 0.48, 0.88);
	vec3 scatter_day = rayleigh_beta * rayleigh_phase * (0.48 + 0.58 * optical_depth);
	vec3 scatter_sunset = mix(vec3(0.95, 0.42, 0.18), vec3(0.18, 0.24, 0.46), smoothstep(0.0, 0.58, h));
	float mie_hg = min(hg_phase(mu, 0.76) * 0.42, 2.2);
	float mie_core = pow(max(illumination, 0.0001), 48.0);
	float mie_sharp = pow(max(illumination, 0.0001), 260.0);
	float disk = smoothstep(0.99986, 0.99993, illumination);

	// Keep the skyline and low photographic cloud bank. Fade the panorama
	// before the zenith so its top edge cannot pinch around the pole.
	float upper = smoothstep(0.035, 0.52, h);
	float clear_air = 1.0 - smoothstep(0.035, 0.98, clouds);
	vec3 gradient = mix(vec3(0.77, 0.89, 0.98), vec3(0.35, 0.71, 0.96), smoothstep(0.0, 0.42, h));
	gradient = mix(gradient, vec3(0.145, 0.52, 0.90), smoothstep(0.40, 1.0, h));
	gradient += scatter_day * 0.055;
	float photo_white = smoothstep(0.66, 0.93, min(photo.r, photo.g));
	float blue_mix = upper * (0.86 - 0.44 * photo_white) * clear_air;
	vec3 day = mix(photo * vec3(0.98, 1.01, 1.045), gradient, blue_mix);
	day = mix(day, gradient, smoothstep(0.80, 0.995, h) * clear_air);
	vec3 evening = photo * mix(scatter_sunset * 1.28, vec3(1.25, 0.80, 0.44), clamp(mie_hg * 0.55 + pow(max(illumination, 0.0001), 4.0) * 0.65, 0.0, 1.0));

	// One drifting cloud field with broad lobes and finer broken edges.
	// Sample toward the sun for self-shading instead of marching four layers.
	float cloud_vis = smoothstep(0.075, 0.32, h);
	float c_blend = 0.0;
	vec3 cloud_final = vec3(0.0);
	if (cloud_vis > 0.005 && lightness > 0.028) {
		highp vec2 wind_off = vec2(0.0028, 0.0013) * TIME;
		highp vec2 cp = (dir.xz * (0.90 / (h + 0.14)) + wind_off) * 1.45 + vec2(4.27, 8.62);
		float coverage = mix(0.49, 0.26, clamp(clouds, 0.0, 1.0));
		float field = fbm2(cp);
		float detail = fbm2(cp * 5.3 + vec2(1.7, 4.1)) - 0.5;
		float density = smoothstep(coverage, coverage + 0.25, field + 0.24 * detail);
		if (density > 0.001) {
			float toward_sun = fbm2(cp + sdir.xz * 0.16);
			float edge = clamp(0.5 + 3.4 * (field - toward_sun), 0.0, 1.0);
			float lit = clamp(0.37 + 0.68 * edge - 0.16 * density + 0.17 * detail, 0.0, 1.0);
			vec3 sunlit = mix(vec3(0.72, 0.79, 0.87), vec3(1.06, 1.05, 1.02), lit);
			vec3 dusk = mix(vec3(0.36, 0.28, 0.38), vec3(1.18, 0.64, 0.32), lit);
			cloud_final = mix(sunlit, dusk, sunset);
			cloud_final += vec3(1.0, 0.90, 0.72) * (0.19 * mie_hg * (1.0 - density));
			c_blend = clamp(cloud_vis * density * mix(0.88, 0.97, clouds), 0.0, 0.97);
		}
	}

	float silver = dot(photo, vec3(0.21, 0.68, 0.11));
	vec3 sun_glow = mix(vec3(1.0, 0.90, 0.72), vec3(1.0, 0.66, 0.34), sunset) * (0.10 * mie_hg + 0.32 * mie_core + 0.78 * mie_sharp + 1.45 * disk);
	vec3 sky_color = mix(day, evening, sunset) + sun_glow * (1.0 - clouds * 0.72);
	sky_color = mix(sky_color, cloud_final, c_blend);

	// Crisp horizon haze + warm forward Mie band
	float horizon = pow(max(1.0 - h, 0.0001), 5.2);
	vec3 haze = mix(vec3(0.72, 0.82, 0.94), vec3(1.0, 0.48, 0.24), sunset);
	sky_color = mix(sky_color, haze, horizon * (0.32 + 0.14 * optical_depth - 0.19 * clear_air * (1.0 - sunset)) * (1.0 - clouds * 0.60));
	sky_color += pow(max(illumination, 0.0001), 5.0) * sunset * vec3(0.46, 0.17, 0.05) * (1.0 - clouds);

	// Overcast storm cloud deck
	vec3 overcast = vec3(0.60, 0.67, 0.75) * (0.18 + 0.78 * silver) * (0.68 + 0.32 * (1.0 - h));
	overcast = mix(overcast, overcast * 0.78, c_blend * 0.45);
	sky_color = mix(sky_color, overcast, clouds * 0.90);

	if (lightness < 1.0) {
		// Deep night indigo sky + horizon glow + subtle Milky Way + twinkling stars
		vec3 night_sky = vec3(0.032, 0.068, 0.135) * (0.42 + 0.58 * silver) + vec3(0.065, 0.046, 0.040) * pow(max(1.0 - h, 0.0001), 8.5);
		night_sky += vec3(0.12, 0.068, 0.045) * horizon;
		float mw_d = (dir.y - 0.42) * 3.2;
		float mw_band = exp(-mw_d * mw_d) * smoothstep(0.1, 0.5, vnoise(dir.xz * 2.2 + vec2(0.0, h * 4.5))) * smoothstep(0.14, 0.5, h);
		night_sky += vec3(0.045, 0.058, 0.095) * mw_band * (1.0 - clouds);
		vec2 stars = dir.xz * (305.0 / (1.0 + h));
		float sparkle = fract(sin(dot(floor(stars), vec2(47.1, 17.3))) * 4137.1);
		float twinkle = 0.78 + 0.22 * sin(TIME * 2.6 + sparkle * 90.0);
		float star_dot = (1.0 - smoothstep(0.04, 0.30, length(fract(stars) - 0.5))) * smoothstep(0.05, 0.38, h) * (1.0 - clouds);
		night_sky += mix(vec3(0.72, 0.80, 1.0), vec3(1.0, 0.88, 0.72), fract(sparkle * 17.0)) * step(0.995, sparkle) * star_dot * twinkle;
		sky_color = mix(night_sky, sky_color, lightness);
	}
	COLOR = sky_color;
}
