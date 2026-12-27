const {PathOp}=require('@napi-rs/canvas')
const {Path2D,forme,v,h,gradient,ligne,lumiere,masque,pans,poser,creux}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// Le dessus peut se raccorder au sol sous la chaussée. Seule la face
// verticale interrompt la pente. Dessin et contrôle utilisent le même tracé.
function palier(parois,dos,arete,pied,haut,face,facettes=[]){
  const dessus=new Path2D(dos+arete+'Z')
  const flanc=new Path2D(dos+pied+'Z').op(dessus,PathOp.Difference)
  parois.fill(flanc)
  poser(2,4,1,()=>forme(flanc,'13299a',.27))
  forme(flanc,face)
  pans(flanc,facettes)
  forme(dessus,haut)
}

// La corniche de nacre remonte derrière le village et se retourne dans le ciel.
function volute(){
  const s=`M-350 257C5 278 71 125 205 135C333 141 352 72 478 75
    C565 76 536 7 669 15C786 20 811 104 757 129
    C773 62 662 62 617 111C539 201 382 206 287 289L-347 379Z`
  forme(s,gradient(471,14,544,180,'ffecd6','ffd7e0','d8b8ff','869cfb','4859c3'))
  pans(s,[
    [v(46,235,'ae84e2','f0b5ed','8b76e2'),'M34 344C255 99 393 243 592 99C700 7 800 24 795 100L772 169L82 370Z'],
    [v(57,140,'b699ea','ffe1f6','8492ea'),'M553 167C665 5 788 30 807 111L768 152C688 4 656 164 553 167Z'],
    [gradient(661,11,761,77,'edc7ff','babfff','ffe9e9'),'M422 130C594 132 563 14 702 20C739 17 786 58 791 88Q729 -2 585 130Z']
  ])
  const bord='M-350 280C50 286 50 131 212 144C331 153 353 83 481 87C568 93 568 15 660 20C757 20 811 76 757 129'
  masque(s,()=>{
    const strie='M-350 303C70 314 58 164 226 168C350 174 344 104 488 104C574 112 589 38 664 35C719 30 780 51 781 89'
    ligne(strie,h(16,785,'f5cbef','b9aff7','ece5ff','92d8ff','ffebed'),54)
    ligne(strie,h(219,708,'ffe7e5','fff4d8','ffacd4','fff5f5'),19)
    ligne(bord,h(234,748,'fff8df','ffe2df','fff7dc','ffe0da'),30)
    ligne(bord,h(223,718,'fcb4d3','ffcece','fffbed','ffb8c5'),7)
    ligne('M357 159C449 66 501 161 605 78Q546 127 495 132Q394 128 357 159','eef6ff',6,.66)
    ligne('M584 114C639 45 773 22 781 98','fffaf1',4)
    lumiere(519,72,81,68,'fff8e0',.38)
  })
  ligne('M478 75C565 76 536 7 669 15C786 20 811 104 757 129','fffdfa',2.4)
}

function village(p){
  volute()
  palier(p,'M-339 272C-101 217 162 185 338 179C436 144 605 135 642 182',
    'C634 209 560 195 512 209C453 232 414 211 366 233Q323 246 251 245Q79 298 -339 272',
    'C651 223 549 219 531 234C439 240 430 247 367 257Q301 265 258 283Q179 349 -339 272',
    gradient(519,174,534,243,'a998ef','ffebdd','efbfe8'),h(288,641,'737be3','3145b7','5551cf','364dbf','927de1'),[
      ['273bad','M416 201L371 271L427 273L467 207Z'],
      ['8375e0','M492 186L475 260L501 258L522 171Z']
    ])
  const bord='M275 245Q323 246 366 233C414 211 453 232 512 209C560 195 634 209 642 182'
  ligne(bord,h(283,632,'bba1ff','f9c2ed','efbcd4','ffdeef'),13)
  ligne(bord,'fff1d9',6)
  palier(p,'M-340 243C-10 192 137 185 239 223Q321 232 320 252',
    'C320 271 266 273 221 274C145 275 140 320 -340 315',
    'C307 281 243 283 226 300C177 333 28 351 -340 338',
    gradient(126,232,152,282,'777ce3','b7abfc','ffe4dc'),h(117,322,'2a49af','7473dc','4850ba','6c6ce5'),[
      ['3341b7','M211 255L160 324L202 327L236 233Z']
    ])
  ligne('M96 294C164 287 165 274 221 274C266 273 320 271 320 252','f7c7df',12)
  ligne('M96 292C164 285 165 272 221 272C266 271 320 269 320 250','fff3d8',7)
  palier(p,'M-342 316C-90 270 129 276 166 321',
    'C164 347 42 345 -104 359Q-173 367 -342 316',
    'C166 371 -14 376 -82 387Q-161 398 -342 316',
    v(294,346,'aa9be7','ffeadb','fffbdb'),h(-87,158,'5141b8','3545b4','9076e6','565bca'))
  ligne('M-246 342C-100 374 160 343 166 321','ffd4df',8)
  // Les contremarches se recouvrent d'un pixel, de la terrasse haute vers la rue.
  for(const [x,y,n,pas] of [[369,233,4,-8],[163,273,6,7]]){
    for(let i=0;i<n;i++)poser(x+i*pas,y+8*i,1,()=>{
      forme('M-24 0L17 -2L25 5V10L-21 12L-33 10V4Z',h(-32,25,'9685df','f9c2d8','b797df'))
      forme('M-24 0L17 -2L25 4L-20 7L-33 5Z',h(-33,23,'ffe3dd','fff9e2','f6d5e0'))
    })
  }
}

// Le bosquet repose sur deux lèvres séparées. La dernière s'efface dans le virage.
function colline(p){
  palier(p,'M1422 224Q1481 184 1551 199C1672 191 1727 240 1817 281Q2119 313 2270 270',
    'Q1970 329 1765 291C1641 282 1664 251 1555 248C1494 248 1499 214 1422 224',
    'Q1958 380 1754 326C1644 302 1624 263 1550 266C1493 252 1476 228 1422 224',
    v(196,257,'dae0ff','a6a2f9','8c98fc'),h(1453,1789,'6576de','384ab7','4252d0','3541bd','7667da'),[
      ['3037a7','M1563 213L1607 280L1644 284L1656 266Z'],
      ['6872de','M1691 282L1702 321L1757 342L1743 277Z']
    ])
  forme('M1422 224Q1543 174 1623 232C1697 298 1702 267 1806 294C1590 279 1675 251 1555 248C1494 248 1499 214 1422 224Z',h(1473,1704,'ffe0d900','ffead9','ffcfeb','f9e9fe'))
  ligne('M1544 247Q1612 243 1658 270Q1676 282 1738 287','fff1db',3.3)
  creux(1766,327,24,8,false,true)
}

function terrasseBasse(p,[x,y],sens){
  p.save()
  p.translate(x,y)
  p.scale(sens,1)
  poser(x,y,sens,()=>{
    palier(p,'M-84 -23C-53 -41 43 -33 120 -6',
      'Q46 1 23 24C-14 33 -43 13 -84 -23',
      'Q65 6 29 32C-15 37 -52 10 -84 -23',
      v(-32,27,'98bafd00','a0baff89','acccff'),h(-101,92,'7a86f2','384cc1','4556cb','7185f0'),[
        ['2c41ba','M-52 -2L-32 6L-14 56L-40 42Z'],['586ae0','M8 3L43 8L20 50L1 48Z']
      ])
    ligne('M-84 -23C-43 13 -14 33 23 24Q46 1 120 -6',h(-115,120,'a1bafe00','ccd4ff','d4e5ff','a3b5ff00'),2.1)
  },1)
  p.restore()
}
function terrasses(p,{socles}){
  village(p)
  colline(p)
  // Deux petites parois de hauteur différente dans les coudes extérieurs.
  palier(p,'M193 453C222 438 284 449 308 468',
    'C315 492 260 472 235 488Q228 454 193 453',
    'C316 516 259 490 245 501Q225 461 193 453',
    v(441,489,'918ef600','b4b1f8','ffd6e5'),h(216,308,'727ce3','495acc','3345b1','676ddf'),[
      ['3d45ad','M251 476L267 487L257 519L242 498Z']
    ])
  ligne('M235 488C260 472 315 492 308 468',h(235,310,'e6c6ff','fff0d9','ffdcde'),3)
  palier(p,'M1616 433C1672 409 1680 467 1728 455',
    'Q1695 461 1656 484C1617 502 1612 466 1616 433',
    'Q1696 462 1666 496C1617 521 1614 470 1616 433',
    v(424,487,'9da0f000','9f9af0','c2c2ff'),h(1604,1704,'5161cf','3242c2','6475ee'),[
      ['3946be','M1621 487L1647 484L1642 512L1625 513Z']
    ])
  ligne('M1619 476Q1638 506 1694 466',h(1614,1694,'ffd8f100','ffebde','cbdfff00'),3.2)
  terrasseBasse(p,socles.Socle_07,1)
  terrasseBasse(p,socles.Socle_08,-1)
}
module.exports={terrasses}
