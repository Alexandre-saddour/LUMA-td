// Le disque éclaire le versant gauche. Les voiles du pôle passent derrière
// les sommets et les étoiles les plus proches. Le ciel déborde des deux côtés.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile,hasard,flou,Path2D}=require('../pont/glace.cjs')

function rideau(points, tons, intensite) {
  const r=hasard(719), bord=[]
  for(let i=0;i<points.length-1;i+=3){
    const n=1+Math.ceil(Math.abs(points[i+3][0]-points[i][0])*.72)
    for(let j=0;j<=n;j++){
      const t=j/n,b=1-t
      bord.push([0,1].map(a=>points[i][a]*b**3+3*b*b*t*points[i+1][a]+3*b*t*t*points[i+2][a]+t**3*points[i+3][a]))
    }
  }
  const [debut]=points[0],[fin]=points.at(-1)
  const voile=h(debut,fin,...tons)
  flou(21,()=>ligne(bord,voile,32,.43*intensite))
  for(let i=1;i<bord.length;i++){
    const [x,y]=bord[i],[u,b]=bord[i-1]
    const hauteur=104+27*Math.sin(x*.024)+10*Math.cos(x*.08)+17*r()
    const z=(tons.length-1)*i/bord.length, k=Math.floor(z), w=z-k
    const c=[0,2,4].map(j=>{
      const canal=t=>parseInt(t.slice(j,j+2),16)
      return Math.round(canal(tons[k])*(1-w)+canal(tons[k+1])*w).toString(16).padStart(2,'0')
    }).join('')
    const a=(.59+.09*r()+.078*Math.sin(x*.15)+.04*Math.cos(x*.83))*intensite
    const force=Math.min(1,Math.min(i,bord.length-i)*.014)
    forme([[u-.4,b],[x+.4,y],[x+.4,y-hauteur],[u-.4,b-hauteur]],
      v(y-hauteur,y,[0,c+'00'],[.74,c+'77'],[1,c]),a*force)
  }
  flou(7,()=>ligne(bord,voile,18,.84*intensite))
  ligne(bord,voile,2.1,.54*intensite)
}
function boreale(){
  rideau([[-382,154],[-44,181],[8,60],[187,86],[309,104],[402,55],[459,-31]],['388bff00','37abff','3cf4fb','58fdfd00'],.68)
  rideau([[390,62],[661,171],[779,-42],[1068,-20]],['925eff00','9a6aff','1df8d6','08ffcf00'],.59)
  // Les retours mauves replient la draperie derrière les pans menthe.
  rideau([[843,148],[934,108],[1099,137],[1116,86],[1124,66],[1084,64],[1066,69]],['397cff00','9373ff','ff9bff','d682ff'],.85)
  rideau([[704,143],[834,171],[910,102],[1066,69],[1240,22],[1339,104],[1438,-61]],['39bbff00','45fffa','28ffbe','61fee9','4cd4ff00'],.96)
  rideau([[1176,118],[1328,180],[1395,8],[1655,-46]],['81eaff00','7efefa','1ddcbd','56fbd300'],.71)
  rideau([[1817,148],[1732,172],[1614,134],[1683,105]],['5c7eff00','cc91ff','89baff'],.87)
  rideau([[1510,187],[1616,158],[1585,125],[1683,105],[1786,68],[1927,168],[2192,-10]],
    ['2975ff00','58f7fe','34ffd4','51faf5','3ee8fc00'],.9)
}

function anneau(rx,ry,a,b){
  const arc=new Path2D()
  arc.ellipse(0,0,rx,ry,0,a,b)
  return arc
}
function lune(){
  lumiere(519,205,526,193,'ed6bee',.68)
  lumiere(512,219,362,157,'ff9c96',.92)
  lumiere(520,190,189,132,'ffb782',.78)
  poser(522,192,1,()=>{
    const or=h(-179,179,'feabef00','fff8db','fff6bb','fffaca','ffc9bd00')
    ligne(anneau(177,32,Math.PI,2*Math.PI),or,5,.82)
    ligne(anneau(196,37,Math.PI,2*Math.PI),or,1.3,.77)
    const disque=anneau(89,89,0,Math.PI*2)
    forme(disque,v(-89,44,'fff9d8','ffecb4','ffc185','ff8da5'))
    masque(disque,()=>{
      lumiere(-27,-72,86,39,'ffffff',.43)
      for(const [x,y,w,b] of [[-60,-40,21,17],[-32,-60,7,5],[-23,-24,18,14],[59,-52,8,7],[56,-5,24,21]]){
        ovale(x,y,w,b,'ed8b88',.125)
        ovale(x-3,y+1,w-2,b-2,'fff4aa',.22)
      }
    })
    ligne(disque,'fff9db',2,.96)
    flou(7,()=>ligne(anneau(177,32,0,Math.PI),or,9,.85))
    ligne(anneau(177,32,0,Math.PI),or,6,.94)
    ligne(anneau(196,37,0,Math.PI),or,1.6,.88)
    etoile(162,-13,8,'ffffdd')
    ovale(209,-1,7,7,'ffe9cc')
  },1,-.384)
}
function montagne(x,y,w,b,miroir=false){
  poser(x,y,(miroir?-1:1)*w/240,()=>{
    const mont='M-152 100Q-94 48 -68 43C-53 40 -42 27 -32 26Q-20 23 -6 5Q0 -2 6 2Q21 14 29 27L55 35L76 54Q91 62 154 103V180H-152Z'
    forme(mont,v(0,107,'7062d6','4065dc','223ca4'))
    masque(mont,()=>{
      forme('M-121 81L-54 21L3 -12Q6 10 -14 30L-25 41L-26 35L-50 56L-46 48L-71 53L-85 67Z',v(0,87,'ffd8d2','c598ef','5387f0'))
      forme('M-70 74Q-26 62 -8 22L5 6L20 34L14 33Q26 52 54 68L29 62L59 83L8 61L-3 40L-12 60L-16 51Z',
        v(4,77,'9485e9','4550b9','2048b3'),.89)
      forme('M-120 60L-8 -18L14 -5L96 58Q48 48 34 39L39 49Q21 41 12 23L6 25L1 15Q-7 26 -18 27L-42 45L-40 39Q-58 49 -89 52Z',
        gradient(-44,2,33,38,'fff9df','ffe2df','acbeff','7f9afa'))
      forme('M-8 -5Q8 23 43 29L15 -8Z','def6ff',.91)
      ligne(mont,h(-100,51,'ddbeff00','ffcebd','fff7dc','ffe3ff','c4e6ff00'),3.6)
    })
  },b/80)
}
function cretes(){
  forme('M-432 257L-140 198L24 252L184 187L295 212L444 185L572 212L700 171L811 186L954 146L1103 191L1260 135L1429 193L1704 151L1901 220L2017 170L2384 224V444H-432Z',
    h(34,1599,'5946ce','f28cd9','8664d8','568dff','5b64cf'))
  for(const a of [[-229,127,550,127],[21,215,390,97],[181,169,386,136],[334,151,391,95,true],[689,158,395,102],[845,186,244,76],[1057,143,443,118],[1191,175,303,85,true],[1316,153,295,91],[1582,185,304,70],[1728,173,356,120],[1930,145,482,133],[2085,206,498,82,true],[2244,155,427,107]])montagne(...a)
  forme('M-418 224Q-281 228 -151 247L-54 236Q43 241 140 264L249 213Q301 201 377 208L443 189Q486 207 545 204Q605 183 657 202Q702 169 810 209Q950 171 1060 208Q1189 165 1360 207L1647 219Q1730 180 1810 237Q1959 212 1986 221L2149 256L2340 221V448H-418Z',
    v(193,383,[0,'5852c2'],[.24,'4038aa'],[.56,'303396'],[1,'313494']))
  forme('M-410 271H2330V591H-410Z',v(271,591,[0,'31369700'],[.33,'35369e'],[.67,'35369e'],[1,'38359a00']))
  lumiere(527,221,411,83,'ff8bac',.86)
  lumiere(526,214,287,58,'ffb865',.95)
  lumiere(529,204,165,32,'fff5b2',.89)
  const r=hasard(398)
  for(let x=-405;x<2318;x+=r()*23+7){
    const y=275-17*Math.sin(x*.015)-32*Math.cos(x*.0063)
    const taille=17+r()*49
    poser(x,y,taille/100,()=>forme('M0 -95L15 -58L9 -59L23 -35L17 -38L35 0H-35L-17 -38L-23 -35L-9 -59L-14 -58Z',v(-100,2,'292e96','4c42ba00'),.7))
  }
}

// Bancs emboîtés, avec une tranche claire seulement du côté de la lune.
function banc(x,y,w,b,tons,rim){
  poser(x,y,w/300,()=>{
    const bord='M-20 181Q-24 34 47 50C59 15 90 12 115 24C144 -21 199 -4 208 32C228 18 261 33 268 53Q326 34 337 182'
    const s=bord+'V335H-20Z'
    forme(s,v(0,124,...tons))
    masque(s,()=>{
      forme(bord+'Q305 49 261 78Q246 34 204 53Q172 -17 115 44Q73 22 52 64Q11 55 -20 181Z',v(0,75,rim,rim+'00'),.54)
      ligne(bord,h(10,305,rim+'00',rim,'ffdede',rim+'00'),2.1,.62)
    })
  },b/82)
}
function nuages(){
  for(const [x,y,w,b] of [[-416,399,340,104],[-140,370,392,112],[1619,356,423,108],[1950,392,405,105],[-405,495,500,130],[-214,502,333,92],[1518,594,410,96],[1819,481,490,138]]){
    banc(x,y,w,b,['7172e7','4d42b9','38369a00'],'ffaacd')
  }
  for(const [x,y,w,b] of [[-478,667,529,163],[-252,720,542,143],[280,846,452,103],[721,875,552,157],[1131,803,483,121],[1477,710,517,151],[1881,600,451,173]]){
    banc(x,y,w,b,['a984f8','6151d4','374fcb00'],'ffc8ed')
  }
  for(let i=-1;i<=5;i++){
    const x=i*412-80,y=836+108*Math.sin((x+120)*.0019)
    banc(x,y,482,134,['acb9ff','5778e4','204fbb'],'ffddf7')
    banc(x-148,y+93,537,131,['5bcaff','3583ee','144dca'],'c4f7ff')
  }
  // Une dernière épaisseur commune fond les deux retours des nuages proches.
  forme('M-410 905H2330V1080H-410Z',v(905,1074,[0,'1f51b800'],[.46,'2568e423'],[1,'144dca']))
}
function nuit(){
  forme('M-423 -4H2340V1090H-423Z',
    v(0,1080,[0,'080d4c'],[.106,'322078'],[.222,'8059ef'],[.355,'3a43ba'],[.55,'19247a'],[.8,'27279a'],[1,'4c90ee']))
  lumiere(1300,219,696,199,'276cff',.75)
  lumiere(211,591,488,368,'3662ee',.58)
  poser(0,12,1,boreale)
  const r=hasard(924)
  for(let i=0;i<2020;i++){
    const x=-403+2731*r(),y=1044*r()
    const d=r()**3*1.22+.42
    if(i%39===0)etoile(x,y,2.4+r()*4.3,i%3?'fffde4':'acfafe')
    else ovale(x,y,d,d,i%3?'effdff':'ffd0ee',r()*.62+.31)
  }
  lune()
  cretes()
  nuages()
  // Le sillage des deux narvals traverse une poche de ciel, sous la falaise.
  lumiere(203,749,338,164,'161662',.83)
  lumiere(318,818,380,128,'272097',.72)
  const courbe='M-119 627Q41 873 278 819C476 775 471 963 701 906'
  const poussiere=h(-55,492,'ba89fc00','ff9bef','fffbb4','89f6fe','9aeaff00')
  flou(8,()=>ligne(courbe,poussiere,14,.32))
  ligne(courbe,poussiere,1.8,.72)
  ligne('M-78 622Q50 875 273 827Q403 796 490 884',poussiere,1.1,.38)
  for(let i=0;i<165;i++){
    const x=r()*560-46,y=827-(x-198)**2*.0012+(r()-.5)*140
    const l=.36+r()**3*1.35
    ovale(x,y,l,l,i%3?'e3ffff':'fff597',.37+.58*r())
  }
  for(const a of [[105,778,6],[183,824,6],[324,835,5],[488,877,6],[380,865,4],[101,669,6]])etoile(...a,'fffbd9')
}
module.exports={nuit,banc}
