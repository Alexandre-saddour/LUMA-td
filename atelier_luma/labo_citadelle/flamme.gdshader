shader_type canvas_item;
render_mode unshaded;

// Calque de 146 × 133 unités. Le foyer est à 95 unités du haut.
// Le déplacement et la dilatation s'annulent avant la lèvre de la coupe.
uniform float secondes = 0.0;
uniform float rythme = 1.0;

void fragment() {
	float t = secondes * rythme;
	float z = smoothstep(5.0, 68.0, 95.0 - 133.0 * UV.y);
	float onde = 4.7 * sin(4.1 * t) + 2.5 * sin(8.7 * t) * cos(4.2 * z);
	vec2 decalage = z * vec2(onde / 146.0, (3.3 * sin(7.5 * t) + 1.7 * sin(14.0 * t)) / 133.0);
	COLOR = texture(TEXTURE, UV - decalage);
}
