shader_type canvas_item;
render_mode unshaded;

uniform sampler2D terrain : source_color, filter_linear, repeat_disable;
uniform sampler2D stars : source_color, filter_linear, repeat_enable;
uniform float depth = 0.0;
uniform vec4 field = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 extent = vec2(1920.0, 1080.0);
uniform vec2 sky_region = vec2(1.0);
uniform bool fixed_arrival = false;
uniform bool panorama = false;
uniform bool hide_interior = false;
uniform float top_feather = 0.0;
uniform float side_feather = 0.0;
uniform sampler2D island_mask : filter_linear, repeat_disable;
uniform sampler2D sky_fill : source_color, filter_linear, repeat_disable;

void fragment() {
	vec2 uv = (UV - field.xy) / field.zw;
	vec2 edge_uv = clamp(uv, vec2(0.0), vec2(1.0));
	float distance_px = length((uv - edge_uv) * field.zw * extent);
	vec3 edge = texture(terrain, edge_uv).rgb;
	// Les étoiles au contact du bord se fondent progressivement dans le ciel.
	vec2 outside = (uv - edge_uv) * field.zw * extent;
	vec2 tangent = abs(outside.x) > abs(outside.y) ? vec2(0.0, 1.0) : vec2(1.0, 0.0);
	vec2 blur = tangent * min(distance_px * 0.28, 14.0) / (field.zw * extent);
	vec3 soft_edge = (edge * 2.0 + texture(terrain, edge_uv + blur).rgb + texture(terrain, edge_uv - blur).rgb
		+ texture(terrain, edge_uv + blur * 0.5).rgb + texture(terrain, edge_uv - blur * 0.5).rgb) / 6.0;
	edge = mix(edge, soft_edge, smoothstep(0.0, 18.0, distance_px));
	// La nébuleuse et les étoiles défilent moins vite que l’île.
	vec2 sky_uv = (UV - vec2(0.5)) * sky_region;
	vec2 far_uv = sky_uv * (1.0 - 0.055 * depth) + 0.5 + vec2(0.023, 0.0) * depth;
	vec3 sky = texture(TEXTURE, far_uv).rgb * (0.54 + 0.18 * depth);
	float fade = smoothstep(0.0, 220.0 - 100.0 * depth, distance_px);
	vec3 color = mix(edge, sky, fade);
	if (panorama && outside.x != 0.0) {
		// 384 px à l'ouest, 384 px à l'est, rangés côte à côte.
		float dx = uv.x - edge_uv.x;
		float u = 0.5 + sign(dx) * max(0.5 / 1024.0, abs(dx) * 1920.0 / 768.0);
		vec3 clouds = texture(sky_fill, vec2(u, edge_uv.y)).rgb;
		color = mix(clouds, sky, smoothstep(0.125, 0.2, abs(dx)));
	}
	if (fixed_arrival && distance_px == 0.0) {
		vec2 stencil = texture(island_mask, uv).rg;
		// Réserver le ciel d'origine en dehors de l'île. La partie qui était
		// cachée est prolongée avec des teintes et des étoiles du ciel fixe.
		float hole = max(smoothstep(0.005, 0.12, stencil.r), stencil.g);
		vec3 fill = texture(sky_fill, uv).rgb;
		vec4 light = texture(stars, (UV * extent) / vec2(1920.0, 1080.0));
		fill += light.rgb * light.a * 0.24 * smoothstep(0.8, 1.0, stencil.g);
		color = mix(color, fill, hole);
	}
	if (depth > 0.0 && distance_px > 0.0) {
		vec4 light = texture(stars, (UV * extent + vec2(105.0, 10.0) * depth) / vec2(1920.0, 1080.0));
		color += light.rgb * light.a * depth * smoothstep(0.0, 64.0, distance_px);
	}
	float alpha = 1.0;
	if (hide_interior) {
		if (distance_px <= 0.0) {
			alpha = 0.0;
		} else if (top_feather > 0.0 || side_feather > 0.0) {
			float top = top_feather > 0.0 ? smoothstep(0.0, max(0.0001, 0.11 * top_feather), uv.y) : 1.0;
			float bottom = top_feather > 0.0 ? smoothstep(0.0, max(0.0001, 0.08 * top_feather), 1.0 - uv.y) : 1.0;
			float side = side_feather > 0.0
				? smoothstep(0.0, max(0.0001, 0.08 * side_feather), UV.x)
					* smoothstep(0.0, max(0.0001, 0.08 * side_feather), 1.0 - UV.x)
				: 1.0;
			alpha = mix(1.0, top * bottom, clamp(top_feather, 0.0, 1.0)) * mix(1.0, side, clamp(side_feather, 0.0, 1.0));
		}
	}
	COLOR = vec4(color, COLOR.a * alpha);
}
