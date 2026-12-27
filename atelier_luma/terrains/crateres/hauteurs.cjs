const {PathOp}=require('@napi-rs/canvas')
const {Path2D,forme,v,h,gradient,ligne,lumiere,masque,poser,creux}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// La crête et le pied rejoignent le plateau aux deux mêmes extrémités.
// Seule la tranche coupe le sol jouable. Sa découpe sert aussi au contrôle.
function palier(ctx,dos,arete,pied,haut,face,facettes){
  const dessus=new Path2D(dos+arete+'Z')
  const flanc=new Path2D(dos+pied+'Z').op(dessus,PathOp.Difference)
  ctx.fill(flanc)
  poser(1,6,1,()=>forme(flanc,'2c36a4',.24))
  forme(flanc,face)
  masque(flanc,()=>{
    for(const [col,formeDuPan,op] of facettes)forme(formeDuPan,col,op)
    ligne(dessus,v(210,626,'fcbeee','b8e4ff','ffbcea'),11,.73)
    ligne(dessus,'e5faff',3,.97)
  })
  forme(dessus,haut)
}

function moulin(ctx){
  palier(ctx,'M219 297C253 230 308 247 354 216Q433 188 504 202C575 174 619 197 667 253',
    'C598 257 580 222 514 226Q433 218 395 243Q375 270 331 264Q293 287 219 297',
    'C584 284 585 239 517 240Q452 235 405 263Q382 290 333 289Q267 305 219 297',
    gradient(412,199,421,275,'ffdfdb','fff9e4','c8c0ff','b2a2ff00'),h(216,656,'8a75ef','4d5ad1','2c42b7','9188fc','5a59cc'),[
      ['2735a7','M312 258L366 253L341 314L301 324Z',.64],
      ['ac9bff','M419 215L450 215L426 283L369 288Z',.54],
      ['3551ca','M533 208L600 217L618 292L573 289Z']
    ])
  lumiere(507,215,132,27,'fff5e0',.65)
  ligne('M256 289Q310 267 327 262Q372 269 394 239Q442 215 529 223','fff9f1',3,.93)
}

function observatoire(ctx){
  palier(ctx,'M1394 230C1461 233 1499 189 1580 197Q1641 172 1736 212C1781 224 1766 277 1869 321',
    'Q1802 322 1764 288Q1734 282 1689 275C1630 273 1640 245 1545 247Q1456 230 1394 230',
    'Q1804 367 1754 319Q1693 321 1668 303C1627 292 1602 289 1530 281Q1463 230 1394 230',
    v(193,332,'f1ccff','ffe9e8','c7b9ff'),h(1440,1846,'6470d3','3244c2','9695fc','4752c6','7876e9'),[
      [v(246,319,'706ce8','2843b7'),'M1550 216L1626 222L1557 315L1515 303Z'],
      ['364cc9','M1649 256L1699 257L1666 355L1620 329Z'],
      ['b5a2ff','M1743 249L1773 260L1747 363L1718 333Z',.65],
      ['3446c7','M1771 284L1829 295L1798 359L1759 339Z',.63]
    ])
  ligne('M1448 232Q1555 239 1617 252Q1673 283 1764 288Q1807 317 1826 315','fffddc',3)
  lumiere(1657,247,146,34,'fff6d2',.69)
}

// Chaque éperon prend appui sur le haut du lacet. Sa pointe suit le socle
// en surplomb. La retombée s'efface dans le talus avant le portail.
function pointe(ctx,[x,y],sens){
  ctx.save()
  ctx.translate(x,y)
  ctx.scale(sens,1)
  poser(x,y,sens,()=>{
    // La falaise se prolonge derrière la source jusqu'à l'entrée de la boucle.
    // Les deux versants retombent à des hauteurs différentes.
    const pied=sens>0
      ? 'C-22 59 -86 32 -120 61Q-136 74 -195 75C-242 75 -291 14 -324 38'
      : 'C-15 30 -64 71 -126 69Q-217 74 -256 -4Q-288 -18 -324 38'
    palier(ctx,'M-324 38Q-254 -39 -146 -51Q-94 -76 -44 9',
      'C-130 -10 -151 18 -211 -1Q-277 -17 -324 38',pied,
      v(-52,33,'b4a8ff00','b9b1ff','dbd2ff'),h(-319,-54,'aba5ff','6263dc','2e43c4','666dec','464ed0'),[
        [v(-28,53,'717bed','464cd0'),'M-289 -17L-239 -4L-246 56L-289 40Z'],
        ['3545c2','M-222 -11L-168 11L-212 63L-244 55Z',.67],
        [h(-148,-94,'4849c3','7d76e9'),'M-133 -17L-78 3L-101 89L-151 77Z'],
        [h(-306,-120,'ffcfed','a4f5ff','dfa1ee'),'M-324 38Q-256 -19 -205 9Q-152 19 -132 9C-213 68 -241 -20 -324 38Z',.84]
      ])
    palier(ctx,'M-137 -10C-111 -42 -9 -86 32 -17',
      'Q42 29 -15 31C-82 32 -77 -16 -137 -10',
      'Q40 53 -12 70C-93 73 -70 -6 -137 -10',
      v(-36,36,'b3b0fc00','b8acfa','f9e3ff'),h(-129,31,'8383eb','3d4dce','3541be','5a6ceb','8693ff'),[
        ['7881f7','M-94 -24L-46 -7L-64 61L-112 52Z'],
        ['303fb6','M-17 13L16 22L-18 83L-45 87Z',.69],
        [h(-49,31,'b484f4','9bf4ff'),'M-91 12Q-63 31 -20 36Q21 27 47 -5C4 70 -31 36 -56 49Z',.82]
      ])
    ligne('M-122 -10C-69 -8 -80 35 -10 31Q25 28 31 8',h(-131,34,'e2d7ff00','fff8ed','fffee9','fff8f100'),2.4)
    lumiere(-4,60,55,34,'3040b1',.33)
  },1)
  ctx.restore()
}

function defile(ctx){
  palier(ctx,'M715 396Q790 287 894 348',
    'C880 384 837 339 817 392Q795 453 757 447Q709 454 715 396',
    'C886 389 853 385 816 442Q799 485 760 502Q701 502 715 396',
    v(352,452,'bbb1ff00','bdb9ff','eed1ff'),h(715,824,'8c83f3','536de1','2a40bf','5268e7'),[
      [v(438,497,'9683ea','5668df'),'M706 421L734 439L742 524L689 521Z'],
      ['2839ad','M764 415L809 403L772 524L750 498Z',.75],
      [v(381,475,'f4bced','94ddff','a5aafe'),'M717 425Q773 487 817 377C808 420 773 474 748 471Z']
    ])
  ligne('M715 417Q712 454 757 447Q795 448 817 392',v(409,452,'ebd9ff00','fff0f8','fff7ef'),2.8)
}

function col(ctx){
  // Derrière les socles jumelés la montagne remonte jusqu'au croisement.
  // Deux parois décalées donnent l'épaisseur de la voûte du haut.
  const dos='M897 465Q953 358 960 366Q987 387 1023 465'
  palier(ctx,dos,
    'C998 434 983 392 958 392Q937 393 897 465',
    'C997 450 990 466 954 462Q915 454 897 465',
    v(347,448,'b6baff00','c9b0ff','ffe9ee'),h(889,1032,'8b86f7','4147c3','233bb4','3c50d0','7884ea'),[
      [v(390,455,'6166df','8f90fb'),'M902 438L954 376L938 490L889 479Z',.9],
      ['3747be','M970 382L979 388L989 455L951 483Z'],
      ['9bfbff','M899 452Q954 366 971 395L941 411Z']
    ])
  lumiere(962,459,86,33,'364ec8',.8)
  palier(ctx,'M845 547C882 524 868 462 941 454Q1010 430 1042 491Q1053 536 1087 562',
    'C1024 554 1048 508 973 522C913 544 902 489 845 547',
    'C1028 573 1098 617 985 631Q871 614 867 582Q867 566 845 547',
    gradient(955,436,962,529,'9a93f100','b6acff','a9bafa','e2ceff'),h(855,1086,'788cef','454fd0','243aad','5f72e5','8190f5'),[
      ['99a1ff','M854 492L899 489L881 622L832 600Z',.67],
      [v(512,624,'3444bc','5263e7'),'M913 477L969 485L919 658L879 631Z'],
      ['1f31a5','M952 521L983 515L966 647L910 639Z',.62],
      ['8c8cf3','M1032 501L1063 526L1033 660L982 668Z',.57],
      [h(875,1020,'ffccdb','819afd','8ef4fe','b1aaff'),'M841 554Q865 482 958 529C1031 494 1058 543 1064 574C1014 521 984 573 951 552Q893 501 841 554',.86]
    ])
  ligne('M850 543C912 491 905 545 973 522Q1022 512 1045 539',h(854,1045,'ffe6e000','fff1ea','e7fcff','ffe5eb00'),3.6)
  palier(ctx,'M778 629C822 612 813 573 898 580Q959 591 1012 571Q1073 566 1105 616Q1108 621 1142 628',
    'C1087 630 1090 601 1044 623C993 654 927 634 883 636Q853 641 778 629',
    'C1099 644 1071 682 1016 689Q945 711 865 677Q804 656 778 629',
    gradient(875,556,884,653,'a596f500','b1b2f6','fee3ef','f9caf4'),h(799,1102,'9493f2','656de1','5155c6','898dec','545de2'),[
      ['5157c3','M846 605L905 605L883 703L816 707Z',.64],
      ['9487fa','M948 625L1019 609L994 693L951 726Z',.64],
      [h(812,1107,'97d5ff','ffccde','f7e2ff'),'M786 595L1108 560L1144 641Q1057 628 1037 655C988 676 851 634 784 647Z',.65]
    ])
  lumiere(957,685,171,48,'6158bc',.51)
}

function terrasses(ctx,{socles}){
  moulin(ctx)
  observatoire(ctx)
  pointe(ctx,socles.Socle_20,1)
  pointe(ctx,socles.Socle_19,-1)
  defile(ctx)
  ctx.save()
  ctx.translate(1920,0)
  ctx.scale(-1,1)
  poser(1920,0,-1,()=>defile(ctx),1)
  ctx.restore()
  col(ctx)
  for(const [x,y,a,b] of [[85,450,27,10],[626,304,23,9],[1220,367,11,5],[580,733,15,5],
    [1360,266,25,11],[1830,442,22,10],[502,591,21,9],[1414,581,17,6],[431,603,8,3],[1443,575,8,3.8],
    [1305,699,9,3],[825,245,16,6]])creux(x,y,a,b,false,a>19)
}

module.exports={terrasses}
