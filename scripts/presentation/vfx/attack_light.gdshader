shader_type canvas_item;
render_mode unshaded, blend_add;

// R: progression, G: motif, B: variation par tir, A: intensité.
varying vec4 params;
varying flat float red;
void vertex() {
	params = COLOR;
	red = UV.x < 0.0 ? 1.0 : 0.0;
	UV.x += 2.0 * red;
}

float square(float x) {
	return x * x;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

float turbulence(vec2 p) {
	return 0.57 * noise(p) + 0.28 * noise(p * 2.1 + 3.2) + 0.15 * noise(p * 4.3);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float age = params.r;
	int kind = int(floor(params.g * 12.0 + 0.5));
	float seed = params.b * 17.0;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	float core = exp(-40.0 * r * r);
	float halo = exp(-5.3 * r * r);
	vec3 hue = vec3(0.75, 1.0, 0.24);
	float light = core + 0.22 * halo;
	float white = core;

	if (kind == 0) {
		// Luciole : étoile iridescente à quatre pointes.
		float flare = abs(p.x) * abs(p.y);
		float rays = exp(-54.0 * flare - 2.2 * r);
		light += 0.55 * rays;
		hue = mix(vec3(0.30, 1.0, 0.32), vec3(1.0, 0.82, 0.18), 0.5 + 0.5 * cos(a * 2.0));
	} else if (kind == 1) {
		// Flash de canon : cône chaud et couronne comprimée.
		float corona = exp(-square((r - 0.36 - age * 0.25) * 13.0));
		float petals = 0.64 + 0.36 * cos(5.0 * a + seed + r * 9.0);
		hue = vec3(1.0, 0.26, 0.10);
		light = core * 1.3 + 0.48 * halo + corona * petals * 0.38;
		white = core + 0.20 * corona;
	} else if (kind == 2) {
		hue = vec3(0.37, 0.73, 1.0);
		float streak = exp(-48.0 * abs(p.y) - 2.0 * abs(p.x)) + exp(-70.0 * abs(p.x) - 7.0 * abs(p.y));
		light += streak * 0.65;
		white += streak * 0.35;
	} else if (kind == 3) {
		hue = mix(vec3(0.18, 0.37, 1.0), vec3(0.22, 1.0, 1.0), 0.5 + 0.5 * cos(a * 3.0 + seed));
		float spike = pow(abs(cos(a * 3.0 + r * 2.0)), 12.0) * exp(-3.5 * r);
		light += 0.52 * spike + 0.23 * halo;
	} else if (kind == 4 || kind == 6) {
		// Noyaux liquides : ménisque brillant et caustiques internes.
		float wave = sin(a * 3.0 - age * 13.0 + seed) * 0.035 + sin(a * 7.0 + age * 9.0) * 0.018;
		float rim = exp(-square((r - 0.43 - wave) * 18.0));
		float body = 1.0 - smoothstep(0.32, 0.49, r - wave);
		float caustic = 0.5 + 0.5 * sin(r * 19.0 + 4.0 * sin(a * 3.0 + age * 10.0));
		hue = kind == 6 ? vec3(0.43, 1.0, 0.09) : vec3(1.0, 0.46, 0.10);
		light = 0.35 * halo + 0.46 * body + 0.65 * rim + body * caustic * 0.19;
		white = 0.65 * exp(-30.0 * dot(p + vec2(0.10, 0.14), p + vec2(0.10, 0.14))) + 0.50 * rim;
	} else if (kind == 5 || kind == 9) {
		// Déflagration volumétrique, échantillonnée dans un champ de bruit.
		vec2 q = p * vec2(1.0, 1.12);
		q.y += age * 0.19;
		float density = turbulence(q * 5.2 + vec2(seed, age * 2.4));
		float envelope = 0.85 - length(q) + 0.23 * (density - 0.5);
		float flame = smoothstep(0.03, 0.34, envelope) * smoothstep(0.27, 0.75, density);
		float heat = smoothstep(0.10, 0.68, envelope) * (1.0 - age * 0.65);
		hue = mix(vec3(1.0, 0.13, 0.035), vec3(1.0, 0.64, 0.11), heat);
		light = flame * (0.50 + 0.45 * heat) + halo * 0.24;
		white = heat * heat * flame * (kind == 9 ? 0.84 : 0.48);
	} else if (kind == 7) {
		// Décharge violette, pointes électriques.
		hue = vec3(0.56, 0.32, 1.0);
		float bolt = pow(abs(cos(5.0 * a + r * 8.0 + seed)), 16.0) * exp(-2.2 * r);
		light += 0.48 * bolt + 0.22 * halo;
	} else if (kind == 8) {
		hue = mix(vec3(1.0, 0.16, 0.56), vec3(1.0, 0.60, 0.52), 0.5 + 0.5 * cos(a * 5.0 - age * 4.0));
		float petals = exp(-square((r - 0.25 - 0.12 * cos(a * 5.0 + seed)) * 14.0));
		light += 0.48 * petals + 0.14 * halo;
	}
	if (red > 0.5) {
		hue = vec3(1.0, 0.025, 0.04);
		white *= 0.48;
	}
	float edge = 1.0 - smoothstep(0.67, 1.0, r);
	COLOR = vec4(mix(hue, vec3(1.0, 0.99, 0.91), clamp(white, 0.0, 1.0)),
		clamp(light * params.a * edge, 0.0, 1.0));
}
