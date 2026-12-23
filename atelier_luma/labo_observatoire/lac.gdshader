shader_type canvas_item;

// On projette uniquement la silhouette de la chaussée sur le miroir du lac.
// Le bord de l'image de la piste est transparent, même en dehors de l'île.
uniform sampler2D chaussee : repeat_disable, filter_linear_mipmap;
uniform vec2 origine;
uniform vec2 axe_x;
uniform vec2 axe_y;
uniform bool visible_piste;
uniform vec4 ombre : source_color = vec4(0.0, 0.26, 0.63, 0.54);

varying vec2 lieu;

void vertex() {
	lieu = origine + VERTEX.x * axe_x + VERTEX.y * axe_y;
}

void fragment() {
	if (visible_piste) {
		float masque = texture(chaussee, lieu / vec2(textureSize(chaussee, 0))).a;
		// L'ombre s'atténue dans les hauts-fonds et sur la lèvre claire.
		float eau = (1.0 - smoothstep(0.06, 0.42, COLOR.r)) * smoothstep(0.0, 0.29, UV.x);
		COLOR.rgb = mix(COLOR.rgb, ombre.rgb, masque * ombre.a * eau);
	}
}
