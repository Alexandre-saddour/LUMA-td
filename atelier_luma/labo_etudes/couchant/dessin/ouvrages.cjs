const d=require('./flore.cjs')
const {poser,masque,ovale,forme,ligne,v,h,lumiere,hasard,serie,gradient,ombre}=d
function pont(x,y,w,b,rouge=false,devant=false){
  const courbe=a=>`M${x-w} ${y+a}Q${x} ${y+a-2*b} ${x+w} ${y+a}`
  const p=rouge?'b41440':'ec8753'
  if(!devant){
    forme(courbe(-7)+`v46Q${x+w-6} ${y-b+9} ${x} ${y-b+19}Q${x-w+5} ${y-b+14} ${x-w} ${y+40}Z`,v(y-b,y+23,p,'671134','340d36'))
    ligne(courbe(11),'ffad74',4)
    if(rouge){
      ligne(courbe(-28),'96153c',5)
      ligne(courbe(-30),'ff4b37',2)
      for(let j=-4;j<=4;j++)ligne([[x+w*j/5,y-b*(1-j*j/25)-28],[x+w*j/5,y-b*(1-j*j/25)]],p,2)
    }
    ligne(courbe(-10),'ffce93',4)
    for(let i=-3;i<=3;i++){
      const u=x+w*i/4,z=y-b*(1-i*i/16)
      ligne([[u,z+10],[u-3*i,z+19]],'a64632',1.22)
    }
  }else{
    ligne(courbe(8),p,3.8)
    ligne(courbe(6.5),'ffc186',2)
    for(let i=-1;i<=1;i+=2){
      poser(x+i*w,y,1,()=>{
        forme('M-5 -23H5V20H-5Z',h(-6,6,p,rouge?'fc2840':'ffc37d',p))
        for(let z of [-20,0])ovale(0,z,6,2,'ffd17e')
        ovale(0,-26,5,6,v(-31,-22,'fff7b2','ff9409'))
      })
    }
  }
}
function lanterne(x,y,k=1,n=1){
  poser(x,y,k,()=>{
    ombre(0,0,26)
    forme('M-18 0L-11 -24H11L18 0H6Q0 -9 -6 0Z',h(-15,16,'5b4b73','b48294','40365b'))
    for(let i=0;i<n;i++)poser(0,-21*i,1-i*.1,()=>{
      ovale(0,-19,21,5,'5d3e64')
      forme('M-15 -39H15V-19H-15Z',h(-15,15,'e57125','fff681','ff9427'))
      for(let a of [-13,-7,7,13])ligne([[a,-38],[a,-18]],'b05544',2.2)
      lumiere(0,-29,36,22,'ffc026',.76)
      forme('M-25 -36Q-12 -40 0 -49Q10 -42 25 -37Q21 -29 -25 -36',v(-49,-32,'cd94a8','67517f'))
      ligne('M-25 -36Q0 -31 25 -37','ffba90',1.7)
      ovale(0,-48,7,5,v(-53,-43,'ffd0ab','664974'))
    })
  })
}
function roue(){
  for(let i=0;i<12;i++){
    poser(0,0,1,()=>{
      forme('M-5 0L-3 -58H4L5 0',h(-5,5,'ae3837','742337','521635'))
      forme('M-6 -62H7V-53H-6Z',v(-62,-53,'ffd074','dc5340'))
    },1,Math.PI*i/6)
  }
  for(const [u,t] of [[-13,'491431'],[-7,'962436'],[0,'ff9449']]){
    const p=new d.Path2D()
    p.ellipse(u,0,54,54,0,0,Math.PI*2)
    ligne(p,t,7)
  }
  ovale(0,0,16,16,'8b2838')
  ovale(4,0,12,12,v(-10,14,'ffcc61','e14825'))
}
function carillon(){
  ligne('M0 -47V4','f99820',1)
  ovale(0,0,17,13,v(-12,10,'ffc66e92','ff8f35ed','ffe29ca0'))
  ligne('M-16 5C-29 -21 29 -21 16 5Q0 0 -16 5','fff3bb',1.7)
  ovale(-8,-5,2,3,'fff9d5')
  ligne('M0 5V19','fb4d17',1)
  forme('M-4 18H4Q3 45 -19 57L-32 48Q-9 42 -4 18',v(16,54,'fff9b8','ffd574'))
  for(let y of [6,14])ovale(0,y,2,2,'ffc031')
}
function papier(){
  lumiere(0,0,34,32,'ffb841',.52)
  forme('M-11 13L-14 -11C-14 -22 14 -22 14 -11L11 13Q0 20 -11 13',v(-18,17,'ff6146','ffa033','ffe193'))
  ovale(0,13,9,3,'fff7b0')
}
function torii(x,y,k){
  poser(x,y,k,()=>{
    for(let a of [-1,1])poser(a*44,0,a,()=>{
      ombre(0,0,25)
      forme('M-8 0L-12 -94H3L8 0',h(-9,6,'ff6c30','c32038','9f1237'))
      forme('M-12 0V-16H11L12 0',v(-14,0,'392043','101e45'))
      ovale(0,-1,18,3,'314770')
    })
    forme('M-67 -78H67V-67H-67ZM-77 -103H77L68 -90H-67Z',v(-109,-68,'fc5c26','970d31','eb4833'))
    forme('M-85 -116Q0 -100 84 -126L78 -104Q0 -89 -79 -102Z',v(-119,-99,'625681','0f1438'))
    ligne('M-85 -116Q0 -100 84 -126','ffc568',1.55)
    ligne('M-49 -76Q0 -27 50 -76','ebb127',4)
    for(let j=-1;j<2;j++)forme([[j*21,-58],[j*21-5,-42],[j*21+4,-42]],'ffd152')
  })
}
function grue(x,y){
  poser(x,y,1,()=>{
    for(let a of [-4,3])ligne([[a,-47],[a+2,-28],[a-3,0],[a-11,1]],'132644',1.7)
    ovale(2,-48,22,12,'fef0e1')
    forme('M-3 -53Q23 -63 33 -28L15 -40L20 -31Z',h(-4,28,'fee4cf','284178','031739'))
    ligne('M-5 -53C-28 -65 -13 -25 -36 -39Q-44 -46 -50 -35','fff4e2',6)
    ovale(-47,-39,3,2,'ec3438')
    ovale(-46,-38,1,1,'09173a')
    forme('M-52 -38L-58 -9L-49 -34','ff8d11')
  })
}
module.exports={...d,pont,roue,lanterne,carillon,papier,torii,grue}
