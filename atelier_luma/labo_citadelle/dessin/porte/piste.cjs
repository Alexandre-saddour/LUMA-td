const {poser,forme,ligne,v,masque,patine}=require('../chaines/pinceaux.cjs')

// Flancs indépendants. La largeur apparente change avec l'inclinaison
// et la profondeur, y compris au sommet entre les deux boucles.
const trace=`M229 426Q282 451 266 509
 C255 546 242 592 275 632
 C315 689 395 715 467 715
 C580 715 646 673 697 590
 C746 506 773 458 840 458
 C915 459 928 523 975 605
 C1022 689 1102 725 1194 725
 C1309 725 1421 669 1401 549
 C1391 485 1424 466 1484 447L1454 425
 C1372 441 1328 475 1338 541
 C1358 637 1286 677 1195 677
 C1118 677 1077 653 1031 584
 C971 477 947 415 840 415
 C733 415 696 486 637 570
 C583 648 547 668 466 668
 C393 668 337 636 320 587
 C304 544 334 512 324 475
 Q315 436 275 414Z`
function piste(){
  poser(0,5,1,()=>forme(trace,'1b0e47',.52))
  poser(0,2.1,1,()=>forme(trace,'f73e89'))
  forme(trace,v(414,728,'fe8191','fd8593','fc8491','fd8392','fb8494'))
  masque(trace,()=>{
    ligne(trace,v(415,726,'ffdd9e','ffd293','ffcd8e','ffca92'),8)
    ligne(trace,'fff19d',1.33,.68)
    patine(229,405,1484,728,32,.009)
  })
}
module.exports={piste,trace}
