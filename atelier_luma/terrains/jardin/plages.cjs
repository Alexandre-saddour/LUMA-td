// Premier plan. Deux mares de marée s'ouvrent de part et d'autre du chenal.
const {forme,ligne,v,h,gradient,ovale,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {rocher,corniche}=require('./ile.cjs')
const {ondes,cascade,chutes}=require('./eau.cjs')
function ilot(){
  ondes(997,360,59,13)
  ovale(998,360,94,15,'004590',.55)
  const s='M877 311Q858 275 918 280L1063 293Q1108 288 1101 346Q1074 374 924 368Z'
  forme(s,h(865,1116,'ecceff','898bdb','645dcc','4456ba','8883df','3250b2'))
  masque(s,()=>{
    forme('M1094 297Q1063 324 1053 365L1021 381L1026 300Z','3942ad')
    forme('M1024 291Q927 312 940 381H877L844 321Z','a499e7')
    forme('M840 327Q929 316 946 330C991 334 994 316 1061 319Q1143 321 1093 287L922 246Z',v(283,334,'9489ec','f5c5e1','ffaaee'))
    forme('M1003 304Q1053 313 1032 319C1018 323 929 314 920 334L994 333Q1079 319 1043 304Z','ffeed4')
    forme('M1083 319L1104 308L1115 354L1091 336Z','c5a5e8',.8)
  })
  rocher(936,349,.91)
  rocher(951,365,.65,-1)
  rocher(922,355,.47)
  ligne('M923 366Q963 373 1000 369M906 357Q913 360 917 359','9afaff',2.4)
}
function palier(x,y,k){
  poser(x,y,k,()=>{
    forme('M-100 -18C-42 -26 76 -45 94 -12Q93 63 177 126Q81 101 -36 171L-138 73Z',h(-87,105,'3747b8','aaa2ed','636bd3','3946a4','9787df'))
    forme('M29 -19L47 50L13 66L-7 0Z','404cb5',.61)
    forme('M-133 -17C-59 -24 32 -47 87 -19C155 20 -70 42 -117 35Z',v(-26,22,'ffc0ef','f1a4e7'))
    forme('M-146 -19C-96 -22 43 -48 88 -19C126 6 13 14 -126 24Z',h(-121,82,'9385da','ffe2d6','fff8dd'))
    ovale(-12,-7,82,16,h(-78,72,'9188e0','d8b7ef','d4c2fb'))
  })
}
function plage(){
  // La silhouette du premier ravin suit les quatre chutes jusqu'à la mare.
  const dos='M-422 444C-109 466 70 477 112 506C163 538 128 560 187 577Q213 583 203 623C266 624 308 674 308 709C383 688 409 774 443 782Q534 759 583 819C610 850 649 837 663 886Q766 867 779 938Q791 982 840 1025L877 1280H-422Z'
  forme(dos,gradient(263,646,175,868,'ddd0ff','9385eb','3851bc','1645a0'))
  masque(dos,()=>{
    ligne(dos,v(500,769,'7e80df','a494ea','8888e7'),32)
    ligne(dos,v(518,763,'b6c8fe','b399ed','d9b7fb'),8)
    forme('M295 801Q315 727 484 780L625 867L377 874Z',v(741,880,'ffe8d9','c99bed','5159bf'))
    forme('M-100 510L251 733L26 710ZM168 620L315 713L184 680Z','293990',.41)
  })
  palier(312,596,.78)
  rocher(688,905,1.22)
  rocher(608,882,.63)
  corniche(487,795,106,54,-1)
  rocher(192,746,1.1)
  ondes(768,1026,42,12)
  rocher(765,1025,.86)
  ligne('M743 1026Q786 1032 821 1023','7affff',2.4)
  const mare='M-331 883Q-148 751 102 784C226 795 190 868 319 864C455 861 496 816 589 871C635 901 761 871 739 948C738 1008 648 1023 789 1087L782 1253H-331Z'
  forme(mare,v(828,1082,'fee3ef','9287df','3849ad','1b3484'))
  masque(mare,()=>{
    forme('M576 888L666 906L667 1314L545 1153Z','8788e3',.73)
    forme('M678 940L728 899L760 985L684 1023Z','3043a0')
    forme('M-341 781H780V893C718 978 673 1002 581 1007Q409 1019 141 929L-341 1032Z',gradient(366,848,376,1003,'fff0d4','edccef','ae9bea','ffcbe5'))
  })
  const bassin='M-31 814C135 783 228 858 317 869C443 897 475 849 550 892C579 914 697 912 675 945C652 983 503 958 455 942Q397 922 339 914Q112 908 2 882Z'
  flaque(bassin,837,961)
  const est='M953 1245C1124 1133 936 981 1110 905Q1148 818 1262 868C1341 809 1536 828 1634 773C1695 731 1683 607 1833 585C2020 565 2144 396 2322 377V1245Z'
  forme(est,gradient(1458,766,1525,994,'ffd8e4','b897e5','6f6bce','495ab9'))
  masque(est,()=>{
    forme('M1141 902Q1105 1056 1044 1108H951L977 946L1162 832Z','485fbd')
    forme('M1358 904Q1544 800 1648 830L1847 605L2273 589V1197L1113 1177Q1327 978 1393 944Z','525bb3')
    ligne(est,v(551,881,'7f87df','7074d7','ae9de9'),31)
    ligne(est,v(551,881,'aca8ff','a5baff','cfb3fc'),7)
    forme('M1092 916Q1079 881 1236 874L1547 789Q1622 796 1711 828L1974 982L1890 1174L1415 1214Q1422 999 1193 994Q1104 987 1092 916Z',h(1103,1661,'ffdddc','c8adee','a497ec','a194ed','ffe2f2'))
  })
  rocher(1110,951,1.48)
  rocher(1181,942,.68,-1)
  rocher(1230,895,.76)
  corniche(1236,806,119,50,1)
  corniche(1604,781,135,50,-1)
  rocher(1316,824,.56)
  ondes(1023,1014,49,10)
  rocher(1029,1011,1.09)
  ligne('M967 1009Q980 1020 1051 1014','d7fffc',2.4)
  rocher(1547,826,1.28)
  rocher(1664,782,1.45,-1)
  // Les strates de la rive droite rejoignent le second bassin.
  const dune='M1579 799Q1697 732 1739 663C1830 555 1981 707 2311 419V880Q1843 806 1579 799Z'
  forme(dune,gradient(1762,629,1821,776,'c4acfb','a396ee','8d80db','5a60c0','394d9d'))
  masque(dune,()=>{
    forme('M1640 806Q1732 588 1985 641C1833 688 1749 648 1640 806Z','a1a8f3')
    forme('M1660 828Q1769 605 1972 655C1833 708 1853 620 1660 828Z','b9b8ff',.66)
    forme('M1816 839Q1892 645 2079 583L2113 592L1939 850Z','4252ad')
  })
  const bassin2='M1147 922C1140 895 1231 898 1283 865C1377 792 1519 846 1608 821Q1672 799 1777 835C1881 887 1833 918 1683 928C1471 952 1475 971 1298 953Q1159 959 1147 922Z'
  flaque(bassin2,813,964)
  rocher(1658,855,.85)
  forme('M1277 885C1374 860 1284 932 1453 918Q1532 912 1577 938L1546 908Q1493 925 1394 903Q1309 898 1371 876Z','1dd6df',.49)
  forme('M1353 1108Q1337 998 1492 939C1542 914 1691 935 1742 892C1798 842 1916 771 2311 738V1364L1334 1297Z',gradient(1571,896,1612,1077,'fff3d8','ffbeda','bd9ee4','595ec1'))
  ligne('M1377 1053C1458 908 1623 1002 1798 865','ffe6dc',14)
  for(const [x,y,k] of [[420,915,.32],[568,870,.31],[1282,944,.4],[1244,936,.23],[628,971,.28],[1542,958,.23],[1105,1000,.47]])rocher(x,y,k)
  for(const [x,y,bas,w] of chutes){
    forme([[x-w-20,y-29],[x-w*.46,y-32],[x+w*.21,y-6],[x+w*.38,y+12],[x-w,y+22]],v(y-33,y+7,'0874c9','3fffff'))
    cascade(x,y,bas,w)
  }
}
function flaque(s,y,z){
  ligne(s,'fbd8e7',15,.78)
  forme(s,v(y,z,'194fa6','065db0','129ad1','9af7ee'))
  masque(s,()=>{
    for(let i=0;i<3;i++)poser(0,7+7*i,1,()=>ligne(s,['5656bc','0ba6c5','9cfdf5'][i],8,.56))
    lumiere(1454,896,137,32,'1dffff',.83)
    for(const [x,u,a,b] of [[1441,894,133,18],[1310,919,37,8],[583,936,55,11],[352,889,71,16]]){
      for(const k of [.63,1,1.34])poser(x,u,k*a/64,()=>{
        forme('M-65 -1Q-59 21 41 10Q-62 28 -65 -1ZM54 8Q79 -2 31 -10Q87 -4 54 8Z','a9ffff',.82)
      },k*b/16)
    }
  })
}
function plages(){
  ilot()
  plage()
}
module.exports={plages}
