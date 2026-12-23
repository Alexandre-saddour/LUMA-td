const {forme,v,h,ovale,lumiere,groupe}=require('../../commun/pinceaux.cjs')
const {touffe,buisson,bouquet,fleur,herbe}=require('./vegetation.cjs')
const {fenetre}=require('./habitat.cjs')
const {calques}=require('../../commun/details.cjs')

function jardin(){
  // Massifs autour de l'observatoire.
  touffe(484,162,.88,true)
  buisson(635,163,.93,true,-1)
  touffe(690,161,.86)
  buisson(753,166,1.02)
  touffe(366,194,1.13,true)
  herbe(325,201,.74)
  buisson(343,204,1.05,true)
  touffe(363,206,.91)
  touffe(327,207,.82)
  fleur(326,173,.76,true)
  fleur(374,182,.79,true)
  // Les petites plantes laissent les lobes de la route dégagés.
  touffe(771,344,.88)
  touffe(592,383,.92,true)
  bouquet(420,461,1.12,true)
  touffe(605,532,1.27)
  herbe(599,535,1.13)
  buisson(599,536,1.1)
  forme('M935 196Q905 176 921 159Q932 153 934 180Q936 153 950 158Q959 162 936 196Z',v(158,198,'91fad2','27d7ab','008d93'))
  forme('M935 197Q902 204 906 184Q911 168 935 197Z',v(177,199,'60f0ba','01aeaa'))
  touffe(1030,210,1.07)
  herbe(1376,250,1.1)
  touffe(1365,278,1.18)
  fleur(1355,251,.96,true)
  herbe(1141,494,.88)
  touffe(1145,497,.94)
  forme('M1501 526Q1519 536 1524 554L1518 556Q1514 539 1501 532Z',v(526,556,'159892','007890'))
  touffe(1525,564,.64,true)
  fleur(1504,526,.78,true)

  // Jardins de la face avant et de la rive basse.
  herbe(145,574,1.12)
  bouquet(205,591,1.05,false)
  touffe(290,594,1.23)
  fenetre(345,688,36,45)
  fenetre(415,711,36,44)
  fenetre(486,729,33,45)
  buisson(393,748,1.12,true,-1)
  bouquet(315,744,.78,false)
  touffe(676,725,.93)
  touffe(1070,776,1.18)
  touffe(1204,748,.79)
  buisson(1412,705,1.27)
  touffe(1361,704,.88)
  touffe(1406,716,.95)
  fleur(1378,675,.97)
  fleur(1410,687,.78)
}

function ombre(){
  ovale(11,21,54,22,'142b99',.81)
  ovale(2,18.3,47,19,'131a78',.77)
  ovale(0,14,46,19,'201f85',.83)
}
function entree(){
  ovale(142,447,66,11,'2938ac',.84)
  lumiere(152,380,134,125,'ffa599',.49,.25)
  lumiere(183,367,82,92,'ffdd84',.47)
  lumiere(216,399,91,36,'ffc689',.46)
}
function halo(){
  groupe(c=>{
    c.translate(167,355)
    c.scale(1.295,1.28)
    c.translate(-230,-425)
    calques.portail[1]()
  })
  lumiere(163,303,18,16,'fffa8a',.67)
  forme('M162 294Q164 302 171 303Q164 305 163 313Q162 305 155 304Q161 302 162 294Z','ffffeb')
}
function sortie(){
  ovale(1499,448,129,37,'0b248e',.87)
  ovale(1494,452,116,29,'121879',.67)
  forme('M1387 438H1469V463Q1430 505 1391 466Z',v(438,485,'d3c3f3','d3c3f3','ad97dc'))
  lumiere(1422,456,81,35,'ffc271',.47)
}
function lueur(){
  lumiere(1424,457,36,32,'fff175',.63)
  lumiere(1480,380,46,57,'f4ee28',.33)
  lumiere(1480,390,34,32,'ffbc16',.23)
}
module.exports={jardin,ombre,entree,sortie,halo,lueur}
