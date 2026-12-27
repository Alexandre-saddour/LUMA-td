shader_type canvas_item;
render_mode unshaded;

// Éclairer exclusivement le ciel, ses deux prolongements et les gemmes.
// La pierre de l'île, les flèches et les acteurs gardent leurs couleurs.
uniform float regne : hint_range(0.0, 1.0) = 0.0;
uniform bool facettes = false;

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 b = c;
	if (facettes) {
		// De la turquoise au rubis en gardant les reflets d'or de la monture.
		float pierre = smoothstep(0.0, 0.15, c.b - c.r);
		b = mix(c, vec3(c.b, c.r * 0.75 + c.g * 0.12, c.g * 0.3 + c.r * 0.21), pierre);
	} else {
		// Conserver la clarté des étoiles dans les deux palettes de l'aurore.
		float lueur = max(c.g, c.r);
		b = vec3(c.b * 1.06 + lueur * 0.56 - 0.13, c.g * 0.34 + c.r * 0.35, c.b * 0.37 + c.r * 0.35);
		b += vec3(0.37, 0.38, 0.03) * smoothstep(0.42, 0.97, c.g);
		b = mix(b, vec3(1.0, 0.92, 0.7), smoothstep(0.74, 1.0, min(c.g, c.r)));
	}
	COLOR.rgb = mix(c, b, regne);
}
