const {forme,ligne,v,h,gradient,ovale,lumiere,groupe,masque}=require('../../commun/pinceaux.cjs')
const {placer}=require('./vegetation.cjs')

function fenetre(x,y,w,b,porte=false){
  groupe(c=>{
    c.translate(x,y)
    c.scale(w/40,b/45)
    const p='M0 0V-21C0 -51 40 -51 40 -21V0Z'
    forme('M-3 3V-21C-3 -57 43 -57 43 -21V3Z',v(-45,5,'171479','392c83','765199'))
    forme(p,h(1,38,'ffbe25','fffd68','ffcc1a'))
    masque(p,()=>{
      ligne('M20 -45V0M-1 -21H40',porte?'ffba13':'ef7b32',porte?1.35:2.9)
      lumiere(17,-8,26,19,'ffef50',.49)
    })
    ligne('M2 -1H38','ff9231',1.45,.78)
  })
}
function dôme(){
  ovale(10,1,88,7,'3747b8',.64)
  forme('M-61 -59H63V-6Q23 3 -61 -2Z',h(-60,64,'d5c1de','fcebdc','ead4db','dabfe0'))
  forme('M-56 -57H48L54 -6Q16 3 -56 -2Z',v(-55,-5,'e9d8e6','fff0dd','eed9de'))
  forme('M-60 -58H64L63 -49Q5 -45 -60 -51Z',v(-57,-46,'a188b3','e5c4d2'),.82)
  fenetre(-57,-22,11,22)
  fenetre(-36,-20,26,26)
  fenetre(11,-1,33,48,true)
  lumiere(26,-2,49,12,'ffde56',.63)
  forme('M11 -1L44 -2 66 8Q28 11 -3 3Z',v(-1,11,'fff3b9','ffebda00'))
  forme('M-57 -66C-44 -110 39 -111 57 -66Z',h(-60,58,'28cffe','0157f6','001eba'))
  forme('M-34 -67C-25 -104 20 -105 40 -68Z',v(-97,-66,'0d80ff','003bec'))
  forme('M-60 -68L60 -68Q65 -68 65 -59L-61 -59Q-62 -66 -60 -68Z',v(-67,-59,'0b70fb','023ad4','1423ac'))
  ligne('M-55 -67H58',h(-55,58,'a1f0ff','379cff'),2,.94)
  ligne('M-38 -78Q-34 -84 -28 -86','a4f8ff',5.3,.83)
  ligne('M0 -100V-106','1538cd',5)
  ovale(0,-111,8.7,8.1,h(-8,8,'ffea15','ffcf07','fba604'))
  ovale(-3,-114,2.4,2.8,'ffffbf')
}
function banc(){
  ovale(4,-4,40,5,'3345b4')
  forme('M-29 -43H22L31 -9H-27Z','263694')
  for(const a of [-27,-18,20,28])ligne([[a,-20],[a+Math.sign(a)*.8,-1]],'171479',5.2)
  forme('M-33 -36L17 -37Q21 -37 22 -33L23 -21 -33 -18Z','182585')
  for(const [a,b,w,s] of [[-33,-42,54,8.2],[-32,-32,54,7.8],[-36,-22,63,7.1]]){
    groupe(c=>{
      c.translate(a,b)
      c.rotate(-.021)
      c.fillStyle='#192e9d'
      c.beginPath();c.roundRect(0,2,w,s,1.9);c.fill()
      c.fillStyle=v(0,s,'ffde52','ffcf32','ee9622')
      c.beginPath();c.roundRect(0,0,w,s,1.7);c.fill()
    })
  }
  ligne('M26 -22Q31 -24 32 -17','132989',3.65)
}

function pousse(){
  ligne('M0 0V-14','ffcf1d',4.6)
  forme('M0 -12C-8 -13 -18 -17 -19 -31Q-3 -33 0 -20Q4 -32 18 -31Q18 -16 0 -12Z',v(-32,-12,'fff893','ffda15'))
  forme('M-14 -26Q-8 -26 0 -15Z','ffffb4')
}

function semis(derniere=true){
  forme('M-182 18Q-135 4 -67 -14Q-41 -19 -15 -10C-4 -1 -26 9 -67 15C-128 24 -183 37 -197 29C-207 25 -197 20 -182 18Z',v(-10,26,'bd8073','965679','7c4a71'))
  for(const [x,y] of [[-161,19],[-121,11],[-85,4],[-52,-3]]){
    groupe(c=>{
      c.translate(x,y)
      ovale(3,0,16,3.8,'572d62',.79)
      if(derniere || x!==-52)pousse()
    })
  }
}

function ombre(){
  ovale(12,-2,39,7,'22369c')
  ovale(8,-1,22,6,'0d2584')
}

function buste(){
  forme('M15 -36L29 -43Q39 -46 41 -24L26 -12Z',h(21,40,'0535cf','005afa','072fc7'))
  forme('M-6 -37L16 -43Q32 -29 30 -9Q28 -3 8 -1L-2 -11Z',h(-6,29,'dbd2fb','fffef6','bbb1f0'))
  forme('M3 -13Q14 -10 23 -16L25 -8Q16 -3 9 -4Z','fff8fc')
  forme('M-10 -31Q10 -23 20 -42L26 -35Q14 -20 -6 -24Z','0a309f')
}

function manche(){
  forme('M-10 -21Q6 -21 10 -30L18 -23Q14 -11 -6 -13Z','faf9ff')
}

function pelle(){
  forme('M-11 -24Q-2 -22 -2 -12L-17 -12Q-20 -19 -11 -24Z',v(-22,-12,'194de3','001b9d'))
  ligne('M-18 -17L-36 -9','ffdc83',4.1)
  forme('M-21 -10Q-38 -1 -47 -2Q-40 -14 -28 -17Z',v(-16,-1,'f7feff','6dd5ed'))
  ligne('M-29 -15L-41 -6','f0ffff',1.9)
}

function casque(){
  ovale(-1,-55,27.7,28.5,h(-30,24,'fffdfb','fefdfc','dfd4fb'))
  forme('M-26 -45Q-17 -21 10 -35L18 -38Q-11 -13 -26 -45Z','bdc7fc')
  ovale(-6,-54,19.5,18.3,v(-72,-36,'112ec2','051489','020e74'))
  ovale(-5,-52,17.4,14.2,'031776')
  groupe(c=>{
    c.translate(-17,-60)
    c.rotate(.52)
    ovale(0,0,3.2,6,'faffff')
  })
  ligne('M-3 -39Q5 -42 8 -51','2143df',1.53)
}

function jardinier(){
  semis()
  ombre()
  buste()
  manche()
  pelle()
  casque()
}
module.exports={fenetre,dôme,banc,jardinier, potager:{semis,pousse,ombre,buste,manche,pelle,casque}}
