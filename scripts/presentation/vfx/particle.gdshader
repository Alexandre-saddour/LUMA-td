shader_type canvas_item;
render_mode unshaded;

#include "rank_five/couronne.gdshaderinc"

void vertex() {
	if (abs(UV.y) > 1.0) {
		couronne(VERTEX, UV, COLOR, true);
	}
}

// Les petites formes gardent un cœur contrasté sur les chemins clairs.
float surface(float d) {
	float aa = max(0.012, fwidth(d) * 0.56);
	return 1.0 - smoothstep(-aa, aa, d);
}

void fragment() {
	float motif = floor(UV.x * 0.5);
	vec2 p = (UV - vec2(motif * 2.0, 0.0)) * 2.0 - 1.0;
	vec2 q = abs(p);
	float r = length(p);
	vec3 rgb = COLOR.rgb;
	float opacity = 0.0;
	float light = 0.0;
	if (motif < 0.5) {
		// Éclat étiré, effilé vers l'arrière.
		float d = abs(p.y) - 0.47 * (1.0 + p.x) * (1.0 - smoothstep(0.46, 1.0, p.x));
		opacity = surface(d) * (1.0 - smoothstep(0.86, 1.0, q.x));
		light = 0.75 * surface(d + 0.38);
	} else if (motif < 1.5) {
		float d = sqrt(q.x) + sqrt(q.y);
		opacity = max(surface(d - 0.96), exp(-4.6 * r * r) * 0.58) * (1.0 - smoothstep(0.81, 0.98, r));
		light = surface(d - 0.74);
	} else if (motif < 2.5) {
		// Bulle avec ménisque, contre-jour et double reflet.
		float rim = smoothstep(0.54, 0.8, r);
		opacity = surface(r - 0.88) * (0.62 + 0.38 * rim);
		rgb *= 0.76 + 0.28 * p.y + 0.55 * rim;
		light = surface(length(p + vec2(0.29, 0.36)) - 0.20)
			+ surface(length(p + vec2(-0.02, 0.53)) - 0.075) + 0.62 * rim * max(p.y, 0.0);
	} else if (motif < 3.5) {
		// Pétale replié à la base, nacré au bord.
		float mid = p.y + 0.17 * sin(3.2 * p.x);
		float w = (0.94 - p.x * p.x) * (0.7 + 0.38 * p.x);
		opacity = surface(abs(mid) - w);
		rgb *= mix(0.75, 1.2, smoothstep(-0.06, 0.12, mid));
		light = 0.55 * smoothstep(0.13, 0.77, p.x) + 0.33 * exp(-16.0 * abs(mid));
	} else if (motif < 4.5) {
		// Cristal hexagonal taillé, face supérieure et arête spéculaire.
		float side = abs(p.y + 0.09 * p.x);
		float cap = p.x + 0.66 * side;
		opacity = surface(max(max(cap - 0.97, -p.x + 0.29 * side - 0.95), side - 0.83));
		rgb *= mix(vec3(0.44, 0.59, 0.99), vec3(0.92, 1.02, 1.1), step(p.y, -0.09 * p.x));
		light = 0.25 * (p.x + 1.0) + 0.32 * step(0.22, p.x - side * 0.25)
			+ 0.54 * surface(side - 0.042) + 0.35 * surface(0.75 - side);
	} else if (motif < 5.5) {
		float d = abs(r - 0.84);
		opacity = max(surface(d - 0.048), 0.47 * exp(-12.0 * d)) * (1.0 - smoothstep(0.91, 1.0, r));
		light = 0.78 * surface(d - 0.015);
	} else if (motif < 6.5) {
		opacity = (1.0 - smoothstep(0.28, 1.0, r)) * (1.0 - 0.42 * r);
		rgb *= 1.0 - 0.21 * p.y;
	} else if (motif < 7.5) {
		if (q.y > 0.57735 * q.x) {
			q = abs(vec2(dot(q, vec2(0.5, 0.866025)), dot(q, vec2(0.866025, -0.5))));
		}
		float d = min(max(q.y, q.x - 0.86), max(abs(q.y - 1.2 * (q.x - 0.45)) * 0.64, q.x - 0.7));
		opacity = surface(d - 0.073);
		light = 0.9 * surface(d - 0.035);
	} else if (motif < 8.5) {
		// Obus cuivré, bande céramique, nez incandescent.
		float d = max(length(vec2(max(p.x - 0.12, 0.0), p.y)) - 0.8, -p.x - 0.87);
		opacity = surface(d);
		vec3 shell = mix(vec3(0.10, 0.08, 0.2), vec3(0.44, 0.34, 0.52), smoothstep(-0.86, 0.0, -p.y));
		rgb = mix(shell, rgb, max(step(0.22, p.x), surface(abs(p.x + 0.56) - 0.10)));
		light = 0.65 * exp(-26.0 * (p.y + 0.34) * (p.y + 0.34)) + smoothstep(0.6, 0.87, p.x);
	} else {
		// Conducteur continu pour les arcs et les liquides.
		float edge = 1.0 - smoothstep(0.58, 1.0, q.x);
		opacity = edge * (0.63 * exp(-4.3 * p.y * p.y) + 0.37 * surface(q.y - 0.41));
		light = 0.86 * surface(q.y - 0.19);
	}
	COLOR = vec4(mix(rgb, vec3(1.0, 1.0, 0.96), clamp(light, 0.0, 1.0)), opacity * COLOR.a);
}
