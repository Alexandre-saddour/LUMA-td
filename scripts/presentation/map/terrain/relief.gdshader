shader_type canvas_item;
render_mode unshaded;

// Rouge 0..1 = distance au tracé de 2,6 à 0,4 demi-largeurs (empreinte.gd).
uniform vec2 origine;
uniform float rayon;
uniform float graine;
uniform float profondeur;
uniform float facettes;
uniform vec4 ombre : source_color;
uniform vec4 roche : source_color;
uniform vec4 herbe : source_color;
uniform vec4 soleil : source_color;
uniform vec4 piste : source_color;
uniform vec4 lumiere : source_color;
uniform vec4 bord : source_color;
uniform int fluide;
uniform float temps;
uniform vec2 source;
uniform vec2 embouchure;

#include "bruit.gdshaderinc"

varying float modulate_a;
void vertex() {
	modulate_a = COLOR.a;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 p = UV / px + origine;
	float brut = texture(TEXTURE, UV).r;
	vec2 decal = px * vec2(0.11, 0.22) * rayon;
	float pente = texture(TEXTURE, UV - decal).r - texture(TEXTURE, UV + decal).r;
	float d = 2.6 - 2.2 * brut;
	float bout = min(length(p - source), length(p - embouchure)) / rayon;
	if (fluide == 3) {
		d += (1.0 - smoothstep(0.0, 2.6, bout)) * 0.46;
	}
	float aa = max(0.55 / rayon, fwidth(d) * 0.62);
	vec2 q = p * vec2(0.020, 0.036) + vec2(graine, 0.0);
	float base = bruit(q * 0.49);
	float grain = bruit(q * 4.7);
	float motte = (base * 0.52 + bruit(q * 1.87) * 0.33 + grain * 0.15) - 0.5;
	float soleil_local = clamp(0.49 + pente * 2.8 + motte * 2.4, 0.0, 1.0);
	float bordure = d + (grain - 0.5) * 0.052;
	float haut = d + motte * 0.62 - max(0.0, -pente) * 0.88;
	float falaise = 1.0 - smoothstep(1.04, 1.41, haut);
	float halo = 1.0 - smoothstep(1.3, 2.58, d + motte * 0.42);
	vec3 versant = mix(ombre.rgb, roche.rgb, clamp(0.69 + 1.6*motte + pente, 0.0, 1.0));
	vec3 prairie = mix(herbe.rgb, soleil.rgb, soleil_local * soleil_local);
	vec3 colline = mix(prairie, versant, falaise);
	float intensite = mix(0.37 + 0.49 * abs(soleil_local - 0.5), 0.96, falaise) * halo * profondeur;
	float talus = smoothstep(1.03, 1.09, haut) * (1.0 - smoothstep(1.09, 1.55, haut));
	colline = mix(colline, soleil.rgb, talus * (0.18 + 0.34 * soleil_local) * (1.0 - falaise));
	// L'ombre se resserre sur la lèvre avant du chemin creux.
	float ombrage = 1.0 - smoothstep(0.94, 1.17, bordure + pente * 0.15);
	colline = mix(colline, ombre.rgb, ombrage * 0.49);
	intensite = max(intensite, ombrage * 0.86);
	vec3 sol = mix(piste.rgb, lumiere.rgb, clamp(base * 0.54 + motte * 0.35 + grain * 0.07, 0.0, 1.0));
	float creux = smoothstep(0.55, 1.00, bordure - pente * 0.52);
	sol = mix(sol, bord.rgb, 0.60 * creux);
	if (fluide > 0) {
		float ride = bruit(vec2(q.x * 3.2 - temps*0.52, q.y * 9.2 + temps*0.27));
		float vague = smoothstep(0.42, 0.49, d + motte * 0.23) * (1.0 - smoothstep(0.48, 0.56, d + motte * 0.23));
		float ecume = smoothstep(0.81, 0.89, ride + 0.07 * sin(q.y * 13.0 - temps)) * 0.85;
		vec3 lit = fluide == 1 ? vec3(0.033, 0.41, 0.51) : vec3(0.87, 0.10, 0.19);
		vec3 courant = fluide == 1 ? vec3(0.12, 0.86, 0.80) : vec3(1.0, 0.53, 0.11);
		vec3 reflet = fluide == 1 ? vec3(0.90, 1.0, 0.91) : vec3(1.0, 0.93, 0.45);
		sol = mix(lit, courant, 0.35 + 0.40 * ride - 0.47 * creux + motte);
		sol = mix(sol, reflet, max(ecume, 0.42 * smoothstep(0.77, 0.96, bordure + 0.43 * motte)) + vague * 0.35 * grain);
		if (fluide == 3) {
			sol = mix(ombre.rgb * 0.6, roche.rgb, smoothstep(0.4, 0.96, bordure + motte * 0.7));
			sol = mix(sol, soleil.rgb, smoothstep(0.86, 0.99, bordure + motte * 0.7) * 0.81);
		}
	} else {
		float ourlet = smoothstep(0.89 - aa, 0.93 + aa, bordure);
		sol = mix(sol, mix(bord.rgb, lumiere.rgb, 0.33 + 0.64 * soleil_local), ourlet);
	}
	float interieur = 1.0 - smoothstep(0.99 - aa, 0.99 + aa, bordure);
	float raccord = (fluide == 1 || fluide == 2) ? smoothstep(0.0, 1.48, bout) : 1.0;
	COLOR = vec4(mix(colline, sol, interieur), mix(intensite, 1.0, interieur) * raccord * modulate_a);
}
