shader_type canvas_item;
render_mode unshaded;

// Éclairer les stries de l'aurore, sans déformer les étoiles ni les pics.
uniform float instant = 0.0;

void fragment() {
	vec3 c = COLOR.rgb;
	if (UV.y < 0.17) {
		float bande = smoothstep(0.08, 0.5, c.g - c.r) * (1.0 - smoothstep(0.095, 0.17, UV.y));
		bande *= smoothstep(0.0, 0.04, min(UV.x, 1.0 - UV.x));
		float x = UV.x * 32.0;
		float voile = sin(x - 0.64 * instant + 1.7 * sin(0.58 * x + 0.62 * instant));
		float strie = sin(x * 5.2 + instant + 2.6 * voile);
		c += bande * (voile * vec3(0.05, 0.18, 0.02) + strie * vec3(0.02, 0.037, 0.043));
	}
	COLOR.rgb = c;
}
