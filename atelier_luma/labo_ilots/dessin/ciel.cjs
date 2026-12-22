const {groupe,forme,ligne,v,h,gradient,ovale,lumiere,masque}=require('../../commun/pinceaux.cjs')
const {miroir}=require('./roches.cjs')
const {eclat}=require('../../commun/basalte_suspendu.cjs')

function nuit(){
  let etat=2822
  function r(){etat=(Math.imul(etat,1664525)+1013904223)>>>0;return etat/4294967296}
  function etoile(x,y,k,couleur='ff9163'){
    groupe(c=>{
      c.translate(x,y); c.scale(k,k)
      lumiere(0,0,26,26,couleur,.36)
      lumiere(0,0,9,9,couleur,.93)
      forme('M-16 0C-2 -1 -2 -1 0 -16C2 -1 2 -1 16 0C2 1 1 2 0 16C-1 2 -2 1 -16 0','fff4d5')
    })
  }
  // Le haut du ciel et le donjon proviennent de l'atlas de LUMA. Le ciel
  // occupe le reste du cadre, y compris derrière les îlots et les arches.
  const bleu=v(192,941,'071253',[.22,'030c48'],[.47,'041157'],[.71,'041354'],'030f4d')
  forme('M0 273H1670V941H0Z',bleu)
  for(const est of [false,true])miroir(est,()=>{
    // Silhouette continue de nuages. Garder les escaliers et les deux
    // tours du château visibles jusqu'au sol, quelle que soit la variante.
    forme('M0 189H276L323 202 365 215 389 254 378 285H0Z',
      v(190,283,'07145100',[.54,'071454'],'050f4d'))
    // La transition vers l’arc du ciel se fond avant les deux étoiles.
    lumiere(320,191,73,53,'141755',.48)
    ovale(325,209,43,35,v(174,235,'461050','450c46'))
    lumiere(75,281,220,108,'091860',.46)
    const nues='M154 276Q176 235 234 238Q253 213 292 211Q302 159 347 182Q365 165 392 189Q409 184 436 196Q453 187 468 199Q505 182 534 205Q557 194 573 209Q598 205 612 222L620 223V270L658 274 670 312H167Z'
    forme(nues,h(247,614,'250c41','530e54','c30b52','ff1f4b'))
    masque(nues,()=>{
      lumiere(550,227,180,69,'ff1047',.96,.14)
      for(const [x,y,w,b] of [[267,254,51,30],[311,237,42,38],[350,235,44,31],[390,230,41,21],[426,230,28,21],[465,227,28,24],[505,222,25,24],[548,238,42,30],[591,227,20,19],[607,224,14,9]]){
        const a=x<403?'490c4a':x<472?'ac0d51':x<545?'ec0f55':'ff464b'
        ovale(x,y,w,b,v(y-b,y+b,a,x<400?'250941':'bc104900'),.92)
      }
      const brume='M228 260Q250 217 287 245Q314 220 348 225Q366 197 401 230Q424 208 441 220Q458 207 469 219Q495 194 516 223Q540 204 569 229Q599 203 626 231V299H228Z'
      forme(brume,h(286,612,'370e48','720d52','e81050','fd2446'))
      forme('M200 266Q257 240 308 242Q346 197 400 235Q435 221 455 241Q477 208 503 234Q516 217 534 228Q563 205 589 236Q609 220 622 244V325H233Z',
        h(349,600,'220a44','910e51','eb0a4c','fc1346'))
      forme('M182 272Q205 245 288 255Q331 224 366 248Q385 208 417 241Q445 229 461 253Q488 226 509 247Q530 228 557 249Q581 227 601 253L620 247V310H182Z',
        h(335,613,'190a3a','500f4e','c5114f','f4194d'))
      lumiere(554,242,164,45,'ff1554',.66,.25)
      forme('M224 259Q253 231 297 257Q331 215 363 238Q381 216 397 242Q415 225 426 250Q442 241 455 255Q481 241 490 257Q513 243 522 260Q545 248 561 257Q580 249 606 265L625 263V324H225Z',
        h(345,599,'110a34','470c48','a31147','f41545'))
      forme('M200 313V279L364 264Q377 233 393 246Q407 235 414 251Q427 245 437 254Q451 254 461 269L565 293 618 272V331Z',
        h(391,536,'090932','250e39','670a4500'))
      forme('M280 289H679V327H280Z','0a0c36')
      forme('M298 239H655V314H298Z',v(239,300,'030a4200',[.4,'080b4021'],'030b45'))
    })
    forme('M579 265L594 253 605 237 616 230 624 230 619 248 622 260 681 262 680 275 599 278Z',
      h(584,630,'341342','2b245b','141640'))
    forme('M593 256L604 238 616 230 610 249Z','403271')
    // La brume se dissout au-dessus des vides, même sans les ponts.
    forme('M274 249L583 249 625 261 694 286 713 322 278 322Z',
      v(254,317,'060f4b00',[.27,'090e48bb'],[.54,'050e4c'],'040d4a'))
    lumiere(542,447,183,125,'010830',.58)
    forme('M479 227Q483 223 486 226Q492 218 498 225Q502 224 506 231Q511 230 515 236Q505 232 500 237Q497 229 488 230Q485 224 479 227','660b3e',.76)
  })
  for(let i=0;i<1470;i++){
    const x=r()*1670,y=247+r()*710,t=r()**5
    ovale(x,y,.26+t*.92,.26+t*.92,i%11?'bfdbff':'ff9894',.27+r()*.69)
  }
  for(const [x,y,t] of [[104,723,1],[500,854,.13],[548,607,.15],[539,566,.075],[150,883,.13],[1603,535,.15],[1198,764,.09]])etoile(x,y,t)
  // Les deux traînées de la voie lactée ont des rayons et des pentes distincts.
  for(let i=0;i<2;i++){
    const y=x=>i?945-.228*(x-966)-.000213*(x-966)**2:937-.37*(x-664)-.00035*(x-664)**2
    const a=i?897:551,b=i?1735:891
    for(let k=0;k<286;k++){
      const x=a+r()*(b-a)
      lumiere(x,y(x)+36*(r()-.5),29+r()*51,11+r()*32,k%3===0?'5a12fd':'082bff',.012+r()*.031)
    }
    for(let k=0;k<12300;k++){
      const x=a+r()*(b-a),Y=y(x)+(r()+r()+r()-1.5)*(12+57*r()),t=r()**8
      if(Y>942)continue
      const col=k%3===0?'7b19ff':k%4?'1754ff':'3288ff'
      if(t>.92) lumiere(x,Y,5,4,col,.24)
      ovale(x,Y,.22+.76*t,.2+.66*t,col,.12+.76*r())
    }
    for(let k=0;k<29;k++){
      const x=a+r()*(b-a),Y=y(x)+42*(r()-.5),w=.25+r()*.99
      lumiere(x,Y,w*9,w*9,'2446ff',.8)
      lumiere(x,Y,w*4,w*4,'0a80ff',.92)
      ovale(x,Y,w*.74,w*.74,'d3feff')
    }
  }
}
function debris(){
  for(const [x,y,s,a] of [[126,808,1.08,-.14],[182,864,.66,-.16],[358,753,.55,.09],[389,789,.31,-.05],
    [705,855,.72,-.09],[941,818,.72,.08],[1009,772,.43,-.04],
    [1288,756,.72,-.14],[1491,861,.96,.04],[1527,723,.58,-.12],[1529,884,.41,.13]]) eclat(x,y,s,a)
}
module.exports={nuit,debris}
