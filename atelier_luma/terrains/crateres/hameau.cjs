// Les seuils des deux maisons, le pied du linge et l'arrivée de l'escalier
// sont posés sur le même palier. Le moulin reprend la maison crème.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,pans,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {palme,buisson,bouquet,fleur}=require('../jardin/flore.cjs')

function corniche(){
  const pierre='M1324 832L1485 774L1592 776L1619 726L1869 718L2018 627L2280 644V1112H1469L1402 1059L1390 1018Q1279 988 1297 869Q1307 830 1351 831Z'
  forme(pierre,h(1328,2050,'6973ea','af9dfb','7980ec','544cd4','2b3c9f','444dcd','a884e1'))
  pans(pierre,[
    [v(804,971,'ddc1ff','8e81e8','595bcf'),'M1336 821L1407 791L1354 972L1256 969Z'],
    ['5960d1','M1362 873L1472 835L1426 1110L1330 1050Z'],
    [v(849,1033,'bbb1ff','9381ef','645de0'),'M1457 829L1581 800L1522 1037L1465 1056Z'],
    ['3641b5','M1513 831L1695 801Q1556 887 1535 1044Z',.64],
    [v(803,979,'d7aefa','6c65eb'),'M1745 794L1826 824L1765 999L1665 1044Z'],
    ['5a66df','M1901 715L2014 659L1848 1043L1799 923Z'],
    ['223caf','M2090 691L2162 522L2084 930L1920 1130Z']
  ])
  const bord='M1297 869Q1307 830 1351 831Q1458 809 1501 781Q1577 775 1679 748C1796 726 1835 670 1951 675Q2056 663 2117 575L2280 617V716Q2088 711 2060 753Q1999 811 1918 809C1887 853 1843 880 1777 886Q1688 867 1610 910Q1493 905 1447 858Q1396 885 1297 869Z'
  forme(bord,h(1313,2036,'f4c7fc','fdf3ec','ffd6e5','fff3d4','b2b7ff','f9e3ff'))
  masque(bord,()=>{
    forme('M1287 863L1343 816L1583 744L1936 648L2275 562L2221 731Q2100 656 2033 725C1998 740 1925 763 1895 797Q1852 859 1793 858Q1694 839 1610 878Q1508 876 1437 846Q1369 858 1287 863',
      gradient(1626,742,1614,868,'8886f0','b3adfe','f4daff','ffe3d4'))
    ligne(bord,'fffef6',6,.87)
  })
  // Raccord de pierre continu sous la volée, jusqu'au seuil.
  forme('M1304 867Q1355 861 1384 832L1447 804L1498 833Q1453 874 1429 871L1384 893Z',h(1312,1468,'ffe2f8','b99efb','8e81e0'))
  // Les contremarches se chevauchent derrière le giron précédent.
  forme('M1321 853L1452 784L1513 800L1419 865L1392 864Z','4454c4')
  for(let i=0;i<6;i++)poser(1327+i*19,848-i*10,1,()=>{
    forme('M0 0L21 -10L88 -6L66 8V17L0 10Z',v(-1,15,'e8c1d9','cc9cd0'))
    forme('M66 8L88 -6V5L66 17Z','867ded')
    forme('M0 0L21 -10L88 -6L66 8Z',v(-10,8,'ffdfd3','fff5e0','fffef9'))
    ligne('M0 0L66 8L86 -5','fffced',1.8)
  })
  forme('M1422 798Q1449 762 1515 765Q1665 754 1689 791C1619 822 1470 803 1422 798Z',v(755,806,'a19bff','fbcde4','fff4d8'))
  forme('M1450 824Q1507 795 1553 806Q1553 789 1623 775Q1799 762 1894 781Q1927 814 1814 855Q1706 850 1597 881C1536 887 1447 860 1450 824Z',h(1475,1849,'fff6d8','ffddd6','f9d5fa','fff9db'))
  forme('M1485 821Q1647 776 1837 782L1822 826Q1753 840 1696 839Q1542 872 1485 821Z',v(780,855,'588265','98c815','f1de92'))
}

function coquille(rose){
  const t=rose?['fff5fa','ffc9eb','ff8cc9','f176b2','a463df']:['fffef8','fff0d3','ffd4cc','e1b4ef','8678e3']
  ovale(30,-3,93,13,'5345ac',.54)
  for(const [x,y,a,b] of [[53,-2,76,94],[34,-3,78,109],[14,-2,76,119],[-5,0,66,113],[-14,-1,56,96]]){
    poser(x,y,a/76,()=>{
      const s='M-63 -2C-64 -128 69 -144 76 -16Q64 -8 48 -8Q32 -3 -63 -2Z'
      forme(s,gradient(-33,-84,69,-4,...t))
      masque(s,()=>{
        forme('M-54 -19C-54 -115 48 -122 63 -66C41 -89 -23 -86 -22 -12Z',gradient(-18,-105,10,-49,t[0],t[1],t[2]),.76)
        forme('M-40 -13C-42 -84 32 -118 69 -51Q21 -93 1 -11Z',v(-84,-10,t[0],t[1],t[3]),.78)
        ligne('M-59 -62Q-4 -141 50 -86',t[0],7,.92)
        ligne('M-67 -30C-47 -135 66 -128 76 -16',t[0],3.7)
        forme('M12 2Q43 -58 83 -37L96 0Z',v(-47,-8,t[3],t[4]),.54)
      })
    },b/102)
  }
  // Le chambranle passe devant le dernier lobe.
  forme('M-67 1V-36C-65 -114 38 -113 38 -35V-4Q-4 3 -67 1Z',h(-68,39,t[1],t[0],'fff9f9',t[1],t[3]))
  forme('M-59 0V-38C-56 -101 27 -102 27 -36V-2Z',h(-59,25,'fde9f1','fdf2d9',t[2]))
  forme('M-54 -1V-39C-54 -94 19 -91 19 -38V-3Z',h(-53,20,'081784','004bda','0073e6','072ba5'))
  forme('M-54 -2V-39C-54 -94 19 -91 19 -38Q7 -72 -17 -70Q-45 -66 -44 -33V-4Z','061873')
  for(const x of [-35,-18,-1])ligne([[x,-28],[x,-4]],'0d37a8',1.7)
  ovale(-44,-19,3.8,4.2,'003198')
  ovale(-45,-21,2.4,2.6,'ffbe25')
  ovale(-17,-47,21,21,'111978')
  ovale(-17,-47,19.5,19.5,v(-65,-25,'ff8c09','ffcb06','f07c0b'))
  ovale(-17,-47,16.9,16.9,gradient(-22,-59,-13,-30,'fff139','fff74f','ffc50a'))
  ligne('M-17 -64V-30M-34 -47L0 -47','f87a12',2.6)
  ligne('M-28 -56Q-25 -60 -22 -60','ffffb3',3)
  lumiere(-18,-47,37,35,'ffe80a',.28)
  ligne('M-62 -43C-55 -106 26 -101 30 -43','fffdf3',2.7,.98)
}

function linge(){
  for(const x of [1549,1662]){
    ovale(x+6,820,14,4,'047575',.7)
    forme([[x-5,820],[x-4,752],[x+5,752],[x+6,820]],h(x-5,x+6,'8c3115','ff9e1d','c54713','7c2712'))
    ovale(x,752,4.8,2.3,'ffdb79')
    ligne([[x-4,760],[x+5,761]],'ffbb3c',4)
  }
  ligne('M1548 764Q1605 795 1663 764','672047',3.3)
  ligne('M1548 763Q1605 792 1663 763','fff4ad',2.1)
  for(const [x,y,r,a,b] of [[1562,770,.21,'fffdf5','d0cafa'],[1608,777,-.15,'ffe91a','ff9904']]){
    poser(x,y,1,()=>{
      forme('M1 0Q15 6 35 1L37 41Q16 44 0 39Z',h(1,37,b,a,a,b))
      forme('M1 0Q15 14 35 1Q24 33 1 0',a,.91)
      ligne('M8 -3L7 5M30 -2L29 5','ffac32',3.2)
      ligne('M4 35Q14 39 34 37','ffffbd',1.5)
    },1,r)
  }
}

function village(){
  palme(1467,779,.62,1)
  buisson(1515,774,.87)
  buisson(1611,772,1.25,-1,2)
  palme(1845,783,1.02,-1)
  buisson(1841,786,1.42)
  bouquet(1816,811,.91,1,false)
  poser(1493,793,.84,()=>coquille(false))
  buisson(1599,797,.6)
  bouquet(1410,787,.52,-1,false)
  poser(1738,831,1.07,()=>coquille(true))
  linge()
  pourtour()
}
function pourtour(){
  ovale(1697,844,37,6,'eee3f3')
  ovale(1656,855,30,6,'fffaf0')
  ovale(1608,860,19,5,'ffeeda')
  bouquet(1516,832,.64,-1,false)
  buisson(1638,838,.58,-1,2)
  palme(1661,835,.27,-1)
  bouquet(1817,839,.92,-1,false)
  buisson(1865,835,.64,1,2)
  bouquet(1378,810,.57,-1,false)
  palme(1326,838,.52,1)
  fleur(1580,830,.29,false)
}
module.exports={corniche,coquille,village}
