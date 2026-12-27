const {forme,gradient,v,h,poser}=require('./pinceaux.cjs')

// Les contours et les nœuds suivent tous le même arc, exprimé du pied à la pointe.
function canne(x,y,a,b,u,t,l,style) {
  function point(s,cote){
    const px=x*(1-s)**2+2*a*s*(1-s)+u*s*s
    const py=y*(1-s)**2+2*b*s*(1-s)+t*s*s
    const dx=(a-x)*(1-s)+(u-a)*s,dy=(b-y)*(1-s)+(t-b)*s
    const taille=l*(1-.23*s)
    const angle=Math.atan2(dx,-dy)
    return [px+Math.cos(angle)*taille*cote,py+Math.sin(angle)*taille*cote,angle,taille]
  }
  function pan(gauche,droite,couleur,alpha=1){
    const bord=[]
    for(let i=0;i<=30;i++)bord.push(point(i/30,gauche))
    for(let i=30;i>=0;i--)bord.push(point(i/30,droite))
    forme(bord,couleur,alpha)
  }
  const nuit=['011c48','032842','042d40','064652','174f57']
  const jade=['035340','087257','148258','1d9163','117050']
  const pres=['03554c','127557','5ca349','4ba34d','77b343']
  pan(-.5,.5,v(y,t,...[nuit,jade,pres][style]))
  if(style===2){
    pan(-.39,-.06,v(y,t,'3c9345','afcc4c','d7e452','75b547'))
    pan(.28,.5,'035849',.5)
  }else if(!style)pan(-.5,-.33,'04223e',.25)
  const pas=l*(style===2?3.13:style===1?1.88:2.15)/Math.hypot(u-x,t-y)
  for(let s=pas*.88;s<.985;s+=pas){
    const [px,py,angle,w]=point(s,0)
    poser(px,py,w/40,()=>{
      forme('M-22 3Q-23 -4 -19 -5Q0 -9 19 -5Q23 -4 22 3Q4 0 -22 3Z',v(-6,4,...[['054854','176053'],['a6d458','60ad50'],['fff3a4','cce66c']][style]))
      forme('M-21 2Q3 -2 21 3L19 6Q1 3 -20 7Z','045c42',.58)
    },w/40,angle)
  }
}

// Les deux côtés de la feuille ont des courbures différentes.
function feuille(x,y,dx,dy,courbe,largeur,teintes){
  const n=Math.hypot(dx,dy)
  const cote=dx<0?-1:1
  poser(x,y,n,()=>{
    const d=courbe*cote/n, e=largeur/n
    forme('M0 0C.12 '+(d-e)+' .55 '+(d-e*.6)+' 1 0Q.38 '+(d+e)+' 0 0Z',
      gradient(0,0,.91,d,...teintes))
  },n,Math.atan2(dy,dx))
}
const or=['479f4b','b5d71d','f1dd1e'], mousse=['0b794b','61af40','b6c923'], bleu=['063052','063455','083557']
const jade=['055253','06654e','087957']
function panache(x,y,liste){
  for(const [a,b,c,d,p=or] of liste)feuille(x,y,a,b,c,d,p)
}
function gauche(){
  forme('M0 0H415V279L166 501L0 604Z',h(0,415,'012650','05274bf9','11234b00'))
  forme('M0 0H80L0 401ZM0 306Q61 113 176 0H246L81 467L11 603H0Z',v(0,581,'03274c','011d36','063d5b'),.89)
  for(const f of [[-60,612,3,121,45,-54,32],[28,631,95,137,261,-94,56],[139,367,227,45,300,-25,41],[198,383,291,126,346,-27,21],[239,438,359,78,413,49,11],[32,409,12,126,7,-24,24]])canne(...f,0)
  panache(408,89,[[74,41,-14,9,bleu],[52,67,-10,11,bleu],[10,51,-3,9,bleu],[-69,35,-8,8,bleu],[-32,-47,0,9,bleu],[-78,-25,-14,9,bleu]])
  panache(382,168,[[44,16,-7,4,bleu],[29,34,-5,4,bleu],[1,28,0,4,bleu],[-37,9,-7,5,bleu]])
  canne(-19,524,41,271,143,-15,37,1)
  canne(11,696,41,544,69,400,21,0)
  panache(91,86,[[-132,5,-12,16,['17775c','1c8654','5eac44']],[-136,90,-18,18,mousse],[-81,108,-16,19,or],[17,79,-8,11,or]])
  panache(121,-4,[[-68,48,-12,16,mousse],[96,39,-6,16,or],[-63,46,22,12,['107c59','146a54']]])
  panache(221,68,[[99,-45,-6,10,mousse],[98,23,-25,13,jade],[83,12,-8,12,jade]])
  panache(319,18,[[194,24,-27,15,or],[147,56,-27,16,or],[86,88,-16,16,or],[7,88,10,13,mousse],[-94,48,-11,11,mousse]])
  panache(234,119,[[69,-16,-7,10,mousse],[123,32,-14,15,or],[77,74,-9,12,or],[92,47,-7,8,mousse],[-34,21,-4,8,mousse]])
  panache(55,388,[[80,31,-12,14,jade],[52,66,1,13,jade],[-50,60,-10,15,jade]])
  forme('M0 488L81 454L53 615H0Z',v(488,611,'00326400','01244b','14366a'),.88)
}
function droite(){
  forme('M1457 655Q1499 573 1546 611Q1585 624 1597 648Q1620 649 1607 666Q1553 692 1457 655Z',v(601,668,'78ac1a','036049'))
  canne(1584,667,1614,569,1638,463,13,0)
  canne(1543,678,1578,540,1547,495,15,2)
  canne(1560,675,1599,556,1599,422,15,2)
  panache(1597,422,[[-105,8,-17,13,or],[-94,42,-25,16,or],[-30,55,-3,11,mousse],[23,47,-8,8,or],[42,29,-10,10,mousse]])
  panache(1507,457,[[-74,11,-8,6,or],[-65,39,-10,8,or],[54,41,-13,10,mousse]])
  panache(1550,493,[[-48,22,-7,8,or],[-25,12,-3,4,mousse],[-27,48,-3,9,or],[21,31,-5,5,mousse]])
  panache(1638,464,[[67,4,-13,8,or],[44,41,-8,11,or],[-25,40,-2,7,or]])
  panache(1600,555,[[70,4,-12,10,or],[54,41,-12,9,or]])
}
module.exports={gauche,droite}
