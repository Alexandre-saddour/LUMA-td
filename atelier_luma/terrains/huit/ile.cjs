const {forme,ligne,v,h,gradient,ovale,lumiere,masque,pans,patine,creux}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ondes}=require('../jardin/eau.cjs')
const {nue}=require('../crateres/ciel.cjs')

// Le port s'ouvre entre les deux départs. La corniche descend jusqu'au
// premier croisement, sans interrompre la voie qui longe chaque rive.
const amont=`M-353 354Q-93 290 179 315C237 227 576 194 700 222
  C783 222 776 250 853 254Q919 254 899 304
  C872 346 943 378 927 423Q917 443 951 478
  C975 485 1010 439 997 402Q990 380 1021 344
  C1049 306 988 291 1025 269C1057 250 1133 263 1165 226
  C1240 191 1319 231 1391 215C1471 191 1548 228 1622 223
  Q1684 211 1722 261Q1750 287 1816 290C1998 289 2049 394 2270 322`
const aval=`M2270 614C2146 627 2119 594 1997 590
  C1827 583 1810 638 1699 672C1603 696 1584 726 1473 738
  C1356 740 1359 759 1247 738C1192 727 1149 752 1115 743
  C1044 721 1101 770 992 767C893 775 890 734 815 745
  C728 753 745 726 645 736C562 744 546 724 458 732
  C364 738 351 697 298 685C187 661 210 627 83 603Q-131 578 -353 639`
const sommet=amont+'L'+aval.slice(1)+'Z'

function vallee(){
  // Parois du chenal, visibles dans le renfoncement de la côte lointaine.
  const bras='M778 265Q948 246 913 324Q902 342 925 368C953 420 917 422 960 465Q1010 424 980 397Q982 372 1007 337Q1021 313 1010 286Q1121 246 1163 295L1075 531H854Z'
  forme(bras,h(892,1037,'304bb9','7a79e3','1d4eb3','2843b5','7471da','2636a5'))
  pans(bras,[
    ['152ea2','M911 315L899 366L932 408L942 377Z'],
    ['5369d0','M991 317L1003 385L1045 342L1022 291Z'],
    ['214cb7','M923 391L934 430L965 457L935 397Z']
  ])
  ligne('M895 347Q938 364 932 415M986 369Q1011 357 1016 319','9ffdff',2.3,.68)
  forme('M938 399Q963 396 982 403Q951 401 935 406Z','9afafa')
}

// L'arche à gauche de la serre et le retour plus bas à droite laissent
// voir le même plan d'eau. Les reflets restent sous le pied de la roche.
function falaise(){
  const voute=`M-355 500H2271V777Q1821 759 1647 796Q1463 858 1349 810
    C1302 789 1304 771 1267 776C1224 783 1213 815 1161 820L1037 800
    Q980 827 919 808C884 804 835 844 754 805
    C696 731 563 756 493 826Q275 842 176 766L-355 799Z`
  for(const [x,y,a,b] of [[443,822,131,12],[848,807,103,10],[1136,813,92,9],[1456,819,144,14]]){
    ovale(x,y+5,a*1.35,b*1.6,'004094',.46)
    ondes(x,y,a,b)
  }
  forme(voute,gradient(892,666,911,823,'606cdc','2654cb','20369e','102d87'))
  masque(voute,()=>{
    const face=`M-353 490H2270V855L1400 858
      C1325 848 1330 756 1253 761Q1196 766 1178 833
      Q1055 769 997 801L861 830L783 822
      C694 713 559 739 463 827Q303 859 -353 830Z`
    forme(face,v(600,826,'a689f0','636de3','395fcf','3c62d9','1845b2'))
    masque(face,()=>{
      for(const [x,y,w,dx] of [[42,590,77,80],[201,615,85,41],[287,678,78,75],[390,690,68,22],[442,704,46,3],[703,705,64,123],[781,708,113,36],[895,719,93,35],[1054,704,80,54],[1142,719,46,-46],[1299,713,68,27],[1392,706,128,-87],[1521,629,115,-90],[1705,573,115,-100],[1827,569,175,-14]]){
        forme([[x,y],[x+w,y-21],[x+w*.68+dx*.33,y+63],[x+w+dx,y+171],[x+dx*.75,y+193]],
          gradient(x,y,x+dx,y+132,'5d61c9','3239b9','12369b'),.66)
      }
      forme('M357 694C604 705 634 782 818 706L774 787C689 743 560 727 479 822Z',v(734,813,'b3b0ff','7783e8','3441b9'))
      forme('M1280 735C1390 739 1384 766 1593 671L1339 820Z',h(1315,1575,'6371ce','b7a3ff','937cea'))
      // Strates ondulées, de largeur variable. La dernière lèvre est au soleil.
      forme('M83 572Q280 649 357 720C444 797 576 723 654 743C533 723 449 864 315 730Z',h(277,582,'f1a4e2','b195f4','fac6e9','85d6ff'))
      forme('M1342 728C1453 777 1501 674 1662 648Q1554 701 1510 738Q1443 780 1342 743Z',h(1370,1607,'96e9f9','efafed','a5acfa','90ecff'))
      ligne(aval,h(320,1620,'ffbbe9','aaa2ff','afddff','ffcbe1','aba7fc','ffc9eb'),35)
      ligne(aval,h(260,1696,'ffd2d4','fff2e1','ffd5e4','ffefcf','ffceeb','fff1d8'),18)
    })
    ligne('M480 812C553 740 679 720 762 799M1181 824Q1250 691 1349 823','918bfa',3,.63)
  })
}

function ile(){
  vallee()
  falaise()
  forme(sommet,v(201,766,'8da7ff','8196f4','687bde','737fe8','8295f6','a1a1f2'))
  masque(sommet,()=>{
    lumiere(288,410,573,368,'dbbaf3',.63)
    lumiere(1640,511,534,414,'beb2ff',.75)
    lumiere(947,560,610,325,'325bd7',.51)
    lumiere(931,776,310,210,'bdceff',.79)
    lumiere(1389,228,302,63,'f4b2eb',.34)
    patine(-70,174,2050,790,42,.014)
    ligne(amont,h(545,1604,'b7cbff','f9e3ff','eecaff','b5caff'),7,.82)
  })
  ligne(aval,h(239,1625,'fee8ed','fff2de','ffd6e4','fcdfdc','fff2de'),4)
  for(const p of [[553,321,11,3],[795,355,12,4],[811,362,6,2],[247,420,9,3],[272,520,16,5],[302,524,6,2],[427,614,11,4],[682,622,12,3],[963,623,13,4],[1509,593,14,4],[1164,620,9,3],[1680,431,16,4],[1639,533,9,3],[1356,627,12,4],[1123,371,9,3],[1263,324,13,4],[1893,501,12,4]])creux(...p)
  creux(784,241,26,8,false,true)
  creux(1383,234,32,10,false,true)
  creux(1870,415,36,13,false,true)
  creux(47,503,31,9,false,true)
}

// La berge du ponton entre par la gauche, celle des coquillages par la droite.
function plages(){
  function promontoire(bord,pied,haut){
    const sol=bord+pied+'Z'
    forme(sol,v(690,1000,'7076df','5157d6','325acb','1a3398'))
    pans(sol,[
      [h(355,455,'555bd4','8e81e7'),'M366 772L439 805L381 975L306 955Z'],
      ['3945bf','M1367 809L1445 850L1463 977L1384 998Z'],
      ['6572de','M1524 760L1600 796L1517 966L1471 976Z'],
      [v(822,993,'ad9ff5','5e59d5'),'M1630 817L1743 826L1673 983L1595 1008Z']
    ])
    const dalle=bord+haut+'Z'
    forme(dalle,gradient(332,688,343,926,'555fcf','ada2fa','a6afff','817feb'))
    masque(dalle,()=>{
      ligne(bord,h(284,1623,'ffcddd','ffe3d7','ffd4eb'),56)
      ligne(bord,h(295,1632,'fff5d5','ffe0e4','fff6e3'),32)
    })
    ligne(bord,'ffe1df',2.1)
  }
  ondes(355,930,105,19)
  ondes(1463,907,137,19)
  promontoire('M-338 888C-88 817 107 843 304 831C385 825 445 832 464 798',
    'L446 874Q396 935 304 937L-338 927',
    'C458 764 357 779 306 740Q255 695 178 692C33 681 52 598 -338 584')
  promontoire('M2264 857C1956 873 1742 818 1627 855C1512 881 1320 848 1367 792',
    'Q1320 863 1397 910L1694 1020L2264 949',
    'C1408 757 1541 767 1585 701C1615 664 1707 693 1792 626Q1863 564 2264 554')
  promontoire('M-338 988C-169 970 491 1002 496 916',
    'L485 1015L343 1101L-338 1101',
    'C473 871 368 896 289 842C156 770 -142 848 -338 838')
  promontoire('M2264 1047C2084 938 1814 1008 1729 955C1634 885 1489 955 1487 883',
    'L1501 997L1672 1111H2264',
    'C1496 861 1683 861 1737 819C1864 734 2109 765 2264 799')
  creux(272,777,39,12,false,true)
  creux(1722,745,27,9,false,true)
  for(const [x,y,k] of [[275,956,1.27],[540,1012,1.18],[780,1080,.97],[1706,942,1.52],[1482,1004,1.09],[1243,1088,1.19]])nue(x,y,k)
}
module.exports={ile,sommet,plages}
