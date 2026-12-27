const {poser,forme,ligne,masque,ovale,lumiere,h,v,gradient}=require('../bambous/pinceaux.cjs')
const {feuille,ombelle,fleur,bleus,roses,lilas}=require('./hortensias.cjs')

// Feuille en trois quarts. Les terminaisons de la nervure médiane
// se perdent dans les dents, seules les dents du dessus reçoivent l'or.
const bord=`M-12 73Q20 9 44 11L43 14Q52 4 76 1L70 6Q90 -1 105 3L101 6
 Q122 1 133 7L129 9Q143 8 154 14L151 16Q169 17 179 25L175 27
 Q191 29 201 37L197 39Q211 43 226 54`
const corps=bord+`Q216 57 208 69L214 68Q209 77 194 83L199 84Q194 92 179 96
 L185 98Q176 107 158 111L165 113Q150 127 119 130L127 134Q57 151 -10 120Z`
function lame(x,y,k,b,a=0){
  poser(x,y,k,()=>{
    forme(corps,gradient(25,112,151,-4,'001d36','003956','005465','205a59'))
    masque(corps,()=>{
      forme('M-3 116Q65 10 227 53Q238 121 150 133L34 151Z',gradient(100,50,91,132,'06465a','003650','002841'))
      forme('M-7 121C54 61 133 42 204 45L226 53C162 55 130 40 77 67Q46 83 21 112Z','08253d')
      forme('M-11 110C39 52 135 23 212 49Q114 25 37 83L-8 128Z',h(0,200,'045873','035060','3f7d63'))
      for(const path of [
        'M22 83Q15 40 46 13Q26 46 32 75Z',
        'M46 63Q44 21 83 -2Q53 28 56 60Z',
        'M78 52Q92 16 132 6Q103 19 89 47Z',
        'M124 42Q142 19 174 23Q151 26 134 42Z',
        'M159 44Q176 34 204 40L189 33L175 35Z',
        'M113 46Q152 44 209 70C174 68 135 46 113 46Z',
        'M75 64Q127 67 179 89Q124 77 75 64Z',
        'M39 78C80 77 124 105 161 107C99 109 79 82 39 78Z',
        'M20 96Q64 98 105 132C70 117 53 102 20 96Z'
      ])forme(path,'001c33',.45)
      lumiere(224,51,96,81,'e1c74e',.49)
      lumiere(187,58,62,18,'a8b94f',.28)
      ligne(corps,h(77,226,'29485200','9a9b29','ffcf76'),4.7,.74)
    })
    ligne(bord,h(0,218,'4a5e2900','b3ae31','ffcf73','ffdd92'),2.35)
  },b,a)
}
function goutte(x,y,r,b,reflet){
  // L'axe de la feuille peut s'inverser, la pesanteur reste verticale.
  poser(x,y,r/20,()=>{
    ovale(1,4,22,17,'001327',.63)
    ovale(0,0,20,15,v(-15,15,'eae1ca','79d4db','258699','bbedff'))
    ovale(0,-1,18.3,12.7,v(-13,12,'225673','13687d','3b96a2','92e2e7'))
    forme('M-18 -1Q-8 -8 16 -8Q9 0 -18 3Z','255771',.48)
    forme('M-19 0Q-16 13 0 11Q12 11 19 2Q14 15 0 15Q-17 15 -19 0Z',v(3,14,'82e1ed','e1f4ff'))
    poser(0,0,reflet,()=>{
      ovale(10,-6,4.7,2.7,'ffffff')
      ovale(-9,-8,1.8,1.2,'fffdeb')
      ligne('M5 -12Q-10 -16 -18 -3','ffe4de',1.45,.88)
    },1)
  },b/15,-.23)
}
function cadre(){
  // Sous-bois et grappes coupées par les bords du cadre.
  forme('M0 532Q146 561 188 623L57 737L0 802ZM0 792Q140 735 230 850L511 904Q597 858 695 960H0ZM1390 900Q1466 767 1670 725V941L1390 941Z','032241')
  for(const [x,y,r,a,b,c,t] of [
    [10,539,54,.54,1,lilas,1],[43,520,45,.63,.77,lilas,1],[89,556,46,.25,.78,lilas,2],
    [147,572,38,.51,1,lilas,2],[182,597,30,.7,1,lilas,1],[102,895,83,.89,1,bleus,0]
  ])fleur(x,y,r,a,b,c,t)
  lame(-52,551,1.09,1.02,-.018)
  for(const a of [[125,882,132,88,3.8,1],[99,830,166,81,3.69,1],[260,916,168,62,1.85,1],[545,905,87,68,4.12,1],[1456,890,166,70,4.4,1]])feuille(...a)
  lame(250,811,1.16,1.18,.086)
  lame(1659,668,-1.26,1.19,-.097)
  forme('M1223 922Q1244 846 1342 842Q1436 830 1509 949Q1354 881 1223 922Z',v(852,942,'0b4e56','012239','000f31'))
  lame(1505,825,-1.06,.83,.078)
  forme('M1222 922C1245 868 1316 838 1364 870Q1318 845 1274 874Q1345 855 1451 929C1357 904 1331 898 1222 922Z',gradient(1254,859,1270,914,'00596d','002b40','011f34'))
  for(const [x,y,r,a,b,c,t] of [
    [131,917,71,.52,1,bleus,0],[105,737,58,.65,.92,bleus,3],[24,742,76,.56,.98,bleus,2],
    [269,891,65,.66,.97,roses,2],[83,827,72,.72,.95,bleus,2],[204,833,76,.35,.81,roses,3],
    [1653,709,65,.81,.93,bleus,2],[1645,871,81,.73,1,lilas,1],[1556,887,79,.48,.99,lilas,0],
    [1436,930,60,.93,.97,roses,1],[1589,803,79,-.29,.87,lilas,2],[1482,858,73,.95,.82,roses,3]
  ])fleur(x,y,r,a,b,c,t,-1)
  ombelle(639,874,1.58,bleus,1.02,1,.48)
  for(const a of [[87,583,16.9,13,1],[380,849,19.5,15,1],[437,878,8.7,7.2,-1],[1467,770,13.8,10.7,-1],[1329,841,24.5,12.2,-1]])goutte(...a)
}
module.exports={cadre}
