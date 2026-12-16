shader_type canvas_item;
render_mode unshaded, blend_add;

// Le matériau reste transparent au repos. Les pistes contrôlent la lumière.
uniform float intensite : hint_range(0.0, 1.0) = 0.0;
uniform float position_reflet : hint_range(-0.2, 1.2) = 0.5;
uniform vec4 teinte : source_color = vec4(0.62, 0.92, 1.0, 1.0);

void fragment(){
    vec2 p = UV * 2.0 - 1.0;
    float halo = 1.0 - smoothstep(0.08, 1.0, length(p));
    float bande = 1.0 - smoothstep(0.0, 0.34, abs(UV.y - position_reflet));
    COLOR = vec4(teinte.rgb, teinte.a * intensite * halo * (0.32 + 0.68 * bande));
}
