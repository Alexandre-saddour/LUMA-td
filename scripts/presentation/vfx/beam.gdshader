shader_type canvas_item;
render_mode unshaded;

// Rectangles orientés dans l'axe du canon. Rouge = âge en secondes,
// vert = type de faisceau, bleu = phase, alpha = puissance.
varying vec4 shot;
void vertex() {
	shot = COLOR;
}

float band(float d, float half_width) {
	float aa = max(fwidth(d) * 0.62, 0.012);
	return 1.0 - smoothstep(half_width - aa, half_width + aa, abs(d));
}

#include "res://scripts/presentation/vfx/rank_five/beam.gdshaderinc"

vec4 regular_beam(float x, float y, bool red) {
	float t = shot.r;
	float k = floor(shot.g * 3.0 + 0.5);
	float seed = shot.b * TAU;
	float edge = smoothstep(0.0, 0.025, x) * (1.0 - smoothstep(0.975, 1.0, x));
	float white = 0.0;
	float light = 0.0;
	float a = 0.0;
	vec3 tint;
	vec3 heart;
	if (k < 0.5) {
		// Luciole, deux fils de pollen qui s'enroulent autour d'une étincelle.
		float front = min(t / 0.100, 1.0);
		float life = 1.0 - smoothstep(0.09, 0.184, t);
		float tail = smoothstep(-0.02, 0.01, front - x) * (1.0 - smoothstep(0.0, 0.74, front - x));
		float twist = 0.37 * sin(PI * x) * sin(9.0 * x + seed - 16.0 * t);
		float thread = min(abs(y - twist), abs(y + twist));
		float inner = band(y, 0.095 * tail);
		float wisp = band(thread, 0.048);
		white = inner * tail;
		light = 0.78 * wisp + exp(-4.2 * abs(y));
		a = life * tail * (inner + wisp + 0.94 * exp(-4.5 * abs(y)));
		tint = vec3(0.22, 0.91, 0.57);
		heart = mix(vec3(0.98, 1.0, 0.35), vec3(1.0, 0.61, 0.01), inner);
	} else if (k < 1.5) {
		// Canon lourd, combustion brève et stries latérales qui se détachent.
		float front = min(1.0, t / 0.084);
		float lag = front - x;
		float hot = (1.0 - smoothstep(0.0, 0.49, lag)) * smoothstep(-0.02, 0.02, lag);
		float life = 1.0 - smoothstep(0.075, 0.2, t);
		float d = abs(y) + 0.027 * sin(22.0 * x + 7.0 * y + seed);
		float flare = exp(-3.2 * d);
		float trail = 0.82 * band(d - 0.41 - 0.1 * lag, 0.037) * hot;
		white = band(d, 0.11) * hot;
		light = band(d, 0.21) * hot + trail;
		a = (hot * (1.5 * flare + light) + trail + 0.25 * flare * step(0.0, lag)) * life;
		tint = vec3(1.0, 0.05, 0.11);
		heart = vec3(1.0, 0.57, 0.01);
	} else if (k < 2.5) {
		// Sniper, aiguille et dédoublement spectral après l'impact.
		float decay = 1.0 - smoothstep(0.035, 0.31, t);
		float ray = band(y, 0.085 * decay);
		float split = (0.08 + t * 1.85) * sin(x * PI);
		float ghost = band(abs(y) - split, 0.04) * decay;
		white = ray;
		light = ray + 0.53 * ghost;
		a = (ray + 0.9 * exp(-5.4 * abs(y)) + 0.77 * ghost) * decay;
		tint = mix(vec3(0.01, 0.66, 0.95), vec3(0.72, 0.23, 1.0), smoothstep(0.01, 0.24, y));
		heart = vec3(0.44, 1.0, 1.0);
	} else {
		// Railgun, onde hélicoïdale autour d'un trait de plasma traversant.
		float life = 1.0 - smoothstep(0.045, 0.37, t);
		float hot = 1.0 - smoothstep(0.06, 0.23, t);
		float phase = 23.0 * x - 27.0 * t + seed;
		float helix = (0.35 + t * 0.96) * sin(phase);
		float coil = band(abs(y) - abs(helix), 0.027 + 0.024 * hot);
		float d = abs(y + 0.015 * sin(x * 31.0 - t * 42.0));
		float current = 0.5 + 0.5 * cos(phase * 2.0);
		float mid = band(d, 0.07 + 0.17 * hot);
		white = band(d, 0.048 + 0.063 * hot) * hot + coil * current * 0.69;
		light = max(mid, coil) + 0.5 * exp(-4.9 * d);
		a = (1.15 * exp(-3.7 * d) + mid + 0.97 * coil) * life;
		tint = vec3(0.10, 0.14, 0.92);
		heart = vec3(0.02, 0.95, 1.0);
	}
	if (red) {
		tint = vec3(0.82, 0.0, 0.06);
		heart = vec3(1.0, 0.045, 0.015);
		white *= 0.36;
	}
	vec3 rgb = mix(tint, heart, clamp(light, 0.0, 1.0));
	return vec4(mix(rgb, vec3(1.0, 1.0, 0.94), clamp(white, 0.0, 1.0)),
		clamp(a, 0.0, 1.0) * edge * shot.a * (1.0 - smoothstep(0.8, 1.0, abs(y))));
}

void fragment() {
	float motif = floor(UV.x * 0.5);
	float x = UV.x - 2.0 * motif;
	float y = UV.y * 2.0 - 1.0;
	if (motif > 0.0) {
		COLOR = max_beam(x, y, shot, motif);
	} else {
		COLOR = regular_beam(x, y, motif < 0.0);
	}
}
