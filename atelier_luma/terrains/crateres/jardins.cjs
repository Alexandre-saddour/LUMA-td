// Motifs des études, placés dans le repère du décor, à l'échelle de la carte 3.
// Le premier rectangle contient le sujet dans le jeu. Le second repère
// est son coin dans la planche groupée, en unités de dessin (texture ×2).
const {forme,v,h,ligne,ovale,lumiere,poser,galet,disque,massif,fleur}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ponton,assis,barque,coquillage}=require('../../labo_trois_lunes/dessin/coquilles.cjs')
const {arbreFleuri,lanterne}=require('../../labo_trois_lunes/dessin/the.cjs')
const {terrasse,lunette}=require('../../labo_observatoire/dessin/terrasse.cjs')
const {lotus,feuille,feuille_fendue}=require('../../labo_observatoire/dessin/lotus.cjs')
const {cerisier}=require('../../labo_moulin/dessin/fleurs.cjs')
const {bouquet,touffe,liane,herbe}=require('../../labo_nacre/dessin/vegetation.cjs')

function dome(){
  massif(355,232,.94,true)
  poser(375,228,.77,cerisier,.8)
  massif(370,239,.59,true)
  poser(516,185,.73,()=>poser(-460,-151,1,terrasse))
  galet(647,219,.52,'lilas')
  fleur(665,216,.56,true)
  galet(289,256,.71,'bleu')
  fleur(333,251,.69,true)
  touffe(300,259,.54,true)
}

function bois(){
  galet(1390,203,.88,'lilas')
  massif(1355,211,.79,true)
  touffe(1390,211,.4,true)
  poser(1576,227,-.46,cerisier,.56)
  massif(1575,238,.67,true)
  poser(1482,213,.62,arbreFleuri)
  bouquet(1614,245,.49)
}

function galerie(){
  // Enfoncer la porte et deux hublots dans la falaise, entre les deux
  // profils de la corniche. Le dessous de la dernière marche rejoint le sol.
  forme('M293 783V753Q293 719 324 718Q359 719 359 756V793Z',h(287,368,'897fe4','b9b0fd','7972cd'))
  forme('M301 783V752C301 718 351 718 351 757V792Z','081866')
  forme('M307 785V757C307 727 343 727 343 758V790Z',v(734,786,'ffa200','ffeb00','ffbf06'))
  ligne('M326 735V787','ee9d09',1.8)
  ovale(333,765,2.1,3,'b66704')
  for(const [x,y] of [[253,733],[398,775]]){
    ovale(x,y,20,20,'6372e9')
    disque(x,y,14)
    lumiere(x,y,48,41,'ffbc00',.18)
  }
  lumiere(320,776,57,51,'ffc14c',.37)
  forme('M296 781L355 782L403 812Q373 821 314 806Z','203293',.46)
  for(let i=0;i<3;i++){
    poser(299+9*i,776+i*10,1,()=>{
      forme('M0 0L9 5V11L0 6Z','6565c8')
      forme('M9 5L61 9V15L9 11Z',h(9,61,'8785e1','bea7e8'))
      forme('M0 0L52 4L61 9L9 5Z',v(0,8,'fff7db','ffdcd8'))
      ligne('M9 5L61 9','fff8eb',.95)
    })
  }
  liane(199,649,.69)
  liane(456,756,.74)
  massif(208,785,.72,true)
  fleur(241,794,.57,true)
  galet(283,802,.48,'lilas')
  massif(466,825,.99,true)
  bouquet(430,825,.68,false)
  galet(519,840,.78)
  galet(484,848,.38)
}

function embarcadere(){
  galet(726,795,.76,'coquille')
  massif(759,794,.61,true)
  fleur(701,802,.68,true)
  poser(830,812,.80,ponton)
  poser(830,806,.86,assis)
  poser(759,839,.41,feuille_fendue)
  poser(1082,823,.72,lotus)
  poser(1161,814,.53,feuille)
  poser(1006,840,.47,feuille_fendue)
}

function rivage(){
  liane(1284,776,.6)
  liane(1325,772,.43)
  massif(1350,772,.43,true)
  massif(1278,776,.64,true)
  poser(1308,779,.33,coquillage)
  poser(1261,777,.28,coquillage)
  galet(1380,767,.30,'bleu')
}

function ouest(){
  massif(174,328,.68,true)
  galet(194,337,.66,'lilas')
  fleur(220,331,.56,true)
}
function est(){
  galet(1754,330,.58)
  herbe(1784,347,.63)
  bouquet(1735,338,.67)
}
function jardin(){
  galet(152,644,.81)
  massif(204,661,.97,true)
  poser(193,653,.56,coquillage)
  bouquet(245,669,.48)
}
function treille(){
  galet(1748,610,.69)
  herbe(1794,599,.82)
  fleur(1760,617,.65,true)
  liane(1736,621,.9)
  liane(1694,639,.62)
}
function source(){
  poser(486,474,.32,lotus)
  poser(535,461,.35,feuille)
}
function ruisseau(){
  forme('M1385 432Q1402 415 1441 421Q1465 424 1470 449Q1442 439 1393 443Z',v(421,445,'7384ec','243fac'))
  forme('M1385 432Q1409 410 1449 422L1460 435Q1428 428 1391 436Z','98adfe')
  galet(1434,431,.51,'lilas')
  galet(1452,437,.33,'bleu')
  touffe(1408,435,.45,true)
  poser(1437,476,.39,feuille_fendue)
}
function fleurs(){
  galet(1119,192,.65)
  massif(1155,193,.47,true)
  bouquet(1124,199,.62)
}
function rochers(){
  galet(823,197,.59,'lilas')
  touffe(787,203,.6,true)
}
function droite(){
  galet(1844,506,.96)
  touffe(1812,524,.65)
  bouquet(1853,512,.69,false)
}
function gauche(){
  herbe(58,517,.69)
  bouquet(87,531,.54)
}
const atlas=[
  ['Observatoire',[250,74,460,198],[4,4],dome],
  ['Bosquet',[1300,78,356,193],[472,4],bois],
  ['Galerie',[141,629,425,236],[4,209],galerie],
  ['Ponton',[647,706,548,166],[438,209],embarcadere],
  ['Jardin',[105,591,180,89],[836,4],jardin],
  ['Treille',[1652,539,200,212],[4,453],treille],
  ['Lotus',[1210,696,228,167],[212,453],rivage],
  ['Ouest',[125,294,135,55],[448,385],ouest],
  ['Est',[1686,292,146,69],[592,385],est],
  ['Fleurs',[1080,152,116,62],[746,385],fleurs],
  ['Rochers',[750,153,110,66],[872,385],rochers],
  ['Source',[449,439,111,58],[447,463],source],
  ['Ruisseau',[1378,405,104,86],[571,463],ruisseau],
  ['Gauche',[16,452,104,91],[681,463],gauche],
  ['Droite',[1773,449,126,87],[793,463],droite],
  ['Lunette',[-11,-20,102,40],[449,560],lunette,[516+23*.73,185-84*.73,.73]],
  ['Lanterne',[-36,-6,72,76],[553,560],lanterne,[1482-66*.62,213-93*.62,.62]],
  ['Bateau',[-41,-45,82,57],[632,560],barque,[937,817,.76]]
]
module.exports={atlas}
