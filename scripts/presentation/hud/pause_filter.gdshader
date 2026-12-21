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

	// L’ombre suit les deux coins arrondis pendant toute la course du volet.
	vec2 p = (vec2(1.0) - UV) * extent;
	vec2 corner = vec2(p.x - panel_width, -min(p.y, extent.y - p.y)) + 48.0;
	float distance_px = max(0.0, length(max(corner, vec2(0.0))) - 48.0);
	float shadow = 1.0 - smoothstep(0.0, 72.0, distance_px);
	paused *= 1.0 - 0.28 * shadow * shadow;
	COLOR = vec4(mix(scene, paused, strength), 1.0);
}
