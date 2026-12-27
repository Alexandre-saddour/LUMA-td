const {forme,ligne,v,h,ovale,lumiere,masque,poser}=require('../bambous/pinceaux.cjs')

// Deux rives séparées. Toute la portée est libre quand le pont est retiré.
const ouest=`M684 285L523 285C401 284 309 314 309 376
  C309 422 372 436 414 446C461 456 481 479 476 508
  C473 532 447 548 404 557C344 571 313 596 307 637
  Q304 664 255 664H132V708H255C324 708 363 691 369 643
  C372 616 389 603 438 591C513 575 540 544 540 499
  C540 451 504 424 444 411C402 402 373 391 373 374
  C373 349 425 324 523 324H684Z`
const est=`M987 285H1187C1327 285 1414 317 1414 375
  C1414 431 1348 446 1267 450C1170 455 1119 467 1119 503
  C1119 530 1158 544 1235 553C1327 563 1371 606 1354 665
  C1345 698 1351 706 1382 706H1456L1462 742
  C1437 754 1373 755 1343 747Q1268 728 1291 664
  C1310 615 1274 606 1208 596C1117 583 1056 564 1056 507
  C1056 445 1125 418 1241 412C1325 408 1355 397 1355 373
  C1355 343 1284 324 1189 324H987Z`
const trace=ouest+est
const points=[[309,676],[338,641],[358,600],[418,574],[464,558],[506,512],[486,455],
  [401,420],[344,375],[380,331],[461,308],[1183,304],[1264,308],[1377,392],[1344,416],
  [1294,427],[1234,432],[1107,467],[1091,515],[1141,557],[1199,571],[1262,583],
  [1317,614],[1326,646],[1321,703]]
function piste(){
  poser(0,8,1,()=>forme(trace,'38672a',.32))
  poser(0,3,1,()=>forme(trace,'f88970'))
  forme(trace,h(130,1462,'ffaeaf','ffa7ad','ffafb0','ffaeae','ffa9ac'))
  masque(trace,()=>{
    for(const a of [[449,306,135,25],[440,555,79,51],[267,679,119,23],[1190,304,168,26],
      [1362,392,46,74],[1135,467,86,57],[1346,719,101,43]])lumiere(...a,'ffe1cd',.16)
    ligne(trace,v(285,755,'ffdfbb','ffdbb3','ffdab7'),13)
    ligne(trace,'fff9da',2,.48)
    for(const [x,y] of points)ovale(x,y,6.35,3.8,'fb7396',x===1183||x===1264?.27:.76)
    for(const [x,y,k] of [[256,685,1],[572,304,.89],[1106,304,.89]]){
      const fleche=[[x-5*k,y-6*k],[x+5*k,y],[x-5*k,y+6*k]]
      ligne(fleche,'970f43',5.3*k)
      ligne(fleche,'b51250',4.2*k)
    }
  })
}

// Les deux lisses partagent la flèche du tablier. Chaque intervalle reste
// transparent pour laisser voir soit le ciel, soit le plancher cintré.
const sommet=836, demi=156
function arc(y,f=35){
  return 'M680 '+y+'Q836 '+(y-2*f)+' 992 '+y
}
function altitude(x,y){return y-35*(1-((x-sommet)/demi)**2)}
function rampe(y){
  for(const x of [743,801,871,929]){
    const b=altitude(x,y),prof=y>300?18:28
    forme([[x-4,b],[x+4,b],[x+4,b+prof],[x-5,b+prof]],h(x-5,x+4,'ec1740','bf0634','9c1036'))
  }
  ligne(arc(y+3),'8c0c39',7)
  ligne(arc(y+1),'dc123f',7)
  ligne(arc(y-1),'ff5956',4)
  ligne(arc(y-2),'ff9473',1.45)
}
function pilier(x,y,avant){
  const sens=x<836?1:-1
  poser(x,y,sens,()=>{
    const bas=avant?78:45
    forme(avant?'M-11 9H11L10 70L1 78C4 60 2 52 -11 48Z':'M-10 10H11V43L-11 40Z',h(-11,11,'fa2446','d30938','bb053b'))
    forme([[-10,9],[-8,10],[-8,bas-28],[-10,bas-29]],'ff655a')
    ovale(0,10,11,5,'8e0b31')
    ovale(0,9,10.8,4.1,'ff8918')
  },1)
  ovale(x,y,10.85,10,v(y-9,y+10,'ffdd0d','ffba03','e7760e'))
  ovale(x-2,y-2,7.6,6.5,'ffcb04')
  ovale(x-4,y-4.8,3,2.7,'ffffc5')
}
function pont(){
  forme('M680 333Q836 261 992 333V380C945 285 730 285 680 385Z',v(306,377,'441836','58123d','361939'))
  forme('M680 332Q836 263 992 332V357Q836 256 680 356Z',v(294,357,'c01046','9a1241','760f37'))
  rampe(258)
  for(const x of [680,991])pilier(x,245,false)
  const sol=arc(285)+'L992 332Q836 262 680 332Z'
  forme(sol,v(249,326,'ff9c81','ffc086','ff8473'))
  masque(sol,()=>{
    for(let i=-4;i<=4;i++){
      const x=sommet+i*30
      ligne([[x,altitude(x,285)],[x+1.6*i,altitude(x+1.6*i,332)]],'cb5350',1.8,.72)
      ligne([[x+2,altitude(x,285)],[x+2+1.6*i,altitude(x+1.6*i,332)]],'ffe1a3',1.45,.64)
    }
    ligne(arc(286),'d15144',9,.5)
    ligne(arc(328),'ffe69c',5,.51)
  })
  ligne(arc(285),'bd0d3d',5)
  ligne(arc(282),'ff555a',2)
  rampe(315)
  ligne(arc(337),'ac093a',10)
  ligne(arc(332),'c8083c',6)
  ligne(arc(330),'ff695d',3)
  for(const x of [680,992])pilier(x,291,true)
}
module.exports={trace,piste,pont}
