const {poser,forme,ligne,v,lumiere,masque,patine}=require('../bambous/pinceaux.cjs')

// Les deux bords se rapprochent au col, puis s'écartent sous la serre.
const trace=`M1479 376C1420 417 1423 473 1397 537
 C1356 634 1263 674 1138 664
 C1019 655 902 540 794 425
 C719 337 704 294 614 296
 C528 299 448 386 471 492
 C497 596 406 716 281 672
 Q235 650 233 692
 C235 724 364 736 427 694
 C492 644 538 569 513 485
 C495 396 558 324 622 325
 C681 323 702 377 765 445
 C907 592 1017 703 1168 702
 C1323 702 1418 624 1441 526
 C1457 466 1460 422 1510 387Z`

function piste(){
  poser(1,6,1,()=>forme(trace,'1a3e26',.36))
  poser(0,2.1,1,()=>forme(trace,'f36967'))
  forme(trace,v(296,722,'ffa19d','ff9c9b','ff9d99','ff9e99','ff9695'))
  masque(trace,()=>{
    for(const a of [[310,678,153,45],[520,399,48,184],[652,301,116,24],
        [798,440,92,67],[1018,637,162,63],[1331,606,155,56],[1450,387,84,38]])lumiere(...a,'ffd1a6',.22)
    ligne(trace,v(296,715,'ffd593','ffdb9c','ffd29a'),8.7)
    ligne(trace,'ffefba',1.45,.8)
    patine(226,293,1505,724,28,.024)
  })
}
module.exports={trace,piste}
