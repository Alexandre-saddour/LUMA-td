const {groupe,forme,ligne,v,h,gradient,flou,lumiere,masque,patine}=require('./pinceaux.cjs')

// Les coordonnées de chaque ouvrage suivent le centre de sa ligne droite.
// La voûte et les tours vont sous la piste, les parapets viennent par-dessus.
function symetrie(fn){
  for(const cote of [-1,1])groupe(c=>{c.scale(cote,1);fn()})
}
function baie(){
  forme('M-9 12V-5Q-8 -15 0 -18Q9 -12 9 -5V12Z','150e33')
  const verre='M-6 10V-3Q-6 -11 0 -14Q6 -11 6 -3V10Z'
  flou(3.2,()=>forme(verre,'f11739'))
  forme(verre,v(-14,10,'ff6514','ffd612','ff8c09'))
  lumiere(0,0,20,27,'ff1c13',.71)
  ligne('M0 -13V10M-6 -5H6M-6 3H6','8b1632',1.8)
  ligne('M-3 -4V0M3 -3V0M-3 5V8M3 5V8','fff525',3.3)
  ligne('M-4 -8L-1 -12 2 -10','ffda13',2)
  ligne('M-9 12H9','b6335a',1.3)
}
function voute({x,y,appui}){
  const pied=appui-y
  if(!Number.isFinite(pied)||pied<134) throw Error('Appui trop haut pour cette voûte')
  groupe(c=>{
    c.translate(x,y)
    const arcade=`M-102 5H102L102 ${pied-38} 85 ${pied} 61 ${pied-8}V101C61 74 34 50 0 50C-34 50 -61 74 -61 101V${pied-8}L-83 ${pied} -102 ${pied-38}Z`
    const arc=`M-61 ${pied-9}V101C-61 74 -34 50 0 50S61 74 61 101V${pied-9}`
    forme(arcade,h(-102,102,'191343','36295f','25133f','372153','171538'))
    masque(arcade,()=>{
      lumiere(0,96,108,76,'c91934',.69)
      for(let j=0;j<7;j++){
        const w=30+j*16
        ligne([[-100,w],[100,w]],'100b28',1.25)
        for(let i=-3;i<4;i++)ligne([[i*32+j%2*16,w],[i*32+j%2*16,w+16]],'120d2f',1)
      }
      ligne(arc,'140d2d',31)
      ligne(arc,'752644',27)
      for(let j=0;j<14;j++){
        const p=(a,t)=>[-Math.cos(a*Math.PI/14)*(61+t),101-Math.sin(a*Math.PI/14)*(51+t)]
        const d=[p(j,0),p(j,13),p(j+1,13),p(j+1,0)]
        forme(d,gradient(...d[1],...d[0],j%3?'322054':'41235c','5a2353','b53045'))
        ligne([d[0],d[1]],'200d36',.99,.9)
        ligne([d[1],d[2]],'ba486e',.75)
      }
      forme('M-100 31H100V49H-100Z',v(31,49,'0e092c','0f0d3200'))
      patine(-100,30,101,132,22,.07)
    })
    flou(4,()=>ligne(arc,'ff3723',4.2,.82))
    ligne(arc,v(49,142,'c5356b','ec3a4b','ff672a'),1.4)
    lumiere(0,53,64,23,'ae1743',.31)
    ligne(arc,v(48,121,'fd4950','ea2e45','ff8832'),.98,.91)
    symetrie(()=>{
      const tour=`M61 22H93L93 ${pied-10} 73 ${pied+2} 61 ${pied-7}Z`
      forme(tour,h(61,94,'29144d','433477','31317d','13134a'))
      masque(tour,()=>{
        lumiere(60,pied-28,34,61,'e7243a',.91)
        for(let j=34;j<pied;j+=17){
          ligne([[60,j],[94,j]],'100e35',.9,.65)
          ligne([[j%2?70:83,j],[j%2?70:83,j+17]],'150e3d',.87,.55)
        }
        forme('M61 27H93V86H60Z',v(29,68,'0c0835','28215a00'),.92)
        forme(`M62 88L72 112 94 125 94 ${pied+5} 65 ${pied+5}Z`,'160d2b',.67)
      })
      ligne('M61 35V95','150c30',1.5)
      ligne([[61,91],[61,pied-7],[72,pied]],v(91,pied,'e83a3900','ff431f','ff9238'),1.6)
      // Le talus vient devant la pile et rejoint le pied fixe sur la rive.
      const talus=[[57,pied+4],[72,pied-2],[78,pied-9],[86,pied-17],[93,pied-32],[104,pied-23],[99,pied+8],[65,pied+8]]
      forme(talus,v(pied-32,pied+8,'24205a','252261','333171'))
      forme([[57,pied+4],[72,pied-3],[80,pied-12],[88,pied-16],[77,pied+6]],h(58,85,'ff6736','91204e','342768'))
      ligne(talus.slice(0,5),v(pied-22,pied+4,'8b367400','fb3152','ff7646'),1.5)
      groupe(c=>{c.translate(76,57);baie()})
    })
  })
}
function crenel(x,y,k){
  groupe(c=>{
    c.translate(x,y); c.scale(k,k)
    forme('M-6 2L-5 -6 5 -6 6 2 5 5 -5 5Z',v(-6,5,'5861a9','34356d','202154'))
    forme('M-6 -4L-4 -7 4 -7 6 -4 5 -3 -5 -3Z',v(-7,-3,'e6e1fa','7589d0'))
    ligne('M-4 -6H4','dae7ff',1.1)
    ligne('M5 -4L6 3','fa7594',.82)
  })
}
function balustre({x,y}){
  groupe(c=>{
    c.translate(x,y)
    // Muret lointain, jusqu'à la tangente des coudes.
    const couronne='M-162 9Q-130 -29 -86 -29H86Q130 -29 162 9'
    ligne(couronne,'160e31',15)
    ligne(couronne,v(-34,10,'52488c','20215d','171544'),11)
    ligne(couronne,h(-152,152,'8c83c9','d87a96','6a6fb8'),1.26)
    symetrie(()=>{
      for(const [u,w,a] of [[109,-33,.17],[125,-26,.4],[139,-19,.53],[152,-10,.74]]){
        groupe(c=>{c.translate(u,w); c.rotate(a);crenel(0,0,.76)})
      }
    })
    for(const loin of [true,false]){
      const z=loin?-29:28
      forme([[-88,z-5],[88,z-5],[89,z+7],[-89,z+7]],v(z-5,z+7,'60548e','2b265d','100d31'))
      ligne([[-86,z-4],[86,z-4]],'db82a0',1.24)
      ligne([[-86,z-1],[86,z-1]],'7167a7',1)
      for(let i=-2;i<=2;i++)crenel(i*19,z-5,.91)
      for(const d of [-1,1])groupe(c=>{
        c.translate(d*76,z)
        const tour='M-17 -12L-7 -12 -6 -5H6L7 -12H17L16 9 13 12H-14L-16 9Z'
        flou(2.1,()=>forme(tour,'13072e',.94))
        forme(tour,h(-17,17,'23204a','474186','2b2c69','181341'))
        forme(tour,v(-10,12,'98679c00','292a6200','181341'),.9)
        ligne('M-17 -11L-15 9 -12 11 13 11 16 8 17 -11',h(-16,16,'ff9c8d','553a81','eb7695'),1.04)
        ligne('M-15 -4H15','828bd4',.94)
        crenel(-11,-9,1.02);crenel(11,-9,1.02)
      })
    }
  })
}
module.exports={voute,balustre}
