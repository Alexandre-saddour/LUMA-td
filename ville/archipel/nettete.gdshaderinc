// Seules les textures en cours d’affinage modulent le rouge. Conserver
// les couleurs des ombres et des routes dessinées sur le même canevas.
#ifdef HABITANTS
uniform sampler2DArray habitants : filter_linear_mipmap, repeat_disable;
varying flat float calque;
#endif
uniform vec3 ambiance;
uniform float poids = 0.;
varying float bias;
varying vec4 tint;

void vertex() {
#ifdef HABITANTS
	// UV 0..1 pour les illustrations. Les six couches des habitants utilisent
	// les intervalles 2..3, 4..5, etc. Les gestes restent indépendants.
	calque = floor(UV.x * .5) - 1.;
	if (calque >= 0.) {
		UV.x -= 2. * (calque + 1.);
	}
#endif
	tint = COLOR;
	bias = 0.0;
	if (COLOR.g == 1.0 && COLOR.b == 1.0) {
		bias = (1.0 - COLOR.r) * 2.0;
		tint.r = 1.0;
	}
}

void fragment() {
#ifdef HABITANTS
	vec4 c = tint * (calque >= 0. ? texture(habitants, vec3(UV, calque)) : texture(TEXTURE, UV, bias));
#else
	vec4 c = tint * texture(TEXTURE, UV, bias);
#endif
	if (poids > 0.) {
		float d = length((SCREEN_UV - vec2(.5,.45)) * vec2(1.77,1.));
		float a = poids * (.78 + .22 * smoothstep(.24,.64,d));
		c.rgb = mix(c.rgb, ambiance + c.rgb * vec3(.18,.22,.33), a);
	}
	COLOR = c;
}
