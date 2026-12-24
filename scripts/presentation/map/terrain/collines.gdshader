shader_type canvas_item;
render_mode unshaded;
uniform vec4 ombre : source_color;
uniform vec4 herbe : source_color;
uniform vec4 soleil : source_color;
uniform float intensite;
uniform float graine;
uniform float facettes;
#include "bruit.gdshaderinc"

varying vec2 position_carte;
varying float modulate_a;
void vertex() {
	position_carte = VERTEX;
	modulate_a = COLOR.a;
}

float altitude(vec2 p) {
	float ample = bruit(p * 0.63);
	vec2 pente = p + vec2(ample * 0.51, 0.0);
	return bruit(pente) + 0.68 * ample + 0.18 * bruit(pente * 2.45);
}

void fragment() {
	vec2 coord = position_carte * vec2(0.0058, 0.0138);
	coord += vec2(graine, -graine * 0.43);
	coord.x += coord.y * 0.28;
	float haut = altitude(coord);
	// Pente mesurée à distance fixe dans le décor, indépendante du zoom.
	vec2 normale = vec2(altitude(coord + vec2(0.07,0.0)), altitude(coord + vec2(0.0,0.08))) - haut;
	float incidence = dot(normalize(vec3(normale * vec2(6.7, 9.0), 0.92)), normalize(vec3(0.41, 0.92, 0.32)));
	float eclat = smoothstep(0.4, 0.97, incidence);
	float ombrage = 1.0 - smoothstep(-0.74, 0.31, incidence);
	float contour = 1.0 - smoothstep(0.64, 1.0, length(UV*2.0 - 1.0) + (haut - 0.8)*0.12);
	vec3 teinte = mix(mix(herbe.rgb, soleil.rgb, eclat), ombre.rgb, ombrage);
	COLOR = vec4(teinte, intensite * contour * (0.18 + 0.44*eclat + 0.47*ombrage) * modulate_a);
}
