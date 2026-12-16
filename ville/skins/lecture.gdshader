shader_type canvas_item;
// Effet de lecture pilotable par images clés. Aucun compteur de temps.
uniform float intensite : hint_range(0.0,1.0) = 0.0;
uniform float hauteur : hint_range(-0.2,1.2) = 0.5;
uniform vec4 teinte : source_color = vec4(0.78,1.0,0.95,1.0);
void fragment(){
    vec4 c = COLOR;
    float bande = 1.0 - smoothstep(0.0,0.18,abs(UV.y-hauteur));
    c.rgb = mix(c.rgb,teinte.rgb,intensite * (0.25 + 0.75 * bande));
    COLOR = c;
}
