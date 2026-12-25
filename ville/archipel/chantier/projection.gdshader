shader_type canvas_item;
render_mode unshaded;
uniform float temps;
uniform bool etoile_filante = false;
uniform float sens = 1.;
uniform sampler2D plan : filter_linear,repeat_disable;
uniform float haut;

float bord(vec4 a, vec4 b) {
	return max(abs(a.a-b.a),length(a.rgb-b.rgb)*min(a.a,b.a)*.74);
}

vec4 dessus(vec4 a,vec4 b) {
	float alpha = a.a+b.a*(1.-a.a);
	return vec4((a.rgb*a.a+b.rgb*b.a*(1.-a.a))/max(alpha,.00001),alpha);
}

float hasard(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	vec2 p = UV*320.-60.;
	float t = temps;
	vec4 objet = texture(TEXTURE,UV);
	objet.rgb = min(vec3(1.),objet.rgb/max(objet.a,.001));
	vec4 rendu = objet;
	float contour_objet = 0.;
	if (etoile_filante || (t>.77 && t<1.58)) {
		float rayon = etoile_filante ? .0064 : .0078;
		for (int i=0; i<8; i++) {
			float a = float(i)*.785398;
			vec2 d = vec2(cos(a),sin(a))*rayon;
			contour_objet = max(contour_objet,texture(TEXTURE,UV+d).a);
		}
	}
	if (!etoile_filante) {
		float debut = smoothstep(0.,.208,t);
		float y = mix(205.,haut-10.,debut);
		if(t<1.17 && p.y>y-7.) {
			vec2 uv = p/200.;
			vec2 d = vec2(.006,0.);
			vec4 a = texture(plan,uv);
			vec4 l = texture(plan,uv-d.xy);
			vec4 r = texture(plan,uv+d.xy);
			vec4 h = texture(plan,uv-d.yx);
			vec4 b = texture(plan,uv+d.yx);
			float trait = max(max(bord(l,r),bord(h,b)),max(bord(a,r),bord(a,b)));
			float contour = max(max(h.a,b.a),max(l.a,r.a));
			float lum = dot(a.rgb,vec3(.24,.62,.14));
			vec2 carre = abs(fract((p-100.)/13.)-.5);
			float grille = smoothstep(.44,.49,max(carre.x,carre.y));
			vec3 support = mix(vec3(.045,.108,.39),vec3(.04,.57,.97),lum*.7+grille*.23);
			support = mix(support,vec3(.44,1.,1.),smoothstep(.085,.45,trait));
			float laser = (1.-smoothstep(.25,7.,abs(p.y-y)))*(1.-smoothstep(.19,.28,t));
			support=mix(support,vec3(.9,1.,1.),laser);
			float vis = (1.-smoothstep(.78,.97,t))*smoothstep(-2.,.3,p.y-y);
			vec4 schema = vec4(support,max(contour,a.a)*vis*.94);
			rendu=dessus(objet,schema);
		}
		if(t>.77 && t<1.58) {
			float u = smoothstep(.82,1.52,t);
			float x = p.x + (p.y-110.)*.37;
			float front = mix(-25.,245.,u);
			float dist = abs(x-front);
			float energie = 1.-smoothstep(3.,58.,dist);
			float k = smoothstep(.80,.98,t)*(1.-smoothstep(1.37,1.57,t));
			float fil = contour_objet;
			float lueur = (1.-smoothstep(0.,8.,dist))+.22*(1.-smoothstep(.1,2.4,abs(x-front+15.)));
			rendu.rgb += (1.-rendu.rgb)*vec3(1.,.91,.54)*(lueur*.67+energie*.23);
			vec4 or = vec4(mix(vec3(1.,.64,.01),vec3(1.,1.,.82),energie),k*fil);
			rendu = dessus(rendu,or);
		}
	} else {
		// Passage de l'etoile en trois courbes, de bas en haut.
		float s = clamp((t-.31)/1.01,0.,1.)*3.;
		float phase = acos(clamp(sens*(100.-p.x)/119.,-1.,1.))/3.141593;
		float y = 232.;
		for(int j=0;j<3;j++) {
			float v = float(j) + ((j==1)?1.-phase:phase);
			float cible = 190. - 61.*v + 12.*sin(v*3.141593);
			y = mix(y, cible-28., smoothstep(v-.105,v+.055,s));
		}
		y = mix(y,-40.,smoothstep(2.84,3.,s));
		float colore = smoothstep(-3.,3.,p.y-y);
		float clair = dot(objet.rgb,vec3(.25,.62,.13));
		vec3 nuit = mix(vec3(.114,.064,.412),vec3(.62,.42,1.),clair);
		nuit += vec3(.015,.17,.22)*(1.-smoothstep(20.,190.,p.y));
		vec2 etoile = p / 13.;
		float n = hasard(floor(etoile));
		float points = (1.-smoothstep(.02,.076,length(fract(etoile)-(.23+n*.51))))*step(.63,n);
		nuit += vec3(.92,.9,1.)*points*(.65+.35*sin(t*16.+n*40.));
		float rim = 1.-smoothstep(0.,5.,abs(p.y-y));
		rendu.rgb = mix(nuit,objet.rgb,colore);
		rendu.rgb=mix(rendu.rgb,vec3(1.,.88,.5),rim*.45);
		float trait = contour_objet;
		rendu = dessus(rendu,vec4(.55,.90,1.,trait*(1.-colore)));
	}
	COLOR=rendu;
}
