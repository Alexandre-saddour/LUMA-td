// Le rebord amont dessine deux anses ouvertes sur la pleine mer.
// On construit la tranche vers l'avant de l'écran à partir du bord aval.
const {forme,ligne,v,h,gradient,ovale,lumiere,masque,poser,patine,Path2D}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {appuis,passage,voute}=require('./eau.cjs')
function rives(plan){
  const {x,y,a,col,haut}=appuis(plan)
  const baie=`M-340 406C-86 319 177 337 313 316C389 319 401 239 524 234Q588 229 658 238C736 252 718 207 786 211Q837 212 838 249C836 277 793 279 845 306C899 334 937 404 907 447C860 519 786 518 680 540C571 564 579 593 625 611C693 636 753 588 805 639C824 671 ${x-a+7} 703 ${x-a+6} ${haut+2}${col}C${x+a-5} 694 860 650 917 621C953 581 1038 602 1018 534C1008 505 974 483 1006 455C1022 441 1045 449 1070 443C1114 431 1105 349 1157 301C1188 274 1128 254 1163 225C1187 205 1223 210 1247 230C1288 265 1332 214 1427 245C1550 282 1639 244 1712 296C1835 368 1984 243 2270 197`
  const avant=`M-340 552C-38 489 139 538 235 568C333 602 330 665 428 694C487 710 475 760 582 764C694 768 697 ${y+87} ${x-72} ${y+54}C${x+24} ${y+7} ${x+66} ${y+68} ${x+149} ${y+45}C1133 747 1116 690 1232 745C1322 788 1520 756 1588 688C1687 593 1852 622 1925 543L2270 502`
  const bord=baie+'L2270 502'+retour(avant)+'Z'
  return {baie,avant,bord}
}
// Les courbes de façade n'ont que des cubiques et des droites.
function retour(avant){
  let x,y,s=''
  for(const a of avant.match(/[MLC][^MLC]+/g)){
    const p=a.slice(1).trim().split(/\s+/).map(Number)
    if(a[0]==='C')s='C'+[p[2],p[3],p[0],p[1],x,y].join(' ')+s
    if(a[0]==='L')s='L'+[x,y].join(' ')+s
    ;[x,y]=p.slice(-2)
  }
  return s
}
function rocher(x,y,k,sens=1){
  poser(x,y,sens*k,()=>{
    const s='M-50 -2C-42 -24 -20 -45 4 -46C28 -46 43 -28 50 -2Q5 8 -50 -2Z'
    forme(s,gradient(-19,-46,-6,9,'fee2ee','a89fea','4b60c2'))
    masque(s,()=>{
      forme('M-16 3Q-2 -32 38 -34L51 9Z',gradient(-2,-24,24,7,'9086df','324dab'))
      forme('M-57 2Q-22 -62 35 -37Q-15 -41 -35 5Z',v(-50,-6,'fff5d8','ffcff1','c4bfff'))
      forme('M-30 -27L-8 -22L16 -37L-17 -40Z','ffe3fe',.28)
    })
  },k)
}
// Terrasses latérales en gradins, derrière les deux virages.
function corniches(lisere){
  const ouest='M-365 179Q38 182 124 220C215 219 383 174 451 245Q488 301 386 353L-365 387Z'
  forme(ouest,gradient(281,241,316,348,'f9d8f6','9a92e7','4c5acd','243fa9'))
  masque(ouest,()=>{
    forme('M277 320L346 239L400 234L360 336ZM420 317L434 261L461 253L452 325Z','464ec2',.6)
    forme('M-355 175L459 151C517 293 278 262 256 304Q71 271 -347 307Z',v(219,303,'a599ed','dbb7ee','ffd5d9'))
    ligne('M253 298C348 254 494 288 449 251','fff2d6',9)
    ligne('M261 308C331 269 456 305 461 268','ffb1e2',6,.73)
  })
  const est='M1396 335Q1434 185 1541 181C1623 179 1647 145 1719 135C1859 117 1802 70 1997 30L2280 -159V425Z'
  forme(est,gradient(1569,178,1629,345,'f3aff1','a59af0','7071d8','3645ae','263984'))
  masque(est,()=>{
    for(const [x,y,a,k] of [[1440,208,112,1],[1583,201,140,.9],[1645,190,115,1],[1745,142,250,1],[1839,95,250,1],[1960,50,232,1.3],[2118,11,245,.87]]){
      poser(x,y,k,()=>forme('M0 0L55 -15Q-22 60 -34 200L-94 185Z',v(-10,a,'796ede','525dc6','1b3596'),.62))
    }
    const sommet='M1399 321C1429 231 1487 215 1549 210C1676 200 1627 164 1742 157C1861 147 1872 68 1995 64L2267 -105'
    forme(sommet+'L2280 -222H1355Z',v(39,241,'9289e4','b6a4ed','dec3f8'))
    forme('M1505 216Q1545 204 1594 206Q1558 218 1505 216ZM1666 174Q1695 158 1756 155Q1719 166 1666 174Z','ffe1f8',.8)
    ligne(sommet,lisere,4)
  })
  rocher(1644,294,1.09)
  rocher(1855,335,1.7,-1)
}
function falaise(plan,avant){
  const {x,y,a}=appuis(plan)
  const mur=avant+`L2310 813L1644 849Q1429 856 ${x+128} ${y+155}C${x+95} ${y+12} ${x-63} ${y-11} ${x-133} ${y+155}L271 878L-340 713Z`
  passage(plan)
  voute(plan)
  forme(mur,gradient(450,658,435,914,'8374d9','6662cd','4357bd','2f4daa','123282'))
  masque(mur,()=>{
    for(const [u,z,w] of [[-90,497,370],[90,492,180],[240,510,206],[358,594,254],[504,654,152],[648,701,186],[1075,682,220],[1211,673,220],[1331,671,133],[1556,564,214],[1662,547,192],[1780,530,250],[2005,471,260]]){
      forme([[u,z],[u+w*.65,z+15],[u+18,z+141],[u-7,z+325],[u-w*.63,z+325]],gradient(u,z+80,u+65,z+241,'675ac68c','153c9b'),.69)
    }
    poser(x,y,a/52,()=>{
      forme('M-251 198Q-177 57 -109 69C-59 80 -42 12 60 59C127 82 128 80 206 174L149 207H-173Z',h(-175,171,'6174dc','304aba','6f69e1','304ab1','455dc6'))
      forme('M-175 178Q-154 107 -99 76L-14 41L-65 41L-170 90Z','9a8bdf',.54)
      forme('M39 52Q95 74 139 182H177Q130 80 39 52Z','9492fb',.5)
    })
    // Au-dessus de la voûte, la lumière se casse sur les facettes de la paroi.
    // Les pointes plongent vers la mer au lieu de longer le tablier.
    forme('M236 514L595 618L657 762L601 786L558 778L515 802L451 769L400 728L364 746L278 680Z',
      gradient(484,691,472,791,'9994ec','b499f5','76a9fa','4656bc'),.77)
    forme('M568 742Q695 731 750 738L864 729L990 747L923 775L863 762L744 816L694 787L654 803Z',
      h(565,1003,'777ee1','ba94e9','8276d4','6ca2f5','766de5'),.77)
    forme('M965 682L1260 649L1545 692L1467 753L1388 787L1333 784L1274 808L1246 774L1207 776L1133 750L1089 762Z',
      gradient(1112,720,1124,794,'9383df','738beb','aa92ea','4952b3'),.76)
    forme('M453 682L487 693L518 753L475 733ZM709 742L746 755L736 812L702 862L700 814ZM1168 711L1224 728L1162 780L1101 792ZM1338 729L1404 750L1376 797L1309 855Z',
      'b9b9ff',.32)
  })
}
// Le canal se resserre au pied des deux promontoires, puis s'élargit
// dans les creux. Les facettes plongent dans l'eau, sous le bord du plateau.
function chenal(){
  const ouest='M775 257C849 256 835 292 875 311C924 341 954 410 925 464Q902 501 850 519L812 532Q776 540 749 558C706 570 677 564 659 589Q652 600 665 619L526 611L531 465Z'
  forme(ouest,gradient(864,461,894,541,'323699','5058c7','2749b8','15448e'))
  masque(ouest,()=>{
    forme('M763 486L882 425Q845 476 862 518L813 546L798 517L735 560Z',h(759,865,'2941a6','7076dc','3a52bb','202e90'))
    forme('M876 373Q915 407 893 498L936 463L956 395Z',h(898,940,'3344a6','6776db','5062d0'))
    forme('M575 498L802 508L756 556L691 590L677 622L570 613Z',v(520,603,'9786eb','525ec6','293a99','3e73ca'))
    forme('M672 511L652 553L607 593L626 621L658 617L697 533Z','9497f5',.48)
    forme('M898 488Q816 550 726 555L713 572L846 553Z',v(516,558,'089dd5','52f4fe'),.44)
  })
  const est='M1177 305Q1146 319 1118 380C1089 445 1064 426 1014 439Q974 450 976 494C979 520 1013 539 986 565L940 596Q913 614 913 643L1211 603Z'
  forme(est,h(979,1111,'6479dd','404eb5','353ca6','30388c'))
  masque(est,()=>{
    forme('M1031 406L973 484L993 532L1007 516L1067 424Z',v(439,526,'afa1f1','6572cc','384eae'))
    forme('M1084 389L1060 459L1117 430L1148 351Z','989cf3',.53)
    forme('M905 622L991 548L1018 611L905 669Z',h(923,990,'84bded','455fc7','273d9e'))
  })
  forme('M781 550Q842 532 862 519Q850 531 781 550ZM899 490Q924 470 933 443Q926 471 899 490ZM974 477Q969 499 990 521Q964 498 974 477ZM926 605Q941 596 953 587Q952 592 926 605Z','8ffeff',.82)
}

// Une plate-forme de calcaire sous les plantations. La face arrière
// rentre dans la terrasse et le bord éclairé s'amincit à ses extrémités.
function corniche(x,y,largeur,hauteur,sens){
  poser(x,y,sens*largeur/108,()=>{
    const banc='M-96 2C-104 -24 54 -44 92 -8C106 22 53 24 4 38C-54 43 -95 22 -96 2Z'
    lumiere(2,20,127,53,'4230a5',.6)
    forme(banc,gradient(15,-9,25,53,'ffefed','efa7dd','9079db','3a41ac'))
    masque(banc,()=>{
      forme('M-51 -6L-48 38L-14 40L14 -19ZM22 -5L18 47L79 33L87 -18Z','29379f',.41)
      forme('M-123 -6Q-33 23 23 7T116 1V-45H-132Z',h(-76,101,'c6a9ec','ffdfc8','ffefcf','daafef'))
      forme('M-89 -10Q-36 18 12 4T96 -5L95 -42L-118 -19Z',h(-97,103,'be99d8','958cde','9a92e4','f7c7df'))
    })
  },hauteur/38)
}
function relief(plan,controle){
  const {avant,bord}=rives(plan)
  // Les arêtes passent du lilas au bleu glacier. Le crème reste sur la piste.
  const lisere=gradient(310,337,1570,724,'c8adff','9ecfff','b4b1ff','94caff','c4b1ff')
  corniches(lisere)
  const s=new Path2D(bord)
  // Les grands massifs s'arrêtent aux deux rives du passage.
  falaise(plan,avant)
  chenal()
  // La tranche indigo recouvre la jonction du plateau et de la façade.
  ligne(s,v(220,764,'5e58c0','384bab','423b9e'),5,.9)
  forme(s,v(205,797,'9d91eb','878aec','7079db','817fdd','9386e6'))
  masque(s,()=>{
    lumiere(277,378,419,247,'c89bf7',.64)
    lumiere(1671,415,414,270,'c5a0f4',.66)
    lumiere(724,593,369,187,'5f63cd',.64)
    lumiere(1325,583,339,194,'545dc6',.63)
    lumiere(504,431,276,127,'a3aaff',.48)
    lumiere(949,712,369,119,'aa9efc',.48)
    lumiere(789,458,213,93,'5256c9',.48)
    lumiere(588,524,124,80,'9c99f0',.38)
    lumiere(1355,308,242,104,'b69df9',.45)
    lumiere(1049,637,171,115,'78c4ff',.26)
    // Quelques crêtes courtes et effilées donnent l'échelle de la roche.
    forme('M325 300Q466 168 660 231L553 239Q449 248 411 292L362 323ZM694 228Q765 177 842 220L817 228L773 220L731 233Z',
      h(332,851,'d5b9fd','b6baff','ceabf2','a7b3fe'),.72)
    forme('M1147 254L1150 194L1264 214L1227 226L1202 218L1180 235ZM1283 245L1390 219L1585 257L1486 267L1409 246L1368 242Z',
      h(1163,1512,'e6c6ff','b7baff','d0c0ff'),.54)
    forme('M347 640L419 688L474 689L596 768L385 700ZM646 770L706 768L754 778L707 785ZM985 779Q1089 723 1129 727L1190 746L1219 748L1207 766L1011 790ZM1401 768Q1510 735 1540 700L1579 683L1550 745Z',
      h(379,1573,'96b5ff','c7b2f6','90baff','c4b8ff','9bb8ff'),.46)
    forme('M606 553Q640 523 749 521L713 540L624 568ZM597 591Q604 604 626 605L656 620L591 621ZM994 463Q1038 453 1068 444L1027 443ZM983 591Q943 620 925 647L917 605Z',
      h(603,1058,'b5c5ff','9fb3ff','9bc4ff'),.46)
    for(const [x,y,k] of [[201,410,.9],[480,520,.49],[762,319,.57],[569,421,.91],[1103,652,.63],[1150,551,.43],[1479,332,.72],[1351,575,.61],[1643,520,.91],[1661,489,.83],[1036,588,.42],[659,677,.91],[348,512,.69]]){
      ovale(x,y,k*26,k*6,'484ebc',.31)
      ovale(x-7,y-2,k*24,k*5,'cbc5ff',.44)
    }
    for(const [x,y,a,c] of [[74,412,62,'fff0ed'],[322,364,81,'ffe0d2'],[494,563,49,'f5ddff'],[959,660,67,'d9ceff'],[1268,549,81,'d1bdff'],[1385,395,102,'ffe0e8'],[1640,562,98,'fff9da'],[1801,385,132,'ffeeea'],[964,298,80,'fff3d4']]){
      poser(x,y,a/100,()=>forme('M-94 22C-55 -13 -18 13 0 -7Q32 -29 107 -11Q51 -20 36 -1C5 32 -47 1 -94 22Z',h(-90,94,c+'00',c,c+'00'),.18))
    }
    patine(0,227,1920,784,14,.019)
    // Le masque ne garde que les 6 px intérieurs, y compris au pied du pont.
    ligne(s,lisere,12)
  })
  // Ombre de la chaussée sur l'eau, calée sur les axes du pont.
  const pont=plan.cours[0].ponts[0]
  const [a,b,,,x,y]=pont.pose
  poser(x,y,1,()=>{
    forme('M-42 -12L-33 -64Q-19 -41 31 -59L43 -10Z',v(-59,-12,'005eb000','005da9b0','072d83'))
    ligne('M-19 -54Q-12 -51 21 -54','afffff',2,.76)
  },1,Math.atan2(b,a))
  corniche(1358,614,60,21,-1)
  corniche(671,634,68,24,1)
  corniche(988,614,47,19,-1)
  // Dans les deux lacets, un bras de mer passe derrière le perchoir des tours.
  const criques=[
    'M419 412C445 381 510 405 574 389C672 364 674 338 724 370C750 386 727 424 659 432C582 442 374 470 419 412Z',
    'M1204 470C1214 415 1314 427 1331 375C1349 329 1421 341 1437 389C1449 436 1405 478 1349 480C1261 482 1197 515 1204 470Z'
  ]
  for(const s of criques){
    controle.fill(new Path2D(s))
    // Le remplissage de la crique laisse 4 px de liseré côté terre.
    ligne(s,lisere,8)
    forme(s,v(349,473,'333692','3f52bc','575bd0','4346aa'))
    masque(s,()=>{
      forme('M438 397L485 385L454 445L429 452ZM530 383L615 376L554 419L523 423ZM1205 437L1303 398L1261 433L1248 482L1222 489ZM1351 337L1417 327L1392 366L1338 395Z',
        h(424,1417,'969af4','756fe1','8aa2f0'),.62)
      forme('M400 448L438 380L483 375L439 450ZM565 466L616 365L666 353L645 443ZM1289 483L1311 386L1398 353L1357 441Z','26279f',.58)
      poser(4,23,1,()=>forme(s,v(385,495,'0074c7','00ccdc','57f9eb')))
      poser(-5,25,1,()=>ligne(s,'83fffa',2,.76))
      for(const [x,y,w] of [[478,432,27],[545,422,21],[593,418,34],[650,412,39],[1382,402,26],[1351,425,15],[1288,470,40],[1341,465,17]]){
        forme([[x-w,y+1],[x+5,y-2.6],[x+w,y],[x,y+2]],'8efffa',.92)
      }
    })
  }
}
module.exports={rives,relief,rocher,corniche}
