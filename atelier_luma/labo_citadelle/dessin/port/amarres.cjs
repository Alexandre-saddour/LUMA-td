const {poser,forme,ligne,v,h,lumiere,ovale,Path2D}=require('../chaines/pinceaux.cjs')
const {bornes}=require('./plan.json')

function bittes(){
  ovale(5,-16,59,23,'180d44',.55)
  lumiere(0,-7,54,23,'180a3e',.87,.56)
  forme('M-42 -37L45 -39V-12C43 10 -41 10 -42 -10Z',h(-43,44,'ec4762','702353','46204b','291542','211138'))
  ligne('M-41 -39V-13Q-40 -4 -28 -3',v(-40,-4,'ffee80','f44b79'),2)
  ligne('M-37 -5Q-4 9 32 -2','160931',2.4,.74)
  forme('M-40 -33Q-35 -1 -26 -1L-14 3L-15 -28Z','ff6669',.096)
  for(const [x,y,a] of [[-41,-19,.57],[-25,-12,.89],[0,-9,1],[30,-12,.93],[45,-21,.37]]){
    poser(x,y,a,()=>{
      ovale(.9,1.3,6.1,6.8,'1c0c3e')
      ovale(0,0,5.1,5.6,v(-6,5,'ffd63e','ff9914','b33c0c','de5d0e'))
      ovale(-1,-2,2.4,1.38,'ffe558')
    },1)
  }
  ovale(1,-38,43,16.9,h(-42,45,'ffed66','ffc31d','ed7408','e86309'))
  ovale(1,-40,40,15,h(-39,44,'ffb81d','ff9c18','ce5407'))
  ligne('M-41 -37C-37 -19 27 -19 39 -33',h(-41,40,'fff0a0','ffda31','ffa508'),2)
  ovale(.4,-39,31.8,11.3,'4c1640')
  forme('M-24 -69H26V-39Q23 -29 1 -29Q-22 -29 -24 -37Z',h(-25,25,'91265a','482052','391c52','311744','1c1236'))
  forme('M-16 -57H-4V-30L-17 -32Z','a15a78',.16)
  ligne('M-23 -60V-35','f97b5c',2)
  ovale(.7,-58,26,12,'190d30',.56)
  forme('M-30 -71H33V-61C29 -44 -27 -45 -30 -60Z',h(-31,34,'f88c0b','f37207','c54a04','87340a','a63108'))
  ovale(1,-71.5,31.4,11.8,h(-31,32,'fff86c','ffdb3c','ffa711','fc7105'))
  ovale(2,-72,17.1,6.4,v(-78,-66,'cd4b04','e3730a','ffc50f'))
  ligne('M-30 -71C-31 -86 27 -86 31 -74M-30 -71Q-26 -57 12 -60','ffee86',1.8)
  ligne('M-17 -72C-13 -81 18 -80 20 -73','ffca24',2)
  ligne('M-29 -70V-61L-23 -56','ffda41',1.7)
}
function chaine(){
  ovale(201,766,10,10.6,'160c33')
  const anneau=new Path2D()
  anneau.ellipse(0,0,21,11.3,0,0,2*Math.PI)
  // Les maillons ouverts suivent progressivement le coude de la chaîne.
  for(const [x,y,r] of [[-4,917,-.02],[55,908,-.28],[104,883,-.53],[150,847,-.79],[182,802,-1.16]]){
    poser(x,y,1,()=>{
      ligne(anneau,'1a0c36',11.4)
      ligne(anneau,v(-17,16,'fa7c56','82204b','531348','321444','220d36'),9.2)
      ligne('M-21 -10C-14 -18 13 -20 20 -8',h(-20,21,'fe6442','ffbd51','ff7350'),2)
      ligne('M-16 8Q0 15 16 8','532054',2.1)
    },1,r)
  }
  for(const [x,y,r] of [[25,916,-.1],[80,896,-.44],[126,866,-.67],[167,824,-.97],[194,778,-1.03]]){
    poser(x,y,1,()=>{
      ligne('M-17 0H16','180b30',14)
      ligne('M-16 0H15',v(-6,7,'e25352','783059','381544','201036'),10.5)
      ligne('M-14 -3H16',h(-12,13,'8f2d50',x>150?'ff7351':'df5459','ffae56'),3,x>150?.99:.58)
    },1,r)
  }
}
function quais(){
  for(const [x,y,k] of bornes)poser(x,y,k,bittes)
  chaine()
}
module.exports={quais}
