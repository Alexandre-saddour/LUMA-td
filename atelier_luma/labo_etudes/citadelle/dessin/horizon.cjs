const d=require('./basalte.cjs')
const {poser,masque,ovale,forme,ligne,v,h,lumiere,hasard,serie,gradient,table,lame,colonne}=d
const banc=require('../../nuages.cjs')
const cielRose=['ff575d','ca235d','601455'],cielBleu=['c82b6c','75175e','412060']
function nuages(x,y,w,b=42,n=8){
  banc(x,y,w,b,n,cielRose,x+y)
  banc(x-5,y+b*.51,w+10,b*.89,n,cielBleu,x*3+y)
}
function ciel(x,y,r,or=0){
  const alea=hasard(x*15)
  forme('M0 0H855V481H0Z',v(0,480,'121456',[.1,'2b145e'],[.25,'fa3965'],[.58,'f04059'],'5f1959'))
  for(let i=0;i<78;i++)ovale(855*alea(),117*alea(),.5+alea(),.88,'ffe8a6',.81)
  for(let i=0;i<47;i++)poser(x,y,1,()=>{
    const w=2+5*alea()
    forme([[-w,-r*.87],[w,-r*.88],[0,-r*(1.3+alea()*.65)]],v(-r*1.71,-r,'ff304200','ff5a14'),.37)
  },1,Math.PI*2*i/47)
  lumiere(x,y,r*2.7,r*2.2,'ff4510',.8,.31)
  lumiere(x,y,r*1.33,r*1.33,'ff3b0f',1,.73)
  lumiere(x,y,r*1.16,r*1.16,'ffcc3b',1,.83)
  ovale(x,y,r,r,'ffe16a')
  ovale(x,y,r-3,r-3,v(y-r,y+r,'120f34','250d32','490e47','fc5248'))
  for(let i=0;i<10;i++){
    const z=91+45*i,u=alea()*80
    const couleurs=i%2?cielBleu:cielRose
    const pas=27+i
    for(let j=-1;j<36;j++){
      const a=j*pas-u,m=alea()*16
      const t=z-(Math.cos(a*.015+.8*i)*18)+m+Math.exp(-((a-x)**2)/10500)*(i===0?48:i===1?25:0)
      const g=v(t-32,t+35,...couleurs)
      ovale(a,t,24+alea()*22,23+alea()*17,g)
      ovale(a+17,t+10,25,24,v(t-14,t+28,couleurs[0],couleurs[1],couleurs[2]),.76)
    }
    if(i===1||i===3||i===6){
      for(let j=0;j<7;j++){
        const a=alea()*866
        if(Math.abs(x-a)<96)continue
        poser(a,z+39*alea(),.69+.66*alea(),()=>{
          for(let k=-2;k<=2;k++){
            const t=42-13*Math.abs(k)+alea()*16
            forme([[k*12-18,8],[k*13-6,-t],[k*13+3,-t-2],[k*13+17,10]],v(-t,13,'251452','6d1858','aa215400'),.81)
            forme([[k*12,6],[k*13-2,-t],[k*13+3,-t-2],[k*13+18,10]],v(-t,13,'241449','58125900'),.76)
          }
        })
      }
    }
  }
  for(let i=0;i<34;i++){
    const u=alea()*855,z=95+alea()*111
    if(Math.abs(x-u)<105)continue
    for(let j=0;j<3;j++){
      const a=u+16*j,b=z-(j===1?27:16)-alea()*14
      forme([[a-13,z],[a-4,b],[a+5,b-3],[a+11,z]],v(b,z,'231148','97175800'),.7)
    }
  }
  if(or)lumiere(x,y+128,316,189,'ff8831',or,.19)
  for(let i=0;i<2;i++)poser(x+(x>411?-1:1)*(91+i*33),y+alea()*23,.85-i*.19,()=>forme('M-12 0Q-10 -4 -2 0L-1 -3L1 -1L2 0Q10 -4 12 -1Q6 -1 4 3Q0 1 -1 5Q-4 0 -12 0','220b3a'))
}
function drapeau(x,y,k=1,lune=false){
  poser(x,y,k,()=>{
    ligne('M0 4V-46','341844',4)
    ligne('M1 4V-46','ff8a73',1)
    ovale(0,-46,3.8,3,v(-48,-43,'ffe341','861632'))
    forme('M3 -43C26 -32 47 -52 63 -29L47 -30Q59 -26 64 -18C39 -9 36 -20 3 -12Z',h(0,61,'aa0538','fc1546','fe3044'))
    if(lune){ovale(30,-29,10,10,'ffcc36');ovale(35,-32,9,9,'fa1f46')}
  })
}
function tour(x,y,w,b,porte=false){
  poser(x,y,w/80,()=>{
    forme('M-45 0L-38 -91H38L46 0Z',h(-46,46,'191036','452463','17143e'))
    forme('M-43 -67L-45 -84H45L42 -78V-67Z','1a0d38')
    for(let i=0;i<5;i++){
      poser((i-2)*18,-82,1,()=>{
        forme('M-8 0V-18L7 -17L9 1',h(-9,8,'5b347d','2b184d'))
        ligne('M-8 -14L-8 -18L7 -17L8 -13','ff9878',1.45)
      })
    }
    forme('M-45 -87Q0 -92 45 -87L44 -78Q2 -82 -45 -78Z',v(-90,-78,'49275e','21113c'))
    ligne('M-45 -87Q0 -92 45 -87','c65080',1.38)
    if(porte){
      for(let k of [-1,1])poser(0,0,k,()=>{
        forme('M5 -57L26 -68Q27 -49 5 -57','ffe431')
        lumiere(17,-61,24,17,'ff8c06',.69)
        ligne('M43 -93Q56 -99 45 -115Q27 -99 39 -92','ff971d',1.62)
        forme('M39 -92Q29 -97 45 -115Q40 -100 46 -92','170b31')
      })
      for(let [r,c] of [[35,'2e103c'],[32,'6c2862'],[27,'1c0c27'],[23,null]]){
        forme(`M${-r} 0V-24a${r} ${r*.87} 0 0 1 ${r*2} 0V0Z`,c||v(-44,0,'81062e','fb2730','ffda15'))
      }
      for(let i=-3;i<=3;i++)ligne([[i*6,-37],[i*6,-4]],'27072b',1.91)
      lumiere(0,-3,58,43,'ff5f0e',.51)
    }else{
      for(let j=-1;j<2;j++)poser(j*22,-47,1,()=>{
        forme('M-7 0V-7Q0 -24 7 -7V0Z',v(-19,0,'f63115','ffdf28'))
        ligne('M-7 -6H7M0 -15V0','a61019',.9)
        lumiere(0,-7,15,20,'ff8f00',.37)
      })
    }
  },b/100)
}
function fort(x,y,k=1,chute=0){
  poser(x,y,k,()=>{
    if(!chute){
      for(let i=-3;i<=3;i++)colonne(i*43,5,55,92+9*Math.abs(i),-27)
      for(let i=-5;i<=5;i++)ovale(37*i,105+11*Math.cos(i),56,34,v(62,146,'ff4e58','bc275a','92185300'))
    }
    table([[-159,0],[-126,-19],[123,-19],[167,0],[114,13],[71,18,,,44],[42,10],[-44,16],[-116,11]],83,-26)
    forme('M-130 -52H130V1H-130Z',v(-52,3,'4c256d','191135'))
    for(let a of [-1,1]){
      tour(65*a,0,45,54)
      tour(109*a,0,46,74)
      drapeau(109*a,-73,.86)
    }
    tour(0,0,83,98,true);drapeau(0,-97)
    lumiere(0,-2,90,25,'ff5a3f',.68)
    if(chute)lame(71,18,chute,15)
  })
}
function merlon(x,y,k=1){
  poser(x,y,k,()=>{
    forme('M-11 0L-9 -24H12L10 0Z',h(-12,10,'6d295e','2f154f','2a1447'))
    forme('M-9 -24L-1 -28L15 -26L12 -21L-9 -20',v(-28,-20,'ff957d','a64483'))
    forme('M-9 -21L13 -21L10 -1L-10 -2Z',h(-9,12,'6a357f','3a1b50'))
    ligne('M-9 -1V-21L11 -21','ea6383',.96,.6)
  })
}
function rempart(pts,b=65,pas=46,k=.79){
  for(let i=1;i<pts.length;i++){
    const [x,y]=pts[i-1],[u,z]=pts[i]
    forme([[x,y-4],[u,z-4],[u+2,z+b],[x-3,y+b]],h(x,u,'1c0d34','3e205d','24123b'))
    ligne([[x,y],[u,z]],'331745',11)
    ligne([[x,y-6],[u,z-6]],'b54e82',4)
    ligne([[x,y-8],[u,z-8]],'ffa06d',1.4)
    const n=Math.max(1,Math.round((u-x)/pas))
    for(let j=0;j<n;j++)merlon(x+(u-x)*j/n,y+(z-y)*j/n,k)
  }
  merlon(...pts.at(-1),k)
}
module.exports={...d,nuages,ciel,fort,tour,drapeau,rempart,merlon}
