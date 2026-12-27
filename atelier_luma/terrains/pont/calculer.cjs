// Génération hors ligne du Pont de givre. Les scènes exportées ne dépendent
// ni des labos ni de Node.js. La courbe de la piste reste celle de Godot.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {cuire,poser,masque,groupe}=require('./glace.cjs')
const {horizon}=require('./horizon.cjs')
const {ile,promontoire}=require('./banquise.cjs')
const {lanternes}=require('./lanternes.cjs')
const {torrent}=require('./torrent.cjs')
const {foret,bosquet,rochers,clairiere}=require('./bois.cjs')
const {refuge}=require('./refuge.cjs')
const phoque=require('./phoque.cjs')
const {verifier}=require('./controle.cjs')

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/pont')
const assets='assets/atlas/glace/pont'
const cadre=[32,142,1856,938]

// Le corps, la tête et les yeux partagent les mêmes repères que l'animation.
// Les huit pixels entre régions préservent les contours en vue éloignée.
const pieces=[
  {nom:'Foret',rect:[193,72,366,215],dessin:foret},
  {nom:'Cristaux',rect:[580,140,188,154],dessin:()=>poser(25,-3,1,clairiere)},
  {nom:'Chalet',rect:[1300,56,484,232],dessin:refuge},
  {nom:'Geode',rect:[1619,463,163,120],dessin:rochers},
  {nom:'Bosquet',rect:[10,485,355,253],dessin:bosquet},
  {nom:'Glacon',rect:[-179,-62,358,143],dessin:phoque.glacon,parent:'Radeau'},
  {nom:'Queue',rect:[-15,-43,68,56],dessin:phoque.nageoires,parent:'Radeau',pivot:[68,-19]},
  {nom:'Corps',rect:[-92,-90,182,112],dessin:phoque.corps,parent:'Radeau'},
  {nom:'Fourrure',rect:[-62,-64,122,107],dessin:phoque.tete,parent:'Radeau/Tete'},
  {nom:'Sommeil',rect:[-39,-11,68,22],dessin:()=>phoque.yeux(false),parent:'Radeau/Tete'},
  {nom:'Reveil',rect:[-39,-11,68,22],dessin:()=>phoque.yeux(true),parent:'Radeau/Tete'}
]

function ranger(){
  let u=4,t=4,fin=0
  for(const p of [...pieces].sort((a,b)=>b.rect[3]-a.rect[3])){
    const [,,w,b]=p.rect
    if(u+w>1018){u=4;t=fin+8}
    p.uv=[u,t]
    u+=w+8
    fin=Math.max(fin,t+b)
  }
  return [0,0,1024,fin+4]
}

function dessiner(plan){
  cuire(sortie,{
    horizon:[[0,0,1280,720],()=>poser(0,0,2/3,horizon)],
    // Prolonger l'horizon sur les deux côtés pour les écrans larges.
    large:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,horizon))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,horizon))
    }],
    relief:[cadre,()=>{
      ile()
      lanternes(plan)
      torrent(plan)
      promontoire()
    }],
    fjord:[ranger(),()=>{
      for(const {rect:[x,y,w,b],uv:[u,t],dessin} of pieces){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,dessin))
      }
      groupe(c=>verifier(plan,c.canvas,pieces))
    }]
  })
}

function scene(plan){
  const [x,y]=plan.cours[0].points.at(-1)
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/fjord.gd" id="fjord"]',
    `[ext_resource type="Texture2D" path="res://${assets}/fjord.png" id="motifs"]`,'',
    '[node name="Fjord" type="Node2D"]','script = ExtResource("fjord")',
    `cascade = Vector2(${x}, ${y})`,'',
    '[node name="Radeau" type="Node2D" parent="."]','position = Vector2(1647, 792)'
  ]
  for(const {nom,rect:[x,y,w,b],uv:[u,t],parent,pivot} of pieces){
    if(nom==='Fourrure')lignes.push('','[node name="Tete" type="Node2D" parent="Radeau"]','position = Vector2(-33, -39)')
    const [a,z]=pivot||(parent?[0,0]:[x,y])
    lignes.push('',`[node name="${nom}" type="Sprite2D" parent="${parent||'.'}"]`)
    if(nom==='Reveil')lignes.push('visible = false')
    lignes.push(`position = Vector2(${a}, ${z})`,'scale = Vector2(0.5, 0.5)',
      'texture = ExtResource("motifs")','centered = false')
    if(parent)lignes.push(`offset = Vector2(${2*x}, ${2*y})`)
    lignes.push('region_enabled = true',`region_rect = Rect2(${2*u}, ${2*t}, ${2*w}, ${2*b})`,'region_filter_clip_enabled = true')
  }
  return lignes.join('\n')+'\n'
}

const releve=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','pont'],{encoding:'utf8'})
const plan=JSON.parse(releve.trim().split('\n').at(-1))
dessiner(plan)
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['horizon.png','large.png','relief.png','fjord.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/fjord.tscn'),scene(plan))
  fs.writeFileSync(join(racine,'content/terrains/pont.tres'),`[gd_resource type="Resource" format=3]

[ext_resource type="Script" path="res://scripts/presentation/map/terrain/relief_precalcule.gd" id="relief"]
[ext_resource type="Texture2D" path="res://${assets}/relief.png" id="sol"]

[resource]
script = ExtResource("relief")
image = ExtResource("sol")
cadre = Rect2(${cadre.join(', ')})
remplace_details = true
signature = ${plan.signature}
signature_cours = ${plan.signature_cours}
`)
}
