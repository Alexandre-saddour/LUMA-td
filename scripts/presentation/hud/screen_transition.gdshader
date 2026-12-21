shader_type canvas_item;
render_mode unshaded, blend_disabled;

// La sous-vue contient la dernière image affichée. La destination est déjà vivante.
uniform sampler2D previous : filter_linear, repeat_disable;
uniform sampler2D destination : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 extent;
uniform float progress : hint_range(0.0, 1.0);
uniform bool returning;
uniform int effect;
uniform vec4 button;
uniform float button_open;
uniform float corner_radius;
uniform vec4 card;
uniform vec4 field;
uniform vec4 window_box;
uniform float panel_offset;
uniform float panel_width;
uniform bool layered;
uniform float fixed_header;
uniform vec3 previous_frame;

const int BUTTON = 1;
const int ATLAS = 2;
const int DRAWER = 3;
const int DIALOG = 4;
const int PAGE = 5;
const int FOCUS = 6;
const int SHOWCASE = 7;

float rounded_box(vec2 p, vec2 half_size, float radius) {
	vec2 q = abs(p) - half_size + radius;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

// Distance sur le périmètre à partir du milieu du bord supérieur.
// Une étoile garde sa vitesse sur les côtés droits et dans les quatre virages.
float perimeter(vec2 p, vec2 half_size, float radius) {
	vec2 straight = half_size - radius;
	vec2 q = abs(p);
	float quarter = straight.x + straight.y + 0.5 * PI * radius;
	float arc;
	if (q.x <= straight.x) {
		arc = q.x;
	} else if (q.y <= straight.y) {
		arc = quarter - q.y;
	} else {
		arc = straight.x + radius * atan(q.x - straight.x, q.y - straight.y);
	}
	if (p.y > 0.0) {
		arc = 2.0 * quarter - arc;
	}
	return p.x < 0.0 ? 4.0 * quarter - arc : arc;
}

vec3 expand_button(vec2 p, float t) {
	// Souligner le bouton à sa taille exacte avant de l’ouvrir. Garder ses
	// proportions au départ, puis déployer le côté court jusqu’au bord opposé.
	float k = button_open;
	vec2 full = extent + 208.0;
	vec2 fit = button.zw * min(full.x / button.z, full.y / button.w);
	vec2 box = mix(button.zw, mix(fit, full, smoothstep(0.13, 1.0, k)), k);
	vec2 travel = (box - button.zw) / (full - button.zw);
	vec2 origin = button.xy + 0.5 * button.zw;
	vec2 center = mix(origin, extent * 0.5, travel);
	float growth = min(box.x, box.y) - min(button.z, button.w);
	float radius = corner_radius * (1.0 + growth / (min(button.z, button.w) + growth * 0.22));
	vec2 local = p - center;
	float d = rounded_box(local, box * 0.5, radius);
	float pulse = smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.68, 0.99, t));
	float spread = smoothstep(0.07, 0.44, t);
	float band = 1.0 - smoothstep(0.0, mix(17.0, 68.0, spread), abs(d));
	float feather = mix(1.2, 24.0, spread);
	float mask = (1.0 - smoothstep(-feather, feather, d)) * smoothstep(0.055, 0.22, t);
	vec2 outside = (origin + (p - origin) * (1.0 - 0.038 * k - 0.008 * pulse * band)) / extent;
	vec2 inside = 0.5 + local * (0.78 + 0.22 * k + 0.009 * band) / extent;
	vec3 a = texture(previous, returning ? inside : outside).rgb;
	vec3 b = texture(destination, returning ? outside : inside).rgb;
	vec3 rgb = mix(a, b, returning ? 1.0 - mask : mask);
	if (abs(d) < 70.0 && pulse > 0.0) {
		float length_px = 2.0 * (box.x + box.y) + (TAU - 8.0) * radius;
		float u = perimeter(local, box * 0.5, radius) / length_px;
		float light = 0.5 + 0.5 * cos(u * 3.0 * TAU - 5.0 * t);
		vec3 mint = mix(vec3(0.14, 0.60, 1.0), vec3(0.41, 1.0, 0.91), light);
		float rim = 1.0 - smoothstep(0.8, 3.1, abs(d));
		float echo = 1.0 - smoothstep(0.0, 1.9, abs(d + 13.0 + 5.0 * light));
		rgb += pulse * mint * (0.23 * band + rim * 0.79 + echo * light * spread * 0.46);
		float arc = (u + t * 0.038) * 32.0;
		float index = floor(arc + 0.5);
		float seed = cos(index * 17.0 * TAU / 32.0);
		float span = 5.0 + 11.0 * (0.5 + 0.5 * seed);
		vec2 star = abs(vec2((arc - index) * length_px / 32.0, d + seed * 31.0)) / span;
		float shine = 1.0 - smoothstep(0.82, 1.12, sqrt(star.x) + sqrt(star.y));
		rgb += vec3(1.0, 0.89, 0.51) * shine * pulse * spread;
	}
	return rgb;
}

// La vignette rogne le ciel à 49 % de la hauteur. On ouvre ce cadre en
// conservant une échelle uniforme, y compris vers un écran ultra-large.
vec3 atlas(vec2 p, float t) {
	float k = smoothstep(0.0, 1.0, t);
	float unfold = smoothstep(0.48, 0.98, t);
	float scale = mix(card.z / field.z, 1.0, k);
	vec2 anchor = field.xy + field.zw * vec2(0.5, 0.49);
	vec2 center = mix(card.xy + card.zw * 0.5, anchor, k);
	vec2 terrain_uv = ((p - center) / scale + anchor) / extent;
	vec2 atlas_uv = (p - extent * 0.5) * (1.0 - 0.055 * k) / extent + 0.5;
	vec2 box = mix(card.zw * field.z / card.z, extent, unfold) * scale;
	center += (extent * 0.5 - anchor) * (scale * unfold);
	float d = rounded_box(p - center, box * 0.5, 27.0 * (1.0 - k));
	vec3 a = texture(previous, returning ? terrain_uv : atlas_uv).rgb;
	vec3 b = texture(destination, returning ? atlas_uv : terrain_uv).rgb;
	float mask = (1.0 - smoothstep(-1.0, 1.0, d)) * smoothstep(0.0, 0.16, t);
	vec3 rgb = mix(a, b, returning ? 1.0 - mask : mask);
	// Laisser une place vide dans l’atlas pendant que l’île s’en détache.
	float slot = rounded_box(atlas_uv * extent - card.xy - card.zw * 0.5, card.zw * 0.5, 27.0);
	float shade = smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(-2.0, 1.0, slot));
	rgb = mix(rgb, vec3(0.035, 0.10, 0.24), shade * (1.0 - mask));
	float halo = 1.0 - smoothstep(0.0, 20.0, abs(d));
	float edge = 1.0 - smoothstep(0.4, 2.8, abs(d));
	return rgb * (1.0 - 0.46 * k * (1.0 - mask)) +
			vec3(0.32, 0.91, 1.0) * (0.21 * halo + 0.7 * edge) * (4.0 * t * (1.0 - t));
}

float panel(vec2 p) {
	if (panel_width <= 0.0) {
		return 0.0;
	}
	vec2 mid = vec2(extent.x - panel_width * 0.5 + 24.0, extent.y * 0.5);
	float d = rounded_box(p - mid, vec2(panel_width + 48.0, extent.y) * 0.5, 48.0);
	return 1.0 - smoothstep(-1.0, 1.0, d);
}

vec3 drawer(vec2 p) {
	vec3 rgb = texture(destination, p / extent).rgb;
	vec2 start = (p - previous_frame.xy) / previous_frame.z;
	float fade = 1.0 - smoothstep(0.0, effect == DRAWER && layered ? 0.21 : 0.33, progress);
	float border = rounded_box(start - extent * 0.5, extent * 0.5, 0.0);
	fade *= 1.0 - smoothstep(0.0, 1.0, border);
	if (returning || effect == FOCUS) {
		fade *= 1.0 - panel(start);
	}
	rgb = mix(rgb, texture(previous, start / extent).rgb, fade);
	// À l’ouverture le panneau est un vrai Control. À la fermeture on fait
	// sortir le dernier panneau dessiné, même après une réinitialisation.
	if (returning) {
		vec2 q = p - vec2(panel_offset, 0.0);
		rgb = mix(rgb, texture(previous, q / extent).rgb, panel(q));
	} else if (effect == FOCUS) {
		// La fiche change sur place, indépendamment du zoom de la ville.
		vec3 sheet = mix(texture(previous, p / extent).rgb, texture(destination, p / extent).rgb,
				smoothstep(0.0, 0.45, progress));
		rgb = mix(rgb, sheet, panel(p));
	}
	return rgb;
}

vec3 dialog(vec2 p, float t) {
	float spring = (1.0 - t) * (1.0 - t) * (1.0 - 2.85 * t);
	vec2 uv = p / extent;
	vec2 center = window_box.xy + window_box.zw * 0.5;
	vec2 local = (p - center - vec2(0.0, 30.0 * spring)) / (1.0 - 0.083 * spring);
	float d = rounded_box(local, window_box.zw * 0.5, 23.0);
	vec2 face = mix((center + local) / extent, uv, smoothstep(14.0, 88.0, d));
	vec3 a = texture(previous, returning ? face : uv).rgb;
	vec3 b = texture(destination, returning ? uv : face).rgb;
	float opacity = smoothstep(0.0, 0.60, t);
	return mix(a, b, returning ? 1.0 - opacity : opacity);
}

// Le sujet sélectionné reste aligné entre la galerie, le gros plan et le duo.
vec3 showcase(vec2 p) {
	float k = smoothstep(0.0, 1.0, progress);
	vec2 a = card.xy + card.zw * 0.5;
	vec2 b = field.xy + field.zw * 0.5;
	vec2 rel = (p - mix(a, b, k)) / mix(card.w, field.w, k);
	vec2 start = a + rel * card.w;
	vec2 end = b + rel * field.w;
	// Près des bords, privilégier la vue qui couvre encore ce pixel. Relâcher
	// la contrainte aux deux extrémités pour restituer l’image entière.
	float border_a = rounded_box(start - extent * 0.5, extent * 0.5, 0.0);
	float border_b = rounded_box(end - extent * 0.5, extent * 0.5, 0.0);
	float weight = smoothstep(0.17, 0.83, k);
	weight = mix(weight, 1.0, smoothstep(-95.0, 0.0, border_a) * smoothstep(0.0, 0.12, k));
	weight = mix(weight, 0.0, smoothstep(-95.0, 0.0, border_b) * smoothstep(0.0, 0.12, 1.0 - k));
	return mix(texture(previous, start / extent).rgb, texture(destination, end / extent).rgb, weight);
}

vec3 page(vec2 uv, float t) {
	float k = smoothstep(0.0, 1.0, t);
	float edge = mix(1.16, -0.16, k) + 0.08 * (uv.y - 0.5);
	float mask = smoothstep(edge - 0.115, edge + 0.115, uv.x);
	vec2 left = uv + vec2(0.047 * k, 0.0);
	vec2 right = uv - vec2(0.047 * (1.0 - k), 0.0);
	vec3 a = texture(previous, returning ? right : left).rgb;
	vec3 b = texture(destination, returning ? left : right).rgb;
	return mix(a, b, returning ? 1.0 - mask : mask);
}

void fragment() {
	vec2 p = UV * extent;
	float t = returning ? 1.0 - progress : progress;
	vec3 rgb;
	if (effect == BUTTON) {
		rgb = expand_button(p, t);
	} else if (effect == ATLAS) {
		rgb = atlas(p, t);
	} else if (effect == DRAWER || effect == FOCUS) {
		rgb = drawer(p);
	} else if (effect == DIALOG) {
		rgb = dialog(p, t);
	} else if (effect == PAGE) {
		rgb = page(UV, t);
	} else if (effect == SHOWCASE) {
		rgb = showcase(p);
	} else {
		// Le défilement de l’atlas reste direct, seule la fiche se fond.
		float fade = p.y < fixed_header ? 1.0 : smoothstep(0.0, 1.0, progress);
		rgb = mix(texture(previous, UV).rgb, texture(destination, UV).rgb, fade);
	}
	COLOR = vec4(rgb, 1.0);
}
