const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {geometrie}=require('./voie.cjs')

module.exports=function verifier(nom,plan,socles,satellites){
  const c=createCanvas(1670,941).getContext('2d')
  const contour=new Path2D(geometrie(plan).trace)
  const erreur=s=>{throw Error(nom+' • '+s)}
  for(const id of Object.keys({...plan.deplacements,...satellites})){
    if(!socles[id-1])erreur('socle inconnu '+id)
  }
  for(const x of plan.ponts){
    for(const bord of [-70,0,70]){
      if(!c.isPointInPath(contour,x+bord,plan.haut))erreur('chaussée interrompue')
      if(c.isPointInPath(contour,x+bord,plan.haut+36))erreur('piste sur la voûte')
    }
  }
  const tailles=socles.map((_,i)=>satellites[i+1]??.965)
  for(const [i,[x,y]] of socles.entries()){
    if(![x,y].every(Number.isFinite))erreur('coordonnées manquantes')
    for(let j=0;j<i;j++){
      const [u,v]=socles[j], somme=tailles[i]+tailles[j]
      if(Math.hypot((u-x)/36,(v-y)/23)<somme)erreur(`socles ${j+1} et ${i+1} superposés`)
    }
    for(let k=0;k<120;k++){
      const angle=Math.PI*k/60, echelle=tailles[i]
      if(c.isPointInPath(contour,x+echelle*39*Math.cos(angle),y+echelle*(3+26*Math.sin(angle)))){
        erreur(`socle ${i+1} dans la piste`)
      }
    }
  }
  return tailles
}
