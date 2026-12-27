shader_type canvas_item;

// Le papier est peint à double définition. Remonter le long de la courbe
// avec un décalage nul près de l'œillet, y compris au retour du balancier.
uniform float vent : hint_range(-1.5, 1.5) = 0.0;

void fragment() {
	vec2 taille = TEXTURE_PIXEL_SIZE * 2.0;
	float y = UV.y / taille.y - 5.0;
	float flexion = smoothstep(5.0, 76.0, y);
	// Quand la bande se redresse, limiter sa descente au retour.
	float hauteur = vent * (3.4 + 2.1 * vent);
	vec2 origine = UV + vec2(11.0 * vent, hauteur) * taille * flexion;
	COLOR = texture(TEXTURE, origine);
}
