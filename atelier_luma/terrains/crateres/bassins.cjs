const {Path2D,forme,ligne,v,h,gradient,ovale,lumiere,poser,pans,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// X, lèvre, point d'impact et largeur du rideau. Les mêmes mesures
// alimentent les reflets mobiles de la scène.
const cascades=[
  [231,80,219,94],[152,223,262,36],[192,266,310,48],
  [310,441,502,39],[1600,453,506,30],[312,737,791,73]
]

function chute([x,y,bas,w]){
  const b=bas-y
  poser(x,y,w/100,()=>{
    const rideau=`M-71 -9C-52 -7 -50 2 -50 22L-51 ${b}H52L49 23C48 -6 33 -12 -3 -12Z`
    forme(rideau,h(-53,51,'efffff','58f3ff','19d9f9','0095e0','02dbfe','87f5ff'))
    masque(rideau,()=>{
      forme('M-80 -19H70V28Q45 13 34 31Q25 17 20 24Q4 7 -10 23Q-23 13 -25 28Q-55 16 -72 38Z',v(-11,24,'58f9fc','f9ffff','a8fdff'))
      for(const [a,d] of [[-48,6],[-35,3.8],[-24,1.8],[-3,5.1],[12,2],[36,5],[45,3.1]]){
        const haut=a-23
        forme(`M${haut} -10Q${a} -7 ${a} 22L${a-1} ${b}H${a+d}L${a+d} 27Q${a+d} 0 ${haut+15} -10`,v(-11,b,'feffff','bbffff','72fbff'),.84)
      }
      forme(`M-54 ${b*.53}H56V${b}H-54Z`,v(b*.55,b,'005bf300','69efff'),.67)
      ligne('M-54 -5Q-35 5 -34 26M9 -7Q29 2 29 32M-35 -11Q-16 -5 -16 19','ffffff',2.8)
    })
    ovale(0,b+2,71,7,'7af8fa',.69)
    ovale(-3,b,58,4.2,'fbfffd',.93)
    for(const [a,r] of [[-45,8],[-32,12],[-12,14],[1,8],[18,13],[37,9],[48,7]]){
      ovale(a,b-r*.48,r,r*.79,v(b-r*1.35,b,'faffff','94faff','f8ffff'))
      if(b>48)ovale(a+6,b-r*1.8-7*Math.cos(a),r*.18,r*.22,'ecffff')
    }
  },1)
}

function bassin(x,y,a,b,prof){
  poser(x,y,1,()=>{
    const pan=`M${-a} 0Q${-a+4} ${prof} ${-a+22} ${prof+9}L${a-23} ${prof+5}Q${a+4} ${prof-2} ${a} 0Z`
    forme(pan,h(-a,a,'7774e3','b39cff','5264d4','2638aa','9182ef','dbbafa'))
    pans(pan,[
      ['8c8eee',[[a*.15,0],[a*.36,0],[a*.19,prof+8],[-9,prof+6]],.63],
      ['354cc0',[[-a*.55,0],[-a*.03,1],[-a*.3,prof],[-a*.61,prof+2]],.67]
    ])
    ovale(0,0,a,b,gradient(-a,0,a,0,'c3bcff','fff6e8','ffdbf3','fff5e0'))
    ovale(1,-2,a-14,b-6,v(-b,b,'0466c5','00c5e1','08ebde','3dfaf2'))
    ovale(-13,0,a*.6,b*.55,h(-a,a,'0872c3','00baf5','00a2b9'),.62)
    ligne([[-a*.72,1],[-a*.45,2],[-a*.29,1]],'8efff9',2.8)
    ligne([[a*.32,7],[a*.74,5]],'9cffff',2.7,.75)
  })
}

function moulin(ctx){
  const front='M-350 56C-104 29 -41 -4 150 22Q225 70 320 54C431 34 462 98 509 100Q599 81 631 128L602 206Q550 259 493 274L-350 531Z'
  forme(front,h(-111,607,'6167d8','2e4cca','132979','4464dc','4e52bc','7879ec'))
  pans(front,[
    [v(48,283,'746ce5','172d9b'),'M-121 13L96 17L76 148L-100 367Z'],
    [v(93,243,'b7a4ff','373fbe'),'M64 35L177 46Q201 102 103 162L63 250L7 236Z'],
    [v(36,188,'8e8fff','3440af'),'M174 51L213 28L173 226L83 256Z'],
    [v(49,191,'636bdd','293da8'),'M283 15L372 42L322 226L257 219Z'],
    [v(77,213,'8d8ffa','243dab'),'M346 48L442 52L378 259L374 159Z'],
    [v(72,196,'b7a6fd','4458d0'),'M447 57L514 70L457 142L444 232L418 173Z'],
    ['413fbc','M537 134L590 97L560 267H483Z',.58],
    [v(97,210,'b3b0ff','4a55cb'),'M604 90L635 123L588 255L578 182Z'],
    [h(371,630,'c3b4ff','ffd7ed','d5ceff','aeedff'),'M224 -24L760 -11L623 141Q566 149 536 126Q507 102 473 129Q399 75 372 88Q348 127 262 59Z'],
    [h(0,194,'acacff','ffe9ff','fff2e1'),'M-264 -64H236Q204 58 76 129Q-13 147 -50 200L-350 258Z']
  ])
  forme('M-330 259Q-165 158 18 174C81 175 66 138 144 123Q100 154 87 209L41 311L-330 412Z',v(130,311,'928cf2','3d51c5','122c88'))
  forme('M-334 70Q-180 88 -42 56Q66 -6 149 22Q200 20 289 47C333 64 365 71 418 58Q460 95 509 100Q581 74 631 128Q563 129 535 118Q483 106 470 124C416 73 334 113 299 84L197 62Q160 71 96 84Q49 121 -50 145L-333 234Z',h(-24,577,'8a7ced','fadcfa','cfc1ff','c5bfff'))
  forme('M-26 7Q199 3 260 48Q299 75 247 83L181 81Q144 52 3 54Z',v(10,83,'067fcf','04c6eb','51fbf6','d9ffff'))
  forme('M43 14Q163 23 200 56L222 78Q224 48 132 18Z','d9ffff',.83)
  ligne('M75 26Q182 17 246 65M117 25Q186 25 223 62M118 36Q179 44 185 72','ffffff',3.3,.91)
  // Sur écran large la source se poursuit à gauche derrière un éperon.
  forme('M-350 202C-165 189 -87 78 -24 87Q-74 111 -52 176L-103 308L-350 383Z',
    h(-275,-26,'7775ec','374cbb','a498ff','5756d9'))
  forme('M-329 91Q-150 178 -25 93Q-60 123 -130 185L-329 212Z',
    v(85,221,'8ca1ff','ffebf5','ae99fb'))
  const lit='M-332 305C-53 275 72 298 177 265Q225 209 327 216L399 283Q346 306 266 324Q191 336 104 349Q-118 396 -343 405Z'
  forme(lit,v(216,396,'0055bc','008fcf','00c7e1','09ecd5','78ffff'))
  forme('M-320 305C-52 291 186 293 268 257Q346 239 327 288Q236 284 219 315Q151 350 71 332L-320 386Z',h(-155,331,'415fe4','03d6e5','0088c5','014d9e'),.75)
  ligne('M-46 357Q90 321 129 342M206 322Q215 295 247 297M230 318L277 307','6ffff1',4)
  forme('M-246 254L81 208L174 263Q120 308 -34 326L-247 333Z',v(237,326,'625bd4','163e94'))
  bassin(188,210,101,25,48)
  bassin(108,255,124,27,42)
  for(const chuteDuBief of cascades.slice(0,3))chute(chuteDuBief)
  forme('M-310 302Q-98 222 -31 265Q-68 383 -149 403L-310 452Z',h(-218,-29,'808efa','334eb7','536de1'))
  forme('M-325 238Q-146 195 -31 265C-25 291 -203 288 -310 356Z',h(-277,-28,'8a7ced','cfbefe','fff1df'))
  ctx.fill(new Path2D(lit))
}

// Les deux cratères intérieurs sont vus par leur face avant, avec un
// petit ressaut à l'arrière qui alimente chaque vasque.
function lagon(ctx,x,y,sens){
  const contour='M-84 -4C-81 -55 -27 -75 15 -71Q73 -67 87 -25C108 14 65 54 28 62Q-90 87 -84 -4Z'
  ctx.save()
  ctx.translate(x,y)
  ctx.scale(sens,1)
  ctx.fill(new Path2D(contour))
  ctx.restore()
  poser(x,y,sens,()=>{
    poser(3,5,1,()=>forme(contour,'4a41aa',.47))
    forme(contour,h(-87,93,'938cf3','5e63d9','4450c6','798bfb'))
    pans(contour,[
      ['a1a0ff','M-101 -4L-63 7L-42 80H-70Z',.7],
      ['303bb3','M9 29L54 11L23 82H-5Z',.57]
    ])
    forme('M-84 -4Q-82 -64 -10 -72C60 -82 94 -31 92 -10Q90 50 6 50Q-81 51 -84 -4Z',
      gradient(-39,-58,17,51,'bcb5ff','f9ddff','ffe1f6','fffbec','babefe'))
    const creux='M-73 4C-78 -33 -52 -57 3 -60Q72 -60 80 -13C88 13 58 38 9 40Q-63 43 -73 4Z'
    forme(creux,h(-73,79,'6475e2','17329d','3146b3','4355ca','7d78e4'))
    pans(creux,[
      ['3747bc','M-56 -61L-24 -66L-49 14L-83 4Z'],
      ['242b9b','M22 -61L38 -52L21 23L-6 10Z',.8],
      ['8488ff','M43 -70H100L85 15L58 -14Z',.8],
      [v(-26,38,'0085c6','00b3e4','10ece3','65fff0'),'M-89 16Q-57 -25 21 -20Q64 -22 89 4V60H-89Z'],
      ['00aadb','M-62 24C-31 -24 72 -5 72 21Q56 24 46 32Q-9 12 -62 24Z',.68],
      ['b5ffff','M18 45Q63 20 80 3L87 29Z']
    ])
    ligne('M-79 -4Q-78 -59 -18 -68M-67 13Q-40 52 33 37','fff9f9',2.2)
    lumiere(17,18,59,25,'00ffdf',.67)
  },1)
}

function courant(){
  const lit='M238 785C251 714 347 713 369 766Q385 789 473 801C582 815 674 791 754 794C849 791 955 808 1053 844Q1289 895 1407 1124H-148Q-10 915 174 840Q222 822 238 785Z'
  const eau='M250 790C270 696 351 696 372 776Q373 801 449 809C555 826 652 805 756 805C878 804 968 823 1048 855Q1281 907 1374 1110H-118Q-29 939 198 834Q250 814 250 790Z'
  forme(lit,gradient(559,837,547,891,'f6dffe','ada1fc','e8cbff','fff6ee'))
  forme(eau,v(710,1098,'132262',[.13,'004cac'],[.25,'008cce'],[.45,'00d4dd'],[.66,'05adc7'],'00eae4'))
  masque(eau,()=>{
    forme('M276 788Q204 810 366 865C629 938 907 866 1105 1030Q800 907 560 966C350 982 346 870 85 867Z',h(155,893,'00bfc6','12e6df','00abe1','00f6e8'),.67)
    forme('M233 779Q350 821 444 835Q276 834 257 867L134 830Z','57f7f2',.55)
    forme('M557 814Q743 786 1011 830L1058 871C872 817 662 861 557 814Z','076abc',.39)
    forme('M824 885Q1083 887 1226 980C1068 927 944 914 824 885','34fff3',.65)
    const sources=[[312,794,1],[507,850,1.14],[796,869,1.29],[1080,941,1.91]]
    for(const [x,y,a] of sources){
      poser(x,y,a,()=>{
        forme('M-28 0L13 -3L37 1L4 5L29 10L0 14L39 16L12 21L-10 19L-5 14L-35 11L-12 5Z',v(0,21,'d7fff1','ffff9d','9bfff1'),.91)
        forme('M-23 27Q35 24 38 27L21 30L45 33L-4 35L-30 30Z','fff6a2')
        forme('M-5 38L17 39L4 42L-24 41Z','c9ffea')
      },a*.82,.046)
    }
    for(const [x,y,a] of [[292,830,46],[620,851,53],[416,878,61],[953,882,23],[893,922,55],[527,930,87],[675,983,59],[1115,992,57]]){
      forme([[x-a,y-2],[x+5,y-3],[x+a,y+3],[x+6,y+3]],'92ffff',.86)
    }
    forme('M230 801Q257 755 313 754Q347 754 393 797L376 679H242Z',h(258,367,'152c9e','0381d4','003690'))
    chute(cascades[5])
  })
  // Voûte ombragée jusque sous le front de roche, sans liseré de rive au plafond.
  forme('M213 805C230 680 381 674 382 775Q367 780 356 789Q366 708 284 738Q262 743 251 796Z',
    h(222,372,'162475','003692','0270c2','082389'))
  // Un rocher masque l'amorce du quai et rattache la rive à la grotte.
  const quai='M367 773Q380 754 455 759Q524 766 549 802Q489 816 413 809Q349 801 367 773Z'
  forme('M366 774L548 792L526 822L483 827L401 820Q360 815 366 774',h(366,528,'ad97ef','4d5fd9','203cb9','707ce5'))
  forme(quai,v(759,815,'7786ff','cfcdff','ffeee8','c7b1ff'))
  ligne('M366 775Q351 804 446 809Q495 815 546 802','fff1ea',2.5)
  forme('M-327 833Q-42 743 107 814Q184 833 244 899Q312 925 386 935Q518 1005 646 1148H-327Z',v(810,1140,'ffe3ef','f1c8fa','9388f8','373ec6'))
  forme('M-40 856C186 790 158 939 274 955Q493 1001 525 1141L-40 1144Z',v(841,1084,'8781ef','4554c8','14318a'))
}

function eau(ctx){
  lagon(ctx,346,485,1)
  lagon(ctx,1574,485,-1)
  for(const [i,x,y,w,b] of [[3,309,436,45,11],[4,1601,447,42,12]]){
    const p=new Path2D()
    p.ellipse(x,y,w,b,0,0,2*Math.PI)
    ctx.fill(p)
    bassin(x,y,w,b,16)
    chute(cascades[i])
  }
  courant()
}
module.exports={eau,moulin,cascades}
