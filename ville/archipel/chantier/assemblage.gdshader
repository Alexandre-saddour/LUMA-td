shader_type canvas_item;
render_mode unshaded;
uniform float temps;
uniform bool reflet = false;
uniform bool livraison = false;
uniform vec2 contact;
uniform float force = 0.;
void fragment() {
	vec4 c = texture(TEXTURE,UV);
	c.rgb = min(vec3(1.), c.rgb/max(.001,c.a));
	if (livraison) {
		vec2 p = UV*320.-60.;
		float energie = smoothstep(.08,.27,temps)*(1.-smoothstep(.91,1.12,temps));
		float niveau = mod(p.y-222.*temps,39.);
		float onde = (1.-smoothstep(0.,9.,niveau))*(1.-smoothstep(.63,1.01,temps));
		c.rgb += (1.-c.rgb)*vec3(.18,.93,1.)*energie*(.15+.47*onde);
	} else if (force>0.) {
		float chaleur = 1.-smoothstep(0.,54.,distance(UV*320.-60.,contact));
		c.rgb += (1.-c.rgb)*vec3(1.,.75,.29)*chaleur*force;
	} else if (reflet && temps>.76 && temps<1.10) {
		vec2 p = UV*320.-60.;
		float d = p.x+.32*(p.y-104.)-mix(-30.,250.,smoothstep(.76,1.10,temps));
		float eclat = .57*(1.-smoothstep(.0,12.,abs(d))) + .23*(1.-smoothstep(.0,3.,abs(d+15.)));
		c.rgb += (1.-c.rgb)*vec3(1.,.90,.55)*eclat;
	}
	COLOR = c;
}
