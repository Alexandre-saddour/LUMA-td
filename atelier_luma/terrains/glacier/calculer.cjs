// Dessins en double définition. Seuls le relief, le panorama et la planche
// des pièces articulées sont livrés au jeu, sans dépendance à Node.js.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {cuire,poser,masque,groupe}=require('../pont/glace.cjs')
const {nuit}=require('./nuit.cjs')
const {calotte}=require('./calotte.cjs')
const pins=require('./sapiniere.cjs')
const instrument=require('./observatoire.cjs')
const narval=require('./narval.cjs')

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/glacier')
const assets='assets/atlas/glace/glacier'
const cadre=[72,180,1780,862]
const atlas={
  Foret:[[192,85,314,254],pins.foret],
  Bosquet:[[1490,92,275,239],pins.bois],
  Orgues:[[737,120,199,151],pins.orgues],
  Eperon:[[213,533,146,99],pins.eperon],
  Pente:[[1543,470,284,265],pins.cote],
  Roue:[[-85,-85,170,170],instrument.anneau],
  Orbite:[[-114,-63,228,126],instrument.orbite],
  Satellite:[[-22,-22,44,44],instrument.satellite],
  Pavillon:[[-224,-19,448,154],instrument.socle],
  Etoile:[[-108,-106,216,212],instrument.astre],
  Queue:[[-83,-94,120,115],narval.queue],
  Corps:[[-182,-146,364,230],narval.corps],
  Nageoire:[[-103,-14,119,76],narval.nageoire],
  Oeil:[[-14,-16,28,32],narval.oeil],
  Repos:[[-14,-7,28,20],narval.repos]
}
function baleine(nom,x,y,k){
  return {nom,x,y,k,a:.08,enfants:[
    {nom:'Queue',x:-113,y:3},{nom:'Corps'},{nom:'Nageoire',x:10,y:31},
    {nom:'Oeil',x:51,y:-3},{nom:'Repos',x:51,y:-3,masque:true}
  ]}
}
const decor=[
  {nom:'Foret'},{nom:'Orgues'},{nom:'Bosquet'},{nom:'Pente'},{nom:'Eperon'},
  {nom:'Observatoire',x:1406,y:176,k:.97,enfants:[
    {nom:'Roue'},{nom:'Orbite',a:-.33},{nom:'Etoile'},{nom:'Satellite',x:101.226,y:-34.673},{nom:'Pavillon'}
  ]},
  baleine('Narval',234,753,.75),baleine('Petit',413,820,.41)
]

// Huit pixels d'écart limitent la pollution entre régions dans les mipmaps.
function ranger(){
  let u=4,t=4,fin=0
  for(const piece of Object.values(atlas).sort((a,b)=>b[0][3]-a[0][3])){
    const [,,w,b]=piece[0]
    if(u+w>1020){u=4;t=fin+8}
    piece[2]=[u,t]
    u+=w+8
    fin=Math.max(fin,t+b)
  }
  return [0,0,1024,fin+4]
}
function peindre(plan){
  cuire(sortie,{
    nuit:[[0,0,1280,720],()=>poser(0,0,2/3,nuit)],
    large:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,nuit))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,nuit))
    }],
    relief:[cadre,calotte],
    polaire:[ranger(),()=>{
      for(const [[x,y,w,b],dessin,[u,t]] of Object.values(atlas)){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,dessin))
      }
      groupe(c=>require('./controle.cjs').verifier(plan,c.canvas,atlas,decor))
    }]
  })
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/polaire.gd" id="script"]',
    '[ext_resource type="Texture2D" path="res://'+assets+'/polaire.png" id="atlas"]','',
    '[node name="Polaire" type="Node2D"]','script = ExtResource("script")'
  ]
  function noeuds(liste,parent){
    for(const {nom,x=0,y=0,k=1,a=0,enfants,masque} of liste){
      const type=enfants?'Node2D':'Sprite2D'
      lignes.push('','[node name="'+nom+'" type="'+type+'" parent="'+parent+'"]')
      if(masque)lignes.push('visible = false')
      if(x||y)lignes.push('position = Vector2('+x+', '+y+')')
      if(a)lignes.push('rotation = '+a)
      if(enfants){
        if(k!==1)lignes.push('scale = Vector2('+k+', '+k+')')
        noeuds(enfants,nom)
      }else{
        const [[dx,dy,w,b],,[u,t]]=atlas[nom]
        lignes.push('scale = Vector2(0.5, 0.5)','texture = ExtResource("atlas")','centered = false',
          'offset = Vector2('+2*dx+', '+2*dy+')','region_enabled = true',
          'region_rect = Rect2('+[u,t,w,b].map(n=>n*2).join(', ')+')','region_filter_clip_enabled = true')
      }
    }
  }
  noeuds(decor,'.')
  return lignes.join('\n')+'\n'
}

const releve=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','glacier'],{encoding:'utf8'})
const plan=JSON.parse(releve.trim().split('\n').at(-1))
peindre(plan)
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['nuit.png','large.png','relief.png','polaire.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/polaire.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/glacier.tres'),`[gd_resource type="Resource" format=3]

[ext_resource type="Script" path="res://scripts/presentation/map/terrain/relief_precalcule.gd" id="relief"]
[ext_resource type="Texture2D" path="res://${assets}/relief.png" id="sol"]

[resource]
script = ExtResource("relief")
image = ExtResource("sol")
cadre = Rect2(${cadre.join(', ')})
remplace_details = true
signature = ${plan.signature}
`)
}
