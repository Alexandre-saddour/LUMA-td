// La section du faisceau varie le long du trajet. L'horloge du tir est en secondes.
vec4 max_beam(float x, float y, vec4 data, float motif) {
	float t = data.r;
	float k = floor(data.g * 3.0 + 0.5);
	float phase = data.b * TAU;
	float d = abs(y);
	float edge = smoothstep(0.0, 0.014, x) * (1.0 - smoothstep(0.986, 1.0, x));
	float env = sin(PI * x);
	vec3 rgb;
	float opacity;
	if (k < 1.5) {
		// Diamants de Mach dans le sillage de l'obus.
		float u = min(1.0, t / 0.094) - x;
		float fade = smoothstep(-0.01, 0.018, u) * (1.0 - smoothstep(0.086, 0.234, t));
		float w = 0.14 + 0.26 * u;
		float shock = abs(fract(4.5 * u) - 0.5) * 2.0;
		float flame = d + 0.022 * sin(x * 35.0 + phase + 12.0 * y);
		float a = band(flame - (0.49 + 0.27 * shock) * w, 0.042);
		float b = band(flame - 0.19 - 0.59 * u, 0.018) * (1.0 - u);
		float core = band(flame, w * (0.19 + 0.44 * shock));
		rgb = mix(vec3(0.97, 0.018, 0.08), vec3(1.0, 0.55, 0.04), a + b);
		rgb = mix(rgb, vec3(1.0, 0.99, 0.72), core);
		opacity = fade * (0.88 * exp(-4.3 * d) + core + a + b) * (1.0 - smoothstep(0.38, 1.2, u));
	} else {
		// Deux brins de plasma et un courant de retour, sur des plans différents.
		float life = 1.0 - smoothstep(0.082, 0.39, t);
		float hot = 1.0 - smoothstep(0.042, 0.211, t);
		float a = x * 5.0 * PI - t * 30.0 + phase;
		float twist = sin(a) * (0.47 + 0.24 * (1.0 - hot)) * (0.45 + 0.55 * env);
		float w = d - abs(twist);
		float plasma = 0.066 + 0.077 * hot + 0.013 * sin(59.0 * x + 7.0 * y + t * 32.0);
		float coil = band(w, 0.051);
		float inner = band(d, plasma * hot);
		float charge = 0.5 + 0.5 * sin(a * 2.0);
		float arc = band(abs(y + twist) - 0.113 - 0.035 * sin(x * 90.0 + phase), 0.014);
		float front = smoothstep(-0.2, 0.2, sin(a * 2.0) * y);
		vec3 hue = mix(vec3(0.04, 0.84, 1.0), vec3(0.81, 0.11, 1.0), step(0.0, twist * y));
		rgb = mix(vec3(0.12, 0.05, 0.9), hue, exp(-5.0 * abs(w)) + 0.65 * arc);
		rgb += vec3(0.1, 0.8, 0.7) * exp(-5.1 * d);
		rgb = mix(rgb, vec3(0.75, 1.0, 1.0), inner * (1.0 - 0.75 * coil * front));
		rgb += vec3(0.61, 0.62, 0.88) * (band(w, 0.019) * charge + band(d, plasma * 0.49 * hot));
		opacity = life * (inner + coil + 0.78 * arc + 0.52 * exp(-8.0 * abs(w)) + 0.99 * exp(-5.4 * d));
		if (motif > 1.5) {
			// L'impulsion se déplace vers le mur, puis repart en or.
			float travel = motif > 3.5 ? 0.065 : (motif > 2.5 ? 0.17 : 0.13);
			float lag = t / travel - x;
			opacity *= smoothstep(-0.02, 0.012, lag);
			vec3 wire = motif > 3.5 ? vec3(0.0, 0.96, 0.84) : (motif > 2.5 ? vec3(1.0, 0.39, 0.035) : vec3(0.5, 0.2, 1.0));
			rgb = mix(rgb, wire, 0.72 * (1.0 - inner));
			rgb += 0.56 * exp(-10.0 * abs(lag)) * exp(-6.0 * d);
		}
	}
	return vec4(rgb, clamp(opacity, 0.0, 1.0) * edge * data.a * (1.0 - smoothstep(0.84, 1.0, d)));
}
