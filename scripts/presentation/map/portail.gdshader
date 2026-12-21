shader_type canvas_item;
render_mode unshaded;

uniform float phase = 0.0;
uniform bool ouvert = true;
uniform float repos : hint_range(0.0, 1.0) = 1.0;
uniform vec2 centre;
uniform vec2 rayons;
uniform float inclinaison;

// Rubans de lumière aux bords doux. Le rayon est mesuré dans le plan de la porte.
vec3 tourbillon(vec2 p, float r, float angle, float souffle) {
	float rotation = 2.0 * phase + 0.14 * sin(3.0 * phase);
	float vague = 0.22 * sin(2.0 * angle + 3.0 * phase - 5.0 * r);
	float spire = angle - rotation - 10.1 * r + vague + 0.32 * sin(6.0 * r - 2.0 * phase);
	float courant = cos(spire);
	float reflet = 0.5 + 0.5 * sin(spire + 1.7 * r);
	float voile = smoothstep(-0.88, 0.86, courant);
	float trait = smoothstep(0.59, 0.82, courant) * (1.0 - smoothstep(0.70, 1.04, r));
	float filet = smoothstep(0.88, 0.98, cos(spire + 2.85 + 0.7 * r)) * smoothstep(0.24, 0.62, r);

	vec3 fond = mix(vec3(0.56, 0.07, 0.41), vec3(1.0, 0.36, 0.43), 0.46 + 0.22 * p.y + 0.32 * reflet);
	fond = mix(fond, vec3(1.0, 0.44, 0.68), voile * 0.88);
	fond = mix(fond, vec3(1.0, 0.81, 0.76), trait * (0.66 + 0.25 * souffle));
	fond = mix(fond, vec3(1.0, 0.68, 0.51), filet * (0.53 + 0.38 * sin(angle - phase)));
	float crete = smoothstep(0.945, 0.998, cos(spire - 0.56));
	fond += vec3(0.33, 0.26, 0.15) * crete * (0.5 + 0.5 * sin(r * 14.0 - phase * 4.0));
	float coeur = 1.0 - smoothstep(0.0, 0.42 + 0.08 * souffle, r);
	fond = mix(fond, vec3(1.0, 0.65, 0.70), coeur * 0.52);
	fond += vec3(0.27, 0.32, 0.22) * exp(-r * r * 34.0);
	vec2 eclat = sqrt(abs(p));
	float etoile = 1.0 - smoothstep(0.38, 0.58, eclat.x + eclat.y + 0.08 * cos(4.0 * phase));
	fond = mix(fond, vec3(1.0, 1.0, 0.92), etoile);
	return mix(fond, vec3(1.0, 0.55, 0.27), smoothstep(0.74, 1.02, r) * 0.78);
}

void fragment() {
	// L'ouverture peinte est une ellipse inclinée. Conserver le contour et les pierres.
	vec2 p = UV / TEXTURE_PIXEL_SIZE - centre;
	p.x += p.y * inclinaison;
	p /= rayons;
	float r = length(p);
	if (!ouvert) {
		float gris = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
		COLOR.rgb = mix(vec3(0.03, 0.07, 0.22), vec3(0.57, 0.78, 0.94), gris);
	} else if (r < 1.75) {
		float angle = atan(p.y, p.x + 0.00001);
		float souffle = 0.5 + 0.5 * sin(phase * 2.0);
		if (r < 1.03) {
			vec3 vortex = tourbillon(p, r, angle, souffle);
			float masque = 1.0 - smoothstep(0.94, 1.03, r);
			COLOR.rgb = mix(COLOR.rgb, vortex, masque * (0.79 + 0.17 * repos));
		}
		// Les deux étoiles laissent des sillons qui se fondent dans la spirale.
		float retard = mod(phase - 0.84 - angle, PI);
		float arc = pow(abs(cos(retard)), 5.0);
		float queue = 1.0 - smoothstep(0.0, 1.84, retard);
		float ecart = abs(r - (0.82 + 0.30 * queue));
		float trace = 1.0 - smoothstep(0.0, 0.028 + 0.028 * queue, ecart);
		float bord = 1.0 - smoothstep(0.0, 0.34 + 0.12 * souffle, abs(r - 1.07));
		float fil = 1.0 - smoothstep(0.0, 0.048, abs(r - 1.01));
		float lumiere = bord * (0.10 + 0.12 * souffle + 0.6 * arc) + fil * (0.42 + 0.58 * arc);
		lumiere += 1.6 * trace * queue;
		COLOR.rgb += vec3(0.37, 0.36, 0.38) * lumiere * (0.42 + 0.58 * repos);
	}
}
