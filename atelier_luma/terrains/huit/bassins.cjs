// Les deux anses sont en contrebas des boucles. Le niveau d'eau touche
// le pied des pans bleus, derrière les avancées des socles du premier plan.
const {Path2D,forme,v,h,gradient,ligne,ovale,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {rocher}=require('../jardin/ile.cjs')
const {ondes}=require('../jardin/eau.cjs')

function anse(zone,contour,levre,large,bas,x,y){
  zone.fill(new Path2D(contour))
  ligne(levre,h(x-189,x+188,'8e8cef','c08ced','b2e2ff','f2b4e6','a99af4'),15)
  ligne(levre,h(x-182,x+176,'c1befa','fff4dc','fff2e4','ffdfdd','debdf6'),8)
  forme(contour,gradient(x-11,y-47,x+7,y+44,'756cde','4a55c4','1349ad','04629d'))
  masque(contour,()=>{
    for(const [a,b,w,dx] of [[-171,-32,45,21],[-96,-57,61,-56],[-58,-22,47,19],[15,-37,43,-35],[96,-36,48,-34],[149,-13,62,38]]){
      const u=x+a,t=y+b
      forme([[u,t-24],[u+w,t-7],[u+w*.77+dx,t+61],[u+dx,t+58]],v(t-16,t+38,'9285ea','394dc5','123794'),.73)
    }
    poser(0,12,1,()=>ligne(levre,h(x-90,x+142,'ed9bf4','aceeff','ffe2de','b998ff'),9,.59))
    forme(large+'L1660 620H280Z',v(y-33,y+80,'0069c2','00bada','03e5e3','44ebec'))
    masque(large+'L1660 620H280Z',()=>{
      lumiere(x-48,y+42,143,52,'10ffff',.61)
      for(const [a,b,r] of [[-185,28,66],[-107,5,51],[-69,15,37],[-58,24,28],[41,11,45],[57,33,48],[86,42,55],[69,53,36],[152,32,31],[176,53,57],[-148,51,31],[14,38,47],[26,19,34]]){
        ovale(x+a,y+b,r,r*.084,h(x+a-r,x+a+r,'0089df00',a%2?'77ffff':'0074c7','8affff00'),.63)
      }
      forme(bas+'L1660 620H280Z','1a79bd',.76)
      ligne(bas,'3ce0f5',4.8)
    })
    ligne(large,h(x-120,x+122,'68fdfd','e7ffff','5bdffd','addeff'),2.3,.81)
    ligne(contour,'a5d6ff',3,.63)
  })
  ligne(bas,h(x-198,x+230,'cfccff','fff1ec','ffebda','d5d9ff'),3,.74)
}

function eau(zone){
  const rive='M407 426C447 408 452 421 486 408C515 395 542 390 588 393C678 400 733 431 757 449C785 472 822 467 840 510'
  const talus='M407 426C385 450 469 439 458 476C443 512 467 522 520 509C566 498 534 480 597 480C644 480 649 510 679 503C728 487 794 541 840 510'
  anse(zone,rive+'C794 541 728 487 679 503C649 510 644 480 597 480C534 480 566 498 520 509C467 522 443 512 458 476C469 439 385 450 407 426Z',
    rive,'M400 496C459 496 471 441 517 436C579 430 602 450 648 446Q701 438 746 471Q790 475 842 523',
    talus,607,444)
  const falaise='M1106 496C1157 456 1167 424 1254 405C1379 378 1466 395 1513 426'
  const cap='M1106 496Q1098 508 1151 502C1207 499 1218 472 1285 479C1383 493 1391 509 1449 480C1493 458 1439 451 1513 426'
  anse(zone,falaise+'C1439 451 1493 458 1449 480C1391 509 1383 493 1285 479C1218 472 1207 499 1151 502Q1098 508 1106 496Z',
    falaise,'M1087 535C1139 487 1225 468 1255 449C1287 429 1364 417 1400 432C1453 454 1477 454 1520 459',cap,1318,437)
  ondes(1252,466,25,4)
  rocher(1252,466,.4)
  rocher(1238,467,.19)
}
module.exports={eau}
