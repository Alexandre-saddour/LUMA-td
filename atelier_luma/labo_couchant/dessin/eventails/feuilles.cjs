const {forme,ligne,v,h,gradient,masque,poser}=require('../bambous/pinceaux.cjs')

// Du revers roux à la feuille traversée par le soleil.
// Base, lumière, ombre de pli, filet au sommet des lobes.
const tons=[
  ['924014','de7306','772713','f89a1a'],
  ['bc5606','f99405','83370b','ffb42c'],
  ['e87b04','ffaf0c','b44807','ffdb48'],
  ['f88b05','ffc615','ca5305','ffe555'],
  ['ffb414','ffe03a','f67903','fff17f']
]

// Pétiole en (0,0). Une encoche est à la fois le raccord de deux lobes
// et la destination d'un pli. Les paires de contrôles bombent le bord.
const lobes=[
  [[-91,-21],[-97,-40],[-83,-45]],
  [[-90,-54],[-67,-76],[-59,-73]],
  [[-62,-86],[-25,-102],[-14,-89]],
  [[-12,-104],[25,-94],[27,-81]],
  [[30,-86],[64,-69],[61,-57]],
  [[68,-60],[87,-43],[79,-33]],
  [[91,-30],[90,-11],[75,-12]]
]
function eventail(x,y,sx,sy,angle,n=3,ventre=0){
  poser(x,y,sx,()=>{
    const [base,haut,creux,bord]=tons[n]
    let couronne=''
    const plis=[]
    for(const [a,b,p] of lobes){
      const u=p[0], t=p[1]+ventre*Math.sin(u*.06)
      couronne+='C'+a+' '+b+' '+u+' '+t
      plis.push([u,t])
    }
    const arc='M-74 -13'+couronne
    const contour='M0 0C-12 -20 -39 -25 -74 -13'+couronne+'C39 -26 9 -21 0 0Z'
    const fonce=n<2
    forme(contour,gradient(-45,0,23,-91,base,haut,haut))
    masque(contour,()=>{
      forme('M-97 -8Q-45 -41 0 -2Q37 -40 85 -23L93 5H-97Z',v(-30,-4,creux,base),.22)
      let avant=[-74,-13]
      for(const [i,[u,t]] of plis.entries()){
        const courbe=u*.45, y=t*.64-Math.abs(u)*.148
        const large=i===2?13:i===3?7:10
        const devers=u>30?1:-1
        const p=u+devers*large
        // Une ombre large se perd dans le lobe suivant, la nervure reste fine.
        forme(`M0 1Q${courbe} ${y} ${u} ${t}L${p} ${t-4}Q${courbe+devers*2} ${y} 0 0`,
          gradient(0,0,u,t,creux,creux,base),fonce?.11:i%2?.43:.34)
        forme(`M0 0Q${courbe} ${y} ${u} ${t}L${u-devers*4.5} ${t-5}Q${courbe-devers*3} ${y-3} 0 0`,
          gradient(0,0,u,t,base,bord,haut),fonce?.13:.42)
        const m=(u+avant[0])*.5
        forme(`M2 0Q${m*.39} ${y} ${m} ${t-18}L${m+7} ${t-15}Q${m*.42} ${y} 2 0`,bord,.10)
        avant=[u,t]
      }
      forme('M0 0Q12 -49 48 -84Q29 -67 0 0Z',creux,.28)
      forme('M0 0Q-25 -60 -51 -87Q-17 -55 0 0Z',creux,.19)
      forme('M0 0Q0 -37 -6 -98L-2 -99Q4 -42 0 0Z',bord,.45)
      ligne(arc,gradient(-75,-41,70,-58,haut,bord,bord,haut,bord),fonce?4.7:7,fonce?.28:.78)
      ligne(arc,bord,2.4,fonce?.12:.87)
      if(fonce)forme(contour,gradient(-49,-89,0,-12,haut,creux),.36)
    })
    forme('M-1 0Q-27 -30 -74 -13Q-30 -32 -1 -4Z',bord,.25)
    forme('M0 0Q14 -27 63 -18Q22 -28 0 0Z',bord,.36)
    if(n>1)ligne('M0 2L-1 -5',base,2.6,.85)
  },sy,angle)
}
function revers(){
  forme('M-31 6Q-10 5 -11 -14Q-6 -27 12 -12C18 -8 26 -6 35 0Q26 7 11 6Q-1 17 -16 13Z',v(-19,15,'ffd626','ffaf11','ffa613'))
  forme('M-30 6Q-6 10 5 -3Q4 4 35 0L11 6Q-2 17 -15 13Z','ffbd13')
  forme('M-8 -15Q7 -11 -5 1Q10 -15 -10 3Z','f98705',.77)
  ligne('M-30 6Q-15 13 4 4L32 1','ffcf31',2.2)
  ligne('M-31 5L-28 6','fff071',2.6)
}
function profil(){
  forme('M-29 -2Q-14 3 3 -12Q11 -24 19 -9C29 8 18 14 8 15Q0 3 -29 -2Z',h(-23,22,'ffc821','ffb60c','ffb417'))
  forme('M-12 0Q4 -2 17 -11Q11 -4 3 -2L23 0L4 0L14 12Q8 4 -12 0Z','ea8c0b')
  ligne('M-28 -2Q-16 0 -10 0M3 -12Q9 -19 14 -14','ffcc35',2.2)
}
function envol(){
  ligne('M-43 16Q-24 19 -14 10','ffda2d',2.7)
  eventail(-15,10,.39,.445,.42,3,3)
}
function posee(x,y,k,angle,type=0){
  poser(x,y,k,()=>{
    forme('M-23 -1Q3 -15 22 -6Q36 -1 31 4Q13 11 -19 6Z','31431a',.57)
    forme('M-21 1Q6 -4 27 2L8 7L-24 3Z','283f20',.48)
    if(type===1)poser(-2,-5,.82,revers,.73)
    else if(type===2)eventail(-4,1,.28,.27,.25,3,2)
    else{
      ligne('M-31 3Q-21 3 -15 0','ffd629',2)
      forme('M-20 1Q-9 -24 7 -14Q16 -18 22 -9C32 9 -3 8 -20 1Z',v(-15,7,'ffdb0b','ffb90a','f29608'))
      forme('M-19 1L12 -14L-5 -2L23 -6Q4 4 -19 1Z','f18a09')
      ligne('M-20 1Q-10 8 18 3M8 -14Q14 -15 19 -11','ffe451',1.8)
    }
  },k,angle)
}
module.exports={eventail,profil,revers,envol,posee}
