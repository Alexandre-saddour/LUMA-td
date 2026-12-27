// Carte 12. Le seul plan de construction est celui de la scène Godot.
const fs = require('node:fs')
const {join,resolve} = require('node:path')
const {execFileSync} = require('node:child_process')
const {createCanvas,Path2D} = require('@napi-rs/canvas')
const {cuire,poser,groupe,masque,tracer} = require('../../labo_desert/dessin/gres.cjs')
const {ciel} = require('./ciel.cjs')
const {ile,sommet} = require('./ile.cjs')
const {sources,chutes} = require('./sources.cjs')
const {motifs} = require('./sanctuaire.cjs')
const racine = resolve(__dirname,'../../..')
const sortie = join(racine,'build/desert')
const assets = 'assets/atlas/desert/sphinx'
const cadre = [0,96,1920,984]
const releve = execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','desert'],{encoding:'utf8'})
const plan = JSON.parse(releve.trim().split('\n').at(-1))

function calque(){
  return createCanvas(1920,1080).getContext('2d')
}

// Réserver le tablier, sa tranche et le pied de chaque support.
function emprise(){
  const c=calque(),k=plan.projection
  c.lineCap=c.lineJoin='round'
  c.lineWidth=plan.largeur+14
  c.scale(1,k)
  for(const voie of plan.voies){
    const p=new Path2D()
    p.moveTo(voie[0][0],voie[0][1]/k)
    for(let i=1;i<voie.length;i++){
      const [x,y,a,b]=voie[i],[,,,,u,w]=voie[i-1]
      p.bezierCurveTo(u,w/k,a,b/k,x,y/k)
    }
    c.stroke(p)
    c.translate(0,8)
    c.stroke(p)
    c.translate(0,-8)
  }
  c.resetTransform()
  for(const [x,y] of Object.values(plan.socles)){
    c.beginPath()
    c.ellipse(x,y+3,31,20,0,0,2*Math.PI)
    c.fill()
  }
  return c.getImageData(0,0,1920,1080).data
}

const reserve=emprise(),test=calque(),erreurs=new Set()
function controler(nom){
  const pixels=test.getImageData(0,0,1920,1080).data
  for(let i=3;i<reserve.length;i+=4){
    if(reserve[i]>100 && pixels[i]>80){
      const p=(i-3)/4
      erreurs.add(nom+' ('+p%1920+', '+Math.floor(p/1920)+')')
      break
    }
  }
  test.clearRect(0,0,1920,1080)
}
function obstacle(nom,contour){
  test.fill(tracer(contour))
  controler(nom)
}

function ranger(){
  let u=8,t=8,fin=0
  for(const piece of [...motifs].sort((a,b)=>b[1][3]-a[1][3])){
    const [,,w,b]=piece[1]
    if(u+w>1208){u=8;t=fin+8}
    piece[4]=[u,t]
    u+=w+8
    fin=Math.max(fin,t+b)
  }
  return [0,0,1216,fin+8]
}

function verifierMotifs(ctx){
  for(const [nom,[x,y,w,b],,pivot,[u,t]] of motifs){
    const rgba=ctx.getImageData(2*u,2*t,2*w,2*b).data
    for(let i=0;i<4*w*b;i++){
      if((i<2*w || i>=2*w*(2*b-1) || i%(2*w)===0 || i%(2*w)===2*w-1) && rgba[4*i+3]>16){
        erreurs.add('Découpe de '+nom+' à '+(i%(2*w)/2+x)+','+(Math.floor(i/(2*w))/2+y))
        break
      }
    }
    for(const angle of pivot?[-.05,0,.05]:[0]){
      test.save()
      if(pivot){
        const [px,py,k,a]=pivot
        test.translate(px,py)
        test.rotate(a+angle)
        test.scale(k,Math.abs(k))
      }
      test.drawImage(ctx.canvas,u*2,t*2,w*2,b*2,x,y,w,b)
      test.restore()
      controler(nom)
    }
  }
}

function dessiner(){
  const exterieur=new Path2D(sommet)
  exterieur.rect(0,0,1920,1080)
  test.fill(exterieur,'evenodd')
  controler("Hors de l'île")
  cuire(sortie,{
    horizon:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
    panorama:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,ciel))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,ciel))
    }],
    relief:[cadre,()=>{
      ile(obstacle)
      sources(obstacle)
    }],
    sanctuaire:[ranger(),()=>{
      for(const [,[x,y,w,b],fn,,[u,t]] of motifs){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,fn))
      }
      groupe(verifierMotifs)
    }]
  })
  fs.writeFileSync(join(sortie,'motifs.json'),JSON.stringify(motifs))
  if(erreurs.size) throw Error([...erreurs].join(' / '))
  console.log(`Oasis du sphinx • ${plan.voies.length} pistes, ${Object.keys(plan.socles).length} socles dégagés • ${motifs.length} motifs`)
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/sphinx.gd" id="sphinx"]',
    `[ext_resource type="Texture2D" path="res://${assets}/sanctuaire.png" id="motifs"]`,'',
    '[node name="Sanctuaire" type="Node2D"]','script = ExtResource("sphinx")',
    `cascades = PackedVector4Array(${chutes.flat().join(", ")})`
  ]
  for(const [nom,[x,y,w,b],,pivot,[u,t]] of motifs){
    const [px,py,k,a]=pivot||[x,y,1,0]
    lignes.push('',`[node name="${nom}" type="Sprite2D" parent="."]`,
      `position = Vector2(${px}, ${py})`,`scale = Vector2(${k/2}, ${Math.abs(k)/2})`,
      'texture = ExtResource("motifs")','centered = false')
    if(nom==="Eveil")lignes.push("visible = false")
    if(a)lignes.push('rotation = '+a)
    if(pivot)lignes.push(`offset = Vector2(${2*x}, ${2*y})`)
    lignes.push('region_enabled = true',`region_rect = Rect2(${2*u}, ${2*t}, ${2*w}, ${2*b})`,'region_filter_clip_enabled = true')
  }
  return lignes.join('\n')+'\n'
}

dessiner()
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['horizon.png','panorama.png','relief.png','sanctuaire.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/sanctuaire_sphinx.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/sphinx.tres'),`[gd_resource type="Resource" format=3]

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
