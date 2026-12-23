shader_type canvas_item;
render_mode unshaded;

// Conserver la lumière des hublots et le fondu des textures HD de la ville.
uniform vec4 couleur : source_color;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	if (tint.g == 1.0 && tint.b == 1.0) {
		vec4 coque = texture(TEXTURE, UV, (1.0 - tint.r) * 2.0);
		float bleu = max(0.0, coque.b - coque.r);
		float reflet = clamp((coque.g - coque.r) / max(bleu, 0.01), 0.0, 1.0);
		vec3 pigment = mix(couleur.rgb * 0.58, couleur.rgb, min(reflet * 3.0, 1.0));
		pigment = mix(pigment, vec3(1.0), smoothstep(0.33, 1.0, reflet) * 0.68);
		coque.rgb = mix(coque.rgb, vec3(coque.r) + pigment * bleu, couleur.a * smoothstep(0.16, 0.42, bleu));
		COLOR = coque;
	}
}
