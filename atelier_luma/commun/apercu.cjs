// Portefeuille hors ligne construit à partir des prises de vue de verifier.gd.
// Le modèle n'intervient que dans la visionneuse.
const fs = require('node:fs')
const path = require('node:path')
module.exports=function apercu(dessin, {titre, fichier, dossier, variante=false, terrainVariable=false, comparer=false, reference='reference.png'}) {
const racine = path.resolve(dessin, '../../../build', dossier)
const sources = [
  path.resolve(dessin,'..',reference),
  ...['Reconstruction', 'Sans-socles', 'Terrain', ...(variante?['Variante','Variante-sans-socles']:[])].map(n=>path.join(racine,n+'.png'))
]
if(terrainVariable) sources.push(path.join(racine,'Variante-terrain.png'))
const png = sources.map(p=>fs.readFileSync(p))
const w=png[0].readUInt32BE(16), h=png[0].readUInt32BE(20)
if(png.some(p=>p.readUInt32BE(16)!==w || p.readUInt32BE(20)!==h))
  throw Error('Les vues du comparateur doivent être au même format')
const donnees=png.map(p=>'data:image/png;base64,'+p.toString('base64'))
const html = `<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>LUMA · ${titre}</title>
<style>
*{box-sizing:border-box}
:root{color-scheme:dark;--menthe:#82eddb;--bleu:#182946;--blanc:#eaf1ff}
body{margin:0;display:grid;grid-template-rows:1fr auto;height:100dvh;background:#050b1b;color:var(--blanc);font:500 14px/1.26 ui-rounded,"Avenir Next",system-ui,sans-serif;user-select:none}
main{display:grid;place-items:center;min-height:0;overflow:hidden}
#cadre{position:relative;overflow:hidden;isolation:isolate;touch-action:none;--part:50%}
img{position:absolute;inset:0;width:100%;height:100%;object-fit:fill;pointer-events:none;transform-origin:0 0;transform:translate(var(--x),var(--y)) scale(var(--k))}
#modele{position:absolute;inset:0;clip-path:inset(0 calc(100% - var(--part)) 0 0)}
#ligne{cursor:ew-resize;position:absolute;left:var(--part);top:0;bottom:0;width:42px;transform:translateX(-50%);display:flex;align-items:flex-end;justify-content:center;padding-bottom:10%;color:var(--menthe)}
#ligne:before{content:'';position:absolute;top:0;bottom:0;width:2px;background:var(--menthe);box-shadow:0 0 3px #030817}
#ligne span{position:relative;display:grid;place-items:center;background:#0a1736;width:36px;height:36px;font:700 19px/1 system-ui;border-radius:100%;border:2px solid currentColor}
#cadre:not(.mix) #ligne,#cadre:not(.mix) .tag{display:none}
.tag{position:absolute;top:14px;padding:7px 12px;border-radius:10px;font-weight:650;font-size:13px;background:#081632eb;pointer-events:none}
#left{left:15px}#right{right:15px;color:var(--menthe)}
footer{padding:14px 20px 11px;background:#0c1631;border-top:1px solid #263557}
nav{display:flex;flex-wrap:wrap;justify-content:center;align-items:center;gap:12px 24px}
.group{display:flex;align-items:center;justify-content:center;gap:4px}
h1{font-size:16px;margin:0 20px 0 0;line-height:1.1}h1 small{display:block;color:var(--menthe);font-size:10px;letter-spacing:.13em;margin-bottom:5px}
button{color:inherit;cursor:pointer;background:var(--bleu);padding:10px 15px;border:none;border-radius:11px;line-height:1.25;font-family:inherit;font-weight:650;font-size:14px}
button:hover{background:#304665}
button[aria-pressed=true]{background:var(--menthe);color:#09152c}
#layers button[aria-pressed=true]{background:#184851;color:var(--menthe)}
:focus-visible{outline:2px solid #ffc67b;outline-offset:3px}
#zoom{width:80px;text-align:center;font-variant-numeric:tabular-nums}
p{margin:10px auto 0;color:#9eafcd;font-size:12px;text-align:center}
@media(max-width:1230px){h1{display:none}nav{gap:7px 13px}button{padding:9px 10px;font-size:13px}}
@media(max-width:780px),(max-height:490px){p{display:none}footer{padding:8px}button{padding:7px 9px;font-size:12px}nav{gap:5px 8px}.tag{top:6px;padding:3px 8px;font-size:10px}#left{left:6px}#right{right:6px}#ligne span{width:28px;height:28px}}
</style>
<main><div id="cadre">
  <img id="carte" alt="Capture de la reconstruction Godot">
  <div id="modele"><img id="source" alt="Référence fournie"></div>
  <span class="tag" id="left">Référence</span><span class="tag" id="right">Reconstruction</span>
  <div id="ligne" tabindex="0" role="slider" aria-label="Part de la référence" aria-valuemin="0" aria-valuemax="100"><span>↔</span></div>
</div></main>
<footer><nav>
<h1><small>LUMA &nbsp; / &nbsp; LABO</small>${titre}</h1>
<div id="vues" class="group" role="group" aria-label="Vue">
<button>Reconstruction</button><button>Comparer</button><button>Référence</button></div>
${variante?'<button id="variante" aria-pressed="false" title="Changer de tracé (V)">Variante · V</button>':""}
<div id="layers" class="group" role="group" aria-label="Capture de la scène">
<button>Complète</button><button>Sans socles</button><button>Terrain seul</button></div>
<div class="group"><button id="moins" aria-label="Dézoomer">−</button><button id="zoom" title="Recentrer">100 %</button><button id="plus" aria-label="Zoomer">+</button></div>
</nav>
<p>Rendu Godot &nbsp; · &nbsp; ${w.toLocaleString("fr-FR")} × ${h} px &emsp; Maintiens Espace pour voir la référence &emsp; Molette pour zoomer &emsp; Glisse l’image pour l’explorer</p>
</footer>
<script>
const images = ${JSON.stringify(donnees)}
const q=s=>document.querySelector(s), zone=q('#cadre'), repere=q('#ligne'), plan=q('#carte'), etat=q('#zoom')
const vues=[...document.querySelectorAll('#vues button')],couches=[...document.querySelectorAll('#layers button')]
let vue=${comparer?1:0}, couche=0, t=.5, zoom=1, x=0, y=0, forcer=false, souris=null
const changer=q('#variante')
let deplace=false
q('#source').src=images[0]
function redimensionner(){
 const main=q('main'), w=Math.min(main.clientWidth,main.clientHeight*${w}/${h})
 zone.style.width=w+'px';zone.style.height=w*${h}/${w}+'px'
 actualiser()
}
function bornes(u,a,b){return Math.max(a,Math.min(u,b))}
function actualiser(){
 const m=forcer?2:vue
 zone.style.setProperty('--part',(m===1?t*100:m===2?100:0)+'%')
 zone.classList.toggle('mix',m===1)
 repere.setAttribute('aria-valuenow',Math.round(t*100))
 x=bornes(x,1-zoom,0);y=bornes(y,1-zoom,0)
 zone.style.setProperty('--x',100*x+'%');zone.style.setProperty('--y',100*y+'%');zone.style.setProperty('--k',zoom)
 zone.style.cursor=zoom>1?'grab':m===1?'ew-resize':'default'
 etat.textContent=Math.round(100*zoom)+' %'
 vues.forEach((v,i)=>v.setAttribute('aria-pressed',m===i))
 couches.forEach((v,i)=>v.setAttribute('aria-pressed',couche===i))
 if(changer)changer.setAttribute('aria-pressed',deplace)
 q('#right').textContent=couche?couches[couche].textContent:deplace?'Variante':'Reconstruction'
 q('#left').hidden=t<.18;q('#right').hidden=t>.79
}
function calque(i){
 couche=i
 const varianteDisponible = i < ${terrainVariable?3:2}
 plan.src=images[1+i+(deplace && varianteDisponible ? 3 : 0)]
 plan.alt=(deplace?'Variante du tracé':'Reconstruction')+' · '+couches[i].textContent
 if(vue===2)vue=0
 actualiser()
}
function agrandir(f,ancre={x:.5,y:.5}){
 const z=bornes(zoom*f,1,5)
 x=ancre.x-(ancre.x-x)*z/zoom;y=ancre.y-(ancre.y-y)*z/zoom;zoom=z;actualiser()
}
function position(e){
 const r=zone.getBoundingClientRect()
 return {x:(e.clientX-r.left)/r.width,y:(e.clientY-r.top)/r.height}
}
if(changer)changer.onclick=()=>{deplace=!deplace;calque(couche)}
vues.forEach((v,i)=>v.onclick=()=>{vue=i;actualiser()})
couches.forEach((v,i)=>v.onclick=()=>calque(i))
q('#plus').onclick=()=>agrandir(1.25);q('#moins').onclick=()=>agrandir(.8);etat.onclick=()=>agrandir(0)
zone.onwheel=e=>{e.preventDefault();agrandir(Math.exp(-e.deltaY*.002),position(e))}
zone.ondblclick=e=>agrandir(zoom>1?0:2.5,position(e))
zone.onpointerdown=e=>{
 const p=position(e)
 souris={p,x,y,coupe:vue===1&&(zoom===1||repere.contains(e.target))}
 zone.setPointerCapture(e.pointerId)
 if(souris.coupe){t=bornes(p.x,.02,.98);actualiser()}
}
zone.onpointermove=e=>{
 if(!souris)return
 const p=position(e)
 if(souris.coupe)t=bornes(p.x,.02,.98)
 else{x=souris.x+p.x-souris.p.x;y=souris.y+p.y-souris.p.y}
 actualiser()
}
zone.onlostpointercapture=()=>souris=null
repere.onkeydown=e=>{
 if(e.key==='ArrowRight'||e.key==='ArrowLeft'){t=bornes(t+(e.key==='ArrowRight'?.02:-.02),.02,.98);actualiser();e.preventDefault()}
}
onkeydown=e=>{
 if(e.code==='Space'){e.preventDefault();forcer=true}
 if(/^[123]$/.test(e.key))vue=Number(e.key)-1
 if(e.key==='0')agrandir(0)
 if(changer&&e.code==='KeyV'&&!e.repeat)changer.click()
 if(e.code==='KeyT'&&!e.repeat)calque(couche===2?0:2)
 if(e.code==='KeyR'){vue=0;deplace=false;t=.5;calque(0);agrandir(0)}
 actualiser()
}
onkeyup=e=>{if(e.code==='Space'){forcer=false;actualiser()}}
onblur=()=>{forcer=false;souris=null;actualiser()}
calque(0);redimensionner();new ResizeObserver(redimensionner).observe(q('main'))
</script></html>`
fs.writeFileSync(path.join(racine,fichier),html)
}
