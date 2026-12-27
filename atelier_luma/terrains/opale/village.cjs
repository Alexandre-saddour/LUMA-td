const {poser,forme,ligne,gradient,v,h,lumiere,ovale,masque,banc}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {salon}=require('../../labo_trois_lunes/dessin/the.cjs')
const {ampoule}=require('./glycine.cjs')

// Le limon ferme les contremarches. La première marche s'appuie sur le
// seuil et la dernière se confond avec la lumière du palier inférieur.
function marches(x,y,n,dir=1,k=1){
  poser(x,y,k*dir,()=>{
    const fin=n*9
    forme([[-23,-4],[29,0],[53+fin,fin+2],[-29+fin,fin+2]],h(-16,fin+32,'30338e','706dd9'),.68)
    ovale(fin-5,fin+1,36,5,'7460b7',.57)
    for(let i=0;i<n;i++)poser(i*9,i*9,1,()=>{
      forme('M-16 0H35L37 10L-16 9L-25 5V-5Z',h(-23,37,'996ccc','eeacbf','a989d6'))
      forme('M-25 -5H24L35 2L-15 2Z',h(-25,35,'ffe6c1','fff6cc','ffccd7'))
      ligne('M-15 2H33','fffcdc',1.3,.77)
    })
    lumiere(4,4,50,32,'ffbc30',.44)
    lumiere(fin,fin+4,52,10,'ffbd70',.42)
  },k)
}
function hublot(x,y,r){
  ovale(x-1,y,r+5,r+5,'eed5eb')
  ovale(x,y,r+3,r+3,'524286')
  ovale(x,y,r,r,v(y-r,y+r,'ff8809','ffdb08','ffda18'))
  ovale(x+1,y+1,r-2,r-2,'fff754',.64)
  ligne([[x,y-r],[x,y+r],[x,y],[x-r,y],[x+r,y]],'db7310',r*.144)
  lumiere(x,y,r*2.7,r*2.7,'ffbc12',.46,.21)
  lumiere(x,y,r*1.12,r*1.12,'fff473',.63)
}
function porte(x,y,k,barre=true){
  poser(x,y,k,()=>{
    forme('M-25 1V-33C-25 -69 25 -71 25 -32V1Z',v(-52,0,'171759','57387a','ad6083'))
    forme('M-21 0V-31C-21 -66 21 -63 21 -31V0Z',v(-56,0,'ff8209','fff325','ffb202'))
    ligne('M1 -54V0','ba4b14',2.4,.85)
    if(barre)ligne('M-21 -28H21','aa4530',3.3)
    else ovale(7,-14,2.1,2.1,'dd5107')
    lumiere(0,-24,51,62,'ffba19',.47,.16)
    lumiere(0,-13,28,21,'ffdf39',.35)
  },k)
}
function applique(x,y,k=1,dir=1){
  poser(x,y,k*dir,()=>{
    ligne('M-20 1C-20 -25 0 -21 0 0','140d48',5)
    poser(0,-3,.41,ampoule)
  },k)
}
function niche(x,y,k=1,vide=false){
  poser(x,y,k,()=>{
    const arc='M-52 -1V-32C-52 -101 50 -100 50 -29V2Z'
    forme('M-64 4V-29C-63 -118 64 -121 67 -29V2Z',gradient(-54,-33,58,8,'e2adf6','afa9ff','5b6dd0','454cae'))
    forme(arc,h(-49,52,'4343a1','141964','3633a4'))
    masque(arc,()=>{
      forme('M-61 7V-34C-61 -92 29 -94 29 -33V5Z',v(-81,5,'32349b','8664a9','6655ae'))
      lumiere(2,-28,57,79,'ff9655',.44)
    })
    if(vide){
      poser(4,-79,.61,ampoule)
      ovale(0,0,66,8,'ffb578',.34)
    }else{
      porte(-11,0,1.08)
      applique(35,-52,.97)
      ovale(-10,1,44,5,'ffe8bd')
      marches(-13,6,3,1,.96)
    }
  })
}
function maison(x,y,k=1,annexe=false){
  poser(x,y,k,()=>{
    ovale(2,1,92,12,'293898',.46)
    if(annexe){
      forme('M44 -42V-110L63 -110V-30Z',h(43,63,'f8d9f4','8c88db','6550b8'))
      forme('M40 -106H67V-99H40Z','4d3e9f')
      ovale(53,-109,14,6,v(-116,-104,'fff3db','e0cbf9'))
    }
    const toit='M-91 -36C-39 -35 -52 -94 16 -89Q80 -89 84 1L-77 1Q-80 -22 -74 -31Z'
    forme(toit,h(-83,84,'5d61c9','a88cce','f8cfe1','7976dc'))
    masque(toit,()=>{
      forme('M-74 0C-49 -66 23 -82 63 -66L98 -87L-66 -99Z','464399',.61)
      forme('M-30 3Q-24 -67 8 -70Q54 -77 69 3Z',v(-65,4,'7562bb','c795ca','8879cb'))
      if(!annexe)hublot(-43,-20,13)
      porte(22,0,1)
    })
    const s='M-99 -37C-43 -36 -45 -94 11 -95C57 -97 76 -60 86 -14L65 -8C59 -76 13 -92 -20 -56C-53 -13 -89 -23 -99 -37Z'
    forme(s,gradient(-1,-93,19,-29,'fff9fd','ddcaff','a69fe8','d3cbff'))
    masque(s,()=>{
      forme('M1 -95Q68 -106 89 -8L76 -6Q67 -79 1 -95','7b73c4',.49)
    })
    ligne('M-97 -37C-34 -40 -50 -107 30 -92','fffaf1',3,.83)
    ligne('M-92 -32C-39 -16 -37 -78 8 -80Q56 -82 67 -30','fff5fb',2.5,.71)
    if(annexe)poser(93,26,.76,()=>{
      forme('M-57 -2C-53 -89 57 -91 58 2Z',h(-58,56,'b395e7','8371ca','504db2'))
      forme('M-62 -3C-53 -96 54 -99 61 0L45 1C43 -73 -40 -80 -47 -3Z',v(-72,0,'f0d7ff','968ddd'))
      porte(-1,0,.91,false)
    })
    else applique(-20,-34,.84)
    ovale(21,1,27,3,'ffeedb')
    marches(19,5,3,-1,.88)
  })
}
function cafe(){
  ovale(440,240,116,8,'443293',.47)
  poser(449,237,.94,salon,.86)
  lumiere(418,209,42,37,'ffbe23',.43)
  lumiere(472,236,66,9,'ffb667',.47)
  poser(580,226,1.13,banc,.81)
}
function coupole(){
  ovale(0,0,100,10,'322d93',.66)
  forme('M-77 -48L71 -48V0Q1 8 -77 0Z',h(-78,72,'6770ce','c3a5e3','ffdfdf','b297de','4e51b3'))
  forme('M-77 -45L71 -46V-36Q8 -40 -77 -32Z','372e86',.46)
  for(const x of [-61,-45,60]){
    poser(x,-12,.18,porte,.39)
  }
  hublot(10,-20,17)
  ligne('M-7 -20H27M10 -37V-3','f49813',2.7,.98)
  lumiere(10,-4,77,49,'ffd959',.33)
  const d='M-89 -48C-85 -158 72 -201 84 -48Z'
  forme(d,gradient(-60,-135,12,-46,'c7c6ff','3756ff','1442d8','18189c'))
  masque(d,()=>{
    forme('M-89 -47Q-71 -129 4 -144Q-78 -145 -89 -47Z','f5edff')
    forme('M-73 -43Q-53 -129 11 -143Q-38 -142 -66 -42Z','5f82ff')
    forme('M-47 -40Q-35 -130 10 -144Q-31 -126 -41 -45Z','dcdaff')
    forme('M-37 -56L-22 -100L29 -145L75 -35Z','4569e8',.59)
    forme('M-23 -36C-38 -172 85 -176 85 -43Z',h(-22,80,'fff3ef','d9c5ff','9c9ffe','dbceff'))
    forme('M-9 -42C-16 -158 63 -177 79 -47Z',h(-11,76,'161265','08114e','302a8e'))
    forme('M-6 -44Q-7 -130 29 -139Q-3 -111 10 -42Z','24219a')
    ligne('M-14 -59Q-19 -123 16 -144','fffbfe',3)
  })
  ligne('M-86 -68Q-68 -142 19 -143Q62 -141 78 -92','eee8ff',2.5,.9)
  forme('M-92 -49C-71 -65 60 -68 89 -51L89 -37Q53 -51 -92 -36Z',v(-62,-37,'fdf1ff','d0cafa','7875d5'))
  ligne('M-91 -48Q-80 -57 2 -59Q65 -60 88 -51','fffaff',3)
  forme('M25 -61L35 -87L45 -86L52 -61Z',h(27,51,'ffa81b','ffdc42','a4421e'))
}
function village(){
  niche(183,354,.81)
  niche(155,606,.91)
  niche(1864,431,.81,true)
  cafe()
  maison(845,195,.8)
  maison(1500,222,.83,true)
  marches(1275,199,4,-1,.87)
  poser(1190,189,1.04,coupole,.774)
}
module.exports=village
