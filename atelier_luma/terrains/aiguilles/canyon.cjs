const {poser,forme,ligne,masque,v,h,lumiere,roche}=require('../../labo_desert/dessin/gres.cjs')
const {agave,figuier,cierge}=require('../../labo_desert/dessin/oasis.cjs')
const {ombre,corps,aile,rectrices,serres}=require('./faucon.cjs')
const {embleme,joyau}=require('./embleme.cjs')
const {huppe,tete,yeux,paupieres}=require('./plumes.cjs')

// Chaque découpe conserve son point d'appui, même en animation.
const pieces=[]
function ajouter(nom,x,y,cadre,dessin,amplitude=0){
  pieces.push({nom,position:[x,y],cadre,dessin,amplitude})
}
// Les soleils de pierre ne tournent pas avec les nuages. Leurs faces
// restent orientées vers la lumière au cours de leur oscillation.
function eclat(x,y,k){
  ajouter('Roc'+x,x,y,[-50,-42,100,103],()=>poser(0,0,k,()=>{
    const s='M-38 -3Q-38 -14 -16 -22Q-3 -22 5 -19Q30 -22 36 -11Q42 -1 32 11Q12 24 6 39Q-2 47 -16 38Q-23 23 -34 17Z'
    forme(s,v(-10,43,'fd722c','d8363a','9e2154','751b55'))
    masque(s,()=>{
      forme('M-42 -10L-6 2Q-22 8 -14 46L-40 24Z',h(-36,-12,'ffae33','fe582c','cb2b40'))
      forme('M-4 0Q15 16 8 52L37 29L44 -9Z',v(0,44,'ad1842','761146'))
      forme('M-35 22C-9 13 -7 33 33 3Q13 24 -13 26Z',h(-32,21,'ffc645','f44232'))
      forme('M-46 -28H43L38 -7Q21 10 -12 3L-41 0Z',v(-19,5,'ffe977','ffce39','ff8727'))
      forme('M-38 0Q-25 -5 -14 -4L14 -9L41 -10L37 -30H-41Z',v(-22,0,'fffba0','ffdd49','ffb334'))
      ligne('M-36 0Q-35 -20 -10 -21L7 -18','fffa9a',3)
    })
    lumiere(-4,-10,44,21,'ffe76b',.48)
  }),10)
}
for(const p of [[441,775,.42],[455,815,.21],[610,835,.22],[1320,784,.33],[1290,835,.19],[1543,769,.53],[1795,715,.4],[1814,654,.18]])eclat(...p)

ajouter('CactusOuest',403,269,[-116,-124,223,142],()=>{
  roche(-72,0,.52)
  agave(-57,-2,.45)
  figuier(-26,-6,.94,2)
  figuier(18,-3,.97,1)
  roche(54,-3,.51)
  roche(69,-6,.28)
})
ajouter('Herbes',650,236,[-73,-67,140,85],()=>{
  agave(0,0,.7,true)
  roche(-37,0,.33)
})
ajouter('Sentinelle',164,396,[-70,-136,145,151],()=>{
  cierge(-3,-8,.76)
  figuier(-21,-2,.54,3)
  roche(31,2,.41)
  roche(16,3,.26)
})
ajouter('Agaves',713,450,[-76,-70,144,88],()=>{
  roche(-32,1,.5)
  roche(-39,4,.27)
  agave(0,0,.62)
  roche(34,-1,.27)
})
ajouter('Floraison',606,557,[-74,-78,141,94],()=>{
  figuier(23,1,.69,3)
  figuier(-14,-3,.48,2)
  roche(-37,1,.43)
})
ajouter('Epine',1228,439,[-70,-68,148,82],()=>{
  figuier(9,-1,.64,2)
  roche(35,1,.34)
  roche(49,4,.22)
})
ajouter('Coeur',1285,509,[-86,-67,163,82],()=>{
  roche(-39,1,.46)
  agave(1,-2,.49)
  agave(30,2,.27,true)
})
ajouter('Corniche',1526,250,[-120,-143,230,161],()=>{
  roche(-79,1,.63)
  agave(-54,-3,.5,true)
  cierge(-9,-7,.81)
  figuier(37,-1,.87,0)
  roche(75,3,.46)
})
ajouter('BordDuVent',1773,420,[-117,-89,212,105],()=>{
  roche(36,-10,.40)
  roche(44,-5,.23)
  agave(0,-2,.74)
})
ajouter('Soleils',1590,613,[-81,-63,180,77],()=>{
  roche(46,-6,.55)
  agave(19,-4,.59,true)
  roche(-8,0,.31)
})
ajouter('Perchoir',204,688,[-74,-61,195,77],()=>{
  roche(71,-2,.54)
  roche(90,1,.28)
  agave(73,-6,.57)
  ombre()
})
ajouter('Queue',184,647,[-152,-23,196,180],rectrices,7)
ajouter('Serres',204,688,[-44,-23,88,36],serres)
ajouter('Corps',204,688,[-70,-105,142,107],corps,3)
ajouter('Aile',177,615,[-88,-28,130,101],aile,5)
ajouter('Huppe',210,545,[-109,-95,152,105],huppe,8)
ajouter('Tete',212,575,[-94,-69,171,140],tete,4)
ajouter('Yeux',212,575,[-37,-27,107,54],yeux,4)

ajouter('Paupieres',212,575,[-37,-27,107,54],paupieres,4)
ajouter('Embleme',960,843,[-150,-62,300,116],embleme)
ajouter('Joyau',960,843,[-60,-61,120,112],joyau)
module.exports={pieces}
