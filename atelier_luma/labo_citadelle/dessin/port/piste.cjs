const {poser,forme,ligne,v,h,gradient,masque,patine}=require('../chaines/pinceaux.cjs')

// x, bord avant, pente, largeur projetée. Le dessus de la corniche
// partage le profil de la voie à chaque joint de dalle.
const pente=[
  [472,556,0,35],[544,557,-.014,36],[614,551,-.148,35],
  [701,534,-.21,33],[822,508,-.213,33],[958,480,-.17,32],
  [1063,467,-.08,32],[1131,465,.037,32],[1240,475,.062,37],[1280,476,0,36]
]
function bord(x,arriere=false){
  if(x<pente[0][0]||x>pente.at(-1)[0])throw Error('Abscisse hors du tablier')
  const j=pente.findIndex(([X],i)=>i>0&&x<=X)
  const [a,y,p,e]=pente[j-1],[b,Y,q,E]=pente[j],t=(x-a)/(b-a)
  const s=t*t*(3-2*t)
  return y+(Y-y)*s+(b-a)*t*(1-t)*((1-t)*p-t*q)-(arriere?e+(E-e)*s:0)
}
function profil(x,X,arriere=false,dy=0){
  const n=Math.ceil(Math.abs(X-x)/3)
  return Array.from({length:n+1},(_,i)=>{
    const a=x+(X-x)*i/n
    return [a,bord(a,arriere)+dy]
  })
}
const vers=points=>'L'+points.map(pt=>pt.join(' ')).join('L')
const trace=`M236 348C314 390 381 345 545 350
 C643 350 700 378 813 375
 C931 374 1035 330 1206 328
 C1356 327 1430 360 1434 409
 C1431 460 1360 477 1280 476
 ${vers(profil(1280,472))}
 C371 555 272 571 275 622
 C280 670 395 681 522 682
 C850 684 1210 692 1460 706
 L1465 745C1106 725 753 719 516 720
 C371 721 224 705 209 632
 C196 562 315 520 472 521
 ${vers(profil(472,1280,true))}
 C1348 440 1378 431 1373 406
 C1365 369 1291 356 1203 357
 C1016 361 940 402 813 405
 C682 406 659 377 542 378
 C399 373 317 425 242 369Z`
function piste(){
  poser(0,5,1,()=>forme(trace,'1a0b45',.43))
  poser(0,2.1,1,()=>forme(trace,'f4448e'))
  forme(trace,v(328,743,'fe8690','fd8794','fd8293','fb8493','fc8390'))
  masque(trace,()=>{
    ligne(trace,v(329,745,'ffea98','ffd18d','ffdf92','ffe194'),6.6)
    ligne(trace,'fff6b8',1.04,.73)
    patine(204,327,1455,741,30,.014)
  })
}
module.exports={trace,bord,profil,piste}
