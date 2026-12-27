const calculer=require('../maquette.cjs')
const {piste,trace}=require('./piste.cjs')
const {ciel}=require('./ciel.cjs')
const {enceinte,chateau}=require('./chateau.cjs')
const {sol}=require('./terrasses.cjs')
const {murs}=require('./remparts.cjs')
const {lave,nuages,coupe,flamme}=require('./feux.cjs')
const {jardin}=require('./jardin.cjs')
const {serre}=require('./serre.cjs')
const plan=require('./plan.json')

calculer('porte','La Dernière Porte',trace,plan,{
  eclat:[[0,0,1672,941],ciel],
  enceinte:[[0,4,1325,555],()=>{enceinte();chateau()}],
  parvis:[[0,279,1672,662],sol],
  remparts:[[0,310,1672,631],murs],
  deversoirs:[[71,678,444,263],lave],
  nuages:[[0,681,1672,260],nuages],
  feuillage:[[0,235,1672,706],jardin],
  coupe:[[-96,-105,192,185],coupe],
  flamme:[[-73,-95,146,133],flamme],
  serre:[[-110,-177,278,210],serre],
  piste:[[206,399,1310,343],piste]
})
