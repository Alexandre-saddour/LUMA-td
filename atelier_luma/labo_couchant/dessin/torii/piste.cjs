const {poser,forme,ligne,v,h,masque,ovale,lumiere,patine}=require('../bambous/pinceaux.cjs')

// Les deux culées arrêtent le ruban. Sous la voûte, le lac reste visible.
const boucle=`M138 302 C285 349 394 273 559 296
 C693 319 760 378 753 428 C741 495 620 540 451 505
 C324 472 251 464 180 517 C87 599 334 638 569 614
 C773 595 757 522 939 527 L951 565
 C816 560 806 621 608 647 C320 675 90 646 92 545
 C95 486 200 423 397 452 C517 476 596 503 678 452
 C730 401 656 337 539 325 C393 309 303 371 136 338Z`
const arrivee=`M1120 515C1243 518 1269 487 1385 478
 Q1466 476 1462 451L1507 460C1512 506 1456 511 1378 513
 C1275 518 1249 555 1128 549Z`
const trace=boucle+arrivee

function piste(){
  poser(0,6,1,()=>forme(trace,'305c1d',.29))
  poser(0,2.4,1,()=>forme(trace,'f77c78'))
  forme(trace,v(290,657,'ffa6a9','ffafa8','ffabab','fea9a9','ffa8a8'))
  masque(trace,()=>{
    for(const a of [[463,310,88,18],[634,350,84,66],[722,451,66,85],[265,473,153,49],
      [454,484,58,25],[116,532,83,104],[342,640,137,19],[753,585,109,36],[1361,501,92,42]])
      lumiere(...a,'ffe0b9',.21)
    ligne(trace,v(295,638,'ffd8a1','ffdeb0','ffdaac','ffdaae'),10.4)
    ligne(trace,'fff6d0',1.55,.65)
    patine(96,295,1506,662,36,.024)
  })
}

function pont(){
  // Reflets, puis ombres des joues intérieures. Ne pas recouvrir l'or au milieu.
  for(const [x,y,s] of [[953,599,1],[1126,593,-1]]){
    poser(x,y,s,()=>{
      ovale(0,2,36,9,'00304c',.38)
      forme('M-16 0L12 0V55L-11 60Z',v(0,60,'b37a8100','e39688','cc858500'),.47)
      for(const [u,w,a] of [[-2,3,14],[0,10,14],[1,17,18],[-3,24,22],[1,35,15],[3,49,20],[1,58,9]]){
        ovale(u,w,a,3.8,h(u-a,u+a,'dc868344','d07e7e','baa6a0aa'),.62-w*.006)
      }
    },1)
  }
  forme('M931 534L1134 532L1122 594H1112Q1090 575 1080 553Q1014 521 970 580L965 599H950Q945 582 932 574Z',h(931,1128,'824148','96363d','743446','572e46'))
  forme('M961 575Q975 567 977 585L988 599Q977 607 954 599Z M1091 574L1114 593Q1098 603 1082 593Z','002c48',.65)
  const tablier='M920 516Q1015 449 1133 507L1149 534L1131 553Q1034 504 930 557Z'
  forme(tablier,v(487,540,'eba173','ffcc99','ffb292'))
  masque(tablier,()=>{
    for(const [x,y] of [[936,511],[963,502],[1006,493],[1059,491],[1091,499],[1119,505]]){
      ligne([[x,y],[x+10,y+29]],'c96750',1.5,.36)
    }
    ligne('M928 523Q1023 464 1135 515','ec6c54',3,.61)
    patine(922,490,1144,539,16,.018)
  })
  forme('M920 516C975 465 1075 469 1133 507L1136 516C1077 486 990 481 936 521L922 523Z',v(479,522,'ffca76','ee8d51','ef7c50'))
  ligne('M922 516C975 466 1075 470 1133 507','ffe8ae',4.6)
  ligne('M924 516C975 470 1075 472 1132 508','fff4d2',1.9)
  ligne('M937 521C997 480 1082 488 1136 516','be5742',1.9,.75)
  for(const x of [972,1008,1058,1101]){
    const y=482+.0029*(x-1032)**2
    ligne([[x,y],[x+2,y+12]],'d08054',1.45,.32)
  }
  // Les joints rayonnent de la même ellipse que l'intrados.
  const pt=(a,rx,ry)=>[1039-rx*Math.cos(a),596-ry*Math.sin(a)+3*Math.cos(a)]
  for(let i=0;i<8;i++){
    const a=i*Math.PI/8,b=a+Math.PI/8,m=(a+b)/2
    const arc=(r,t,y)=>pt(t,r,y).join(' ')
    const s='M'+arc(74,a,50)+'Q'+arc(75.46,m,51)+' '+arc(74,b,50)+'L'+arc(92,b,73)+'Q'+arc(93.8,m,74.44)+' '+arc(92,a,73)+'Z'
    const ton=v(524,600,i%2?'fca46d':'f79564','fba365','e87950')
    forme(s,ton)
    ligne(s,'bb5240',1.6,.73)
    ligne([pt(a,76,51),pt(a,91,72)],'bb503d',1.5,.69)
  }
  forme('M933 548Q1025 485 1139 534L1131 553Q1039 507 948 561Z',v(514,556,'ffb462','f59050','e47350'))
  ligne('M951 556Q1038 498 1129 553','bb523c',3)
  ligne('M946 543Q1031 489 1130 534','ffda8b',5.9)
  ligne('M947 540Q1030 487 1130 533','fff1c1',3)
  for(const [x,y,s] of [[927,541,1],[1152,535,-1]]){
    poser(x,y,s,()=>{
      forme('M0 0H32V58H22Q21 42 1 32Z',v(0,59,'ffa569','ef8b55','e9744a'))
      forme('M0 0L2 32Q8 34 14 42V-2Z',h(0,14,'f6ba80','ef9259','ee884e'),.51)
      ligne('M32 2V58','b35b42',2.4,.74)
      ligne('M3 21H29M7 34H30','ffaa71',1.7,.76)
      forme('M0 1L-3 -5L1 -8L25 -9L32 -3L32 0Z',v(-9,0,'fff1ac','ffc56f'))
      ligne('M0 1L-3 -5L1 -8L25 -9L32 -3L32 0Z','ffeec4',1.7)
      ligne('M1 0L31 -1','fff7d4',2.2)
    },1)
  }
}
module.exports={trace,piste,pont}
