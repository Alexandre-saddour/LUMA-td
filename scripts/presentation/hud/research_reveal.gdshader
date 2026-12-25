shader_type canvas_item;
render_mode unshaded, blend_add;

// Rouge = âge de l'onde, vert = Énergétique, bleu = Chimie.
varying vec3 pulse;
void vertex() {
	pulse = COLOR.rgb;
}

void fragment() {
	float t = pulse.x;
	float fade = 1.0 - smoothstep(0.24, 1.0, t);
	float travel = 1.0 - pow(1.0 - t, 3.0);
	float r = length(UV);
	float angle = atan(UV.y, UV.x + 0.00001);
	vec3 ice = vec3(0.13, 0.84, 1.0);
	vec3 gold = vec3(1.0, 0.68, 0.16);
	vec3 accent = mix(ice, gold, pulse.y);
	if (pulse.z > 0.5) {
		ice = vec3(0.12, 1.0, 0.68);
		accent = vec3(0.7, 1.0, 0.26);
	}

	// Onde circulaire et trois arcs qui se verrouillent autour de la médaille.
	float ring = abs(r - (0.18 + 0.72 * travel));
	float rim = abs(r - (0.47 + 0.16 * (1.0 - travel)));
	float arcs = smoothstep(-0.2, 0.15, cos(3.0 * angle - travel * 6.0));
	vec3 light = ice * (0.8 * exp(-95.0 * ring) + 0.20 * exp(-15.0 * ring));
	light += accent * (0.92 * arcs * exp(-73.0 * rim) + 0.34 * exp(-14.0 * rim));

	// Éclat au départ, puis reflet oblique sur l'icône.
	float flash = 1.0 - smoothstep(0.0, 0.32, t);
	light += flash * (vec3(1.0, 0.95, 0.65) * exp(-4.2 * r)
			+ ice * exp(-abs(UV.y) * 55.0 - abs(UV.x) * 2.8));
	float scan = abs(UV.x + 0.42 * UV.y - 2.2 * (t - 0.52));
	light += vec3(0.53, 0.85, 1.0) * exp(-14.0 * scan) * (1.0 - smoothstep(0.36, 0.43, r));

	// Étincelles à quatre branches, réparties sur deux couronnes décalées.
	float slot = floor((angle - 0.18 * travel) * 12.0 / TAU + 0.5);
	float theta = slot * TAU / 12.0 + 0.18 * travel;
	float distance_out = mix(0.11, 0.86 - 0.22 * mod(slot, 2.0), travel);
	vec2 d = abs(UV - distance_out * vec2(cos(theta), sin(theta)));
	float star = max(d.x, d.y) * 6.0 + sqrt(d.x * d.y) * 24.0;
	if (pulse.z > 0.5 && mod(slot, 2.0) < 0.5) {
		// Bulles à bord nacré qui se détachent de l'onde en remontant.
		vec2 bubble = UV - distance_out * vec2(cos(theta), sin(theta));
		bubble.y += 0.18 * t * t;
		float radius = 0.055 + 0.025 * cos(slot * 4.0 + t * 5.0);
		light += ice * (0.9 * exp(-95.0 * abs(length(bubble) - radius)));
		light += vec3(0.93, 1.0, 0.9) * exp(-58.0 * length(bubble + radius * vec2(0.4, 0.42)));
	} else {
		light += mix(gold, vec3(1.0), mod(slot, 2.0)) * (1.0 - smoothstep(0.45, 1.0, star));
	}
	// Garder le titre lisible sous l'icône.
	fade *= 1.0 - 0.88 * smoothstep(0.40, 0.56, UV.y);
	COLOR = vec4(light * fade, 1.0);
}
