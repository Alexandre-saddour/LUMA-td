const {forme,v,h,gradient,ligne,ovale,lumiere,plans,masque,poser}=require('../bambous/pinceaux.cjs')

// Du massif au cerisier. Les pétales éloignés se raccourcissent à mesure
// que la fleur s'incline, les trois étamines gardent des angles distincts.
const gammes=[
  ['ae176c','ed217d','ff458f','ff74a1','ffb677'],
  ['bc205e','ef2964','ff5e83','ff8c93','ffef6d'],
  ['dc4389','ff89a7','ffbdba','ffe2cf','ff9c36'],
  ['ed9158','ffc08b','ffe9ac','fff2ce','ff8f35'],
  ['af2475','e93982','ff72a1','ff95a9','ffbb69'],
  ['be2967','f77098','ff98b0','ffadba','ffab4b']
]
function fleur(x,y,rx,ry,a,ton=0,profil=0){
  const [base,ventre,bout,bord,coeur]=gammes[ton]
  poser(x,y,rx/29,()=>{
    ovale(0,5,21,17,base,.65)
    const p='M0 5C-2 4 -13 -10 -12 -19C-12 -26 -7 -31 -2 -27Q4 -33 10 -25C17 -12 7 -4 0 5Z'
    const q='M0 4Q-16 -9 -11 -21C-8 -30 3 -32 10 -24C16 -15 8 -4 0 4Z'
    for(const [i,t] of [-.61,.62,1.81,-1.89,3.06].entries()){
      const fonce=i>1&&ton!==2&&ton!==3
      poser(0,i===4?1:0,[.89,.94,.97,.88,.93][i],()=>{
        const s=(i+ton)%3?p:q
        forme(s,v(-30,4,fonce?bout:bord,fonce?ventre:bout,ventre))
        forme('M-10 -23Q-6 -30 1 -27Q-7 -26 -12 -16Z',bord,.43)
        forme('M-1 0Q-7 -11 -4 -16Q1 -20 2 -10L4 -16Q9 -12 3 0Z',base,.055)
      },[.96-profil,1.03-profil,1,.97,.86+profil*.32][i],t)
    }
    ovale(1,1,6,5,ton===2?'fb765a':ventre,.75)
    for(const [u,b] of [[-5,-3],[0,-7],[5,-4]]){
      ligne([[0,1],[u,b]],coeur,2.4)
      ovale(u,b,1.9,2.5,coeur)
      ovale(u-.5,b-.9,1,1.45,'fff7ac',.67)
    }
    ovale(-1,1,2.8,1.8,coeur)
  },ry/29,a)
}

const verts=[
  ['082942','004637','04633b','2b8834'],
  ['0f332d','355f12','649a0b','b4cd0b'],
  ['0b3927','5a8b08','a0c40b','ffed00'],
  ['002844','063c40','024f41','0a7052'],
  ['09342b','304f2c','497707','b09400']
]
function feuille(x,y,long,large,a,ton=0){
  const [ombre,fond,col,clair]=verts[ton]
  poser(x,y,large/12,()=>{
    forme('M0 2C-8 -8 -20 -27 1 -38C18 -30 11 -9 0 2Z',gradient(-6,1,3,-41,ombre,fond,col,clair))
    forme('M0 0Q3 -21 1 -38Q18 -26 0 0Z',v(-38,-2,clair,col,fond),.74)
    forme('M-10 -28Q-7 -38 1 -38L4 -36Q-5 -36 -10 -28Z',clair,.74)
  },long/38,a)
}
function touffe(x,y,k,ky,ton=0,a=0){
  poser(x,y,k,()=>{
    ovale(0,1,38,5.5,'072d26',.36)
    for(const [u,b,l,w,t] of [[-3,-7,31,9,-1.13],[4,-1,35,11,1.48],[-4,-3,25,11,-.29],[0,0,29,10,.64],[-5,1,34,10,-1.74],[1,-1,28,12,-.97]]){
      feuille(u,b,l,w,t,ton)
    }
  },ky,a)
}
function bouton(x,y,k,a){
  poser(x,y,k,()=>{
    ovale(0,0,11,9,v(-9,8,'ff6267','f83665','bd2258'))
    forme('M-9 0Q-14 -14 -4 -9L0 -3Q4 -15 11 -7Q13 1 -2 5Z','ff7074')
    forme('M-5 -1Q-6 -11 0 -12Q6 -12 6 -5Z','ffcf71')
  },k,a)
}
module.exports={fleur,feuille,touffe,bouton}
