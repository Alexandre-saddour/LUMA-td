// Les pans sont délimités par deux nervures courbes partageant exactement
// leurs extrémités. Chaque étage se resserre dans le sens de la spirale.
const {forme,ligne,v,h,gradient,masque,ovale,lumiere,hasard,stalactite,etoile}=require('../pont/glace.cjs')

function pan(x,y,u,t,biais){
  const largeur=u-x
  return [[x,y],[x+largeur*.22+biais,y+(t-y)*.36],
    [u-largeur*.45+biais,t-(t-y)*.21],[u,t]]
}
function cote(points,inverse=false){
  const [a,b,c,d]=points
  return 'C'+(inverse?[c,b,a]:[b,c,d]).join(' ')
}
function lerp(g,d,w) {
  return g.map(([x,y],i)=>[x+(d[i][0]-x)*w,y+(d[i][1]-y)*w])
}
function bloc(g,d,creux){
  const [x,y]=g[3],[u,t]=d[3]
  return 'M'+g[0]+cote(g)+'Q'+[(x+u)*.5,(y+t)*.5-creux]+' '+d[3]+cote(d,true)+'Z'
}

function facettes(profil,seed,bas=false){
  const r=hasard(seed)
  const bords=profil.map(p=>pan(...p))
  for(let i=1;i<bords.length;i++){
    const g=bords[i-1],d=bords[i]
    const [x,y]=g[0],[u,t]=d[0]
    const [a,b]=g[3],[z,f]=d[3]
    const l=(x+u)*.5,m=(a+z)*.5,haut=(y+t)*.5,pied=(b+f)*.5
    const creux=3+r()*Math.min(32,(z-a)*.22),s=bloc(g,d,creux)
    const fond=bas?['1c1c78','123eb0','0166c0','12ccec']:['283593','1862d5','05b8f5','61fff9']
    const reflet=gradient(l,haut+.29*(pied-haut),m,pied,...fond)
    ligne(s,reflet,1.3)
    forme(s,reflet)
    masque(s,()=>{
      const froid=bas ? .65 : .92
      for(const [w,k,ton,alpha] of [
        [0,.28,'76ffff',.46],[.28,.6,'1da9fc',.28],[.6,1,'032096',.45],[.94,1,'3af3ff',.55]
      ]){
        const p=lerp(g,d,w),q=lerp(g,d,k)
        forme(bloc(p,q,-42),gradient(l,haut,m,pied,ton+'00',ton),froid*alpha)
      }
      const cr=lerp(g,d,.32+.44*r())
      forme('M'+cr[0]+cote(cr)+'L'+g[0]+'Z',gradient(l,haut,m,pied,'16087600','0251ce','0f89ee'),.46)
      forme('M'+d[0]+cote(d)+'L'+cr[1]+'Z',gradient(l,haut,m,pied,'6886ff00','99ffff'),.35)
      forme([g[0],cr[2],g[3]],gradient(l,haut,m,pied,'3058cd00','5afffd'),.64)
      const glow=r()
      lumiere(m,pied,Math.max(51,z-a)*1.13,Math.max(49,pied-haut)*.48,'05ffef',glow*.67+.11)
      lumiere(a,b,62,81,'9dfffd',.53)
      ligne('M'+g[0]+cote(g),gradient(x,y,a,b,'86a8ff00','99fffd'),3.2,.72)
      ligne(s,gradient(l,haut,m,pied,'063bdc00','75fbff00','eaffff'),2.1,.64)
    })
  }
}

// Les points hauts se prolongent derrière le manteau de neige. Le second
// étage n'est visible que dans les deux creux et sous la langue centrale.
function dessous(){
  facettes([
    [416,647,469,751,-16],[456,655,557,812,3],[530,677,619,867,-13],
    [600,703,699,897,18],[722,721,766,946,-13],[819,736,858,971,-15],
    [911,753,967,945,21],[1000,744,1074,880,-15],[1099,742,1148,905,12],
    [1198,697,1241,878,24],[1293,679,1304,901,-4],[1374,676,1365,853,-24],
    [1495,651,1459,877,13],[1567,639,1526,844,-35],[1701,574,1651,817,-20]
  ],62,true)
  facettes([
    [90,456,122,591,1],[122,462,155,614,-8],[168,473,223,647,21],[196,499,263,631,-8],
    [253,512,310,659,6],[330,542,393,674,-17],[385,590,458,749,5],
    [438,594,485,730,1],[498,623,551,776,23],[548,654,574,813,-12],
    [609,681,645,821,9],[704,707,730,878,-24],[751,719,774,850,-17],
    [803,730,808,907,-15],[894,753,862,909,-26],[999,716,956,869,-12],
    [1083,709,1031,875,-31],[1151,706,1117,885,-34],[1208,669,1201,832,-24],
    [1285,653,1253,852,-22],[1354,641,1331,813,-11],[1403,645,1378,862,-27],
    [1461,643,1417,839,4],[1535,628,1501,872,-12],[1587,630,1559,820,-15],
    [1676,573,1630,844,-17],[1728,546,1676,777,-29],[1761,517,1735,756,-18],
    [1816,454,1778,666,-17],[1838,409,1823,569,-4]
  ],81)
  for(const a of [[201,593,13,39],[222,591,22,55],[240,596,10,37],[416,666,21,59],
    [446,668,28,83],[468,671,11,48],[672,772,21,71],[696,780,12,39],[714,782,24,94],
    [797,804,14,53],[819,808,25,97],[840,805,11,45],[1094,803,16,63],[1109,805,11,35],
    [1233,766,22,63],[1260,761,14,49],[1571,747,22,95],[1595,748,13,49],
    [1704,659,16,67],[1722,647,12,47]])stalactite(...a)
}

// Grandes draperies de neige. L'arête et le pied s'effilent ensemble.
function pli(bord,pied,y,t,rose=true){
  const s=bord+pied+'Z'
  forme(s,v(y-3,t,rose?'ffeedf':'f5fbff',rose?'ffe5e2':'d8efff','c8dfff','97bfff00'),.96)
  ligne(bord,v(y,t,'ffffff','e1edff00'),2,.62)
}
function marche(bord,pied,y,t){
  const s=bord+pied+'Z'
  forme(s,v(y,t,'4969d4','469ae7','8aecff'))
  masque(s,()=>{
    const r=hasard(y)
    for(let x=45;x<1880;){
      const l=8+43*r(),dx=-(t-y)*.18
      forme([[x,y-12],[x+l,y-12],[x+dx+l*.85,t+9],[x+dx,t+9]],r()>.5?'1265cf':'97faff',.15+.4*r())
      x+=l
    }
    ligne(s,v(y,t,'2682e5','99fbff'),3,.55)
  })
  ligne(bord,v(y,t,'fbfcff','9dd6ff'),4.1)
}

module.exports={dessous,marche,pli}
