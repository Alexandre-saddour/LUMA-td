// Une coupe par lobe. Sous la lèvre, les veines reviennent vers le haut
// et s'enroulent dans la paroi comme les extrémités d'une volute.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile,hasard,stalactite}=require('../pont/glace.cjs')

const rive='M110 445C113 516 154 501 126 565C101 621 201 607 223 636C257 680 299 653 343 695C399 749 426 722 488 753C523 770 557 743 594 741Q646 738 679 713Q710 685 732 706C748 722 706 737 710 767C716 803 780 789 798 808C831 844 882 813 918 819C969 826 988 777 1046 774C1126 768 1061 683 1100 620Q1119 593 1135 620C1166 683 1139 700 1227 705C1290 706 1295 765 1390 758C1464 753 1465 722 1549 716C1626 710 1621 673 1709 650C1746 640 1736 620 1791 609Q1831 597 1802 534Q1789 510 1816 449'
const neige=rive+
  'C1833 399 1786 394 1792 360C1810 309 1785 312 1766 280C1739 225 1633 230 1580 207C1518 180 1474 220 1402 205C1335 191 1306 232 1243 215C1180 199 1196 271 1178 303C1153 359 1189 392 1155 398C1116 406 1158 286 1069 266C1014 254 1067 203 955 211C846 219 893 255 832 268C761 287 815 399 777 388C746 379 772 333 751 294C724 242 718 208 628 221C586 226 559 193 483 197C417 200 406 175 323 205C286 219 237 204 217 249C197 295 102 312 123 362Q135 392 110 445Z'

function spirale(x,y,k,ky,phase){
  // Double ruban qui s'amenuise. Les deux lèvres se rejoignent au cœur.
  const dos=[],tranche=[],facettes=[]
  const n=178
  for(let i=0;i<=n;i++){
    const u=i/n,a=phase+u*6.92
    const rayon=(1-u)**1.11,poids=Math.sin(u*Math.PI)**.78
    const point=(r)=>[x+k*r*Math.cos(a),y+ky*r*Math.sin(a)]
    dos.push(point(rayon))
    tranche.push(point(rayon+.327*poids))
    facettes.push(point(rayon+.074*poids))
  }
  const plein=[...dos,...tranche.slice().reverse()]
  forme(plein,v(y-ky*.61,y+ky*.74,'5a4ce2','2263da','0641b8','1186ee'),.9)
  // Voiles continus du dos à l'intrados. Des quadrilatères adjacents
  // laissaient des traits rayonnants une fois filtrés au zoom.
  for(let pas=47;pas>0;pas--){
    const t=pas/48
    const front=dos.map(([a,b],i)=>[a+t*(tranche[i][0]-a),b+t*(tranche[i][1]-b)])
    const couleur=t>.63?'0084fc':t>.32?'08d6ff':'70fff9'
    forme([...dos,...front.reverse()],couleur,.096)
  }
  forme([...dos,...facettes.reverse()],gradient(x-k,y,x+k*.55,y+ky,'11c9ff','baffff','35fff6','dfffff'),.78)
  ligne(dos,h(x-k*.6,x+k*.8,'168cff00','57fffc','f1ffff','6ff9ff00'),2.1,.94)
}

function conque(x,y,k,b){
  poser(x,y,k,()=>{
    const s='M-438 -405H372L314 -115C294 -15 304 49 245 68C226 74 238 122 173 119C97 118 105 170 12 171C-61 170 -79 127 -136 122C-195 117 -168 92 -242 85C-325 78 -365 25 -378 -26Q-399 -36 -438 -405Z'
    forme(s,v(-158,166,'092173','1c38ba','2255d3','0abcf9','21fff7'))
    masque(s,()=>{
      const r=hasard(388)
      for(let i=-451;i<341;){
        const w=17+r()*60
        const base=i*.7+29
        const a=i+40
        const ton=['195cab','1642cd','3fb4ff','177bee','36e5fe'][Math.floor(r()*5)]
        forme('M'+i+' -195Q'+a+' 62 '+base+' 193L'+(base+w*.68)+' 186Q'+(a+w)+' 51 '+(i+w)+' -195Z',v(-110,166,'4d3db9',ton,'26fffe'),.66)
        forme([[i,-168],[i+w*.72,-157],[i*.94,29],[base,171]],v(-125,150,'cba8ff00','82ceff','a5ffff00'),r()*.36)
        i+=w
      }
      lumiere(10,166,224,105,'77fffa',.85)
      // Grandes lames rabattues sur le verre bleu du ventre.
      forme('M-417 -145Q-278 -72 -228 9C-118 170 27 19 19 -59C-15 76 -138 162 -207 111Z',v(-120,95,'608dfa','003196','0a62c2'))
      forme('M-421 -186C-256 -125 -301 51 -138 85C-30 106 54 -38 80 -124Q65 139 -89 130C-249 122 -267 -10 -380 -3Z',v(-90,125,'006dcf','27bfff','33fefd','dfffff'),.9)
      forme('M-424 -207C-295 -124 -287 -16 -234 34Q-155 108 -84 69C-221 114 -236 -169 -321 -198Z',v(-151,89,'456be5','1064d6','058bfd','05eaf2'))
      forme('M-368 -106C-214 -78 -230 220 -48 88Q-117 144 -189 87C-249 32 -278 -79 -368 -106Z','c5ffff',.83)
      forme('M-138 78C42 69 17 -161 309 -149L173 34Q77 157 -67 148Z',v(-65,125,'1264cc','0393ee','23fff7'))
      for(let i=0;i<5;i++){
        const d=22*i
        const trait='M'+(321-d*.64)+' -121C'+(71+d*.68)+' -55 '+(168+d*1.1)+' 132 '+(-15+d*.92)+' 173Q'+(180+d)+' 205 '+(339+d)+' -79Z'
        forme(trait,v(-84,177,i%2?'3166e2':'1458bc','0b79e0',i%2?'89ffff':'06d6fb'),.83)
        ligne(trait,v(-95,151,'0d92f500','16ceff','94ffff'),3.2,.69)
      }
      forme('M-3 15Q37 116 -109 135C71 188 130 -97 217 -150C88 -56 129 63 -3 15Z',v(-84,126,'4968ff55','1267de','00a8ea00'),.46)
      for(const [a,d] of [[152,66],[102,28],[116,45],[57,6],[89,13],[-48,-13],[-21,16]]){
        const u=Math.min(a-9,d)
        forme([[a,-99],[a+22,-32],[u,148],[d-28,122]],v(-69,156,'47d4ff00','2375e2','6ffbff'),.24)
      }
      spirale(-77,39,208,-132,-.06)
      lumiere(-79,39,106,38,'32fff3',.52)
      etoile(-78,39,8,'e0ffff')
      forme('M-51 136Q56 177 152 6C76 103 29 109 -51 136Z',v(10,140,'187af700','75ffff'),.59)
      forme('M-14 145Q92 135 140 65Q48 154 -14 145Z','9ffefd',.46)
      ligne(s,v(-40,149,'1fe7fd00','3bfffb','caffff'),5,.98)
    })
  },b)
}

function eperon(){
  const s='M705 615Q715 709 744 715Q795 730 732 764Q733 830 777 893C814 953 880 947 938 971C981 938 1021 940 1025 903Q1098 848 1089 737L1104 572L1008 505Z'
  forme(s,v(765,982,'183aab','094fc1','0177d2','41fffe'))
  masque(s,()=>{
    for(const [x,a,u,b] of [[688,809,784,936],[765,849,818,955],[810,853,874,962],[897,819,927,1002],[961,817,945,990],[1026,780,999,973],[1072,778,1016,951],[1087,818,1088,927]]){
      const k=x<926?1:-1
      forme([[x,699],[x+k*68,a-107],[u,b],[u-32*k,b-53]],v(a-91,b,'653bce','007ce9','00eeff','e4ffff'))
      forme([[x,717],[u+k*23,b-86],[u,b]],v(787,b,'8ee6fd00','0ecff2','b5ffff'))
      ligne([[x,752],[u,b]],v(760,b,'0e85ff00','90ffff'),1.8)
    }
    forme('M621 658L738 848Q836 884 912 859Q1014 820 1042 872Q1142 830 1159 666Z',v(709,877,'483191','2168d9','02bbec','62ffff'))
    forme('M736 831C919 944 972 709 1108 845Q1001 839 943 901C855 975 768 918 736 831Z',v(814,937,'025cbd','0863d0','29f7ff','79fffc'))
    forme('M728 815C849 935 987 730 1108 825Q1001 791 936 850C856 909 795 899 728 815Z',v(820,893,'64f4ff','44ebff','d4ffff'))
    forme('M819 845Q902 885 944 838C927 876 872 919 764 878Z',v(838,887,'80cfff00','9fffff'),.43)
    forme('M784 908C888 971 930 830 1080 847Q990 828 900 879Q829 919 784 908Z',v(841,920,'2af9fc00','8bfeff'),.71)
    forme('M913 860L960 833L932 900L858 923Z',v(837,925,'e4ffff00','026ae4','057aca00'),.27)
    for(const [x,y,t] of [[985,840,71],[963,843,50],[1003,827,74],[1029,820,38],[1044,818,59]]){
      forme([[x,y],[x+13,y-12],[x-24,y+t],[x-28,y+t+2]],v(y,y+t,'92ffff00','53cdff','aaf6ff66'),.24)
    }
    lumiere(940,970,71,112,'97ffff',.9)
    ligne(s,v(748,981,'14ecff00','befdfb'),5)
  })
}

function dessous(){
  const largeur='M110 445C116 586 164 636 218 674Q269 697 281 722Q292 754 292 788C288 869 427 950 482 960L636 995Q666 859 679 825Q701 772 727 697L798 596L836 426L671 418H170Z'
  masque(largeur,()=>conque(500,727,1.02,1.01))
  poser(1920,0,-1,()=>masque(largeur,()=>conque(500,740,1.03,1.04)))
  eperon()
  // Petits retours de glace dans les deux creux, sous la neige en porte-à-faux.
  forme('M1075 620Q1095 704 1087 765C1114 730 1090 667 1119 640C1148 645 1136 715 1180 723Q1219 731 1246 770L1241 621L1130 566Z',
    h(1095,1182,'1ab1f1','3865cb','093994','24ccf7','7efefa'))
  forme('M1131 616Q1154 637 1156 682L1177 724C1147 712 1155 650 1131 616Z',v(616,717,'2187cf','25edff','86fff9'))
  forme('M1086 717Q1112 626 1121 627C1100 637 1118 714 1086 753Z',v(630,746,'045cbf','0ce4ff','81fcff'))
  stalactite(1164,696,11,39)
  stalactite(1177,700,7,23)
  // Surplombs latéraux et gorges entre les trois nappes de neige.
  for(const [x,k] of [[0,1],[1920,-1]])poser(x,0,k,()=>{
    const flanc='M110 445C111 557 141 620 184 650C228 675 261 679 281 722Q292 754 292 788Q265 679 261 465Z'
    forme(flanc,h(113,333,'2697ed','2bfaff','24beed','098ce1','1deaff','21fef6','16c5f8'))
    forme('M126 550L189 599L183 648L155 595Z','408ee3',.74)
    forme('M181 581L187 651L235 679L252 661Z',v(607,686,'274ac8','0891ed','43ffff'))
    forme('M199 641L279 702L239 643Z','6ffffa',.72)
    forme('M699 283C731 347 704 430 771 485L853 419L858 268Q813 274 797 296C778 326 794 357 774 345C741 326 759 278 699 252Z',h(725,836,'238fe9','14cefa','1350ce','2de6ff','078bef'))
  })
  for(const [x,y,a,b] of [[346,695,14,34],[361,711,10,46],[368,715,7,23],[599,740,17,60],[617,736,12,34],[633,733,9,47],[878,816,18,59],[902,813,10,32],[1303,738,10,29],[1321,742,18,54],[1508,723,15,51],[1523,720,11,35],[1533,716,8,39],[1691,654,14,46],[1704,650,9,25]])stalactite(x,y,a,b)
}
module.exports={dessous,rive,neige}
