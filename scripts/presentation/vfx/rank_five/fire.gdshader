shader_type canvas_item;
render_mode unshaded;

// Motifs au sol et langues de feu. La simulation pilote aussi le scintillement.
#include "res://scripts/presentation/vfx/rank_five/lines.gdshaderinc"
#include "couronne.gdshaderinc"
varying vec4 params;
void vertex() {
	if (abs(UV.y) > 1.0) {
		couronne(VERTEX, UV, COLOR, false);
	}
	params = COLOR;
}

vec3 heat(float v) {
	vec3 coals = mix(vec3(0.35, 0.035, 0.12), vec3(1.0, 0.23, 0.025), smoothstep(0.0, 0.58, v));
	vec3 fire = mix(vec3(1.0, 0.57, 0.028), vec3(1.0, 0.98, 0.68), smoothstep(0.8, 1.16, v));
	return mix(coals, fire, smoothstep(0.51, 0.8, v));
}

vec4 embers(vec2 p, float t, float seed) {
	float r = length(p);
	float n = noise(3.2 * p + seed + t * 0.52);
	float dust = noise(p * 12.0 - vec2(0.0, t * 1.3));
	float d = r - 0.88 + 0.09 * (n - 0.5) + 0.043 * (dust - 0.5);
	// Les fissures restent ancrées au terrain pendant que les braises pulsent.
	float rock = noise(p * 5.2 + seed) + 0.13 * noise(p * 18.0 + seed);
	float vein = glow(rock - 0.53, 26.0) * (0.33 + n);
	float rim = glow(d, 24.0);
	float pool = mask(d);
	float h = 0.12 + 0.23 * n + 0.13 * dust + 0.77 * rim + 0.72 * vein + 0.055 * sin(18.0 * t + 9.0 * r);
	float halo = 0.43 * glow(d, 10.0);
	return vec4(heat(h), (pool * 0.81 + halo + 0.39 * rim) * (1.0 - smoothstep(0.95, 1.0, r)));
}

vec4 ring(vec2 p, float t, float seed) {
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001);
	// Boucle de huit secondes sans fermeture ni nouveau front d'onde.
	float d = r - 0.91;
	float n = noise(9.0 * p + seed + 1.5 * vec2(cos(t), sin(t)));
	float tongues = sin(a * 24.0 - r * 18.0 + t * 12.0 + 5.0 * n);
	float band = d + 0.027 * tongues + 0.051 * n;
	float ring = glow(band, 27.0) + 0.36 * glow(d, 12.0);
	float echo = -0.15 - 0.07 * sin(a * 5.0 - 4.0 * t);
	float spiral = glow(d - echo, 88.0) * smoothstep(0.0, 0.8, sin(a * 5.0 - 4.0 * t));
	float sparks = stroke(d, 0.0075) + stroke(d + 0.041, 0.004) * smoothstep(0.1, 0.9, n);
	float haze = 0.31 * (1.0 - smoothstep(-0.2, 0.05, d)) * smoothstep(0.0, 0.44, r);
	float h = 0.32 + 0.58 * ring + 0.24 * n + sparks + spiral;
	float alpha = clamp(haze + 1.35 * ring + spiral + sparks, 0.0, 1.0);
	return vec4(heat(h), alpha * (1.0 - smoothstep(0.94, 1.0, r)));
}

vec4 tongue(vec2 p, float t, float seed) {
	float h = 0.5 - p.y * 0.5;
	float z = 2.0 * TAU * t + seed;
	float x = p.x + h * (0.27 * sin(z - 6.0 * h) + 0.18 * sin(3.0 * TAU * t + 1.74 * seed - 11.0 * h));
	float width = (0.75 + 0.11 * sin(2.0 * z - h * 8.0)) * (1.0 - h) * smoothstep(0.01, 0.26, h);
	float d = abs(x) - width;
	float shape = mask(d) * (1.0 - smoothstep(0.88, 0.98, h));
	float core = mask(d + 0.13 + 0.21 * h);
	float v = 0.42 + 0.37 * core + 0.47 * (1.0 - h) - 0.24 * abs(x);
	return vec4(heat(v), shape + 0.31 * glow(d, 6.0) * sin(PI * h));
}

void fragment() {
	float motif = floor(UV.x * 0.5);
	vec2 p = (UV - vec2(2.0 * motif, 0.0)) * 2.0 - 1.0;
	float t = params.r;
	float seed = params.g * TAU;
	vec4 result;
	if (motif < 0.5) {
		result = embers(p, t * 2.0, seed);
	} else if (motif < 1.5) {
		result = ring(p, TAU * t, seed);
	} else {
		result = tongue(p, t, seed);
	}
	COLOR = vec4(result.rgb, min(1.0, result.a) * params.a);
}
