float alea(vec2 p) {
	vec3 u = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	u += dot(u, u.yzx + 33.33);
	return fract((u.x + u.y) * u.z);
}

float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 s = f * f * (3.0 - 2.0 * f);
	float a = alea(i);
	float b = alea(i + vec2(1.0, 0.0));
	float c = alea(i + vec2(0.0, 1.0));
	float d = alea(i + vec2(1.0));
	float lisse = mix(mix(a, b, s.x), mix(c, d, s.x), s.y);
	float pan = f.x + f.y < 1.0 ? a + (b-a)*f.x + (c-a)*f.y : d + (c-d)*(1.0-f.x) + (b-d)*(1.0-f.y);
	return mix(lisse, pan, facettes);
}

