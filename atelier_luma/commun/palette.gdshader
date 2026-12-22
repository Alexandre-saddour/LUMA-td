shader_type canvas_item;
render_mode unshaded;

// Éclat de l'éclipse sur le fond d'origine du jeu.
void fragment() {
	vec4 fond = texture(TEXTURE, UV);
	vec3 noir = vec3(.005, .006, .021);
	vec3 or = vec3(.025, .001, .026);
	vec3 chaleur = mix(noir, or, smoothstep(.01,.25,fond.rgb));
	COLOR = vec4(fond.rgb + chaleur, fond.a);
}
