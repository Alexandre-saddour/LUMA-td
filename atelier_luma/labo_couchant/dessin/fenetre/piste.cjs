const {forme,ligne,v,lumiere,masque,poser}=require('../bambous/pinceaux.cjs')

// Deux bords en perspective. Le petit retour sous le premier pin conserve
// une languette d'herbe jusque dans la pointe de l'épingle.
const trace=`M237 680
 C394 745 609 708 803 685 C973 664 1109 659 1279 626
 C1398 605 1501 551 1501 476 C1498 399 1369 344 1264 340
 C1130 333 1014 365 827 355 C674 347 566 275 451 283
 C369 289 317 312 295 377 C266 464 176 435 166 465
 C164 478 214 438 284 451 C408 474 320 613 527 613
 C704 613 653 503 835 508 L907 513 Q950 516 905 531
 C858 546 800 525 739 591 C686 648 631 667 526 666
 C403 666 326 629 306 545 C295 499 272 487 240 487
 C195 487 172 525 118 511 C87 503 79 458 127 433
 C170 410 207 423 232 368 C266 293 329 259 438 248
 C589 239 661 318 862 318 C1053 318 1214 284 1362 316
 C1495 345 1565 404 1568 476 C1570 584 1439 651 1281 681
 C1136 702 986 710 818 741 C608 775 377 792 216 745
 C162 729 166 695 237 680Z`
function piste(){
  poser(0,7,1,()=>forme(trace,'164f29',.34))
  poser(0,2.1,1,()=>forme(trace,'fe819c'))
  forme(trace,v(250,773,'fc96b1','ff9baa','ffa5aa','fd9eb5','ff9fb2'))
  masque(trace,()=>{
    for(const a of [[131,473,151,111],[1535,471,141,108],[390,322,135,90],[1126,667,322,80]])
      lumiere(...a,'ffc49b',.18)
    ligne(trace,v(247,770,'ffd3ae','ffdbb3','ffddba','ffd7b1'),13.4)
    ligne(trace,'ffeca7',1.8,.66)
    ligne(trace,'ff90ad',1.1,.45)
  })
}
module.exports={trace,piste}
