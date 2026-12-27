shader_type canvas_item;
render_mode unshaded;

// Repère du viewBox de glace/socle.svg. Isoler la croix pour que les reflets
// cyan de l’anneau ne virent pas au jaune avec elle.
void fragment() {
	vec2 p = UV * vec2(148., 88.) - vec2(70., 35.);
	vec4 source = texture(TEXTURE, UV);
	vec3 bleu = source.rgb * vec3(.94, 1.07, 1.10) + vec3(.07, .031, .067);
	float anneau = length(p / vec2(42., 21.));
	float soleil = 1. - smoothstep(.05, 1., length((p + vec2(31., 20.)) / vec2(42., 20.)));
	bleu = mix(bleu, vec3(1., .78, .51), soleil * smoothstep(.99, 1.11, anneau));
	if (anneau < .77) {
		bleu = mix(bleu, vec3(1., .93, .18), smoothstep(.43, .9, source.g));
	} else if (p.y > 29. && abs(p.x) < 10.) {
		bleu = mix(bleu, vec3(.62, .60, .40), smoothstep(.45, .90, source.g));
	}
	bleu = mix(vec3(.096, .34, .78), bleu, smoothstep(.45, .94, source.a));
	COLOR = vec4(bleu, source.a);
}
