shader_type canvas_item;

// Le déplacement lumineux suit les filets bleus. Les contours d'écume
// et les bords de la nappe conservent leur position.
uniform float instant = 0.0;

void fragment() {
	float filet = smoothstep(0.06, 0.42, COLOR.g - COLOR.r);
	float trajet = UV.y * 53.0 + UV.x * 11.0 + sin(UV.x * 95.0);
	float onde = sin(trajet - 5.7 * instant) - sin(trajet);
	COLOR.rgb += vec3(0.076, 0.058, 0.047) * onde * filet;
}
