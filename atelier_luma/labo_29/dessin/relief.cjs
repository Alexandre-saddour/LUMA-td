// Les grandes surfaces sont composées en coordonnées du décor du Sceau.
// La rive droite a ses propres décrochements et retours de lumière.
const {groupe,forme,ligne,masque,flou,gradient,h,v,lumiere,patine} = require('../../commun/pinceaux.cjs')
const appuis = require('./appuis.cjs')
const {corniche} = require('../../commun/corniche.cjs')
const {massif} = require('../../commun/roche.cjs')
const {prisme} = require('../../commun/basalte_suspendu.cjs')
const {champ,pilier,faille,rebord} = require('../../labo_ilots/dessin/roches.cjs')
const {galet,feuilles} = require('../../commun/details.cjs')

function aile(est,fn) {
  groupe(c => {
    if(est){ c.translate(1920,0); c.scale(-1,1) }
    fn(est)
  })
}
function deux(fn){ aile(false,fn); aile(true,fn) }

// Une nappe de lumière et deux familles de grandes facettes lient les paliers.
function dalle(d,x,y,w,b,exposition=0) {
  forme(d,v(y-b,y+b,'4b488f','353d82','262c6b','1d245f'))
  champ(x,y,w,b)
  forme(d,gradient(x-w,y-b,x+w*.4,y+b,'4b65b7','344e9f','172a6e'),.27)
  lumiere(x+w*.07,y-b*.14,w*1.25,b*1.3,'9187ff',.15)
  // Les grands éclats sont orientés par la source du ciel et rebondissent
  // sur le dessus des marches. Ils s'estompent dans les joints.
  const pan=(pts,teinte,a)=>forme(pts.map(([u,t])=>[x+w*u,y+b*t]),teinte,a)
  const lueur=gradient(x-.81*w,y+.1*b,x+w*.72,y-b*.14,'7188fc00','938ffd','cca1f900')
  pan([[-1,.01],[-.63,-.11],[-.35,-.3],[-.01,-.22],[.26,-.32],[.56,-.11],[.08,.04],[-.48,.21]],lueur,.2)
  pan([[-.87,.36],[-.5,.18],[-.09,.24],[.14,.47],[.42,.51],[.74,.35],[.04,.68],[-.52,.47]],lueur,.16)
  pan([[-.53,.39],[-.34,.32],[-.09,.24],[.14,.47],[.02,.58]],'151b5d',.13)
  if(exposition>.26) {
    // Réverbération du soleil sur les tables hautes et sur leurs chanfreins.
    const rehaut=gradient(x-.74*w,y-b*.14,x+w*.55,y+b*.14,'ec76b600','ff8cbb','ffb0ca00')
    pan([[-1,-.07],[-.31,-.42],[.44,-.23],[.81,-.32],[.56,.04],[-.13,.14]],rehaut,.37*exposition)
    pan([[-.59,.23],[-.13,.14],[.24,.23],[.41,.4],[.16,.52]],rehaut,.41*exposition)
  }
  if (exposition) {
    lumiere(x+w*.08,y-b*.45,w*1.24,b*1.57,'f86eaa',exposition*.95)
    lumiere(x-w*.29,y-b*.5,w*.8,b,'ffb39d',exposition*.4)
  }
}
// Les ombres de contact suivent le pied réel, indépendamment de la crête.
const matiere = {
  face:['312875','171a53'], biais:['443684','222367'],
  pointe:['58438d','302865'], rentrant:['141343','0e103a']
}
function palier(haut,bas,arriere,tons,centre,ombre=.94) {
  const pans=tons.map(([index,lueur])=>[['rentrant','face','biais','pointe'][index],lueur])
  corniche({haut,bas,arriere,pans,ombre,matiere,peindre:d=> {
    appuis.relief(d,haut,bas)
    dalle(d,...centre)
    const [x,y,w,b]=centre
    patine(x-w,y-b,x+w,y+b,46,.065)
    const bord=haut.map(p=>p.slice(-2))
    flou(5,()=>ligne(bord,'9b99ff',10,.27))
  }})
  // Biseaux interrompus sur les retours saillants. Le dessous reste froid.
  for(let i=0;i<tons.length;i++){
    const [ton,t]=tons[i]
    if(ton===0 || Math.abs(t)<.44)continue
    const a=haut[i].slice(-2),b=haut[i+1],p=b.slice(-2)
    const bord='M'+a.join(' ')+({2:'L',4:'Q',6:'C'}[b.length])+b.join(' ')
    const chaud=t>0
    const reflet=gradient(...a,...p,...(chaud?['ff7d9300','ffa8a0','e479b500']:['798af500','b2beff','7c98ff00']))
    ligne(bord,reflet,1.1,Math.abs(t))
    if(chaud&&t>.6){
      const point=b.slice(0,2)
      const sens=Math.sign(point[0]-a[0])
      lumiere(a[0]+4*sens,a[1],11,5,'ff6485',.31)
      ligne([a,[a[0]+(point[0]-a[0])*.18,a[1]+(point[1]-a[1])*.18]],'ffb18e',1.09,.72)
    }
  }
}
function table(profil,retour,centre,ombre=.86) {
  massif(profil,retour,d=>{
    appuis.falaise(d,profil)
    dalle(d,...centre)
  },ombre,{reflet:.88,grain:.08,voile:.04})
}
function socle(profil,retour,centre,fn,feu=.92) {
  prisme(profil, retour,d=>{
    appuis.falaise(d,profil)
    dalle(d,...centre)
    if(fn)fn(d)
  },{feu,grain:.055})
}
// Le rouge de la face éclairée s'amortit en remontant sur le dessus.
function braise(s,x,y,dx=30,dy=9,alpha=.81) {
  lumiere(x,y,dx*1.3,dy*1.68,'f3264c',alpha*.48)
  forme(s,h(x-dx,x+dx,'74265700','ea2257','f13758','8e235900'),alpha*.81)
  masque(s,()=>{
    forme(s,v(y-dy,y+dy,'2c306686','df184600','ff412a'),alpha*.81)
    forme([[x-dx,y+dy*.6],[x-dx*.29,y+dy*.17],[x+dx*.7,y-dy*.31],[x+dx*.21,y+dy*.29],
      [x+dx*.48,y+dy],[x-dx*.72,y+dy]],h(x-dx,x+dx,'db256100','ff394b','e82f5800'),alpha*.86)
  })
}
// Fines veines sous tension, tournées vers la face inférieure de l'île.
function fil(p,force=1){
  const [x,y]=p[0],[u,b]=p.at(-1)
  const t=gradient(x,y,u,b,'f74a6400','fd2152','ff603b','fb254200')
  flou(3,()=>ligne(p,t,5,.64*force))
  ligne(p,t,1.6,force)
  ligne(p,gradient(x,y,u,b,'fa4b6100','ffad80','fa2c4900'),.7,force)
}
function orgues(x,y,k,sens=1) {
  groupe(c=>{
    c.translate(x,y); c.scale(k*sens,k)
    lumiere(-4,5,85,22,'110e46',.8,.22)
    pilier(-50,-2,.7,35)
    pilier(27,-6,.81,49)
    pilier(-6,0,1.08,69,true)
    pilier(-31,6,.83,33,true)
    lumiere(-16,1,39,12,'ff3840',.33)
    galet(5,3,.87); galet(28,4,.65,-.13); galet(-17,9,.7)
    galet(-48,11,.51,.28);galet(9,11,.37)
  })
}
module.exports={aile,deux,dalle,palier,table,socle,fil,orgues,faille,rebord,braise,galet,feuilles}
