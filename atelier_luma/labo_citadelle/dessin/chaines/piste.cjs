const {poser,forme,ligne,v,h,lumiere,ovale,masque,patine}=require('./pinceaux.cjs')

// Les deux lacets se prolongent jusque sous les piliers. La bande sur
// la travée appartient à l’ouvrage et disparaît avec lui.
const ouest=`M465 363C349 368 346 357 270 344
 C160 325 53 362 50.5 431
 C48 496 129 527 210 532
 C298 540 353 529 402 567
 C475 624 459 734 367 722L347 704L304 717
 C317 764 402 773 452 731
 C511 682 507 582 437 532
 C381 491 307 502 219 494
 C155 488 104 471 104 431
 C105 384 177 362 254 374
 C314 383 332 401 465 395Z`
const est=`M1157 363C1248 362 1255 368 1297 396
 C1359 438 1439 398 1502 443
 C1557 483 1549 563 1422 577
 C1351 585 1309 585 1271 617
 C1233 651 1262 696 1338 701
 C1411 706 1442 695 1497 721L1474 754
 C1405 743 1299 759 1239 718
 C1171 672 1190 592 1320 561
 C1389 545 1443 555 1477 516
 C1498 491 1475 459 1423 455
 C1365 449 1314 456 1268 422
 C1236 397 1217 395 1157 395Z`
function piste(){
  for(const s of [ouest,est]){
    poser(0,5,1,()=>forme(s,'20104d',.5))
    poser(0,2,1,()=>forme(s,'f65081'))
    forme(s,v(340,755,'fe8791','fe8a90','fc878b','fc878e','fe898c'))
    masque(s,()=>{
      ligne(s,v(337,760,'ffe5a7','ffc381','ffdb8d','ffe498'),7.05)
      ligne(s,'fff3ba',1.25,.84)
      patine(40,339,1543,760,25,.016)
    })
  }
}

// Le cadre de BuildSlot place son origine au centre de la croix.
function socle(){
  forme('M-53 0V12C-53 50 53 50 53 12V0Z',h(-53,53,'883156','552048','59235a','2e1645'))
  forme('M-53 11C-53 47 53 47 53 10V14C53 50 -53 50 -53 14Z','1c1334')
  for(const [x,y] of [[-48,12],[-33,22],[-10,27],[6,27],[28,24],[44,15]]){
    ligne([[x,y],[x,y+10]],'190f34',2,.52)
    ligne([[x+2,y],[x+2,y+9]],'d9627d',1.4,.28)
  }
  ovale(0,2,53,27.5,'321039')
  ovale(0,0,53,25.9,v(-26,26,'ffe06a','ffe692','ffac50','ffbb58'))
  ovale(0,1,44.2,21.8,'ffea98')
  ovale(0,0,43.6,20.8,v(-20,21,'160f3f','2d1f58','3d2869'))
  ligne('M-51 -6C-39 -27 -1 -26 14 -24','fff9c7',2)
  ligne('M-34 20Q-11 30 18 24','fff29b',1.8)
  for(const [y,col,k] of [[1,'130f38',9],[0,'ffcc49',7.4],[-.65,'ffef75',6.2]]){
    poser(0,y,1,()=>{
      ligne('M0 -8V8M-15 0H15',col,k)
      ovale(0,-8,3.8,2.4,col)
      ovale(0,8,3.8,2.3,col)
    })
  }
  ligne('M-14 -1L-5 -1M-1 -8V-4','fffdd4',1.8)
}
function ombre(){
  lumiere(0,12,49,20,'140932',.69,.55)
  ovale(0,10,42,18,'1a0c45',.45)
}
module.exports={ouest,est,piste,socle,ombre}
