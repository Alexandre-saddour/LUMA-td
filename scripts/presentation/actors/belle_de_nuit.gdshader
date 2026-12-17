shader_type canvas_item;
render_mode unshaded;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec3 c = source.rgb;
	// Isoler le feuillage et le canon sans teinter l'or ni la lentille.
	float mask = smoothstep(-0.13, 0.0, c.b - c.r);
	float barrel = smoothstep(0.01, 0.12, c.b - c.g);
	// Atténuer les nervures et conserver les reflets sur les pétales.
	float veins = smoothstep(0.14, 0.26, c.g - c.b) * smoothstep(0.5, 0.72, c.r);
	float light = c.g - 0.11 * UV.y - 0.09 * veins;
	vec3 petals = mix(vec3(0.24, 0.01, 0.20), vec3(0.81, 0.10, 0.45), smoothstep(0.18, 0.62, light));
	petals = mix(petals, vec3(1.0, 0.35, 0.63), smoothstep(0.56, 0.80, light));
	petals = mix(petals, vec3(1.0, 0.87, 0.90), smoothstep(0.78, 1.0, light));
	vec3 violet = vec3(c.b * 0.60, c.g * 0.44, c.b * 1.11);
	float leaf = smoothstep(0.10, 0.17, UV.y) * (1.0 - smoothstep(0.21, 0.32, UV.y)) * smoothstep(0.29, 0.45, c.g - c.b);
	c = mix(c, vec3(c.r * 0.66, c.g * 0.91, c.g * 0.72), leaf);
	COLOR = vec4(mix(c, mix(petals, violet, barrel), mask), source.a) * tint;
}
