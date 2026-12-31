shader_type canvas_item;
render_mode unshaded;

uniform sampler2D finale : source_color, filter_linear_mipmap, repeat_disable;
uniform bool royal;
uniform float phase;

void fragment() {
	vec2 centre = royal ? vec2(180.0, 200.0) : vec2(80.0, 74.0);
	vec2 p = UV / TEXTURE_PIXEL_SIZE - centre;
	float d = length(p);
	float rayon = (royal ? 172.0 : 104.0) * (royal ? phase : 1.0 - phase) - 12.0;
	float force = sin(phase * PI);
	// La spirale pivote dans l'ouverture seule. La maçonnerie reste rigide.
	float interieur = 1.0 - smoothstep(0.42, 1.0, d / (royal ? 59.0 : 32.0));
	float angle = interieur * (royal ? 1.0 - phase : -phase) * 4.0;
	vec2 q = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * p;
	vec2 portail = (centre + q) * TEXTURE_PIXEL_SIZE;
	vec4 a = texture(TEXTURE, royal ? UV : portail);
	vec4 b = texture(finale, royal ? portail : UV);
	float masque = smoothstep(-9.0, 9.0, (royal ? 1.0 : -1.0) * (rayon - d));
	vec4 c = mix(a, b, masque);
	float lueur = exp(-abs(d - rayon) * 0.09);
	c.rgb += vec3(1.0, 0.69, 0.26) * lueur * force * 1.4;
	COLOR = c;
}
