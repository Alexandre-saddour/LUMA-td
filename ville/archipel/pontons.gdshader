shader_type canvas_item;
render_mode unshaded;

// Les quais dans le prolongement du sol retrouvent leurs couleurs avec l’île.
// Les falaises et cristaux bleus conservent leur teinte dans les deux états.
varying float restauration;

void vertex() {
	restauration = COLOR.r;
	COLOR = vec4(1.0, 1.0, 1.0, COLOR.a);
}

void fragment() {
	vec3 c = COLOR.rgb;
	float lumiere = dot(c, vec3(0.25, 0.63, 0.12));
	vec3 ombre = vec3(lumiere * 0.91, lumiere * 0.95, lumiere + 0.073);
	vec3 abandon = mix(ombre, c, 0.22);
	float pelouse = smoothstep(0.0, 0.32, c.g - c.r);
	abandon += vec3(-0.04, 0.08, 0.0) * pelouse;
	float bleu = smoothstep(0.0, 0.12, c.b - c.r) * smoothstep(0.0, 0.17, c.b - c.g);
	COLOR.rgb = mix(abandon, c, max(bleu, restauration));
}
