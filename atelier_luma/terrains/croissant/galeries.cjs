const {poser,forme,ligne,v,h,gradient,ovale,lumiere,massif,galet,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ramure,lanterne,salon}=require('../../labo_trois_lunes/dessin/the.cjs')
const {touffe,bouquet,liane}=require('../../labo_nacre/dessin/vegetation.cjs')
const {feuille,palmes,bouton}=require('./jardins.cjs')

// Les seuils de la maison et du balcon sont à l'altitude de la première marche.
function degres(x,y,k,dx,n){
  poser(x,y,k,()=>{
    const bas=dx*n
    forme([[-19,0],[20,0],[22,31],[bas+26,n*9+9],[bas-22,n*9+5]],'2631a2',.49)
    for(let i=0;i<n;++i)poser(i*dx,i*9,1,()=>{
      const a=20+i*.57
      forme([[-a,0],[a,0],[a+dx,4],[-a+dx,4]],h(-a,a,'fff6d2','fff0f8','ffd6ce'))
      forme([[-a+dx,4],[a+dx,4],[a+dx,9],[-a+dx,9]],h(-a,a,'ccaff0','e6ceee','aa90e1'))
      ligne([[-a,0],[a,0]],'fff6e0',1.25)
    })
  })
}
function salonDeThe(){
  ovale(490,212,101,12,'443192',.4)
  poser(380,230,.75,()=>{
    ramure()
    poser(-79,-76,.79,lanterne)
    poser(33,-78,.72,lanterne)
  })
  massif(568,217,.76,true)
  poser(493,218,.88,salon)
  lumiere(449,192,47,44,'ffcc61',.31)
  degres(444,238,.92,-5.7,4)
  touffe(380,235,.87,true)
  massif(334,254,.89,true)
  palmes(282,275,.44)
  bouquet(358,252,.96)
  bouquet(329,260,.56)
  galet(244,284,.84,'bleu')
  galet(308,273,.44)
  liane(277,281,.38)
  touffe(262,292,.82,true)
  galet(536,222,.48)
  bouquet(568,222,.72)
  touffe(608,234,.56,true)
}

function branche(){
  const tronc='M1861 357C1888 317 1917 264 1866 209C1805 142 1756 174 1676 133Q1618 115 1565 142Q1594 98 1647 94C1690 82 1696 77 1764 12L1810 8Q1772 68 1740 97C1803 124 1857 120 1893 40L2008 18C1945 165 1952 190 1997 259Q2005 342 1978 402Z'
  forme(tronc,v(34,372,'070d4c','141766','262176','100f5d'))
  masque(tronc,()=>{
    forme('M1687 109C1847 142 1944 140 1935 295Q1925 167 1773 152Z',v(124,239,'35349b','1f1b6c'))
    forme('M1863 178Q1996 202 1890 370L1856 364Q1963 255 1863 178Z','46339b')
    forme('M1700 141Q1852 143 1894 237Q1826 168 1700 141Z','6041ac',.52)
  })
}
function feuillage(){
  // Les feuilles suivent la branche par groupes de trois. Les cordons
  // des perles prennent naissance dans les ombres de la ramure.
  for(const [x,y,a,l] of [[1881,39,-.25,1.55],[1785,65,-.13,1.37],[1652,83,-.18,.88],
    [1555,100,-.26,.94],[1988,132,.12,1.62],[1865,111,.15,1.07],[1710,103,.13,1.12]]){
    poser(x,y,l,()=>{
      for(const [u,z,r,k] of [[12,-16,.53,1.04],[24,3,-.48,.9],[3,-5,.09,1]]){
        poser(u,z,k,()=>{
          const s='M18 -32C-15 -51 -70 -21 -78 32C-85 76 -50 61 -28 38Q-8 9 23 3C43 -4 40 -23 18 -32Z'
          forme(s,gradient(-42,-33,-8,53,'68edc2','15bfad','017ca3','053783'))
          masque(s,()=>{
            forme('M-87 55Q-37 -29 25 -17L24 -45H-83Z',v(-39,38,'bcffcf','22d6bc'),.46)
            forme('M-45 63Q-3 -8 12 -46L42 15Z','046594',.33)
          })
        },k,r)
      }
    },l,a)
  }
  galet(1962,412,1.4,'bleu')
  galet(1977,396,.7)
  palmes(1956,399,.71)
  touffe(1900,391,1.13,true)
  massif(1865,370,1.2,true)
  galet(1845,361,.89)
  touffe(1781,348,.98,true)
  palmes(1758,326,.57)
  bouquet(1790,348,.88)
  liane(1815,343,.42)
  galet(1723,319,.61)
}

// Le pivot de chaque guirlande est sur la branche. La longueur libre et
// le rayon des gouttes sont indépendants pour garder des rythmes différents.
function pendants(){
  const points=[[1608,102,79,.73],[1693,130,79,.84],[1746,137,123,1.03],
    [1801,148,91,.58],[1841,171,122,.84]]
  return points.map(([x,y,l,k],i)=>{
    function collier(){
      ligne([[0,0],[0,l+25*k]],v(0,l,'174169','a8cf8c'),2.1)
      poser(0,l,k,()=>{
        for(const [z,r] of [[-25,5],[0,12],[25,6]]){
          lumiere(0,z,3.8*r,3.8*r,'fff772',.52)
          ovale(0,z,r,r*1.14,gradient(-r,z-r,r,z+r,'ffffea','fff3b3','ffc979'))
          ovale(-r*.36,z-r*.43,r*.31,r*.37,'ffffff')
        }
      })
    }
    return ['Perles_'+i,[-50,-3,100,l+58],collier,[x,y,1]]
  })
}

function riveHaute(){
  poser(1458,247,.63,ramure)
  massif(1430,267,1.15,true)
  touffe(1361,267,.9,true)
  palmes(1494,258,.58)
  galet(1520,265,.88,'bleu')
  touffe(1531,272,.85,true)
  bouquet(1493,273,.81)
  liane(1564,278,.52)
  galet(1610,281,.63)
  massif(1660,288,.78,true)
  galet(1348,272,.47)
}
function entree(){
  galet(28,391,1.19,'bleu')
  galet(59,399,.63)
  palmes(85,388,.66)
  bouton(110,362,.8,-.25)
  bouton(124,368,.67,.23)
  touffe(107,371,.94,true)
  bouquet(121,371,.7)
  liane(14,439,.58)
}
module.exports={degres,salonDeThe,branche,pendants,feuillage,riveHaute,entree}
