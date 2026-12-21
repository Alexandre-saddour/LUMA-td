shader_type canvas_item;
render_mode unshaded;

// Table de projection, sous les personnages et les ondes de sol.
void fragment() {
	vec2 p = (UV - vec2(0.6, 0.455)) * vec2(1.78, 1.0);
	vec3 sky = texture(TEXTURE, UV).rgb;
	vec3 tint = mix(vec3(0.035, 0.07, 0.18), vec3(0.12, 0.20, 0.45), exp(-3.1 * dot(p, p)));
	float glow = exp(-12.0 * abs(p.y + 0.08) - 1.7 * abs(p.x));
	vec3 bg = mix(tint, sky, 0.55) + vec3(0.12, 0.07, 0.21) * glow;
	vec2 g = vec2(p.x, (p.y - 0.13) * 1.62);
	vec2 m = mat2(vec2(0.707, -0.707), vec2(0.707, 0.707)) * g * 8.5;
	vec2 dist = abs(fract(m - 0.5) - 0.5) / max(fwidth(m), vec2(0.001));
	float line = 1.0 - smoothstep(0.08, 1.0, min(dist.x, dist.y));
	float star = 1.0 - smoothstep(0.16, 1.8, length(dist));
	float mask = exp(-3.0 * g.x * g.x - 6.0 * g.y * g.y) * smoothstep(-0.15, 0.12, p.y);
	bg += (0.18 * line + 0.51 * star) * vec3(0.26, 0.76, 1.0) * mask;
	COLOR = vec4(bg, 1.0);
}
