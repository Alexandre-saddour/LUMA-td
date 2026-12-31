shader_type canvas_item;
render_mode unshaded;

uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable;
uniform float temps;
uniform float intensite;

void fragment() {
	vec2 p = UV * vec2(2312.0, 1261.0) - vec2(320.0, 160.0);
	vec2 delta = p - vec2(836.0, 200.0);
	float d = length(delta);
	vec2 axe = delta / max(1.0, d);
	float age = max(0.0, temps - 2.52);
	float front = d - 1220.0 * (1.0 - exp(-age * 2.75));
	float amplitude = smoothstep(0.0, 0.06, age) * (1.0 - smoothstep(0.56, 1.20, age));
	float onde = amplitude * exp(-pow(abs(front) * 0.012, 2.0));
	vec2 decalage = axe * SCREEN_PIXEL_SIZE * onde * 9.0;
	vec2 uv = SCREEN_UV + decalage * sin(front * 0.023);
	vec3 scene = texture(ecran, uv).rgb;
	scene.r = texture(ecran, uv + decalage * 0.32).r;
	scene.b = texture(ecran, uv - decalage * 0.32).b;
	// Un ciel d'éclipse laisse passer la couleur de la piste et la poussée
	// lumineuse de la porte. La source d'éclairage suit la vague concentrique.
	float bord = smoothstep(280.0, 970.0, length(p - vec2(836.0, 458.0)));
	float nuit = intensite * (0.32 + 0.36 * bord);
	vec3 fond = mix(scene, scene * vec3(0.23, 0.26, 0.56) + vec3(0.025, 0.004, 0.07), nuit);
	fond += vec3(1.0, 0.61, 0.24) * (0.23 * onde + 0.39 * amplitude * exp(-abs(front) * 0.09));
	fond += vec3(1.0, 0.72, 0.42) * exp(-d * 0.0025) * 0.54 * amplitude * exp(-age * 4.0);
	COLOR = vec4(fond, 1.0);
}
