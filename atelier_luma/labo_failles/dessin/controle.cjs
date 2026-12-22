const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {geometrie}=require('./piste.cjs')

// Empreinte du dessin du BuildSlot de ce labo, sans son ombre. La marge de
// trois pixels correspond aux liserés du chemin, extérieurs au remplissage.
function verifier(nom,trajet,socles,pont){
  const c=createCanvas(1672,941).getContext('2d')
  const contour=new Path2D(geometrie(trajet).trace)
  const erreur=message=>{throw Error(nom+' • '+message)}
  for(const id of Object.keys(trajet.deplacements??{})){
    if(!socles[id-1]) erreur('socle inconnu '+id)
  }
  if(!c.isPointInPath(contour,pont.x,pont.y)) erreur('arche hors de la piste')
  for(const [i,[x,y]] of socles.entries()){
    if(!Number.isFinite(x)||!Number.isFinite(y)) erreur('coordonnées du socle '+(i+1))
    for(let j=0;j<i;j++){
      const [u,v]=socles[j]
      if(Math.hypot((u-x)/72,(v-y)/46)<1) erreur(`socles ${j+1} et ${i+1} superposés`)
    }
    for(let k=0;k<120;k++){
      const a=k*Math.PI/60
      if(c.isPointInPath(contour,x+39*Math.cos(a),y+3+26*Math.sin(a))){
        erreur(`le socle ${i+1} mord sur la piste`)
      }
    }
  }
}
module.exports=verifier
