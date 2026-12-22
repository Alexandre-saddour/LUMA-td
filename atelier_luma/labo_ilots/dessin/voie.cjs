const {forme,ligne,v,h,gradient,flou,lumiere,masque}=require('../../commun/pinceaux.cjs')
const emailler=require('../../commun/piste.cjs')

// Les deux sommets de la piste définissent le centre des viaducs.
// Les raccords aux deux accès et le rayon du U se règlent indépendamment.
function geometrie({ponts:[a,b],haut:y,bas:z}){
  const u=a-135,g=a+141,d=b-145,w=b+132,t=y+53
  const arriere=`M217 442H${u-62}
    C${u-37} 442 ${u-27} 429 ${u-27} 412 V${t}
    C${u-27} ${y+10} ${u+22} ${y-22} ${a-69} ${y-22}
    H${a+68} C${g-18} ${y-22} ${g+27} ${y+10} ${g+27} ${t}
    V${z-56} C${g+27} ${z-32} ${g+40} ${z-22} ${g+65} ${z-22}
    H${d-65} C${d-40} ${z-22} ${d-27} ${z-32} ${d-27} ${z-56} V${t}
    C${d-27} ${y+10} ${d+18} ${y-22} ${b-68} ${y-22}
    H${b+70} C${w-21} ${y-22} ${w+27} ${y+10} ${w+27} ${t} V412
    C${w+27} 433 ${w+39} 442 ${w+60} 442 H1422`
  const avant=`M1422 488H${w+60}
    C${w+10} 488 ${w-27} 455 ${w-27} 412 V${t}
    C${w-27} ${y+35} ${w-38} ${y+22} ${b+70} ${y+22}
    H${b-68} C${d+39} ${y+22} ${d+27} ${y+35} ${d+27} ${t}
    V${z-56} C${d+27} ${z-9} ${d-13} ${z+22} ${d-65} ${z+22}
    H${g+65} C${g+13} ${z+22} ${g-27} ${z-9} ${g-27} ${z-56}
    V${t} C${g-27} ${y+35} ${g-39} ${y+22} ${a+68} ${y+22}
    H${a-69} C${u+39} ${y+22} ${u+27} ${y+35} ${u+27} ${t} V412
    C${u+27} 456 ${u-12} 488 ${u-62} 488 H217`
  const trace=arriere+'C1458 442 1457 488 1422 488'+avant.slice(avant.indexOf('H'))+'Z'
  const fleches=[[312,465,0],[u,405,-90],[g,408,90],[807,z,0],[d-23,z-10,-37],
    [d,454,-90],[d+11,y+25,-49],[w,y+49,90],[w+47,464,12]]
  const marques=[]
  function remplir(x,y,X,Y,pas=24){
    const n=Math.max(1,Math.round(Math.hypot(X-x,Y-y)/pas))
    for(let i=1;i<n;i++)marques.push([x+(X-x)*i/n,y+(Y-y)*i/n,Math.atan2(Y-y,X-x)*180/Math.PI])
  }
  remplir(312,465,u-38,465,22)
  marques.push([u-30,458,-21],[u-9,442,-56],[u-1,424,-82])
  remplir(u,405,u,t-7,20)
  for(const [x,X] of [[u,g],[d,w]]){
    marques.push([x+1,t-5,-82],[x+10,y+25,-55],[x+29,y+9,-25],
      [X-27,y+9,26],[X-10,y+25,57],[X-1,t-5,83])
    remplir(x+28,y,X-28,y,24)
  }
  remplir(g,t-5,g,408,22); remplir(g,408,g,z-48,26)
  marques.push([g+6,z-33,62],[g+23,z-13,32],[g+46,z-2,7])
  remplir(g+46,z,807,z,25);remplir(807,z,d-23,z,24)
  remplir(d,z-9,d,454,26);remplir(d,454,d,t-6)
  remplir(w,t-5,w,430,23)
  marques.push([w+4,431,72],[w+19,453,41])
  remplir(w+47,465,1405,465)
  return {trace,arriere,avant,fleches,marques:marques.filter(([x,y])=>fleches.every(([X,Y])=>Math.hypot(X-x,Y-y)>16))}
}
function piste(plan){
  const {trace,arriere,avant,fleches,marques}=geometrie(plan)
  const {ponts:[a,b],haut:y,bas:z}=plan
  flou(5,()=>ligne(trace,'0b0a2b',18,.76))
  ligne(trace,v(y-22,z+20,'25153b','261740','372250','4e2344'),12,.87)
  ligne(trace,v(y-22,z+20,'221139','1b0e2f','1e0e29'),7,.82)
  emailler(trace,marques,fleches,()=>{
    forme(trace,v(y-15,z+12,'ff805f','ff8c63','ff805e','ff9368'),.78)
    for(const x of [a,b]){
      lumiere(x,y,145,60,'ff865f',.68)
      lumiere(x+125,377,88,102,'ff795b',.65)
      lumiere(x-117,430,94,105,'fc5c48',.42)
    }
    lumiere(804,z,163,43,'ffa261',.6)
    ligne(trace,'ff5737',7,.51)
  },()=>{
    // La piste est encaissée. Le côté des talus teinte l’émail.
    flou(7,()=>ligne(trace,'822046',12,.46))
    ligne(trace,'cd4137',2,.74)
    ligne(avant,'ffb06a',.91,.73)
    ligne(arriere,'d45945',1.17,.71)
    forme(trace,v(y-22,z+20,'ff8c63','ff8356','ff8758'),.09)
    forme(trace,v(y,490,'ee4c2500','ffbd5b','fe682400'),.08)
  },()=>{
    lumiere(257,462,92,42,'a1163e',.44)
    lumiere(1410,465,85,42,'ba2744',.43)
    for(const x of [a,b]){
      ligne([[x-61,y],[x+62,y]],h(x-62,x+62,'ffd38f00','ffd690','ffdb83','ffbd7000'),1,.98)
      flou(4,()=>ligne([[x-72,y-23],[x+72,y-23]],'8e1e3d',5,.58))
    }
    ligne([[825,z],[930,z]],h(753,930,'ffd99d00','ffe8ab','ffcf8500'),1.1,.9)
  })
}
module.exports={geometrie,piste}
