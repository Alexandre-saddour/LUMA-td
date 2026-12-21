shader_type canvas_item;
render_mode unshaded;

// Seules les textures en cours d’affinage modulent le rouge. Conserver
// les couleurs des ombres et des routes dessinées sur le même canevas.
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
	COLOR = tint * texture(TEXTURE, UV, bias);
}
