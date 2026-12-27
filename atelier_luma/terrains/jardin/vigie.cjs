const {forme,ligne,v,h,gradient,ovale,lumiere,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {potager}=require('../../labo_nacre/dessin/habitat.cjs')
function conque(){
  for(let i=0;i<5;i++){
    poser(-12-i*5,-17+i*3,1-i*.1,()=>{
      ovale(0,0,7.2,11.3,gradient(-1,-10,2,9,'fff6da','fff9f9','ffbccd','ff6d9b'))
      ligne('M-6 -4Q0 -5 5 0','ffadbc',1.8)
    },1-i*.12,-.72)
  }
  ovale(-35,-5,4,3,'ffdde1')
  ovale(-35,-5,2,1.6,'dd6296')
  ovale(-12,-19,7,6,v(-25,-13,'0f70f6','002484'))
  ligne('M-16 -23L-11 -22','5ed9ff',1.6)
}
function nacre(){
  for(let i=0;i<7;i++){
    poser(0,0,1,()=>{
      ovale(0,-18,11,19,v(-38,-2,'fff9da','ffd5d1','ea8ca9'))
      ovale(0,-16,8,14,gradient(-6,-30,3,-4,'ffcada','fff0e2','ffe8dc'))
    },1,.39*(i-3))
  }
}
function perle(){
  ovale(5,4,68,14,'3e499e',.59)
  poser(0,-12,1.65,nacre)
  ovale(0,-16,48,13,'ee6fa5')
  ovale(0,-16,43,9,'c95180')
  poser(0,-9,1.43,nacre,-.56)
  ovale(0,-22,17.1,17.1,gradient(-7,-41,12,-10,'ffffff','fff5f5','ffc7ca','ac82c2'))
  ovale(-7,-32,4,4,'ffffff')
  lumiere(-4,-25,27,24,'fff9dd',.49)
}
function etoile(){
  ovale(0,2,38,12,'31489b',.63)
  for(let j=0;j<5;j++)poser(0,-4,1,()=>{
    forme('M-10 3Q-7 -26 -2 -32Q3 -41 7 -26L11 -2L0 6Z',h(-9,9,'ffb6c8','ff588a','de2e77'))
    ligne('M-3 -10L0 -29','ffcfe0',1.7)
  },.75,j*Math.PI*.4+.26)
  ovale(0,-7,4.2,3.8,'ffb1b8')
}
function seau(){
  ovale(0,4,32,5,'005394',.8)
  forme('M-22 -35H22L15 -1Q3 5 -16 0Z',h(-19,20,'ee8905','ffdf09','ffb600','df660b'))
  ovale(0,-36,23,7,'ffd00b')
  ovale(1,-36,18,4.5,'bf5c12')
  ligne('M-21 -31C-22 -63 15 -66 21 -34','ffd553',2.4)
  ligne('M-17 -39Q-3 -47 16 -40','fffca2',2)
  ligne('M-12 -29L-10 -4','ffef74',3)
}
function bottes(){
  for(const s of [-1,1])poser(13,0,s,()=>{
    ligne('M6 -11L13 10','8aa1ed',16)
    ligne('M6 -11L14 3','fefefa',15)
    ligne('M4 13L16 11',v(3,18,'0686fb','032eb4','051a86'),12)
    ligne('M7 10L11 10','51eafd',2)
  },1)
}
const pieds=[1427,867,1.15]
const articulations=[
  ['Coquille',[-52,-3],[-77,-27,48,34],()=>poser(-52,3,.59,nacre)],
  ['Buste',[14,-4],[-14,-47,59,50],potager.buste],
  ['Buste/Manche',[10,-23],[-14,-34,36,26],potager.manche],
  ['Buste/Manche/Main',[-11,-18],[-51,-36,54,42],conque],
  ['Buste/Casque',[2,-31],[-33,-88,65,66],()=>{
    potager.casque()
    ovale(24,-53,5,7,'ffb810')
    ovale(25,-55,3,4,'fff9ac')
  }]
]
function peche(){
  poser(1507,877,1.015,seau)
  ligne('M1474 882Q1492 896 1533 882','8affff',2.2)
  ligne('M1488 884Q1504 891 1526 883','ffffff',2.7)
  poser(...pieds,()=>{
    ovale(13,15,37,8,'005494',.71)
    forme('M-14 16C-31 31 54 28 44 14Q68 32 -7 33L-27 28Q-43 27 -14 16Z','cffefe',.45)
    bottes()
    ligne('M-16 12Q-10 21 9 18M12 17Q21 23 43 15','afffff',2.4)
  })
}
module.exports={nacre,perle,etoile,peche,pieds,articulations}
