const {PathOp}=require('@napi-rs/canvas')
const {Path2D,forme,v,h,gradient,ligne,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {corniches}=require('./corniches.cjs')

// La crête et le pied partagent leurs extrémités. Les faces disparaissent
// dans le sol à l'approche des lacets. Le masque contrôle uniquement la paroi.
function marche(zone,x,y,X,Y,dos,crete,pied,haute=false){
  const debut='M'+x+' '+y,fin='M'+X+' '+Y
  const arriere=debut+dos
  const dessus=new Path2D(arriere+crete+'Z')
  const face=new Path2D(arriere+pied+'Z').op(dessus,PathOp.Difference)
  zone.fill(face)
  const l=X-x
  for(const [a,b,t] of [[7,9,.16],[4,5,.22],[1,2,.34]])
    poser(a,b,1,()=>forme(face,'182991',t))
  forme(face,h(x,X,'606de3','354aba','485ad1','2a379e','4d5ad4','233897','5b6ddc'))
  masque(face,()=>{
    for(const [u,w,k] of [[.11,.062,'2638b1'],[.17,.085,'8995ff'],[.33,.092,'2436a2'],
      [.42,.067,'18248e'],[.53,.1,'7782f8'],[.73,.085,'122584'],[.86,.11,'7782f8']]){
      const a=x+l*u,z=(u-.56)*l*.52-32
      forme([[a,y-135],[a+l*w,Y-110],[a+z+l*w*.57,Y+131],[a+z,y+154]],k,.36)
    }
    ligne(fin+crete,gradient(x,y,X,Y,'6779e6','8cc5ff','927dee','717ce8','5567cf'),21,.67)
    ligne(fin+crete,h(x,X,'b497ea','dea8f3','83bef8','a3acff','a6e4ff'),10)
    ligne(fin+pied,'192783',7,.23)
  })
  const tons=haute?['a49ef8','b1b9ff','949bf6']:['a5bbff00','9aaaf994','b5baffed']
  forme(dessus,v(Math.min(y,Y)-69,Math.max(y,Y)+8,...tons))
  ligne(fin+crete,h(x,X,'b4ceff00','b5f9ff','fff6e3','ffcfeb','a1eeff','e4caff00'),haute?5:3.3)
}

function terrasses(p){
  const palier=(...args)=>marche(p,...args)
  // Les deux jardins suspendus encadrent une ouverture sur le ciel.
  palier(51,391,677,248,
    'C120 362 154 288 261 279C338 195 436 165 562 199Q640 220 677 248',
    'C593 205 537 229 463 237C387 245 361 226 316 271C251 315 182 276 122 355Q93 376 51 391',
    'C596 239 539 252 489 259C389 274 356 259 310 294C243 338 193 304 135 368Q97 397 51 391',true)
  palier(1197,266,1964,404,
    'C1359 249 1415 185 1553 189C1647 181 1706 213 1772 277Q1912 305 1964 404',
    'Q1901 351 1819 345C1752 336 1774 290 1658 292C1542 298 1564 246 1456 263Q1333 277 1197 266',
    'Q1900 399 1803 386C1741 377 1751 325 1666 320C1561 318 1551 282 1457 293Q1314 310 1197 266',true)

  // Replat de la serre entre deux sources. La paroi se prolonge
  // derrière les chutes sans interrompre les trois arrivées.
  palier(616,242,1217,267,
    'Q742 230 830 193Q913 163 1019 192C1088 212 1131 238 1217 267',
    'C1156 235 1093 235 1041 230C965 247 895 240 831 230Q744 217 616 242',
    'C1127 269 1073 264 1008 277Q919 296 808 252Q734 233 616 242',true)
  palier(718,327,831,275,'Q734 223 797 234Q828 241 831 275',
    'C797 324 757 285 718 327','C793 301 813 374 750 367Q719 366 718 327')
  palier(954,285,1128,278,'Q1012 196 1128 254L1128 278',
    'Q1093 284 1067 304Q1016 322 954 285','C1130 337 1106 352 1051 337Q995 339 954 285')
  corniches(palier)
}
module.exports={terrasses}
