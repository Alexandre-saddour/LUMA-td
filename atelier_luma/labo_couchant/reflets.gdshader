shader_type canvas_item;

// Les trois familles de reflets partagent la même horloge. Les touches de couleur
// s'éclairent et s'atténuent avec le clapot. Les contours des rives restent fixes.
uniform float instant = 0.0;

void fragment() {
	float onde = sin(instant * 1.9) * sin(UV.y * 85.0 - instant * 2.7 + UV.x * 2.0);
	COLOR.a *= 1.0 - 0.22 * abs(onde);
	COLOR.rgb += vec3(0.075, 0.055, 0.018) * onde;
}
