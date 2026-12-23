const {poser,forme,groupe,ligne,ovale,lumiere,v,h,gradient,masque}=require('./sous_bois.cjs')
function bassin(x,y,k=1){
  poser(x,y,k,()=>{
    ovale(0,0,81,16,'025cb0')
    ovale(-3,0,74,14,'013787')
    ovale(5,-3,58,8,'028ed1')
    lumiere(0,-6,57,38,'09e9ed',.5)
  })
}
function chute(x,y,pied,w,dx=52){
  // La crête part de la rive en amont et s'incurve devant la paroi.
  const g=x-w*.5,d=x+w*.5
  const nappe=`M${g} ${pied}V${y}Q${g} ${y-34} ${g+dx} ${y-34}H${d+dx}Q${d} ${y-27} ${d} ${y}V${pied}Z`
  lumiere(x,pied-23,1.3*w,104,'03ddec',.25)
  forme(nappe,h(g,d,'03b2de','00dcfa','5bf6ff','00d6ee','0bdcff'))
  masque(nappe,()=>{
    forme(nappe,v(y-36,y+10,'0059ae','00dcf6','80f7ff','05d8f700'))
    for(let i=0;i<4;i++){
      const a=g+w*[.09,.45,.61,.96][i]
      const b=g+w*[.15,.59,.65,1.05][i]
      forme(`M${a} ${pied}V${y}Q${a} ${y-28} ${a+dx} ${y-34}H${b+dx}Q${b} ${y-23} ${b} ${y+1}V${pied}`,v(y-33,pied,'49ddff','ffffff',[.41,'b8fdff'],'35ffff'),.81)
    }
  })
}
function reflet(x,y,k=1){
  poser(x,y,k,()=>{
    lumiere(0,0,56,35,'ffe745',.18)
    forme('M-42 -23C13 -23 20 -15 22 -6L12 -7L23 -4L18 -2L27 0L17 2L22 4C18 14 -11 20 -45 15L-17 19Q6 25 26 19L16 17Q44 10 43 2L31 1L41 -1L35 -4L43 -5L33 -10L40 -10L30 -13L33 -15Q19 -25 -42 -23',v(-26,22,'fff094','ffd043','ffe16c'))
  })
}
function feuille(x,y,w,b,a=.1){
  poser(x,y,1,()=>{
    const rapport=b/w
    b=w
    groupe(c=>{
    c.scale(1,rapport)
    c.rotate(a)
    const s=`M0 0 L${w*.928} ${-.37*b}A${w} ${b} 0 1 0 ${w*.94} ${b*.34}Z`
    poser(5*Math.sin(a)/rapport,5*Math.cos(a)/rapport,1,()=>forme(s,'006868'))
    forme(s,gradient(-w,1,w,-b,'108d64','6cda43','97ed4f'))
    masque(s,()=>{
      for(let j=0;j<3;j++){
        const point=t=>[w*.94*Math.cos(t),b*.9*Math.sin(t)]
        const start=j*2+.41
        forme([[0,0],...Array.from({length:10},(_,i)=>point(start+i*.105))],'00a770',.67)
      }
    })
    })
  })
}
function lotus(x,y,k=1){
  poser(x,y,k,()=>{
    lumiere(0,-16,48,37,'ffe233',.39)
    ovale(0,1,32,3,'ffea7e',.38)
    for(const a of [-1.08,-.64,0,.64,1.08]){
      poser(0,0,1,()=>forme('M0 0Q-25 -22 0 -42Q24 -21 0 0',v(-42,2,'ffffd5','ffde8e','fcae63')),.99+.04*Math.cos(2*a),a)
    }
    ovale(0,-13,14,9,'ffb607')
    for(const a of [-.89,.89,0]){
      poser(0,0,.68,()=>forme('M0 0Q-22 -22 0 -30Q24 -17 0 0',v(-28,0,'fffde1','ffeebe','ffb28b')),.6,a)
    }
  })
}
function roseaux(x,y,k=1){
  poser(x,y,k,()=>{
    for(const a of [-.62,-.13,.14,.53]){
      poser(0,0,1,()=>{
        if(Math.abs(a)>.4)forme('M0 0Q-8 -49 -25 -56Q1 -60 0 0',v(-56,0,'95e444','079669'))
        else {
          const u=a>0?-80:-64
          ligne([[0,0],[0,u]],v(u,0,'f0f037','009850'),3.2)
          lumiere(0,u,15,23,'ffe04c',.41)
          ovale(0,u,3.8,13,'ffcf09')
          ovale(-1,u-2,1.5,10,'fff499')
        }
      },1,a)
    }
  },Math.abs(k))
}
module.exports={bassin,chute,reflet,feuille,lotus,roseaux}
