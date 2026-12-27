const {poser,forme,ligne,v,ovale,lumiere}=require('../bambous/pinceaux.cjs')

const {fleur,feuille}=require('../fenetre/floraison.cjs')
const {fleur:simple}=require('../jardin.cjs')

function lys(x,y,k,angle){
  poser(x,y,k,()=>{
    ligne('M0 0L-1 35L3 123','315a17',5.5)
    ligne('M0 0L-2 37L1 95',v(0,97,'e2cb0c','377f1c'),3)
    for(const a of [-.61,.14,.71]){
      poser(0,0,1,()=>{
        forme('M1 0Q-14 -14 -1 -26Q13 -16 1 0Z',v(-26,-2,'ffed2c','ffcb06','f88e02'))
        forme('M0 -1Q-6 -16 0 -16L2 -7Z','ee5d13',.85)
        ligne('M-3 -5Q-11 -15 -1 -26','fffac0',1.17)
        ovale(4,-16,1.3,1.4,'fffabb')
      },a<0?.93:a>.5?.77:1,a)
    }
    for(const s of [-1,1])poser(0,0,s,()=>{
      forme('M0 -1C-35 -19 -51 14 -38 21C-31 27 -18 1 0 -1Z',v(-6,21,'ffe916','ffbd05','ffe312'))
      forme('M-3 -1Q-25 -9 -32 2Q-22 -3 -12 1Z','ff9c00')
      ligne('M-41 13Q-40 -8 -13 -6L-2 -2','fff681',1.6)
      ligne('M-28 15Q-14 -2 -5 -1','fff468',1.25)
    },1)
    forme('M0 -2C-19 2 -19 20 -1 28C16 20 18 2 0 -2Z',v(-3,27,'fff67a','ffe315','f6b613'))
    forme('M-6 2Q1 -6 6 2L0 12Z','dd4157')
    ligne('M-10 5Q-5 -3 0 11Q3 -1 8 3','fff5cc',1.64)
  },k,angle)
}
function lame(x,y,w,b,k=1){
  poser(x,y,w/60,()=>{
    forme('M-5 0C0 -38 19 -81 60 -68Q21 -70 4 0Z',v(-74,0,'f5db00','a7bd07','408408','003c39'))
    forme('M0 -3C10 -55 33 -72 60 -68Q25 -66 4 0Z',v(-69,0,'ffd809','669a0b','135b29'),.86)
    forme('M6 -41Q24 -79 60 -68Q31 -74 6 -41Z','fff053',.86)
    forme('M3 0Q16 -54 60 -68Q26 -65 3 0Z','247527',.3)
  },k*b/70)
}
function iris(x,y,k=1){
  poser(x,y,k,()=>{
    for(const [w,b] of [[-60,47],[54,41],[-47,65],[34,68],[17,90],[-20,75],[64,29],[-57,26]]){
      lame(0,0,w,b)
    }
  })
}
function touffe(x,y,k,mir=1){
  poser(x,y,k*mir,()=>{
    lumiere(0,0,55,12,'124c25',.67,.49)
    for(const [w,b] of [[30,22],[-31,44],[29,51],[-39,20],[45,31]]){
      poser(0,0,w/46,()=>{
        forme('M-3 0Q-9 -32 14 -43Q37 -55 47 -35Q20 -43 4 -1Z',
          v(-51,0,'fddf06','94b40b','2b771c','003e38'))
        forme('M0 0Q4 -42 35 -42Q14 -46 7 -33Q0 -27 0 0Z',v(-42,-6,'f8df03','589e16'),.83)
        forme('M9 -39Q30 -57 46 -35Q34 -42 21 -37Z',v(-49,-35,'e5d608','b2be05'),.88)
      },b/47)
    }
  },k)
}

// Enveloppe aplatie pour les fleurs du fond. Les fleurs du bas occultent
// leurs tiges, tandis que les feuilles gardent des trouées jusqu'au sol.
function massif(x,y,k,ky,poses){
  poser(x,y,k,()=>{
    lumiere(0,-16,116,38,'023337',.78,.53)
    for(const [i,[u,w,r,a=0]] of poses.entries()){
      ligne([[u*.71,3],[u*.83,w*.61],[u,w]],'523139',4)
      feuille(u*.72,1,41+r*.24,14,a+(i%2?.86:-.8),i%3===0?0:3)
      feuille(u*.94,-6,r*.92,11,i%2?-1.28:1.55,0)
    }
    for(const [i,[u,w,r,a=0,ton=1]] of poses.entries()){
      fleur(u,w,r,r*(i%3===1?.79:.665),a,ton,i%2===0?.12:.07)
      if(ton===1)lumiere(u,w,r*.54,r*.45,'fc4763',.51,.24)
    }
  },ky)
}
function bouquet(x,y,k,blanc=false){
  poser(x,y,k,()=>{
    ovale(0,0,36,6,'29631b',.49)
    for(const [i,[u,w,r]] of [[-14,-12,.93],[10,-9,.82]].entries()){
      feuille(i?6:1,0,20,7,i?1.18:-1.38)
      ligne([[u*.45,0],[u,w]],'144129',2.4)
      if(blanc)simple(u,w,r,true)
      else fleur(u,w,r*21,r*13,i?.41:-.13,5)
    }
  })
}
module.exports={massif,lys,iris,touffe,bouquet,lame}
