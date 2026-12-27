const calculer=require('../maquette.cjs')
const {piste,trace}=require('./piste.cjs')
const {ciel}=require('./horizon.cjs')
const {haut,quai,retours}=require('./remparts.cjs')
const {viaduc,lave}=require('./viaduc.cjs')
const {balcons,jardin}=require('./jardin.cjs')
const {quais}=require('./amarres.cjs')
const {dirigeable,helice}=require('./aerostat.cjs')
const plan=require('./plan.json')

calculer('port','Le Port des ombres',trace,plan,{
  ciel:[[0,0,1672,941],ciel],
  haut:[[31,230,1572,566],haut],
  balcons:[[0,283,1672,466],balcons],
  viaduc:[[532,398,715,424],viaduc],
  quai:[[0,466,1672,475],quai],
  retours:[[530,440,764,175],retours],
  lave:[[626,792,255,149],lave],
  jardin:[[443,526,1229,415],jardin],
  amarres:[[0,290,1619,651],quais],
  dirigeable:[[-211,-259,455,284],dirigeable],
  helice:[[-23,-48,46,96],helice],
  piste:[[188,305,1300,461],piste]
})
