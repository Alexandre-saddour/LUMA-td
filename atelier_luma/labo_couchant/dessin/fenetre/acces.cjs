const {poser,forme,masque,ovale,v,h,ligne}=require('../bambous/pinceaux.cjs')
const bambous=require('../bambous/acces.cjs')
const {feuille}=require('./floraison.cjs')
function serre(){
  // Couper l'ombre du modèle droit au seuil incurvé avant de l'installer.
  masque('M-120 -174H-32V-119H15L15 -108L26 -104H119V29H0L-4 3Q-34 -3 -72 -4L-88 -10L-114 19Z',()=>{
    poser(-1393,-659,1,()=>bambous.serre(false))
  })
  // Le mât et le fanion sont plus hauts sur ce promontoire.
  ligne('M26 -151L26 -104','7a3d61',4.4)
  ligne('M25 -150L25 -106','e28c85',1.5)
  forme('M28 -148Q39 -157 56 -149Q65 -146 81 -149L75 -137L82 -127Q69 -117 53 -124Q40 -130 28 -124Z',h(28,82,'88ba09','b8d502','c5db09'))
  ligne('M42 -136C40 -148 63 -149 66 -138C63 -128 50 -125 42 -136L72 -140','fffde8',2.4)
  ligne('M-4 -141V-121','82486d',5)
  ovale(-4,-119,17,7.8,'ee9684')
  ovale(-4,-121,17,7.3,'fff7bd')
  forme('M-19 -123Q-19 -132 -4 -132Q11 -132 11 -123Q-4 -116 -19 -123Z',v(-132,-118,'41e4c7','008d8d','057db7'))
  forme('M-48 -57Q-43 -79 -34 -64L-18 -62L-9 -52Q12 -79 24 -61Q41 -78 32 -51L21 -37Q-4 -28 -44 -44Z',v(-74,-37,'68b61b','378312','638911'))
  forme('M-51 -61C-44 -63 -42 -60 -34 -54L-45 -48Z','80c820')
  for(const [x,y,a] of [[-32,-52,-.65],[-25,-52,-.95],[-14,-38,.38],[3,-41,1],[11,-41,.62],[16,-43,.41]]){
    feuille(x,y,20,7.3,a,1)
  }
  forme('M-19 -39Q-26 -57 -8 -57Q15 -63 24 -47Q4 -44 1 -36Z',v(-57,-36,'ffe000','eada06','68ad11'))
  forme('M-6 -44Q0 -61 14 -54L4 -48Z','fff578')
  forme('M-63 -4Q-62 -42 -33 -43Q-6 -38 -3 3Z',h(-61,-3,'ffb077','ffedb9','ffb277'))
  forme('M-54 -3Q-52 -34 -35 -33Q-14 -34 -11 1Z',v(-33,0,'ffdf7b','ffc979'))
  forme('M-48 -2Q-50 -32 -35 -31Q-18 -29 -19 1Z',v(-31,0,'ff8c03','ffb307','ffbf06'))
  ligne('M-48 -2Q-50 -32 -35 -31Q-18 -29 -19 1','ff9505',2)
  forme('M-67 -5Q-19 -6 -5 2Q-8 6 -29 2Q-42 -1 -67 -5Z','ff9cb0')
  ligne('M-52 -4Q-20 -3 -6 2','ffbd95',1.7,.54)
  for(const [x,y] of [[-61,-82],[53,-59]]) {
    ovale(x,y,8,4,'00709a')
    ovale(x,y-2,7.7,3.8,v(y-6,y+1,'40fae2','08b4c7'))
  }
  for(const [x,y] of [[-4,-145],[26,-151]]){
    if(x<0)ligne([[x,y],[x,-125]],'733b65',4)
    ovale(x,y,x>0?4:8,x>0?3.5:8,v(y-8,y+8,'ffea04','ffb600','e48105'))
    ovale(x-1,y-(x>0?1:4),x>0?1.9:3,1.9,'fff6bb')
  }
}
function portail(){
  ovale(-1,4,58,18,'a61a57',.38)
  masque('M-79 -128H81V-17L60 -8L-64 -8Z',()=>{
    poser(3,-1,1,()=>poser(-177,-309,1,bambous.portail))
  })
  function dalle(x,y,k,a){
    poser(x,y,k,()=>{
      forme('M-21 -7L-12 -14H12L20 -6L21 6L5 12L-17 9Z',h(-20,20,'c67cd5','9050be','763ab5'))
      forme('M-21 -7L-12 -14H11L20 -6L3 -1Z',v(-14,-1,'fd9bbf','b777de'))
      forme('M-20 -7L3 -1L4 12L-17 9Z',v(-7,12,'ab5cdb','713baf'))
    },k,a)
  }
  dalle(-30,-1,1,.28)
  dalle(30,-3,.96,.08)
  poser(13,-52,1,()=>{
    ovale(0,0,33,48,v(-48,49,'fffad6','ffba64','ffdf62'))
    ovale(0,0,31.8,46.6,v(-48,49,'ffa86e','ffbc4c','ffc156'))
    ovale(-1,0,24,39,v(-38,38,'fff8be','ffd585','ffef85'))
    ovale(-1,0,22.7,37.4,v(-37,37,'fb6782','f7337b','fa7967'))
    ovale(-1,0,19,32,v(-32,32,'ff6591','d71c6d','ed2970'))
    ligne('M-1 -2C5 -16 11 8 1 11C-12 15 -13 -14 -3 -19C17 -32 23 14 6 22Q-18 37 -17 -6Q-15 -36 2 -32Q16 -31 17 -16',v(-30,20,'ff9c97','ff7ba0','ff9379'),5.1)
    ligne('M-1 -2C5 -12 10 5 1 10Q-4 11 -7 5','ffc7aa',3.3)
    ligne('M-29 -2Q-29 -35 -10 -44M21 -11L31 -15M-16 -42L-12 -35M-20 1L-34 5','fff3ac',1.8)
  },1,.176)
  dalle(1,8,1.03,.16)
}
module.exports={portail,serre}
