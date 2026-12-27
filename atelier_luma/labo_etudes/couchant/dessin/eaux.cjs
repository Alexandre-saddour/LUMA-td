const {lisiere,poser,groupe,ovale,forme,ligne,v,h,lumiere,hasard,serie,gradient,roche,herbes,bouquet,touffe,pin,lotus,liane,chute,jardin,pont,torii,grue,lanterne}=require('./ouvrages.cjs')
const roue={
  soleil:[685,71],eau:[94,[[237,161,311],[242,329,386],[403,392,467]]],
  sol(){
    jardin('M-25 16C100 -8 331 -21 418 85L375 154L307 126L258 73L209 57L188 119Q158 133 146 97L85 116L86 167L0 183Z',52,123,128)
    jardin('M0 128Q93 105 93 174Q140 181 149 126Q202 114 193 180L135 196L185 283L215 300L190 344L157 370L256 468L0 505Z',30,303,95)
    // La berge intérieure plonge peu dans le bassin des carpes.
    // La haute paroi ne réapparaît qu'au-delà de la rive droite.
    jardin('M263 277Q229 228 312 196Q364 100 508 97C618 102 781 86 823 174Q879 238 804 272C846 361 714 346 617 377Q574 399 384 363C332 340 262 350 280 319Z',626,329,133)
    groupe(c=>{
      c.globalCompositeOperation='destination-out'
      forme('M239 327H260C285 370 350 358 397 380Q456 389 503 399L532 496H249Z','000000')
    })
    for(let i=0;i<5;i++)touffe(213+41*i,38+14*i,1.6)
    lisiere([[449,471],[526,407],[616,393],[750,404],[820,371],[887,377]])
    for(let i=0;i<8;i++)roche(563+i*37,448-i*5,1.5+Math.sin(i)*.45)
    for(let i=0;i<5;i++)roche(42+i*42,345+i*32,2.1)
    for(const a of [[298,353,.44],[328,356,.58],[383,371,.69],[482,387,.64],[504,395,.77]])touffe(...a)
    ovale(788,220,53,27,v(193,249,'004452','00acac'))
  },
  relief(){
    for(const [x,y,k] of [[172,16,1.3],[92,93,1.36],[231,31,.91],[360,75,1.19],[681,123,.74],[94,180,.82],[529,236,1.3],[788,334,1.12]])touffe(x,y,k)
    for(const p of [[192,8,126,36],[227,17,99,29],[251,35,162,29],[173,127,188,47],[101,167,203,11]])chute(...p)
    forme('M114 184Q246 197 326 172L285 194L255 230L200 235L116 215Z',v(180,232,'26d3ca','067474','06567300'))
    for(let i=0;i<13;i++)ovale(168+80*Math.sin(i*7),195+i*1.76,13,1.45,'90ffdb',.58)
    roche(110,262,2.54);roche(163,340,1.4,false);roche(415,375,1,false)
    serie(liane,[[37,160,1.44],[51,325,1.38],[744,357,1.61],[355,57,1.21]])
    pont(242,301,43,17)
    for(const [x,y,rx,ry] of [[334,409,49,19],[334,409,59,23],[335,410,67,26]]){
      for(const a of [.28,Math.PI+.18]){
        const arc=[]
        for(let i=0;i<=24;i++){
          const t=a+2.01*i/24
          arc.push([x+rx*Math.cos(t),y+ry*Math.sin(t)])
        }
        ligne(arc,'abffed',1.25,.78-(rx-49)*.026)
      }
    }
  },
  avant(){
    forme('M265 189L270 136H284L287 189M302 183L303 139H317L322 181',h(268,317,'ac2b31','e96136','712138'))
    forme('M205 45Q272 35 283 58L283 124H270V73Q270 53 205 53Z',v(44,118,'a2fff5','07cdcc','047f88'))
    for(let i=0;i<4;i++)ligne(`M216 ${45+i*2}Q${281-i*3} ${40+i*3} ${281-i*3} 70V121`,'cefffd',1.6,.81)
    ligne('M257 137H278','6d252c',17)
    ligne('M257 132H278','ffa454',6)
    for(let i=0;i<8;i++)ovale(130+23*i,189+4*Math.cos(i),17,4,'a5fff2',.59)
    for(let i=0;i<5;i++)ovale(200+i*13,187,6+i*1.6,6+i%3*3,'eeffff',.94)
    ovale(277,136,9,6,'ffbe52');ovale(311,139,8,4,'ffbf64')
    roche(411,306,2.34,false);roche(429,328,1.76)
    pin(483,253,.97);pin(789,172,.83);pin(365,57,.48)
  },
  decor(){
    pin(42,122,1.55,'cerisier')
    serie(herbes,[[632,218,.76,true],[483,321,1.36,true],[431,117,.89,true],[143,437,1.51],[199,453,1.37]])
    serie(bouquet,[[121,258,.52],[561,276,1.12,'fuchsia'],[440,335,1,'fuchsia'],[611,260,.97,'fuchsia'],[547,385,.57],[512,473,1.4,'fuchsia'],[603,462,1.8,'fuchsia'],[157,382,.72,'lilas'],[201,425,.66,'lilas']])
    serie(lotus,[[159,238,.67],[215,226,.51,false],[240,378,.75,false],[337,363,.76,false],[246,441,.81,false],[289,454,.86],[779,218,.75,false],[808,213,.58,false],[789,236,.58,false]])
  },bord(){pont(242,301,43,17,false,true)}
}
const toriiEtude={
  soleil:[564,81],eau:[123,[[604,124,201],[620,137,204,.65,'ff7440'],[661,121,188],[518,186,266],[540,290,389]]],
  sol(){
    jardin('M-19 57Q141 158 237 130Q411 112 400 211Q483 226 487 300C398 350 276 336 270 389L75 398L-25 360Z',129,326,154)
    jardin('M578 262L726 210Q718 129 874 135V314Q808 291 728 274Q673 267 581 307Z',767,278,31)
    jardin('M-67 297Q123 324 253 355Q353 345 447 384Q550 381 596 403L663 411Q765 383 882 320L866 501H-75Z',499,402,90)
    for(let i=0;i<14;i++)roche(i*40,391+i*4,2.05,i%2===0)
    for(let i=0;i<4;i++)roche(729+40*i,437-i*15,2.7,i%2===0)
  },
  relief(){
    lisiere([[-12,346],[160,360],[271,395],[416,412],[528,427],[575,434]])
    lisiere([[714,406],[785,381],[883,369]])
    for(const a of [[251,126,.81],[396,184,.79],[14,267,.74],[791,154,1.68],[838,234,1.01],[468,261,.55]])touffe(...a)
    for(const z of [0,1,2]){
      const e=new (require('@napi-rs/canvas').Path2D)()
      e.ellipse(667,361,z*12+16,3+z*2,0,0,Math.PI*2);ligne(e,'80eadf',1.3,.77)
    }
    chute(635,410,461,114);roche(485,176,1.39);roche(518,184,.91)
    torii(660,151,1);pont(530,279,51,13)
    for(let i=0;i<3;i++){roche(682+i*81,312-i*8,1.42,false);liane(227+90*i,375+i*18,1.33)}
  },
  decor(){
    pin(82,119,1.62,'cerisier');pin(295,129,.69);pin(498,161,.83)
    serie(herbes,[[239,213,.77,true],[352,143,.84,true],[686,221,.63],[412,386,1.01],[801,368,1.4]])
    serie(bouquet,[[26,207,1.32,'fuchsia'],[260,132,.78,'fuchsia'],[176,286,.86,'fuchsia'],[825,148,.94],[147,397,1.77,'fuchsia'],[796,342,.75,'creme'],[428,356,.65,'creme']])
    serie(lotus,[[511,363,.77,false],[547,378,.8,false],[560,215,.59,false]])
    grue(709,362);lanterne(58,392,1.14)
  },bord(){pont(530,279,51,13,false,true)}
}
module.exports={roue,torii:toriiEtude}
