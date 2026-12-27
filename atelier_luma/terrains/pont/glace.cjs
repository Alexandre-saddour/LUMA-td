// Outils propres au fjord. Tout est dessiné dans le repère du décor, y compris
// les filets les plus fins qui seront filtrés avec leurs calques à l'import.
const dessin = require('../../labo_etudes/dessin.cjs')
const {forme,ligne,v,h,lumiere,masque,ovale,poser,hasard} = dessin

function etoile(x,y,k,ton='ffffff') {
  lumiere(x,y,k*2.7,k*2.7,ton,.36)
  poser(x,y,k,()=>forme('M0 -1Q.08 -.12 .82 0Q.08 .08 0 1Q-.1 .1 -.83 0Q-.08 -.08 0 -1Z',ton))
}

// Une famille d'arêtes pour chaque morceau de falaise. Le reflet à la base
// reste indépendant du découpage de la glace au-dessus de l'eau.
function face(s,y,bas,x1,x2,centre,pas,seed,accents=[]) {
  const r=hasard(seed)
  forme(s,v(y,bas,'314eba','0065ca','00a3ed','10edfc'))
  masque(s,()=>{
    const tons=[
      ['0a388e','0644ab','0473c1','08c8e7'],['1374ed','045ac7','0390da','13fffc'],
      ['598efd','018fe8','06cdf8','49fffb'],['3575e1','129bfe','28f8ff','d4ffff']
    ]
    const bord=x=>x+(centre-x)*.14+(r()-.53)*pas
    let x=x1, u=bord(x)
    while(x<x2){
      const X=x+pas*(.28+1.6*r()), U=Math.max(u+4,bord(X)), b=r()
      const c=tons[b<.21?0:b<.57?1:b<.89?2:3]
      forme([[x-1,y],[X+1,y],[U+1,bas],[u-1,bas]],v(y,bas,...c),r()*.41+.5)
      const t=r()*.62+.22
      forme([[x,y],[X,y],[(X+U)*.5+(u-U)*.16,y+(bas-y)*t],[u,bas]],
        v(y,bas,b<.4?'0756cd':'b2f6ff','00fffa00'),r()*.21+.08)
      if(r()<.59)forme([[x,y],[u,bas],[u+(U-u)*r()*.58,bas]],v(y,bas,'8deaff00','a7fff5'),.38)
      if(r()<.23)ligne([[x,y],[u,bas]],v(y,bas,'73feff00','72faff'),1.8,.46)
      x=X;u=U
    }
    for(const [x,t,w,a] of accents){
      lumiere(x,t,w,a,'00fff6',.81)
      lumiere(x,t,w*.58,a*.73,'9cffff',.43)
    }
    ligne(s,v(y,bas,'15489f00','06daf238','abffff'),3,.75)
  })
}

function stalactite(x,y,w,b){
  poser(x,y,w/24,()=>{
    const formePic='M-17 0Q-10 2 -9 14L-2 64Q0 77 2 64L10 12Q11 4 17 0Q2 -9 -17 0Z'
    forme(formePic,h(-11,11,'c8ffff','40d9ff','0574dc','59e5ff','faffff'))
    masque(formePic,()=>{
      forme('M-12 -2L-2 15L1 42L-8 26Z','89fffb',.78)
      forme('M-11 0L0 62L4 29L1 80L-10 62Z','ddffff')
      forme('M-3 -1L8 3L-2 53Z',v(0,39,'00aaf8','5dfff6'),.67)
      ligne('M-9 5Q-4 17 -4 28M6 13L3 30','ffffff',2.2,.95)
      ligne(formePic,v(0,50,'89fafe','f4ffff'),2.1)
    })
  },b/70)
}

// Une galette à fleur d'eau. La petite vague passe devant son reflet.
function plaque(x,y,w,b,ep,seed=1) {
  const r=hasard(seed+123)
  const l=-.28-r()*.36
  poser(x,y,w/100,()=>{
    const s=`M-50 1C-50 -3 -46 -6 -37 -7Q-19 -12 -3 -10Q15 -11 31 ${l*15}C42 -5 54 -1 49 3Q44 7 28 8C16 9 10 12 -5 10Q-49 10 -50 1Z`
    const bas=ep*20/b
    ovale(0,bas+7,51,13,'022a7e',.38)
    lumiere(0,bas+7,71,35,'00edff',.31)
    const tranche=`M-50 1L-49 ${1+bas}Q-47 ${bas+11} -6 ${bas+11}Q14 ${bas+13} 40 ${bas+7}Q50 ${bas+5} 50 ${bas+1}V0L11 -6L-35 -4Z`
    forme(tranche,h(-50,50,'007fcc','05d4f7','5ec6ff','1d99f4','35edff','1b7fda'))
    masque(tranche,()=>{
      for(let i=0;i<8;i++){
        const a=r()*100-50
        forme([[a,-2],[a+r()*13+2,1],[a+6,21+bas],[a+2,24+bas]],i%2?'ebffff':'0065d2',.24)
      }
    })
    forme(s,v(-10,11,'fff2de','e4f2ff','9ad7ff'))
    forme('M-48 2Q-32 -11 -4 -7Q-30 -6 -38 5Z','ffffff',.84)
    ligne(s,v(-10,7,'eff8ff','d5fdff'),1.3)
  },b/20)
}

module.exports={...dessin,face,stalactite,plaque,etoile}
