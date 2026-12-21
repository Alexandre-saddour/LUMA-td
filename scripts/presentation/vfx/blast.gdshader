shader_type canvas_item;
render_mode unshaded;

// Chaque lobe du panache se détache du noyau à son propre rythme.
varying vec4 shot;
void vertex() {
	shot = COLOR;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float t = shot.r;
	bool mortar = shot.g > 0.5;
	float seed = shot.b * TAU;
	float a = atan(p.y, p.x + 0.00001);
	float r = length(p);
	float angle = a * 7.0 + seed + sin(a * 3.0 - seed + t * 5.0) * 0.74;
	float crown = 0.055 * sin(angle + t) + 0.039 * sin(a * 13.0 + seed + t * 7.0);
	float lobes = 0.115 * abs(sin(a * 5.0 + seed - t * 3.0));
	float d = r - 0.61 - crown - lobes;
	if (mortar) {
		// Jet vertical de poussière déchiré en éventail à la percussion.
		float fan = pow(abs(cos(a * 6.0 + seed + sin(a * 4.0))), 5.0);
		float lift = smoothstep(-0.56, 0.76, -sin(a));
		d = r - 0.36 - 0.20 * lift - crown - (0.32 - 0.22 * t) * fan;
	}
	float limit = 0.04 - 0.39 * smoothstep(0.37, 1.0, t);
	float cloud = 1.0 - smoothstep(limit - 0.045, limit, d);
	float flicker = 0.055 * sin(a * 6.0 + r * 9.0 - 5.0 * t) + 0.04 * sin(a * 14.0 - seed);
	float temp = 0.43 - d + flicker - (mortar ? 0.94 : 0.58) * t;
	float spark = pow(max(0.0, sin(a * 9.0 + seed + 0.6 * sin(7.0 * a))), 6.0);
	float rays = (1.0 - smoothstep(0.0, 0.14, r - 0.38 - spark * 0.40)) * (1.0 - smoothstep(0.02, 0.47, t));
	float shell = (1.0 - smoothstep(0.008, 0.033, abs(d - 0.07))) * smoothstep(0.25, 0.84, sin(angle)) * (1.0 - t);
	vec3 cold = mortar ? vec3(0.24, 0.18, 0.27) : vec3(0.88, 0.05, 0.19);
	vec3 hot = mortar ? vec3(0.93, 0.39, 0.09) : vec3(1.0, 0.19, 0.02);
	vec3 c = mix(cold, hot, smoothstep(0.01, 0.24, temp));
	c = mix(c, vec3(1.0, 0.75, 0.07), smoothstep(0.29, 0.46, temp));
	c = mix(c, vec3(1.0, 1.0, 0.81), smoothstep(0.53, 0.68, temp));
	c += vec3(0.36, 0.68, 0.49) * (rays + shell);
	float hollow = smoothstep(0.36, 0.95, t) * (1.0 - smoothstep(0.1, 0.45, r + flicker));
	float alpha = clamp(cloud + rays + shell, 0.0, 1.0) * (1.0 - hollow);
	COLOR = vec4(c, alpha * shot.a);
}
