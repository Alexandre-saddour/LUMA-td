const {Path2D,flanc,forme,v,h,gradient,ligne,masque,poser}=require('../../labo_desert/dessin/gres.cjs')

// Chaque marche relie deux courbes ouvertes de gauche à droite. Les pans
// d'ombre et le contrôle de dégagement partagent exactement le même masque.
function banc(p,x,y,arete,pied,sol,face,pans){
  const debut='M'+x+' '+y
  const paroi=new Path2D(debut+arete)
  // Les deux lignes se rejoignent à hauteur nulle aux extrémités.
  const contour=debut+arete+pied+'Z'
  p.fill(new Path2D(contour))
  const [, ,fin]=paroi.getBounds()
  // Dissoudre aussi l’ombre au bout des lèvres, pour éviter deux pointes
  // parallèles lorsque la hauteur de roche tend vers zéro.
  for(const [dy,op] of [[7,.12],[4,.15],[1.8,.22]]){
    poser(0,dy,1,()=>forme(contour,h(x,fin,'94153600','941536','941536','94153600'),op))
  }
  flanc(contour,face,pans)
  masque(contour,()=>{
    poser(0,3,1,()=>ligne(paroi,'f03f26',6,.44))
  })
  // Le glacis du dessus s’efface côté piste.
  const plateau=debut+arete+'V0H'+x+'Z'
  masque(plateau,()=>{
    ligne(paroi,sol,46,.37)
    ligne(paroi,sol,16,.91)
  })
  ligne(paroi,sol,2.4,.74)
}

function ouest(p){
  banc(p,69,488,
    'C161 548 189 458 296 449C339 446 355 470 416 442',
    'C352 474 388 526 300 513C220 502 177 600 69 488',
    h(70,416,'ff913200','ffd44f','ffbe44','ff902f00'),
    gradient(171,458,198,544,'ff742e','db3430','ab1937','fa692b'),[
      [149,189,511,-36,.19],[219,255,488,-18,-.21],[293,322,478,13,.16],[344,376,489,22,-.28]
    ])
  forme('M117 513C205 525 238 415 366 454Q278 433 209 500Q169 530 117 513',h(118,350,'ffde52','ffba3d','ff9231'),.58)
  // Dessous du virage supérieur. La pointe s'éteint entre les socles 13 et 17.
  banc(p,428,384,
    'C498 365 506 396 567 407Q657 424 681 390',
    'C650 425 631 460 559 437C502 421 492 381 428 384',
    h(428,681,'ffd95700','ffbf42','ffdb5b','ff924400'),
    h(441,673,'fa792d','ef3729','ae1838','eb4a2c'),[
      [505,533,400,21,-.19],[562,604,423,-12,.18],[630,661,418,-16,-.21]
    ])
  forme('M373 389C476 312 525 433 643 391Q598 407 532 375Q463 339 373 389',h(377,647,'ff8c2f00','ff9c36','ffcf5500'),.53)
  forme('M452 376C505 369 524 405 587 407Q521 409 487 385Q479 380 452 376',h(452,587,'ffda5c00','ffd760','ffdc5900'))
  // Banc inférieur échancré qui remonte vers le socle 3.
  banc(p,434,558,
    'C502 569 516 541 553 558C586 573 638 599 703 563',
    'C652 597 596 638 555 596C521 562 486 592 434 558',
    h(434,703,'ffb34300','ffd055','ffb739','ffae4300'),
    v(551,619,'ed4128','bd2330','fc7931'),[
      [475,506,573,11,-.17],[541,581,573,-14,-.24],[613,661,580,-27,.22]
    ])
}

function est(p){
  // La dune se retourne au fond de la boucle, sans marche au pied.
  forme('M1265 456C1344 446 1377 325 1535 394C1464 377 1420 401 1376 420Q1319 445 1254 459',gradient(1361,355,1382,437,'ff8033','e0372e','fd8630'))
  forme('M1265 456C1329 448 1392 339 1510 383Q1434 350 1362 397Q1313 433 1254 459',h(1254,1495,'ffcd4200','ffdd5d','ffa934'))
  banc(p,1544,452,
    'C1592 463 1592 426 1664 454C1728 477 1763 547 1860 468',
    'C1791 587 1712 565 1648 531C1588 500 1561 491 1544 452',
    h(1544,1860,'ffbc3d00','ffc23f','ff993b','ffdd62','ffb33900'),
    gradient(1598,448,1583,520,'ea432f','a81737','e5362b'),[
      [1547,1592,481,-18,.32],[1614,1636,490,-31,-.23],[1664,1717,495,-37,-.24],
      [1748,1809,517,-26,.21],[1814,1857,511,-25,-.28]
    ])
  forme('M1544 452C1585 454 1598 411 1659 446C1737 473 1786 537 1854 472C1762 559 1714 435 1612 447Q1570 458 1544 452',h(1544,1854,'ffa53800','ffc142','ffda59','ff9c3200'),.84)
  banc(p,1220,547,
    'C1289 582 1351 510 1404 548Q1424 566 1471 555',
    'Q1421 598 1377 580C1341 565 1261 612 1220 547',
    h(1220,1471,'ff963000','ffcf42','ffcf4f','ffb23b00'),
    v(537,595,'fc6031','cf2634','f6612d'),[
      [1266,1292,569,-19,-.18],[1356,1391,567,8,-.25],[1407,1441,577,-12,.24]
    ])
  forme('M1220 547C1294 573 1354 503 1400 545C1350 514 1287 582 1220 547',h(1218,1401,'ffd24e00','ffe457','ffb54300'),.86)
  forme('M1361 575C1391 578 1395 598 1456 566Q1419 596 1392 590Q1377 581 1361 575',h(1361,1456,'f9713200','ef5626','ee4e2a00'))
  // Promontoire du bivouac. Le dénivelé s'annule à l’approche du lacet.
  banc(p,1485,673,
    'C1554 641 1551 664 1619 629C1716 580 1761 643 1802 600',
    'C1754 669 1701 641 1634 681C1597 703 1559 681 1485 673',
    h(1484,1801,'ff9c3200','ffd54e','ffa22a','ffca4400'),
    gradient(1635,621,1650,681,'f44d29','bc2038','ff6828'),[
      [1542,1571,669,-33,.25],[1613,1657,653,-38,-.24],[1702,1742,627,-21,.31],[1759,1780,622,-32,-.24]
    ])
}

function hauteurs(p){
  ouest(p)
  est(p)
  banc(p,893,411,
    'Q916 421 945 413C967 405 992 435 1030 406',
    'C1002 458 969 431 945 441Q918 453 893 411',
    h(893,1030,'ffb53900','ffca52','ffd44f','ff982b00'),
    h(893,1030,'f77730','d52930','da332e','fa7a30'),[[925,949,421,12,-.14],[982,1002,426,-8,-.15]])
}
module.exports={hauteurs}
