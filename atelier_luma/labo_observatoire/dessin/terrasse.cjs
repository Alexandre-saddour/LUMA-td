const {forme,ligne,v,h,gradient,ovale,lumiere,patine,groupe,masque}=require('../../commun/pinceaux.cjs')
const {banc}=require('../../labo_nacre/dessin/habitat.cjs')

function marches(){
  forme('M267 216L325 164L396 159L380 211L321 228Z',h(282,383,'4770ef','2141ba'))
  for(let i=0;i<6;i++)groupe(c=>{
    c.translate(269+12.1*i,208.3-10.95*i)
    forme('M0 0L10 -5L64 4L50 12V20L0 9Z',h(0,51,'ddc8ed','cfb8e4'))
    forme('M50 12L64 4V12L50 20Z','848be1')
    forme('M0 0L12 -5L63 4L50 11Z',v(-2,10,'ffede2','fff5eb'))
    ligne('M0 1L0 8L49 19','fffaed',1.25,.56)
  })
}
function plateforme(){
  forme('M277 215L383 154L627 144C718 160 744 188 658 198H476Q399 197 372 222L320 229Z','2c56cc',.72)
  forme('M323 160L387 138L680 153L687 177C674 204 425 198 382 211L324 185Z',h(318,685,'3448c9','586edc','526de3','4257d0'))
  forme('M381 174L419 178L399 205L381 211Z','203eb9',.64)
  forme('M324 161C298 125 691 122 684 161L684 166C668 188 333 187 324 167Z',v(142,184,'cfb8e3','efd4da','c2aedd'))
  ovale(504,156,179.6,22.7,h(324,684,'fff0e4','fcedd8','d3c5fc'))
  ovale(501,156,162,16.9,h(350,660,'efd4dd','ffe2cf','d7cafa'))
  lumiere(450,154,100,24,'fff3d3',.78)
  ligne('M326 159Q366 182 570 177Q641 175 675 165','fff9e8',2.2,.7)
  marches()
}
function balustre(x,y,k){
  groupe(c=>{
    c.translate(x,y)
    c.scale(k,k)
    forme('M-3.5 -4L6 -7L23 -4L1 0L-4 -1Z','464dc7',.38)
    forme('M-5 0L-5 -26Q0 -32 5 -26V-1Z',h(-5,5,'ecdafb','fff8fc','fff9ec','dfc5e0','b3a5dc'))
    ovale(0,-26,5.25,2.4,'fffdfa')
    ovale(1,-25,2.8,1.51,'ffedea')
  })
}
function grille(avant){
  const rail=avant?'M360 143Q401 156 492 156Q606 158 667 141':'M358 135C399 122 608 117 666 131L666 144'
  ligne(rail,'7376d8',7,.39)
  ligne(rail,v(120,156,'fff4f4','ffe2e0','fffbed'),4.1)
  for(const [x,y,k] of (avant?[[360,155,1],[383,171,.94],[438,174,.99],[478,176,.96],[537,176,1],[640,169,.89],[666,158,1]]:[[380,149,.77],[551,141,.9],[630,143,.82],[665,149,.96]]))balustre(x,y,k)
}
function coupole(){
  ovale(484,150,81,10,'6569cc',.43)
  const tour='M397 89H525V149Q466 157 397 150Z'
  forme(tour,h(397,525,'fff9e7','f8e6e3','ffe5c8','eed1da','c2afdc'))
  masque(tour,()=>{
    forme('M398 97L524 96L531 104Q467 112 394 104Z','af98d2',.6)
    forme('M400 135L435 135L423 156H395Z','e6bfd5',.41)
    ligne('M405 110V127','dbabc9',3.3,.54)
    ovale(425,124,13,13.4,'fff1d4')
    ovale(423,123,10.5,11.4,'27339e')
    ovale(426,123,7.3,10.5,v(112,134,'ffba05','ffe221'))
    ovale(422.5,123.5,3.8,9.3,'efa002',.76)
    ovale(514.8,121.3,6.1,10,'efd4dd')
    ovale(514.2,120.8,5.45,9.5,h(509,519,'ffe814','ffca02','ffe945'))
    forme('M454 159V131C454 101 498 100 498 128V159Z','c9b0d6')
    forme('M458 157V130C458 101 496 101 496 128V156Z',h(458,497,'002e98','063bc2','0b2475'))
    forme('M463 155V130C463 107 491 108 491 129V157Z',v(114,154,'ffcb00','ffe811'))
    forme('M463 155V130Q464 114 477 113Q467 121 468 132V155Z','efa100')
    lumiere(475,148,34,32,'fff036',.56)
  })
  forme('M389 84Q466 77 533 84V96Q481 106 388 96Z',v(85,101,'ffeedf','c4b8ea','9e98d6'))
  ovale(461,85,72.4,5.8,'fff7f9')
  const dome='M396 85C398 11 485 -8 513 46Q527 61 525 85Q456 91 396 85Z'
  forme(dome,gradient(396,63,496,75,'05ccff','0088ff','0143ec','0242d9'))
  masque(dome,()=>{
    forme('M447 91Q448 35 497 26Q510 28 533 80L535 100Z',h(448,523,'081c9a','001287','0021ae'))
    forme('M451 89Q455 46 485 33Q503 28 518 80Z','010c6c')
    forme('M472 27Q514 8 518 47L540 90H513Q521 31 472 27Z','0235c7')
    forme('M400 86Q403 24 462 13Q401 11 391 79Z','6feaff')
    forme('M412 49Q421 29 434 36Q423 53 416 57Q407 57 412 49','5cd8ff',.63)
    forme('M404 87L411 71L422 69L436 90Z','006fea',.54)
    patine(394,14,529,86,9,.03)
  })
  forme('M427 87C427 45 447 6 476 17Q444 24 438 88Z',h(427,443,'b7f7ff','77d5fe','1774fb'))
  forme('M440 87C443 44 468 7 498 25Q523 46 524 85L511 85Q511 40 488 32Q454 31 450 87Z',h(440,452,'408aff','09bcfe','0072ef'))
  ligne('M431 66C438 28 455 12 474 17','ddf4ff',1.9,.78)
  ligne('M452 52Q474 6 505 30Q511 35 516 44','93e8ff',2.7,.88)
  ligne('M389 85Q457 91 530 85','fff9f9',2.05,.83)
  ovale(482,68,12,13,'062884')
  ovale(483,67,11.1,12.2,gradient(477,57,490,77,'04bbfc','065fe9','0526b0'))
}
function reverbere(){
  ovale(600,150,11,5,'5252be')
  forme('M596 147L595 84L604 84L606 143Z',h(595,606,'0d2f9f','007aea','002787'))
  forme('M594 92H606L604 99H596Z','002478')
  lumiere(601,80,34,34,'ffb935',.46,.13)
  ovale(600.8,80,14.7,14.6,gradient(590,75,609,91,'fff343','ffeb06','ffca03'))
  ovale(599,79.7,10.7,9.5,'ffefa0')
  ovale(597.2,75.2,4.7,3.6,'fffff8')
  ligne('M589 80Q590 70 601 68','ffffdb',1.65)
  lumiere(599,79,18,17,'fff8dc',.6)
}
function observatoire(){
  plateforme()
  grille(false)
  reverbere()
  coupole()
  grille(true)
}
function terrasseSansBanc(){
  observatoire()
  balustre(588,174,.96)
}
function terrasse(){
  observatoire()
  groupe(c=>{
    c.translate(596,169)
    c.rotate(-.048)
    c.scale(1.02,.86)
    banc()
  })
}

function lunette(){
  // L'axe du palier bleu est à (0,0). La visée est animée dans Godot.
  forme('M-2 -7H50V7H-2Q-8 0 -2 -7Z',v(-7,7,'ffc73c','ffda48','df8420','a75b30'))
  ovale(11,0,3.9,8,'164ab7')
  forme('M11 -8H29V8H11Q7 0 11 -8Z',v(-8,8,'6bc0ff','0656d8','08278c'))
  forme('M22 -8L67 -11V11L22 8Q16 0 22 -8Z',v(-10,10,'fff347','ffe500','ffcb00','ffac00','ed7e10'))
  forme('M22 -6Q39 -11 61 -11L61 -6Q43 -6 22 -3Z','fff549')
  forme('M57 -12L72 -15L73 15L56 13Q50 2 57 -12Z',v(-15,15,'fff36d','ffdb00','ffae00','ffbd05'))
  ligne('M57 -11Q52 -1 56 11','e98908',1.7)
  ovale(74,0,10.4,15.7,'ffb200')
  ovale(74.8,0,8.5,13.9,v(-14,14,'0051c3','032e99','6cafff'))
  ovale(72.5,-.4,5.8,11.6,v(-12,10,'b0e8ff','fafdff','ffffff'))
  ligne('M23 -7L51 -9M59 -11L70 -14','fff9ad',1.6)
}
module.exports={terrasse,terrasseSansBanc,lunette}
