shader_type canvas_item;
render_mode unshaded;

uniform bool luciole = false;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec3 c = source.rgb;
	// Raccorder le contraste des six vues existantes à la lumière des fiches.
	float luma = dot(c, vec3(0.30, 0.59, 0.11));
	vec3 wood = mix(vec3(luma), c, 1.18);
	wood = (wood - 0.45) * 1.12 + 0.46;
	if (luciole) {
		float leaf = smoothstep(0.04, 0.15, c.g - c.r) * smoothstep(0.0, 0.09, c.g - c.b);
		vec3 emerald = vec3(c.r * 0.83 - 0.13, c.g * 1.22 - 0.105, c.b * 1.12 - 0.13);
		wood = mix(wood, emerald, leaf);
	}
	COLOR = vec4(clamp(wood, 0.0, 1.0), source.a) * tint;
}
