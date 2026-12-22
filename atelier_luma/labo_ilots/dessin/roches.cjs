const {groupe,forme,ligne,h,v,gradient,ovale,lumiere,plans,patine} = require('../../commun/pinceaux.cjs')
const {corniche}=require('../../commun/corniche.cjs')
const {prisme}=require('../../commun/basalte_suspendu.cjs')

function miroir(est,fn){
  groupe(c=>{
    if(est){ c.translate(1670,0); c.scale(-1,1) }
    fn()
  })
}
function faille(points){
  ligne(points,'df303d',6,.28)
  ligne(points,'ff432b',3.3,.96)
  ligne(points,'ffb649',1.72)
  ligne(points,'fff0ad',.7)
  for(const [x,y] of points) lumiere(x,y,16,19,'ff311c',.47)
}
// Orgue basaltique. Le joint lumineux traverse les trois faces du pilier.
function pilier(x,y,k,haut,veine=false){
  groupe(c=>{
    c.translate(x,y); c.scale(k,k)
    lumiere(0,0,41,12,'0f0d36',.88,.5)
    forme([[-23,-haut],[-6,-haut+5],[-5,2],[-21,-1]],h(-23,-5,'383475','161544'))
    forme([[-6,-haut+5],[18,-haut+1],[21,-4],[-5,2]],h(-6,21,'303274','151546'))
    forme([[-23,-haut],[-6,-haut+5],[18,-haut+1],[14,-haut-5],[-4,-haut-9],[-21,-haut-4]],v(-haut-9,5-haut,'50579e','464087'))
    ligne([[-22,-haut],[-5,-haut+5],[18,-haut+1],[14,-haut-5],[-4,-haut-9],[-21,-haut-4]],h(-23,18,'ca708e','8588cb','dd4a70'),1.2,.9)
    if(veine){
      faille([[-22,-haut*.61],[-6,-haut*.45],[-5,-4],[17,-3]])
      lumiere(-5,-6,32,14,'ff502d',.5)
    }
  })
}
function champ(x,y,w,b){
  // Larges pans successifs. Les derniers sont en retrait dans l’ombre.
  groupe(c=>{
    c.translate(x,y); c.scale(w/200,b/80)
    plans([
      [h(-200,-43,'2e367400','49458b'),'M-207 -5L-143 -39 -113 -48 -59 -38 -24 -34 -80 -19 -155 1 -197 4Z',.8],
      ['1c245f','M-206 16L-127 -14 -75 -14 -88 0 -19 6 -105 12 -171 37Z',.71],
      [v(-68,5,'333576','585094'),'M-150 -19L-84 -61 -5 -77 69 -57 121 -54 30 -40 -29 -48 -58 -31Z',.69],
      ['22245d','M-119 -42L-79 -68 16 -78 -32 -51 -60 -37Z',.53],
      [h(-58,110,'303271','5b528d'),'M-66 -4L-29 -48 3 -37 39 -45 94 -31 31 -20 11 -22Z',.61],
      [gradient(-19,18,-42,-23,'202461','4e4788'),'M-128 22L-66 -9 -27 -22 38 -21 -16 -2 -39 2 -55 18Z',.78],
      ['262a62','M-142 40L-114 19 -37 10 -24 22 -43 26 -68 26 -87 43Z',.63],
      [h(-72,64,'222765','54478a'),'M-100 56L-44 27 -3 10 54 7 76 16 26 23 -18 49Z',.77],
      ['202358','M-76 69L-23 41 35 44 14 29 107 7 139 13 143 37 10 72Z',.71],
      [h(32,196,'383979','504282'),'M12 -21L78 -58 155 -62 208 -49 156 -31 106 -31 80 -21Z',.7],
      ['252666','M16 -8L72 -33 120 -22 155 -38 210 -29 160 -18 105 -11 82 1Z',.84],
      ['383981','M34 22L122 -9 187 -16 146 5 88 17Z',.59],
      [h(109,172,'363378','554887'),'M98 35L141 18 204 -10 171 38 114 60 43 63Z',.78]
    ])
    patine(-201,-82,200,80,54,.11)
  })
}
function patineRoche(d,x,y,w,b){
  forme(d,v(y-b,y+b,'514d9a','323981','232777','26256a'))
  champ(x,y,w,b)
  forme(d,'24229d',.12)
  lumiere(x,y-b,w,b*.55,'ed416c',.21)
}
// Le sommet de la corniche reste continu derrière les plans les plus bas.
const matiere={
  face:['2e2e68','161542'], biais:['393778','26235e'],
  pointe:['58407d','332359'],rentrant:['17133e','100e36']
}
function palier(haut,bas,arriere,pans,centre,op=.9){
  corniche({haut,bas,pans,arriere,peindre:d=>patineRoche(d,...centre),matiere,ombre:op})
}
function braise(s,x,y,dx=30,dy=9,alpha=.81){
  lumiere(x,y,dx*1.25,dy*1.56,'f3264c',alpha*.54)
  forme(s,h(x-dx,x+dx,'74265700','f72a4d','ff4844','b7275300'),alpha)
}
function rebord(p,x,X){
  ligne(p,h(x,X,'e84b8000','fa474f','f46a73','e84b8000'),1.41,.84)
}
module.exports={miroir,faille,pilier,champ,prisme,palier,patineRoche,braise,rebord}
