// Un repère de 855 × 481 unités pour les couches et les ancrages.
// Les modèles de comparaison ne sont jamais ouverts par ce module.
const fs=require('node:fs')
const {resolve}=require('node:path')
const {createCanvas}=require('@napi-rs/canvas')
const p=require('../commun/pinceaux.cjs')
const {ovale,lumiere,groupe,ligne,Path2D,cuire}=p
function poser(x,y,k,fn,ky=Math.abs(k),a=0){
  groupe(c=>{c.translate(x,y);c.rotate(a);c.scale(k,ky);fn()})
}
function hasard(n){
  return ()=>((n=(Math.imul(n,1664525)+1013904223)>>>0)/4294967296)
}
function serie(fn,liste){for(const a of liste)fn(...a)}

// Appliquer la projection au pinceau seulement. L'axe, les extrémités et
// les centres des chevrons restent dans les coordonnées du plan.
function axe(plan,fn){
  const k=plan.hauteur/plan.largeur
  let i=0
  const s=new Path2D(plan.piste.replace(/-?\d+(?:\.\d+)?/g,n=>i++%2?Number(n)/k:n))
  poser(0,0,1,()=>fn(s,k),k)
}
function ruban(plan,bandes,finition){
  axe(plan,(s,k)=>{
    for(const [dy,l,t,a] of bandes){
      poser(0,dy/k,1,()=>ligne(s,typeof t==='function'?t(k):t,plan.largeur+l,a))
    }
    if(finition)groupe(c=>{
      c.clip(new Path2D(s).stroke({width:plan.largeur-5,cap:1,join:1}))
      finition(s,k,c)
    })
  })
}

function verifier(plan,id,decor){
  const c=createCanvas(1710,962).getContext('2d')
  c.scale(2,2)
  c.lineCap=c.lineJoin='round'
  axe(plan,(s,k)=>{
    c.save()
    c.scale(1,k)
    c.lineWidth=plan.largeur
    c.stroke(s)
    c.restore()
  })
  const route=c.getImageData(0,0,1710,962).data
  // Mesurer le contact avec la surface utile du socle, hors ombre.
  for(const [x,y] of plan.socles){
    const l=plan.diametre/2,b=plan.diametre*.284
    for(let i=0;i<64;i++){
      const a=i*Math.PI/32,u=x+l*Math.cos(a),t=y+plan.diametre*.05+b*Math.sin(a)
      if(route[(Math.round(t*2)*1710+Math.round(u*2))*4+3]>160){
        console.error(id+' • socle sur la piste en '+[x,y])
        process.exitCode=1
        break
      }
    }
  }
  c.clearRect(0,0,855,481)
  c.drawImage(decor,0,0,855,481)
  const motifs=c.getImageData(0,0,1710,962).data
  const contacts=new Map()
  for(let i=3;i<route.length;i+=4){
    if(route[i]>120&&motifs[i]>205){
      const xy=[((i>>2)%1710)/2,Math.floor((i>>2)/1710)/2]
      contacts.set(xy.map(v=>Math.floor(v/64)).join(),xy)
    }
  }
  if(contacts.size){
    console.error(id+' • décor sur la piste', [...contacts.values()])
    process.exitCode=1
    return
  }
  console.log(id+' • '+plan.socles.length+' socles dégagés')
}

function preparer(dossier,etude,options={}){
  const plan=require(resolve(dossier,'plan.json'))
  const sortie=resolve(dossier,'../calques')
  const couches={}
  // Les grands calques sont dessinés en double définition du modèle.
  function couche(nom,fn,rect=[0,0,855,481]){
    couches[nom]=[rect.map(a=>2*a),()=>poser(0,0,2,fn)]
  }
  const teinte=options.ombre||'1941a7'
  couche('ombre',()=>{
    ovale(2,11,43,21,teinte,.39)
    ovale(0,8,39,20,teinte,.69)
  },[-49,-17,98,51])
  couche('portail',()=>{
    ovale(-3,-5,25,8,teinte,.56)
    lumiere(15,-24,36,39,'ff7198',.52)
    lumiere(22,-12,44,13,'ffd87b',.86)
  },[-35,-66,104,78])
  couche('serre',()=>{
    ovale(-3,-4,52,9,teinte,.49)
    ovale(-1,-6,45,7,teinte,.6)
    if(options.feuillage)options.feuillage()
  },[-61,-43,122,53])
  if(options.motifs)options.motifs(couche)
  for(const id of plan.ordre){
    const recette=etude(id,plan[id])
    for(const nom of ['ciel','sol','relief','avant','piste','decor','bord']){
      const fn=recette[nom]
      if(!fn)continue
      couche(nom+'_'+id,()=>{
        fn()
        if(nom==='decor')groupe(c=>verifier(plan[id],id,c.canvas))
      },recette.cadres?.[nom])
    }
  }
  cuire(sortie,couches)
  const cadres={}
  for(const [nom,[r]] of Object.entries(couches))cadres[nom]=r.map(a=>a/2)
  fs.writeFileSync(resolve(sortie,'cadres.json'),JSON.stringify(cadres,null,2)+'\n')
  const source=fs.readFileSync(resolve(dossier,'../../../../assets/atlas/'+plan.profil+'/planete.svg'),'utf8')
  fs.writeFileSync(resolve(sortie,'planete.svg'), options.planete?options.planete(source):source)
}
module.exports={...p,poser,hasard,serie,axe,ruban,preparer}
