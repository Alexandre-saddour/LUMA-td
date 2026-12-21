shader_type canvas_item;
render_mode unshaded;

// Motifs de premier plan du rang 5. R = progression locale, G = phase.
#include "res://scripts/presentation/vfx/rank_five/lines.gdshaderinc"

varying vec4 params;
void vertex() {
	params = COLOR;
}

// Une plaque de blindage éclate en six secteurs. Les stries glissent vers le bord.
vec4 fracture(vec2 p, float r, float a, float t, float seed) {
	float sector = a + 0.27;
	float hex = contour(p, 6.0, sector);
	float h = hex - 0.68;
	float crack = abs(sin(sector * 3.0 + 0.16 * sin(18.0 * r + seed))) * r;
	float gap = 0.015 + 0.35 * t * t;
	float plate = mask(h) * mask(gap - crack) * mask(0.34 + 0.43 * t - r);
	float line = stroke(h, 0.018) + stroke(h + 0.059, 0.007);
	float cut = stroke(crack - gap, 0.012);
	float spike = pow(abs(cos(a * 6.0 + 0.1 * sin(9.0 * a + seed))), 19.0);
	float blast = mask(r - 0.38 - 0.49 * spike) * mask(t * 0.9 - r);
	float ring = stroke(r - 0.84, 0.013) * smoothstep(-0.55, 0.51, cos(6.0 * a - 3.0 * t));
	vec3 rgb = mix(vec3(0.20, 0.028, 0.11), vec3(1.0, 0.13, 0.012), glow(h, 7.0) + glow(crack - gap, 10.0));
	rgb += vec3(1.0, 0.55, 0.04) * (line + cut + ring + blast);
	rgb += vec3(1.0, 0.72, 0.47) * (glow(h, 52.0) + pow(blast * spike, 2.0));
	return vec4(rgb, plate * 0.8 + (line + ring) * mask(gap - crack) + blast + 0.38 * glow(h, 13.0));
}

// Couronne d'accélération. Les 3 secteurs et la bague interne tournent en sens inverse.
vec4 coils(vec2 p, float r, float a, float t, float seed) {
	float phi = 3.0 * a + seed + t * 6.0;
	float gate = smoothstep(-0.60, -0.47, cos(phi));
	float outside = stroke(r - 0.78, 0.042) * gate;
	float ticks = stroke(r - 0.89, 0.016) * smoothstep(-0.1, 0.23, cos(27.0 * a - t * 9.0));
	float inner = stroke(r - 0.62, 0.021) * smoothstep(-0.5, 0.04, sin(6.0 * a - t * 12.0));
	float glyph = mask(abs(r - 0.76) + 0.23 * abs(sin(phi * 0.5)) - 0.13);
	float halo = glow(r - 0.71, 8.0);
	vec3 rgb = mix(vec3(0.55, 0.04, 1.0), vec3(0.09, 0.91, 1.0), 0.5 + 0.5 * sin(a + t * 5.0));
	rgb += vec3(0.6, 0.64, 0.73) * (outside + inner + glyph);
	return vec4(rgb, outside + inner + ticks + glyph + 0.46 * halo);
}

// Éruption solaire. Les langues de feu tournent et se détachent avant l'extinction du disque.
vec4 solar(vec2 p, float r, float a, float t, float seed) {
	float angle = a * 5.0 + seed + t * 5.0 - 4.0 * r;
	float swirl = sin(2.0 * angle + 1.8 * sin(angle) + t * 4.0);
	float detail = noise(p * 14.0 - vec2(t * 3.0, seed + t * 6.0));
	float tongue = pow(abs(cos(angle * 0.5 + 0.23 * swirl)), 3.5);
	float rim = r - 0.57 - 0.018 * swirl - 0.05 * (detail - 0.5);
	float flare = abs(rim - 0.26 * tongue - 0.047 * sin(angle * 4.0 + t * 7.0));
	float light = glow(flare, 26.0) + glow(rim, 11.0);
	float jet = stroke(flare, 0.017) + 0.68 * stroke(flare + 0.073 * swirl, 0.009);
	float body = mask(rim) * smoothstep(0.13, 0.57, r + t * 0.21);
	vec3 rgb = mix(vec3(0.69, 0.013, 0.18), vec3(1.0, 0.36, 0.006), clamp(light + 0.21 * detail, 0.0, 1.0));
	rgb += vec3(0.69, 0.48, 0.05) * (jet + light);
	rgb += vec3(1.0, 1.0, 0.82) * glow(rim, 46.0);
	return vec4(rgb, body * 0.77 + jet + light * 0.93);
}

// Colonne du mortier. Les stries accélèrent vers le sol puis remontent dans le panache.
vec4 strike(vec2 p, float t, float seed) {
	float h = 0.5 - p.y * 0.5;
	float w = 0.10 + 0.24 * (1.0 - h) + 0.41 * t * t;
	float x = abs(p.x);
	float s = p.x / w;
	float flame = noise(vec2(s * 5.0 + seed, h * 2.4 + t * 5.0));
	float rays = pow(abs(cos(s * 11.0 + 1.1 * flame)), 8.0);
	float core = mask(x - w * (0.32 + flame * 0.52));
	float outer = mask(x - w * (0.52 + flame * 1.18)) * rays;
	float alpha = core + 0.87 * outer + glow(x, 6.0);
	vec3 rgb = mix(vec3(1.0, 0.18, 0.01), vec3(1.0, 0.77, 0.08), core);
	rgb += vec3(0.2, 0.52, 0.89) * max(outer, glow(s, 1.2) + 0.51 * core);
	return vec4(rgb, alpha * (1.0 - smoothstep(0.4, 1.0, h)) * smoothstep(0.0, 0.070, h));
}

// Coupe d'une couronne de liquide. La lèvre étirée se fragmente en perles.
vec4 splash(vec2 p, float t, float seed) {
	float h = 0.5 - 0.5 * p.y;
	float x = p.x / (0.69 + 0.38 * h);
	float a = asin(clamp(x, -1.0, 1.0));
	float crest = 0.50 + 0.12 * sin(a * 9.0 + seed + t * 2.2)
		+ 0.25 * pow(0.5 + 0.5 * cos(a * 17.0 - seed), 3.0) + 0.14 * x * x;
	float edge = h - crest;
	float foot = h - 0.11 + 0.072 * cos(a);
	float side = abs(x) - 0.95;
	float d = max(edge, max(side, -foot));
	float glass = 0.5 + 0.5 * cos(13.0 * a + 0.79 * sin(21.0 * a - h * 6.0));
	float rim = glow(edge, 26.0) + glow(side, 31.0);
	float reflection = stroke(edge + 0.066, 0.009) * smoothstep(0.2, 0.7, glass);
	float wall = mask(d) * (0.32 + glass * 0.57) * smoothstep(0.12, 0.64, abs(x) + 0.31 * h);
	vec3 rgb = mix(vec3(0.013, 0.77, 0.35), vec3(0.75, 1.0, 0.02), 0.52 * glass + rim * 0.65);
	rgb += vec3(0.51, 0.42, 0.69) * (rim + reflection);
	return vec4(rgb, (wall + mask(d - 0.008) * (rim + reflection)) * smoothstep(0.0, 0.14, foot));
}

// Tronc ramifié d'un éclair dirigé vers un point, continu d'une image à l'autre.
vec4 lightning(vec2 p, float t, float seed) {
	float h = 0.5 - 0.5 * p.y;
	float u = h * 6.0 + seed;
	float n = noise(vec2(u, t * 6.0)) - 0.5;
	float saw = abs(fract(1.48 * u + n) - 0.5) - 0.25;
	float bolt = (n + 0.42 * saw + 0.057 * sin(u * 9.0 + t * 9.0)) * smoothstep(0.0, 0.44, h);
	float x = abs(p.x - bolt);
	float fork = abs(p.x - bolt - (h - 0.54) * 1.9);
	float branch = stroke(fork, 0.016) * smoothstep(0.13, 0.53, h) * step(h, 0.54);
	float inner = stroke(x, 0.021) + branch;
	vec3 rgb = mix(vec3(0.54, 0.08, 1.0), vec3(0.26, 0.87, 1.0), glow(x, 8.0));
	rgb += vec3(0.91, 0.66, 0.93) * inner;
	return vec4(rgb, (inner + 0.68 * glow(x, 6.0)) * (1.0 - smoothstep(0.4, 1.0, h)));
}

// La moitié arrière de l'anneau est occultée par le soleil. Deux filaments
// chauffent successivement lorsqu'une onde les traverse.
vec4 orbit(vec2 p, float r, float a, float t, float seed) {
	float behind = (1.0 - smoothstep(-0.2, 0.0, p.y)) * (1.0 - smoothstep(0.35, 0.54, abs(p.x)));
	float u = a + t * 5.2 + seed;
	float spin = 0.5 + 0.5 * sin(u * 3.0);
	float edge = r - 0.81 + 0.017 * sin(a * 2.0 + t * 4.0);
	float inner = edge + 0.086 - 0.037 * cos(u * 4.0);
	float fire = glow(edge, 14.0) + glow(inner, 24.0) * spin;
	float wire = stroke(edge, 0.019 + 0.013 * spin) + stroke(inner, 0.012) * spin;
	float dust = pow(abs(cos(a * 23.0 + t * 49.0 + seed)), 14.0) * stroke(edge - 0.093, 0.015);
	vec3 rgb = mix(vec3(1.0, 0.16, 0.008), vec3(1.0, 0.71, 0.09), fire);
	rgb += vec3(0.45, 0.57, 0.65) * (wire + dust);
	return vec4(rgb, (wire + fire * 0.85 + dust) * (1.0 - behind));
}

void fragment() {
	int kind = int(floor(UV.x * 0.5));
	vec2 p = (UV - vec2(float(kind) * 2.0, 0.0)) * 2.0 - 1.0;
	float t = params.r;
	float seed = params.g * TAU;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	vec4 c;
	if (kind == 1) {
		c = fracture(p, r, a, t, seed);
	} else if (kind == 3) {
		c = coils(p, r, a, t, seed);
	} else if (kind == 4) {
		c = solar(p, r, a, t, seed);
	} else if (kind == 5) {
		c = strike(p, t, seed);
	} else if (kind == 6) {
		c = splash(p, t, seed);
	} else if (kind == 7) {
		c = lightning(p, t, seed);
	} else {
		c = orbit(p, r, a, t, seed);
	}
	float edge = 1.0 - smoothstep(0.95, 1.0, max(abs(p.x), abs(p.y)));
	COLOR = vec4(clamp(c.rgb, vec3(0.0), vec3(1.0)), clamp(c.a, 0.0, 1.0) * params.a * edge);
}
