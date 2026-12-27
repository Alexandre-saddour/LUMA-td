const d=require('../../dessin.cjs')
const {poser,masque,ovale,forme,ligne,v,h,lumiere,hasard,gradient}=d
const banc=require('../../nuages.cjs')
const rose=['ffb7a5','ff7798','be5a96'], mauve=['d26dab','754e99','343b89']
function ciel(x,y,k=27,brume=false){
  const r=hasard(34)
  forme('M0 0H855V481H0Z',v(0,480,'071d7b',[.135,brume?'ce6f9e':'fa607f'],[.222,'ff9c6e'],[.4,'794996'],[.8,'ffb284'],'ffa5b4'))
  for(let i=0;i<98;i++){
    const u=r()*854,t=r()*50
    poser(u,t,.5+r()*.96,()=>forme('M0 -1.5L1.3 0L0 1.5L-1.3 0Z','ffffff'))
  }
  lumiere(x,y,201,109,'ff985b',.92)
  lumiere(x,y,79,71,'fff292',.61)
  ovale(x,y,k,k,v(y-k,y+k,'ffe697','ffb95d'))
  for(let i=0;i<15;i++){
    const u=855*r(),z=19+65*r()
    ovale(u,z,18+r()*53,2.4,z>61?'ff9a76':'ff7897',.88)
    ovale(u-10,z-2,20,4.2,z>61?'ff9a76':'ff7897',.85)
  }
  for(let i=0;i<4;i++){
    const s=[]
    for(let u=-4;u<=862;u+=6)s.push([u,84+i*17+Math.max(0,y-76)*Math.exp(-((u-x)**2)/9700)+10*Math.sin(u*.032+i)+6*Math.cos(u*.049-i)+9*Math.sin((u-x)/118+1)])
    forme([...s,[864,481],[-4,481]],v(62,183,...(i%2?['294799','073466']:['514993','183576'])),.36+i*.2)
  }
  lumiere(x,y,85,58,'ff9926',.37)
  if(brume)for(let i=0;i<4;i++)banc(-55,110+i*34,960,20+i*3,16,['fb94c2','8c77ac','293f78'],i)
}
function nuages(y=442,c=rose){
  banc(-42,y+37,982,42,19,c)
  for(const x of [-85,739]){
    banc(x,y-10,222,48,4,c,3+x)
    banc(x-7,y+16,248,42,5,mauve)
  }
  banc(-50,y+40,961,43,17,rose,93)
  banc(-50,y+63,958,50,16,mauve)
}
function eau(y=123,p=[]){
  forme([[0,y],[855,y],[855,481],[0,481]],v(y,438,'33527e','025776','078f8e','024663','00beb9'))
  const r=hasard(94)
  for(let i=0;i<420;i++){
    const u=r()*855,z=y+r()*(472-y)
    ovale(u,z,r()*42,.7+r()*2,r()>.5?'86d9cc':'0a3267',.102)
  }
  for(const [x,a,b,k=1,t='ffcf64'] of p){
    lumiere(x,(a+b)/2,66*k,(b-a)*.85,t,.36)
    for(let z=a;z<b;z+=4+r()*5){
      const u=x+(r()-.5)*16*k
      ovale(u,z,(6+r()*21)*k,1.3,t,.4+r()*.42)
      ovale(u+4,z,9*k,1.84,t,.95)
    }
  }
}
// La même courbe ferme la pelouse et le sommet du pan rocheux.
// Chaque berge peut avoir sa propre profondeur et sa propre fuite.
function jardin(s,x,y,prof=105,nuit=false){
  const face=prof>50?['033857','075572','202754']:['26235a','554573','172958']
  const pas=Math.max(2,Math.ceil(prof/1.6)),t=v(y-prof*.4,y+prof,...face)
  for(let i=pas;i>=1;i--){
    const u=1-i/pas*.17
    poser(x*(1-u),prof*i/pas,u,()=>forme(s,t),1)
  }
  const r=hasard(Math.abs(x+y))
  // Coupe des falaises en larges pans fuyants dans la direction du pied.
  const contour=new d.Path2D()
  for(let i=0;i<=pas;i++){
    const u=1-i/pas*.17
    contour.addPath(new d.Path2D(s),{a:u,b:0,c:0,d:1,e:x*(1-u),f:i*prof/pas})
  }
  masque(contour,()=>{
    for(let u=-6;u<875;){
      const w=14+r()*31,dx=(x-u)*.3
      forme([[u,0],[u+w,0],[u+w+dx,486],[u+dx,486]],h(u,u+w,...(r()>.44?['4c91c1','3c7797']:['040f46','090f3c'])),r()*.27+.05)
      u+=w
    }
    forme('M0 0H855V481H0Z',v(y-8,y+prof,'00152d84','0c285900','65468875'))
  })
  poser(0,9,1,()=>forme(s,v(90,385,...(nuit?['183e46','1f4b39']:['7ea91d','11553a']))))
  forme(s,v(90,405,...(nuit?['497738','25533c','54882b','254e36']:['cccf24','7bab1f','508816','96c927','528c25'])))
  masque(s,()=>{
    for(let i=0;i<200;i++){
      const u=r()*865,z=93+r()*338
      poser(u,z,r()*1.7+.26,()=>forme('M-51 9Q-14 -13 7 -6Q38 -10 54 -12Q11 2 -51 9',r()>.45?'184b32':'ffeb34',r()*.21),r()*1.1+.36)
    }
    ligne(s,gradient(x-116,145,x+63,350,...(nuit?['e39298','304d41','407732']:['fff14c','bac429','275835'])),4,.57)
  })
}
function talus(s){
  forme(s,v(154,270,'57456e','2a355d','594983'))
  ligne(s,'0d3647',1,.4)
  masque(s,()=>{
    for(let i=0;i<854;i+=21)forme([[i,140],[i+15,140],[i+45,360],[i+29,360]],'111643',.24)
  })
}
function chute(x,y,b,w){
  poser(x,y,w/60,()=>{
    forme('M-54 -8Q22 -11 29 11L30 62H-29V15Q-27 -3 -54 -8',v(0,62,'a4fff8','03b6bc','018796','62ebed'))
    for(let i=-27;i<32;i+=8){
      ligne(`M${i-21} -6Q${i} -4 ${i} 16V60`,i%3?'98fff5':'016682',2,.76)
    }
    for(let i=-26;i<35;i+=7)ovale(i,61+Math.sin(i)*2,6,6,'e2ffff',.79)
  },(b-y)/62)
}
module.exports={...d,banc,rose,mauve,ciel,nuages,eau,jardin,talus,chute}
