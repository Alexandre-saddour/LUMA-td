shader_type canvas_item;
render_mode unshaded;

// R: progression, G: famille de surface, B: variation, A: opacité.
varying vec4 params;
void vertex() {
	params = COLOR;
}

float line(float d, float width) {
	float aa = min(0.03, max(fwidth(d) * 0.52, width * 0.32));
	return 1.0 - smoothstep(width * 0.67 - aa, width * 0.67 + aa, abs(d));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 f = fract(p);
	vec2 i = floor(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	float f = params.r;
	float seed = params.b * 6.28318;
	int kind = int(floor(params.g * 6.0 + 0.5));
	vec3 base = vec3(0.12, 0.22, 0.04);
	vec3 glow = vec3(0.74, 1.0, 0.23);
	float fill = 0.0;
	float bright = 0.0;
	if (kind == 0) {
		// La flaque se stabilise, bouillonne et s’évapore à sa vraie portée.
		float grow = 0.28 + 0.67 * (1.0 - pow(1.0 - min(1.0, f * 9.0), 3.0));
		float w = 0.018 * sin(a * 7.0 + seed + f * 9.0) + 0.012 * sin(a * 11.0 - f * 7.0);
		float d = r - grow - w;
		float inside = 1.0 - smoothstep(-0.02, 0.01, d);
		float flow = noise(p * 7.0 + vec2(f * 2.0, sin(f * 3.0)));
		float caustic = line(sin(flow * 16.0 + f * 5.0), 0.25);
		float eddy = line(sin(29.0 * r - a * 2.0 - f * 14.0 + flow * 3.0), 0.15);
		float pulse = fract(f * 4.0);
		float tide = line(r - pulse * 0.94, 0.039) * (1.0 - pulse);
		fill = inside * (0.54 + 0.20 * flow);
		bright = line(d + 0.016, 0.028) * 0.85 + inside * (0.22 * caustic + 0.25 * eddy +
			0.27 * tide + 0.39 * exp(-12.0 * abs(d + 0.07)));
		base = mix(vec3(0.02, 0.38, 0.16), vec3(0.41, 0.75, 0.04), flow);
		glow = vec3(0.85, 1.0, 0.32);
	} else if (kind == 1) {
		// IEM : front d’onde, grille hexagonale et segments de circuit.
		float wave = 0.96 * (1.0 - pow(1.0 - min(1.0, f * 3.4), 2.8));
		float field = (1.0 - smoothstep(wave - 0.07, wave + 0.015, r));
		float hex = max(abs(p.x), dot(abs(p), vec2(0.5, 0.866025)));
		float scan = 0.5 + 0.5 * cos(29.0 * hex - f * 24.0);
		float circuits = line(fract(hex * 5.0 + 0.01) - 0.5, 0.067);
		float spokes = line(sin(6.0 * a + 0.21 * sin(r * 32.0)), 0.072);
		float dash = smoothstep(-0.25, 0.25, sin(a * 24.0 - f * 8.0));
		float gate = smoothstep(-0.35, 0.9, cos(6.0 * a + 0.72 * sin(r * 11.0)));
		float ring = line(r - wave, 0.021) * (1.0 - smoothstep(0.25, 0.69, f));
		float edge = exp(-24.0 * abs(r - wave + 0.036));
		float signal = (circuits * (0.18 + 0.68 * scan) * (1.0 - 0.63 * gate) + 0.36 * spokes);
		base = mix(vec3(0.23, 0.05, 0.68), vec3(0.57, 0.13, 1.0), scan);
		glow = mix(vec3(0.48, 0.65, 1.0), vec3(0.68, 0.97, 1.0), dash);
		fill = field * (0.15 + 0.11 * gate + 0.37 * edge);
		bright = ring + field * (signal + 0.47 * edge) + line(r - 0.90, 0.014) * dash * field * 0.76;
		glow += vec3(0.31, 0.28, 0.15) * ring;
	} else if (kind == 2) {
		// Inhibition : rosace à deux couronnes, bord nacré et vague de rappel.
		float grow = 0.95 * (1.0 - pow(1.0 - min(1.0, f * 3.4), 3.0));
		float inside = 1.0 - smoothstep(grow - 0.01, grow + 0.02, r);
		float phi = 6.0 * a - f * 4.0 + seed + (r - 0.36) * 1.4;
		float petal = 0.54 + 0.32 * cos(phi);
		float bud = 0.33 - 0.19 * cos(phi + f * 4.5);
		float d = abs(r - petal);
		float d2 = abs(r - bud);
		float frost = exp(-21.0 * d) + 0.64 * exp(-27.0 * d2);
		float silk = (0.5 + 0.5 * cos(2.0 * phi + 7.0 * r + 6.0 * f)) * (1.0 - smoothstep(petal - 0.19, petal, r));
		float edge = line(r - grow, 0.015);
		float ripple = line(r - (0.95 - f * 0.79), 0.012);
		float lace = 0.90 * line(d, 0.016) + 0.76 * line(d2, 0.014);
		float glint = smoothstep(-0.68, 0.95, sin(3.0 * a - f * 9.0 + 14.0 * r));
		base = mix(vec3(0.76, 0.04, 0.40), vec3(1.0, 0.30, 0.46), silk);
		glow = mix(vec3(1.0, 0.31, 0.61), vec3(1.0, 0.93, 0.65), glint);
		fill = inside * (0.10 + 0.29 * silk + 0.39 * frost + 0.21 * exp(-15.0 * abs(grow - r)));
		bright = inside * (lace + 0.28 * frost + 0.37 * ripple) + edge * (0.41 + 0.53 * glint);
	} else if (kind == 3) {
		// Onde de percussion et poussière charbonnée.
		float wave = 0.96 * (1.0 - pow(1.0 - min(1.0, f * 3.2), 3.0));
		float rough = noise(p * 13.0 + seed);
		base = vec3(0.25, 0.12, 0.09);
		glow = vec3(1.0, 0.64, 0.24);
		fill = (1.0 - smoothstep(0.3, 0.96, r)) * (0.17 + rough * 0.32);
		bright = line(r - wave, 0.036) * (1.0 - smoothstep(0.25, 0.68, f)) +
			line(r - wave * 0.77, 0.016) * 0.48 * (1.0 - f);
	} else if (kind == 4) {
		// Le mortier désigne son centre de chute pendant son vol.
		base = vec3(0.27, 0.11, 0.06);
		glow = vec3(1.0, 0.71, 0.28);
		float dash = smoothstep(-0.3, 0.3, cos(a * 12.0 + f * 4.0));
		float closing = 0.93 - 0.70 * f;
		fill = 0.09 * (1.0 - smoothstep(0.85, 0.96, r));
		bright = 0.95 * line(r - 0.94, 0.025) * dash + 0.82 * line(r - closing, 0.025)
			+ 0.93 * line(sin(2.0 * a), 0.05) * smoothstep(0.65, 0.78, r);
	}
	float mask = 1.0 - smoothstep(0.965, 1.0, r);
	COLOR = vec4(mix(base, glow, clamp(bright, 0.0, 1.0)),
		clamp(fill + bright, 0.0, 1.0) * mask * params.a);
}
