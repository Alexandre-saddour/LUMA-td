const {PathOp}=require('@napi-rs/canvas')
const {Path2D,forme,v,h,gradient,ligne,lumiere,pans,poser,creux}=require('../../labo_trois_lunes/dessin/nacre.cjs')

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

function observatoire(parois){
  palier(parois,'M118 374Q129 312 226 277Q255 241 346 225C436 157 540 169 627 184Q694 189 714 211',
    'C598 240 525 199 431 239Q387 261 346 266Q252 277 233 319Q211 351 118 374',
    'Q690 235 587 245C472 251 458 289 373 292Q277 282 250 331Q209 380 118 374',
    gradient(366,195,382,302,'d5ceff','a5abfa','97adff'),h(166,600,'5b6fe3','3d56ce','243cb8','4b60da'),[
      ['233aba','M213 323L254 280L237 361L196 381Z'],
      ['2a3cb8','M327 249L390 240L378 318L322 315Z'],
      ['7886ee','M420 212L455 205L435 302L385 300Z',.58],
      ['1b35af','M558 192L578 206L593 263L507 259Z',.68]
    ])
  forme('M129 344Q178 291 232 282C313 190 443 237 517 192Q418 196 350 223Q261 236 224 273Q157 296 129 344','e4e6ff',.78)
  ligne('M136 370Q215 345 229 322Q268 271 341 266Q395 260 423 244','e5dcff',2.2,.9)
  lumiere(507,205,127,33,'ffebdf',.49)
  creux(277,277,19,6)
}

function verger(parois){
  palier(parois,'M1256 211Q1323 135 1480 181Q1622 191 1667 260Q1779 264 1827 360',
    'Q1751 310 1680 315C1625 318 1616 259 1555 259Q1469 265 1430 228Q1410 212 1256 211',
    'C1764 355 1755 333 1681 344Q1650 326 1661 308Q1649 277 1529 281Q1463 279 1422 245Q1396 225 1256 211',
    gradient(1444,159,1480,282,'bfbfff','989ffc','839eef'),h(1300,1740,'4759cd','192fa0','384dc6','5069e0'),[
      ['132993','M1359 179L1462 227L1419 277L1342 231Z',.66],
      ['445bde','M1499 203L1570 220L1542 310L1484 320Z'],
      ['1d35ae','M1649 253L1711 257L1684 374L1632 354Z']
    ])
  forme('M1304 178Q1355 132 1472 158C1586 188 1600 150 1667 260Q1572 230 1505 237Q1460 250 1405 206Z',v(147,260,'bcbfff','a7aeff','91a3f9'))
  ligne('M1258 211Q1402 211 1425 227Q1466 261 1526 258','cee2ff',2)
  creux(1667,279,26,8,false,true)
  creux(1722,302,11,3.8)
}

function belvedere(parois){
  const contour='M622 208C690 183 744 199 802 191Q878 151 986 166Q1082 188 1163 175Q1287 148 1356 199'
  palier(parois,contour,
    'C1296 226 1220 186 1142 203C1061 228 1086 262 1006 265Q897 276 847 229Q826 210 768 210Q670 224 622 208',
    'C1299 232 1267 214 1173 209Q1116 211 1077 265Q1042 305 981 310Q885 307 854 269Q829 224 759 213Q670 224 622 208',
    v(160,270,'c5caff','a1a7f8','929afa'),h(814,1098,'536cdb','3347ba','1f37ac','4c64d8'),[
      ['3e52cb','M850 204L885 248L882 309L842 276Z'],
      ['4258d0','M1016 238L1063 231L1051 310L1009 326Z']
    ])
  lumiere(939,210,161,53,'ffecff',.59)
  creux(878,214,11,3.8)
  creux(1037,192,28,8)
  // Les deux voies convergent au même niveau sous la serre.
  // La crête reste en arrière, la lumière se prolonge dans la boucle.
  lumiere(960,337,174,90,'d6cfff',.68)
  lumiere(960,492,120,139,'abc5ff',.88)
}

// Le rebord passe devant le portail et rejoint le sol avant le virage.
function cap(parois){
  palier(parois,'M91 498Q66 393 215 396Q379 396 342 490',
    'C327 527 292 549 249 551C171 556 111 547 91 498',
    'C333 527 299 562 249 571C160 586 101 545 91 498',
    v(485,551,'b0b2fd00','b0b2fd77','9eaaff'),h(107,342,'5061cf','1933a7','293eb8','3a53cc'),[
      ['354ec4','M266 485L298 511L288 563L233 575Z'],
      ['172f9e','M298 493L319 493L320 539L294 552Z']
    ])
  ligne('M91 498C111 547 171 556 249 551C292 549 327 527 342 490',
    h(91,342,'ddd6ff00','ddd6ff','ddd6ff','ddd6ff00'),2,.84)
}

// Les arêtes s'effilent entre les lacets, loin de leur partie étroite.
function promontoire(parois){
  palier(parois,'M581 324Q657 269 742 290Q798 295 797 339',
    'C794 365 759 383 716 371C670 360 640 325 581 324',
    'C802 376 756 408 714 395C661 377 634 334 581 324',
    v(326,374,'8da1ff00','a5baff88','a9bcff'),
    h(581,797,'586cde','3b54cc','2c43b5','4159cd'),[
      ['344cc1','M602 330L653 332L623 390L584 368Z'],
      ['1c32a4','M722 358L760 354L771 431L730 421Z',.64],
      ['687cea','M669 339L700 363L685 411L650 383Z',.48]
    ])
  ligne('M797 339C794 365 759 383 716 371C670 360 640 325 581 324',
    h(581,797,'cedaff00','cedaff','d7e2ff','cedaff00'),1.9,.92)
}

function croupe(parois){
  palier(parois,'M495 610C458 539 578 522 635 578',
    'C594 606 548 614 495 610',
    'C604 612 548 637 495 610',
    gradient(553,594,558,613,'a7b9ff00','b7caffb0'),h(495,635,'556bdd','3d57c9','203caf','465cd6'),[
      ['22389d','M504 586L551 607L524 667L496 668Z',.58],
      ['3a51c4','M615 577L693 607L682 658H649Z']
    ])
  ligne('M635 578C594 606 548 614 495 610',h(495,635,'cdd5ff00','cdd5ff','cdd5ff00'),1.8,.85)
}

function terrasses(parois){
  observatoire(parois)
  verger(parois)
  belvedere(parois)
  function lacets(){
    cap(parois)
    promontoire(parois)
    croupe(parois)
  }
  lacets()
  parois.save()
  parois.translate(1920,0)
  parois.scale(-1,1)
  poser(1920,0,-1,lacets,1)
  parois.restore()
  for(const [x,y,a,b] of [[81,406,22,7],[254,622,38,12],[209,615,11,3.5],[141,578,16,5.4],
    [1286,194,30,9],[1234,204,10,3.7],[1847,417,20,6.2],
    [606,770,23,7],[641,774,10,3.3],[1654,601,29,9.5],[1698,592,9,3.4]])creux(x,y,a,b)
}
module.exports={terrasses}
