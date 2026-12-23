const {forme,v,h,gradient,ligne,ovale,lumiere,groupe}=require('../../commun/pinceaux.cjs')
const {feuillage}=require('./fleurs.cjs')

// Les coordonnées sont locales à la base de chaque objet.
function lapin(){
  ovale(10,-6,61,15,'997320',.6)
  ovale(1,-5,53,10,'8a5123',.28)
  ovale(45,-11,9.5,9.2,gradient(42,-19,52,-7,'ffeeda','dfa9ac'))
  const dos='M-42 -15C-42 -37 -15 -56 17 -54C42 -53 57 -24 42 -8C30 5 -19 2 -42 -3Z'
  forme(dos,gradient(18,-45,35,-6,'fff5df','ffefd9','f0c4c0'))
  ligne('M-29 -40C-11 -56 29 -65 44 -36','fffdf3',1.45)
  forme('M-23 -2Q-8 -14 11 -9L32 -3Q9 0 -23 -2Z','edc5bd')
  forme('M-3 -7C-12 -20 4 -34 22 -29C56 -21 38 -3 16 -1H-10Q-13 -6 -3 -7Z','f5d1c3')
  forme('M8 -7C-7 -14 4 -33 25 -29C46 -25 42 -6 22 -2L-5 -2Q-9 -10 8 -7Z',v(-30,-2,'fff2dc','ffefd8','ffedd9'))
  ligne('M4 -18Q9 -37 32 -27','fffaf1',1.6,.59)
  forme('M-40 -46Q-22 -80 -4 -68L12 -52Q0 -41 -28 -34Z','eac4bd',.62)
  forme('M-40 -45C-38 -62 -15 -85 -8 -78Q1 -71 -23 -43Z','fff5e3')
  forme('M-34 -46Q-27 -65 -12 -72Q-9 -59 -27 -44Z',v(-72,-42,'ffc2ac','ff9298'))
  forme('M-26 -45C-17 -64 10 -77 15 -66C18 -57 1 -47 -20 -40Z','fff1db')
  ligne('M-24 -49Q-1 -76 12 -67','fffcf0',1.55)
  forme('M-21 -45Q-5 -63 7 -62Q9 -55 -19 -42Z',h(-23,6,'ffa49e','ff929b','ffc6b3'))
  forme('M-48 -9Q-67 -2 -51 1L-14 -1Q-9 -10 -24 -15Z','edbcb0')
  forme('M-30 -8C-41 -8 -46 1 -37 1Q-20 1 -14 -5L-9 -17Z','fff2e1')
  ovale(-35,-28,22,21,'f0d2c4')
  forme('M-59 -18Q-61 -36 -45 -45C-19 -58 -5 -29 -19 -16Q-24 -8 -43 -8Q-55 -8 -59 -18Z',gradient(-46,-44,-19,-13,'fff9e3','fff5e0','fff0df'))
  ligne('M-59 -24Q-56 -47 -38 -48','ffffff',1.36,.98)
  forme('M-58 -17Q-60 -11 -52 -11L-44 -12 -49 -17Z','ffe3d4')
  forme('M-42 -9Q-59 -4 -54 -1Q-47 1 -38 -3L-32 -9Z','ffe3d4')
  lumiere(-42,-15,6,3.8,'ffbcab',.82)
  ligne('M-42 -21Q-37 -16 -32 -22','242658',1.85)
  forme('M-53 -13L-50 -15 -49 -11Z','424068')
}
function etendoir(){
  forme('M-54 -9L4 -48 100 -13Q89 8 19 -1Z',gradient(16,-26,7,9,'28844b','419e5c00'),.52)
  feuillage(-58,-9,.45)
  ovale(-53,-8,19,6,'046d49',.58)
  ovale(67,1,16,5.1,'046d49',.49)
  ligne('M-66 -75Q11 -52 68 -68','8b4d25',3.3)
  ligne('M-64 -77Q10 -53 71 -69','ffce76',2.4)
  for(const [x,y] of [[-56,-7],[58,3]]){
    forme([[x-5,y],[x-5,y-78],[x+5,y-78],[x+6,y]],h(x-5,x+6,'a86525','be702a','894120','78351b'))
    ovale(x,y-78,5.4,2.1,'ffcd60')
    ovale(x-3,y-78,2.5,1.8,'fff191')
    ligne([[x-4,y-76],[x-4,y-67]],'ffc467',1.9)
  }
  forme('M-34 -63Q-14 -60 3 -61L2 -20Q-11 -17 -35 -25Z',v(-60,-20,'fff9ec','fff0df','fffaed'))
  ligne('M-34 -62Q-19 -58 2 -60','fffeef',2)
  forme('M13 -62L44 -65 45 -26Q31 -20 14 -25Z',v(-64,-22,'ffb6bd','ff8793','ff98a4'))
  ligne('M14 -62Q30 -61 44 -65','ffd2af',2.4)
  for(const [x,y] of [[-33,-64],[2,-61],[14,-63],[42,-65]])ovale(x,y,1.5,3.1,'fff1c5')
}
function arrosoir(){
  ovale(10,-4,34,8.4,'016250',.55)
  ligne('M-12 -42C-11 -63 20 -60 20 -41M20 -34C37 -53 46 -20 20 -14','063bb3',5.5)
  ligne('M-12 -42C-11 -64 20 -61 19 -41','024cf2',3.7)
  const corps='M-21 -40H21L22 -6Q4 6 -21 -4Z'
  forme(corps,h(-21,22,'0572ff','0057fb','0049ed','0122a1'))
  forme('M-20 -11Q2 -2 22 -13L22 -6Q2 4 -21 -5Z','082dad',.66)
  forme('M-21 -14L-36 -34 -31 -39 -16 -27Z',gradient(-28,-26,-20,-34,'0534ae','0757ed','68b1ff'))
  ovale(0,-39,22,4,'348bfb')
  ovale(-1,-39,14.4,3.2,'051d82')
  ligne('M-19 -40Q-11 -36 2 -36','72c4ff',1.62)
  groupe(c=>{
    c.translate(-35,-35)
    c.rotate(.52)
    ovale(2,1,8,10.8,'234cdc')
    ovale(0,0,6.6,10.1,'fffee7')
    for(const [x,y] of [[-2,-4],[2,-1],[-2,3],[2,5]])ovale(x,y,1.75,2.15,'2752ce')
  })
}
function ponton(){
  forme('M-84 -41L-65 -65 63 -38Q108 -28 101 -24L-1 0Z',v(-62,0,'001c9b','1846c6'),.76)
  // Les deux poteaux éloignés passent derrière les planches.
  function pieu(x,y,l){
    forme([[x-8,y],[x+8,y],[x+8,y+l-3],[x+1,y+l],[x-8,y+l-4]],h(x-8,x+8,'dd8133','e99746',[.49,'d0732f'],[.51,'a9562e'],'9e4827'))
    ovale(x,y,8.1,3.5,v(y-3.5,y+3.5,'fffaac','ffc24b'))
    ligne([[x-7,y+3],[x-7,y+12]],'fbb362',1.36)
  }
  pieu(-76,-91,54)
  pieu(-1,-107,40)
  forme('M-71 -76L0 -96 71 -64 71 -55 0 -32 -71 -70Z',v(-95,-31,'ffc253','dc7725','ac5327'))
  forme('M-72 -77L0 -97 72 -64 0 -41Z',gradient(-40,-83,-38,-53,'ffd861','ffbc52','ffd267'))
  for(let i=1;i<5;i++){
    const u=i/5
    ligne([[-72+u*72,-77+u*36],[u*72,-97+u*33]],'f07f30',1.6)
    ligne([[-72+u*72,-75.5+u*36],[u*72,-95.5+u*33]],'ffe57c',1.3)
  }
  pieu(73,-73,54)
  pieu(1,-52,52)
}
module.exports={lapin,etendoir,arrosoir,ponton}
