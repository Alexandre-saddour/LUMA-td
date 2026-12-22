const {forme,ligne,v,h,gradient,ovale,lumiere,plans,patine,groupe,masque}=require('../../commun/pinceaux.cjs')

function rebord(p,epaisseur){
  const pied=p.map(([x,y],i)=>[x+Math.sin(4*i)*2,y+epaisseur*(1+.24*Math.cos(i*2.8))])
  forme(p.concat([...pied].reverse()),'301634')
  for(let i=1;i<p.length;i++){
    const a=p[i-1],b=p[i],c=pied[i],d=pied[i-1]
    const m=[a,b,c,d]
    const ton=['461942','241336','341039','561a3d','29123a','291440'][i%6]
    forme(m,gradient(...a,...d,ton,'1e1029'))
    forme(m,h(a[0],b[0],'9e214638','0e0a2588','ff483f25'))
    ligne([c,d],h(c[0],d[0],'ff312b','ff321e','431033'),1,i%4===0?.81:.26)
    ligne([a,b],h(a[0],b[0],'704892','bb365c','4b3882'),.95,.64)
    if(i%3===0)lumiere(...d,19,9,'ff351c',.4)
  }
}
function encoches({coeur,bordTreuil,creuset,ouest}){
  masque(creuset,()=>rebord(coeur,16))
  for(const cote of [-1,1])groupe(c=>{
    if(cote===-1){
      c.translate(1671,0)
      c.scale(-1,1)
    }
    masque(ouest,()=>rebord(bordTreuil,13))
    // Les couches de schiste sont découpées de part et d'autre du
    // rouage. Le pan côté piste remonte vers l'angle du virage.
    plans([
      [v(458,516,'662451','271444','201438'),'M609 496L621 480 647 458 661 465 665 548 Q638 493 625 505Z'],
      [gradient(625,474,656,495,'925078','502050','1c1236'),'M609 497L631 478 649 459 653 477 636 490 628 503 633 510Z'],
      ['30275d','M582 504L613 493 632 480 619 495 626 506 591 507 564 518Z'],
      ['433c84','M587 475L608 458 620 437 633 420 647 412 639 431 637 441 647 458 629 454 616 458Z'],
      ['41377d','M562 473L595 465 624 455 645 460 627 469 607 471 596 478 572 487Z'],
      [h(472,651,'2f2c69','342369','503a81','474184'),'M472 525L506 509 540 510 586 488 622 482 608 494 580 502 558 506 518 519 493 523Z'],
      ['302567','M486 521L517 508 542 509 595 489 608 495 583 505 549 510 523 516Z'],
      ['5e4d91','M567 482L594 472 617 471 603 479Z'],
      ['443477','M392 517L413 498 474 492 433 519 408 519Z']
    ])
    ligne('M537 477L579 470 612 458 632 454 646 458 649 474',h(544,648,'d14b7a','8464b0','fc6649'),1.1,.94)
    ligne('M447 467L458 474 481 479 513 479',h(445,515,'696094','ff6461','9e3460'),1,.78)
    ligne('M580 504L607 494 619 483 631 480 649 459',h(579,650,'a270aa','41418b','ff5e4a'),1.1,.6)
    lumiere(647,473,21,29,'c52b39',.25)
    ligne('M454 454Q473 421 542 416Q594 410 619 440',h(453,620,'c85882','755c9b','b04b86','674583'),1.08,.61)
    patine(448,429,647,513,10,.038)
  })
}
module.exports=encoches
