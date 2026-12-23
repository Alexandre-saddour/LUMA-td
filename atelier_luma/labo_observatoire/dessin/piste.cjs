const {forme,ligne,gradient,v,h,lumiere,ovale,masque,groupe,patine}=require('../../commun/pinceaux.cjs')
const {ruban,amont,marquage}=require('../../commun/ruban_nacre.cjs')

// La tranche sous le pont fait partie de la piste. Le lac en projette
// l'alpha sur sa propre surface avant le passage des reflets mobiles.
function piste(){
  groupe(c=>{
    c.translate(-.65,11.8)
    forme(ruban,v(217,633,'2f39aa','2236a5','2b3cb2'))
    c.translate(.1,-6.8)
    forme(ruban,'2b36ad')
    c.translate(2.2,-4.7)
    forme(ruban,'4952be')
  })
  forme(ruban,gradient(302,220,407,621,'d8bce6','ccbbf2','bfbcf6','c6bdf6','d1baef'))
  masque(ruban,()=>{
    lumiere(826,281,449,337,'bbbaf6',.81)
    lumiere(840,584,269,133,'eabfde',.43)
    lumiere(1166,283,278,201,'b8b8f5',.89)
    lumiere(1203,450,210,210,'cebcf3',.57)
    lumiere(507,484,159,153,'c0bdf4',.51)
    lumiere(189,395,118,86,'ffd2a6',.83)
    lumiere(191,404,58,32,'ffaa66',.46)
    patine(147,201,1433,631,11,.016)
    let graine=751
    const r=()=>{graine=(Math.imul(graine,1664525)+1013904223)>>>0;return graine/4294967296}
    for(let i=0;i<529;i++){
      const x=260+r()*1028,y=209+r()*404
      ovale(x,y,.86+r()*2.9,.51+r()*1.23,r()<.74?'8c68ca':'fff7ff',.021+r()*.115)
    }
    ligne(ruban,v(201,620,'beb1e4','b291d8','a47fd5'),2.1,.66)
    ligne(amont,h(177,1450,'fff6ec','fff0f8','edeaff','f8f6ff'),2.8,.89)
    ligne('M457 513C448 449 515 387 604 387H723C781 387 817 358 817 323','eee4ff',1.45,.76)
    ligne('M1005 497V355C1005 282 1063 230 1135 230','e4e6ff',1.65,.84)
    ligne('M989 546C979 555 962 559 922 559H627C553 559 535 512 535 509','fcfcff',1.67,.82)
  })
  marquage()
}
function ombre(){
  ovale(6,21,55,23,'142b99',.79)
  ovale(2,18.3,47,19,'131a78',.77)
  ovale(0,14,46,19,'201f85',.83)
}
module.exports={piste,ombre}
