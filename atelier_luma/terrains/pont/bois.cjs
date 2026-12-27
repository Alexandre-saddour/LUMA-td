const {poser,forme,ligne,v,h,lumiere,masque,ovale,gradient,etoile} = require('./glace.cjs')
const {sapin}=require('../../labo_etudes/glace/dessin/sapins.cjs')
const {bloc}=require('../../labo_etudes/glace/dessin/glace.cjs')

function pin(x,y,w,b,petit=false){
  const sens=x<960?-1:1
  lumiere(x+sens*w*.21,y,w*.77,w*.17,'1d55b2',.54)
  ovale(x,y,w*.38,w*.06,'284f9d',.54)
  poser(x,y,sens,()=>sapin(0,-b,w,b,petit))
}

function bosquet(){
  pin(230,671,108,148)
  pin(151,689,165,182)
  pin(277,711,83,103,true)
  pin(118,707,61,73,true)
  forme('M90 711Q117 699 161 711Q135 723 90 711Z',v(709,728,'e9f2ff','92c7fb'))
  forme('M143 699Q186 676 221 704Q174 716 143 699Z',h(147,221,'8dbbf7','d3e2ff','ffebd4'))
  bloc(226,719,.45)
  bloc(204,722,.23)
}
function foret(){
  for(const [x,y,w,b] of [[342,226,76,108],[264,253,71,97],[458,224,87,108]]){
    poser(x,y,w/100,()=>{
      forme('M-51 -6L-27 -43L-38 -41L-12 -80L-23 -73Q-4 -132 3 -129L31 -73L16 -80L42 -38L28 -46L51 -5Z',v(-127,0,'70b5f7','0865ba'))
      for(let j=0;j<3;j++)poser(0,-46*j-14,1-.21*j,()=>{
        forme('M-52 -7C-49 -21 -24 -34 -4 -66Q2 -72 8 -58Q53 -18 51 -13Q45 -10 28 -21Q27 -13 14 -25Q8 -40 -4 -29C-20 -9 -20 -10 -32 -19Q-54 -1 -52 -7Z',h(-49,48,'7ca6f5','b5d5fd','fff0dd'))
      })
    },b/129)
  }
  pin(470,236,98,115)
  pin(314,246,111,124)
  pin(401,238,122,130)
  pin(261,267,76,82,true)
  pin(482,250,57,72,true)
  forme('M247 267Q262 254 271 261C339 246 338 222 408 233Q468 255 521 242Q488 261 422 259Q392 278 331 262Q279 273 247 267Z',v(228,270,'ffefd8','d6e8ff','b6dafe00'))
  forme('M273 263C326 255 369 209 421 241C369 227 332 260 273 263Z','fff4ea')
  bloc(373,261,.55)
  bloc(398,262,.28)
}

function cristal(x,y,k,angle){
  poser(x,y,k,()=>{
    const s='M-14 -4L-15 -54L4 -86L17 -58L13 -12L5 -1Z'
    forme(s,v(-83,0,'ffd9e2','7de8ff','267fed','153eb3'))
    forme('M-15 -54L4 -86L-2 -48L-13 -6Z',v(-86,-4,'ffffff','84fdff','24a4eb'))
    forme('M-2 -48L4 -86L17 -58Z',h(-2,17,'fffddd','e5c4fb'))
    forme('M-2 -48L17 -58L13 -12L4 -3Z',v(-60,-2,'21beff','1053da','70efff'))
    forme('M-2 -48L6 -28L-14 -8Z','aaffff',.65)
    forme('M-13 -50L13 -12L16 -31Z','bbffff',.34)
    ligne('M-13 -54L4 -86L16 -58M-14 -55L-2 -48L17 -58','efffff',1.7)
    ligne('M-2 -48L-1 -24','eafffc',1.2)
  },k,angle)
}
function bouquet(x,y,k){
  poser(x,y,k,()=>{
    lumiere(4,-3,75,21,'216bcb',.85)
    cristal(16,0,.79,.55)
    cristal(-14,-3,.65,-.42)
    cristal(5,0,1.08,.12)
    cristal(19,1,.43,.83)
    cristal(-11,1,.43,-.07)
    forme('M-59 8Q-45 -16 -22 -12C-14 -21 16 -28 30 -9Q50 -13 55 6Z',v(-16,9,'fff6ec','dceaff','9cc8ff00'))
    ligne('M-52 0Q-43 -15 -20 -11Q2 -31 24 -14','fff9eb',2.4)
    etoile(2,-61,6)
    etoile(49,-37,4.2)
  })
}
function rochers(){
  bouquet(1692,561,.82)
  bloc(1738,553,.41)
  bloc(1748,564,.26)
  bloc(1651,569,.25)
}
function clairiere(){
  bloc(659,267,.91)
  bloc(607,267,.57)
  bouquet(639,257,.88)
  forme('M567 269C592 242 644 259 661 271C604 254 594 277 567 269Z',v(262,277,'fff0df','abcfff'))
}

module.exports={bosquet,foret,rochers,clairiere,pin,bouquet}
