// Coordonnées de la maquette, 1672 × 941. X négatif en échelle retourne un motif.
const pinceaux=require('../../commun/pinceaux.cjs')
const {groupe,forme,ovale,masque,gradient,v,h,lumiere}=pinceaux
function poser(x,y,k,dessin,ky=Math.abs(k),angle=0){
  groupe(c=>{c.translate(x,y);c.rotate(angle);c.scale(k,ky);dessin()})
}
function serie(fn,liste){for(const params of liste)fn(...params)}
function hasard(n){
  return ()=>((n=(Math.imul(n,1664525)+1013904223)>>>0)/4294967296)
}
// Les bandes sont découpées par la silhouette extérieure et par le plateau
// au-dessus. Leur inclinaison dépend du côté de l'île et du creux du talus.
function paroi(s,haut,bas,centre=840,pas=115){
  const r=hasard(234+haut)
  const couleurs=['761638','b11f38','530e34','94102b','490e38','e33539','b2193d']
  forme(s,v(haut,bas,'cc2837','961b37','661134','4c0f35'))
  masque(s,()=>{
    for(let i=0,x=-220;x<1890;i++){
      const l=pas*(.52+r()*.73), a=(centre-x)*.21-47*r(), b=bas-haut
      const u=x+l*(.44+r()*.43),m=x+a
      const z=haut+b*(.35+.24*r())
      forme(`M${x} ${haut-40}H${u}C${u+18} ${z} ${m+l} ${z-49} ${m+l} ${bas+18}H${m}C${m} ${z+16} ${x+16} ${z+24} ${x} ${haut-40}`,v(haut,bas,couleurs[i%7],couleurs[(i+2)%7],'350b30'),.29+.48*r())
      x+=l
    }
    lumiere(826,bas+78,975,220,'fd6068',.36)
  })
}
// Marche en grès. L'arête et le pied ont leur propre courbe. L'ombre au
// contact se perd progressivement dans le sol au lieu de cerner la forme.
function marche(s,haut,bas,centre=820){
  poser(0,6,1,()=>forme(s,v(haut+6,bas+12,'a21d3700','a51f37'),.3))
  forme(s,v(haut,bas,'ff5934','d63234','a42237'))
  masque(s,()=>{
    const r=hasard(haut)
    for(let x=-70;x<1700;){
      const l=19+r()*94,a=(centre-x)*.04-r()*42,b=(bas-haut)*.6
      forme(`M${x} ${haut-6}h${l}q${a*.2} ${b} ${a} ${bas-haut+7}h${-l*(.7+r()*.55)}Z`,v(haut,bas,'8d193500',r()>.5?'650d38':'ff7460'),.12+.32*r())
      x+=l+r()*60
    }
  })
}
// Le contour relie une crête à son pied, chacun dessiné à sa hauteur.
// Un pan donne ses deux abscisses au niveau y, son déport sur 100 px
// de descente et la quantité de lumière (+) ou d'ombre (-) qu'il reçoit.
function flanc(contour,teinte,pans){
  forme(contour,teinte)
  masque(contour,()=>{
    for(const [a,b,y,deport,exposition] of pans){
      const pan=[[a-deport,y-100],[b-deport,y-100],[b+deport*2,y+200],[a+deport*2,y+200]]
      const ton=exposition>0?'ff9243':'510e40'
      forme(pan,v(y-45,y+119,ton,ton,ton+'88'),Math.abs(exposition))
    }
  })
}
function sable(s,a,b){
  forme(s,v(a,b,'ff973a','ee5034','ff7c37','fd983c','ffb847'))
  masque(s,()=>{
    lumiere(740,a,784,420,'ffca59',.53)
    lumiere(1380,b-82,440,291,'f54c2f',.55)
  })
}
function roche(x,y,k=1){
  poser(x,y,k,()=>{
    ovale(5,-1,35,6,'a61f23',.46)
    forme('M-29 -2Q-22 -26 4 -24Q29 -21 29 -6Q27 3 -6 1Z',v(-25,0,'ffdf71','ffae36','df471d'))
    forme('M-29 -3Q-23 -22 -1 -23Q23 -23 27 -9Q8 -11 1 -2Q-13 0 -29 -3',h(-27,29,'ffac29','ffc445','ffac35'))
    forme('M-26 -11Q-14 -32 18 -20Q10 -23 2 -17Q-7 -10 -26 -11','ffe37b',.76)
    forme('M0 -3Q11 -15 26 -10L28 -6Q19 -7 6 -1','f87b2e')
  })
}
module.exports={...pinceaux,poser,serie,hasard,paroi,marche,flanc,sable,roche}
