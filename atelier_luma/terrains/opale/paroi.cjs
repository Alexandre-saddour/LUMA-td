// Coupe d'une paroi concave. Les deux courbes ont les mêmes repères.
// S'éloigner du sommet rapproche le pied du centre du cratère.
const {forme,ligne,v,h,gradient,masque,lumiere}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ligneDouce,bande}=require('./opale.cjs')

function courbe(coupe,t){
  return coupe.map(([x,y,u,w])=>[x+(u-x)*t,y+(w-y)*t])
}
function melange(A,B,k){
  return A.map(([x,y],i)=>[x+(B[i][0]-x)*k,y+(B[i][1]-y)*k])
}
function flanc(coupe,bas=false){
  const haut=courbe(coupe,0),pied=courbe(coupe,1)
  const milieu=courbe(coupe,.54),bord=bande(haut,pied)
  const x0=haut[0][0],x1=haut.at(-1)[0]
  // La crête accroche le ciel, le surplomb assombrit les strates supérieures.
  const lueur=h(x0,x1,...(bas?
    ['7783ff','66daf7','8ca1ff','ec9bc7','d3a8ff','69e7ff','8297ff']:
    ['ebb3ed','b6f5ff','92e7ff','f8b8fb','fff4c4','fdc1df','8cffff','e6bdff','ffa6d4']))
  const roche=h(x0,x1,...(bas?
    ['212378','192485','14226d','172375','293090','242379','10175a']:
    ['472c98','3738ac','32399c','2947ae','4746bf','262f93','3437a6','502581']))
  // Doubler le contour d'un même ton pour éviter un filet transparent entre les masses.
  ligne(ligneDouce(haut),roche,2)
  forme(bord,roche)
  masque(bord,()=>{
    for(let i=0;i<coupe.length-1;i++){
      const [x,y,a,b]=coupe[i],[u,w,c,d]=coupe[i+1]
      const e=(u-x)*.29, l=(c-a)*.22
      const jour=i%3===0
      const vif=jour?'a693fc':'5f9dff'
      const sombre=i%2?'090c4f':'291559'
      const dx=(b+d-y-w)*.16
      const face=gradient(x,y,a,b+12,vif,sombre,bas?'2947bc':'497cdc')
      forme([[x-e,y-dx],[u,w-dx],[c+l,d+dx],[a,b+dx]],face,jour?.58:.35)
      forme([[x,y-8],[x+e,y-dx],[a+l,b+dx],[a,b+dx]],gradient(x,y,a,b,vif,vif+'00'),.52)
      forme([[u-e*.42,w-dx],[u,w-dx],[c+l*.6,d+dx],[c-l,d+dx]],sombre,.27)
      if(i%3!==1){
        forme([[x+e,y-17],[u+2,w-18],[a+l,(b+y)*.5],[a,b+10]],jour?'fbc5ff':'99d5ff',.089)
      }
    }
    // Deux couches de roche décalées, qui s'amenuisent aux tournants.
    const strie=milieu.map(([x,y],i)=>[x,y+Math.sin(i*1.72)*(bas?5:3)])
    forme(bande(strie,pied),'0e0e5e',.31)
    ligne(ligneDouce(strie),lueur,1.8,.21)
    for(const [x,y] of pied)lumiere(x,y,126,54,bas?'2b8afe':'6175ff',.3)
    forme(bande(haut,courbe(coupe,.3)),'210c57',.19)
    forme(bande(haut,courbe(coupe,.16)),'08084d',.25)
    ligne(ligneDouce(haut),'180953',11,.45)
  })
  // Arête saillante et filet d'ombre au pied.
  const ombre=pied.map(([x,y],i)=>[x+(x<820?9:-6),y+9+4*Math.sin(i*1.48)])
  forme(bande(pied,ombre),'0c1560',.41)
  ligne(ligneDouce(pied),'171956',5,.44)
  const levre=haut.map(([x,y],i)=>[x,y-6-4*Math.sin(i*2.52)])
  forme(bande(levre,haut),lueur,bas?.47:.75)
  ligne(ligneDouce(haut),lueur,3.8,.95)
  ligne(ligneDouce(melange(haut,levre,.47)),'fbfeff',1.8,.34)
}
module.exports={flanc,courbe}
