// Le turquoise n'apparaît qu'en haut des bouquets. Le revers des feuilles
// va jusqu'au bleu nuit dans les angles du premier plan.
const {forme,v,gradient,ligne,ovale,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ramure}=require('../../labo_trois_lunes/dessin/the.cjs')
const tons=[['82f9d5','2ac6bd','008caa','006277'],['28bec5','0897ae','02618b','013f67'],['088698','036e83','034467','032354'],['16488c','082b71','05175b','040c43']]
function petale(x,y,k=1,angle=0,col=0){
  poser(x,y,k,()=>{
    for(let i=0;i<5;i++){
      poser(0,0,1,()=>{
        ovale(0,-11,10,11,gradient(-4,-22,5,-3,...(col?['fff9a1','ffda28','ffad0a']:['fffdeb','fffaca','ffe578'])))
        forme('M-7 -16Q-2 -25 6 -17Q1 -20 -7 -16Z','fffede',.91)
      },1,i*1.257)
    }
    ovale(0,-1,6.7,7.3,v(-8,7,'ffda14','ff9c04'))
    ovale(-2,-4,2.7,1.8,'ffff9c')
  },.8*k,angle)
}
function feuille(x,y,longueur,largeur,angle,i=1){
  poser(x,y,largeur/32,()=>{
    const [a,b,c,d]=tons[i]
    const s='M0 0C-34 -21 -41 -94 -3 -101C36 -115 48 -34 0 0Z'
    forme(s,gradient(-16,-101,16,-7,a,b,c,d))
    masque(s,()=>{
      forme('M-37 -86Q-4 -64 -10 3L33 13L50 -82Q-6 -124 -37 -86Z',v(-83,0,b,c,d),.58)
      forme('M-28 -73Q-1 -124 30 -69Q-2 -103 -28 -73Z',a,.42)
    })
  },longueur/102,angle)
}
function touffe(x,y,k=1,dir=1,froid=0){
  poser(x,y,k*dir,()=>{
    lumiere(6,-2,89,18,'132271',.54,.35)
    ovale(8,-5,67,9,'132074',.4)
    for(const [a,b,w,r,j] of [[-8,43,23,-1.08,1],[9,55,34,.81,1],[-5,62,43,-.21,0],[-13,49,26,-.77,1],[16,47,24,1.35,1],[13,33,22,.64,2],[5,46,25,.05,1],[-11,42,18,-1.25,2],[-2,27,19,-.18,2],[1,43,12,1.37,2]])
      feuille(a,-2,b,w,r,Math.min(3,j+froid))
  },k)
}
function fleurs(x,y,k=1,dir=1){
  touffe(x,y,k,dir,1)
  petale(x-10*k*dir,y-31*k,k,-.09)
  petale(x+28*k*dir,y-19*k,k*.66,.27,1)
}
function lys(x,y,k=1,dir=1){
  touffe(x,y,k*.86,-dir,1)
  poser(x,y,k*dir,()=>{
    for(const [x,y,a] of [[-24,-36,-1],[-5,-55,-.12],[19,-33,.93]])poser(x,y,.76,()=>{
      ligne('M0 3Q0 24 11 52','d6ce0d',4)
      forme('M0 7Q-29 -37 1 -31Q18 -32 0 7','ffec2a')
      forme('M0 7Q-4 -18 13 -25Q14 -8 0 7','ffa909')
    },.75,a)
  },k)
  petale(x+34*dir*k,y-23*k,.71*k)
  petale(x+9*dir*k,y-15*k,.56*k,.4,1)
}
function arbre(x,y,k=1,dir=1){
  ovale(x+6,y-2,41*k,8*k,'1b278d',.5)
  poser(x,y,k*dir,ramure,k)
}
function liane(x,y,k=1,dir=1){
  poser(x,y,k*dir,()=>{
    lumiere(3,15,63,29,'201871',.71)
    for(const [a,b,w,d] of [[-22,5,-27,46],[15,7,15,51],[-2,7,-12,74]]){
      const f='M'+a+' '+b+'q'+[w,1,w,d].join(' ')
      ligne(f,'172170',12,.33)
      ligne(f,'008796',3.3)
      for(let i=0;i<=5;i++){
        const t=Math.sqrt(i/5),r=a+w*t*(2-t),q=b+d*t*t
        const cote=(i%2*2-1)*Math.sign(w)
        poser(r,q,1,()=>{
          ovale(4,17,9,16,'071561',.19)
          forme('M0 0C11 4 14 29 1 32C-13 30 -11 9 0 0Z',gradient(-8,26,10,6,'27c3c6','52edc9','00a3ad'))
          forme('M0 0Q-3 17 2 31C-14 29 -12 7 0 0Z','79f5c2',.29)
        },.86+.12*t,cote*(.93-.54*t)-.18*Math.sign(w))
      }
    }
    for(const [a,b,g] of [[-15,-2,1.15],[-4,-3,.5],[9,-4,-.66],[20,-3,-1.33]])
      poser(a,b,1,()=>ovale(1,10,11,18,gradient(-5,2,7,21,'89ffce','46e0be','1cbac1')),1,g)
  },k)
}
function grandMassif(x,y,k,dir=1){
  poser(x,y,k*dir,()=>{
    for(const [u,z,a,w,b,j] of [[-140,-24,-.48,1.38,1.86,3],[-120,-60,1.27,1.2,1.3,3],[41,-20,1.45,1.2,1.6,3],[34,-18,1.11,1.03,1.7,3],[76,-16,.53,1.43,1.47,3],[-46,-11,-.03,1.58,1.89,2],[29,3,.41,1.4,1.26,2],[69,16,.91,1.39,1.19,2],[-63,-9,-.67,1.4,1.52,2],[22,44,-.16,1.72,1.27,3]]){
      poser(u,z,w,()=>{
        const [a,b,c,d]=tons[j]
        const s='M-14 3C-53 -61 -20 -147 49 -119C75 -110 88 -85 95 -55C78 -76 24 -78 19 -8Z'
        forme(s,v(-121,-11,b,c,d))
        masque(s,()=>{
          forme('M-34 -4C-18 -81 32 -119 79 -82L100 -47Q29 -64 23 -4Z',v(-97,0,a,c,d),.45)
        })
      },b,a)
    }
  },k)
}
module.exports={fleurs,lys,petale,arbre,liane,grandMassif,touffe,feuille}
