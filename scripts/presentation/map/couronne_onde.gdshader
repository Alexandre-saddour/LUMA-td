shader_type canvas_item;
render_mode unshaded;

uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable;
uniform float temps;
uniform float explosion;
uniform float intensite;
uniform vec2 secousse;

void fragment() {
	vec2 p = UV * vec2(2312.0, 1261.0) - vec2(320.0, 160.0);
	vec2 delta = p - vec2(836.0, 200.0);
	float d = length(delta);
	vec2 axe = delta / max(1.0, d);
	// Même départ que la gerbe du sacre. Le front ralentit en traversant l'île.
	float age = clamp(temps - explosion, 0.0, 1.2);
	float front = d - age * (1330.0 - 240.0 * age);
	float amplitude = smoothstep(0.0, 0.085, age) * (1.0 - smoothstep(0.74, 1.2, age));
	float onde = amplitude * exp(-front * front / 6900.0);
	// Déplacements en pixels du dessin, amortis aux bords de l'écran.
	vec2 pas = SCREEN_PIXEL_SIZE / fwidth(p);
	vec2 marge = min(SCREEN_UV, 1.0 - SCREEN_UV) / pas;
	float bord_ecran = min(marge.x, marge.y);
	vec3 scene;
	if (amplitude > 0.0) {
		// Poussée, reflux et dernier remous, en pixels de l'illustration.
		vec3 x = (front - vec3(42.0, -67.0, -170.0)) / vec3(69.0, 62.0, 57.0);
		vec3 vagues = exp(-x * x);
		float deplacement = dot(vagues, vec3(-37.0, 26.0, -11.0));

		float force = smoothstep(20.0, 120.0, d) * smoothstep(0.0, 80.0, bord_ecran);
		vec2 uv = SCREEN_UV + axe * pas * force * amplitude * deplacement;
		vec2 prisme = axe * pas * force * onde * 2.5;
		scene = texture(ecran, uv).rgb;
		scene.r = texture(ecran, uv + prisme).r;
		scene.b = texture(ecran, uv - prisme).b;
	} else {
		vec2 uv = SCREEN_UV - secousse * pas * smoothstep(0.0, 8.0, bord_ecran);
		scene = texture(ecran, uv).rgb;
	}
	// Un ciel d'éclipse laisse passer la couleur de la piste et la poussée
	// lumineuse de la porte. La source d'éclairage suit la vague concentrique.
	float bord = smoothstep(280.0, 970.0, length(p - vec2(836.0, 458.0)));
	float nuit = intensite * (0.32 + 0.36 * bord);
	vec3 fond = mix(scene, scene * vec3(0.23, 0.26, 0.56) + vec3(0.025, 0.004, 0.07), nuit);
	fond += vec3(1.0, 0.61, 0.24) * (0.23 * onde + 0.39 * amplitude * exp(-abs(front) * 0.09));
	fond += vec3(1.0, 0.72, 0.42) * exp(-d * 0.0025) * 0.54 * amplitude * exp(-age * 4.0);
	COLOR = vec4(fond, 1.0);
}
