// Deux poches d'eau derrière la serre puis une source au bord sud-est.
// Les trois sont intérieures aux lacets, sans franchissement de voie.
const {forme,ligne,v,h,gradient,masque,ovale,lumiere,hasard,plaque,etoile,flou}=require('../pont/glace.cjs')
const {marche,pli}=require('./falaises.cjs')
const ouest='M399 478C437 461 481 448 521 448C557 448 560 455 538 475C498 511 545 526 531 545C523 557 477 549 452 540C429 532 418 512 425 495C430 480 406 486 399 478Z'
const est='M1052 438Q1094 413 1125 424C1145 432 1102 447 1121 471C1141 494 1185 472 1197 503C1205 524 1173 539 1144 534C1097 526 1083 504 1077 480Q1073 451 1052 438Z'
const source='M1326 729C1365 690 1439 698 1515 689C1535 686 1582 668 1575 697C1567 727 1517 729 1500 755C1492 766 1498 780 1486 781L1376 777Q1365 760 1332 748Q1317 744 1326 729Z'

function bassin(s,x,y,l,b,rive,arc){
  const r=hasard(y)
  forme(s,v(y,y+b,'132979','005bb7','029dda','03dbef','45eaf7'))
  masque(s,()=>{
    lumiere(x+l*.35,y+b*.74,l*.72,b*.64,'00ffe1',.58)
    for(let i=0;i<36;i++){
      const u=x+l*r(),t=y+b*r(),w=l*(r()*.12+.02)
      forme([[u-w,t],[u,t-1.6],[u+w,t],[u+2,t+1.5]],r()>.5?'0053a9':'96fffb',.06+r()*.21)
    }
    const lueur=h(x+l*.13,x+l*.96,'4ce9ff00','46ffbf','aaffdf','beffeb00')
    flou(7,()=>forme(arc,lueur,.66))
    forme(arc,lueur,.73)
    ligne(arc,lueur,1.3,.9)
    // Reflets des prismes du fond, coupés avant le bord proche.
    for(let i=0;i<13;i++){
      const u=x+r()*l
      forme([[u,y],[u+r()*26,y],[u+3,y+b*r()*.86]],v(y,y+b,'588eff','b0fff800'),r()*.36+.09)
    }
    forme(rive,v(y+4,y+b*.46,'32489d','0087dc','3ff6ff'))
    masque(rive,()=>{
      for(let u=x-15;u<x+l;){
        const w=r()*17+3,d=(u-x-l*.5)*-.24
        forme([[u,y-12],[u+w,y-12],[u+w+d,y+b],[u+d,y+b]],r()<.48?'0042aa':'8afcfd',r()*.34+.12)
        u+=w
      }
      ligne(rive,'adffff',1.8,.87)
    })
    ligne(s,v(y,y+b,'5082ff','84f9ff','c4ffff'),3.1)
  })
  ligne(s,v(y,y+b,'ffffff','ccedff','fff6fb'),3.9,.95)
}
function bassins(){
  pli('M353 480C416 437 481 426 532 437Q587 449 545 482','Q545 434 466 454Q385 475 353 480',433,483)
  bassin(ouest,380,438,180,118,
    'M345 414H579V448C529 453 567 483 507 474Q456 464 438 498Q418 519 342 501Z',
    'M533 483C441 471 399 533 549 543C435 526 455 490 533 483Z')
  plaque(487,498,20,5,3,7)
  plaque(502,507,9,3,2,24)
  etoile(462,486,4)
  pli('M387 522Q455 553 495 550C535 546 539 520 553 516','Q558 578 481 555Q435 549 387 522',527,559,false)
  bassin(est,1030,421,173,113,
    'M1018 402H1173L1167 474Q1103 497 1109 458Q1102 444 1021 462Z',
    'M1098 477C1147 498 1231 506 1122 536C1201 504 1118 502 1098 477Z')
  plaque(1126,511,14,4,2,85)
  plaque(1147,516,8,2,2,44)
  etoile(1169,501,5)
  pli('M1085 517C1152 543 1183 542 1219 500','Q1189 576 1085 517',511,555,false)
  // Un repli étroit libère le bas de la courbe au voisinage du socle 18.
  marche('M1321 539Q1360 519 1408 535',
    'Q1393 529 1374 545Q1352 563 1321 539',528,551)
}
const nappe='M1352 755C1406 775 1468 762 1514 742Q1482 758 1486 801C1492 869 1505 911 1531 966L1354 962C1383 884 1388 806 1373 776Q1367 763 1352 755Z'
function cascade(){
  pli('M1256 756C1311 749 1332 692 1400 694Q1532 706 1622 631',
    'Q1585 693 1479 726L1256 756',683,750)
  bassin(source,1321,687,253,99,
    'M1291 656H1590V708C1557 725 1560 703 1524 712C1471 725 1453 695 1379 726Q1341 737 1303 750Z',
    'M1534 722Q1461 716 1394 769C1460 737 1495 726 1534 722Z')
  plaque(1472,732,26,6,4)
  plaque(1503,727,14,4,2)
  etoile(1392,719,5)
  forme('M1298 742C1325 734 1348 748 1370 749Q1381 751 1390 771Q1335 758 1298 742Z',v(739,773,'faffff','afdfff'))
  // Les rives s'écartent sous le seuil. Au premier plan, le rideau se perd
  // dans la brume lumineuse, bien avant la rangée de boutons de construction.
  forme(nappe,v(746,966,[0,'15f8e900'],[.11,'23f5e1'],[.32,'00accf'],[.67,'70faec'],[1,'60fdfe00']))
  masque(nappe,()=>{
    forme('M1341 739C1354 754 1379 753 1390 748C1422 741 1438 773 1477 749Q1514 730 1542 739V767Q1469 809 1413 779C1395 768 1385 778 1341 769Z',
      v(739,773,'33fffc00','8bffe5','38faee00'))
    ligne('M1363 759Q1397 757 1416 762C1457 773 1478 748 1516 749','deffff',2.6,.87)
    forme('M1368 771Q1420 747 1458 767C1477 771 1495 753 1529 750C1476 769 1491 820 1476 838Q1454 753 1447 789C1441 813 1436 836 1432 838Q1417 728 1401 795Q1399 799 1379 776Z',
      v(750,824,'ffffff','67fff5','12dee800'),.74)
    const r=hasard(831)
    for(let i=0;i<28;i++){
      const x=1375+117*r(),l=r()*7+.6,y=754+22*r(),dx=(x-1432)*.44
      const t=y+102+88*r()
      forme('M'+[x-5,y-11]+'Q'+[x,y]+' '+[x+l,y+38]+'Q'+[x+l,y+78]+' '+[x+dx,t]+'Q'+[x-l,y+96]+' '+[x-5,y-11],
        v(y,t,r()>.25?'c1fffb':'0050be','96fcfc00'),.73)
    }
    ligne(nappe,v(754,960,'f2ffff00','79fff8','9bffff','75ffff00'),7,.82)
  })
  forme('M1493 772Q1493 731 1551 720Q1611 698 1627 661C1623 722 1562 731 1548 752Q1511 774 1493 772Z',v(675,772,'a7ceff00','f9ffff','b2e0ff'))
  forme('M1514 744Q1566 727 1598 712C1558 721 1546 712 1514 744Z','fffbfe')
  lumiere(1429,903,167,119,'15eae7',.56)
  lumiere(1429,917,131,84,'baffff',.91)
  const r=hasard(82)
  for(let i=0;i<20;i++){
    const x=1350+r()*178,y=942-49*r(),a=r()*42+13
    ovale(x,y,a,.83*a,v(y-a,y+a,'d1ffff','92f8ff','67deff00'),.39+.31*r())
  }
  lumiere(1429,954,227,71,'67ceff',.85)
}
module.exports={bassins,cascade,ouest,est,source,nappe}
