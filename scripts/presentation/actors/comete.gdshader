shader_type canvas_item;
render_mode unshaded;
#include "res://scripts/presentation/actors/lentille.gdshaderinc"

uniform bool nautile = false;

// Enroulement prélevé sur la coquille de l'illustration de Nautile.
vec3 spiral(vec3 color, vec2 uv, vec2 peak, float facing) {
	vec2 p = (uv - peak) / vec2(0.17, 0.145);
	p.x *= facing;
	vec2 axis = vec2(p.x, p.y + p.x * 0.42);
	vec3 motif = texture(illustration, vec2(0.344, 0.213) + p * vec2(0.113, 0.1)).rgb;
	float mask = (1.0 - smoothstep(0.84, 1.08, length(axis))) * smoothstep(0.72, 0.89, motif.r);
	return mix(color, motif, mask);
}

float sparkle(vec2 p) {
	p = sqrt(abs(p));
	return 1.0 - smoothstep(0.92, 1.11, p.x + p.y);
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec3 c = original.rgb;
	float side = lens_center.x - 0.5;
	bool rear = lens_center.y < 0.5;
	bool axial = abs(side) < 0.1;
	float facing = side < 0.0 ? -1.0 : 1.0;
	vec2 p = (UV - 0.5) * vec2(facing, 1.0);
	float light = dot(c, vec3(0.46, 0.45, 0.09));
	float bud = smoothstep(-0.2, -0.07, c.g - c.r) * (1.0 - smoothstep(0.14, 0.23, UV.y));
	// La calotte et le canon passent devant les motifs de la coque.
	float shift = axial ? 0.0 : (rear ? -0.055 : 0.085);
	vec2 dome = (vec2(p.x, UV.y) - vec2(shift, 0.645)) / vec2(0.43, 0.412);
	float cap = smoothstep(0.96, 1.025, length(dome) + 0.23 * (0.74 - c.r));
	cap *= 1.0 - smoothstep(0.57, 0.78, UV.y);
	if (!axial && !rear) {
		cap *= 1.0 - smoothstep(0.12, 0.26, p.x);
	}
	vec2 barrel = UV - lens_center + vec2(side * 0.235, axial ? 0.066 : 0.04);
	barrel.x *= 1.0 + 1.44 * abs(side);
	float rim = rear ? 0.0 : 1.0 - smoothstep(0.303, 0.327, length(barrel));
	vec3 shell;
	vec3 sprout;
	if (nautile) {
		shell = mix(vec3(0.55, 0.06, 0.01), vec3(1.0, 0.40, 0.02), smoothstep(0.25, 0.72, light));
		float wave = p.y + 0.115 * sin(p.x * 6.5 + abs(side) * 2.0) + p.x * abs(side) * 0.38;
		float band = abs(fract(wave * 3.25 + 0.5) - 0.5);
		shell = mix(shell, vec3(1.0, 0.89, 0.74) * (0.50 + light * 0.88), 1.0 - smoothstep(0.133, 0.164, band));
		sprout = mix(vec3(0.0, 0.30, 0.39), vec3(0.0, 1.0, 0.91), smoothstep(0.34, 0.82, c.g));
	} else {
		shell = mix(vec3(0.12, 0.04, 0.17), vec3(0.23, 0.16, 0.48), smoothstep(0.23, 0.82, light));
		float trail = p.y - 0.1 + 0.115 * sin(7.5 * (p.x + 0.12)) + p.x * 0.12;
		float edge = 0.046 - 0.064 * p.x;
		float streak = (1.0 - smoothstep(edge, edge + 0.012, abs(trail))) * smoothstep(-0.464, -0.3, p.x);
		shell = mix(shell, mix(vec3(0.97, 0.20, 0.18), vec3(1.0, 0.85, 0.23), smoothstep(-0.34, 0.07, p.x)), streak);
		vec2 star = p + vec2(0.205 + (axial ? 0.06 : 0.0), -0.012);
		float shine = sparkle(star / vec2(0.068, 0.074));
		shine += sparkle((star - vec2(0.13, -0.12)) / vec2(0.044, 0.05));
		shine += sparkle((star - vec2(0.033, 0.274)) / vec2(0.049, 0.054));
		shell = mix(shell, vec3(1.0, 0.78, 0.21), shine);
		sprout = mix(vec3(0.68, 0.12, 0.07), vec3(1.0, 0.65, 0.13), smoothstep(0.36, 0.82, c.g));
	}
	float gloss = smoothstep(0.75, 0.92, light) * (1.0 - smoothstep(0.29, 0.45, UV.y));
	shell = mix(shell, vec3(1.0, 0.90, 0.97), gloss * 0.61);
	vec3 color = mix(shell, c * vec3(1.37, 1.08, 0.70), cap);
	vec3 bronze = vec3(c.r * 1.02, c.g * 1.18, c.b * 0.66);
	bronze *= mix(0.58, 1.0, smoothstep(0.025, 0.16, c.g - c.b));
	color = mix(color, bronze, rim);
	if (nautile) {
		vec2 peak = axial ? vec2(0.5, 0.26) : vec2(0.5 - facing * (rear ? 0.08 : 0.19), 0.29);
		color = spiral(color, UV, peak, facing);
	}
	color = mix(color, sprout, bud);
	vec4 disc = nautile ? vec4(0.62, 0.45, 0.102, 0.114) : vec4(0.625, 0.446, 0.102, 0.116);
	color = glass(color, UV, disc, vec2(0.183, 0.177));
	COLOR = vec4(color, original.a) * tint;
}
