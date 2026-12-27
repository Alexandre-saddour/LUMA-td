// Origine commune des orbites, 91 px au-dessus du seuil du pavillon.
// Les deux paliers passent devant les rayons de la roue graduée.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile,Path2D}=require('../pont/glace.cjs')
const or=()=>h(-83,88,'9a4332','ffbd50','ffffad','fcab3f','ed7951','ffeb81','ae4248')
function cercle(r){
  const arc=new Path2D()
  arc.arc(0,0,r,0,Math.PI*2)
  return arc
}
function gemme(x,y,l){
  ovale(x,y,l,l,v(y-l,y+l,'612c59','ffdc83'))
  ovale(x,y,l*.77,l*.77,v(y-l,y+l,'0360b0','12ffe9','025eab'))
  ovale(x-1,y-l*.4,l*.36,l*.2,'e6fffe')
}
function anneau(){
  const rond=cercle(67)
  ligne(rond,'452866',15)
  ligne(rond,or(),12)
  ligne(rond,h(-66,66,'be592c','652746','c94b34','77324d'),6.4)
  ligne(cercle(60),v(-63,65,'fff4ac','fd923c'),1.8)
  for(let i=0;i<60;i++){
    poser(0,0,1,()=>{
      if(i%10===0){
        forme('M-8 -68L0 -82L8 -68L0 -54Z','523156')
        forme('M-7 -67L0 -80L7 -67L0 -55Z',h(-6,7,'e3763c','ffffab','e97530'))
        gemme(0,-68,5.4)
      }else ligne([[0,-70],[0,i%5===0?-60:-66]],'ffda83',i%5===0?2.8:1.55)
    },1,Math.PI*i/30)
  }
}
function astre(){
  lumiere(0,0,107,103,'ff8c35',.45)
  lumiere(0,0,56,56,'ffc02e',.94)
  for(let i=0;i<4;i++)poser(0,0,1,()=>{
    forme('M-11 -7L0 -38L11 -7L20 -20L8 3H-8L-20 -20Z',v(-38,1,'fffede','ffff88','ff8237'))
    forme('M-9 -6L0 -34L0 0Z','ffffff',.87)
    forme('M-13 0L0 -24L13 0Z','fffac6')
    ovale(0,-45,1.9,1.9,'fff6d4')
  },1,Math.PI*.5*i)
  ovale(0,0,12,12,'ffffff')
  lumiere(0,0,27,27,'ffffff',.87)
}
function orbite(){
  // L'ellipse oblique passe dans l'anneau gradué.
  const chemin=new Path2D()
  chemin.ellipse(0,0,107,27,0,0,Math.PI*2)
  ligne(chemin,'522053',6.6,.64)
  ligne(chemin,h(-107,107,'ff8751','feffb6','ffe770','fd8c33','ffef6d'),4.6)
  ligne(chemin,h(-107,107,'fff1d2','ffffde','ffcd55'),1.7)
  const travers=new Path2D()
  travers.ellipse(0,0,24,61,-.77,0,Math.PI*2)
  ligne(travers,v(-47,47,'fff796','ffba4d','ff755100'),2.7,.83)
}
function satellite(){
  lumiere(0,0,19,19,'ffc373',.63)
  ovale(0,0,9,9,v(-9,9,'fff5b0','ffa742','91355c'))
  ovale(0,0,7,7,gradient(-4,-6,5,6,'e7f2ff','eb8fff','8c39dd','4f349d'))
  ovale(-2,-4,2.4,1.5,'ffffff')
}
function fenetre(x,y,k){
  poser(x,y,k,()=>{
    const s='M-6 10V-2Q-6 -8 0 -12Q6 -8 6 -2V10Z'
    ligne(s,'101550',5)
    ligne(s,'e2854e',2.4)
    forme(s,v(-10,10,'ff8134','ffeb46','ffffd8'))
    ligne('M0 -10V10M-5 0H5','b64a27',1.45)
    lumiere(0,3,17,22,'ffc03f',.36)
  })
}
function tourelle(x,y,k){
  poser(x,y,k,()=>{
    forme('M-28 0L-25 43Q0 58 26 43L28 0Z',h(-26,24,'4b335d','a36654','85354c','32265c'))
    for(let i=-1;i<=1;i++)fenetre(14*i,30-4*i*i,.76)
    const toit='M-36 11C-27 4 -29 -14 -21 -24Q-14 -34 0 -37Q27 -30 29 1L36 11Q0 28 -36 11Z'
    ligne(toit,'403475',5)
    forme(toit,h(-26,29,'044587','31e5e3','138dba','16478a','0f2664'))
    for(const a of [-1,1])poser(0,0,a,()=>ligne('M0 -35Q14 -19 13 17',v(-35,20,'ffc96f','ffe496','f88e41'),3.2))
    ligne('M-35 11Q0 27 35 11',or(),5.4)
    forme('M-34 7C-28 -17 -20 -35 -3 -37Q19 -38 27 -12Q19 -17 12 -19C2 -20 -1 0 -13 -8Q-21 -10 -24 4Z',v(-35,6,'fff1e0','ffffff','9ad3ff'))
    ligne('M0 -45V-34','65406b',5)
    ovale(0,-43,5.6,5.6,v(-49,-38,'ffefab','ffd441','d9562b'))
    etoile(-1,-45,3)
  })
}
function socle(){
  lumiere(-4,89,222,38,'56319a',.54)
  ovale(9,94,117,12,'3448a5',.37)
  ovale(0,95,71,11,'293288',.69)
  tourelle(-94,42,.88)
  tourelle(95,50,.72)
  for(const k of [-1,1]){
    poser(0,0,k,()=>{
      forme('M40 43Q69 44 71 -2Q76 -14 87 -3Q88 35 56 60Z',
        h(42,86,'321f58','153685','00799d','46e4ec','105686'))
      ligne('M72 -4Q68 30 43 41M86 -1Q87 30 59 51',v(-4,53,'ffef9e','fb803e'),4.5)
      ovale(79,0,12,12,v(-11,11,'fff3ba','ffbc42','ad4d48'))
      gemme(79,0,8.2)
      forme('M77 12Q76 26 60 41Q73 35 80 13Z','053c6e')
    })
  }
  forme('M-72 41L-65 86C-51 108 56 107 65 86L72 41Z',h(-74,71,'18205a','165388','156297','0e306f','272251'))
  ligne('M-65 86C-52 105 53 105 65 86','faa042',4.4)
  ligne('M-71 66Q0 98 71 66','121e56',2.8)
  for(const j of [-3,-2,-1,1,2,3])fenetre(j*17.9,80-1.42*j*j,.84)
  const coupole='M-83 46Q-65 41 -56 28C-35 49 34 49 57 28Q64 41 83 46Q76 67 0 69Q-76 67 -83 46Z'
  ligne(coupole,'192256',6)
  forme(coupole,h(-78,72,'314371','2bbed4','188dbc','19377c','062864'))
  masque(coupole,()=>{
    for(let j=-4;j<=4;j++)ligne([[j*12,32],[j*21,70]],v(31,68,'0f2a64','0bd1e7'),2)
  })
  ligne('M-82 48C-62 73 64 73 82 48',or(),6)
  forme('M-82 44C-74 41 -75 32 -54 30Q-21 45 4 41C18 40 56 22 67 34Q74 37 81 45Q66 39 61 48C47 57 48 41 31 53Q25 57 11 52C-19 48 -18 66 -32 51Q-46 39 -56 46C-71 52 -72 40 -82 44Z',v(27,58,'ffedd9','ffffff','b1dcff'))
  const entree='M-16 99V79Q-14 68 0 62Q14 68 16 79V99Z'
  ligne(entree,'091c58',7)
  ligne(entree,or(),4)
  forme(entree,v(63,100,'f5882c','ffdb3a','fffed9'))
  ligne('M0 66V99M-14 80H14','a44437',2.2)
  gemme(0,58,8)
  lumiere(0,96,44,44,'ffb529',.65)
  for(let j=0;j<3;j++){
    const l=20+j*6,y=96+4*j
    forme([[-l+5,y],[l-5,y],[l,y+6],[-l,y+6]],v(y,y+6,'fffbdc','d69f84','744568'))
  }
  forme('M-154 97Q-124 78 -97 83Q-87 75 -74 83C-63 85 -46 101 -20 100Q-53 109 -91 102Q-137 95 -154 97Z',v(80,109,'fff1dd','ecfaff','9ebcff00'))
  forme('M19 99Q42 99 59 85C69 77 104 90 116 84Q137 92 141 98Q64 115 19 99Z',v(84,108,'f5ffff','cfecff','86a7ef00'))
  lumiere(0,107,49,9,'ffcb63',.68)
}
module.exports={anneau,astre,orbite,satellite,socle}
