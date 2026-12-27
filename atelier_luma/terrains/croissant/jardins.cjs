const {poser,forme,ligne,v,gradient,masque,ovale,lumiere,massif,galet}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {touffe,liane}=require('../../labo_nacre/dessin/vegetation.cjs')
const {perle}=require('./couronne.cjs')
const {lotus}=require('../../labo_observatoire/dessin/lotus.cjs')

function feuille(x,y,w,b,a,plan=0){
  poser(x,y,w,()=>{
    const s='M0 0C-12 -66 43 -134 117 -92Q54 -93 0 0Z'
    const tons=[['82f2c3','10bbac','006395','023882'],['28cdbe','0d869d','004581','07215b'],
      ['0b7691','004773','032158','010e43']][plan]
    forme(s,gradient(56,-103,26,-8,...tons))
    masque(s,()=>{
      forme('M-3 3Q40 -103 120 -92Q27 -141 -3 3Z',v(-110,4,plan?'98ede6':'fffed7','70effb00'),plan===2?.1:.34)
      forme('M-4 0Q35 -43 34 -112L-12 -113Z',v(-104,0,'06439700','00225b'),.28)
    })
  },b,a)
}
function palmes(x,y,k,plan=0,sens=1){
  poser(x,y,sens*k,()=>{
    feuille(-4,0,-.96,.79,-.08,plan)
    feuille(0,0,.68,1.03,-.33,plan)
    feuille(2,0,1.05,.87,.27,plan)
    feuille(0,0,-.73,.63,-.52,Math.min(2,plan+1))
  },k)
}

function bouton(x,y,k,a){
  poser(x,y,k,()=>{
    ligne('M0 0Q6 -29 0 -66',v(-62,0,'e7f587','0c9d87','005893'),5)
    ovale(0,-66,12.5,17.2,gradient(-8,-79,7,-53,'fffde9','fff8d2','ffce98'))
    forme('M0 -83Q-6 -68 0 -52Q-21 -69 0 -83Z','fffefe')
    lumiere(0,-66,32,31,'feff8f',.28)
  },k,a)
}

// Le pétale du fond se détache du flanc bleu, juste sous le dernier lacet.
function fleurDeLune(){
  ovale(1694,697,85,8,'057aaa',.48)
  ovale(1691,696,61,6,'6ff5e9')
  ovale(1689,695,42,5,'0599b1')
  ligne('M1690 695Q1686 667 1657 641','0c9282',17)
  ligne('M1687 694Q1681 668 1665 653','47ccb9',8)
  feuille(1691,695,1,1,.05)
  feuille(1690,695,-1.05,.65,.1)
  feuille(1690,695,.89,.73,.44)
  lumiere(1711,635,132,94,'ffbb71',.23)
  poser(1707,678,.88,perle)
  for(const [x,y,a] of [[1695,704,19],[1680,711,37],[1697,720,22],[1685,727,10]])
    ovale(x,y,a,2.7,'ffffab',.82)
}
function nenuphar(x,y,k){
  poser(x,y,k,()=>{
    ovale(0,4,43,15,'036092',.6)
    const s='M-42 -1Q-34 -21 19 -12C55 -7 44 14 7 14L-5 5L-9 14Q-41 13 -42 -1Z'
    forme(s,v(-14,17,'e0fd62','ade636','41b52a'))
    ligne('M-38 0Q-32 -11 -4 -10','f3ff88',2.2)
  })
}
function jardins(){
  // Le haut de la berge reste libre devant les pieds des socles.
  return [
    ['Ruisseau',[647,398,188,207],()=>{
      touffe(768,441,.36,true)
      galet(780,446,.27)
      poser(753,557,.30,lotus)
      nenuphar(804,573,.39)
      galet(678,575,.34,'bleu')
      touffe(689,582,.36,true)
    }],
    ['Source',[1008,234,154,186],()=>{
      massif(1069,265,.52,true)
      galet(1043,276,.48)
      touffe(1075,272,.55,true)
      poser(1090,404,.23,lotus)
      nenuphar(1135,374,.35)
    }],
    ['Etang',[277,433,161,91],()=>{
      nenuphar(399,487,.43)
      poser(342,489,.37,lotus)
    }],
    ['Paroi',[1461,451,124,70],()=>{
      galet(1500,492,.48,'bleu')
      palmes(1512,494,.22)
      touffe(1541,494,.44,true)
      galet(1559,495,.31)
    }],
    ['Surplomb',[1270,510,113,80],()=>{
      touffe(1340,533,.4,true)
      liane(1339,535,.31)
    }],
    ['Jardin',[486,311,86,80],()=>{
      galet(538,339,.44)
      touffe(524,349,.48,true)
      feuille(510,349,.25,.3,.2)
      liane(505,351,.23)
    }],
    ['Feuilles',[1692,431,244,167],()=>{
      galet(1835,518,.65,'bleu')
      palmes(1850,517,.5)
      massif(1751,514,.59,true)
      liane(1762,516,.41)
    }],
    ['Corniche',[516,636,121,117],()=>{
      massif(556,672,.51,true)
      galet(584,689,.42)
      liane(602,686,.42)
    }],
    ['Berge',[1086,728,184,114],()=>{
      touffe(1191,767,.47,true)
      liane(1187,764,.5)
      massif(1229,771,.53,true)
    }],
    ['Lotus',[1558,532,286,207],fleurDeLune],
    ['Bassin',[1367,685,344,158],()=>{
      nenuphar(1553,705,.59)
      nenuphar(1416,778,.81)
      poser(1644,806,.55,lotus)
      nenuphar(1537,816,.51)
    }]
  ]
}
module.exports={feuille,palmes,bouton,jardins}
