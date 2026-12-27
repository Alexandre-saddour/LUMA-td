// Les recettes ne lisent que les coordonnées du plan. Toutes les textures du labo
// sont dessinées à 2×, y compris les motifs qui se répètent sur les deux berges.
const {resolve} = require('node:path')
const {cuire,ovale,lumiere,forme,ligne,v,h} = require('../../commun/pinceaux.cjs')
const {horizon,planete,nuages} = require('./horizon.cjs')
const {socleRocheux,paroi,terrasse} = require('./rives.cjs')
const {etang,or,rose,rides} = require('./eau.cjs')
const {piste,socle,ombre} = require('./piste.cjs')
const {buisson,iris,massif} = require('./jardin.cjs')
const {galet,bonsai,reflets} = require('./ilot.cjs')
const {promontoire,cerisier} = require('./cerisier.cjs')
const {feuille,lotus,bouton,petale,refletLotus} = require('./lotus.cjs')
const plan = require('./plan.json')

function entree(){
  ovale(-6,2,56,19,'21592b',.52)
  lumiere(10,-53,80,74,'ff9c52',.32)
}
function sortie(){
  ovale(0,-10,95,16,'285f2e',.51)
  ovale(-2,-3,83,8,'235827',.52)
}
function halo(){
  lumiere(0,-57,46,46,'ff4f6e',.34)
  lumiere(0,-55,31,37,'ec3c66',.45)
  ligne('M15 -53C15 -43 26 -49 22 -61C19 -72 7 -59 9 -49C12 -32 31 -48 27 -67C23 -87 3 -67 4 -48Q6 -27 20 -35','ffb1a2',2.4,.74)
}
function refletSerre(){
  // Le modèle a un seuil centré. Couvrir le seuil décalé de la serre du jeu
  // avec le talus, puis relier la porte au dernier segment de la piste.
  forme('M-65 -11Q-65 -30 -45 -35Q-38 -52 -20 -49Q6 -50 12 -23L40 -14Q34 7 11 2L-32 0Z',
    h(-64,34,'529a2d','248536','048044','698e26'))
  for (const [x,y,a] of [[-54,-17,9],[-52,-23,6],[-37,-31,10],[-24,-42,6],[24,-21,6],[32,-14,5]]) {
    ovale(x,y,a,a*.93,v(y-a,y+a,'7ab825','368f28'))
  }
  ovale(-1,-36,19,12,v(-48,-24,'ffe229','ff8515'))
  forme('M-58 -9Q-41 -11 -42 -26Q-33 -11 -22 -12L-33 0Q-48 0 -58 -9','59a51d')
  for(const [x,y] of [[-60,-17],[-53,-17],[-57,-21],[-56,-14]]) ovale(x,y,4.2,3.8,'ffb596')
  forme('M-29 1C-30 -54 27 -47 28 1L-19 6Z',h(-29,28,'ffb77d','ffeed2','fff0c1','ffbc77'))
  forme('M-21 4C-22 -39 21 -36 21 1L-21 4Z',v(-32,4,'ffdea1','ffbe6b'))
  forme('M-14 3C-15 -30 16 -30 16 1L-14 3Z',v(-24,2,'ff9c0a','ffd92a'))
  ligne('M-14 3C-15 -30 16 -30 16 1','ff8532',2)
  lumiere(0,-60,55,55,'bfe327',.21)
  lumiere(0,-16,47,45,'ffbd38',.31)
}

const calques={
  ciel_couchant:[[0,0,1672,941],()=>horizon(...plan.soleil)],
  planete:[[-90,-55,180,110],planete],
  nuages:[[0,686,1672,255],nuages],
  falaise:[[12,248,1652,693],socleRocheux],
  etang:[[47,219,1545,515],etang],
  paroi:[[50,164,1500,360],paroi],
  terrasse:[[10,135,1656,750],terrasse],
  or:[[-153,-77,306,455],or],
  rosee:[[-231,-135,784,322],rose],
  promontoire:[[-305,-148,523,215],promontoire],
  cerisier:[[-153,-199,560,224],cerisier],
  ilot:[[-94,-150,210,160],bonsai],
  reflet_ilot:[[-155,-39,300,108],reflets],
  galet:[[-49,-47,97,107],galet],
  iris:[[-88,-96,167,103],iris],
  fleurs:[[-45,-36,90,49],()=>massif(false)],
  ivoire:[[-45,-36,90,49],()=>massif(true)],
  buisson:[[-41,-35,84,42],()=>buisson(0,0)],
  petale:[[-17,-10,34,21],petale],
  bouton:[[-22,-96,61,101],bouton],
  nenuphar:[[-116,-34,251,82],()=>feuille(0,true)],
  feuille:[[-116,-34,251,82],()=>feuille(1.59,true)],
  lenticule:[[-70,-34,140,75],()=>feuille(-.82,false)],
  reflet_lotus:[[-68,-14,136,46],refletLotus],
  fleur:[[-76,-76,152,112],lotus],
  lotus:[[-193,-76,348,118],()=>{rides(-29,7,114,20);refletLotus();lotus()}],
  piste:[[126,194,1516,574],piste],
  socle:[[-70,-35,148,88],socle],
  ombre:[[-43,-12,86,42],ombre],
  entree:[[-78,-136,169,170],entree],
  sortie:[[-103,-32,208,55],sortie],
  halo:[[-53,-109,106,108],halo],
  reflet_serre:[[-72,-120,144,158],refletSerre]
}
for(const [nom] of [...plan.jardin,...plan.flore]){
  if (!calques[nom]) throw Error('Motif inconnu dans le plan '+nom)
}
cuire(resolve(__dirname,'../calques'),calques)
