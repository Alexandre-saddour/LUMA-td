// La lumière vient du haut à gauche. Les grandes feuilles au bord du cadre
// gardent un revers bleu pétrole, les nouvelles pousses vont jusqu'au citron.
const {forme,ligne,v,h,gradient,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const gammes=[
  ['14985b','006766','004867','032d56'],
  ['91d739','239a50','007569','025065'],
  ['f1ed2b','9bce09','34931a','007261'],
  ['0f9790','006470','00425a','002550']
]
function feuille(x,y,longueur,largeur,angle,i=1,sens=1){
  poser(x,y,largeur*sens/40,()=>{
    const [a,b,c,d]=gammes[i]
    const s='M0 0C-38 -19 -44 -78 -12 -107C7 -125 32 -126 38 -113C49 -93 20 -74 22 -52C20 -28 19 -13 0 0Z'
    forme(s,gradient(-17,-119,27,-4,a,b,c,d))
    masque(s,()=>{
      forme('M-3 3Q-7 -67 35 -117L98 -64L31 7Z',v(-118,0,b,c,d),.37)
      forme('M-27 -25Q-39 -110 37 -118Q-25 -108 -27 -25Z',a,.29)
      lumiere(-5,-100,33,32,'fffaa0',i===2?.35:.08)
    })
  },longueur/118,angle)
}
function buisson(x,y,k=1,sens=1,clair=1){
  poser(x,y,k*sens,()=>{
    lumiere(0,-6,77,18,'132b7b',.66,.47)
    forme('M-70 -6Q-75 -25 -48 -31Q-42 -71 -9 -52Q3 -77 27 -47Q56 -52 60 -27Q82 -26 71 -5Q23 3 -70 -6Z',v(-60,3,'068c78','006c71','163463'))
    for(const [a,b,r,t,l,i] of [[-21,-16,51,32,-1,1],[9,-19,52,39,.63,0],[22,-15,49,32,.92,1],[24,-9,41,23,1.3,0],[-9,-9,52,37,-.12,1],[-29,-8,35,29,-1.34,0],[2,-7,44,28,.76,0],[18,-6,39,23,1.19,3],[2,-2,36,32,-.35,0]]){
      feuille(a,b,r,t,l,i===1?clair:i,l<0?-1:1)
    }
  },k)
}
function palme(x,y,k=1,sens=1,proche=false){
  poser(x,y,k*sens,()=>{
    for(const [a,b,r,g,j] of [[-7,1,-1.36,88,0],[-9,0,-.75,124,1],[7,2,1.19,114,0],[5,4,.65,140,1],[3,4,-.14,132,2],[4,2,.29,116,1],[-5,4,-.63,86,0],[5,4,.9,114,2],[-7,2,-1.19,76,1]]){
      const s=r<0?-1:1
      poser(a,b,s*(proche?1.54:.9),()=>{
        const [l,m,t,z]=gammes[proche?(j===2?0:3):j]
        const f='M-13 0C-22 -51 1 -136 68 -109C37 -109 4 -81 14 -2Z'
        forme(f,gradient(25,-115,-12,-30,l,m,t,z))
        masque(f,()=>{
          forme('M-3 0Q9 -110 64 -110L89 6Z',v(-112,0,l,t,z),.46)
          ligne('M-14 -30Q7 -138 68 -109',l,4,.54)
        })
      },g/116,Math.abs(r)*s*.69)
    }
    ovale(0,0,9,3,'052957',.55)
  },k)
}
function fleur(x,y,k=1,rose=true,angle=0){
  poser(x,y,k,()=>{
    const t=rose?['ffc1d7','ff8dbc','f952a0','b13c7d']:['ffffef','fff0c1','ffc577','da7349']
    for(let i=0;i<5;i++){
      poser(0,0,1,()=>{
        ovale(1,-19,18.3,20,t[3],.47)
        ovale(0,-21,18,20.6,gradient(-11,-37,9,-2,t[0],t[1],t[2]))
        forme('M-14 -29C-11 -45 15 -38 14 -28C10 -34 -7 -28 -14 -29Z',t[0],.78)
        forme('M-7 -26Q4 -31 9 -15L6 -6L-5 -3Z',t[2],.32)
      },1,i*2*Math.PI/5)
    }
    ovale(0,0,10.6,11.1,v(-9,12,'fff29b','ffcd14','fc8012'))
    ovale(-3,-6,4.4,2.1,'fffcd7')
    lumiere(-4,-7,14,12,'fff6bf',.4)
  },.78*k,angle)
}
function bouquet(x,y,k,sens=1,rose=true){
  buisson(x,y,k,sens)
  fleur(x-19*k*sens,y-42*k,k*.63,rose,-.16)
  fleur(x+15*k*sens,y-30*k,k*.48,rose,.17)
  fleur(x+39*k*sens,y-16*k,k*.32,rose,-.3)
}
function cerisier(x,y,k){
  poser(x,y,k,()=>{
    const s='M-102 -55Q-124 -97 -72 -102Q-44 -148 -17 -128Q8 -160 46 -135Q85 -132 88 -99Q132 -60 90 -53Q37 -61 11 -52Q-63 -44 -102 -55Z'
    forme(s,gradient(-58,-147,18,-54,'ffebed','ffa2cf','ef549d','b5307a'))
    forme('M-11 0Q-3 -39 -37 -50Q-78 -57 -74 -90Q-60 -55 -27 -64Q-19 -73 -40 -88Q-25 -92 -8 -69Q-5 -95 13 -98Q4 -88 4 -62Q33 -68 26 -90Q43 -75 32 -64Q66 -77 62 -98Q84 -89 67 -67L94 -74Q81 -59 53 -55Q-2 -39 7 0Z',v(-81,0,'242355','591f52','271447'))
    for(const [a,b,r] of [[-78,-79,33],[-48,-101,38],[-21,-90,26],[14,-120,36],[37,-102,32],[68,-96,33],[92,-79,23]]){
      ovale(a,b,r,r*.75,v(b-r*.76,b+r*.88,'ffc8de','ff92c7','ff5497','b73480'))
      ovale(a-r*.31,b+2,r*.66,r*.44,v(b-r*.45,b+11,'ffa5d2','ff63a9'))
    }
  })
}
function arbre(){
  const s='M-205 386Q17 271 53 187Q43 95 -65 81L-5 24L61 131Q90 118 105 13L135 21Q118 135 83 165Q212 136 220 39L251 52Q250 98 220 134C308 139 310 51 324 0L349 0Q341 89 310 112Q405 88 434 -35L462 -35Q425 98 351 112Q535 117 582 8L635 17Q566 127 430 129C254 123 295 177 185 190Q128 202 74 298C59 355 63 373 125 391Q94 416 17 386Q-66 445 -202 445Z'
  forme(s,gradient(190,72,235,174,'231844','522453','26154b'))
  masque(s,()=>{
    forme('M-25 342Q80 171 184 176C321 152 275 113 430 127Q278 134 253 197Z','140f4a',.6)
    ligne('M-47 322Q100 154 173 156Q241 151 248 88M82 187Q41 110 110 70M300 140Q375 92 428 84','994264',9,.25)
  })
  buisson(-92,351,1.39)
  palme(-56,436,1.25,1)
  buisson(39,390,1.13,1,2)
  bouquet(-65,437,1.19,-1)
  buisson(43,432,.87)
  for(const [x,y,k] of [[-3,26,1.8],[127,28,1.3],[178,51,1.19],[266,33,1.03],[391,11,1.01],[461,-5,.93],[561,0,.98],[84,65,1.13],[295,54,.88],[363,23,.9],[495,54,.64],[235,104,.82],[173,63,.89]]){
    for(let j=0;j<7;j++){
      const a=j*.91+x*.1
      feuille(x,y,k*(j%2?54:87),k*52,a,j%3?3:0,j%2?-1:1)
    }
  }
  for(const [x,y,k,a] of [[107,29,1.32,.42],[216,116,1.12,-.17],[376,50,.99,.22],[505,32,.78,-.2],[569,74,.68,.39],[17,135,.91,-.33]])fleur(x,y,k,false,a)
}
module.exports={buisson,palme,bouquet,fleur,cerisier,arbre}
