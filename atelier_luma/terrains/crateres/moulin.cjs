const {forme,v,h,gradient,ligne,ovale,lumiere,poser,galet,lotier}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {palme,buisson,bouquet,fleur}=require('../jardin/flore.cjs')
const {coquille}=require('./hameau.cjs')

// La roue est circulaire dans son plan. Le nœud de face comprime les
// rayons en X après la rotation. Le moyeu garde son éclat en haut à gauche.
const axe=[342,176], profondeur=[-44,-12], rayon=94, largeur=.86, nombre=12

function cercle(r,color,ep){
  const p=[]
  for(let i=0;i<=120;i++){
    const a=2*Math.PI*i/120
    p.push([Math.cos(a)*r,Math.sin(a)*r])
  }
  ligne(p,color,ep)
}
function tambour(){
  // Le demi-cylindre entre les deux jantes assombrit les intervalles
  // entre les aubes. Les tangentes dépendent de la projection du disque.
  const milieu=Math.atan2(profondeur[1],profondeur[0]/largeur)
  const bord=(z,r)=>Array.from({length:81},(_,i)=>{
    const a=milieu+Math.PI*(i/80-.5)
    return [axe[0]+r*largeur*Math.cos(a)+z*profondeur[0],
            axe[1]+r*Math.sin(a)+z*profondeur[1]]
  })
  ovale(301,177,91,105,'152c86',.46)
  forme([...bord(1,rayon),...bord(0,rayon).reverse()],
    v(70,270,'ffb342','8f3517','903c14','4b2140','ffad28'))
  forme([...bord(.99,rayon-2),...bord(.07,rayon-2).reverse()],
    gradient(208,101,271,211,'80341d','c66515','a4481c','492340'))
  ligne(bord(.16,rayon-4),'602032',5,.71)
  poser(axe[0]+profondeur[0],axe[1]+profondeur[1],largeur,()=>{
    cercle(rayon,'9a3e18',18)
    cercle(rayon,gradient(-62,-77,59,86,'fff6a2','ffbd23','e06011','983115'),14)
    ligne('M-100 -18C-93 -82 -26 -132 48 -89','fff8b4',2.4)
    ovale(2,1,25,24,h(-24,17,'ea6611','a63516','ec851a'))
    forme('M-5 24L48 35L54 -13L2 -23Z',v(-23,32,'fb9a18','87261b','4a2266'))
  },1)
}

function rayons(){
  for(let i=0;i<nombre;i++)poser(0,0,1,()=>{
    forme('M-11 -9L-8 -94H8L10 -9Z',h(-11,10,'7c2d10','97400e','cd5f13'))
    forme('M-6 -23L-6 -91L8 -91L10 -22Z',h(-6,10,'ffd75a','ffaf15','eb6916'))
    ligne('M-6 -29V-87','fff794',1.8)
    ovale(0,-82,2.4,2.6,'b64d0d')
    ovale(0,-83,1.65,1.7,'ffe798')
  },1,i*2*Math.PI/nombre)
}

function devant(){
  poser(...axe,largeur,()=>{
    cercle(rayon-2,'9f421f',18)
    cercle(rayon+1,'fff1ae',16)
    cercle(rayon+1,gradient(-36,-95,44,106,'fff5ae','ffbf24','f98908','ffb322','fd8c0c'),13.5)
    cercle(rayon-7,'ffd27e',1.8)
    ligne('M-96 -36Q-74 -96 -20 -101','fffef4',2.1)
    ovale(-3,4,36,35,'6d2927',.84)
    ovale(0,0,34,34,gradient(-25,-26,20,26,'fff59b','ffa417','e66716','bb4020'))
    ovale(2,-1,30,30,v(-30,29,'fffccc','ffb865','ffe9bd'))
    ovale(4,-2,26,26,gradient(-11,-22,14,22,'fffdf6','fff3cd','ffa886','dc8172'))
    ovale(0,-6,19,17,'fff3f6',.59)
    forme('M6 -22Q8 -6 22 -5Q8 -3 5 15Q3 -3 -12 -3Q2 -7 6 -22Z','fffdf3')
    ligne('M6 -22Q8 -6 22 -5Q8 -3 5 15Q3 -3 -12 -3Q2 -7 6 -22Z','ffcd62',1.2)
    lumiere(5,-6,39,39,'fffcdf',.44)
  },1)
  // Les pales passent derrière l'écume et la boutique de la rive.
  for(const [x,y,r] of [[221,265,14],[248,270,11],[266,263,16],[286,272,18],[312,276,12],[335,269,14],[353,264,10]]){
    ovale(x,y,r,r*.75,v(y-r,y+r,'ffffff','c4fcff','00c8e900'))
  }
  forme('M208 267Q226 246 244 264Q263 249 278 269Q309 257 325 274Q335 254 352 270L295 286L211 281Z',v(253,284,'fffefd','bffeff','12d9fc'))
  ligne('M214 275Q257 266 273 279Q322 288 353 276','e0ffff',4)
  forme('M310 269Q358 264 376 227Q420 201 524 213Q528 226 497 229C377 218 457 284 310 269Z',
    h(302,520,'aea4ff','fff6e6','ffe3cf','fff6e4'))
}

function echoppe(){
  ovale(0,2,40,5,'5d408c',.48)
  for(const a of [-31,32]){
    ligne([[a,0],[a,-51]],'a74c1f',5)
    ligne([[a-1,0],[a-1,-51]],'ffbc41',3)
  }
  forme('M-34 -11L33 -14L37 -9L-31 -5Z','ffc145')
  forme('M-31 -6L35 -11V-7L-30 -2Z','994710')
  forme('M-43 -54L17 -59L42 -49V-42L-33 -38Z','ffc325')
  for(let i=0;i<6;i++)poser(-43+i*10,-54-i*.83,1,()=>{
    forme('M0 0L11 -1L28 10V14Q24 20 17 14V11Z',v(-2,17,...(i%2?['fffcea','ffef85','ffb201']:['fff5a9','ffcc0a','f6840b'])))
    ligne('M1 0L17 11L27 10','fff4a8',1.3)
  })
}

function boutique(){
  buisson(541,190,.85)
  palme(595,194,.51)
  bouquet(597,216,.83,1,false)
  ligne('M502 163V116Q500 81 475 91Q466 92 468 104','2e1b4e',5)
  lumiere(468,110,37,35,'ffcc48',.42)
  ovale(468,109,12,13,v(96,123,'fff995','ffe600','ffae00'))
  ovale(465,106,5,6,'ffffd8')
  ovale(468,99,10,3.8,'341643')
  poser(442,218,.83,()=>coquille(false))
  poser(532,217,.93,echoppe)
  for(const x of [387,400,423])ligne([[x,231],[x-1,208]],'b45618',4)
  ligne('M385 212L428 207M384 218L425 215','ffa829',3.3)
  ovale(458,222,31,5,'8c5981',.58)
  forme('M426 200L485 201L482 219Q453 224 431 219Z',v(201,221,'8a3c18','ca6415','ffbc42'))
  for(let i=0;i<7;i++)ligne([[432+i*8,202],[434+i*8,219]],'ffc255',2.4)
  for(const [x,y] of [[440,194],[454,193],[468,194],[432,200],[445,200],[461,199],[477,200]]){
    ovale(x,y,7.4,7.5,gradient(x-3,y-5,x+4,y+6,'fffaf8','ffdcf1','b88edf'))
    ovale(x-3,y-4,2.6,2.1,'ffffff')
  }
  ligne('M426 203Q453 206 485 204M431 215L482 216','ffb92c',3)
  galet(559,229,.48)
  fleur(592,215,.46,false)
  poser(131,207,.49,lotier)
  poser(99,263,.6,()=>{
    ovale(1,2,32,8,'018793')
    ovale(0,0,32,8,h(-31,33,'dfff2a','75c700'))
    ligne('M-26 -1L-14 -4L-3 -4','f3ff7e',2.1)
  })
}

module.exports={axe,profondeur,largeur,rayon,nombre,tambour,rayons,devant,boutique}
