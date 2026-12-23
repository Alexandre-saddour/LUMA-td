const {poser,forme,ovale,ligne,masque,v,h,gradient}=require('./gres.cjs')
function ombre(x,y,l){
  forme(`M${x-l*.74} ${y}q${l*.2} -14 ${l*1.1} -12q${l*.81} 0 ${l} 9q${-l*.61} 14 ${-l*2.1} 3`,'961933',.37)
}
function agave(x,y,k=1,or=false){
  poser(x,y,k,()=>{
    ombre(0,0,58)
    for(const [a,r,c] of [[-.5,.93,0],[.57,.96,1],[.22,1.08,1],[-.83,.98,0],[.89,.9,0],[-.21,.97,1],[.31,1.15,0],[-1.2,.96,0],[1.17,.92,0]]){
      poser(0,0,r,()=>{
        forme('M-3 0Q-16 -43 1 -76Q13 -39 4 0Z',v(-76,1,...(or?['ffed5b','ffac00','ef590a']:c?['5dddae','008989','03345a']:['00bcb8','006484','05244d'])))
        forme('M-3 0Q-16 -43 1 -76Q-6 -45 -3 0',v(-75,0,...(or?['fff79e','ffb60b','f26b0b']:['9ffac5','00c5ac','046586'])),.9)
        forme('M1 -76Q13 -39 4 0L-1 0Q6 -29 1 -76',v(-69,1,...(or?['ffde32','ef6707']:['147e8c','031f50'])),.68)
      },r,a)
    }
    ovale(0,0,27,2,or?'e84506':'051c3f',.21)
  })
}
function bouton(x,y,k=1,angle=0){
  poser(x,y,k,()=>{
    forme('M-17 1Q-19 -13 -10 -10Q-4 -21 3 -14Q13 -14 11 -3Q23 -5 16 6Q1 15 -17 1',v(-15,8,'ff8c35','ff154a','d72342'))
    ovale(0,-6,7,9,v(-14,-3,'ff487c','e90946'))
    ovale(0,0,10,4,'ffdd38')
    for(let i of [-1,0,1]){ligne([[0,1],[5*i,-6+i*i*3]],'ffdc28',1.8);ovale(5*i,-6+i*i*3,2,2,'ffed6c')}
    forme('M-19 -4Q-13 -6 -7 0Q0 6 8 1Q10 -3 19 -2Q14 11 2 10Q-14 11 -19 -4',v(-4,10,'ff3051','ff1e3d','bc1653'))
    forme('M-12 -4Q-2 2 3 2Q-8 3 -12 -4','ff8191')
  },k,angle)
}
function raquette(x,y,k,a,fleur){
  poser(x,y,k,()=>{
    forme('M-1 0C-31 -5 -25 -53 -3 -54C20 -56 32 -9 3 0',gradient(-19,-38,15,-9,'00b390','008577','006372','00344e'))
    forme('M-20 -20C-24 -61 14 -68 21 -30Q7 -50 0 -33Q-9 -46 -20 -20',v(-53,-17,'009d77','02c997','00a483'),.77)
    forme('M9 -34Q6 -8 -7 -3Q14 -4 20 -29Q16 -37 9 -34','024a63',.43)
    for(const [u,w] of [[-12,-40],[-16,-25],[9,-44],[16,-29],[4,-16],[-6,-8]]){
      poser(u,w,1,()=>ovale(0,0,1.55,2.4,v(-3,2,'fffb76','f8a100')),1,(u-w)*.17)
    }
    if(fleur)bouton(0,-53,fleur,-a*.5)
  },k,a)
}
function figuier(x,y,k=1,variante=0){
  poser(x,y,k,()=>{
    ombre(0,0,44)
    if(variante===1){
      raquette(-6,-32,.87,-.25,1.15)
      raquette(13,-6,.74,.92,.79)
      raquette(4,0,.7,-.04,0)
      raquette(-7,1,.94,-.5,0)
    }else if(variante===2){
      raquette(2,-2,.78,.85,.77)
      raquette(1,1,.95,-.22,.96)
    }else {
      raquette(-4,-2,1.04,.61,.92)
      raquette(-4,1,.87,-.52,variante===3?.9:.42)
      if(!variante)raquette(-6,2,.56,.27,0)
    }
  })
}
function cierge(x,y,k=1,vert=false){
  poser(x,y,k,()=>{
    ombre(0,0,36)
    const tons=vert?['76a235','bebe24','587934','21593c']:['028568','38a855','006d66','084a4d']
    for(let d of [-1,1]){
      poser(0,0,d,()=>{
        const s='M10 -33Q59 -30 56 -81C55 -101 35 -93 36 -82Q40 -47 10 -54'
        forme(s,h(13,56,...tons))
        ligne('M11 -44Q49 -38 46 -89','003b49',3,.45)
        ligne('M15 -52Q41 -44 39 -81','e6e72d',2,.38)
        bouton(46,-90,.8)
      },d===1?1:.86,d*.067)
    }
    const s='M-17 0Q-30 -129 -6 -125Q17 -131 19 -112Q23 -68 19 0Q-3 6 -17 0Z'
    forme(s,h(-20,21,...tons))
    masque(s,()=>{
      for(let u=-27;u<30;u+=10)ligne(`M0 -137Q${u*1.5} -134 ${u} 3`,'063840',4,.39)
      forme('M-23 -70Q-11 -83 3 -64L28 -79V2H-25Z',v(-80,0,'00374500','024354'),.34)
    })
    bouton(-17,-117,.72,-.3);bouton(17,-119,.72,.3);bouton(0,-129,.82)
  })
}
function palme(x,y,s,r,a){
  poser(x,y,s,()=>{
    const contour='M0 0C5 -63 58 -74 83 -40Q66 -45 57 -41L45 -46L51 -40Q32 -36 28 -31L21 -33L23 -28Q8 -16 0 0'
    forme(contour,v(-60,0,'00dfae','01a291','004563','002852'))
    masque(contour,()=>{
      forme('M-4 0Q34 -74 86 -39V-79H-5',gradient(1,-11,69,-55,'048486','00d4ab','81edab'))
      forme('M4 0Q27 -48 60 -49Q21 -43 10 2','043756',.36)
      forme('M9 -49Q76 -78 94 -21L93 -75H17','e0ff88',.55)
    })
  },r,a)
}
function palmier(x,y,k=1){
  poser(x,y,k,()=>{
    ombre(0,0,26)
    const s='M-16 0C-13 -67 47 -130 85 -133L90 -124Q16 -82 14 2Z'
    forme(s,h(-16,88,'a0351b','ed7818','a12812'))
    masque(s,()=>{
      for(let i=0;i<8;i++){
        const w=-7-i*17
        forme(`M-22 ${w-27}q81 11 124 55v-13q-66 -40 -123 -51Z`,'851d23',.54)
      }
      forme('M2 14Q-1 -70 87 -128L37 1','7a1533',.35)
    })
    ovale(84,-122,9,10,v(-134,-111,'124b51','be7b15'))
    ovale(86,-121,5,7,'005b5e',.69)
    for(let [d,r,a] of [[-1.1,1.13,.14],[.98,1.13,-.13],[-.8,1.12,.69],[1.02,.91,.94],[-.99,.92,-.61],[1.02,.92,.44]]){
      palme(84,-129,d,r,a)
    }
  })
}
function refletPalmier(x,y,k){
  poser(x,y,k,()=>{
    forme('M-42 32Q-35 2 -12 0Q-37 -16 -53 -10Q-35 -29 -4 -5Q18 -26 43 -12Q17 -8 12 -2Q49 -2 57 16Q26 6 14 9L29 37Q8 31 0 6Q-10 45 -22 48Q-21 12 -12 5Q-39 17 -42 32','00526d',.54)
  })
}
function fleur(x,y,k=1,jaune=false){
  poser(x,y,k,()=>{
    const roses=jaune?['ffeb77','ffb324','ed4b23']:['ffb2b4','fa4d88','d01352']
    for(let j=0;j<5;j++){
      poser(0,0,1,()=>{
        forme('M0 3C-18 -6 -14 -22 -3 -22C12 -24 17 -4 0 3',v(-23,2,...roses))
        forme('M-1 -4Q-13 -23 -1 -19Q-7 -16 -1 -4',roses[0],.78)
      },1,j*1.257-.08)
    }
    ovale(0,0,6,6,'ffa716');ovale(0,-1,5,4,'ffed64');ovale(2,-2,2,1,'fff4bf')
  },.8*k)
}
function massif(x,y,k,jaune=false){
  poser(x,y,k,()=>{
    forme('M0 0Q-14 -14 -26 -7Q-24 -17 -14 -17L-34 -21Q-13 -38 -3 -12Q-6 -41 7 -35Q24 -35 10 -14Q27 -25 36 -9Q17 -11 0 0',v(-29,0,'35b973','006a50','164343'))
    forme('M-4 0Q-3 -14 -11 -17Q0 -13 3 -3Q12 -15 20 -13Q8 -9 7 0','67c64b',.49)
    fleur(0,-26,k>1?1.08:1,jaune)
  })
}
function feuilles(x,y,k=1){
  poser(x,y,k,()=>{
    for(const [d,a] of [[-1,-.12],[1,.08],[-.83,-.35],[.75,-.38]]){
      poser(0,0,d,()=>{
        forme('M-3 0Q22 -85 100 -68Q55 -73 39 -26Q31 -8 0 0',v(-70,0,'86dc80','137974','032a48'))
        forme('M-2 0Q27 -77 95 -69Q26 -65 -2 0',v(-69,0,'b2fa7a','218a67','006076'))
        forme('M-3 -2Q37 -59 63 -57Q44 -46 36 -20L0 0',v(-66,0,'10826f','092950'),.71)
      },Math.abs(d),a)
    }
  })
}
function corolle(){
  forme('M-5 49Q-3 33 -9 19L9 22L5 53Z',h(-6,8,'03454c','149569','003748'))
  for(let i=-2;i<=2;i++){
    poser(0,21,1,()=>{
      forme('M0 17C-34 -7 -28 -55 -8 -62C13 -72 40 -46 15 0',v(-63,10,'ff6c86','ff005c','be0750'))
      forme('M-23 -23Q-32 -62 1 -64Q31 -61 23 -21Q22 -58 2 -60Q-21 -56 -23 -23','ffbe6c')
      forme('M0 8Q0 -26 14 -36Q-12 -29 -11 -3','fb4d55')
    },1,i*.58)
  }
  ovale(0,10,27,10,'ffb814')
  for(let x=-18;x<=18;x+=6){
    const y=-18+Math.abs(x)*.74
    ligne(`M0 14Q${x*.4} -1 ${x} ${y}`,'ffdc40',3)
    ovale(x,y,3.8,4.7,v(y-4,y+3,'ffffa8','ffbd12'))
  }
  forme('M-54 9Q-41 0 -20 11Q-2 17 10 12Q26 6 42 17Q21 20 2 42Q-35 48 -54 9',v(10,44,'ffb849','ff3c56','d01757'))
  forme('M-22 16Q-2 3 24 11Q-4 24 -22 16','ffda31')
}
module.exports={agave,figuier,cierge,feuilles,palmier,refletPalmier,massif,bouton,corolle}
