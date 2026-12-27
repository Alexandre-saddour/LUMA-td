const {Path2D,forme,v,h,gradient,ligne,ovale,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {rive}=require('./ile.cjs')
const {canaux,rideau}=require('./canaux.cjs')

// Les reflets restent sous la corniche, y compris derrière le promontoire.
function lagune(zone){
  const lac=rive+'V1140H-422Z'
  zone.fill(new Path2D(lac))
  forme(lac,v(744,1086,'081b71','03579e','019ebf','04c4d2','03aabb'))
  masque(lac,()=>{
    ligne(rive,'0a226d',19,.67)
    ligne(rive,'193686',6)
    lumiere(930,855,286,70,'00daea',.63)
    lumiere(1408,948,340,150,'03f8eb',.48)
    lumiere(594,900,216,139,'06a6fc',.61)
    forme('M461 891Q753 862 782 879T954 897Q836 902 744 892T489 909Z','2abee8',.22)
    forme('M975 921C1120 924 1263 891 1394 906Q1268 906 1120 928Q1016 938 975 921Z','00e0d9',.48)
    forme('M975 855Q1159 802 1322 833Q1241 822 975 855Z','38cfeb',.72)
    forme('M228 936Q528 896 691 943Q428 924 228 936Z','25e4e6',.4)
    for(const [x,y,a,b] of [[506,872,40,4],[672,880,41,3],[775,864,22,2],[1028,901,65,3],
      [1154,870,61,3.8],[1238,876,32,1.8],[598,911,39,2.4],[1194,935,57,3],[677,953,62,4],
      [562,998,56,3],[1219,1020,98,4],[904,957,43,3],[1184,983,61,2],[865,1027,85,5]])
      ovale(x,y,a,b,'75fff7',.53)
    for(const [x,y,k] of [[337,814,.7],[1120,830,.62],[1502,907,1.18]]){
      poser(x,y,k,()=>{
        lumiere(0,39,104,97,'ffeb76',.26)
        for(const [dx,dy,a,b] of [[-2,0,23,2.5],[5,11,45,3.6],[-8,24,33,3],[3,40,19,3],[0,59,46,3],[10,76,15,2.9]])
          ovale(dx,dy,a,b,'ffef9f',.68)
      })
    }
  })
}

// Une petite anse suit le virage du portail d'entrée.
function source(zone){
  const lit='M299 492C299 459 360 444 418 458Q451 470 431 504C404 480 346 513 313 504Q301 502 299 492Z'
  ligne(lit,h(292,438,'b2a1ed','8595e6','8a83d7','544bad'),17)
  ligne(lit,h(292,438,'b4ffff','fff7e2','e9bdef','fff6e3'),10)
  forme(lit,gradient(345,459,350,504,'3940aa','1888d1','13ead9'))
  masque(lit,()=>{
    forme('M293 504Q321 459 415 474Q454 475 444 503L296 513Z',v(461,508,'018fc1','0fe0e0'))
    ligne(lit,'aedcfa',4)
    ovale(398,481,16,2,'a4fff8')
  })
  zone.fill(new Path2D(lit))
}

// Les godrons de nacre relient le bord festonné au pied de la coquille.
function coquille(x,y,k,ky){
  poser(x,y,k,()=>{
    const coupe='M-202 -10C-195 49 -151 57 -117 62Q-82 85 -38 80Q-2 96 53 80Q113 85 143 57Q188 54 202 -10Z'
    const bord='M-202 -10Q-207 -31 -160 -31Q-124 -57 -74 -45Q-37 -65 12 -52Q79 -60 104 -41Q158 -45 172 -27Q216 -25 202 -5Q200 14 150 19Q109 51 51 41Q2 60 -49 44Q-118 52 -146 22Q-198 17 -202 -10Z'
    forme(coupe,v(-10,83,'ffddd7','e8cbfa','bb96ea','684fc0'))
    masque(coupe,()=>{
      for(let i=-4;i<=4;i++){
        const a=i*51,b=a*.64
        const s='M'+(a-33)+' -14Q'+(a-23)+' 60 '+(b-10)+' 91L'+(b+11)+' 92Q'+(a+20)+' 61 '+(a+34)+' -14Z'
        forme(s,gradient(a-25,35,a+21,35,'754dbe58','fff8fc96','ffbde470','6a60c367'))
      }
    })
    forme(bord,h(-180,181,'fff3cf','ffd8e4','fff8ed','ebcefc','fff7ea'))
    masque(bord,()=>{
      forme(bord,v(-57,51,'1858b5','009dd1','10d7dd','66fff1'))
      ligne(bord,v(-50,30,'8c83d9','409dda','b1effb'),35)
      ligne(bord,h(-178,194,'ffecdc','ffd8ed','fffde1','f3e5ff','fff6de'),24)
      ligne(bord,'fffeed',6)
      lumiere(3,10,106,38,'bcffdf',.66)
      for(const [u,a,b] of [[68,-22,14],[97,-16,26],[-122,5,21],[70,16,38],[77,26,17],[-31,25,26]])
        ovale(u,a,b,2.7,'cdfff9',.83)
    })
  },ky)
}
const deversoirs=[[1544,732,782,45],[1423,831,884,56]]
function vasques(zone){
  zone.beginPath()
  zone.ellipse(1580,792,292,66,0,0,2*Math.PI)
  zone.ellipse(1643,703,203,55,0,0,2*Math.PI)
  zone.fill()
  lumiere(1574,892,276,51,'071970',.76)
  ovale(1568,883,232,13,'78edff',.63)
  ovale(1559,881,219,13,'0c53ad')
  coquille(1568,791,1.23,1.06)
  coquille(1654,699,.93,.91)
  for(const chute of deversoirs)rideau(...chute)
}
function eau(zone,plan){
  lagune(zone)
  canaux(zone,plan)
  source(zone)
  vasques(zone)
}
module.exports={eau,deversoirs}
