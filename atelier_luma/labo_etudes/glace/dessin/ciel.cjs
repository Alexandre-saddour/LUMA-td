const {poser,hasard,forme,ovale,ligne,masque,v,h,lumiere,groupe,flou}=require('../../dessin.cjs')
// Le rideau commence au bord inférieur de l'aurore. Les tiges montent en
// s'éteignant, la bande de lumière reste lisible sur les montagnes.
function aurore(s,couleur='23ffd9',intensite=1){
  const [x,,a]=new (require('@napi-rs/canvas').Path2D)(s).getBounds()
  const t=h(x,a,couleur+'00',couleur,couleur,couleur,couleur+'a0')
  for(const [b,y,l,a] of [[14,-14,31,.38],[5,-8,15,.86],[1,-4,8,.78]]){
    poser(0,y,1,()=>flou(b,()=>ligne(s,t,l,a*intensite)))
  }
  for(let i=1;i<34;i++)poser(0,-i,1,()=>ligne(s,t,2.1,.17*(1-i/34)**2*intensite))
}
function montagnes(x,y,taille,largeur,teinte,cote){
  poser(x,y,largeur/100,()=>{
    const s='M-125 52Q-94 24 -61 19C-35 16 -9 -7 8 0L42 14Q77 17 95 39L124 63Q151 110 157 211H-170Q-192 114 -125 52Z'
    forme(s,v(0,137,teinte,'438ae3','376dcd00'))
    masque(s,()=>{
      forme('M-122 58Q-82 24 -59 31L-40 23L-33 25Q-23 13 -15 15L-3 6L10 12L4 -1L22 -8L-112 -8Z',h(-104,1,'629fed','b5d3ff','ffecd8'))
      forme('M1 -4L22 11Q28 9 44 20L57 18L92 37L53 -18Z',cote?'ffe2c0':'dcdeff')
      forme('M-50 37Q-24 34 -4 25Q25 23 43 39Q-12 30 -50 37Z','97ccff',.53)
    })
  },taille/100)
}
function ciel({soleil:[x,y,r],relief=[],mer,arcs=[],oeil}){
  forme('M0 0H855V481H0Z',v(0,480,[0,'001c94'],[.19,'0965dd'],[.4,'1a89f6'],[.7,'0656ca'],[1,'012891']))
  lumiere(x,y+20,339,121,'ff658d',.94)
  lumiere(x,y+11,218,87,'ffd6a2',1)
  lumiere(x,y,2.1*r,2.1*r,'ffdd84',.89)
  ovale(x,y,r,r,v(y-r,y+r,'fff8c7','ffdc69'))
  const rng=hasard(177)
  for(let i=0;i<94;i++){
    const u=rng()*855,t=rng()*84
    if(Math.abs(x-u)<r*2&&Math.abs(t-y)<r*2)continue
    const l=.48+rng()*1.14
    if(i%3)ovale(u,t,l,l,'ecfaff',.9)
    else forme([[u,t-l*1.6],[u+l*1.2,t],[u,t+l*1.6],[u-l*1.2,t]],'ffffff')
  }
  for(const a of arcs)aurore(...a)
  if(oeil){
    const s='M176 88C80 50 287 -30 551 -8C729 -5 815 40 698 73C672 80 668 60 634 60Q599 60 566 70Q548 71 547 62'
    aurore(s)
    aurore('M248 90C155 62 412 23 429 2C463 -18 774 31 678 78','4cfddd',.94)
    aurore('M238 89Q195 75 250 57M671 78Q711 56 671 42','ffc6ff')
    for(let i=0;i<182;i++){
      const u=145+610*rng(),t=81-75*Math.sin((u-145)/610*Math.PI)
      ligne([[u,t-38],[u,t]],v(t-38,t,'72fbf800','78faf9','8dfdfb00'),1+rng()*3,.12)
    }
  }
  if(relief.length){
    forme('M-10 135Q224 93 281 111L376 99L442 104Q522 78 629 105Q734 69 872 119V520H-10Z',v(91,230,'f5acba','5b91e5','0572d1'))
    for(const a of relief)montagnes(...a)
  }
  lumiere(x,y,125,58,'ffcc8f',.33)
  if(mer)merBleue(...mer)
}
const train=require("../../nuages.cjs")
function nuages(x,y,w,b,n=5,chaud=false){
  train(x,y,w,b,n,chaud?['fff2d6','ffdbb9','598deb']:['c1eaff','7ebfff','3a83ef'],y)
  train(x-2,y+9,w,b,n,chaud?['fff5d2','ffcba9','438bff']:['8cdbff','388ded','1262d8'],y)
  train(x-14,y+b*.65,w+16,b*.81,n+1,['5abfff','2684ff','0355ce'],y+8)
}
function reflet(x,y,w,a=.9,c='ffe391'){
  forme(`M${x-w} ${y}l${w*.85} -2l${w*1.17} 2l${-w} 2Z`,h(x-w,x+w,c+'00',c,c+'00'),a)
}
function merBleue(y,x,colonnes){
  forme(`M0 ${y}H855V481H0Z`,v(y,465,'147cd1','0051a8','02448d','006db5'))
  const r=hasard(811)
  for(let i=0;i<270;i++){
    const u=r()*855,t=y+(481-y)*r()
    ovale(u,t,r()*28+2,r()*1.8,'0dc1e1',.04+r()*.068)
  }
  for(const [u,a,b,l] of [[x,y,y+110,34],...colonnes]){
    lumiere(u,(a+b)*.5,l*1.6,b-a,'ffca3b',.24)
    for(let t=a+2;t<b;t+=4+r()*8)reflet(u+l*(r()-.5),t,l*(r()+.36),.6+.4*r())
  }
}
function refletAurore(s){
  for(const [a,b,k] of [[16,31,.32],[6,18,.5],[1,8,.35]]){
    flou(a,()=>ligne(s,'11f5c5',b,k))
  }
}
module.exports={ciel,nuages,reflet,refletAurore,train}
