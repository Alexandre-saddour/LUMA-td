shader_type canvas_item;
render_mode unshaded;

// Les sommets transmettent la teinte (RG), la progression (B) et l’opacité (A).
varying vec4 souffle;

void vertex() {
	souffle = COLOR;
}

float branche(vec2 p, vec2 a, vec2 b, float largeur) {
	vec2 v = b - a;
	float t = clamp(dot(p - a, v) / dot(v, v), 0.0, 1.0);
	return length(p - a - t * v) - largeur * (1.0 - 0.55 * t);
}

float flocon(vec2 p) {
	// Replier les douze secteurs du cristal sur une demi-branche.
	vec2 q = abs(p);
	if (q.y > 0.57735 * q.x) {
		q = abs(vec2(dot(q, vec2(0.5, 0.866025)), dot(q, vec2(0.866025, -0.5))));
	}
	float d = branche(q, vec2(0.0), vec2(0.995, 0.0), 0.020);
	d = min(d, branche(q, vec2(0.30, 0.0), vec2(0.45, 0.26), 0.016));
	d = min(d, branche(q, vec2(0.52, 0.0), vec2(0.675, 0.265), 0.016));
	d = min(d, branche(q, vec2(0.60, 0.139), vec2(0.734, 0.139), 0.011));
	d = min(d, branche(q, vec2(0.71, 0.0), vec2(0.81, 0.173), 0.014));
	// De petites facettes en losange captent la lumière.
	d = min(d, abs(q.x - 0.46) * 0.52 + q.y - 0.052);
	d = min(d, abs(q.x - 0.92) * 0.48 + q.y - 0.036);
	return d;
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.12;
	float r = length(p);
	float f = souffle.b;
	float avance = min(1.0, f * 2.16);
	float rayon = 1.0 - (1.0 - avance) * (1.0 - avance);
	if (r > min(1.055, rayon + 0.16)) {
		discard;
	}
	float d = flocon(p);
	float a = atan(p.y, p.x + 0.00001);
	float vent = a + 1.6 * r - 2.6 * f;
	float s = sin(6.0 * vent);
	float crans = 0.5 + 0.5 * sin(18.0 * vent + s);
	float bord = rayon * (0.90 + 0.085 * s + 0.018 * crans);
	// Les filets du blizzard avancent plus vite que le givre laissé au sol.
	float vague = r - bord;
	float air = (1.0 - smoothstep(0.0, 0.19, abs(vague + 0.035)));
	float filet = 1.0 - smoothstep(0.003, 0.026, abs(vague));
	float volute = 1.0 - smoothstep(0.0, 0.015, abs(vague + 0.10 + 0.064 * s));
	float souffle_froid = 1.0 - smoothstep(0.25, 0.54, f);
	float ruban = smoothstep(-0.65, 0.90, s);
	float blanc = (filet + 0.78 * volute) * ruban * souffle_froid;
	float brume = 0.65 * air * (0.16 + 0.84 * ruban) * souffle_froid;
	float gel = 1.0 - smoothstep(rayon - 0.085, rayon + 0.045, r);
	gel *= 1.0 - smoothstep(0.38, 0.89, f + (1.0 - r) * 0.24 + crans * 0.05);
	float nervure = (1.0 - smoothstep(-0.005, 0.006, d)) * gel;
	float halo = exp(-24.0 * max(0.0, d)) * gel;
	float coeur = 1.0 - smoothstep(-0.015, 0.001, d);
	// Reflets bleus et mauves entre les branches, puis fusion depuis la base.
	float prisme = 0.5 + 0.5 * sin(12.0 * a + 1.4 * r - 3.0 * f);
	vec3 reflet = mix(vec3(0.16, 0.45, 1.0), vec3(souffle.rg, 1.0), 0.14 + 0.37 * prisme);
	vec3 azur = mix(reflet, vec3(0.39, 1.0, 1.0), 0.38 * air + 0.42 * halo);
	vec3 glace = mix(azur, vec3(0.94, 1.0, 1.0), clamp(blanc + coeur * nervure, 0.0, 1.0));
	float alpha = clamp(0.07 * gel + 0.59 * halo + 0.34 * nervure + brume + blanc, 0.0, 1.0);
	COLOR = vec4(glace, souffle.a * alpha * (1.0 - smoothstep(1.0, 1.055, r)));
}
