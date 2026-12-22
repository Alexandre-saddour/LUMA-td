shader_type canvas_item;
render_mode unshaded;

// Repère commun du décor. Les couleurs de pierre viennent du biome.
uniform vec4 cadre;
uniform float rayon;
uniform sampler2D distances : filter_linear,repeat_disable;
uniform sampler2D libre : filter_linear,repeat_disable;
uniform sampler2D profils : filter_nearest,repeat_disable;
uniform vec3 limite[24];
uniform int coupes;
uniform int nombre;
uniform vec3 plaine;
uniform vec3 versant;
uniform vec3 creux;
uniform vec3 sommet;
uniform vec3 arete;
uniform vec3 braise;

float hasard(vec2 p) {
	vec3 v = fract(p.xyx * vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

float relief(vec2 p) {
	vec2 i=floor(p);
	vec2 d=fract(p);
	d=d*d*(3.-2.*d);
	return mix(mix(hasard(i),hasard(i+vec2(1.,0.)),d.x),mix(hasard(i+vec2(0.,1.)),hasard(i+1.),d.x),d.y);
}

// Facettes étirées dans le plan du sol. La distance entre les deux
// plans les plus proches donne une arête, même sous la lumière rasante.
vec3 facettes(vec2 p) {
	vec2 cellule=floor(p);
	float d=12.;
	float prochain=d;
	vec2 id=vec2(0.);
	for(int y=-1;y<2;y++){
		for(int x=-1;x<2;x++){
			vec2 c=cellule+vec2(float(x),float(y));
			vec2 delta=c+.105+.79*vec2(hasard(c),hasard(c+8.13))-p;
			float k=dot(delta,delta);
			if(k<d){
				prochain=d;
				id=c;
				d=k;
			}else{
				prochain=min(prochain,k);
			}
		}
	}
	return vec3(hasard(id+4.)-.5,hasard(id+16.)-.5,prochain-d);
}

float bord_ile(vec2 p) {
	vec3 a=limite[0], b=limite[1];
	for(int i=1;i<23;i++){
		if(i<coupes-1 && p.x>=limite[i].x){a=limite[i];b=limite[i+1];}
	}
	vec2 bornes=mix(a.yz,b.yz,clamp((p.x-a.x)/(b.x-a.x),0.,1.));
	float d=min(p.y-bornes.x,bornes.y-p.y);
	return min(d,min(p.x-limite[0].x,limite[coupes-1].x-p.x));
}

vec3 paroi(float t, float pente, float v, float id) {
	float k=hasard(vec2(id,id*13.4));
	float eclat=clamp(.46-.49*pente+.42*(k-.5),0.,1.);
	vec3 mur=mix(creux,versant*.84,eclat);
	mur*=.78+.22*(1.-v)+.13*t;
	mur+=arete*.075*exp(-6.*v);
	mur+=versant*.16*(1.-smoothstep(.0,.06,t));
	mur*=1.-.19*smoothstep(.88,1.,t);
	return mur;
}

vec3 lave(float dx, float dy, float h) {
	float v=clamp(dy/max(h,1.),0.,1.);
	float ligne=dx+smoothstep(.28,.50,v)*3.1-v*.62;
	float pointe=max(0.,1.-abs(dx)*.12);
	float f=(1.-smoothstep(.56,1.,v))*smoothstep(-2.,0.,dy);
	return braise*(.63*exp(-.15*abs(ligne))*f+.33*pointe*exp(-.44*abs(dy)))
		+vec3(1.,.51,.02)*f*exp(-abs(ligne)*1.44)
		+vec3(.5,.31,.16)*f*(1.-smoothstep(.19,.62,abs(ligne)));
}

void fragment() {
	vec2 p=cadre.xy+UV*cadre.zw;
	vec2 q=vec2(p.x+p.y*.76,p.y-.12*p.x);
	vec3 plan=facettes(q/vec2(125.,52.));
	vec3 grain=facettes((p-vec2(.79*p.y,-.065*p.x))/vec2(83.,42.));
	float ample=relief(p/vec2(174.,92.));
	float bruit=relief(p/vec2(57.,29.));
	float nuage=.30*(plan.x+.5)+.18*(grain.y+.5)+.36*ample+.16*bruit;
	float soleil=exp(-pow(abs(p.x-960.)/517.,2.))*(1.-smoothstep(291.,727.,p.y));
	vec3 sol=mix(plaine,versant,clamp(nuage*1.12-.13,.0,1.));
	sol+=arete*(.086*soleil+.016*(relief(p/5.)-.5));
	sol+=arete*.112*(1.-smoothstep(0.,.015,plan.z))*max(0.,2.*plan.x);

	vec2 d=sqrt(max(texture(distances,UV).rg,vec2(.0)));
	float voie=d.r-rayon;
	float appui=d.g;
	// Un seul sol de part et d'autre de la route. Le bord lointain est
	// visible de face, le bord proche reste au niveau du premier plan.
	float dalle=(p.x+.18*p.y)/34.;
	float biais=mix(hasard(vec2(floor(dalle),3.7)),hasard(vec2(floor(dalle)+1.,3.7)),fract(dalle))-.5;
	float profondeur=(11.+8.*ample+3.9*biais)*texture(libre,UV).r;
	float haut=sqrt(texture(distances, UV+vec2(0.,profondeur)/cadre.zw).r)-rayon;
	float dos=smoothstep(.1,2.1,voie-haut);
	float nature=smoothstep(0.,.85,voie);
	float mur=dos*(1.-smoothstep(-.47,.47,haut))*nature;
	float lum=exp(-abs(haut)*.33)*dos;
	float cap=exp(-abs(voie)*.24);
	float v=clamp(1.-voie/max(profondeur,1.),0.,1.);
	vec3 matiere=sol;
	vec3 roche=mix(creux,versant,.31+.19*grain.x+.16*plan.y+.33*(hasard(vec2(floor(dalle),11.))-.5));
	roche*=1.-.32*v;
	sol+=arete*.092*lum;
	sol=mix(sol,roche,mur);
	sol+=mix(versant,arete,.5+plan.x)*.48*dos*(1.-smoothstep(.0,.68,abs(haut)));
	sol*=1.-(.25+.18*dos)*cap;
	sol+=braise*.14*cap;

	// Une crête agit sur la matière continue du sol. Elle éclaire le
	// plateau en amont et projette une ombre au pied de la paroi.
	int col=int(UV.x*float(textureSize(profils,0).x));
	for(int i=0;i<nombre;i++) {
		vec4 forme=texelFetch(profils,ivec2(col,2*i),0);
		float h=forme.y;
		float y=p.y-forme.x;
		if(h<=.001 || y < -4.*h-6. || y > 3.*h+5.){continue;}
		vec4 local=texelFetch(profils,ivec2(col,2*i+1),0);
		float t=forme.z;
		float pente=forme.w;
		float indice=local.z+local.w*18.6;
		float presence=smoothstep(.1,7.,h)*smoothstep(-1.,1.,voie);
		float rang=clamp(y/h,0.,1.);
		float pied=y-h;
		float lointain=1.-smoothstep(0.,h*1.72+6.,-y);
		float intensite=clamp(local.y*(.65+.42*nuage),0.,1.);
		float angle=.63+.37*sin(indice*2.17);
		float ombre=exp(-max(0.,pied)/(.35*h+1.));
		vec3 assise=mix(sol,matiere,dos*lointain);
		vec3 surface=mix(assise,sommet*(.62+.63*nuage),lointain*intensite*.83);
		surface+=arete*(.17*grain.x+.19*plan.y+.10*plan.x)*lointain*intensite;
		surface+=vec3(.12,.054,.037)*smoothstep(.15,.55,grain.y)*lointain;
		float eclat=1.-abs(2.*t-1.);
		surface+=vec3(.05,.024,.047)*smoothstep(.34,.79,angle)*exp(-abs(y)/15.)*eclat;
		surface+=arete*(.09+.13*angle)*exp(-abs(y)/3.);
		vec3 face=paroi(t,pente,rang,indice);
		float aa=.38*sqrt(1.+pente*pente);
		vec3 amont=mix(surface,face,smoothstep(-aa,aa,y));
		vec3 aval=mix(sol,creux*.47,.58*ombre);
		aval*=1.-.29*exp(-max(0.,pied)*.56);
		vec3 pan=mix(amont,aval,smoothstep(-aa,aa,pied));
		float chanfrein=1.-smoothstep(.04,aa+.61,abs(y));
		pan=mix(pan,arete+vec3(.11,.12,.08)*angle,chanfrein*(.43+.56*angle));
		pan+=lave(local.x,y,h);
		sol=mix(sol,pan,presence);
	}
	// Assise elliptique des tours, commune à tous les étages.
	sol=mix(sol,creux*.5,.53*(1.-smoothstep(.79,1.42,appui)));
	// Le chemin est sur un calque indépendant sous le sol. La lumière
	// atteint le premier plan, la paroi assombrit le bord opposé.
	float alpha=smoothstep(0.,29.,bord_ile(p));
	if(voie < 1.7) {
		float vers_haut=sqrt(texture(distances, UV-vec2(0.,2.)/cadre.zw).r);
		float face=smoothstep(-1.5,2.,vers_haut-d.r);
		float ombre=(.065+.25*face)*smoothstep(-7.3,1.,voie);
		float effleure=(1.-face)*.15*smoothstep(-5.,.3,voie);
		vec3 teinte=mix(arete*.36,creux,.27+.58*face);
		teinte=mix(teinte,vec3(1.,.51,.27),effleure/max(.001,effleure+ombre));
		float terre=smoothstep(.75,1.82,voie);
		float ambiance=ombre+effleure;
		float densite=mix(ambiance,1.,terre);
		sol=mix(teinte,sol,terre/max(.001,densite));
		alpha*=densite;
	}
	COLOR=vec4(clamp(sol,vec3(0.),vec3(1.)),alpha);
}
