const d=require('./paysage.cjs')
const {poser,masque,ovale,forme,ligne,v,h,lumiere,hasard,serie,gradient}=d
function ombre(x,y,w,b=6){ovale(x+3,y,w,b,'062843',.32)}
function roche(x,y,k=1,mousse=true){
  const seed=hasard(Math.abs(1829*x+89*y))
  poser(x,y,k,()=>{
    ombre(0,0,29)
    const s=`M-26 0Q-25 -14 ${-12+8*seed()} ${-15-6*seed()}Q${17+5*seed()} ${-28+6*seed()} 26 0Q3 5 -26 0`
    forme(s,v(-23,2,'a89bb4','465d84','18375b'))
    masque(s,()=>{
      forme('M-25 2L-15 -13L2 -22L16 -22L7 -17L-8 -13L-18 2','ffc99e',.43)
      forme('M-6 3L4 -11L17 -16L24 -5L18 3','0b2643',.48)
      if(mousse)forme('M-26 -6Q-19 -15 -10 -12T8 -14Q22 -7 27 -8V-30H-29Z',v(-23,-8,'ffe036','a8be1a','46801e'))
    })
  },k*(.79+.41*seed()))
}
// Une bande de roche peut couper le cadre. Ses blocs portent leur
// propre gazon et prolongent leur flanc sous le dernier plan visible.
function lisiere(points,nuit=false){
  const r=hasard(Math.abs(points[0][0]+12*points[0][1]))
  forme([...points,[points.at(-1)[0],532],[points[0][0],532]],v(335,510,'215060','0d2b46','151a47'))
  for(let i=1;i<points.length;i++){
    const [x,y]=points[i-1],[X,Y]=points[i],n=Math.max(1,Math.round((X-x)/44))
    for(let j=0;j<n;j++){
      const u=x+(X-x)*j/n,z=y+(Y-y)*j/n
      const w=17+r()*20,b=r()*13,dx=(423-u)*.13,t=u+w
      forme([[u-w,z+2],[u,z+b],[t,z-2],[t+dx-9,537],[u+dx-w,537]],h(u-w,t,'0d1d39','205367','102d43'))
      forme([[u,z+b],[t,z-2],[t+dx-9,537],[u+dx-10,537]],v(z,z+89,'091732','1b2b50'),.59)
      forme([[u-w,z+3],[u-11,z-8],[u+9,z-14],[t,z-1],[u+13,z+b-4],[u,z+b]],v(z-14,z+9,nuit?'a987a6':'ffcc51','42726c','19384b'))
      if(r()>.46)touffe(u-8,z-5,.76+r()*.54,nuit?'346844':'bac80e')
      if(i%2&&r()<.32)liane(u,z,.74+r()*.56)
    }
  }
}
function touffe(x,y,k=1,c='a7c718'){
  poser(x,y,k,()=>{
    ombre(0,1,25)
    for(let i=0;i<7;i++){
      const n=(i-3),a=n*7
      ovale(a,-6+Math.abs(n)*2.1,10,7+(i%2)*2,v(-17,5,c,'387829','144e3b'))
    }
    ovale(0,3,21,5,'074634',.48)
  })
}
function herbes(x,y,k=1,or=false){
  poser(x,y,k,()=>{
    ombre(0,0,31)
    for(let i=-3;i<=3;i++){
      const a=i/3,t=45-12*Math.abs(a)+5*Math.cos(i*4)
      poser(a*3,0,i<0?-1:1,()=>{
        forme('M0 0Q-4 -41 18 -44Q4 -38 0 0',v(-42,0,...(or?['ffe184','ef7e3e','6b5020']:['ffe140','9ec113','16552e'])))
        if(or)for(let j=0;j<7;j++){
          forme([[3+j*.48,-22-j*3],[11+j*.7,-29-j*3],[4+j*.44,-25-j*3]],'ffda8b')
        }
      },t/43,.93*a)
    }
  })
}
const fleurs={rose:['ffdec0','ff78a1','d32463'],creme:['fffce7','ffe78d','ffa058'],fuchsia:['ff8cbb','fc436e','ce175a'],bleu:['abe5ff','737bff','3841be'],lilas:['ffabe9','d968c2','8b4db8'],rouge:['ff8272','fa273d','cb1735']}
function fleur(x,y,k=1,c='rose'){
  poser(x,y,k,()=>{
    const [a,b,z]=fleurs[c]
    for(let i=0;i<5;i++)poser(0,0,1,()=>ovale(0,-4,4,4.6,v(-9,0,a,b,z)),1,1.2566*i)
    ovale(0,0,2.38,2.36,'ffe380')
  },.87*k)
}
function bouquet(x,y,k=1,c='rose'){
  const r=hasard(315*x+y)
  poser(x,y,k,()=>{
    touffe(0,0,.93,'518425')
    for(let j=0;j<7;j++)poser((j-3)*6,4,.86,()=>forme('M0 0Q-16 -14 -1 -27Q13 -16 0 0',v(-27,1,'518638','0e482e')),1,(j-3)/2)
    for(let i=0;i<9;i++)fleur((i%3-1)*15+8*(r()-.47),-18+Math.floor(i/3)*6+6*Math.cos(i*3),.63+.56*r(),c)
  })
}
function liane(x,y,k=1){
  poser(x,y,k,()=>{
    for(let i=0;i<6;i++)poser(0,6*i,i%2?1:-1,()=>ovale(5,5,7,4,v(-3,9,'eff244','47990e')),1,.83)
  })
}
function feuille(x,y,k,a,or=false){
  poser(x,y,k,()=>{
    if(or){
      forme('M0 0Q-9 -16 -22 -18Q-24 -25 -15 -25Q-12 -32 -2 -29Q3 -33 10 -28Q23 -29 20 -19Q6 -16 0 0',v(-30,0,'ffdf42','ffae0c','de6a08'))
      for(let i=-2;i<=2;i++)ligne([[0,0],[i*8,-29+Math.abs(i)*3]],'ffed69',1,.6)
    }else{
      for(let i=-3;i<=3;i++)poser(0,0,1,()=>forme('M0 0Q-7 -7 0 -21Q8 -8 0 0',v(-20,0,'ff932c','ff3540','ca133c')),1-Math.abs(i)*.1,i*.61)
    }
  },Math.abs(k),a)
}
function pin(x,y,k=1,type='pin'){
  poser(x,y,k,()=>{
    const petit=type==='pin',or=type==='or',er=type==='erable'
    ombre(0,0,36)
    const bois=v(-6,-94,'602858','38142d','712945','191538')
    forme('M-28 0C-17 -41 37 -33 8 -44C-31 -69 12 -87 13 -92C5 -57 -10 -67 24 -53C54 -33 10 -34 10 -22Q8 -4 26 0Q-10 -3 -28 0',bois)
    ligne('M-12 -3C-6 -23 39 -33 19 -46Q-12 -59 5 -69','ed7560',3,.44)
    const r=hasard(34)
    for(const [u,z,w] of [[-45,-37,1],[58,-52,.88],[3,-78,1],[54,-84,.66],[-23,-63,.85]]){
      const debut=u<0?-2:16
      const branche=`M${debut} -40Q${u} ${z+28} ${u} ${z}m0 12q-21 -4 -19 -15m19 15q18 1 24 -13`
      ligne(branche,bois,5.6)
      ligne(branche,'ff785b',.84,.53)
      poser(u,z,w,()=>{
        for(let i=0;i<12;i++){
          const a=(i%5-2),t=a*15+5*r(),b=10+Math.abs(a)*5
          if(or||er)feuille(t,6-4*Math.floor(i/5),.82+.39*r(),a*.59,or)
          else{
            const yy=-21+b*.8+8*Math.floor(i/5)-r()*7
            ovale(t,yy,17,petit?9:13,v(yy-11,yy+9,...(petit?['ffdf39','7caa0b','195931','073b34']:['ffd6bc','ff7096','ae316b'])))
            if(!petit&&i%2)fleur(t,yy,.74,'rose')
          }
        }
      })
    }
  },Math.abs(k)*(type==='pin'?1:1.04))
}
function lotus(x,y,k=1,f=true){
  poser(x,y,k,()=>{
    ombre(0,1,24)
    forme('M0 1L12 9C-24 16 -45 -8 -4 -10C24 -13 35 6 16 8Z',v(-9,12,'f1ed3e','99bc18','5a8e18'))
    if(f){
      for(let j=-2;j<=2;j++)poser(0,-2,1,()=>forme('M0 0Q-12 -13 0 -27Q13 -13 0 0',v(-27,0,'fffccc','ff9c9b','f2517b')),1,j*.58)
      ovale(0,-13,7,4,'ffba27')
      forme('M-19 -11Q-6 -14 0 -6Q10 -15 20 -12Q6 10 -19 -11','ffbaa8')
    }
  })
}
function bambou(x,y,k=1){
  poser(x,y,k,()=>{
    for(let i=-2;i<=2;i++){
      const z=111+i*13
      poser(i*8,0,1,()=>{
        forme([[-4,0],[4,0],[1,-z],[-2,-z]],h(-3,4,'025734','55b829','17824a'))
        for(let j=25;j<z;j+=30)ovale(0,-j,5,1.3,'aed735')
        poser(0,-z,1,()=>{
          for(let a=-2;a<=2;a++)poser(0,0,a<0?-1:1,()=>forme('M0 0Q-32 -6 -54 25Q-30 6 0 0',h(0,-50,'248739','e0d922')),1,a*.54)
        })
      },1,i*.19+.22)
    }
  })
}
module.exports={...d,lisiere,ombre,roche,herbes,touffe,fleur,bouquet,liane,feuille,pin,lotus,bambou}
