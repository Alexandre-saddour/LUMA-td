// L'horloge de simulation pilote la rotation, les oscillations et les braises.
uniform vec4 cycles;

// Les UV des particules ordinaires restent dans [0,1] en Y. Pour une
// couronne, ils décrivent le coin par rapport au centre, marge comprise.
// R porte le numéro et le choix de teinte, G et B la phase au millième.
void couronne(inout vec2 sommet, inout vec2 uv, inout vec4 teinte, bool braise) {
	vec2 centre = sommet - uv;
	vec2 coin = sign(uv);
	vec2 taille = abs(uv) - vec2(80.0, 180.0);
	ivec3 code = ivec3(round(teinte.rgb * 255.0));
	int i = code.r % 56;
	int graine = code.g * 256 + code.b;
	float phase = float(graine) * 0.001;
	float s = float((graine + 618 * i) % 1000) * 0.001;
	float retard = phase * 8.0;
	float a = TAU * (float(i) / 56.0 + phase) + cycles.x + 0.17 * retard;
	vec2 p = centre + taille * vec2(cos(a), sin(a)) * (0.93 + 0.07 * s);
	float onde = cycles.y + 3.0 * retard;
	float h = (40.0 + 46.0 * s) * (0.94 + 0.12 * sin(a * 5.0 - onde));
	float angle;
	if (braise) {
		float u = fract(s + cycles.w + 2.46 * retard);
		p += vec2(19.0 * sin(s * 14.0 + u * 4.0), -h * (0.67 + u));
		taille = vec2(5.0 + 6.0 * s, 3.0);
		angle = -PI * 0.5 + 0.4 * cos(4.0 * u);
		teinte.rgb = (code.r >= 56 ? vec3(255.0, 223.0, 88.0) : vec3(255.0, 101.0, 33.0)) / 255.0;
		teinte.a *= sin(u * PI);
		if (teinte.a <= 0.002) {
			teinte.a = 0.0;
		}
	} else {
		taille = vec2(0.51, 0.57) * h * (0.81 + 0.19 * sin(s * TAU + 9.0 * onde));
		p.y -= taille.y * 0.68;
		angle = 0.22 * sin(3.0 * onde + s * TAU);
		teinte.rgb = vec3(fract(cycles.z + retard), s, 0.0);
	}
	vec2 axe = vec2(cos(angle), sin(angle));
	sommet = p + axe * coin.x * taille.x + vec2(-axe.y, axe.x) * coin.y * taille.y;
	uv = (coin + 1.0) * 0.5 + vec2(braise ? 8.0 : 4.0, 0.0);
}
