const {forme,ligne,v,h,gradient,ovale,lumiere,masque,poser}=require('../bambous/pinceaux.cjs')
const {roue}=require('./plan.json')
const tour=2*Math.PI, pas=tour/roue.rayons

// L'axe est fixe. On fait tourner les angles dans le plan du disque,
// puis on projette les deux couronnes dans le repère du paysage.
function point(a,r=1,profondeur=0){
  return [532+(88*Math.cos(a)-29*Math.sin(a))*r-50*profondeur,
    258+113*Math.sin(a)*r-14*profondeur]
}
function arc(a,b,r,z,n=10){
  return Array.from({length:n+1},(_,i)=>point(a+(b-a)*i/n,r,z))
}
function jante(z){
  const arriere=z>.5
  const p=arc(0,tour,1,z,128)
  ligne(p,arriere?'441932':'752033',16)
  if(!arriere)ligne(arc(0,tour,.968,.089,128),v(172,359,'ab3034','8e2834','7a2234'),15)
  ligne(p,v(134,360,'ff9849','e74836','942238'),arriere?8:13)
  ligne(arc(2.84,5.67,1.055,z,70),v(129,300,'ffdf66','ff9045','ef6639'),3)
  ligne(arc(1.82,5.56,.955,z,84),v(150,320,'f26b40','b33240','912039'),3)
}
function rayons(phase,z){
  for(let i=0;i<roue.rayons;i++){
    const a=phase+i*pas-.305
    const axe=[point(a,.1,z),point(a,.992,z)]
    ligne(axe,'461932',14,z?.51:.95)
    ligne(axe,z?'321e36':v(174,350,'f45539','cc453c','982b38'),z?9:11.5,z?.6:1)
    if(!z)ligne([point(a,.19,.071),point(a,.95,.071)],v(170,351,'ff9c55','ff6343','bb3541'),2.6,.79)
  }
}
function mobile(phase){
  masque('M383 122H631V335Q572 337 542 352Q510 359 383 358Z',()=>{
    rayons(phase,1)
    ovale(480,244,17,19,'40182f',.73)
    ligne(arc(0,tour,.985,1,128),'492032',12,.7)
    jante(1)
    // Les deux tangentes limitent la portion visible du tambour.
    const debut=1.775,fin=debut+Math.PI
    forme([...arc(debut,fin,1,1,80),...arc(fin,debut,1,0,80)],v(124,354,'c83230','872035','421432'))
    const palette=pas*.5
    for(let i=0;i<2*roue.rayons;i++){
      const a=i*palette+phase-.29
      if(a<debut-.06||a>fin+.06)continue
      const t=Math.max(debut,a),u=Math.min(fin,a+palette)
      if(u>t){
        const [x,y]=point(t,.98,.5),[X,Y]=point(u,.98,.5)
        forme([...arc(t,u,.997,.97),...arc(u,t,.997,.04)],
          gradient(x,y,X,Y,y<222?'ec5636':'ad3c43',y<209?'b32e34':'702038','401328'))
      }
      const z=point(a,1.006,1),p=point(a,1.006,0)
      const normal=Math.max(0,Math.sin(a-debut))
      const q=point(a+.072*normal,1+.06*normal,.99),r=point(a+.072*normal,1+.06*normal,.02)
      forme([z,p,r,q],v(q[1]-8,z[1]+4,'ffa949','e25138','9b2433'))
      ligne([q,r],v(137,337,'ffbc52','ff8045','ac4140'),4.5)
      ligne([z,p],'692036',3.3,.65)
    }
    rayons(phase,0)
    jante(0)
    forme('M384 307H634V365H384Z',v(307,366,'0c1a3500','07485a88'))
  })
}
function planche(){
  const {cadre:[x,y,w,b],colonnes,lignes}=roue
  const n=colonnes*lignes
  for(let i=0;i<n;i++){
    poser(i%colonnes*w-x,Math.floor(i/colonnes)*b-y,1,()=>mobile(i*pas/n))
  }
}

function axe(){
  // Le coude d'eau passe devant les pales et derrière l'axe et ses piles.
  forme('M516 244Q544 218 563 236L584 268L557 298Q524 307 510 278Q505 261 516 244Z',gradient(520,239,549,289,'ff8c43','c93832','56172e'))
  ovale(546,265,28,33,gradient(533,236,554,283,'fa6b40','a52535','671635'))
  ligne('M527 276Q522 240 552 233','7b2230',2.4,.74)
  ligne('M516 248Q533 216 557 234','ffb058',3)
  forme('M535 278C534 235 585 226 591 268Q593 277 578 279L550 283Z',h(532,592,'ea6330','ffbd49','ffac31'))
  forme('M552 279Q551 249 574 250Q590 253 591 272Z',v(250,279,'ffd96a','ffaf29'))
  ligne('M536 275C532 240 578 228 590 264M553 278Q552 253 574 251','fff19c',2)
  forme('M522 284L615 272V291L519 303Z',v(272,302,'7c1c32','551933'))
  for(const [x,y,k] of [[608,275,.89],[534,286,1]]){
    poser(x,y,k,()=>{
      forme('M-16 0H16L21 80L-18 80Z',h(-16,17,'80223a','a5263b','e6513e'))
      forme('M0 10L16 9L21 80L0 82Z',v(10,82,'ae3034','e95440','ce4546'))
      forme('M-17 -2Q-8 -14 17 -4L18 10L0 13L-18 10Z',h(-17,19,'fd9544','ffb34e','ffd45c'))
      forme('M-17 -2Q-5 -14 17 -4L1 0Z','ffeb94')
      ligne('M1 0V12M-16 -2Q-9 -11 17 -4L1 0','fff4ac',1.45)
    })
  }
  ovale(535,366,26,4.4,'48cbc0')
  forme('M516 358H554V365L535 367L516 364Z',h(516,555,'7c213c','ae2e3b','de5140'))
  lumiere(566,258,41,33,'ffb34d',.25)
}
module.exports={planche,mobile,axe}
