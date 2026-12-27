const {forme,v,h,gradient,ligne,ovale,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// Les deux premiers poteaux s'enfoncent dans la roche. Les quatre
// suivants ont un pied sombre sous l'eau et une ride à la surface.
function poteau(x,y,b=0){
  poser(x,y,1,()=>{
    if(b){
      ovale(0,b+6,25,5.6,'05478d',.62)
      ligne([[-14,b+5],[0,b+7],[19,b+4]],'72ffff',2.4,.85)
      forme([[-10,b-2],[10,b-4],[10,b+12],[-10,b+8]],v(b,b+15,'003379','0067a2'),.82)
      ovale(0,b+18,10,2,'ffd43d',.88)
      ovale(-5,b+25,6,1.6,'ffe871')
    }
    forme('M-10 -25H10V'+b+'Q-1 '+(b+6)+' -10 '+b+'Z',h(-10,10,'9a402a','da6b22','bf6035','823147'))
    ligne([[-6,-19],[-6,b-4]],v(-20,b,'ffb33a','e07d25'),2.3,.81)
    ovale(0,-24,10.2,4.7,v(-29,-20,'fff4ac','ffcf60'))
    ligne('M-10 -16Q0 -10 10 -16','913928',4)
    ligne('M-10 -18Q0 -12 10 -18','ffefc2',3.4)
  })
}
function quai(){
  forme('M448 855L550 888L663 869L639 865L716 846L582 826Z','025b99',.56)
  poteau(464,794,56)
  poteau(562,784,57)

  forme('M403 803L603 772L694 790V805L504 847L403 822Z',v(778,848,'ff9731','bd582b','814046'))
  forme('M403 802L504 826V847L403 822Z',h(410,504,'ef802c','ffb952','e37431'))
  forme('M403 803L603 772L694 790L504 827Z',gradient(466,779,480,826,'ffda7c','fff1a0','ffad4c','fb8f30'))
  for(let i=1;i<9;i++){
    const t=i/9,x=504+190*t,y=827-37*t
    ligne([[403+200*t,803-31*t],[x,y]],'db792d',1.8)
    ligne([[x,y],[x,y+17-3*t]],'9c4326',1.8)
    ovale(x-10,y-2,1.6,.9,'8e4642')
  }
  ligne('M405 803L504 827L694 790','fff4a8',2.4)
  poteau(689,791,54)
  poteau(404,808)
  poteau(504,830,45)
  for(const s of ['M404 789Q445 810 464 779','M404 793Q445 838 504 815']){
    ligne(s,'d66339',6.8)
    ligne(s,'fff2c2',5.3)
    poser(0,-1.7,1,()=>ligne(s,'fffdf4',2.4))
  }
}

module.exports={quai}
