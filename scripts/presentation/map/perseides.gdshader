shader_type canvas_item;
render_mode unshaded;

uniform sampler2D eau : filter_linear, repeat_disable;
uniform float temps = 0.0;

void fragment() {
	vec2 uv = UV;
	if (temps > 0.0) {
		vec2 p = UV / TEXTURE_PIXEL_SIZE;
		float vague = sin(p.y * 0.095 + temps * 1.65) + sin(p.x * 0.028 - temps * 1.1 + p.y * 0.035);
		vec2 pas = vec2(1.65 * vague, 0.48 * sin(p.x * 0.047 + temps)) * TEXTURE_PIXEL_SIZE;
		float masque = texture(eau, uv).a * texture(eau, uv + 2.0 * pas).a;
		uv += pas * masque * smoothstep(0.0, 0.7, temps);
	}
	COLOR = texture(TEXTURE, uv) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
