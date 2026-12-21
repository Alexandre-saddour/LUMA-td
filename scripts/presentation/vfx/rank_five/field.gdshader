shader_type canvas_item;
render_mode unshaded;

// Ces effets sont dessinés sous les acteurs. Le rayon utile tombe à 0,95.
#include "res://scripts/presentation/vfx/rank_five/lines.gdshaderinc"

varying vec4 params;
void vertex() {
	params = COLOR;
}

// Un rideau de raies d'aurore se soulève derrière le flocon.
vec4 aurora(vec2 p, float r, float a, float t, float seed) {
	float x = p.x;
	float foot = -0.43 * sqrt(max(0.0, 1.0 - x * x)) + 0.11 * sin(7.0 * x + 3.0 * t + seed);
	float h = foot - p.y;
	float noise1 = noise(vec2(x * 13.0 + 1.42 * t, 3.1 * t + seed));
	float streak = 0.5 + 0.5 * sin(x * 132.0 + 11.0 * noise1 - t * 9.0);
	float veil = h / (0.32 + 0.31 * noise1);
	float curtain = (1.0 - smoothstep(0.0, 1.0, veil)) * smoothstep(-0.15, 0.035, h);
	float light = curtain * (0.25 + 0.19 * streak + 0.79 * noise1) + 0.59 * glow(h, 30.0);
	float arc = r - 0.84 + 0.046 * sin(6.0 * a + t * 4.0);
	float wave = glow(arc, 20.0) * (0.48 + 0.33 * cos(a * 12.0 - t * 8.0));
	float diamond = stroke(contour(p, 6.0, a + 0.52) - 0.77, 0.006);
	vec3 rgb = mix(vec3(0.02, 0.97, 0.93), vec3(0.45, 0.19, 1.0), smoothstep(0.03, 0.54, h + 0.13 * sin(x * 9.0 + t)));
	rgb += vec3(0.62, 0.4, 0.42) * (wave + diamond + 0.71 * glow(h, 19.0));
	return vec4(rgb, light + wave + 0.79 * diamond);
}

// Un pétale en coordonnées polaires. Le pli central, la lèvre et les nervures
// suivent la courbure du pétale au lieu de tourner avec le sol.
vec4 petal(float r, float a, float t, float size, float inner) {
	float along = r / max(size, 0.001);
	float phi = a * (10.0 - inner * 2.0) + along * (1.77 - 3.10 * inner);
	float side = abs(fract(0.5 + phi / TAU) * 2.0 - 1.0);
	float width = 0.96 - 0.56 * pow(side, 1.42);
	// Quand le lotus est encore fermé, seul le centre doit luire.
	float d = r - width * size;
	float edge = glow(d, 52.0);
	float fold = glow(side, 7.0) * smoothstep(0.13, 0.61, along);
	float veins = 0.5 + 0.5 * sin(side * 24.0 + 5.0 * along);
	float sheen = glow(along - 0.60 - 0.24 * sin(4.0 * a - 11.0 * t) + side * 0.21, 12.0);
	float silk = 0.26 * veins + 0.54 * fold + 0.68 * sheen;
	float lip = stroke(d, 0.006) + 0.57 * stroke(d + 0.021, 0.0045);
	vec3 rgb = mix(vec3(0.56, 0.015, 0.31), vec3(1.0, 0.20 + 0.14 * inner, 0.48), 0.39 + 0.61 * cos(phi + 0.9));
	rgb += vec3(0.52, 0.32, 0.25) * silk;
	rgb = mix(rgb, vec3(1.0, 0.84, 0.42), min(1.0, 0.49 * edge + lip + 0.54 * fold));
	return vec4(rgb, clamp(mask(d) * (0.65 + 0.29 * silk) + 0.37 * edge + lip, 0.0, 1.0));
}

vec4 lotus(float r, float a, float t, float seed) {
	float open = 1.0 - pow(1.0 - min(1.0, t * 2.97), 3.0);
	float heart = 1.0 - pow(1.0 - clamp((t - 0.097) * 2.8, 0.0, 1.0), 3.0);
	float close = 1.0 - 0.76 * smoothstep(0.59, 1.0, t);
	vec4 petals = petal(r, a + seed - 0.39 * open - 0.31 * t, t, open * close * 0.98, 0.0);
	vec4 centre = petal(r, a - seed + 0.54 * heart + 0.25 * t, t, heart * close * 0.64, 1.0);
	centre.a *= smoothstep(0.10, 0.23, t);
	vec3 rgb = mix(petals.rgb, centre.rgb, centre.a);
	float star = stroke(r - 0.89 * open, 0.004) * (0.48 + 0.52 * cos(20.0 * a + t * 6.0));
	return vec4(rgb + vec3(0.9, 0.61, 0.35) * star, max(petals.a, centre.a) + star);
}

// Coordonnées de la cellule hexagonale la plus proche.
vec2 cell(vec2 p) {
	vec2 step_size = vec2(1.0, 1.73205);
	vec2 a = mod(p, step_size) - 0.5 * step_size;
	vec2 b = mod(p + 0.5 * step_size, step_size) - 0.5 * step_size;
	return dot(a, a) < dot(b, b) ? a : b;
}

vec4 dome(vec2 p, float r, float a, float t, float seed) {
	float radius = 0.95 * (1.0 - pow(1.0 - min(1.0, t * 3.8), 3.0));
	float u = r / max(0.001, radius);
	float z = sqrt(max(0.0, 1.0 - u * u));
	vec2 grid = p * 8.8 / (1.0 + z * 0.58);
	vec2 local = cell(grid);
	vec2 centre = grid - local;
	float edge = max(abs(local.x), dot(abs(local), vec2(0.5, 0.866025))) - 0.5;
	float pulse = length(centre) * 0.113 - 1.48 * t + 0.04 * sin(a * 3.0 + seed);
	float burn = glow(pulse + 0.044, 8.0);
	float gap = 1.0 - smoothstep(0.46, 0.82, t + 0.28 * hash21(centre));
	float circuit = stroke(edge, 0.018) + 0.43 * stroke(edge + 0.078, 0.012);
	float corona = glow(u - 0.945, 16.0);
	float stream = glow(r - radius + 0.056 + 0.031 * sin(10.0 * a - 12.0 * t + seed), 72.0);
	float arc = stroke(u - 0.97, 0.007);
	float light = circuit * (0.28 + burn + 0.56 * corona) * gap + arc + stream;
	vec3 rgb = mix(vec3(0.17, 0.02, 0.62), vec3(0.69, 0.17, 1.0), 0.58 * burn + 0.41 * corona + 0.36 * light);
	rgb += vec3(0.19, 0.79, 0.84) * (light + 0.41 * burn);
	return vec4(rgb, mask(u - 1.0) * (0.24 * gap + light + 0.41 * corona + 0.31 * burn));
}

// Fractures de lave dans la surface, de l'épicentre vers le bord.
vec4 magma(vec2 p, float r, float a, float t, float seed) {
	float n = noise(9.0 * p + seed) + 0.53 * noise(24.0 * p);
	float heat = 1.0 - smoothstep(0.52, 1.0, t);
	float front = 0.92 * (1.0 - pow(1.0 - min(1.0, t * 3.9), 3.0));
	float d = r - front + 0.12 * (n - 0.6);
	float crack = abs(sin(a * 5.0 + seed + n * 2.67)) * r;
	float branch = abs(sin(a * 9.0 - r * 9.0 + n * 3.0)) * r;
	float s = min(crack, branch + 0.012);
	float lava = stroke(s, 0.021 * heat) + glow(s, 23.0) * 0.66;
	float edge = glow(d + 0.063, 28.0);
	vec3 rgb = mix(vec3(0.11, 0.04, 0.12), vec3(1.0, 0.16, 0.024), clamp(lava + edge, 0.0, 1.0) * heat);
	rgb += vec3(1.0, 0.65, 0.095) * (glow(s, 61.0) + stroke(d + 0.06, 0.012)) * heat;
	return vec4(rgb, mask(d) * (0.50 + lava + edge));
}

// Les parois des bulles se déplacent dans le tourbillon. La marée suit les quatre pulsations.
vec4 whirlpool(vec2 p, float r, float a, float t, float seed) {
	float u = fract(4.0 * t);
	float angle = 2.0 * t + 0.38 * sin(7.0 * r + 8.0 * t + seed);
	vec2 q = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * p * 3.4;
	float first = 8.0;
	float second = 8.0;
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 cell_id = vec2(float(i), float(j));
			float h = hash21(floor(q) + cell_id) * TAU + t * 4.0;
			vec2 delta = cell_id - fract(q) + 0.5 + 0.35 * vec2(cos(h), sin(h * 1.4));
			float dist = dot(delta, delta);
			second = min(second, max(first, dist));
			first = min(first, dist);
		}
	}
	float walls = glow(second - first, 9.0);
	float tide = r - 0.91 * sqrt(u);
	float froth = glow(tide, 24.0) * (1.0 - u * u);
	float swirl = glow(sin(a * 3.0 + r * 8.0 + t * 12.0), 6.0);
	float edge = r - 0.89 - 0.022 * sin(a * 8.0 + seed + 9.0 * t);
	float life = smoothstep(0.0, 0.11, t) * (1.0 - smoothstep(0.84, 1.0, t));
	vec3 rgb = mix(vec3(0.0, 0.28, 0.18), vec3(0.60, 1.0, 0.04), 0.79 * walls + swirl * 0.65);
	rgb += vec3(0.59, 0.92, 0.12) * (froth + glow(edge, 46.0));
	return vec4(rgb, life * mask(edge) * (0.58 + 0.57 * walls + froth));
}

void fragment() {
	int kind = int(floor(UV.x * 0.5));
	vec2 p = (UV - vec2(float(kind) * 2.0, 0.0)) * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	float t = params.r;
	float seed = params.g * TAU;
	vec4 c;
	if (kind == 0) {
		c = aurora(p, r, a, t, seed);
	} else if (kind == 1 || kind == 5) {
		c = lotus(r, a, t, seed);
		if (kind == 5) {
			// Transfert garde les contours dorés du lotus et éclaire ses pétales.
			c.rgb = mix(vec3(c.g, c.r, c.b + 0.22 * c.r), c.rgb, smoothstep(0.52, 0.81, c.g));
		}
	} else if (kind == 2) {
		c = dome(p, r, a, t, seed);
	} else if (kind == 3) {
		c = magma(p, r, a, t, seed);
	} else {
		c = whirlpool(p, r, a, t, seed);
	}
	float edge = 1.0 - smoothstep(0.956, 1.0, r);
	COLOR = vec4(clamp(c.rgb, vec3(0.0), vec3(1.0)), clamp(c.a, 0.0, 1.0) * edge * params.a);
}
