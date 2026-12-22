const {groupe,forme,ligne,v,flou,lumiere,ovale,Path2D}=require('../../commun/pinceaux.cjs')
const {eclat}=require('../../commun/basalte_suspendu.cjs')
const {chaine}=require('../../commun/chaine.cjs')
const {feuilles,galet}=require('../../commun/details.cjs')
const {deux}=require('./relief.cjs')
const {nuit}=require('../../labo_ilots/dessin/ciel.cjs')
const {chute}=require('../../labo_ilots/dessin/accents.cjs')

function horizon(){
  groupe(c=>{ c.scale(1920/1670,1080/941); nuit() })
  // Le ciel n'apparaît qu'entre les falaises. Quelques éclats et des étoiles
  // donnent l'échelle dans l'ouverture entre les ancrages.
  deux(est=>{
    lumiere(598,876,62,149,'1a34b6',.59)
    for(const [x,y,t] of [[558,844,.51],[623,862,.72],[637,945,.53],[608,992,.89],
      [536,396,.45],[522,316,.61],[589,771,.58],[611,715,.45],[596,799,.57]]){
      lumiere(x,y,9*t,9*t,'496aff',.66)
      ovale(x,y,t,t,'e3e7ff')
    }
    eclat(est?625:582,est?1012:995,.53,est?.17:-.2)
    eclat(est?583:638,est?1042:1051,.32,.11)
  })
}
function attaches(){
  deux(est=>{
    groupe(c=>{
      const k=.74
      c.scale(k,k)
      chaine([[495/k,854/k],[691/k,862/k],899/k])
    })
    groupe(c=>{
      c.translate(171,865)
      c.scale(1.09,1.42)
      c.translate(-236,-611)
      chute()
    })
    galet(112,837,.84,.11)
    feuilles(85,835,.91)
    feuilles(est?426:419,875,.81)
    galet(753,876,.65,.09)
    feuilles(est?806:781,892,.75,-1)
    if(est)galet(110,533,.59,.22)
  })
}

// L'emblème est taillé dans la proue, sous le bassin. Quatre petites
// griffes de métal reprennent les quatre directions du tracé.
function sceau(){
  groupe(c=>{
    c.translate(960,981)
    c.scale(.91,.91)
    const couronne=(r,a=0,b=2*Math.PI)=>{
      const p=new Path2D()
      p.arc(0,0,r,a,b)
      return p
    }
    const relief=v(-52,48,'f39583','68518f','272053','151539','973354')
    lumiere(0,0,94,83,'0a082d',.88,.5)
    ovale(0,3,53,53,'100e39')
    ligne(couronne(48),relief,9)
    ligne(couronne(52),'362756',1.8)
    ligne(couronne(45),'16143e',2.4)
    for(let i=0;i<16;i++){
      const a=i*Math.PI/8
      ligne(couronne(48,a+.024,a+.367),v(-45,46,'b17199','453175','2a2152'),5)
      ligne(couronne(51,a+.034,a+.34),v(-45,40,'ffbc93','7c5a95','ce425c'),.91)
    }
    ovale(0,0,43,43,v(-42,41,'271236','110c2d','541333'))
    lumiere(0,1,69,69,'ff2349',.33)
    const or=v(-35,40,'ffe59a','ff6339','fa2333','ff8731')
    for(let i=0;i<4;i++) groupe(ctx=>{
      ctx.rotate(i*Math.PI/2)
      const pointe='M-14 -43L0 -64 14 -43 0 -29Z'
      forme(pointe,v(-64,-30,'e47777','423273','211747','eb4154'))
      forme('M-10 -44L0 -58 10 -44 0 -33Z','170f39')
      forme('M-4 -45L0 -53 4 -45 0 -39Z','ff6040')
      ligne('M-14 -43L0 -64 14 -43','f98578',.81)
    })
    flou(4.5,()=>ligne(couronne(32),'ff3c24',8,.93))
    ligne(couronne(32),or,3.8)
    ligne(couronne(32,-2.62,-.51),'ffeb85',1.7)
    ovale(0,0,27,27,v(-27,27,'291037','170e31'))
    // Le même regard que celui du donjon, gravé en creux.
    for(const s of [-1,1])groupe(ctx=>{
      ctx.scale(s,1)
      const oeil='M4 -1L21 -8Q20 5 12 6Q5 7 4 -1'
      flou(4,()=>forme(oeil,'ff321c'))
      forme(oeil,v(-6,5,'ffd044','ff5216'))
      ligne('M5 -1L20 -7','ffeb8a',1.45)
    })
    lumiere(0,-29,36,13,'ff4120',.32)
  })
}
module.exports={horizon,attaches,sceau}
