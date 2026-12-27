const {forme,v,h,gradient,ligne,masque,lumiere,ovale,poser,flanc,hasard,tracer}=require('../../labo_desert/dessin/gres.cjs')

const lac='M217 749C221 665 399 713 464 698C527 686 492 754 559 758C609 761 605 789 682 792C789 796 747 842 574 837C446 834 372 852 302 816C257 793 216 792 217 749Z'
const miroir='M967 382C969 355 1012 331 1062 347C1129 370 1147 339 1204 355C1280 376 1227 401 1195 409C1144 424 1141 460 1094 438C1040 413 1024 465 980 420Q965 404 967 382Z'
const saline='M1283 774C1285 741 1373 753 1447 716Q1516 681 1616 704C1690 723 1643 781 1578 789C1526 795 1455 772 1407 790C1330 818 1281 795 1283 774Z'
const source='M1473 678C1476 654 1523 655 1558 652C1621 644 1645 659 1669 658C1743 651 1735 701 1672 699C1618 695 1592 715 1544 701C1511 692 1471 704 1473 678Z'

// Les bandes littorales sont resserrées dans le fond. Le pied de la berge
// reçoit le bleu du ciel et l’avant du bassin prend la lumière du sable.
function eau(s,y,bas,couleurs){
  ligne(s,v(y,bas,'a6463b','ffb546','ffdf75','ffc742'),21)
  ligne(s,v(y,bas,'dc8052','ffda74','fff7b2'),13)
  forme(s,v(y,bas,...couleurs))
  masque(s,()=>{
    ligne(s,v(y,bas,'103966','009eb9','84ffbb','c6ffad'),39,.25)
    ligne(s,v(y,bas,'22245c','088ba5','98ffc2','eeffb7'),18,.44)
    const r=hasard(y)
    const [x,,X]=tracer(s).getBounds()
    for(let i=0;i<55;i++){
      const u=x+r()*(X-x),t=y+r()*(bas-y),a=(X-x)*(.02+.14*r())
      forme(`M${u} ${t}q${a*.2} -4 ${a*.55} -1t${a*.52} -1q${-a*.14} 6 ${-a*.6} 3Z`,r()>.39?'9affdb':'00497e',.035+.13*r())
    }
  })
}

function clairiere(obstacle){
  // Sous les trois emplacements, l'érosion ouvre une petite anse.
  const creux='M964 355C998 313 1035 303 1083 342C1126 378 1174 301 1246 356Q1282 386 1203 416Q1164 432 1137 449Q1084 426 1046 439Q977 462 965 416Q954 376 964 355Z'
  obstacle('Anse',creux)
  ligne(creux,v(318,444,'ffca47','ff9c2c','ffb94b'),12,.65)
  flanc(creux,v(315,445,'e64033','b41e3e','6b1748','ff9535'),[
    [943,980,369,29,.26],[1002,1034,335,19,-.25],[1080,1108,343,-22,.33],[1196,1228,357,-27,-.28]])
  masque(creux,()=>{
    ligne(creux,v(315,449,'ffb243','ff6f2e','ffc340','ff8025'),8)
    forme('M924 388Q1006 412 1084 389L1270 355L1238 509H889Z',v(393,469,'ff8033','ffbf49','ff6d2f'))
    eau(miroir,342,452,['164178','007da1','00c5b7','68e8ae'])
    masque(miroir,()=>{
      lumiere(1146,384,84,46,'8bffda',.27)
      forme('M960 394Q984 335 1037 351Q992 352 992 374Q987 390 960 394M1030 425Q1106 388 1155 431Q1110 407 1030 425',v(346,423,'143678','135384','89ffea'),.43)
    })
  })
  forme('M962 397C977 426 993 447 1044 427Q1092 411 1123 437C1150 461 1228 407 1254 400Q1173 465 1127 472Q1085 442 1042 445Q986 480 962 397',v(427,473,'ffbd4a','ff8037','ff993500'))
  forme('M961 406C979 429 997 446 1044 427Q1092 411 1123 437Q1151 452 1191 429C1158 463 1131 448 1108 437Q1086 422 1044 437Q984 462 961 406',h(946,1191,'ffdd4800','fff785','ffdc53','fff783','ffc54200'))
}

function sanctuaire(obstacle){
  const paroi='M143 657C214 674 291 606 410 625C534 657 467 722 531 755C639 769 621 779 689 798C620 827 573 800 519 786C418 777 354 836 224 779C210 694 125 721 143 657Z'
  obstacle('Source du sphinx',paroi)
  flanc(paroi,v(613,802,'ff7135','a51f40','70133f','572049','fa5930'),[
    [160,200,688,44,.3],[247,290,696,32,-.4],[296,368,727,18,.2],[417,463,686,-8,-.25],
    [481,510,676,-33,.25],[519,557,720,-42,-.28],[570,611,752,-23,.35],[651,698,787,-15,-.21]])
  masque(paroi,()=>{
    forme('M133 709Q361 810 485 679C464 732 617 801 724 799Q571 743 555 691L381 580L114 643Z',v(639,792,'ff7831','c52137','671544','da3530'))
    forme('M136 693Q268 652 431 681C525 707 496 750 625 790Q451 715 255 754L139 723',v(679,763,'cc2439','670e37','42134d'))
    lumiere(410,761,229,71,'099eaf',.59)
  })
  obstacle('Lac',lac)
  eau(lac,679,847,['172456','045683','008cb1','00c7bb','68f7b2'])
  masque(lac,()=>{
    forme('M175 680H638L668 794Q548 753 493 792Q455 796 423 780Q396 761 321 770Q262 773 234 786Z',v(709,790,'161445','005691','00668d'),.49)
    forme('M347 777C286 759 250 787 208 743Q233 780 320 768M444 790Q504 776 567 797Q520 790 444 790M380 813Q489 816 493 804Q481 822 380 813',v(738,820,'77e7e8','53f2cb','c0ffad'),.48)
    lumiere(439,771,70,53,'00fff2',.46)
    lumiere(595,821,78,33,'b2ffc0',.29)
  })
  // La pointe de sable sous les agaves s'avance dans le lac.
  forme('M192 742Q203 765 246 776Q274 782 271 794Q269 804 317 813Q349 820 339 833Q214 812 192 742',v(749,837,'ff9d33','ffda63','ffab38'))
  forme('M204 760Q268 773 271 791Q277 804 322 813Q341 817 342 831Q328 816 306 814Q268 809 264 794Q257 778 204 760','ffeb8b')
  // Dalle qui passe devant la rive. Le déversoir est incrusté dans sa tranche.
  const socle='M149 650Q224 611 315 621L470 628Q500 628 527 679L503 714L302 737L161 696Z'
  obstacle('Dalle',socle)
  forme(socle,v(626,735,'ffe060','fa7330','aa2440','671d45'))
  forme('M163 670L300 711L303 737L161 696',h(159,302,'ed6a29','9a233b','7b173e'))
  forme('M300 711L509 689L503 714L302 737',v(689,740,'aa2432','ef572a','9a233a'))
  forme('M158 671L300 710L507 687L505 704L301 727L160 686',h(160,503,'762042','193451','02576b','09738a'))
  forme('M159 682L301 722L506 699L505 703L301 726L160 686Z',h(160,504,'eb6330','ffab37','ffdc52','ff9630'))
  for(let i=0;i<11;i++){
    const x=313+17*i
    poser(x,715-(x-313)*.109,1,()=>{
      forme('M-6 0L0 -4L6 0L0 4Z',v(-4,4,'fff28d','ff9837'))
    },1,-.11)
  }
  forme('M136 651L360 610L498 642L527 680L506 693L300 714L145 671Z',v(631,714,'ffe690','ffb941','ff8430','ffde5c'))
  forme('M136 651L359 615L498 641L527 680L503 687L300 707L143 666Z',gradient(255,618,270,706,'ff9c35','ffd950','ffab37'))
  forme('M145 666L301 706L508 686L528 679L508 689L301 711Z',h(147,532,'ffb24c','fff794','ffb23f','fff3a6'))
  // Griffes d'érosion de la rive au premier plan.
  forme('M213 779C323 809 324 849 466 834C595 822 669 862 784 789C691 878 602 841 470 852Q309 856 213 779',v(784,854,'ff9035','ffdc69','ffaf39'))
  forme('M296 808Q346 845 481 832Q548 826 614 836C478 825 415 872 296 808',h(296,614,'ffbf3900','fff89f','ffe070','ffc54100'))
}

function vasque(s,contour,y,b,couleurs){
  for(const [dy,op] of [[7,.11],[4,.23],[2,.31]])poser(-dy*.45,dy,1,()=>forme(contour,'871643',op))
  forme(contour,v(y,b+36,'ffdd95','f78045','ffac59','ff6962','ac3458'))
  masque(contour,()=>{
    const r=hasard(y)
    for(let x=1240;x<1770;){
      const a=(x-1510)*.09,w=r()*27+15
      forme(`M${x} ${b-82}q${a*2} 94 ${-a} 116h${w}q${a*2-29} -14 ${a} -116Z`,v(b-45,b+33,...(r()>.43?['f85f3e','ffef85','fff6bc']:['da3154','8e244b','cb2754'])),.24+r()*.24)
      x+=w+9+r()*12
    }
    ligne(s,v(y,b,'ff994e','ffb552','fff8aa'),26)
    ligne(s,v(y,b,'fff6bd','fff29b','ffce7e'),16)
    ligne(s,'fff6c1',5)
    forme(s,v(y,b,...couleurs))
    masque(s,()=>{
      ligne(s,v(y,b,'552e75','09768c','c5ffc6'),22,.32)
      ligne(s,v(y,b,'8f3861','65ded5','ffffb9'),8,.62)
      lumiere(1546,y+18,94,34,'fff0a0',.31)
      forme(`M1300 ${b-26}q25 -10 77 0q-34 -4 -77 0m126 -9q52 -14 88 -4q-42 -2 -88 4m122 9q28 6 79 -5q-32 19 -79 5`,'befff1',.26)
    })
  })
}

function salines(obstacle){
  const grand='M1269 770C1271 734 1355 741 1436 708C1535 668 1694 696 1660 758C1630 851 1518 798 1430 827C1342 862 1262 829 1269 770Z'
  const petit='M1460 679C1456 652 1495 645 1560 642C1623 640 1643 655 1674 653C1753 647 1756 735 1668 732C1605 727 1589 747 1520 730C1480 718 1462 714 1460 679Z'
  obstacle('Saline inférieure',grand)
  obstacle('Saline supérieure',petit)
  vasque(saline,grand,696,800,['043b77','006793','01acb3','25dbb8','80f6b3'])
  vasque(source,petit,647,709,['bb5289','ff9b91','ffd891','6de5c7','13c0b9'])
}

function sources(obstacle){
  clairiere(obstacle)
  sanctuaire(obstacle)
  salines(obstacle)
  deversoir()
}
// Un même relevé pour la lèvre, le pied sur l’eau et le mouvement dans Godot.
const chutes=[[420,710,776,35],[1575,704,753,14]]
function deversoir(){
  const [x,y]=chutes[0]
  poser(x,y,1,()=>{
    forme('M-34 -8L-26 -21L21 -27L33 -21L28 5L-23 11Z',h(-33,34,'cc5620','ffad29','941b33'))
    forme('M-33 -8L-24 -20L25 -25L33 -20L24 -11Z',v(-26,-6,'ffffb4','ffb321','ffc856'))
    forme('M-31 -8L23 -14L22 5L-28 11Z',v(-13,10,'ffef65','ffb923','d66122'))
    forme('M-25 -5L18 -10L17 2L-24 7Z','034a66')
    forme('M-25 -5L18 -10L17 -6L-24 -2Z','461c45')
  })
  for(const [u,a,b,w] of chutes){
    const r=w*.5,dy=b-a
    poser(u,a,1,()=>{
      lumiere(0,dy,r+43,15,'8bffec',.46)
      ovale(0,dy+1,r+17,4.6,'6bfdeb',.7)
      ovale(-1,dy,r+9,3.8,'ddfff9',.9)
      ovale(1,dy+4,r+12,1.3,'adfffe',.68)
      const nappe=`M${-1.42*r} -3Q${-.86*r} -2 ${-.89*r} 9L${-r} ${dy}q${r} 5 ${2*r} 0L${.82*r} 8Q${.84*r} -4 ${1.4*r} -8Z`
      forme(nappe,h(-r,r,'d9fff6','50f2e8','1bc9e6','97fff7','54e5fb'),.94)
      masque(nappe,()=>{
        forme(`M-48 -8H48V${dy+1}H-48Z`,v(-5,dy,'005684','2abfff00','219bea66','fbfff7'),.85)
        ligne(`M${-r} -7Q${-.44*r} -2 ${-.52*r} 14L${-.65*r} ${dy}`,'d9fffa',r*.2,.78)
        ligne(`M${r*.9} -9Q${r*.48} 4 ${r*.46} ${dy*.74}`,'ffffff',r*.11,.91)
        ligne(nappe,v(-6,dy,'fcffbd','ddffff','22fff8','cffffa'),2.3,.96)
      })
      const rand=hasard(b)
      for(let i=0;i<18;i++){
        const rayon=1+rand()*2.9
        ovale((r+6)*(rand()*2-1),dy-rand()*6,rayon,rayon,'e7fffc',.37+.6*rand())
      }
    })
  }
}
module.exports={sources,miroir,saline,chutes}
