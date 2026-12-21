// Distances en coordonnées locales du quadrilatère, contours anticrénelés.
float mask(float d) {
	float aa = clamp(0.52 * fwidth(d), 0.0015, 0.05);
	return 1.0 - smoothstep(-aa, aa, d);
}

float stroke(float d, float width) {
	return mask(abs(d) - width);
}

float glow(float d, float falloff) {
	return exp(-abs(d) * falloff);
}

float contour(vec2 p, float sides, float a) {
	float step_angle = TAU / sides;
	return length(p) * cos(mod(a + 0.5 * step_angle, step_angle) - 0.5 * step_angle);
}

float hash21(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise(vec2 p) {
	vec2 f = fract(p);
	vec2 i = floor(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x), f.y);
}
