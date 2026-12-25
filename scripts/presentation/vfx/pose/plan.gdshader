shader_type canvas_item;
render_mode unshaded;

// Toutes les pièces utilisent le repère du pied, même dans une pose miroir.
uniform float temps;
uniform vec4 teinte : source_color;
uniform bool combat;
varying vec2 position_tour;

void vertex() {
	position_tour = VERTEX;
}

void fragment() {
	float hauteur = -position_tour.y;
	float niveau = -16.0 + 167.0 * smoothstep(0.0, 0.18, temps);
	float plan = smoothstep(-8.0, 1.0, niveau - hauteur) * (1.0 - smoothstep(.16, .40, temps));
	float front = 1.0 - smoothstep(1.0, 9.0, abs(niveau - hauteur));
	float lignes = smoothstep(.32, .72, fract((hauteur - temps * 18.0) / 6.0));
	vec3 froid = mix(vec3(.045,.38,.96), vec3(.24,.98,1.), .36 + .64 * lignes);
	vec3 lumiere = mix(froid, vec3(1.), front);

	// Un reflet oblique parcourt uniquement la silhouette de la tour verrouillée.
	float axe = position_tour.x + hauteur * .54;
	float ecart = abs(axe - mix(-105.0, 174.0, smoothstep(.415, .68, temps)));
	float irise = 1.0 - smoothstep(3.0, 52.0, ecart);
	float filet = 1.0 - smoothstep(2.0, 11.0, ecart);
	float reflet = (.38 * irise + .47 * filet) * (combat ? .48 : 1.);
	vec3 eclat = mix(teinte.rgb, vec3(1.,1.,.98), .48 + .52 * filet);
	float intensite = plan * (.38 + .24 * lignes + .38 * front);
	COLOR = vec4(mix(lumiere, eclat, step(.4, temps)), COLOR.a * max(intensite, reflet));
}
