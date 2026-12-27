const {poser,forme,ovale,v,h,ligne,lumiere,masque}=require('../bambous/pinceaux.cjs')
const bambous=require('../bambous/acces.cjs')

// Les deux motifs sont dessinés en coordonnées locales autour de leur pied.
function portail(){
  // Redresser le grand axe de la porte, tout en gardant les pierres de
  // l'assise horizontales et le pied du portail sur la fin du chemin.
  ovale(3,2,68,21,'163d2b',.62)
  poser(-8,1,-1.19,()=>poser(-177,-309,1,bambous.portail),1.16,.145)
  for(const [x,y,a] of [[-45,-7,.14],[38,-4,-.17],[2,5,-.05]]){
    poser(x,y,1,()=>{
      forme('M-21 -6L-14 -14Q1 -18 13 -15L21 -6L20 6Q12 16 -9 14L-21 7Z',v(-16,14,'f099b4','ba69b9','7849a6'))
      forme('M-20 -6Q-8 -22 13 -15L21 -6L5 0Q-16 -1 -20 -6Z',v(-16,0,'ffacb7','db75af'))
      forme('M4 0L21 -6L20 6Q17 12 3 14Z','9042a4',.71)
    },1,a)
  }
}
function fanion(){
  forme('M331 506L338 505L337 544L331 542Z',h(331,338,'6a547c','dda8ad','8f6183'))
  ligne('M335 507V539','ffd8bd',1.25,.78)
  ligne('M346 513V546','db598b',2.4)
  ligne('M346 514V537','fcb122',1.1)
  ovale(346,512,1.9,1.9,'fd9049')
  forme('M347 516C365 514 367 508 382 515Q394 522 404 517L393 530L403 541C380 551 363 534 347 540Z',h(347,403,'94ad12','bec60a','efcc02'))
  ligne('M359 532C358 523 369 515 383 529C379 539 365 542 359 532ZM356 533L389 527','ffffea',2.65)
  forme('M282 551Q304 525 350 550Q326 544 324 549Q303 541 282 551Z',h(289,334,'32c9c1','02abb3','009aa3'))
  forme('M293 537Q297 520 309 523Q325 523 325 537Q315 545 293 537Z',v(523,541,'00c9cf','009393'))
  ovale(309,537,16.3,5,'ffd3a9')
  ovale(309,534,16.2,5.6,'fff5ca')
  forme('M295 532Q298 519 313 522Q322 522 323 533Q315 540 295 532Z',v(522,536,'26e5df','018798'))
  for(const [x,y,r] of [[308.7,520.4,7.6],[334.6,502.9,8.9]]){
    ovale(x,y,r,r,v(y-r,y+r,'ffe30c','ffc309','ee8406'))
    forme(`M${x-6} ${y+4}q10 -1 13 -7q0 11 -13 7`,'f8a106')
    ovale(x-3,y-5,3.8,1.8,'fffcbb',.93)
  }
}
function serre(){
  // Évider le bord de l'ombre commune suivant le seuil. La couleur qui
  // apparaît dans l'ouverture vient de la piste ou de la pelouse dessous.
  masque('M-124 -154H-34V-119H127V53H-8L5 5Q-38 -1 -61 -3Q-85 0 -99 -9L-111 53H-124Z',()=>{
    poser(3,0,1.04,()=>poser(-1393,-659,1,()=>bambous.serre(false)),1.065)
  })
  poser(-317,-660,1,fanion)
  forme('M-71 -3Q-38 -1 4 5Q-11 13 -48 7Q-64 4 -71 -3Z','dc5539',.25)
  // Les petites feuilles de la serre reçoivent la même lumière que l'herbe.
  forme('M-51 -56Q-63 -87 -39 -64L-18 -53Q-20 -44 -36 -48Z',v(-76,-43,'398e19','a6b623','457b1b'))
  forme('M4 -37Q21 -83 33 -64L28 -55Q35 -54 27 -47Q14 -36 4 -37Z',v(-73,-41,'b7ca20','56911c','42751a'))
  for(const [x,y,a] of [[-48,-50,-.67],[-38,-51,-.42],[-21,-42,.6],[-9,-41,1],[9,-42,.23],[16,-43,.41]]){
    poser(x,y,1,()=>{
      forme('M0 0Q-16 -23 -2 -23Q11 -22 0 0Z',v(-23,0,'ffdf15','7ab515','457519'))
    },.82,a)
  }
  for(const [x,y] of [[-37,-71],[-10,-61],[17,-63],[11,-97],[-18,-102]])ovale(x,y,2,2,'ffed50')
  ligne('M-27 -85Q-11 -83 2 -63','ffec2c',1.8)
  lumiere(-2,-71,44,33,'ffbd0b',.42)
  forme('M-59 0C-59 -63 6 -59 5 7L-9 4Q-28 -29 -47 1Z',v(-49,2,'ffedc8','ffcd94','ffad72'))
  forme('M-51 0C-53 -49 -2 -47 -3 5L-11 5L-44 1Z',v(-39,1,'fff5ca','ffddaa'))
  forme('M-45 0C-47 -40 -9 -39 -10 3Z',v(-29,4,'ff9e04','ffbf02'))
  ligne('M-45 0C-47 -40 -9 -39 -10 3','ff8112',2)
  forme('M-56 0Q-18 1 4 6Q-2 9 -34 5Q-51 4 -56 0Z',v(0,8,'e26c46','ed8855'),.55)
  ligne('M-58 0Q-17 1 5 7','ffd692',1.65)
  for(const [x,y] of [[-62,-65],[68,-48],[64,-105]]){
    ovale(x,y,8,4,'0087a2')
    ovale(x,y-2,7.7,3.8,v(y-6,y+1,'40fae2','08b4c7'))
  }
}
module.exports={portail,serre}
