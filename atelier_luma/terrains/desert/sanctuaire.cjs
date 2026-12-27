const {forme,v,ligne,masque,lumiere,ovale,poser,roche}=require('../../labo_desert/dessin/gres.cjs')
const {agave,massif,figuier,palmier,refletPalmier}=require('../../labo_desert/dessin/oasis.cjs')
const {sphinx,repos,eveil}=require('./sphinx.cjs')
const {saline,miroir}=require('./sources.cjs')

// Les paupières partagent exactement le repère du masque.
const statue=fn=>()=>poser(36,53.6,.92,fn)

// Les pétales du lotus se recouvrent autour d’une couronne dorée.
function lotus(x,y,k){
  poser(x,y,k,()=>{
    lumiere(0,2,70,21,'002347',.52)
    ovale(7,4,43,6,'003f5e',.51)
    forme('M-58 -1C-44 -13 -6 -11 8 -4Q32 -17 55 -4Q41 6 6 7Q-12 9 -34 6L-16 2Z',v(-9,6,'36e585','12b26a','00535b'))
    forme('M3 2Q24 -7 48 -5Q22 -2 5 5M-50 -4Q-31 -8 -12 3Q-42 -4 -50 -4','7affab')
    function petale(a,r,froid){
      poser(0,0,r,()=>{
        const s='M0 0C-17 -9 -12 -30 0 -43Q23 -14 0 0'
        forme(s,v(-43,0,...(froid?['fff6d0','ffa9ac','fa348a','ad105a']:['fff494','ff737f','ff1671','be145c'])))
        forme('M0 0Q5 -26 0 -43Q17 -21 0 0','ae0d63',.23)
        forme('M-8 -25Q-4 -40 0 -43L4 -35Q1 -29 -8 -25','fffddc',.66)
      },r,a)
    }
    for(const a of [-1.17,1.17,-.63,.63,0])petale(a,1-Math.abs(a)*.12,true)
    ovale(0,-11,15,7,'ffc20a')
    for(let i=-3;i<=3;i++){
      const b=-23+i*i*.78
      ligne([[0,-5],[i*4.4,b]],'ffda38',2.4)
      ovale(4.4*i,b,2.1,2.6,'fff094')
    }
    for(const a of [-1.43,1.43,-.86,.86,0])petale(a,.43+Math.abs(a)*.24,false)
  })
}

function bouquets(){
  agave(220,773,.75)
  agave(254,791,-.53)
  massif(241,790,.85)
  massif(264,803,.69,true)
  roche(224,796,.46)
  roche(254,806,.32)
  agave(302,822,.45,true)
}
function verger(){
  masque(saline,()=>{
    refletPalmier(1622,748,.59)
    forme('M1585 740Q1627 736 1673 740Q1629 743 1585 740M1587 755Q1610 750 1642 754Q1613 757 1587 755','16beae',.83)
  })
  forme('M1692 741Q1656 740 1652 769Q1718 762 1761 722Q1727 726 1692 741',v(728,765,'ff9c32','ffeb75'))
  ovale(1695,737,43,7,'b82c25',.39)
  ovale(1735,718,29,6,'b13233',.56)
}
function ilot(){
  masque(miroir,()=>{
    refletPalmier(1027,396,.47)
    forme('M994 394Q1030 390 1064 392Q1035 396 994 394M1000 403Q1023 399 1047 403Q1018 406 1000 403','09aaa8',.8)
  })
  forme('M967 382Q977 371 996 372C1045 370 1023 397 994 391Q977 390 967 382',v(370,394,'ff8731','ffc749','fff4a8'))
  palmier(993,380,.33)
  roche(980,383,.27)
  roche(1001,384,.22)
}

const motifs=[
  ['Contrefort',[211,177,197,158],()=>{
    palmier(346,288,-.49)
    palmier(315,300,-.35)
    agave(276,318,.46)
    roche(300,314,.48)
    roche(323,306,.27)
  }],
  ['Cime',[605,172,99,106],()=>{
    agave(657,251,.56,true)
    roche(634,257,.44)
    roche(674,254,.35)
  }],
  ['Figuier',[739,134,144,145],()=>{
    figuier(819,241,.76,1)
    figuier(786,248,-.56,2)
    roche(839,243,.46)
    roche(793,252,.32)
  }],
  ['Dune',[1287,191,116,100],()=>{
    roche(1324,263,.34)
    agave(1351,268,.59)
    roche(1376,277,.52)
  }],
  ['Arche',[1580,204,192,137],()=>{
    palmier(1655,312,.42)
    agave(1630,313,.4,true)
    roche(1673,316,.42)
  }],
  ['Col',[540,300,129,111],()=>{
    figuier(595,384,.54,3)
    roche(616,386,.33)
  }],
  ['Corolle',[635,541,155,128],()=>{
    agave(715,624,.57)
    massif(688,622,.73,true)
    massif(730,630,.87)
    roche(678,635,.51)
    roche(698,639,.25)
  }],
  ['Ilot',[944,285,152,138],ilot],
  ['Nenuphar',[1103,366,123,72],()=>lotus(1161,401,.49)],
  ['Ambre',[1306,449,118,123],()=>{
    figuier(1352,541,.68,2)
    roche(1371,548,.47)
    roche(1324,550,.34)
  }],
  ['Porte',[1500,391,125,124],()=>{
    roche(1551,486,.51)
    roche(1578,484,.33)
  }],
  ['Dattiers',[1550,683,231,114],verger],
  ['Palmier',[-45,-236,241,250],()=>palmier(0,0),[1734,723,.67,-.13]],
  ['Rejet',[-45,-236,241,250],()=>palmier(0,0),[1699,740,-.42,.02]],
  ['Rocaille',[1588,668,201,133],()=>{
    agave(1664,764,.61)
    massif(1688,760,.89,true)
    massif(1718,744,.78)
    roche(1664,774,.51)
    roche(1647,782,.28)
  }],
  ['Lac',[1280,694,156,111],()=>lotus(1370,771,.84)],
  ['Or',[998,672,153,132],()=>{
    roche(1045,780,.71)
    agave(1086,775,-.78,true)
    roche(1065,787,.45)
  }],
  ['Pointe',[624,717,208,142],()=>{
    agave(725,833,-.75)
    figuier(760,824,.81,2)
    roche(693,843,.65)
    roche(747,840,.5)
    roche(775,835,.27)
  }],
  ['Sphinx',[136,487,401,217],statue(sphinx)],
  ['Sommeil',[367,550,121,52],statue(repos)],
  ['Eveil',[367,550,121,52],statue(eveil)],
  ['Eclat',[-28,-28,56,56],()=>{
    lumiere(0,0,26,26,'73ffff',.61)
    forme('M0 -12Q.5 -.6 10 0Q.5 .6 0 12Q-.5 .6 -10 0Q-.5 -.6 0 -12','fffbd4')
  },[422,528,1,0]],
  ['Floraison',[120,669,252,174],bouquets],
  ['Lotus',[473,730,176,107],()=>lotus(557,800,1.04)]
]
module.exports={motifs}
