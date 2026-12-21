shader_type canvas_item;
render_mode unshaded;

// Poudreuse entraînée de gauche à droite. Chaque nappe dérive à sa propre
// vitesse et contourne le socle. Le disque est projeté par la carte.
float nappe(vec2 p, float t, float phase) {
	float x = p.x * 4.5 - t;
	float y = p.y * 19.0 + phase + 1.65 * sin(x * 0.6 + phase + p.y * 3.0);
	y += 0.6 * sin(1.4 * x + 0.62 * y) + 0.32 * sin(p.x * 7.0 - t * 1.5 + phase);
	float onde = 0.5 + 0.5 * cos(y);
	float voile = onde * onde;
	float eclaircie = smoothstep(-0.74, 0.88, sin(x + p.y * 4.0 + phase + 0.65 * sin(y * 2.0)));
	return eclaircie * (0.32 * voile + 0.62 * pow(onde, 13.0) + 0.34 * pow(onde, 90.0));
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.04;
	float r = length(p);
	if (r > 1.015) {
		discard;
	}
	// Deux canaux pour conserver un défilement fluide même en vitesse lente.
	float t = (COLOR.r * 255.0 + COLOR.g) * (TAU / 255.0);
	vec2 q = p;
	q.y += p.x * 0.14 - p.y * 0.45 * exp(-4.2 * dot(p, p));
	float vent = nappe(q, t * 10.0, 0.0) + 0.63 * nappe(q * vec2(1.38, 1.71), t * 20.0, 3.1);
	float a = atan(p.y, p.x + 0.00001);
	float vrille = a * 4.0 - t * 5.0 + 1.2 * sin(3.0 * a + t * 2.0);
	float criniere = 0.5 + 0.5 * sin(vrille);
	float trace = r - 0.91 - 0.042 * cos(3.0 * a - t * 6.0);
	float ruban = exp(-72.0 * abs(trace)) + 0.45 * exp(-99.0 * abs(trace + 0.045));
	float brume = 0.32 * exp(-6.0 * abs(r - 0.86)) * (0.55 + 0.45 * criniere);
	float bord = 1.0 - smoothstep(0.82, 1.01, r);
	float filet = 0.57 * exp(-100.0 * abs(r - 0.984)) * (0.25 + 0.75 * criniere);
	float eclat = (0.65 * vent + 0.32 * ruban * criniere + brume) * bord;
	vec3 teinte = mix(vec3(0.095, 0.45, 0.91), vec3(0.29, 0.9, 1.0), smoothstep(0.0, 0.65, eclat + brume));
	teinte = mix(teinte, vec3(0.93, 1.0, 1.0), smoothstep(0.19, 1.05, eclat + filet));
	float alpha = filet + 0.18 * bord + eclat * (0.56 + 0.18 * COLOR.b);
	COLOR = vec4(teinte, min(0.94, alpha) * COLOR.a);
}
