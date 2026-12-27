// À la dérive · étude 04. Les motifs détaillés suivent le repère du modèle.
// Les angles, les points d'accès et les centres de la piste viennent du plan.
const {createCanvas}=require('@napi-rs/canvas')
const {groupe,poser}=require('./glace.cjs')
const {firmament,bancs,planete}=require('./derive/horizon.cjs')
const {mer,horizon,floes}=require('./derive/mer.cjs')
const {blocs}=require('./derive/plaques.cjs')
const {pins,voutes,couronnements,piste,spirale,village}=require('./derive/ponts.cjs')

function repere(peindre,douceur=.82){
  return ()=>{
    poser(0,0,855/1672,peindre,481/941)
    // Une seule diffusion par calque pour garder les jonctions opaques.
    if(douceur)groupe(c=>{
      const {width,height}=c.canvas
      const copie=createCanvas(width,height)
      copie.getContext('2d').drawImage(c.canvas,0,0)
      c.resetTransform()
      c.clearRect(0,0,width,height)
      c.filter='blur('+douceur+'px)'
      c.drawImage(copie,0,0)
    })
  }
}
function planche(p){
  return {
    ciel:repere(()=>{firmament();mer();horizon()}),
    sol:repere(()=>{voutes();blocs()}),
    relief:repere(floes),
    avant:repere(bancs),
    decor:repere(pins),
    piste:repere(()=>piste(p),0),
    bord:repere(couronnements),
    cadres:{avant:[0,303,855,178],piste:[0,76,855,355],bord:[189,208,452,61]}
  }
}
function motifs(couche){
  couche('planete_derive',repere(planete,.56),[-55,-44,110,88])
  couche('portail_derive',repere(spirale),[-42,-78,100,100])
  couche('serre_derive',repere(village),[-53,-85,132,108])
}
module.exports={planche,motifs}
