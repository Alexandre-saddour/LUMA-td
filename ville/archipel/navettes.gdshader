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
		vec3 pigment = couleur.rgb * mix(0.66, 1.2, min(reflet * 3.0, 1.0));
		pigment = mix(pigment, vec3(1.0), smoothstep(0.33, 1.0, reflet) * 0.68);
		coque.rgb = mix(coque.rgb, vec3(coque.r) + pigment * sqrt(bleu), couleur.a * smoothstep(0.2, 0.48, bleu));

		// Le centre de la verrière est transparent dans le pack. Teinter le
		// verre sous les reflets existants dans le repère commun des deux SVG.
		vec2 vitre = (UV * vec2(240.0, 110.0) - vec2(118.0, 46.0)) / vec2(51.0, 36.0);
		float rayon = length(vitre);
		float bord = max(fwidth(rayon) * 0.5, 0.001);
		float masque = (1.0 - smoothstep(1.0 - bord, 1.0 + bord, rayon)) * step(UV.y, 0.39);
		vec3 verre = mix(vec3(0.02, 0.34, 1.0), couleur.rgb, couleur.a);
		float lumiere = clamp(-0.4 * vitre.x - 0.55 * vitre.y, 0.0, 1.0);
		verre = mix(verre * (0.8 + lumiere * 0.5), vec3(1.0), lumiere * lumiere * 0.5);
		coque.rgb = mix(coque.rgb, verre, masque * (1.0 - coque.a));
		coque.a = max(coque.a, masque) * tint.a;
		COLOR = coque;
	}
}
