const {groupe,masque,forme,ligne,flou,h,v,lumiere,ovale} = require('./pinceaux.cjs')

function peindrePiste(trace, marques, fleches, reflets, bord, ombres) {
  // Ombres de contact sur le basalte.
  flou(3, () => ligne(trace,'120e41',9,.56))
  ligne(trace,'1a1546',6,.87)
  ligne(trace,v(290,603,'58205b','93265c','83215c','c83164'),4.45)
  ligne(trace,h(234,1432,'c2546e','d32c50','c5244f','c42d54','cd3962','e34c68'),1.88)
  forme(trace,h(232,1426,'ff9c79',[.2,'ffae86'],[.32,'fd967e'],[.38,'ff887a'],[.46,'fd967d'],[.53,'fd937d'],[.63,'fe806d'],[.70,'fe9e7d'],[.82,'fe8a79'],'ffa980'))
  masque(trace, () => {
    reflets()
    // Faible grain et éclats épars dans l'émail de la piste.
    let seed=444
    function random(){ seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296 }
    for (let i=0;i<620;i++) {
      const x=260+1150*random(),y=290+314*random()
      ovale(x,y,.44+random()*1.34,.4+random()*.64,i%4?'b93754':'ffe1a0',.035+.09*random())
    }
    ligne(trace,'ffefba',1.14,.67)
    bord()
    for (const [x,y,a] of marques) groupe(c=>{
      c.translate(x,y)
      c.rotate(a*Math.PI/180)
      let l=Math.abs(a)>45?4.1:5
      ligne([[-l,0],[l,0]],'fff3c9',2.27,.82)
    })
    for (const [x,y,a] of fleches) {
      groupe(c=>{
        c.translate(x,y)
        c.rotate(a*Math.PI/180)
        ligne([[-4,-5.7],[4,0],[-4,5.7]],'70203e',4.38,.88)
      })
    }
    ombres()
  })
}
module.exports=peindrePiste
