shader_type canvas_item;
render_mode unshaded;

// Les deux premiers coefficients règlent le balayage, le troisième son
// ouverture radiale depuis le cœur de la tour. Seuls les pixels des pièces brillent.
uniform vec3 axe;
uniform vec4 teinte : source_color;
uniform bool combat;
uniform float temps;
varying vec2 p;

void vertex() {
	p = VERTEX + vec2(0., 57.);
}

void fragment() {
	float u = smoothstep(.46, .81, temps);
	float front = mix(-94., 101., u);
	float onde = dot(p.xy, axe.xy) + (length(p) - 36.) * axe.z;
	float ecart = abs(onde - front);
	float halo = 1. - smoothstep(0., 46., ecart);
	float fil = 1. - smoothstep(2., 10., ecart);
	float a = (.48 * halo + .42 * fil) * (combat ? .36 : 1.);
	COLOR = vec4(mix(teinte.rgb, vec3(1.), .25 + .75 * fil), COLOR.a * a);
}
