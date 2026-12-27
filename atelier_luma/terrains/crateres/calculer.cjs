// Fabrication hors ligne. Les PNG et la petite scène de sprites n'ont
// aucune dépendance vers les labos une fois exportés.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {horizon}=require('./ciel.cjs')
const {plateau,sommet}=require('./ile.cjs')
const {corniche}=require('./hameau.cjs')
const {largeur,profondeur,nombre,rayon,axe}=require('./moulin.cjs')
const {terrasses}=require('./hauteurs.cjs')
const {eau,moulin,cascades}=require('./bassins.cjs')
const {atlas}=require('./jardins.cjs')

// Conserver l’ordre des calques en jeu et regrouper les images par hauteur.
// Chaque motif garde une bordure transparente pour le filtrage au dézoom.
function ranger(){
  const rangees=[]
  let fin=6
  for(const piece of [...atlas].sort((a,b)=>b[1][3]-a[1][3])){
    const [,,w,b]=piece[1]
    let rangee=rangees.find(r=>r.x+w+6<=2048)
    if(!rangee){
      rangee={x:6,y:fin}
      rangees.push(rangee)
      fin+=b+6
    }
    piece[4]=[rangee.x,rangee.y]
    rangee.x+=w+6
  }
  if(fin>2048)throw Error('Planche trop haute pour le zoom')
  return [0,0,2048,fin]
}

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/crateres')
const assets='assets/atlas/nacre/crateres'
const cadre=[-320,-40,2560,1160]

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
  controler('Hors du plateau',relief)
  vue.drawImage(parois,0,0)
  controler('Paroi',relief)
  vue.drawImage(lagunes,0,0)
  controler('Bassin',relief)
  const roulis=[-4,0,4]
  const angles={Lunette:[-36,-27,-18],Roue:[0,7.5,15,22.5],Bateau:roulis,Barque:roulis,BateauRose:roulis,
    Casque:[-8,0,12],Canne:[-10,0,9],BotteDroite:[-15,0,15],BotteGauche:[-15,0,15]}
  for(const [nom,[x,y,w,b],,pivot,[u,t]] of atlas){
    for(const angle of angles[nom]||[0]){
      vue.save()
      if(pivot){
        vue.translate(pivot[0],pivot[1])
        vue.scale(nom==='Roue'?largeur:pivot[2],pivot[2])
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
    horizon:[[0,0,1280,720],()=>poser(0,0,2/3,horizon)],
    // Garder le cadre de l'île. Les deux bandes de ciel ne deviennent
    // visibles que sur écran large ou lorsque la caméra prend du recul.
    nuages:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,horizon))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,horizon))
    }],
    // Le terrain déborde de part et d'autre du 16:9. Le rapport 1,6
    // garde la texture à 4096 px même avec ces prolongements.
    relief:[cadre.map(a=>a*.8),()=>poser(0,0,.8,()=>{
      moulin(lagunes)
      plateau()
      terrasses(parois,plan)
      eau(lagunes)
      corniche()
    })],
    jardins:[ranger(),()=>{
      for(const [,[x,y,w,b],fn,,[u,t]] of atlas){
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
    '[node name="Jardins" type="Node2D"]','script = ExtResource("eau")',
    `cascades = PackedVector4Array(${cascades.flat().join(', ')})`,
    `profondeur = Vector2(${profondeur.join(', ')})`,
    `rayon = ${rayon}.0`,`pales = ${nombre}`
  ]
  for(const [nom,[x,y,w,b],,pivot,[u,t]] of atlas){
    if(nom==='Canne')lignes.push('','[node name="Fil" type="Node2D" parent="."]')
    const roue=nom==='Roue'
    if(roue){
      lignes.push('','[node name="Aubes" type="Node2D" parent="."]',
        `position = Vector2(${axe.join(', ')})`,
        '','[node name="Face" type="Node2D" parent="."]',
        `position = Vector2(${axe.join(', ')})`,`scale = Vector2(${largeur}, 1)`)
    }
    const [a,z,k]=roue?[0,0,1]:pivot||[x,y,1]
    lignes.push('',`[node name="${nom}" type="Sprite2D" parent="${roue?'Face':'.'}"]`,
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
