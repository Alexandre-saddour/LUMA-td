shader_type canvas_item;
render_mode unshaded;
#include "res://scripts/presentation/actors/lentille.gdshaderinc"

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec3 c = original.rgb;
	float leaves = smoothstep(-0.09, 0.07, c.b - c.r);
	float blue = smoothstep(0.01, 0.12, c.b - c.g);
	float light = c.g - 0.08 * UV.y;
	vec3 shell = mix(vec3(0.0, 0.14, 0.26), vec3(0.0, 0.77, 0.63), smoothstep(0.28, 0.75, light));
	shell = mix(shell, vec3(0.0, 0.94, 0.93), smoothstep(0.3, 0.7, c.b) * 0.26);
	shell = mix(shell, vec3(1.0, 0.98, 0.87), smoothstep(0.76, 0.98, light));
	// Reflets nacrés et bord doré des lobes du coquillage.
	float side = lens_center.x - 0.5;
	float wave = UV.y - 0.44 + 0.026 * cos(UV.x * 31.0) + side * (UV.x - 0.5) * 0.64;
	float band = 1.0 - smoothstep(0.0, 0.12, abs(wave));
	shell = mix(shell, vec3(1.0, 0.94, 0.85), band * band);
	shell = mix(shell, vec3(1.0, 0.70, 0.23), 1.0 - smoothstep(0.004, 0.017, abs(wave)));
	vec3 sleeve = vec3(c.r * 0.08, c.g * 0.92, c.b * 1.23);
	vec3 color = mix(c, mix(shell, sleeve, blue), leaves);
	// Corail rose de la tige et feuille émeraude.
	float bud = smoothstep(0.28, 0.46, c.g - c.b) * (1.0 - smoothstep(0.2, 0.32, UV.y));
	vec3 pink = mix(vec3(0.60, 0.05, 0.15), vec3(1.0, 0.58, 0.60), smoothstep(0.32, 0.88, c.g));
	color = mix(color, mix(pink, vec3(c.r * 0.78, c.g, c.g * 0.68), smoothstep(0.12, 0.20, UV.y)), bud);
	if (abs(side) > 0.15) {
		float distance_x = (lens_center.y < 0.5) ? 0.24 : (abs(side) > 0.32 ? 0.12 : 0.25);
		float flank = lens_center.y < 0.5 ? sign(side) : -sign(side);
		vec2 crest = vec2(0.5 + flank * distance_x, 0.7);
		vec2 offset = (UV - crest) / vec2(0.11, 0.10);
		vec3 emblem = texture(illustration, vec2(0.366, 0.443) + offset * vec2(0.051, 0.046)).rgb;
		color = mix(color, emblem, 1.0 - smoothstep(0.87, 1.19, length(offset)));
	}
	color = glass(color, UV, vec4(0.623, 0.45, 0.088, 0.101), vec2(0.19, 0.175));
	COLOR = vec4(color, original.a) * tint;
}
