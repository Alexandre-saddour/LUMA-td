const {poser,ligne,v,h,ciel,eau,nuages,ruban,preparer,roue,papier,carillon}=require('./ouvrages.cjs')
const cartes={...require('./eaux.cjs'),...require('./suspendus.cjs'),...require('./retraites.cjs')}
function piste(p){
  ruban(p,[[3,3,'7d273d',.29],[0,2,'ffd698'],[0,-2,k=>v(80/k,390/k,'ffb6b0','ff909d','ffadb2')]],(s,k,c)=>{
    if(!p.fleches)return
    c.setLineDash([.4,28])
    ligne(s,'f9608a',4,.51)
  })
  for(const [x,y,a] of p.fleches||[])poser(x,y,.93,()=>ligne([[-2,-3.6],[2.5,0],[-2,3.6]],'ab1844',2.93),1,a*Math.PI/180)
}
preparer(__dirname,(id,p)=>{
  const dessin=cartes[id]
  return {...dessin,ciel(){
    ciel(...dessin.soleil)
    dessin.fond?.()
    if(dessin.eau)eau(...dessin.eau)
  },piste:()=>piste(p),avant(){
    if(!['carillons','eventails'].includes(id))nuages(id==='brume'?422:453)
    dessin.avant?.()
  },cadres:{piste:[0,80,855,346]}}
},{ombre:'243435',motifs(couche){
  couche('roue',roue,[-75,-72,150,144])
  couche('lampion',papier,[-40,-40,80,80])
  couche('carillon',carillon,[-34,-47,56,110])
}})
