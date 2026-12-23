const {poser,groupe,ligne,Path2D,ovale,v,hasard}=require('./gres.cjs')
// L’ellipse du pinceau suit toutes les tangentes sans changer l’axe.
function piste(p){
  const k=p.hauteur/p.largeur
  let i=0
  const axe=p.piste.replace(/-?\d+(?:\.\d+)?/g,n=>i++%2?Number(n)/k:n)
  groupe(c=>{
    c.scale(1,k)
    for (const [dy,l,t,a] of [[11,15,'ae2828',.22],[9,4,'ca3527',.38],[5,2,'ffae43',.92],[0,2,'fff2ae',1],[0,-3,v(200/k,714/k,'ffd584','ffe2a8','ffdb92','ffdea2'),1]]){
      poser(0,dy/k,1,()=>ligne(axe,t,p.largeur+l,a))
    }
    const r=hasard(p.largeur*413)
    c.clip(new Path2D(axe).stroke({width:p.largeur-10,cap:1,join:1}))
    ligne(axe,v(220,1000,'ffe7b0','ffecbd','fff1c8'),p.largeur*.78,.29)
    for (let j=0;j<1980;j++){
      const x=r()*1560+70,y=(195+r()*560)/k
      poser(x,y,.5+r(),()=>ovale(0,0,2,1.25,r()>.36?'fe9f40':'fffbd9',.43),1,r()*.9-.4)
    }
  })
  for(const [x,y,a] of p.fleches)poser(x,y,p.largeur/60,()=>{
    const s='M-3.4 -6.8L4.9 0L-3.4 6.8'
    ligne(s,'fff3b4',8)
    ligne(s,'ff6c00',5.55)
  },p.hauteur/43,a*Math.PI/180)
}
module.exports={piste}
