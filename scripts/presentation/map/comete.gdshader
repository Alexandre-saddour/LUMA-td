shader_type canvas_item;
render_mode unshaded;

// Chaque rectangle porte sa propre longueur de flamme et sa phase d'animation.
varying vec2 vol;

void vertex() {
	vol = COLOR.rg;
}

float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 n = dot(i, vec2(1.0, 57.0)) + vec4(0.0, 1.0, 57.0, 58.0);
	vec4 v = fract(sin(n) * 43758.5453);
	return mix(mix(v.x, v.y, f.x), mix(v.z, v.w, f.x), f.y) - 0.5;
}

void fragment() {
	vec2 p = (UV - vec2(0.70, 0.5)) * vec2(8.4, 4.8);
	float t = vol.y * TAU;
	float r = length(p);
	float x = max(0.0, -p.x);
	float s = clamp(x / (0.32 + 5.2 * vol.x), 0.0, 1.0);
	// Les langues de feu se séparent dans le sillage de la sphère.
	vec2 vent = vec2(p.x * 1.7 + t, p.y * 3.2);
	float turbulence = bruit(vent) + 0.42 * bruit(vent * 2.4);
	float y = p.y + s * (0.34 * sin(3.2 * x - t) + 0.55 * turbulence);
	float epaisseur = (1.0 - s) * (1.06 + turbulence * 0.65);
	float flamme = epaisseur - abs(y);
	float filet = 0.24 * (1.0 - s) - abs(abs(y + 0.1 * sin(vent.x)) - 0.88 + 0.68 * s);
	flamme = max(flamme, filet) - smoothstep(0.70, 1.0, s) * 0.18;
	flamme = mix(-1.0, flamme, smoothstep(0.0, 0.55, x));
	float contour = max(flamme, 1.08 - r + 0.12 * turbulence);
	vec3 feu = mix(vec3(0.96, 0.10, 0.24), vec3(1.0, 0.43, 0.03), smoothstep(-0.02, 0.22, contour));
	feu = mix(feu, vec3(1.0, 0.93, 0.25), smoothstep(0.18, 0.58, contour));
	feu = mix(feu, vec3(1.0, 1.0, 0.92), smoothstep(0.56, 0.95, contour));
	// Couronne d'or, reflets tournants et cœur blanc.
	float angle = atan(p.y, p.x + 0.00001);
	float tour = sin(3.0 * angle - t + 5.2 * r);
	float anneau = abs(r - 0.86 - 0.038 * tour);
	feu += vec3(0.07, 0.5, 0.45) * (1.0 - smoothstep(0.02, 0.13, anneau)) * (0.69 + 0.31 * tour);
	feu = mix(feu, vec3(1.0, 1.0, 0.89), 1.0 - smoothstep(0.32, 0.73, r - 0.04 * tour));
	float halo = exp(-2.2 * abs(contour)) + 0.44 * exp(-0.8 * r * r);
	float alpha = smoothstep(-0.1, 0.06, contour);
	vec3 braise = mix(vec3(1.0, 0.17, 0.12), vec3(1.0, 0.60, 0.05), clamp(halo, 0.0, 1.0));
	float bord = 1.0 - smoothstep(0.38, 0.5, max(abs(UV.y - 0.5), abs(UV.x - 0.5)));
	COLOR = vec4(mix(braise, feu, alpha), max(alpha, 0.64 * halo) * bord);
}
