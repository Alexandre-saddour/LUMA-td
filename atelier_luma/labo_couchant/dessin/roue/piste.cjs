const {forme,ligne,v,h,gradient,ovale,lumiere,masque,poser}=require('../bambous/pinceaux.cjs')

const rive=`M119 568H399V607H119Z`
const sentier=`M543 565Q578 554 569 530
  C538 449 601 413 674 379Q730 353 750 308
  C793 209 979 216 1213 239C1340 253 1438 276 1439 340
  C1441 413 1329 425 1342 462C1351 507 1540 471 1540 583
  C1540 653 1468 681 1360 680L1317 680C1252 677 1244 716 1178 715
  Q1098 716 1074 692L1080 660L1187 662Q1233 641 1316 642
  C1415 644 1480 643 1480 584C1480 508 1279 543 1279 456
  C1279 401 1386 392 1386 341C1386 284 1270 279 1196 271
  C967 244 839 242 807 313C776 379 758 384 674 429
  C629 452 605 478 627 515C650 562 616 595 550 605Z`
const trace=rive+sentier

function piste(){
  // L'original a une piste unie. Le parapet rejoint le filet crème.
  poser(0,7,1,()=>forme(trace,'426b1b',.26))
  poser(0,2.4,1,()=>forme(trace,'ff8869'))
  forme(trace,v(226,715,'ffb6ab','ffb1a7','ffb4a8','ffaea9'))
  masque(trace,()=>{
    for(const a of [[423,590,129,20],[773,319,56,94],[622,476,62,70],[1430,342,58,98],[1474,619,93,82],[1090,280,192,60]])lumiere(...a,'ffe4c7',.23)
    ligne(trace,gradient(128,500,1510,420,'ffdfaf','ffd4a5','ffdfb4','ffd7a3'),11)
    ligne(trace,'fff6d8',1.8,.7)
  })
}
function borne(x,y,pommeau){
  poser(x,y,1,()=>{
    const bas=pommeau?35:66
    forme([[-13,0],[12,0],[13,bas],[-12,bas]],h(-13,13,'da7043','ee9350','fdaf53'))
    forme([[-12,18],[13,18],[12,bas],[-12,bas]],v(18,bas,'c7573f','e58951','c55b43'),.74)
    ligne([[-12,23],[12,23]],'b34b36',1.7,.64)
    ovale(0,0,13,6,'fff5ca')
    ovale(0,-1,12,5,'ffd67e')
    if(pommeau){
      ovale(0,-1,11,11,v(-12,10,'ffef97','ffcd55','ed8c28'))
      ovale(-3,-8,5,3.8,'fff7cf')
    }
  })
}
function pont(){
  ovale(476,651,82,9,'013753',.23)
  // L'ombre et le reflet s'en vont avec la maçonnerie.
  for(const x of [402,542]){
    forme([[x-12,649],[x+15,649],[x+13,679],[x-12,689]],v(651,689,'f98669','ffb27300'),.27)
    ovale(x,656,30,6,'003346',.35)
  }
  forme('M381 579Q468 519 562 573V654H520C523 590 422 593 423 654H387Z',h(390,549,'963e3b','9b4542','68293c'))
  forme('M405 643C409 577 537 584 542 644L529 654C513 588 429 594 416 654H403Z',v(603,654,'ab493b','e78a4c'))
  // Les bords de la chaussée se relèvent derrière les piles.
  forme('M390 565Q471 514 551 563V604Q471 555 390 611Z',v(545,597,'ffc071','ffab7b','ffac94'))
  for(const x of [416,452,491,530]){
    const y=542+.0038*(x-471)**2
    ligne([[x,y],[x+3,y+39]],'cf664a',1.7,.78)
  }
  ligne('M390 574Q471 524 551 572','b54f38',5)
  ligne('M390 568Q471 518 551 566',v(541,573,'ffd479','df7940'),12)
  ligne('M391 563Q471 514 551 560','fff2b6',4.7)
  ligne('M391 579Q471 536 551 576','ffe39a',3,.63)
  for(const x of [391,550])borne(x,550,true)
  const point=(a,r,b)=>[473+r*Math.cos(a),654-b*Math.sin(a)]
  for(let i=0;i<11;i++){
    const a=i*Math.PI/11,b=a+Math.PI/11
    const s=[point(a,81,69),point(b,81,69),point(b,57,49),point(a,57,49)]
    forme(s,v(583,654,i%2?'f4904e':'ffae5e','ec7845','e68a55'))
    ligne([s[0],s[3]],'b74c35',1.55)
    ligne([s[2],s[3]],'be4736',1.63)
  }
  ligne('M390 612Q472 558 555 611','c15639',6)
  ligne('M390 605Q472 553 555 604',v(572,612,'ffcb65','e17a43'),11)
  ligne('M390 601Q472 550 555 600','ffedb2',5)
  for(const x of [391,554])borne(x,584,false)
  ligne('M404 650V626M539 649V626','f79854',2.1)
  forme('M372 614Q408 606 399 653Q400 669 366 670Q386 632 372 614Z',v(611,664,'91ab24','277742','103e46'))
  forme('M543 658Q539 620 572 615Q611 611 626 631Q599 673 543 658Z',v(613,665,'90b727','64a530','387c33'))
  forme('M371 616Q398 606 397 641Q395 628 371 616ZM544 654Q551 618 591 623Q560 627 544 654Z','acc62a')
}
module.exports={piste,pont,trace}
