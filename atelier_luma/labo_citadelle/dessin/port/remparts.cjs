const {poser,forme,ligne,v,h,gradient,masque,lumiere}=require('../chaines/pinceaux.cjs')
const {plateau}=require('../chaines/basalte.cjs')
const {facade}=require('./viaduc.cjs')
const crenelage=require('./creneaux.cjs')

// Joints discrets sous les socles. Deux rangs ne partagent jamais le
// même alignement, les dalles grandissent avec la profondeur.
function pavage(x,y,w,b,k){
  let graine=13+x*37
  const r=()=>{graine=(Math.imul(graine,1664525)+1013904223)>>>0;return graine/4294967296}
  const dx=76*k,dy=20*k
  let ancien=[]
  for(let j=0;j<=b/dy+3;j++){
    const rang=[]
    for(let i=0;i<w/dx+5;i++)rang.push([x+(i-2+.44*(j%2)+.32*r())*dx,y+(j-1+.35*r())*dy])
    if(j)for(let i=1;i<rang.length-1;i++){
      const a=i-(j%2), [u,t]=rang[i]
      const pts=[ancien[a],[u-dx*.5,t-5*k],rang[i],rang[i+1],[u+dx*.87,t-8*k],ancien[a+1]]
      const c=['b575ed','3d237a','43308b','dc75ed','8974ec','242175'][Math.floor(r()*6)]
      forme(pts,gradient(u,t,u+dx*.4,t-dy,c+'ee',c+'60'),.10+r()*.083)
      ligne([rang[i],[u-dx*.5,t-5*k],ancien[a]],'331260',1.45*k,.22)
    }
    ancien=rang
  }
}
// La même ligne de points donne le bord lumineux et le mur en retrait.
// Le signe de la profondeur indique si l'on voit son dos ou sa face.
function parapet(pts,hauteur=22,profondeur=9){
  const avant=profondeur>0
  const a=pts.map(([x,y])=>[x,y+profondeur])
  const z=pts.map(([x,y])=>[x,y+hauteur+Math.max(profondeur,0)])
  const b=avant?a:pts
  const mur=[...b,...z.slice().reverse()]
  poser(4,avant?12:5,1,()=>forme(mur,'160c42',avant?.55:.35))
  forme(mur,'271247')
  for(let i=0;i+1<pts.length;i++){
    const [x,y]=b[i],[X,Y]=b[i+1]
    forme([b[i],b[i+1],z[i+1],z[i]],avant?
      h(x,X,...(i%3?['7f2c77','682775','55226a']:['853071','672570','512069'])):
      v(y,Math.max(y,Y)+hauteur,'52267d','331c66','2f1e68'))
    if(i>0)ligne([b[i],z[i]],'210e40',1.65,.58)
    forme([pts[i],pts[i+1],a[i+1],a[i]],
      v(Math.min(y,Y)-Math.abs(profondeur),Math.max(y,Y)+Math.abs(profondeur),
        ...(avant?['ac4696','de588f','ad3880']:['ff9a79','c0468d','7e337c'])))
    if(i>0)ligne([a[i],pts[i]],'701947',1.5,.57)
  }
  ligne(a,avant?'fb6993':'ff9982',2.24,.94)
  ligne(pts,avant?'ff7b99':'de5b9c',1.27,.85)
}
// Le dos du sol et le pied du parapet partagent les mêmes points.
const ouest=[[51,326],[63,313],[118,296],[183,285],[263,280],[337,273],[399,273],[474,276],[527,287],[575,299],[601,307],[642,319],[652,325]]
const est=[[754,338],[784,322],[827,317],[855,307],[903,304],[946,318],[1000,325],[1055,327],[1116,312],[1167,308],[1225,309],[1284,313],[1342,322],[1397,336],[1450,362],[1495,375]]
const dos=rang=>'L'+rang.slice().reverse().map(pt=>pt.join(' ')).join('L')
function haut(){
  // Laisser le ciel libre sous la portée même lorsque le viaduc est masqué.
  masque('M0 219H1672V804H1173V451L1033 455L610 544V843H0Z',bastions)
}
function bastions(){
  // Murs extérieurs et flancs entre les deux niveaux.
  plateau([[51,356,5,72,525],[64,378,1,81,542],[104,399,2],[145,417,0],[221,419,1],[259,431,0],[313,434,3],[384,438,1],[403,416,3],[455,415,0],[488,412,4],[492,408,1],[523,404,3],[540,398,1],[565,391,3],[629,391,1],[734,401,0],[832,406,1],[902,406,2],[945,414,1],[960,408,3],[1009,406,1],[1043,402,0],[1062,391,3],[1216,377,0],[1388,375,1],[1497,398,3],[1543,415,4,1544,585],[1577,395,3,1558,579],[1584,366,1,1578,484]],
    'Q1544 350 1495 375'+dos(est)+'L751 350L727 355L680 349L652 339'+dos(ouest),212,
    {recul:101,eclat:[241,409,272,81],detail(){pavage(50,263,1500,198,.88)}})
  ligne('M262 431L313 434L381 438L402 417L454 415L488 412Q515 408 523 404L543 399',h(268,542,'e868b3','d460aa','9e55ac'),2.1,.64)
  lumiere(271,421,117,25,'ef67a4',.24)
  // Les deux dalles sous la diagonale restent continues derrière la corniche.
  plateau([[527,474,4],[571,477,0],[612,482,1],[633,487,0],[695,487,3],[714,481,0],[774,485,3],[836,475,1],[929,472,0],[992,464,1],[1086,458,0]],
    'L1086 431Q1008 465 847 436Q688 403 527 474',92,
    {recul:46,detail(){pavage(510,415,572,80,.92)}})
  plateau([[972,463,3],[1128,473,1],[1178,508,3],[1204,516,4],[1241,540,0],[1312,553,3],[1356,551,1],[1413,539,3],[1485,499,4],[1518,446,0],[1532,424,3]],
    'L1510 406Q1415 349 1321 336L1174 338Q1036 351 972 463',224,
    {recul:46,eclat:[1350,487,203,60],detail(){pavage(980,327,589,240,.98)}})
  lumiere(1313,473,158,43,'e478e6',.175)
  // Crénelage arrière continu, interrompu à l'entrée de l'épingle.
  parapet(ouest,24,-6)
  crenelage.serre()
  parapet(est,21,-5)
  crenelage.horizon()
  forme('M655 339L680 349L728 356L752 350L753 370L650 365Z',v(324,370,'83488e','593994','513892'))
  ligne('M659 341L681 350L727 355L752 351','ff957e',1.8)
  // Avancée de la petite tour d'amarrage.
  plateau([[1494,370,2],[1505,380,2],[1544,389,3],[1557,381,1],[1574,376,0],[1584,366,1]],
    'Q1546 339 1494 370',30,{recul:16,rose:'M1494 370L1505 380L1544 389L1557 381L1574 376L1584 366'})
  forme('M1495 374L1506 381L1544 389L1545 415L1508 410L1495 399Z',h(1495,1545,'da4783','91317b','732473'))
  forme('M1545 388L1581 368V397L1545 416Z',h(1545,1581,'471b59','682476','42206b'))
  ligne('M1495 374L1506 381L1544 389L1555 382L1581 368','ed5993',2.2)
  ligne('M1555 382L1555 411','371644',3.5)
  crenelage.balcon()
  crenelage.virage()
  parapet([[1077,422],[1110,407],[1144,390]],27,7)
  crenelage.merlon([1109,377,1139,370,1157,375,1124,384],[1107,426,1123,430,1158,419],'biais',2.92)
  crenelage.merlon([1079,399,1108,393,1124,403,1089,407],[1076,430,1088,435,1123,431],'biais',2.77)
}

function quai(){
  masque('M93 621L125 581L174 556L326 478H1672V970H131L103 839L98 793L89 772L86 728L75 702L87 633Z',()=>plateau([[72,687,5,96,855],[101,709,2,116,897],[154,736,3],[206,744,1],[224,763,4],[269,776,0],[322,781,1],[390,781,3],[493,778,0],[625,779,1],[748,773,4],[887,780,1],[981,782,3],[1068,796,2],[1110,819,1],[1160,847,3],[1214,834,0],[1311,814,4],[1436,823,1],[1538,806,0],[1607,784,3],[1650,757,1]],
    'Q1650 684 1458 661Q1288 591 1016 674L574 669L514 665Q488 646 470 647L507 630L510 596L538 586L557 585L588 572L601 517Q387 465 151 566Q70 601 72 687',
    233,{recul:194,eclat:[631,759,633,63],detail(){pavage(64,488,1610,385,1.10)}}))
  // Replat de l'épingle. La corniche s'enterre dans son parapet.
  forme('M415 616L552 574L624 566L633 673L503 673Z',h(470,622,'392369','2c1756','1a0e44'))
  forme('M508 590L538 581L588 558L603 566L584 581L555 586L510 596Z',v(558,596,'562775','352061'))
  forme('M510 592L538 581L554 587L510 594Z',h(510,554,'ba4594','6d3285'))
  ligne('M510 592Q524 586 538 582L554 587','c04f98',1.55)
  crenelage.merlon([539,564,570,557,587,563,554,572],[537,584,553,588,588,581],'retour',2.54)
  crenelage.merlon([586,549,598,544,636,545,596,557],[587,665,595,668,631,666],'retour',2.86)
  forme('M595 607L631 603V667L596 668Z',v(605,668,'27114b10','28144f','231446'))
  ligne('M631 605V669','5c2a72',1.19)
  forme('M358 650L510 579L524 616L552 663L515 676Z',h(388,559,'623fa4','492d80','24154f'))
  const dalle='M281 634Q413 680 493 653Q550 648 544 640L530 630L537 609L513 592L490 567L392 546L212 600Z'
  masque(dalle,()=>{
    forme(dalle,h(310,542,'6348ab00','684cb1','7249ba'))
    pavage(291,540,275,122,1)
  })
  forme('M293 615Q338 651 418 650L446 654L488 653Q510 656 524 664L577 668L638 666L655 670L635 687H259Z',v(638,687,'7148b700','6c47b3','7049ba00'))
  masque('M317 629Q353 658 487 653L519 666L636 669L654 695H303Z',()=>pavage(307,632,304,68,1.08))
  ligne('M638 670L1016 674L1054 661',h(637,1050,'dc6095','eb7eb1','ff748a'),2.1)
  crenelage.epingle()
  forme('M1015 674L1030 670L1036 657L1054 651L1078 664L1070 677Z',h(1018,1075,'d8548c','8d3e91','612980'))
  ligne('M1015 674L1030 670L1036 657L1054 651','ff8c8a',2.4)
  parapet([[1058,660],[1086,651],[1142,642],[1207,636],[1281,627],[1350,623],[1396,624],[1467,635]],18,-8)
  forme('M1031 675L1036 658L1055 652L1074 658V676Z',h(1032,1074,'93378b','56287d'))
  forme('M1036 658L1054 652L1074 658L1053 662Z',h(1036,1074,'ff7890','cb4294'))
  forme('M1430 630L1476 629Q1575 654 1636 735L1650 756Q1577 703 1461 682Z',v(634,695,'462273','382074'))
  forme('M1422 608Q1493 610 1589 676L1566 686Q1499 655 1424 639Z',v(622,680,'441963','522276','392069'))
  ligne('M1430 611Q1511 623 1571 673','c24691',3.4,.74)
  crenelage.proue()
  parapet([[359,758],[458,760],[470,762],[574,762],[657,763],[747,762],[811,765],[885,769],[966,772],[1065,777],[1093,782],[1110,804],[1145,816],[1189,813],[1232,806],[1293,799],[1332,798],[1416,806],[1495,803],[1560,791],[1620,765]],23,10)
  facade()
  crenelage.bornes()
  crenelage.facadeQuai()
  plateau([[1105,809,2],[1119,819,2],[1154,827,3],[1204,823,0],[1215,814,1]],
    'L1188 785L1137 779L1118 791',43,{recul:22,rose:'M1105 809L1119 819L1154 827L1204 823'})
  forme('M1105 805L1118 814L1151 823L1152 867L1105 857Z',h(1105,1151,'b33476','982c72','712568'))
  ligne('M1105 857L1105 805L1118 814L1151 823L1202 822','ea5187',2)
  forme('M1151 823L1206 822L1214 817V855L1182 866L1151 867Z',h(1151,1214,'642475','461c63'))
  forme('M205 756L243 765L244 798L218 795Z','2e154b')
}
module.exports={haut,quai,retours:crenelage.retours}
