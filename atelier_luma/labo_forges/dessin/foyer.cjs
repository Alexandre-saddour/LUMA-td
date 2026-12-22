const {forme,ligne,v,h,gradient,ovale,lumiere,groupe,masque}=require('../../commun/pinceaux.cjs')
const {feuilles}=require('../../commun/details.cjs')

function flamme(x,y,k){
  groupe(c=>{
    c.translate(x,y)
    c.scale(k,k)
    lumiere(0,-5,18,19,'ff5106',.79)
    forme('M-2 0Q-10 -4 -5 -11Q2 -19 -1 -26Q15 -11 4 -2Q1 1 -2 0',v(-26,0,'ff7206','ffab13','ffc600'))
    forme('M-2 -2Q-4 -5 1 -13Q7 -6 1 -2Z',v(-12,0,'ff9c02','fffc64'))
  })
}
function foyer(){
  // La sole et ses blocs restent fixes au milieu du roulement.
  ovale(834,433,66,29,'1b0d27')
  ovale(833,435,63,26,v(410,461,'100c22','3e112b','920e25'))
  lumiere(833,451,77,21,'fe4411',.58)
  const coque='M773 441L777 433 789 432 799 426 810 423 825 424 839 425 857 424 874 428 878 432 891 437 891 443 882 449 869 453 855 454 839 458 826 457 810 453 798 452 785 447Z'
  forme(coque,v(423,457,'28102a','711128','d32629','300e27'))
  const lave='M781 437Q794 437 797 431Q800 426 810 428Q823 432 841 430Q856 426 864 430L884 438Q887 446 869 446Q865 451 849 451Q833 456 817 452L805 448Q783 445 781 437Z'
  forme(lave,v(426,454,'ff4710','ff7f0c','ff4d00'))
  masque(lave,()=>{
    lumiere(830,442,44,13,'ffd710',1,.29)
    lumiere(833,444,12,4,'fff788',1,.35)
    ligne('M799 437Q800 430 806 433C820 438 837 432 853 433','ffe735',1.8)
    ligne('M853 445C864 445 871 443 877 441','ffdc2f',1.53)
    ligne('M812 446Q821 451 837 450','ffb305',1.31)
  })
  for(const [x,y,k] of [[782,439,1],[797,449,.52],[813,453,.92],[860,454,.86],[884,444,.62],[887,439,1]]){
    groupe(c=>{
      c.translate(x,y)
      c.scale(k,k)
      forme('M-6 2L-7 -4 -2 -7 5 -6 7 -2 5 3 -2 4Z',v(-6,4,'614070','251539','210f2a'))
      forme('M-6 -4L-1 -6 5 -5 2 -3 -3 -2Z','735079')
      ligne('M-3 -2L-2 2 0 3','c12b35',1)
    })
  }
  feuilles(779,437,.61,-1)
  feuilles(877,438,.58,1)
  flamme(832,430,.99)
  flamme(811,425,.22)
  flamme(853,426,.25)
  flamme(863,421,.19)
  lumiere(835,464,67,13,'ff671a',.33)
}
module.exports=foyer
