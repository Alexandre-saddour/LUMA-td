const {poser,forme,ligne,v,h,gradient,masque,ovale,lumiere}=require('../bambous/pinceaux.cjs')

// La cloche pivote au niveau de son anneau supérieur. Le cordon ressort
// de la bouche à y=50 et traverse le papier à y=75.
function verre(or){
  const liseret=or?'ffe999':'b7fadb', reflet=or?'ffc93b':'87dfc6'
  const s='M-26 52C-47 41 -34 5 0 4C35 4 48 44 24 53C15 57 -19 57 -26 52Z'
  lumiere(0,33,45,33,or?'ffb84c':'9fffce',.28)
  ligne('M0 1V42',v(2,38,'98251a','ffd944','efa02b'),2.3)
  ovale(0,39,7,7.3,v(31,45,'fff975','fca004'))
  forme(s,v(5,54,...(or?['ffce70c9','ffb36b93','fca03fdc']:['51bcbae6','4acadba9','6bd9a7ef'])))
  masque(s,()=>{
    forme('M-38 47Q-31 6 -4 5L8 9Q-19 35 -27 29Q-34 40 -17 54Z',v(9,53,or?'ffe188':'a3dae3',liseret,reflet),.53)
    forme('M-26 32C-7 48 16 31 25 31Q36 41 16 57L-19 54Z',v(30,53,or?'ffca50':'c1f3bb','fff281'),.54)
    forme('M0 4Q28 4 31 37Q21 14 -5 7Z','fff9e6',.2)
    forme('M-25 16C-18 7 -8 12 -14 17Q-24 27 -26 22Q-27 20 -25 16Z','fff5cc')
    forme('M18 22L22 19Q28 20 21 25Z',or?'ffe998':'9ff7ed')
    ovale(0,39,6.9,6.5,v(32,45,or?'ffed7c':'e6f98f',or?'ffaa16':'c8cf4b'),.8)
    ligne(s,gradient(-21,9,24,52,'fff5be',liseret,reflet,liseret),5,.93)
  })
  ovale(-1,49,26.8,6.7,v(43,54,or?'fc9b31':'f3a342','ffdc69','ffda6d'))
  ligne('M-27 49C-26 40 22 40 25 49',or?'fff3a8':'cbffd1',2.45)
  ligne('M-27 49C-24 57 21 58 26 49',liseret,1.53)
  ligne('M-27 42C-34 18 -10 3 4 6','fff8d8',1.55,.65)
  ovale(0,0,6.6,4.6,h(-5,5,'ffd538','dd7213','ae2a0a'))
  ovale(-2,-2.1,2.4,1.54,'fff677')
  ovale(0,50,5.9,3.8,v(47,54,'ff760a','c6260c'))
  poser(0,50,1,()=>{
    forme('M-1 -2Q3 14 -4 28Q-2 32 1 29Q5 17 2 0Z','ba280b')
    ligne('M-1 2Q1 15 -4 28','ff8119',1.7)
    ovale(0,16,4.8,4.5,v(11,20,'fff33c','ec8511','ba250a'))
  },or?1:.73)
}
function etage(y,k){
  poser(0,y,k,()=>{
    forme('M-22 -33H22L23 -4Q-4 3 -23 -4Z',v(-32,-2,'ae4428','ff8f00','faa60e','de5d16'))
    forme('M-21 -23L-1 -19V-1L-22 -4Z','ea690c',.66)
    for(const sens of [-1,1]){
      poser(0,0,sens,()=>{
        forme('M4 -7L4 -17Q4 -19 6 -19L15 -21Q18 -21 18 -18L18 -9Q17 -7 13 -7L6 -6Z',v(-21,-6,'ffff9d','ffdb48','fffcab'))
        forme('M5 -17L15 -20Q17 -21 16 -9L15 -16L5 -12Z','fffad1',.84)
        ligne('M5 -8L6 -17L15 -19','fff1a7',1.25)
      },1)
    }
    forme('M-42 -38Q-23 -41 -15 -45H12L41 -38Q48 -25 0 -21Q-47 -23 -42 -38Z',h(-41,42,'bd8a8b','844a63','ce8583'))
    forme('M-42 -37L-9 -48L8 -49Q23 -41 41 -38Q48 -35 5 -29Q-44 -30 -42 -37Z',h(-41,41,'ffc09e','aa6e78','ffbe8e'))
    forme('M-36 -36L-14 -46L0 -47L-5 -31Z',v(-49,-29,'714470','97657e'))
    ligne('M-41 -37Q-43 -31 -1 -30L39 -36','ffdaa7',1.6,.89)
    forme('M-4 -29L1 -34L-1 -30L4 -23L-2 -23Z','ffb992',.64)
  },k)
}
function pagode(){
  ovale(0,-5,54,10,'163e35',.53)
  forme('M-40 -5L-36 -24Q-35 -31 31 -32L44 -8L2 0Z','313348')
  forme('M-40 -4L-36 -24L0 -20V0L-10 -2Q-17 -18 -27 -3Z',v(-26,-2,'a76779','584368','464067'))
  forme('M0 -21L40 -27L44 -8L30 -5Q22 -18 13 -1L0 0Z',v(-27,-3,'dd8c75','a26772','804b64'))
  forme('M-36 -25Q-31 -36 32 -35L40 -26L0 -20Z',v(-33,-20,'a7595e','ffc096'))
  etage(-23,1)
  etage(-58,.899)
  etage(-88,.847)
  forme('M-13 -136L-12 -144L0 -152L12 -145L14 -137Q4 -125 -13 -136Z',v(-149,-131,'ef9d88','755077','493766'))
  forme('M-13 -142L-1 -152Q3 -147 13 -143L-2 -138L-13 -139Z',v(-151,-138,'ffdab0','df928e'))
  ligne('M-13 -140L-11 -144L0 -151','ffdc95',1.6)
  for(const y of [-36,-69,-99])lumiere(0,y,48,20,'ffc125',.32)
}
function halo(){
  for(const y of [-31,0,34])lumiere(0,y,56,31,'ffad15',.35)
}
function papier(){
  const s='M-10 0C-14 17 -31 48 -55 61Q-32 58 -20 72C-2 51 9 22 10 0Z'
  forme(s,v(0,73,'ffda9d','ffdfa7','ffebb3'))
  masque(s,()=>{
    forme('M-9 0Q-12 42 -50 61Q-17 42 0 0Z','fff4c4',.24)
    ligne(s,'fff9da',3)
    lumiere(-4,1,6,6,'e5994f',.62)
  })
}
function fil(){
  forme('M-2 0H2V91H-2Z',h(-2,2,'a2240d','ff9300','750d0c'))
  ligne('M-.65 1V89','ffcb10',1.42)
}
module.exports={pagode,halo,verre,fil,papier}

// L'assise reste parallèle à la pente. Seul l'anneau est de face.
function portail(){
  const {portail:base}=require('../eventails/acces.cjs')
  base()
  poser(-9,-62,1,()=>{
    ovale(0,0,45,59,h(-44,40,'fff0bf','ffb462','f59947'))
    ovale(-3,1,40,56,h(-47,30,'ffac41','ffe989','ff9147'))
    ovale(-5,2,34,48,v(-43,50,'fffac1','ffecaf','ffc14c'))
    ovale(-5,2,31.8,45.4,v(-43,48,'ff717d','fb4269','ea2058'))
    ovale(-6,2,29,39,v(-38,32,'d40843','d62360','ed2856'))
    ligne('M-29 -17C-6 -57 27 -8 9 21C-8 51 -36 2 -12 -13C6 -23 10 14 -6 15Q-16 13 -11 2',v(-32,32,'ff9c81','ff6e94','ffac9f'),7)
    ligne('M-30 -17C-9 -52 18 -16 13 10Q11 31 -2 31','ffaca0',2.2)
    ligne('M-11 0C-18 17 -1 16 -1 8','ffc58b',3.3)
    ligne('M-42 4C-42 -61 14 -78 32 -33M-31 45Q-6 69 22 38','fff9c9',2.4)
    for(const [x,y] of [[-36,-32],[-43,-10],[3,-55],[29,29]])ovale(x,y,1.8,3.8,'fff7be')
  },1,.085)
}
module.exports.portail=portail
