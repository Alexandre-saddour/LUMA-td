const d=require('../../dessin.cjs')
const {hasard,poser,forme,ovale,ligne,masque,v,h,gradient,lumiere}=d
// Crête neigeuse et pied de glace ont des contours indépendants. Les pans
// rayonnent vers l'intérieur de chaque bloc, jusqu'à la lumière sous la lèvre.
function glace(s,y,b,centre=432,pas=34,reflets=[]){
  const r=hasard(997+y+centre)
  forme(s,v(y,b,'3264da','0062c7','00bce4','26fffa'))
  masque(s,()=>{
    for(let x=-100;x<970;){
      const l=pas*(.28+1.23*r()), z=(centre-x)*.133-18*r(),u=x+l*.36
      const t=y-80,fin=b+90,ecart=(fin-t)/(b-y)
      const pan=`M${x} ${t}h${l+.4}l${z*ecart} ${fin-t}h${-l*.89}Z`
      const c=r()
      forme(pan,c<.32?v(y,b,'133799','083daa','0294d7'):c<.74?v(y,b,'4e83ec','058ddb','00ecff'):v(y,b,'005bb9','45fff2','c4ffff'),.19+.57*r())
      if(r()>.55)forme(`M${u} ${t}l${z*ecart+6} ${fin-t}h-14Z`,'75fafe',.26)
      x+=l
    }
    const froid=v(y,b,'08238c96','0541c137','37fdf700')
    forme(s,froid)
    for(let i=0;i<32;i++){
      const u=855*r(),l=4+r()*22,z=(centre-u)*.12
      forme([[u,y-25],[u+l,y-25],[u+z+l*.7,b+15],[u+z,b+15]],v(y,b,'0082ff00','1262cf','0044bc'),.08+.31*r())
    }
    ligne(s,v(y,b,'6adeff00','54eaff55','b5fff9'),3)
    for(const [x,t,w,a] of reflets){
      lumiere(x,t,w,a,'00fff9',.85)
      lumiere(x,t,w*.58,a*.87,'a3fffd',.46)
    }
  })
}
function neige(s,y,b,plis=[],chaud=180){
  forme(s,v(y,b,'f6eced','a9ceff','91baf9','deedff'))
  masque(s,()=>{
    lumiere(chaud,y+40,392,138,'fff2ef',.84)
    const r=hasard(576+y)
    // Les congères reçoivent une lumière chaude côté ciel, froide côté glace.
    for(let t=y+33;t<b+46;t+=33+r()*26){
      let trace=`M-64 ${t}`
      for(let x=-64;x<870;){
        const l=100+137*r(),dy=28+r()*43
        trace+=`C${x+l*.42} ${t+dy} ${x+l*.65} ${t-dy} ${x+l} ${t}`
        x+=l
      }
      forme(trace+'v67H-64Z',v(t-18,t+45,'679fea','c7e1ff','bdd9ff00'),.46)
      ligne(trace,h(0,855,'fef7ff','ffecd8','fff0f8','b3e1ff'),3,.18)
    }
    for(const [chemin,a,c,lumiere=true] of plis){
      forme(chemin,lumiere?v(a,c,'fff7f4','ffeada','dfebff','b3d3ff'):v(a,c,'699ded','8db9fe','d4e5ff'),lumiere?.94:.87)
    }
    ligne(s,v(y,b,'ffffff','dceaff','ecfaff'),3.6,.6)
    ligne(s,v(y,b,'fff0d3','cce4ff','b6d2ff'),12,.23)
  })
}
function pic(x,y,l,k){
  poser(x,y,l,()=>{
    forme('M-1 0Q-.29 1 -.08 2.65Q.07 3.14 .17 2.39Q.27 .92 1 0Z',v(0,2.4,'6be9ff','c8faff','ffffff'))
    forme('M-.5 0L.02 2.25L.19 0Z','197dd2',.7)
  },k/2.7)
}
function glaçon(x,y,l,b=6){
  ovale(x,y+3,l*.61,b,'0063b3',.52)
  forme(`M${x-l/2} ${y}q${l/2} ${-b} ${l} 0v${b*.63}q${-l*.44} ${b} ${-l} 0Z`,h(x-l/2,x+l/2,'9cf9ff','25bffa','77f8ff','0088da'))
  poser(x,y,l,()=>{
    forme('M-.5 0Q-.39 -.38 -.19 -.47Q.04 -.8 .3 -.31Q.5 -.18 .5 0Q.33 .69 .01 .51Q-.37 .71 -.5 0Z',h(-.5,.5,'fff2e4','deedff','9fd4ff'))
  },b)
  ovale(x-l*.1,y-b*.28,l*.29,b*.14,'ffffff',.74)
}
function bloc(x,y,k){
  poser(x,y,k,()=>{
    ovale(0,1,39,7,'427cd7',.51)
    forme('M-39 1L-32 -17L-13 -21L-5 -30L21 -32L32 -22L38 -2L19 3L-9 5Z',h(-36,37,'1956aa','3379c9','1755a8'))
    forme('M-22 4L-13 -21L3 -26L-8 5Z','82b1fb',.65)
    forme('M5 -20L19 3L38 -2L31 -22Z','004aa4',.43)
    forme('M-39 1Q-41 -17 -16 -24Q11 -51 34 -24Q43 -11 31 -12C8 -15 5 -24 -8 -12Q-15 -4 -19 -9Q-25 -14 -39 1Z',v(-32,-1,'fff4e3','c8dcff','94c7ff'))
    forme('M-17 -23Q11 -47 31 -27Q-2 -34 -13 -14Z','fff8f1')
  })
}
function sapin(x,y,k=1){
  poser(x,y,k,()=>{
    ovale(3,0,60,10,'457adb',.42)
    ovale(-1,-1,40,7,'1d55ab',.52)
    forme('M-5 0L0 -110L6 0Z','073969')
    for(let i=0;i<3;i++)poser(0,-i*29,1-i*.178,()=>{
      const branches='M-53 -9Q-57 -18 -36 -35L-2 -75L32 -39Q56 -19 53 -10Q48 -1 31 -4Q24 -2 17 -8Q10 -1 0 -3Q-23 6 -23 -9Q-42 2 -53 -9Z'
      forme(branches,h(-54,53,'136a98','0d5182','01446e','002454','0f6591'))
      masque(branches,()=>{
        forme('M-8 -49Q-9 -18 -24 0Q-2 -8 2 -36Q5 -8 16 0L32 -1L8 -54Z','007095',.52)
        forme('M-29 -48L-15 -38Q-17 -15 -44 -3Z','042d61',.5)
      })
      const dos=i===2?'M-54 -18C-58 -35 -31 -38 -13 -76Q-2 -102 9 -81C22 -52 63 -33 53 -16':'M-54 -18Q-61 -28 -38 -43L-2 -79L31 -50Q56 -35 53 -16'
      forme(dos+'C45 -8 31 -22 22 -21C7 -17 5 -37 -5 -29C-18 -14 -24 -25 -34 -17Q-50 -9 -54 -18Z',gradient(-23,-58,-4,-12,'fff4de','f7f6ff','bed8ff','83b5f6'))
      forme('M-52 -22Q-42 -38 -23 -46Q-14 -53 -8 -65Q-12 -37 -32 -30Z','fff8ed',.89)
      ligne('M-42 -16Q-29 -25 -23 -23Q-16 -23 -7 -29','e1f7ff',1.8,.66)
    })
  })
}
function pont(x,y,l){
  poser(x,y,l/90,()=>{
    const voûte='M-45 0H45V45H31C31 12 -31 12 -31 45H-45Z'
    forme(voûte,v(5,44,'41ceff','064796','00bde9'))
    masque(voûte,()=>{
      for(let u=-48;u<=48;u+=12)ligne([[u,8],[u*.64,42]],'002a72',2,.46)
      ligne('M-33 45C-30 10 31 10 33 45','93eeff',2.4,.78)
    })
  })
}
module.exports={...d,glace,neige,pic,glaçon,bloc,sapin,pont}
