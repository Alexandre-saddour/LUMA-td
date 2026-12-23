const comparer=require('../../commun/apercu.cjs')
const plan=require('./plan.json')
for(const id of ['voilier','lotus','arches']){
  comparer(__dirname,{
    titre:'Nacre  •  '+plan[id].titre,
    fichier:'Comparer.html',
    reference:'modeles/'+id+'.png',
    dossier:'labo-trois-lunes/'+id
  })
}
