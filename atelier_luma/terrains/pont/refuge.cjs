const {poser,forme,ligne,v,h,lumiere,masque,ovale,bloc} = require('../../labo_etudes/glace/dessin/glace.cjs')
const {pin}=require('./bois.cjs')

function fenetre(x,y,k){
  poser(x,y,k,()=>{
    forme('M-16 -23Q0 -29 16 -23V4H-16Z','483163')
    forme('M-12 -20Q0 -24 12 -20V0H-12Z',v(-20,0,'ff852e','fff09d','ffffcc'))
    ligne('M0 -21V0M-12 -11H12','92414a',2.8)
    ligne('M-16 0H16','dab6aa',5)
    ligne('M-16 -1H16','fffbd4',2.4)
    lumiere(0,-11,42,37,'ff9964',.43)
    lumiere(0,-8,22,18,'ffdf4a',.26)
  })
}

function chalet() {
  // Pignon vers le fjord et long pan de toiture derrière.
  ovale(0,0,136,18,'3d72cc',.43)
  lumiere(0,-3,149,35,'295bbb',.8)
  forme('M-98 -12L-96 -64L-49 -101L90 -63V-2L3 10L-89 5Z',h(-98,86,'9e3853','7a3a50','3c2b54'))
  const mur='M-10 -69L93 -73L91 -2L-10 4Z'
  forme(mur,v(-63,-1,'452859','924052','632e54'))
  masque(mur,()=>{
    for(let i=1;i<=6;i++){
      const y=2-10*i
      ligne([[-18,y],[110,y-6]],'422348',3,.63)
      ligne([[-18,y+3],[110,y-3]],'ff7759',1,.4)
    }
  })
  fenetre(19,-15,.94)
  fenetre(63,-18,.9)
  for(const x of [-10,86]){
    ligne([[x,0],[x,-60]],'572753',9)
    ligne([[x-2,-3],[x-2,-58]],'b94c43',2)
  }
  const pignon='M-98 4L-98 -56L-53 -103L-5 -59L-7 6Z'
  forme(pignon,v(-92,6,'552657','bc5450','dc744d'))
  masque(pignon,()=>{
    for(let i=0;i<11;i++){
      const y=2-9*i
      ligne([[-99,y],[-4,y]],'7c2945',2.5,.57)
      ligne([[-99,y+2],[-4,y+2]],'ffc067',1.2,.43)
    }
    ligne('M-103 -45L-53 -92L0 -47','36284e',14,.74)
  })
  forme('M-71 4V-33Q-54 -49 -38 -33V5Z',v(-40,0,'512559','693353'))
  forme('M-65 4V-31Q-54 -41 -44 -31V4Z',v(-32,0,'ff973a','ffdd58','fff7b2'))
  ligne('M-56 -32V-15M-65 -24H-44','bf5244',2)
  ovale(-52,-60,12,12,'4a2955')
  ovale(-52,-60,8.5,8.5,'ffcd59')
  ligne('M-52 -68V-52M-60 -60H-44','99444d',2.3)
  lumiere(-53,-52,32,31,'ffa344',.51)
  forme('M-111 -49L-53 -113L47 -111L114 -62Q105 -43 -3 -46L-52 -98L-104 -41Z','48244e')
  forme('M-111 -49L-53 -113L47 -111L114 -62Q105 -46 -3 -52L-52 -105L-112 -42Z',h(-99,115,'f96340','aa243e','811b42','af2b47'))
  const toit='M-121 -50C-129 -66 -95 -74 -79 -105Q-67 -127 -46 -124C-8 -118 20 -129 56 -120C78 -119 81 -91 115 -77Q129 -69 116 -58Q108 -52 94 -56C77 -46 59 -63 44 -55Q30 -49 22 -55C-2 -49 -12 -61 -20 -73Q-51 -126 -66 -93C-79 -73 -81 -59 -105 -56Q-115 -47 -121 -50Z'
  forme(toit,v(-124,-50,'fff4de','cddcff','94bdf7','567cd5'))
  masque(toit,()=>{
    forme('M-57 -124Q-27 -118 14 -75Q59 -52 111 -70C80 -91 43 -64 28 -90Q14 -117 -2 -122Z',v(-127,-59,'ffe5e0','b3cdfa','77a9eb'))
    forme('M-131 -43Q-73 -92 -78 -64L-61 -92C-44 -129 -30 -79 8 -67Q-41 -119 -13 -117L72 -118L69 -138L-113 -127Z',h(-97,46,'fff3d4','ffe2c9','fff8eb'))
    ligne(toit,v(-119,-54,'fff9da','e3f2ff'),3)
  })
  forme('M42 -89L41 -139H67L66 -94Q59 -88 42 -89Z',h(41,67,'e65f4c','aa404b','54284d'))
  ligne('M42 -120H68M42 -108H68M56 -120V-109','572249',2.6,.68)
  forme('M35 -136V-127H71V-137Z','7b2851')
  forme('M34 -133C27 -150 72 -152 73 -138C76 -128 64 -132 60 -129Q52 -125 48 -132Z',v(-147,-130,'fff4da','c5e1ff','82b3fd'))
  for(let i=0;i<7;i++){
    const x=i*14+4,y=-49+Math.sin(i*.68)*4
    ovale(x,y,2.4,2.9,'fff2b0')
    lumiere(x,y,11,11,'ffc13f',.68)
  }
  lumiere(-53,-6,57,38,'ffbd4e',.76)
  forme('M-143 9Q-125 -15 -95 -7Q-88 -10 -72 -1Q-47 8 -27 1Q-9 -13 15 -7C56 2 82 -18 98 -11L126 3Q34 25 -90 20Z',v(-9,18,'ffeee4','dde7ff','c1ddff00'))
  forme('M-73 7L-46 -1L-14 3Q-42 6 -51 14L-99 18Z',v(0,16,'ffcc74','fff5cc00'))
}

function refuge(){
  pin(1378,218,81,106)
  pin(1452,211,96,112)
  pin(1634,248,104,144)
  pin(1692,268,76,105,true)
  poser(1535,231,.89,chalet)
  pin(1418,238,70,91,true)
  bloc(1620,239,.5)
  bloc(1639,244,.28)
}
module.exports={refuge}
