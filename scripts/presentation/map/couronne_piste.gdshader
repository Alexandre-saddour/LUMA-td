shader_type canvas_item;
render_mode unshaded;

// Les deux branches se vident de la serre vers les portes. La nouvelle
// voie s'écrit ensuite de la couronne vers la serre, selon son abscisse.
uniform sampler2D royale : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D flux : filter_linear, repeat_disable;
uniform float retrait;
uniform float avance;

void fragment() {
	vec4 a = texture(TEXTURE, UV);
	vec4 b = texture(royale, UV);
	vec4 f = texture(flux, UV);
	float affluent = 1.0 - smoothstep(0.37, 0.68, f.a);
	float chemin = 1.0 - smoothstep(0.37, 0.68, f.b);
	float fin = smoothstep(-0.027, 0.027, f.r - retrait);
	float debut = smoothstep(-0.016, 0.016, avance - f.g);
	// Superposer uniquement les surfaces occupées pour éviter des bords
	// noirs ou une double bordure au passage par le huit central.
	float partage = min(a.a, b.a) * chemin;
	vec2 opacites = vec2((a.a - partage) * (1.0 - fin) + partage * (1.0 - debut),
			b.a * mix(fin, debut, chemin));
	float alpha = opacites.x + opacites.y;
	vec3 teinte = (a.rgb * opacites.x + b.rgb * opacites.y) / max(alpha, 0.0001);
	float vague = 1.0 - smoothstep(0.0, 0.053, abs(retrait - f.r));
	float trace = 1.0 - smoothstep(0.0, 0.092, abs(avance - f.g - 0.022));
	float ligne = 1.0 - smoothstep(0.0, 0.024, abs(avance - f.g));
	float bord = 1.0 - smoothstep(0.0, 0.10, abs(f.b - 0.285));
	float veille = fin * (1.0 - debut) * chemin * affluent;
	teinte = mix(teinte, vec3(0.47, 0.39, 0.85), 0.74 * veille);
	teinte += vec3(0.17, 0.35, 0.63) * vague * a.a * affluent;
	teinte += (vec3(0.36, 0.23, 0.03) * trace + vec3(0.42, 0.36, 0.14) * ligne +
			vec3(0.49, 0.38, 0.16) * trace * bord) * b.a * chemin;
	COLOR = vec4(teinte, alpha);
}
