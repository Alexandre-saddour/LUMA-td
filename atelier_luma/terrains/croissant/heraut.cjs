const {poser,forme,v,h,gradient,ligne,ovale,casque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {orbe}=require('./couronne.cjs')

// Le héraut a les pieds sur le quai. Les deux autres repères sont
// le col de sa veste et l'embouchure de la trompette, contre la visière.
function veste(){
  ovale(-3,0,45,7,'211671',.5)
  forme('M-16 -52Q-21 -23 -64 -24Q-51 -6 -27 -8L-11 -7L9 -46Z',v(-50,-6,'dc2355','b1145a','471066'))
  ligne('M-61 -24Q-48 -7 -28 -10','ffba37',2.4)
  for(const x of [-14,12]){
    ligne([[x,-22],[x,-8]],'eee6ff',16)
    ovale(x+3,-6,12,7,v(-13,2,'3035ca','160f6e'))
    ligne([[x-6,-13],[x+8,-13]],'febe1c',3)
  }
  forme('M-17 -54Q-25 -37 -20 -21Q6 -12 23 -21L17 -53Z',h(-23,23,'3748da','2052dc','172bae','3c1f96'))
  ligne('M-20 -24Q5 -17 22 -24','ffab0c',4)
  forme('M-19 -49Q0 -29 21 -49L15 -59H-17Z',v(-52,-36,'ffc118','ff4e3e','da1341'))
  ligne('M-19 -48Q0 -31 21 -48','ffde5f',2)
  orbe(7,-33,2.7)
  orbe(7,-26,2.7)
  ligne('M-15 -44Q-17 -12 12 -33','d1c9ff',18)
  ligne('M-15 -44Q-17 -17 12 -35','fffefa',12)
  orbe(-15,-45,10)
  orbe(12,-33,9.5)
}
function tete(){
  poser(1,-23,-1.15,casque,1.15)
  forme('M-29 -27C-31 -66 24 -71 30 -28Q15 -48 -29 -27Z',v(-62,-27,'6653e4','272a9b','472284'))
  ligne('M-29 -27Q10 -49 30 -28','ffa30a',5.5)
  ligne('M-28 -29Q10 -51 30 -30','ffeb75',2.2)
  orbe(-23,-19,8.7)
  forme('M-3 -48L4 -57L11 -48L4 -39Z','ffd127')
  forme('M0 -48L4 -54L8 -48L4 -42Z','22ffe2')
}
function aigrette(){
  forme('M0 0C-17 -39 -57 -23 -58 8Q-42 -2 -32 4L-21 -5L-20 1Q-12 -4 0 7Z',gradient(-36,-21,-32,7,'ffaea6','ff534a','ed1b52','a70d60'))
  ligne('M-52 -3Q-24 -22 -3 0','ffcb74',2.5)
  orbe(0,0,5)
}
function trompette(){
  // Un pavillon évasé à double paroi et une coulisse sous les pistons.
  ligne('M23 0C16 26 73 25 61 0','bc5013',7)
  ligne('M23 0C16 24 73 23 61 0','ffe162',4)
  for(const x of [30,39,48]){
    ligne([[x,-8],[x,13]],'ffc11b',4)
    ligne([[x-2,-8],[x+2,-8]],'fff397',3.3)
  }
  forme('M0 -3C44 -4 68 2 89 -25L89 24Q74 2 0 4Z',v(-17,15,'ffab27','ffe153','fff9b4','ffb013','c54a11'))
  ovale(89,0,12,25,h(78,101,'ffb412','ffffbd','ffbe21'))
  ovale(91,0,8.6,20.6,h(81,99,'9b3417','e0610e','ffb613'))
  ovale(92,-1,5,11,'852b18',.57)
  ovale(1,0,4,6,'ffe877')
  ovale(35,5,10,8.7,v(-5,12,'3945fa','121986'))
  ligne('M31 2L38 4','729eff',2.7)
}
function manche(){
  // L'avant-bras est orienté vers le gant par le script de l'escorte.
  ligne('M0 0L32 0','9097e3',16)
  ligne('M0 -2L32 -2','fff6ed',12)
  ligne('M25 -7V5','ffc62c',4)
}

const heraut=[
  ['Veste',[-70,-66,129,76],veste,[421,770,1]],
  ['Manche',[-13,-11,58,24],manche,[433,737,1]],
  ['Visiere',[-36,-67,76,82],tete,[421,721,1]],
  ['Plumet',[-65,-35,81,52],aigrette,[417,664,1]],
  ['Trompette',[-6,-32,116,65],trompette,[446,706,1]]
]
module.exports={heraut}
