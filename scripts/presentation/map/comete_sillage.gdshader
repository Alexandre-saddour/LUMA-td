shader_type canvas_item;
render_mode unshaded;

// R = vie locale de la flamme, G = temps de jeu, B = variation, A = extinction.
varying vec4 trace;

void vertex() {
	trace = COLOR;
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
	float vie = trace.r;
	float age = 1.0 - vie;
	float t = trace.g * 6.0;
	// Les flammes remontent le long de la courbe, sans étirer le bruit au fil du vol.
	float x = UV.x + trace.b * 17.0 + t * 0.54;
	float sortie = smoothstep(0.0, 0.76, UV.x);
	vec2 vent = vec2(x * 1.45, UV.y * 3.2 + trace.b * 7.0);
	float turbulence = bruit(vent) + 0.45 * bruit(vent * 2.45 - vec2(t, 0.0));
	float vague = sin(3.8 * x + 0.9 * turbulence + 2.0 * sin(1.5 * x));
	float y = UV.y + (0.03 + 0.09 * age) * vague + (0.07 + 0.26 * age) * turbulence;
	float epaisseur = (0.41 * vie + 0.055) * (0.55 + 0.45 * sortie) + turbulence * (0.17 + 0.42 * age);
	float flamme = epaisseur - abs(y);

	// Les langues extérieures se détachent en filaments de braise.
	float bord = 0.32 + 0.17 * vie + 0.09 * sin(2.7 * x - t) + 0.13 * turbulence;
	float filet = 0.048 + 0.05 * vie - abs(abs(y) - bord);
	filet -= 0.15 * smoothstep(0.05, 0.80, sin(4.3 * x + y * 4.3 + t));
	float contour = max(flamme, filet) - 0.12 * smoothstep(0.7, 1.0, age);
	float masque = smoothstep(-0.039, 0.03, contour);
	float chaleur = (0.70 + 0.30 * vie) * max(0.0, contour) + 0.035 * turbulence;
	vec3 feu = mix(vec3(1.0, 0.11, 0.22), vec3(1.0, 0.41, 0.015), smoothstep(0.0, 0.09, chaleur));
	feu = mix(feu, vec3(1.0, 0.88, 0.075), smoothstep(0.08, 0.24, chaleur));
	feu = mix(feu, vec3(1.0, 1.0, 0.81), smoothstep(0.235, 0.43, chaleur));
	float halo = exp(-6.0 * max(0.0, -contour)) * (0.18 + 0.55 * vie);
	float alpha = max(masque, halo) * smoothstep(0.0, 0.40, vie) * trace.a * smoothstep(0.0, 0.51, UV.x);
	alpha *= 1.0 - smoothstep(0.76, 1.0, abs(UV.y));
	COLOR = vec4(mix(vec3(1.0, 0.25, 0.09), feu, masque), alpha);
}
