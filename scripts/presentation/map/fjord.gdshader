shader_type canvas_item;
render_mode unshaded;

// Horloge du décor, y compris pour le mouvement à la surface du fjord.
// Les étoiles, le soleil et la ligne de crête gardent leur position.
uniform float instant = 0.0;

void fragment() {
	vec3 c = COLOR.rgb;
	float u = UV.x * 32.0;
	float y = UV.y;
	if (y < 0.19) {
		float voile = smoothstep(0.06, 0.51, c.g - c.r) * (1.0 - smoothstep(0.1, 0.17, y));
		float repli = sin(u + 0.65 * instant + 1.65 * sin(0.57 * u - 0.46 * instant));
		c += vec3(0.038, 0.13, 0.044) * repli * voile;
	} else if (y > 0.222) {
		// Réserver le miroitement aux reflets diffus, sans déplacer les glaces.
		float or_rose = smoothstep(0.0, 0.35, c.r - c.b);
		float menthe = smoothstep(0.55, 0.95, c.g) * (1.0 - smoothstep(0.11, 0.4, c.r));
		float eau = sin(y * 247.0 - instant * 1.8 + sin(u * 3.0 - instant));
		c += (vec3(0.21, 0.18, 0.10) * or_rose + vec3(0.09, 0.14, 0.11) * menthe) * eau;
	}
	COLOR.rgb = c;
}
