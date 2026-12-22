shader_type canvas_item;
render_mode unshaded;

// TEXTURE est la lumière du puits, en coordonnées du décor. Son alpha
// découpe les roches qui cachent la roue. Seul le disque de métal tourne.
uniform sampler2D disque : filter_linear_mipmap, repeat_disable;
uniform vec2 origine;
uniform vec2 taille;
uniform float angle;
uniform float epaisseur;
uniform vec3 reflet : source_color = vec3(1., .78, .56);

void fragment() {
	vec4 puits = texture(TEXTURE, UV);
	vec2 p = (UV - origine) * taille;
	float c = cos(angle);
	float s = sin(angle);
	mat2 inverse_rotation = mat2(vec2(c,-s), vec2(s,c));
	vec2 uv = vec2(.5) + inverse_rotation * p;
	vec4 face = texture(disque, uv);
	// La tranche fuit vers le fond du puits, indépendamment de l'angle.
	vec2 decalage = inverse_rotation * vec2(0., epaisseur);
	vec4 dos = texture(disque, uv - decalage);
	float paroi = max(dos.a, texture(disque, uv - .5 * decalage).a);
	float eclat = max(0., face.r - .53);
	vec3 couleur = puits.rgb * (face.r * 1.99) + reflet * eclat * .96;
	vec3 flanc = puits.rgb * vec3(.52,.38,.48) + vec3(.034,.009,.052);
	float alpha = face.a + (1.-face.a) * paroi;
	COLOR = vec4(mix(flanc, couleur, face.a / max(.001, alpha)), puits.a * alpha);
}
