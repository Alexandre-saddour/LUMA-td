const {forme,v,h,gradient,ligne,ovale,poser,lotier}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {rocher}=require('../jardin/ile.cjs')
const {buisson,palme,bouquet,fleur}=require('../jardin/flore.cjs')
const {perle}=require('../jardin/vigie.cjs')
const {ondes}=require('../jardin/eau.cjs')
const {hameau,bosquet}=require('./village.cjs')
const {quai}=require('./ponton.cjs')
const {mouillage,bateau}=require('./voilier.cjs')

function retombee(x,y,k,sens){
  poser(x,y,k*sens,()=>{
    ligne('M0 0Q-16 20 -4 57T-17 108','004564',4)
    for(const [a,b,t,r] of [[2,6,.83,19],[-6,18,-.97,18],[1,31,.85,15],[-7,41,-.67,15],[6,54,.96,14],[-4,70,-.83,13],[-4,82,.67,11],[-16,101,.49,10]]){
      poser(a,b,1,()=>{
        const s='M0 -13C23 -10 14 29 0 29C-13 30 -21 3 0 -13Z'
        forme(s,gradient(-8,-11,3,29,...(r%2?['005e6e','069a6d','64c324']:['005073','007e69','07ab7e'])))
        forme('M-3 -10Q-9 10 1 28Q-20 13 -3 -10Z','f5fa1d',.25)
      },r/17,t)
    }
  },k)
}
function pierre(x,y,r){
  ovale(x+2,y,r*1.7,r*.56,'433b91',.57)
  ovale(x,y-r*.6,r,r*.86,gradient(x-r*.48,y-r*1.3,x+r*.6,y,'ffffff','ffede4','d8c8f7','9894e4'))
  ovale(x-r*.27,y-r*1.11,r*.35,r*.19,'ffffff',.87)
}
function recif(){
  ondes(1320,923,78,11)
  ondes(1354,944,61,9)
  rocher(1273,925,1.05)
  const s='M1278 899C1289 860 1419 865 1422 898L1412 947Q1344 963 1290 946Z'
  forme(s,h(1280,1420,'8889ec','5359c4','4654bd','776ddd','3440af'))
  forme('M1296 906L1309 916L1317 950L1303 948ZM1362 917L1401 911L1386 953L1347 954Z','3d43b7',.56)
  ovale(1350,899,72,18,v(884,917,'aaa4ec','ffd6e5','fff3d3'))
  ovale(1351,895,61,14,h(1290,1410,'dfc2e9','827ee0','cfc1f6'))
  poser(1345,893,.89,perle)
  pierre(1395,892,10)
  pierre(1301,894,7)
}
function ouest(){
  rocher(-69,518,1.24)
  retombee(112,612,.79,-1)
  retombee(149,618,.54,-1)
  rocher(19,579,1.02)
  buisson(69,611,.68)
  bouquet(93,620,.66,-1)
  palme(16,636,.69,-1)
  buisson(-70,656,1.37)
  rocher(44,715,1.13)
  buisson(124,715,1.09,-1,2)
  bouquet(55,732,1.18,1,false)
  buisson(155,734,.77)
  rocher(332,744,.64)
  palme(355,764,.46)
  bouquet(386,783,.63,1)
  buisson(390,873,1.18)
  bouquet(259,865,1.46,1)
  bouquet(369,904,1.07,-1)
  buisson(460,925,.68)
  ondes(554,951,36,7)
  rocher(554,951,.75)
  for(const [x,y,k] of [[-142,954,1.97],[36,1014,1.63],[166,1088,1.46],[301,1106,.87],[-258,813,1.91]])palme(x,y,k,1,true)
  fleur(190,966,1.11,false,.32)
  fleur(-29,801,1.32,false,-.27)
}
function est(){
  rocher(1920,519,1.39)
  palme(1907,594,.72)
  buisson(1882,577,.70,-1,2)
  buisson(1956,614,1.33)
  bouquet(1853,613,.73,-1,false)
  rocher(1776,654,.59)
  buisson(1827,703,1.33)
  palme(1771,731,.66,1)
  bouquet(1913,728,1.4)
  retombee(1521,751,.71,1)
  retombee(1549,743,.5,1)
  buisson(1518,763,.46,-1,2)
  bouquet(1594,745,.48)
  rocher(1470,776,.92)
  rocher(1452,786,.49)
  buisson(1440,808,.89,1,2)
  bouquet(1461,826,1.08,-1)
  buisson(1599,827,1.22,-1)
  retombee(1560,836,.78,1)
  bouquet(1536,844,.96,1)
  buisson(1721,908,1.59,1,2)
  for(const [x,y,k] of [[1778,1062,1.66],[1933,1002,1.8],[1604,1119,1.09],[2066,835,1.93],[2193,1001,2.3]])palme(x,y,k,-1,true)
  fleur(1802,939,1.16,false,-.17)
  fleur(1904,982,1.29,false,.28)
}

function crique(){
  poser(495,480,.66,lotier)
  rocher(600,485,.56)
  buisson(627,490,.41,1,2)
  bouquet(650,498,.41)
  rocher(422,445,.28)
  buisson(436,444,.34)
  buisson(791,544,.46,-1,2)
  rocher(819,550,.34)
}
function anse(){
  rocher(1127,506,.42)
  bouquet(1152,509,.53,-1)
  buisson(1282,494,.4)
  poser(1392,464,.61,lotier)
  rocher(1462,445,.38)
  buisson(1480,447,.35,-1,2)
}
function lisiere(){
  buisson(1177,240,.74,-1)
  bouquet(1225,235,.73,1,false)
  rocher(1287,233,.69)
  buisson(1307,240,.57,1,2)
}
function serre(){
  rocher(881,727,.43)
  buisson(856,750,.54,1,2)
  bouquet(884,752,.44)
  retombee(853,748,.46,1)
  rocher(1057,752,.31)
  buisson(1061,756,.41)
}

const groupes=[
  {nom:'Voilier',pose:mouillage,pieces:bateau}
]
const atlas=[
  ['Village',[-329,-80,1110,503],hameau],
  ['Cerisiers',[1396,36,860,356],bosquet],
  ['Falaise',[-355,420,989,735],ouest],
  ['Jardins',[1310,388,991,764],est],
  ['Lisiere',[1095,150,290,111],lisiere],
  ['Crique',[343,378,511,198],crique],
  ['Anse',[1063,375,517,168],anse],
  ['Serre',[767,656,333,178],serre],
  ['Lilas',[209,398,127,99],()=>{rocher(274,476,.63);bouquet(283,477,.34,-1,false)}],
  ['Oseraie',[1590,386,122,128],()=>{rocher(1639,475,.48);buisson(1648,476,.43,-1,2)}],
  ['Fleurs',[342,537,216,94],()=>{rocher(402,608,.38);bouquet(429,614,.4)}],
  ['Pousses',[1134,563,213,94],()=>{rocher(1206,633,.53);buisson(1247,636,.44)}],
  ['Lagon',[880,260,175,180],()=>poser(964,374,.56,lotier)],
  ['Perles',[1176,773,325,214],()=>poser(-4,-21,1,recif)],
  ['Lotus',[757,786,183,114],()=>poser(829,851,.74,lotier)],
  ['Ponton',[366,732,394,206],quai],
  ...bateau
]
module.exports={atlas,groupes}
