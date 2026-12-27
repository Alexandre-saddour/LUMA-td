// La ligne de mer continue derrière les deux portes. Les bancs du large
// recouvrent le pied des caps, puis s'ouvrent en direction du chenal.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {cerisier}=require('../jardin/flore.cjs')
const {nue}=require('../crateres/ciel.cjs')
const {voile}=require('../jardin/phare.cjs')
const horizon=192

function cumulus(x,y,k){
  poser(x,y,k,()=>{
    const s='M-284 4Q-273 -22 -246 -19Q-215 -78 -169 -23Q-153 -38 -129 -30Q-119 -83 -63 -73C-47 -135 68 -145 79 -103Q115 -103 115 -55Q148 -53 161 -21Q181 -40 210 -14Q236 -27 261 7Z'
    forme(s,gradient(-9,-113,23,-12,'fff4d8','ffdfc5','ffc7ca','f7b8d5'))
    masque(s,()=>{
      for(const [a,b,r] of [[-163,14,53],[-80,-14,48],[20,-42,72],[67,-17,64],[112,0,50],[184,18,40]]){
        ovale(a,b,r,.87*r,gradient(a-r*.39,b-r*.78,a+6,b+20,'fff4db','ffdbbe','ffc2c4','ffb1d000'))
      }
      forme('M-150 12Q-112 -27 -59 -8Q-21 -81 34 -37Q89 -71 112 -15Q146 -31 177 5Z',v(-52,12,'ffedd4','ffc9bf','f1b6d2'))
      forme('M-78 3Q-12 -50 53 -16Q112 -34 137 6Z',v(-26,6,'ffd7cb','f8c1d9','e9bbeb'))
    })
    ligne('M-129 -30Q-119 -83 -63 -73C-47 -135 68 -145 79 -103','fffae5',2,.91)
  })
}
function cap(x,y,k,sens){
  poser(x,y,k*sens,()=>{
    const bord='M-144 101Q-118 43 -89 46L-79 32L-48 21Q-38 2 4 5Q64 -12 95 -3L90 112Z'
    forme(bord,v(-1,103,'92b7ff','4d71eb','929efa','c5c6fc'))
    masque(bord,()=>{
      forme('M-77 109L-47 20L-8 9L-22 98ZM20 94L30 22L83 -8L65 86Z',v(16,87,'4970d2','546de0','6b87ee'))
      forme('M-26 83L3 6L20 3L-2 23ZM-103 91L-88 38L-60 29Z','cbdaff',.71)
      forme('M-132 57L-69 41L-35 16Q57 17 102 -4L87 -18H-109Z',h(-106,94,'fffb91','b3e773','57c697','4770b8'))
      forme('M-51 26L-4 9L54 0Q-25 8 -34 22L-41 35Z','fff89f')
    })
    cerisier(42,1,.21)
    cerisier(23,5,.13)
    ovale(34,3,32,3.8,'4168b4',.74)
  },k)
}

function mer(){
  forme('M-400 192H2330V1120H-400Z',v(horizon,1080,
    'b9c9ff',[.03,'83b8f9'],[.087,'1f9deb'],[.183,'0068c7'],[.36,'01cddd'],
    [.55,'0066b6'],[.63,'008cd3'],[.76,'00c9dd'],[.90,'09d8db'],'67e8ec'))
  lumiere(958,207,388,89,'fff6f1',.58)
  lumiere(952,929,529,236,'11f5f2',.43)
  // Les bandes s'allongent et s'espacent à mesure qu'on se rapproche.
  let etat=2824
  const hasard=()=>((etat=Math.imul(etat,1664525)+1013904223>>>0)/4294967296)
  for(let i=0;i<320;i++){
    const t=hasard(),y=horizon+3+898*t*t,x=-280+hasard()*2470
    const a=20+138*hasard(),b=(1+12*t)*(.31+hasard())
    const teinte=['0063b2','62ffff','1874c3','10f6fa','fffefa','0c98cf'][i%6]
    poser(x,y,a/100,()=>forme('M-97 1Q-77 -7 -28 -6L31 -9L99 -1L63 5Q-11 0 -29 7L-101 4Z',
      h(-100,100,teinte+'05',teinte,teinte+'19'),.12+.31*hasard()),b/7)
  }
  for(const [x,y,a,b] of [[903,224,70,2],[976,262,42,2],[931,305,16,2],[987,331,41,2],[989,346,26,2],[722,866,37,4],[943,866,33,3],[839,910,52,5],[1221,915,61,6],[1297,877,28,3],[669,989,84,7],[840,975,21,4],[482,916,29,3],[1117,992,80,5],[1048,965,17,4],[1210,984,39,4],[1324,929,14,2]]){
    ovale(x,y,a,b,h(x-a,x+a,'64f6ff','edffff','52ffff'),.78)
  }
  ligne('M592 192H1900','fffaef',1.8,.89)
}
function ciel(){
  forme('M-410 -40H2340V370H-410Z',v(0,200,'0045d4','0062e4','168afb','46b2ff','b0d7ff'))
  lumiere(946,176,533,217,'5eeaff',.28)
  for(const [x,y,k] of [[805,172,.58],[943,116,.38],[1042,141,.67],[1284,99,.51],[1788,99,1.66],[1916,123,1.21]]){
    poser(x,y,k,()=>forme('M-93 2L-64 -1Q-29 -9 3 -6L33 -7L93 1Q0 6 -93 2Z',h(-93,93,'a3dcff77','f6f5ff','deeaff77'),.58))
  }
  cumulus(731,horizon,.63)
  cumulus(1425,horizon,.29)
  cumulus(1194,horizon,1.01)
  cumulus(1942,horizon,1.14)
  mer()
  cap(1278,173,.83,-1)
  cap(1806,142,1.02,1)
  for(const a of [[-151,225,2],[473,220,1.37],[685,214,.81],[790,251,.44],[1179,240,.55,-1],
    [1390,240,1.02],[1647,251,1.08,-1],[1938,216,1.19],[2210,219,1.77,-1]])nue(...a)
  poser(1029,208,.88,voile)
  for(const [x,y,k] of [[860,144,1.01],[934,160,.68]]){
    poser(x,y,k,()=>{
      forme('M-41 -17Q-14 -21 1 -3Q9 -12 20 -7L27 -5H18Q9 6 -7 5L-16 5L-5 0Q-16 -13 -41 -17Z',v(-17,5,'ffffff','fffdfa','fff0ff'))
      forme('M18 -7L30 -5L18 -4Z','ffb030')
      ovale(14,-6,1.3,1.1,'274db7')
    })
  }
}
module.exports={ciel}
