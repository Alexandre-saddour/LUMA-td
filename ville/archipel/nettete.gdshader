shader_type canvas_item;
render_mode unshaded;

// Seules les textures en cours d’affinage modulent le rouge. Conserver
// les couleurs des ombres et des routes dessinées sur le même canevas.
uniform vec3 ambiance;
uniform float poids = 0.;
varying float bias;
varying vec4 tint;

void vertex() {
	tint = COLOR;
	bias = 0.0;
	if (COLOR.g == 1.0 && COLOR.b == 1.0) {
		bias = (1.0 - COLOR.r) * 2.0;
		tint.r = 1.0;
	}
}

void fragment() {
	vec4 c = tint * texture(TEXTURE, UV, bias);
	if (poids > 0.) {
		float d = length((SCREEN_UV - vec2(.5,.45)) * vec2(1.77,1.));
		float a = poids * (.78 + .22 * smoothstep(.24,.64,d));
		c.rgb = mix(c.rgb, ambiance + c.rgb * vec3(.18,.22,.33), a);
	}
	COLOR = c;
}
