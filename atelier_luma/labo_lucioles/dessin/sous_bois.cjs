// Dessins en 1200 × 675. Le point d'appui des plantes est le bas de la tige.
const pinceaux=require('../../commun/pinceaux.cjs')
const {groupe,forme,ligne,ovale,lumiere,gradient,h,v,masque}=pinceaux
function poser(x,y,k,dessin,ky=k,a=0){
  groupe(c=>{ c.translate(x,y); c.rotate(a); c.scale(k,ky); dessin() })
}
function serie(fn,positions){for(const p of positions)fn(...p)}
function hasard(graine){
  return ()=>((graine=(Math.imul(graine,1664525)+1013904223)>>>0)/4294967296)
}
function touffe(x,y,k=1,clair=0,a=0){
  poser(x,y,k,()=>{
    const [ombre,bas,haut]=[
      ['003957','007668','00d68f'],['005c58','00ae6d','99f341'],['002567','005775','02aea2']
    ][clair]
    for(const [angle,e] of [[-.96,.84],[-.35,1.14],[.56,1],[1.08,.72],[-1.28,.6],[.21,.68]]){
      poser(0,0,e,()=>{
        forme('M0 0C-2 -15 -15 -36 -3 -38C9 -40 9 -26 0 0',v(-39,1,haut,bas,ombre))
        forme('M0 0Q-7 -26 -2 -32Q-1 -13 0 0',ombre,.18)
      },e,angle)
    }
  },Math.abs(k),a)
}
function cloche(x,y,k=1){
  poser(x,y,k,()=>{
    lumiere(0,1,22,22,'ffb21f',.42,.22)
    forme('M-8 5C-5 1 -10 -8 -1 -9C7 -9 5 -1 8 4Q10 8 3 7Q0 11 -3 7Q-10 8 -8 5',v(-9,8,'ffbe0a','ffe300','fff18b'))
    ovale(0,6,6,1.9,'fffb91')
    ovale(-3,0,1.3,4,'fff9ae',.8)
  })
}
function coeur(x,y,k=1,a=0){
  poser(x,y,k,()=>{
    forme('M0 0C-13 -12 -15 5 0 16C15 5 13 -12 0 0',h(-9,10,'52dc63','00b96b','00a27d'))
    forme('M0 0Q-3 6 0 16C-17 1 -7 -8 0 0','6bfc89',.26)
  },k,a)
}
function liane(x,y,longueur,k=1,cote=1,fleur=true){
  ligne([[x,y],[x,y+longueur]],v(y,y+longueur,'005a62','02ad78','88c13d'),2*k)
  for(let i=0;i<Math.floor((longueur-18*k)/(22*k));i++){
    const s=cote*(i%2===0?1:-1)
    coeur(x+s*4*k,y+12*k+i*22*k,k*(i===0?1.27:1.04),s*-.47)
  }
  if(fleur)cloche(x,y+longueur,k)
  else coeur(x,y+longueur-5,k)
}
function grappe(x,y,k=1){
  poser(x,y,k,()=>{
    for(const [dx,dy] of [[15,-7],[-26,0],[-5,4]]){
      ligne(`M-2 0 C3 -27 ${dx} -23 ${dx} ${dy}`,v(-17,5,'84dc37','018756'),2.7)
      cloche(dx,dy,.86)
    }
  })
}
function fleurs(x,y,k=1){
  poser(x,y,k,()=>{
    lumiere(0,-5,40,25,'ffe423',.22,.14)
    for(const [dx,dy,e] of [[-13,1,.69],[14,2,.75],[0,-4,1]]){
      poser(dx,dy,e,()=>{
        ovale(0,6,14,4,'075f54',.55)
        for(const a of [-1.2,1.15])poser(0,2,1,()=>ovale(0,-12,5,11,v(-22,0,'86ed43','019d67')),.91,a)
        lumiere(0,0,24,22,'ffe22c',.66)
        for(let i=0;i<5;i++){
          const a=i*1.257-.33
          ovale(7*Math.cos(a),6*Math.sin(a),5.4,4.7,i%2?'ffe854':'fff6a3')
        }
        ovale(0,0,4.6,3.8,v(-4,3,'ffea00','ffac00'))
      })
    }
  })
}
function fougere(x,y,k=1,clair=false){
  poser(x,y,k,()=>{
    const haut=clair?'87ef60':'03b996',bas=clair?'00ad72':'00687c'
    for(let i=0;i<7;i++){
      const u=i/7,dx=67*u*u,dy=-112*u+51*u*u
      poser(dx,dy,1-u*.48,()=>{
        forme('M0 3C-7 -11 -37 -12 -26 -23C-16 -32 -1 -13 0 3',h(-30,0,haut,bas))
        forme('M0 4C16 -9 41 16 41 0C41 -11 16 -13 0 4',h(41,0,haut,bas))
      },1-u*.48,Math.atan2(134*u,112-102*u)-.8)
    }
    ligne('M0 4Q0 -53 62 -60',v(0,-59,'005966',haut),5)
    ovale(66,-60,12,5,haut)
  },Math.abs(k))
}
function crosse(x,y,k=1){
  poser(x,y,k,()=>{
    ligne('M0 3C-4 -46 32 -54 34 -31 C34 -18 15 -18 21 -30 Q24 -34 26 -30',v(0,-42,'027675','28c45f','bcf444'),5.6)
  },Math.abs(k))
}
module.exports={...pinceaux,poser,serie,hasard,touffe,cloche,coeur,liane,grappe,fleurs,fougere,crosse}
