shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D field : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 extent;
uniform float strength : hint_range(0.0, 1.0);
uniform float panel_width;

void fragment() {
	vec3 scene = texture(field, SCREEN_UV).rgb;
	float gray = dot(scene, vec3(0.2126, 0.7152, 0.0722));
	vec3 paused = mix(vec3(gray), scene, 0.09) * 0.74 + vec3(0.012, 0.025, 0.050);

	// Douce ombre atmosphérique derrière les nuages du volet droit.
	float from_right = (1.0 - UV.x) * extent.x;
	float shadow = 1.0 - smoothstep(0.0, 260.0, max(0.0, from_right - panel_width));
	paused *= 1.0 - 0.24 * shadow * shadow * step(0.001, panel_width);
	COLOR = vec4(mix(scene, paused, strength), 1.0);
}
