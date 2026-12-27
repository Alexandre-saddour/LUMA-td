// Massifs fixes, ombres portées sur la plage et palmiers mobiles.
// Chaque cadre réserve un peu de transparence pour le filtrage des mipmaps.
const {forme,roche,v,h,masque}=require('../../labo_desert/dessin/gres.cjs')
const {figuier,cierge,agave,palmier,massif,refletPalmier}=require('../../labo_desert/dessin/oasis.cjs')
const {lac}=require('./bassin.cjs')
const {pieces,gite}=require('./fennec.cjs')

function ouest(){
  agave(184,621,-.89,true)
  roche(126,636,.59)
  roche(216,629,.42)
  figuier(240,622,.99,1)
  figuier(279,627,.74,2)
  roche(253,634,.59)
  roche(168,636,.38)
}
function est(){
  roche(1635,612,.89)
  agave(1684,610,.86,true)
  cierge(1742,605,.84)
  figuier(1706,615,.74,2)
  roche(1774,607,.58)
  roche(1752,616,.42)
}
function reflets(){
  forme('M990 719Q1032 728 1112 754Q1108 760 1089 762Q1041 736 990 726M1041 748Q1077 753 1088 770L1078 776Q1054 752 1041 752',h(993,1119,'a32529','c23531','ee6133'),.73)
  masque(lac,()=>{
    masque('M764 680Q896 704 956 730Q988 758 975 787Q915 797 827 785Z',c=>{
      refletPalmier(908,744,.75)
      refletPalmier(962,770,.4)
      // Courants au travers des silhouettes réfléchies.
      forme('M867 744Q888 740 930 743Q887 747 867 744M893 750Q910 747 964 750Q931 752 893 750M866 761Q896 759 947 761Q921 765 866 761M931 772Q971 770 979 771Q953 774 931 772','09c2b1',.78)
      c.globalCompositeOperation='destination-out'
      forme('M850 740H990V800H850Z',v(744,784,'00000000','000000'))
    })
  })
}

const atlas=[
  ['GresOuvert',[280,209,147,98],()=>{
    roche(329,284,.48)
    agave(352,274,.61,true)
    roche(376,270,.39)
  }],
  ['FiguierDuCol',[676,206,132,89],()=>{
    roche(711,279,.55)
    figuier(741,278,.75,3)
    roche(765,283,.42)
  }],
  ['Soleil',[1418,163,160,103],()=>{
    agave(1492,248,-.83,true)
    roche(1533,255,.55)
  }],
  ['Crete',[1540,212,172,116],()=>{
    figuier(1606,284,.72,2)
    figuier(1644,302,-.62,3)
    roche(1584,292,.37)
  }],
  ['Ouest',[93,500,237,157],ouest],
  ['Est',[1592,466,224,170],est],
  ['Balcon',[505,327,107,93],()=>{
    figuier(546,395,.54,2)
    roche(532,397,.33)
  }],
  ['Ambre',[550,595,147,65],()=>{
    roche(585,644,.43)
    roche(613,641,.61)
    roche(633,644,.3)
  }],
  ['Courbe',[1312,359,127,99],()=>{
    roche(1344,430,.41)
    figuier(1377,425,.78,3)
    roche(1401,422,.35)
  }],
  ['Plage',[852,697,273,104],reflets],
  ['Palmier',[-45,-236,241,250],()=>palmier(0,0),[993,723,-.83,0]],
  ['Rejet',[-45,-236,241,250],()=>palmier(0,0),[1043,747,-.57,0]],
  ['Agaves',[645,698,230,136],()=>{
    roche(702,788,.69)
    agave(749,800,-.79)
    massif(778,805,.74,true)
    massif(805,812,.96)
    roche(843,821,.47)
  }],
  ['SableRose',[1118,700,245,118],()=>{
    agave(1197,781,.74,true)
    figuier(1248,790,.78,2)
    roche(1282,792,.54)
    roche(1211,795,.32)
  }],
  ['Dolomie',[1624,631,170,113],()=>{
    agave(1715,699,.62)
    roche(1682,715,.44)
    massif(1731,704,.7,true)
  }]
]
for(const [nom,cadre,fn,[x,y,k,a]=[0,0,1,0]] of pieces){
  atlas.push([nom,cadre,fn,[gite[0]+x*gite[2],gite[1]+y*gite[2],k*gite[2],a]])
}
module.exports={atlas}
