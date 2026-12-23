// Seules les coordonnées sont lues. Les originaux restent dans la visionneuse.
const {resolve}=require('node:path')
const {cuire,Path2D,poser,forme,ligne,v,h,groupe,masque,ovale,lumiere,hasard}=require('./sous_bois.cjs')
const {ciel}=require('./nuit.cjs')
const plans=require('./plan.json')

function piste(p){
  const k=p.hauteur/p.largeur
  // La compression verticale porte aussi sur les arrondis des virages.
  let index=0
  const axe=p.piste.replace(/-?\d+(?:\.\d+)?/g,n=>index++%2?Number(n)/k:n)
  groupe(c=>{
    c.scale(1,k)
    for(const [dy,w,couleur,alpha] of [[11,6,'001a4c',.24],[7,4,'003855',.85],[4,2,'00638a',1],[0,0,'70eeff',1],[.5,-5,v(130/k,507/k,'29abf7','2cb6fc','17aff4'),1]]){
      poser(0,dy/k,1,()=>ligne(axe,couleur,p.largeur+w,alpha))
    }
    const e=hasard(p.largeur)
    c.clip(new Path2D(axe).stroke({width:p.largeur-7,cap:1,join:1}))
    for(let i=0;i<2660;i++){
      const x=e()*1130,y=120+e()*430,r=.65+e()*1.23
      ovale(x,y/k,r,r,e()<.17?'1583d2':'c5f6ff',.09+e()*.32)
    }
  })
  for(const [x,y,a] of p.fleches){
    const t=a*Math.PI/180
    poser(x,y,Math.min(p.largeur/45,1.14),()=>{
      ligne('M-3.5 -5L3.5 0L-3.5 5','fff6c2',4.2)
    },p.hauteur/34,t)
  }
}
function entree(){
  ovale(0,-6,57,9,'001858',.58)
  lumiere(17,-32,69,67,'ffb342',.65)
  lumiere(43,-17,53,19,'ffc26c',.64)
}
function serre(){
  ovale(0,-8,76,15,'00194e',.69)
  ovale(0,-8,64,11,'001133',.5)
}
const couches={
  ombre:[[-33,-12,66,34],()=>{
    ovale(2,7,28,12,'001541',.39)
    ovale(1,6,26,12,'001844',.6)
  }],
  portail:[[-57,-102,157,137],entree],
  serre:[[-78,-25,156,36],serre],
  halo:[[-31,-31,62,62],()=>lumiere(0,0,31,31,'ffd31c',.73,.02)]
}
for(const [id,p] of Object.entries(plans)){
  const carte=require('./'+id+'.cjs')
  const peindre={ciel:()=>ciel(id),sol:carte.sol,relief:carte.relief,avant:carte.avant,decor:carte.decor,piste:()=>piste(p)}
  if(carte.arriere)peindre.arriere=carte.arriere
  for(const [nom,dessin] of Object.entries(peindre)){
    const cadre=nom==='piste'?[0,113,1200,438]:nom==='avant'?[0,440,1200,235]:[0,0,1200,675]
    couches[nom+'_'+id]=[cadre,dessin]
  }
}
cuire(resolve(__dirname,'../calques'),couches)
