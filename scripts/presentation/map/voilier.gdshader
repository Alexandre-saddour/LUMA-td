shader_type canvas_item;
render_mode unshaded;

// Les sprites occupent deux régions de la planche en double définition.
// Le mât est en x = 0 et l'attache haute de chaque tissu en y = 0.
uniform float instant;
uniform bool fanion;
varying vec2 point;

void vertex() {
	point = VERTEX * 0.5;
}

void fragment() {
	vec2 deplacement = vec2(0.0);
	if (fanion) {
		float x = clamp(point.x / 116.0, 0.0, 1.0);
		deplacement.y = x * (4.8 * sin(instant * 5.1 - x * 8.0) + 1.3 * sin(instant * 9.0 - x * 13.0));
	} else {
		// Vergue et point d'écoute restent en place. La rafale descend la voile.
		float y = clamp(point.y / 152.0, 0.0, 1.0);
		float creux = sin(3.141593 * y);
		deplacement.x = creux * (2.9 * sin(instant * 2.45 - y * 1.8) - 1.8);
	}
	COLOR = texture(TEXTURE, UV - deplacement * 2.0 * TEXTURE_PIXEL_SIZE);
}
