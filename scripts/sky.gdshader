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

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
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

float fbm2(vec2 p) {
	float v = 0.62 * vnoise(p);
	v += 0.38 * vnoise(p * 2.13 + vec2(3.7, -2.1));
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
	vec3 photo = texture(panorama, uv).rgb;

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

	vec3 rayleigh_day = mix(vec3(0.80, 0.87, 0.95), vec3(0.35, 0.58, 0.92), pow(max(h, 0.0001), 0.52));
	vec3 day = mix(photo * vec3(0.95, 1.0, 1.06), photo * (rayleigh_day * 1.18 + scatter_day * 0.28), 0.36);
	vec3 evening = photo * mix(scatter_sunset * 1.28, vec3(1.25, 0.80, 0.44), clamp(mie_hg * 0.55 + pow(max(illumination, 0.0001), 4.0) * 0.65, 0.0, 1.0));

	// 4-step raymarched Volumetric Clouds (Beer-Powder transmittance + Mie silver lining)
	float cloud_vis = smoothstep(0.03, 0.24, h);
	vec2 wind_off = vec2(TIME * 0.0042, TIME * 0.0020);
	float coverage = mix(0.60, 0.26, clamp(clouds, 0.0, 1.0));
	float transmittance = 1.0;
	vec3 cloud_accum = vec3(0.0);
	float cloud_alpha = 0.0;
	vec2 sun_step = sdir.xz * 0.095;
	if (cloud_vis > 0.005) {
		for (int i = 0; i < 4; i++) {
			float fi = float(i);
			float layer_h = 0.14 + fi * 0.055;
			vec2 cp = (dir.xz / (max(h, 0.09) + layer_h)) * 1.28 + wind_off * (1.0 + fi * 0.16);
			float base_n = fbm2(cp * 1.45 + vec2(fi * 1.7, -fi * 1.1));
			float dens = smoothstep(coverage, coverage + 0.34, base_n) * (0.58 - fi * 0.08);
			if (dens > 0.01) {
				float sun_n = fbm2((cp + sun_step) * 1.45 + vec2(fi * 1.7, -fi * 1.1));
				float sun_dens = smoothstep(coverage, coverage + 0.34, sun_n);
				float beer = exp(-sun_dens * 2.2);
				float powder = 1.0 - exp(-dens * 3.1);
				float lit = clamp(beer * (0.52 + 0.48 * powder) + 0.18 * (fi / 3.0), 0.0, 1.4);
				vec3 c_day = mix(vec3(0.58, 0.66, 0.76), vec3(1.02, 0.98, 0.93), lit);
				vec3 c_dusk = mix(vec3(0.36, 0.28, 0.38), vec3(1.18, 0.64, 0.32), lit);
				vec3 silver_lining = mix(vec3(1.0, 0.95, 0.85), vec3(1.22, 0.72, 0.38), sunset) * (mie_hg * 0.38) * exp(-dens * 1.4);
				vec3 c_step = mix(c_day, c_dusk, sunset) + silver_lining;
				float step_a = dens * 0.52 * cloud_vis;
				cloud_accum += transmittance * c_step * step_a;
				cloud_alpha += transmittance * step_a;
				transmittance *= (1.0 - clamp(step_a, 0.0, 0.92));
			}
		}
	}

	float silver = dot(photo, vec3(0.21, 0.68, 0.11));
	vec3 sun_glow = mix(vec3(1.0, 0.90, 0.72), vec3(1.0, 0.66, 0.34), sunset) * (0.14 * mie_hg + 0.42 * mie_core + 0.95 * mie_sharp + 1.45 * disk);
	vec3 sky_color = mix(day, evening, sunset) + sun_glow * (1.0 - clouds * 0.72);
	float c_blend = clamp(cloud_alpha * mix(0.62, 0.96, clouds), 0.0, 0.94);
	vec3 cloud_final = cloud_alpha > 0.001 ? cloud_accum / cloud_alpha : vec3(0.8);
	sky_color = mix(sky_color, cloud_final, c_blend);

	// Crisp horizon haze + warm forward Mie band
	float horizon = pow(max(1.0 - h, 0.0001), 5.2);
	vec3 haze = mix(vec3(0.72, 0.82, 0.94), vec3(1.0, 0.48, 0.24), sunset);
	sky_color = mix(sky_color, haze, horizon * (0.32 + 0.14 * optical_depth) * (1.0 - clouds * 0.60));
	sky_color += pow(max(illumination, 0.0001), 5.0) * sunset * vec3(0.46, 0.17, 0.05) * (1.0 - clouds);

	// Overcast storm cloud deck
	vec3 overcast = vec3(0.60, 0.67, 0.75) * (0.18 + 0.78 * silver) * (0.68 + 0.32 * (1.0 - h));
	overcast = mix(overcast, overcast * 0.78, c_blend * 0.45);
	sky_color = mix(sky_color, overcast, clouds * 0.90);

	// Deep night indigo sky + horizon glow + subtle Milky Way + twinkling stars
	vec3 night_sky = vec3(0.032, 0.068, 0.135) * (0.42 + 0.58 * silver) + vec3(0.065, 0.046, 0.040) * pow(max(1.0 - h, 0.0001), 8.5);
	night_sky += vec3(0.12, 0.068, 0.045) * horizon;
	float mw_d = (dir.y - 0.42) * 3.2;
	float mw_band = exp(-mw_d * mw_d) * smoothstep(0.1, 0.5, vnoise(vec2(az * 2.2, h * 4.5))) * smoothstep(0.14, 0.5, h);
	night_sky += vec3(0.045, 0.058, 0.095) * mw_band * (1.0 - clouds);
	vec2 stars = vec2(az, asin(clamp(dir.y, -1.0, 1.0))) * 240.0;
	float sparkle = fract(sin(dot(floor(stars), vec2(47.1, 17.3))) * 4137.1);
	float twinkle = 0.78 + 0.22 * sin(TIME * 2.6 + sparkle * 90.0);
	float star_dot = (1.0 - smoothstep(0.04, 0.30, length(fract(stars) - 0.5))) * smoothstep(0.05, 0.38, h) * (1.0 - clouds);
	night_sky += mix(vec3(0.72, 0.80, 1.0), vec3(1.0, 0.88, 0.72), fract(sparkle * 17.0)) * step(0.995, sparkle) * star_dot * twinkle;

	COLOR = mix(night_sky, sky_color, lightness);
}
