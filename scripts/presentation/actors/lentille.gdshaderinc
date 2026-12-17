// Le motif de verre vient du PNG de la boutique. La monture et son angle
// viennent de la vue du bois. Chaque tour partage le matériau, pas sa visée.
uniform sampler2D illustration : source_color, filter_linear_mipmap, repeat_disable;
instance uniform vec2 lens_center = vec2(0.5, 0.75);
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

vec3 glass(vec3 shell, vec2 uv, vec4 source, vec2 radii) {
	if (lens_center.y < 0.5) {
		return shell;
	}
	vec2 p = (uv - lens_center) / radii;
	// La face du verre devient elliptique de profil.
	if (abs(lens_center.x - 0.5) > 0.32) {
		p.x *= 2.15;
	} else if (abs(lens_center.x - 0.5) > 0.1) {
		p.x = p.x * 1.18 + sign(lens_center.x - 0.5) * p.y * 0.31;
	}
	vec2 disc = vec2(p.x - 0.16 * p.y, p.y);
	vec3 art = texture(illustration, source.xy + source.zw * disc).rgb;
	return mix(art, shell, smoothstep(1.12, 1.22, length(p)));
}
