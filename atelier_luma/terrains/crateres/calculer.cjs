// Fabrication hors ligne. Les PNG et la petite scène de sprites n'ont
// aucune dépendance vers les labos une fois exportés.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {fond,sommet}=require('./ile.cjs')
const {terrasses}=require('./hauteurs.cjs')
const {eau}=require('./bassins.cjs')
const {atlas}=require('./jardins.cjs')

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/crateres')
const assets='assets/atlas/nacre/crateres'
const cadre=[32,128,1856,912]

function relever(){
  const sortie=execFileSync('godot',['--headless','--path',racine,'--script',
    'res://atelier_luma/terrains/relever.gd','--','crateres'],{encoding:'utf8'})
  return JSON.parse(sortie.trim().split('\n').at(-1))
}

// Même projection qu'Empreinte. Inclure la tranche vers le bas quand
// on vérifie la continuité du sol sous les deux bords de la piste.
function reserver(plan,marge,tranche=0){
  const c=createCanvas(1920,1080).getContext('2d')
  const projection=plan.projection
  c.lineWidth=plan.largeur+2*marge
  c.lineCap=c.lineJoin='round'
  c.scale(1,projection)
  for(const voie of plan.voies){
    const p=new Path2D()
    p.moveTo(voie[0][0],voie[0][1]/projection)
    for(let i=1;i<voie.length;i++){
      const [x,y,a,b]=voie[i],[,,,,u,w]=voie[i-1]
      p.bezierCurveTo(u,w/projection,a,b/projection,x,y/projection)
    }
    c.stroke(p)
    if(tranche){
      c.save()
      c.translate(0,tranche)
      c.stroke(p)
      c.restore()
    }
  }
  c.resetTransform()
  for (const [x,y] of Object.values(plan.socles)){
    c.beginPath()
    c.ellipse(x,y+3,31,20,0,0,2*Math.PI)
    c.fill()
  }
  return c.getImageData(0,0,1920,1080).data
}

// Vérifier les silhouettes avant que la chaussée ne les recouvre.
function verifier(plan,motifs,lagunes,parois){
  // Les 6,6 unités de tranche sont mesurées avant la projection de chemin_03.svg.
  const relief=reserver(plan,8,6.6)
  const reserve=reserver(plan,3)
  const collisions=[]

  const vue=createCanvas(1920,1080).getContext('2d')
  function controler(nom,zone=reserve){
    const pixels=vue.getImageData(0,0,1920,1080).data
    for(let i=3;i<zone.length;i+=4){
      if(zone[i]>100 && pixels[i]>96){
        const p=(i-3)/4
        collisions.push(nom+' ('+p%1920+', '+Math.floor(p/1920)+')')
        break
      }
    }
    vue.clearRect(0,0,1920,1080)
  }
  const exterieur=new Path2D(sommet)
  exterieur.rect(0,0,1920,1080)
  vue.fill(exterieur,'evenodd')
  controler("Hors de l'île",relief)
  vue.drawImage(parois,0,0)
  controler('Paroi',relief)
  vue.drawImage(lagunes,0,0)
  controler('Bassin',relief)
  const angles={Lunette:[-36,-27,-18],Lanterne:[-5,0,5],Bateau:[-4,0,4]}
  for(const [nom,[x,y,w,b],[u,t],,pivot] of atlas){
    for(const angle of angles[nom]||[0]){
      vue.save()
      if(pivot){
        vue.translate(pivot[0],pivot[1])
        vue.scale(pivot[2],pivot[2])
        vue.rotate(angle*Math.PI/180)
      }
      vue.drawImage(motifs,u*2,t*2,w*2,b*2,x,y,w,b)
      vue.restore()
    }
    controler(nom)
  }
  if(collisions.length)throw Error('Décor sur une voie ou un socle • '+collisions.join(' / '))
  console.log(`${plan.voies.length} pistes et ${Object.keys(plan.socles).length} socles dégagés`)
}

function dessiner(plan){
  const lagunes=createCanvas(1920,1080).getContext('2d')
  const parois=createCanvas(1920,1080).getContext('2d')
  cuire(sortie,{
    horizon:[[0,0,1280,720],()=>poser(0,0,2/3,fond)],
    // Garder le cadre de l'île. Les deux bandes de ciel ne deviennent
    // visibles que sur écran large ou lorsque la caméra prend du recul.
    nuages:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,fond))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,fond))
    }],
    relief:[cadre,()=>{
      terrasses(parois)
      eau(plan,lagunes)
    }],
    jardins:[[0,0,1024,672],()=>{
      for(const [,[x,y,w,b],[u,t],fn] of atlas){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,fn))
      }
      groupe(ctx=>verifier(plan,ctx.canvas,lagunes.canvas,parois.canvas))
    }]
  })
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/crateres.gd" id="eau"]',
    `[ext_resource type="Texture2D" path="res://${assets}/jardins.png" id="motifs"]`,'',
    '[node name="Jardins" type="Node2D"]','script = ExtResource("eau")'
  ]
  for(const [nom,[x,y,w,b],[u,t],,pivot] of atlas){
    const [a,z,k]=pivot||[x,y,1]
    lignes.push('',`[node name="${nom}" type="Sprite2D" parent="."]`,
      `position = Vector2(${a}, ${z})`,`scale = Vector2(${k/2}, ${k/2})`,
      'texture = ExtResource("motifs")','centered = false')
    if(pivot)lignes.push(`offset = Vector2(${2*x}, ${2*y})`)
    lignes.push('region_enabled = true',`region_rect = Rect2(${2*u}, ${2*t}, ${2*w}, ${2*b})`,'region_filter_clip_enabled = true')
  }
  return lignes.join('\n')+'\n'
}

function produire(plan){
  dessiner(plan)
  if(process.argv.includes('essai'))return
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['horizon.png','nuages.png','relief.png','jardins.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/jardins_crateres.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/crateres.tres'),`[gd_resource type="Resource" format=3]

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

produire(relever())
