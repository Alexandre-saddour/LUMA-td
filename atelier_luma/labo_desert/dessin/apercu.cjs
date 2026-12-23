const {writeFileSync,existsSync}=require('node:fs')
const {resolve}=require('node:path')
const comparer=require('../../commun/apercu.cjs')
const plan=require('./plan.json')
const sortie=resolve(__dirname,'../../../build/labo-desert')
const cartes=Object.entries(plan).map(([id,p],i)=>{
  comparer(__dirname,{
    titre:'Désert solaire  •  '+p.nom,
    fichier:'Comparer.html',
    reference:'modeles/'+id+'.png',
    dossier:'labo-desert/'+id
  })
  return `<a class="carte" href="${id}/Comparer.html" aria-label="Comparer la carte ${i+1}, ${p.nom}">
    <img width="1672" height="941" data-carte="${id}" src="${id}/Reconstruction.png" alt="">
    <span><small>${String(i+1).padStart(2,'0')}</small>${p.nom}<b aria-hidden="true">↗</b></span>
  </a>`
})
const film=existsSync(resolve(sortie,'Desert-solaire.mp4'))
writeFileSync(resolve(sortie,'Desert-solaire.html'),`<!doctype html>
<html lang="fr">
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>LUMA · Désert solaire</title>
<style>
*{box-sizing:border-box}
:root{color-scheme:dark;--or:#ffcf80;--clair:#fff8ef}
body{margin:0 auto;width:min(94%,1630px);background:#09132e;color:var(--clair);font:500 16px/1.26 ui-rounded,"Avenir Next",system-ui,sans-serif}
header,nav,footer,.carte span{display:flex;align-items:center}
header,footer{justify-content:space-between;gap:18px;flex-wrap:wrap}
header{margin:clamp(20px,4vh,44px) 0 24px}
small{color:var(--or);font-size:13px;font-weight:750;letter-spacing:.1em}
h1{font-size:clamp(29px,3vw,44px);line-height:1.04;letter-spacing:-.03em;margin:6px 0 0}
nav{background:#152444;border-radius:20px;gap:4px;padding:5px}
button{color:#dbe5ff;line-height:1.35;font-family:inherit;font-weight:650;font-size:15px;cursor:pointer;background:transparent;border:none;border-radius:15px;padding:11px 18px}
button:hover{background:#273c62}
button[aria-pressed=true]{background:var(--or);color:#18203a}
main{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:22px}
a{color:inherit;text-decoration:none}
img{display:block;width:100%;height:auto;border-radius:14px;box-shadow:0 3px 12px #02061a44}
.carte span{margin:12px 4px 0;gap:12px;font-size:clamp(16px,1.3vw,20px);font-weight:680}
b{margin-left:auto;color:var(--or)}
a:hover img{outline:2px solid var(--or)}
a:hover{color:var(--or)}
:focus-visible{outline:2px solid #79eddc;outline-offset:3px}
footer{color:#bbcae7;border-top:1px solid #263755;margin:26px 0 0;padding:16px 0 20px;font-size:15px}
footer a{color:var(--or);font-weight:650}
@media(max-width:1060px){main{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:735px){main{grid-template-columns:1fr}nav{width:100%;justify-content:space-around}button{font-size:14px;padding:10px 6px;flex:auto}footer{font-size:14px}}
</style>
<header>
  <div><small>LUMA　/　LABO</small><h1>Désert solaire</h1></div>
  <nav aria-label="Vue des six cartes">
    <button aria-pressed="true" data-vue="Reconstruction">Rendu Godot</button>
    <button aria-pressed="false" data-vue="Modele">Modèles</button>
    <button aria-pressed="false" data-vue="Terrain">Terrain seul</button>
  </nav>
</header>
<main>${cartes.join('\n')}</main>
<footer>Ouvre une carte pour la comparer à son modèle au même cadrage.
${film?'<a href="Desert-solaire.mp4">▶　Voir les animations　·　36 s</a>':''}</footer>
<script>
const boutons=document.querySelectorAll('button')
for(const bouton of boutons) bouton.onclick=()=>{
  const vue=bouton.dataset.vue
  for(const b of boutons)b.setAttribute('aria-pressed',String(b===bouton))
  for(const image of document.images){
    const id=image.dataset.carte
    image.src=vue==='Modele'?'../../atelier_luma/labo_desert/modeles/'+id+'.png':id+'/'+vue+'.png'
  }
}
</script>
</html>`)
