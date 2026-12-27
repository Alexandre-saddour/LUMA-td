const {poser,forme,ligne,v,h,gradient,ovale,lumiere,masque}=require('./pinceaux.cjs')
const {lampes}=require('./plan.json')

// Chaque feuille part du même collet. L’axe vise la pointe et la courbure
// reste du côté de la lumière même quand la pousse s’ouvre vers la gauche.
function feuille(x,y,w,b,sombre=0,sens=1){
  b*=1.24
  w*=.84
  const k=Math.hypot(x,y)/100
  poser(0,0,k,()=>{
    const haut=`M0 0C18 ${-b-w*.53} 77 ${-b-w*.59} 100 0`
    const creux=`Q53 ${-b*1.52+w*.05} 0 0`
    const limbe=haut+`C69 ${-b*1.04+w*.33} 22 ${-b*.5+w*.46} 0 0`
    forme(limbe,h(0,99,...(sombre?['490a42','760a42','b00b4f']:['4c043c','a60841','ff1f4a'])))
    forme(haut+creux,h(0,100,...(sombre?['49093b','890947','ce0e48']:['7b0343','df0545','ff2749'])))
    masque(limbe,()=>{
      forme(`M0 0Q49 ${-b*1.58} 94 -1Q52 ${-b*1.4+w*.08} 7 2Z`,h(3,95,'4d003d','9b0035','b9034000'),.73)
    })
    ligne(haut,h(0,99,'84064100','ff4d6355','ff7948'),1.1,sombre?.32:.61)
  },k*sens,Math.atan2(y,x))
}
function touffe(x,y,k,feuilles,sens=1){
  poser(x,y,k*sens,()=>{
    const a=feuilles.map(f=>f[0])
    const min=Math.min(...a), max=Math.max(...a)
    lumiere((min+max)*.46,0,(max-min)*.57,12,'140c3a',.68,.37)
    for(const [u,t,w,b,d,dir] of feuilles)feuille(u,t,w,b,d,dir??Math.sign(u))
  },k)
}
function banniere(x,y,sens){
  poser(x,y,sens,()=>{
    ligne('M0 4V187','2e1243',9)
    ligne('M-3 5V183','741550',1.45)
    ligne('M0 10V177','2a1c59',3.3)
    const s='M4 13L52 26L53 118L30 98L5 123Z'
    forme(s,v(13,127,'a40042','e20043','c50457'))
    forme('M7 16Q32 24 52 27L52 42Q30 29 7 35Z','7b0645',.25)
    ligne(s,v(12,120,'ffe043','fd8c33','ff504b'),2.55)
    ligne('M7 16V168','ff8f14',3.5)
    ligne('M5 18V178','fb4333',2.45)
    const couronne='M16 48L24 54L30 42L36 54L43 49L40 67L19 67Z'
    lumiere(30,57,25,22,'ff5b14',.5)
    forme(couronne,v(42,67,'ffeb58','ffa21c'))
    ligne('M19 64H40','ff7c15',1.4)
    ligne('M-4 9H4','ff9c46',1.4)
    ovale(0,0,7.92,7.82,v(-8,8,'ffde3d','ff9606','e94c0b'))
    ovale(-2,-3,3.8,3.6,'ffbe0d')
    ovale(-4.2,-4,1.35,1.45,'fff7be')
    ligne('M1 -6Q7 -4 6 1','fff193',1.42)
  },1)
}
function lampe(){
  // Le crochet et les pétales appartiennent au même repère. Le halo
  // animé se cale sur le centre de la goutte, indépendamment du miroir.
  forme('M-103 40C-109 -12 -39 -64 -10 -35C-65 -43 -76 24 -71 47Z',h(-104,-11,'2a0a3b','610f40','2d073d'))
  ligne('M-83 43Q-80 -43 -17 -33','951140',2.5,.51)
  forme('M-18 -44Q11 -34 4 -14L-5 -14Q-9 -32 -23 -34Z',h(-18,6,'3b093c','b81932'))
  lumiere(0,0,62,53,'ff4909',.31)
  for(const s of [-1,1])poser(0,0,s,()=>{
    const p='M0 -16C26 -21 38 16 15 16Q-2 17 0 -16Z'
    forme(p,h(1,28,'f5570b','ff9111','ffbc07'))
    ligne('M14 -14C29 -7 33 11 18 15','ffda25',2.2,.9)
  },1)
  forme('M0 -15C16 -13 21 19 0 22C-20 21 -17 -9 0 -15Z',v(-16,22,'ff8c09','ffbf02','ffe116'))
  ligne('M-3 -13Q-18 0 -10 15M4 -13Q18 1 11 12','ffe92d',1.74)
  forme('M-10 -25Q-10 -11 4 -15Q10 -15 5 -25Z',v(-25,-14,'87123f','ff3820'))
  const tige='M-138 44C-131 -35 -70 -94 1 -62Q20 -52 14 -28C10 -20 1 -22 -5 -29C-47 -67 -109 -15 -122 38Z'
  forme(tige,v(-71,41,'8b0d46','370936','210a35'))
  forme('M-138 44C-131 -35 -70 -94 1 -62Q20 -52 14 -28C11 -17 7 -33 -7 -41C-57 -74 -112 -29 -138 44Z',v(-72,30,'bd1950','510a41','360838'))
  const bord='M-120 -14C-89 -90 -3 -83 10 -32'
  ligne(bord,h(-113,11,'c7174c','fb3652','fa4051'),8)
  ligne('M-120 -19C-78 -92 -1 -77 13 -34',h(-120,11,'e52d4a','ff7940','ffad27','ff7053'),3.6)
}
function halo(){
  lumiere(0,0,57,52,'ff6c08',.44,.2)
  lumiere(0,5,23,26,'ffd218',.37)
}
function jardin(){
  banniere(87.5,138,1)
  banniere(1588.5,140,-1)
  for(const [x,y,k] of lampes.slice(0,2))poser(x,y,x>800?-k:k,lampe,k)
  touffe(91,357,1,[[136,-35,31,20,1],[80,-108,35,20],[119,-72,35,23],[-71,-29,36,22],[-44,-61,38,12],[0,-60,31,9,0,1],[88,-25,44,28]])
  touffe(1553,367,1,[[-107,3,33,18,1],[-96,-29,37,19],[-92,-60,32,14,1],[114,-30,37,23],[88,-6,36,22,1],[38,-85,38,20],[68,-58,31,18],[-60,-67,36,9],[83,-6,44,26]],-1)
  touffe(417,516,1,[[-61,-22,35,20],[57,-51,32,24],[14,-58,30,15],[-24,-46,36,9],[77,-2,39,26]])
  touffe(34,564,1,[[-57,-44,31,19],[63,-17,35,24],[42,-61,35,13],[-26,-70,33,13],[-46,-24,36,14],[51,1,36,17]])
  touffe(167,804,1,[[-75,-41,36,18,1],[-30,-73,34,10],[64,-54,34,21],[82,-8,35,22]])
  touffe(1653,802,1,[[-48,-47,34,20],[-20,-58,35,16],[53,-70,39,10],[57,-23,34,19]])
  for(const [x,y,k] of lampes.slice(2))poser(x,y,x>800?-k:k,lampe,k)
  touffe(94,969,1.12,[[-75,-44,44,17,1],[229,-46,25,23,1],[168,-77,33,19],[125,-137,38,22],[-89,-135,40,23],[-109,-65,39,19,1],[130,-9,36,24,1]])
  touffe(1580,978,1,[[126,-63,46,19,1],[-196,-31,30,22,1],[-120,-116,39,17],[99,-137,36,18],[91,-58,38,16,1]])
}
module.exports={jardin,halo,touffe,lampe,feuille}
