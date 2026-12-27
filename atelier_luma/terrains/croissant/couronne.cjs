// Les trois pierres ont leur propre sprite et leur propre lumière.
// Le diadème reprend les pétales de la fleur qui pousse dans les vasques.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
function orbe(x,y,r){
  ovale(x,y,r,r,gradient(x-r,y-r,x+r,y+r,'fffee3','ffce2b','ed7710'))
  ovale(x-r*.35,y-r*.38,r*.33,r*.29,'fffbd0')
}
function cristal(){
  forme('M-25 0L0 -39L26 0L0 39Z',h(-23,23,'ffe28b','fffbd7','ffbc13'))
  forme('M-21 -1L0 -33L21 -1L0 33Z',v(-28,33,'8afffd','00ceff','0065e7'))
  forme('M-21 -1L0 -33L-1 5Z',v(-33,4,'edffff','6cffff'))
  forme('M-21 -1L-1 5L0 33Z','0191b5')
  forme('M-1 5L21 -1L0 33Z',v(-4,33,'00f3d9','02a6c1','0756c3'))
  ligne('M0 -33L-1 5L21 -1M-1 5L-21 -1','e9ffff',1.8)
  ligne('M-12 -17L-3 -30','fffbd7',2.2)
}

function petale(x,y,k,angle,dos=false){
  poser(x,y,k,()=>{
    const s='M0 0C-35 -19 -45 -68 0 -107C40 -65 41 -24 0 0Z'
    const tons=dos?['fff2ff','edcafa','b494ef','6359d6']:['fffbef','ffebda','ffbcd5','c46ed4']
    forme(s,v(-106,0,...tons))
    masque(s,()=>{
      forme('M1 -110C-18 -62 12 -46 0 2Q57 -16 29 -94Z',v(-101,-9,'ffdff3','fff5f1','ecaadd'),.65)
      forme('M0 -99Q-22 -44 -7 -12Q-38 -52 0 -99Z','fff9e7',.38)
    })
    ligne('M-26 -34Q-37 -72 0 -107Q19 -88 24 -71','fffae7',2.3,.96)
  },k,angle)
}
function couronne(){
  poser(922,215,.94,()=>{
    ovale(0,4,125,14,'3c3899',.53)
    ovale(0,0,105,14,v(-12,10,'fff9da','edc4eb','9a82d9'))
    ovale(0,-6,89,13,h(-85,88,'f99573','fff2ae','ffc653','fcc573'))
    lumiere(0,-38,193,85,'c699ff',.63)
    for(const s of [-1,1])poser(0,0,s,()=>{
      petale(17,0,.98,.69,true)
      petale(37,-3,.89,1.17)
    },1)
    petale(0,-4,.95,0,true)
    // Monture bleu nuit, incrustée dans le croissant d'or.
    const coeur='M-121 -49Q-85 -95 -52 -51Q-20 -44 0 -99Q20 -44 52 -51Q85 -95 121 -49Q91 -8 0 -11Q-91 -8 -121 -49Z'
    forme(coeur,v(-100,-6,'2539a5','312785','583ca6','9562ca'))
    ligne(coeur,h(-110,110,'ffce57','fffce1','ffcd57','fff7b1','ffbf40'),3.1)
    const lune='M-141 -81C-101 8 101 8 141 -81C121 22 -121 22 -141 -81Z'
    forme(lune,h(-139,140,'fff7bd','ffac17','fff0a5','ffad09','fff1a7'))
    ligne('M-138 -76C-98 9 98 9 138 -76','fffddc',3)
    for(const s of [-1,1]){
      orbe(141*s,-81,5.5)
      orbe(45*s,-34,3.8)
    }
  },.81)
}
function perle(){
  for(const s of [-1,1]){
    petale(4*s,0,1.14,s*.68,true)
    petale(12*s,3,1.08,s*1.14)
  }
  petale(0,-1,1.18,0,true)
  for(const s of [-1,1])petale(0,4,1,s*.47)
  lumiere(0,-55,86,87,'fff79b',.89,.32)
  ovale(0,-53,33,33,v(-88,-23,'fffef2','fff5a2','ffb635'))
  ovale(0,-53,30,30,gradient(-16,-83,9,-21,'fffdf6','ffe673','ffba0a','fff994'))
  ovale(-10,-65,9.7,9.7,'ffffff')
  ovale(-18,-50,3.3,3.3,'fffbe2')
  for(const s of [-1,1]){
    petale(0,4,.83,s*1.11)
    petale(-8*s,8,.61,s*1.15)
  }
}
module.exports={orbe,cristal,couronne,perle}
