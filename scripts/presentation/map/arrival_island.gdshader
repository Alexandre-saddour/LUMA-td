shader_type canvas_item;
render_mode unshaded;

// Le canal rouge conserve uniquement la silhouette de l'île dans l'illustration.
uniform sampler2D island_mask : hint_default_black, filter_linear, repeat_disable;
uniform float settled = 0.0;

void fragment() {
	float silhouette = smoothstep(0.06, 0.94, texture(island_mask, UV).r);
	COLOR.a *= mix(silhouette, 1.0, settled);
}
