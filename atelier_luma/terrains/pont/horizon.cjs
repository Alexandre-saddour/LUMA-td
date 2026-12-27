const {poser,forme,ligne,v,h,lumiere,masque,ovale,etoile,plaque,hasard,flou} = require('./glace.cjs')

// Les draperies se replient dans le ciel. La lumière se diffuse vers le haut,
// avec des rayons verticaux plus courts et plus denses dans les retours.
function voile(points,ton,force) {
  const r=hasard(points[0][0]+732), courbe=[]
  for(let i=0;i<points.length-1;i+=3){
    for(let n=0;n<150;n++){
      const t=n/150,b=1-t
      const p=[0,1].map(j=>points[i][j]*b**3+3*b*b*t*points[i+1][j]+3*b*t*t*points[i+2][j]+t**3*points[i+3][j])
      courbe.push(p)
    }
  }
  const x1=courbe[0][0],x2=courbe.at(-1)[0]
  const eclat=h(x1,x2,ton+'00',ton,ton,ton+'00')
  flou(21,()=>ligne(courbe,eclat,40,force*.37))
  for(let i=1;i<courbe.length;i++) {
    const [x,y]=courbe[i],[u,t]=courbe[i-1]
    const fraction=i/courbe.length
    const a=force*(Math.sin(Math.PI*fraction)**1.17)*(.65+.037*r()+.11*Math.sin(x*.061)+.025*Math.sin(x*.23))
    const b=95+32*Math.sin(x*.033)+Math.sin(.12*x)*9+r()*12
    forme([[u-.45,t+5],[x+.45,y+5],[x+.45,y-b],[u-.45,t-b]],v(y-b,y+5,[0,ton+'00'],[.46,ton+'39'],[.88,ton],[1,ton+'00']),a)
  }
  flou(7,()=>ligne(courbe,eclat,12,.53*force))
  ligne(courbe,eclat,2.3,.16*force)
}

function aurore(){
  voile([[-245,142],[45,101],[82,3],[327,78],[461,119],[519,64],[633,-40]],'348efa',.68)
  voile([[217,169],[395,60],[479,183],[632,111],[712,73],[775,86],[887,105]],'18ffcf',.89)
  voile([[405,69],[494,134],[558,80],[620,26],[659,-11],[758,3],[790,-42]],'86fbfa',.46)
  voile([[1029,91],[1151,59],[1259,54],[1318,115],[1393,155],[1463,133],[1486,90]],'ce88ff',.72)
  voile([[1305,125],[1450,195],[1494,133],[1641,103],[1831,64],[1933,102],[2066,-34]],'13facd',.94)
  voile([[1078,175],[1136,66],[1300,174],[1420,-24]],'28f7ed',.84)
  voile([[1639,15],[1857,55],[1934,98],[2324,163]],'3e9bff',.46)
}

function cimes(){
  forme('M-440 203Q-167 172 32 192Q91 180 134 194L285 168L359 204L476 134L600 181L699 152L772 169L832 158L907 189L1000 217L1077 186L1128 165L1188 179L1393 119L1524 163L1638 144L1860 201L1959 184L2340 180V260H-440Z',
    v(138,256,'7ca9f9','427ee0','5598f4'))
  // Les deux versants cadrent la trouée du soleil.
  const dos='M-422 219C-287 185 -317 203 -180 177C-80 153 -96 208 64 211L210 188L336 123Q346 116 363 126L450 171L572 127C588 121 601 105 622 106Q637 109 651 122Q673 128 687 138C721 143 738 161 766 172Q802 166 838 188Q854 198 879 190Q894 189 913 201L977 224L1016 205Q1064 175 1082 187L1138 196L1247 127Q1265 112 1289 126L1418 183Q1448 171 1499 168L1592 129Q1618 115 1643 138Q1671 152 1700 151L1829 190Q1883 169 1960 166L2226 122L2350 171V274H-422Z'
  forme(dos,v(104,248,'2567c9','137fe8','124cb6'))
  masque(dos,()=>{
    forme('M119 216L352 104L462 163L608 71L629 101C578 124 622 142 590 141Q540 144 516 171L519 157Q467 166 429 198L366 151L346 128Q327 154 281 162Q258 180 119 216Z',h(210,603,'558af9','82c3ff','4799fc','ccdcff'))
    forme('M622 106C622 126 643 126 638 141Q629 142 598 173Q643 147 659 154L682 172L684 163L766 198Q797 208 819 215L886 205L997 238L936 147L635 82Z',v(109,194,'ffe9dd','9fc2fc','6d95ec'))
    forme('M608 106Q638 105 656 140Q655 130 690 148Q682 132 753 170L777 187L909 209L960 219L860 121Z',h(618,873,'fff0d4','ffd2af','ffbfa2'))
    forme('M1003 211Q1045 197 1080 203L1132 208Q1144 201 1189 192C1212 184 1216 153 1259 158L1289 130L1336 143L1402 169L1267 90Z',v(126,206,'ffecdb','ffbaaf','89b4fb'))
    forme('M1179 183Q1243 120 1264 124Q1246 134 1253 143L1263 137L1254 150Q1211 150 1179 183Z','fff6dd')
    forme('M1264 119L1317 172L1310 158Q1368 182 1394 206L1463 186Q1538 179 1585 156Q1602 157 1607 124C1661 145 1621 150 1659 157L1770 170L1567 80Z',h(1281,1643,'6b9bff','3791f9','a8d5ff','ffdfcd'))
    ligne(dos,h(460,1410,'78ccff','ffd99c','fff1aa','ffce98','c6eeff'),4.5,.92)
  })
  forme('M-420 221Q-118 213 54 230Q337 180 464 211Q652 163 714 198Q751 212 790 206Q851 203 872 218Q917 211 975 224Q1027 208 1071 205Q1154 217 1211 189Q1321 196 1487 221Q1620 154 1770 206L2011 188L2324 221V250H-420Z',
    v(181,241,'2f6fd6','3174de','1f57bb'))
  lointain()
  lumiere(961,224,360,92,'ff9c99',.51)
  lumiere(961,218,191,67,'ffca76',.86)
  lumiere(961,222,102,37,'ffefaa',.73)
  forme('M905 200A56 56 0 0 1 1017 200L1017 212Q960 221 905 207Z',v(169,224,'ffffd8','ffef95','ffcb7a'))
}

function trainOr(y,fin,w,frequence){
  const r=hasard(y*7)
  lumiere(962,(fin+y)/2,w*2.15,(fin-y)*.67,'ffad66',.34)
  for(let t=y;t<fin;t+=(.32+r())*frequence){
    const l=w*(r()*.81+.29),b=1.3+frequence*r()*.23
    const x=960+w*(r()-.5)+Math.cos(t*.052)*11
    forme([[x-l*1.6,t+.45],[x-l*.45,t-b*.9],[x+l*.31,t-b],[x+1.6*l,t],[x+l*.11,t+b],[x-l*.28,t+b*.89]],
      h(x-l*1.5,x+l*1.5,'ff840000','ffb536af','fff694','ffbd3dd9','ff8c2900'),.72+r()*.28)
    if(r()>.63)ovale(x,t,l*.26,b*.67,'fffbc3',.91)
  }
}
function mer(){
  forme('M-410 238H2330V1080H-410Z',v(238,1080,[0,'548de8'],[.065,'006fbe'],[.235,'004794'],[.42,'064594'],[.63,'03266d'],[.9,'006fc7'],[1,'1483d6']))
  const r=hasard(321)
  for(let i=0;i<1350;i++){
    const x=-400+2720*r(),y=238+840*r(),w=(.24+r())*(21+y*.049)
    forme([[x-w,y],[x-w*.25,y-1.6],[x+w,y],[x+w*.1,y+1.7]],h(x-w,x+w,'10d7ff00','54eaff','40ccff00'),r()*.15+.04)
  }
  lumiere(961,241,247,83,'ff9960',.7)
  ligne([[-402,238],[2327,238]],h(578,1350,'b4ffff40','ffc293','fff9bd','ffc290','b7ffff24'),2.3,.83)
  trainOr(239,410,53,9)
  trainOr(410,634,31,16)
  trainOr(845,1069,67,12)
  // Le dessin bleu-vert dans l'eau n'a pas de contour continu comme la piste.
  const s='M1112 262C745 321 990 323 887 395C822 441 999 508 908 587Q891 633 1090 645'
  for(const [w,b,a] of [[56,24,.25],[27,10,.31],[12,4,.34]])flou(b,()=>ligne(s,v(254,654,'75fefe00','00ffcb','07f4f4','24ffa8','06f5ec00'),w,a))
  for(const p of [[805,263,60,8,7],[760,285,87,15,10],[1085,251,63,8,7],[1120,292,52,10,7],[1023,319,37,8,4],[886,339,52,10,7],[884,370,19,6,3],[1018,400,40,9,6],[915,448,27,6,6],[979,570,21,5,4],[922,602,49,10,6],[1022,623,32,8,5],[1112,882,86,17,9],[848,883,54,10,8],[874,932,122,29,12],[1068,977,96,23,17],[821,997,49,12,10],[1041,902,48,10,7],[358,866,54,10,9],[270,920,123,23,17],[1536,874,118,23,14],[1614,918,59,12,8],[1852,718,98,19,12],[180,783,76,15,12]])plaque(...p,p[0])
}

function horizon(){
  forme('M-410 0H2330V1080H-410Z',v(0,240,'060d43','072a94','105fdb','339ff5'))
  lumiere(961,224,557,179,'fc76b8',.97)
  lumiere(961,210,357,131,'ff947c',.97)
  lumiere(961,212,218,86,'ffd576',.95)
  lumiere(961,213,122,107,'ffef8a',.67)
  aurore()
  const r=hasard(712)
  for(let i=0;i<420;i++){
    const x=r()*2720-405,y=r()*198
    if(Math.abs(x-960)<162 && y>127)continue
    if(i%11===0)etoile(x,y,2+r()*3.5)
    else {const k=.45+1.1*r();ovale(x,y,k,k,'e7f7ff',.38+.58*r())}
  }
  cimes()
  mer()
  for(const [x,y,w,b] of [[-132,267,403,28],[168,251,146,11],[1875,261,231,20],[2069,299,290,43]])banquette(x,y,w,b)
  nuees()
}

// Lointain lavé de bleu. Quelques plaques basses et un bois en silhouette
// donnent une échelle aux sapins proches, sans charger l'axe du soleil.
function banquette(x,y,w,b){
  ovale(x,y+b*.61,w*.53,b*.43,'478ff1',.58)
  forme([[x-w/2,y],[x+w/2,y],[x+w*.48,y+b*.55],[x+w*.25,y+b*.84],[x-w*.44,y+b*.61]],v(y,y+b,'568fea','2399d9'))
  forme(`M${x-w*.5} ${y}q${w*.22} ${-b*.73} ${w*.44} ${-b*.41}q${w*.33} ${-b*.59} ${w*.56} ${b*.41}q${-w*.47} ${b*.27} ${-w} 0Z`,v(y-b*.83,y+1,'ffd8db','98c8ff'))
}

function lointain(){
  const r=hasard(629)
  const niveau=x=>231-9*Math.sin(x*.019)-6*Math.sin(x*.044)-23*Math.min(1,(Math.abs(960-x)-138)/233)
  for(const [a,b] of [[-408,804],[1116,2328]]){
    for(let x=a;x<b;x+=5+r()*14){
      const base=niveau(x)+5
      const l=(.38+r()*.68)*Math.max(0,Math.min(1,(Math.abs(x-960)-158)/160))
      poser(x,base,l,()=>{
        forme('M-18 0L-8 -15L-14 -14L-5 -28L-9 -26L0 -47L9 -27L5 -28L14 -13L8 -15L18 0Z',v(-46,1,'446ccb','114295'),.83)
      })
    }
    const s=`M${a-22} 248L${a-22} 225`
    let courbe=s
    for(let x=a;x<=b+16;x+=5){
      const y=niveau(x)
      courbe+=`L${x} ${y}`
    }
    forme(courbe+`L${b+53} 248Z`,v(176,240,'609bfe','427ada','1c58b4'))
  }
}
function nuees(){
  const dos='M-422 818Q-369 758 -303 792C-273 705 -200 713 -174 774Q-121 731 -80 772Q-47 730 -3 788C54 764 101 797 111 850Q137 838 162 864C214 847 246 891 256 932C307 887 358 941 374 992Q426 970 454 1041Q493 1028 538 1088H-422Z'
  const est='M1266 1090Q1343 1008 1399 1038Q1457 968 1514 996Q1540 921 1594 935C1615 908 1640 906 1678 918C1696 870 1745 875 1776 889Q1793 827 1842 841C1861 782 1923 738 1983 782C2018 725 2104 801 2127 842Q2196 812 2210 846Q2275 801 2342 815V1100Z'
  for(const s of [dos,est]){
    forme(s,v(769,1065,'e4f6ff','8ddfff','49acfe','2e88f9'))
    poser(0,12,1,()=>forme(s,v(767,1049,'7cc9ff','3994fb','126cdf')))
  }
  forme('M-416 861Q-330 745 -251 884C-217 841 -165 850 -146 898Q-100 826 -39 862C32 763 128 872 113 929C155 892 218 921 221 977Q255 968 263 1002Q303 962 370 1018Q447 984 458 1102H-416Z',
    v(814,1101,'81deff','459ff9','0566dd'))
  forme('M1397 1091Q1458 1013 1524 1055Q1553 998 1625 1012C1644 953 1731 921 1761 969C1772 897 1825 873 1858 895C1860 840 1956 814 2000 903Q2123 828 2167 919Q2251 865 2340 884V1109Z',
    v(848,1092,'70caff','3e91f6','0a62d8'))
}

module.exports={horizon}
