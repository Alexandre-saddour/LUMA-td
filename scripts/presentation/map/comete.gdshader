shader_type canvas_item;
render_mode unshaded;

// Le noyau reste centré dans un carré fixe. Horloge du tir et phase propre à chaque boule.
varying vec2 vol;

void vertex() {
	vol = COLOR.rg;
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 5.2;
	float t = vol.x * 17.0 + vol.y * TAU;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	float vague = sin(3.0 * a + 0.85 * sin(t) + r * 4.5);
	float turbulence = sin(5.0 * a - 1.7 * t + 1.5 * vague) + 0.45 * sin(11.0 * a + t + vague);
	float bord = r - 1.04 - 0.043 * turbulence - 0.025 * sin(2.2 * t);
	float couronne = 1.0 - smoothstep(-0.15, 0.05, bord);
	float plasma = r + 0.022 * vague + 0.018 * turbulence;
	vec3 feu = mix(vec3(1.0, 0.16, 0.09), vec3(1.0, 0.64, 0.035), 1.0 - smoothstep(0.80, 1.10, plasma));
	feu = mix(feu, vec3(1.0, 0.95, 0.31), 1.0 - smoothstep(0.51, 0.89, plasma));
	feu = mix(feu, vec3(1.0, 1.0, 0.93), 1.0 - smoothstep(0.46, 0.67, plasma));

	// Deux arcs de lumière se forment puis se dissipent dans l'enveloppe.
	float arc = abs(r - 0.83 + 0.028 * vague);
	float reflet = (1.0 - smoothstep(0.015, 0.082, arc)) * (0.32 + 0.68 * smoothstep(-0.8, 0.55, sin(2.0 * a + 0.7 * t + vague)));
	float filet = abs(bord - 0.14 - 0.05 * sin(7.0 * a + t));
	float eclat = (1.0 - smoothstep(0.0, 0.055, filet)) * smoothstep(0.12, 0.98, sin(4.0 * a - t - r));
	feu += vec3(0.0, 0.41, 0.67) * reflet;
	float halo = exp(-2.7 * max(0.0, bord)) * (1.0 - smoothstep(1.6, 2.55, r));
	vec3 lueur = mix(vec3(1.0, 0.13, 0.16), vec3(1.0, 0.74, 0.10), halo);
	lueur += vec3(0.0, 0.45, 0.46) * eclat;
	COLOR = vec4(mix(lueur, feu, couronne), max(couronne, max(0.77 * halo, eclat)));
}
