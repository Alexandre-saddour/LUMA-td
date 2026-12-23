const comparer=require('../../commun/apercu.cjs')
const plan=require('./plan.json')
for(const [id,p] of Object.entries(plan)){
  comparer(__dirname,{
    titre:'Nuit des lucioles  •  '+p.nom,
    fichier:'Comparer.html',
    reference:'modeles/'+id+'.png',
    dossier:'labo-lucioles/'+id
  })
}
