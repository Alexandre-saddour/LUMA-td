// Fabrication hors ligne. Les PNG et la petite scène de sprites n'ont
// aucune dépendance vers les labos une fois exportés.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ciel}=require('./ciel.cjs')
const {heraut}=require('./heraut.cjs')
const {ile,sommet}=require('./ile.cjs')
const {terrasses}=require('./hauteurs.cjs')
const {eau,deversoirs}=require('./bassins.cjs')
const {chutes}=require('./canaux.cjs')
const {atlas}=require('./port.cjs')

// Conserver l’ordre des calques en jeu et regrouper les images par hauteur.
// Chaque motif garde une bordure transparente pour le filtrage au dézoom.
function ranger(){
  const rangees=[]
  let fin=6
  for(const piece of [...atlas].sort((a,b)=>b[1][3]-a[1][3])){
    const [,,w,b]=piece[1]
    let r=rangees.find(l=>l.x+w+6<=2048)
    if(!r){
      r={x:6,y:fin}
      rangees.push(r)
      fin+=b+6
    }
    piece[4]=[r.x,r.y]
    r.x+=w+6
  }
  if(fin>2048)throw Error('Planche trop haute • '+fin)
  return [0,0,2048,fin]
}

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/croissant')
const assets='assets/atlas/nacre/croissant'
const cadre=[-320,136,2560,944]

function relever(){
  const sortie=execFileSync('godot',['--headless','--path',racine,'--script',
    'res://atelier_luma/terrains/relever.gd','--','croissant'],{encoding:'utf8'})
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
  // Les 9 unités de tranche sont mesurées avant la projection de chemin_croissant.svg.
  const relief=reserver(plan,6,9)
  const reserve=reserver(plan,3,9)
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
  // L'eau ne passe sous la voie qu'à l'intérieur de ses deux ponts.
  for(const lit of plan.cours){
    const pont=lit.ponts[0]
    vue.save()
    vue.transform(...pont.pose)
    vue.clearRect(-pont.longueur,-pont.largeur-15,2*pont.longueur,2*pont.largeur+30)
    vue.restore()
  }
  controler('Bassin',relief)
  // Réserver la silhouette du héraut, de la pointe du plumet
  // au pavillon de la trompette, y compris pendant la levée du bras.
  vue.fillRect(351,628,212,162)
  controler("Héraut")
  for(const piece of atlas){
    const [nom,[x,y,w,b],,pivot,[u,t]]=piece
    if(heraut.includes(piece))continue
    for(const angle of pivot?[-.16,0,.16]:[0]){
      vue.save()
      if(pivot){
        vue.translate(pivot[0],pivot[1])
        vue.scale(pivot[2],pivot[2])
        vue.rotate(angle)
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
    horizon:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
    // Garder le cadre de l'île. Les deux bandes de ciel ne deviennent
    // visibles que sur écran large ou lorsque la caméra prend du recul.
    nuages:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,ciel))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,ciel))
    }],
    relief:[cadre,()=>{
      ile()
      terrasses(parois,plan)
      eau(lagunes,plan)
    }],
    port:[ranger(),()=>{
      for(const [,[x,y,w,b],fn,,[u,t]] of atlas){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,fn))
      }
      groupe(ctx=>verifier(plan,ctx.canvas,lagunes.canvas,parois.canvas))
    }]
  })
}

function scene(plan){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/port_croissant.gd" id="port"]',
    `[ext_resource type="Texture2D" path="res://${assets}/port.png" id="motifs"]`,'',
    '[node name="Port" type="Node2D"]','script = ExtResource("port")',
    `cascades = PackedVector4Array(${chutes(plan).flat().join(', ')})`,
    `deversoirs = PackedVector4Array(${deversoirs.flat().join(', ')})`
  ]
  for(const piece of atlas){
    const [nom,[x,y,w,b],,pivot,[u,t]]=piece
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
  for(const nom of ['horizon.png','nuages.png','relief.png','port.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/port_croissant.tscn'),scene(plan))
  fs.writeFileSync(join(racine,'content/terrains/croissant.tres'),`[gd_resource type="Resource" format=3]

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

produire(relever())
