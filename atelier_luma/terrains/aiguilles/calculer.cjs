// Carte 13. Calcul hors jeu, à partir de la scène de campagne.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {cuire,poser,groupe,masque}=require('../../labo_desert/dessin/gres.cjs')
const {ciel}=require('./horizon.cjs')
const {plateau,cime}=require('./gres.cjs')
const {nuees,flux}=require('./sabliere.cjs')
const {pieces}=require('./canyon.cjs')
const {controle}=require('./controle.cjs')
const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/aiguilles')
const assets='assets/atlas/desert/aiguilles'
const cadre=[0,64,1920,1016]
const releve=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','aiguilles'],{encoding:'utf8'})
const plan=JSON.parse(releve.trim().split('\n').at(-1))
const test=controle(plan,cime)

function rangement(){
  let x=8,y=8,bas=8
  for(const p of [...pieces].sort((a,b)=>b.cadre[3]-a.cadre[3])){
    const [,,w,b]=p.cadre
    if(x+w>1016){x=8;y=bas+8}
    p.atlas=[x,y]
    bas=Math.max(y+b,bas)
    x+=w+8
  }
  return [0,0,1024,bas+8]
}

function canyon(){
  for(const {cadre:[a,b,w,d],atlas:[x,y],dessin} of pieces){
    masque([[x,y],[x+w,y],[x+w,y+d],[x,y+d]],()=>poser(x-a,y-b,1,dessin))
  }
  groupe(c=>test.motifs(c.canvas,pieces))
}

function panorama(){
  function paysage(){ciel();nuees()}
  masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,paysage))
  masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,paysage))
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/aiguilles.gd" id="vent"]',
    '[ext_resource type="Texture2D" path="res://'+assets+'/canyon.png" id="atlas"]','',
    '[node name="Canyon" type="Node2D"]','script = ExtResource("vent")',
    'chute = Vector4('+flux.join(', ')+')'
  ]
  for(const {nom,cadre:[a,b,w,d],position:[x,y],atlas:[u,t]} of pieces){
    lignes.push('','[node name="'+nom+'" type="Sprite2D" parent="."]')
    if(nom==='Paupieres')lignes.push('visible = false')
    if(nom==='Joyau')lignes.push('modulate = Color(1, 1, 1, 0)')
    lignes.push(
      'position = Vector2('+x+', '+y+')','scale = Vector2(0.5, 0.5)',
      'texture = ExtResource("atlas")','centered = false',
      'offset = Vector2('+2*a+', '+2*b+')',
      'region_enabled = true','region_rect = Rect2('+[u,t,w,d].map(n=>n*2).join(', ')+')',
      'region_filter_clip_enabled = true')
  }
  return lignes.join('\n')+'\n'
}

cuire(sortie,{
  horizon:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
  panorama:[[0,0,512,720],panorama],
  relief:[cadre,()=>plateau(test.verifier)],
  canyon:[rangement(),canyon]
})
fs.writeFileSync(join(sortie,'pieces.json'),JSON.stringify(pieces))
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['horizon.png','panorama.png','relief.png','canyon.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/canyon.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/aiguilles.tres'),`[gd_resource type="Resource" format=3]

[ext_resource type="Script" path="res://scripts/presentation/map/terrain/relief_precalcule.gd" id="relief"]
[ext_resource type="Texture2D" path="res://assets/atlas/desert/aiguilles/relief.png" id="sol"]

[resource]
script = ExtResource("relief")
image = ExtResource("sol")
cadre = Rect2(${cadre.join(', ')})
remplace_details = true
signature = ${plan.signature}
`)
}
