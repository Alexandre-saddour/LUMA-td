const {poser,forme,ligne,v,h,lumiere,ovale,etoile}=require('./glace.cjs')

// Les fanaux se suspendent au parement de l'arche naturelle sous la serre.
// Chaque extrémité de la chaînette rejoint un anneau scellé dans la neige.
function fanal(){
  lumiere(0,0,45,46,'ff9954',.47)
  ovale(0,-18,4,5,'193d85')
  ovale(0,-18,2,3,'f8bd5d')
  forme('M-13 -8L0 -18L14 -8L10 9L0 19L-10 9Z',v(-18,20,'123366','254791','321c55'))
  forme('M-10 -7L0 -12L10 -7L7 7L0 14L-7 7Z',h(-10,10,'ff6428','ffe356','fff591','ff7c19'))
  ligne('M-4 -9L-3 10M5 -9L4 10','ae4631',1.8)
  forme('M-17 -7Q-8 -10 0 -18Q8 -10 17 -7C16 -3 10 -4 0 -7Q-11 -3 -17 -7Z',v(-18,-5,'244c99','292569','653644'))
  ligne('M-13 -9Q-8 -11 -3 -15Q0 -18 5 -14Q8 -12 12 -10','f7faff',3)
  ligne('M-10 8L0 11L10 8','ffbd4e',2.2)
  lumiere(0,1,25,24,'ff9425',.66)
  etoile(0,0,6,'fff5bd')
  ovale(0,18,3.2,3.5,'ffcd64')
}
function parapet(x,y,sens){
  poser(x,y,sens,()=>{
    for(let i=0;i<4;i++){
      poser(i*36+14,-Math.sin(i*.72)*2,1,()=>{
        forme('M-19 -5L18 -8L17 4Q13 11 -15 9Z',v(-6,10,'7cdbff','35bdf0','1963bd'))
        forme('M-18 -3L-15 7L-10 9L-11 -4Z','87e9fc')
        forme('M-20 -6Q-18 -15 -5 -13Q13 -16 19 -9C24 -2 6 1 -12 0Q-22 0 -20 -6Z',v(-13,2,'fff2e1','def8ff','8ddfff'))
        ligne('M-13 -10Q-4 -14 11 -10','fffdfa',1.8)
      })
    }
    const s='M7 2Q21 39 69 36Q108 32 135 0'
    ligne(s,'0f326d',4)
    ligne(s,'ffb650',1.7)
    for(const i of [7,135]){
      ovale(i,0,7.5,6.8,'255299')
      ovale(i,0,5.1,4.6,'ffc859')
      ovale(i,0,3.1,2.4,'63376b')
    }
    poser(64,54,1,fanal)
  })
}

function lanternes(plan){
  const [x,y]=plan.voies[0].at(-1)
  for(const cote of [-1,1])parapet(x+cote*216,y+35,-cote)
}
module.exports={lanternes}
