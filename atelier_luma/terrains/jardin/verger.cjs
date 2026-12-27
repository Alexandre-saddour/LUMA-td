const {forme,ligne,v,poser,banc}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {parasol}=require('../../labo_trois_lunes/dessin/coquilles.cjs')
const {rocher}=require('./ile.cjs')
const {arbre,cerisier,buisson,palme,bouquet,fleur}=require('./flore.cjs')
const {maison,port,drapeau,cotre,voile}=require('./phare.cjs')
const {nacre,perle,etoile,peche,pieds,articulations}=require('./vigie.cjs')
function belvedere(){
  buisson(164,263,1.71)
  buisson(309,230,1.33)
  buisson(378,237,.74)
  maison(285,247,1.04,-1)
  for(const x of [348,370,392,413,432])ligne([[x,247],[x,268]],'fff6d8',4.6)
  ligne('M310 245Q462 240 429 258Q409 267 348 268','fb9b28',5)
  ligne('M310 243Q462 238 429 256Q416 260 400 262','ffeda4',2)
  poser(395,264,1.07,parasol)
  poser(339,265,1.05,banc,.84,-.025)
  buisson(193,304,1.15,1,2)
  bouquet(226,282,.61,-1,false)
  buisson(237,326,.8)
  buisson(329,305,.43,-1,2)
  bouquet(304,318,.54)
  palme(146,346,.67)
  bouquet(97,356,1.23,1,false)
  arbre()
}
function hameau(){
  cerisier(1581,179,.73)
  cerisier(1715,137,.96)
  buisson(1828,89,1.06,1,2)
  maison(1781,119,1.1)
  buisson(1886,110,1.06)
  bouquet(1854,133,.77,-1,false)
  for(let i=0;i<5;i++)poser(1733-i*6,127+i*6,1,()=>{
    forme('M-25 0L25 -2L21 6L20 12L-33 13V6Z',v(-2,11,'fbe5da','fff7dc','b593d5'))
    ligne('M-33 6L21 5','ffffff',1.5)
  })
  buisson(1665,164,.82,-1,2)
  maison(1603,187,.79)
  buisson(1500,215,.6)
  bouquet(1551,203,.58,1,false)
  bouquet(1658,185,.42,1,false)
  buisson(1744,157,.61)
  buisson(1987,165,1.9)
  cerisier(2066,110,1.61)
  buisson(1966,271,1.82,-1,2)
}
function serre(){
  rocher(1759,327,1.48)
  buisson(1721,319,.86)
  buisson(1800,275,1.17,-1,2)
  palme(1829,332,.72)
  bouquet(1699,326,.59)
  buisson(1854,439,1.24,1,2)
  bouquet(1827,463,1.04,-1)
  rocher(1887,585,2.2,-1)
  rocher(1807,608,1.32)
  palme(1755,615,.7,1)
  buisson(1643,607,.61)
  bouquet(1682,635,.92,-1)
  buisson(1781,644,.81)
  buisson(1895,633,1.05,1,2)
  buisson(1950,568,1.01)
  bouquet(1944,604,.91)
}
function criques(){
  rocher(517,412,.52)
  buisson(509,407,.47)
  bouquet(660,373,.56)
  buisson(715,387,.43,-1,2)
  rocher(657,378,.37)
}
function abris(){
  rocher(1223,452,.47)
  buisson(1224,454,.38)
  bouquet(1323,398,.39,-1,false)
  buisson(1346,361,.42)
  rocher(1403,474,.48)
  buisson(1422,474,.48,-1,2)
  buisson(1382,619,.41)
  rocher(1348,616,.48)
  bouquet(1350,607,.45)
}
function source(){
  rocher(719,628,.51)
  buisson(685,639,.62)
  bouquet(649,624,.42,1,false)
  buisson(991,615,.47)
  rocher(1001,618,.28)
}
function rive(){
  buisson(32,495,.99,1,2)
  buisson(54,548,.84)
  buisson(206,562,.64,1,2)
  rocher(327,587,.57,-1)
  rocher(346,594,.3)
  buisson(299,594,.48)
  palme(244,605,.68,-1)
  buisson(246,638,1.02,-1,2)
  bouquet(318,674,.9)
  palme(413,791,.76)
  buisson(551,795,.68,1,2)
  bouquet(496,786,.65)
  rocher(579,797,.6)
}
function cote(){
  buisson(1247,814,.95)
  palme(1198,810,.67,-1)
  bouquet(1303,793,.68,-1,false)
  buisson(1599,778,1.56,1,2)
  bouquet(1669,749,1.19)
  buisson(1554,785,.8)
  buisson(1722,803,.76,1,2)
}
function estran(){
  buisson(36,659,.77)
  palme(56,763,.59,1)
  bouquet(52,709,1.12,-1)
  buisson(109,823,1.11,-1)
  rocher(210,844,.97)
  palme(433,849,.71)
  buisson(405,862,.48)
  poser(526,869,1.04,perle)
  poser(590,934,1,etoile)
}
function coquilles(){
  poser(1213,930,.91,nacre)
  poser(1489,969,1.09,etoile)
}
function cadre(){
  for(const [x,y,k,s] of [[-90,996,1.7,1],[133,1057,1.69,1],[316,1112,1.19,1],[2001,915,1.67,-1],[1796,1052,1.91,-1],[1662,1113,1.27,-1],[-227,854,1.74,1],[2175,844,1.98,-1]]){
    palme(x,y,k,s,true)
  }
  fleur(195,958,1.41,false,.24)
  fleur(1747,981,1.51,false,-.15)
}
const atlas=[
  ['Voilier',[-43,-56,86,80],voile,[546,211,.71]],
  ['Voile',[-43,-56,86,80],voile,[1330,212,.56]],
  ['Phare',[855,82,290,450],port],
  ['Flamme',[-6,-11,104,46],drapeau,[967,108,.8]],
  ['Barque',[-43,-34,86,49],cotre,[1040,380,.83]],
  ['Belvedere',[-196,-50,858,517],belvedere],
  ['Village',[1418,-88,816,378],hameau],
  ['Jardins',[1518,182,529,482],serre],
  ['Criques',[402,303,397,129],criques],
  ['Abris',[1151,278,358,374],abris],
  ['Source',[592,550,464,115],source],
  ['Rive',[-80,421,730,409],rive],
  ['Cote',[1045,654,737,182],cote],
  ['Coquillages',[-48,554,703,439],estran],
  ['Nacre',[1155,872,390,141],coquilles],
  ['Seau',[1287,754,273,158],peche],
  ['Fleurs',[-335,611,879,534],cadre],
  ['Feuilles',[1430,580,831,554],cadre]
]
function composition(){
  const equipage=articulations.map(([nom,,cadre,peindre])=>[nom,cadre,peindre,pieds])
  return [...atlas,...equipage]
}
module.exports={composition,pieds,articulations}
