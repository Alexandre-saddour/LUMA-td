const {poser,forme,ligne,v,h,ovale,lumiere,massif,galet,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {porche,lampadaire}=require('../../labo_trois_lunes/dessin/the.cjs')
const {lotus}=require('../../labo_observatoire/dessin/lotus.cjs')
const {bouquet,touffe,liane}=require('../../labo_nacre/dessin/vegetation.cjs')
const {palmes,feuille,bouton}=require('./jardins.cjs')
const {degres}=require('./galeries.cjs')

// Le héraut donne l'échelle de la paroi ouest. Le prolongement sombre
// au pied du balcon touche le lac, le seuil est en retrait de cinq marches.
function balcon(){
  const rebord='M-131 696Q45 645 155 692C246 713 346 693 410 727Q480 746 569 765C679 795 570 846 465 829Q378 810 255 838C70 883 -61 794 -131 696Z'
  const paroi='M-131 696Q308 617 559 770Q605 775 612 792L562 866Q487 945 336 953L-158 923Z'
  ovale(361,907,225,22,'5bedff')
  ovale(357,906,209,22,'06499c')
  ovale(540,923,78,3,'6be9f5')
  forme(paroi,h(11,582,'132983','3a3db0','3642bd','252299','484cd1','142290'))
  masque(paroi,()=>{
    forme('M148 972L334 780H424L289 953Z','1c2a8e')
    forme('M362 955L429 789H491L463 971Z',v(821,958,'596be3','284dbd'))
    forme('M453 957L543 811L612 762L523 942Z','2c3b9e')
    ligne(rebord,'747ffc',32)
    ligne(rebord,h(329,590,'aa94ea','cfb8ff','ffe0ef','96def7'),21)
  })
  forme(rebord,v(676,856,'4348ab','7173dd','c3b6ff','94a1fc'))
  masque(rebord,()=>{
    ligne(rebord,h(61,608,'9daafd','f7e3fd','a6e2fc','fff0ef'),7)
    lumiere(288,743,184,81,'ffe0d3',.69)
  })
  poser(210,702,.78,porche)
  degres(260,711,1.24,5.9,5)
  lumiere(269,715,81,35,'ffca3c',.48)
  poser(345,728,.75,lampadaire)
  galet(94,708,1.04,'bleu')
  galet(152,732,.74)
  massif(183,738,1.2,true)
  palmes(145,735,.61)
  bouquet(183,747,.92)
  touffe(217,739,.55,true)
  liane(117,553,.68)
  touffe(92,557,.98,true)
  palmes(592,794,.39)
  touffe(592,794,.8,true)
  galet(552,797,.62)
  bouquet(580,803,.76)
  liane(479,826,.72)
  poser(691,835,.52,lotus)
}

function cadreOuest(){
  forme('M-344 781C-47 730 110 878 308 917C464 931 459 1037 655 1103H-344Z',v(807,1092,'034576','021650'))
  galet(246,914,2.1,'bleu')
  galet(46,858,2.9)
  palmes(79,924,1.79,1,-1)
  palmes(327,968,1.46,0)
  bouton(323,919,.97,.56)
  bouton(314,924,1.15,.16)
  galet(437,957,1.36,'bleu')
  for(const [x,y,k] of [[-83,930,1.98],[64,1048,2.3],[260,1064,2.05],[409,1114,1.72],[576,1185,1.73]])palmes(x,y,k,2)
  bouton(160,925,1.17,-.28)
  bouton(173,930,.9,.16)
  feuille(160,973,-.84,.85,-.21,2)
}
function cadreEst(){
  forme('M2250 631C1972 706 1948 807 1754 903Q1583 967 1338 1111H2250Z',v(754,1103,'043569','01164a'))
  galet(1922,712,2.76,'bleu')
  galet(1857,793,1.26)
  palmes(1935,781,1.18,0)
  galet(1778,870,1.61,'bleu')
  palmes(1831,885,1.03,1)
  bouton(1802,854,1.17,-.3)
  bouton(1835,874,1.4,.48)
  for(const [x,y,k] of [[2012,768,1.62],[1889,1001,2.18],[1691,1047,1.89],[1552,1138,2.17],[1380,1177,1.88]])
    palmes(x,y,k,2,-1)
  palmes(1678,973,1.07,0,-1)
  bouton(1669,947,.83,-.48)
  bouton(1691,946,1.07,.21)
  feuille(1736,1033,-1.7,1.1,-.38,2)
}
module.exports={balcon,cadreOuest,cadreEst}
