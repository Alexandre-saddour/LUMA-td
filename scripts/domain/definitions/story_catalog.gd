class_name StoryCatalog
extends RefCounted
## Dialogues de la campagne 1. Les identifiants sont aussi les clés de sauvegarde.

const PROLOGUE_INTRO := "L1-C01-01"
const PROLOGUE_RETURN := "L1-C01-02"
const LIGHTHOUSE_RESTORED := "L1-C01-03"
const COMET_REPAIRED := "L1-C01-COMETE"
const FINAL_LEVEL := "niveau_18"
const FINAL_VICTORY := "L1-C06-05"
const CITY_RETURN_AFTER_FINAL := "L1-C06-06"
const ALL_BUILDINGS_RESTORED := "L1-C06-07"
const CAMPAIGN_EPILOGUE := "L1-C06-08"
const FIRST_HOUSE := "L1-VILLE-01"
const SHUTTLE_STATION := "L1-VILLE-03"
const FIRST_ISLAND := "L1-VILLE-08"

const MAP_INTROS: Dictionary[String, String] = {
	"niveau_croissant": "L1-C01-06",
	"niveau_4": "L1-C02-01",
	"niveau_chene": "L1-C02-04",
	"niveau_7": "L1-C03-01",
	"niveau_eclair": "L1-C03-04",
	"niveau_10": "L1-C04-01",
	"niveau_fissure": "L1-C04-04",
	"niveau_13": "L1-C05-01",
	"niveau_lotus": "L1-C05-04",
	"niveau_16": "L1-C06-01",
	"niveau_18": "L1-C06-04",
}

const MAP_VICTORIES: Dictionary[String, String] = {
	"niveau_2": "L1-C01-04",
	"niveau_huit": "L1-C01-05",
	"niveau_croissant": "L1-C01-07",
	"niveau_4": "L1-C02-02",
	"niveau_6": "L1-C02-03",
	"niveau_chene": "L1-C02-05",
	"niveau_8": "L1-C03-02",
	"niveau_sablier": "L1-C03-03",
	"niveau_eclair": "L1-C03-05",
	"niveau_11": "L1-C04-02",
	"niveau_cristaux": "L1-C04-03",
	"niveau_fissure": "L1-C04-05",
	"niveau_14": "L1-C05-02",
	"niveau_coeur": "L1-C05-03",
	"niveau_lotus": "L1-C05-05",
	"niveau_herse": "L1-C06-02",
	"niveau_sceau": "L1-C06-03",
	"niveau_18": "L1-C06-05",
}

const BUILDING_SCENES: Dictionary[String, String] = {
	"port-2": "L1-VILLE-02",
	"port-4": "L1-VILLE-03",
	"port-13": "L1-VILLE-04",
	"port-10": "L1-VILLE-05",
	"port-14": "L1-VILLE-06",
	"port-8": "L1-VILLE-07",
}

const SCENES: Dictionary[String, Dictionary] = {
	"L1-C01-01": {
		"context": "prologue",
		"lines": [
			{"speaker": "Voix à la radio", "text": "Ici Port-Croissant… Si quelqu’un reçoit ce message…"},
			{"speaker": "Voix à la radio", "text": "La ville est tombée. Nous avons dû évacuer."},
			{"speaker": "Voix à la radio", "text": "Ils arrivent sur la dernière serre."},
			{"speaker": "Voix à la radio", "text": "S’il vous plaît… protégez-la."},
		],
	},
	"L1-C01-02": {
		"context": "prologue",
		"lines": [
			{"speaker": "Voix à la radio", "text": "Tu as réussi…"},
			{"speaker": "Voix à la radio", "text": "Je ne pensais pas qu’il resterait encore quelque chose de la ville."},
			{"speaker": "Voix à la radio", "text": "Essaie de remettre le phare en marche. Peut-être que quelqu’un nous verra."},
		],
	},
	"L1-C01-03": {
		"context": "city",
		"lines": [
			{"speaker": "Guide", "text": "Le phare est rallumé."},
			{"speaker": "Voix à la radio", "text": "On voit votre feu dans les nuages ! Ici la navette des réfugiés… mais des Pom bloquent le sillon d’opale."},
			{"speaker": "Guide", "text": "Tenez la position. On vous ouvre la voie."},
		],
	},
	"L1-C01-COMETE": {
		"context": "map_event",
		"lines": [
			{"speaker": "Ingénieure", "text": "Comète est réparée ! Passe à {usine} l’Usine de ta ville pour débloquer ce modèle et en construire d’autres."},
		],
	},
	"L1-C01-04": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Survivante", "text": "Le passage est libre… J’avais peur de ne jamais revoir notre île."},
			{"speaker": "Ingénieure", "text": "Le phare tient bon. Avec le port rouvert, on va pouvoir remettre nos installations en marche."},
			{"speaker": "Scientifique", "text": "Et étudier ces Pom de près… Leur agitation n’a rien de normal."},
		],
	},
	"L1-C01-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Les attaques faiblissent autour des cratères… mais le sol tremble du côté du croissant de lune."},
			{"speaker": "Guide", "text": "Quelque chose de bien plus gros rassemble les Pom."},
		],
	},
	"L1-C01-06": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Guide", "text": "Un Roi Pom… Il mène toute la vague droit sur la serre !"},
			{"speaker": "Ingénieure", "text": "S’il passe, le port retombe dans le noir. Tiens la ligne jusqu’à la dernière vague !"},
		],
	},
	"L1-C01-07": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Guide", "text": "Le Roi Pom est repoussé. Le Port-Croissant peut enfin respirer."},
			{"speaker": "Ingénieure", "text": "La dernière navette a capté des appels de détresse dans la Nuit des lucioles. Leurs serres-relais tiennent encore… à peine."},
		],
	},
	"L1-C02-01": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Guide", "text": "Il reste quelques lueurs sous la canopée."},
			{"speaker": "Ingénieure", "text": "Des balises de secours près de la serre du secteur. Gardons le passage ouvert."},
		],
	},
	"L1-C02-02": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Survivant", "text": "Vous venez du Port-Croissant ? On croyait le port perdu dans les nuages…"},
			{"speaker": "Guide", "text": "On le reconstruit. Tant qu’une serre tient debout, l’archipel tient avec elle."},
		],
	},
	"L1-C02-03": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Guide", "text": "Les vagues continuent d’affluer, même là où il n’y a plus personne."},
			{"speaker": "Scientifique", "text": "Elles ne cherchent pas nos villages. Toutes les traces traversent la forêt dans le même sens."},
		],
	},
	"L1-C02-04": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Scientifique", "text": "Attention devant le grand chêne : un Mycélios ! S’il s’affole, son chapeau vire au rouge et il charge sans rien éviter."},
			{"speaker": "Guide", "text": "Alors on le freine avant qu’il n’atteigne la serre."},
		],
	},
	"L1-C02-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Survivant", "text": "Avant que Mycélios ne s’emballe, j’ai vu tout un flot traverser le ciel. Ils arrivaient du Désert solaire."},
			{"speaker": "Scientifique", "text": "Et aucune de ces espèces ne descend habituellement si bas. Allons voir d’où elles viennent."},
		],
	},
	"L1-C03-01": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Guide", "text": "Des pistes dans le sable à perte de vue…"},
			{"speaker": "Ingénieure", "text": "Toutes convergent vers l’archipel. Même les Chapardeurs profitent de la cohue pour rafler tout ce qui brille."},
		],
	},
	"L1-C03-02": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Guide", "text": "Des nids abandonnés… et de toutes petites créatures blotties derrière les pierres."},
			{"speaker": "Scientifique", "text": "Elles déplacent leurs petits avec elles. Ce n’est pas une armée… c’est une migration."},
		],
	},
	"L1-C03-03": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Scientifique", "text": "Regarde ces éclats fichés dans le grès. Ils dégagent une énergie que je n’avais jamais observée sur LUMA."},
			{"speaker": "Ingénieure", "text": "Mes instruments s’affolent dès qu’on s’en approche… et la piste continue au-delà des dunes."},
		],
	},
	"L1-C03-04": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Ingénieure", "text": "Sirocco barre la passe avec sa caravane ! Ses wagons de grès encaissent tout tant qu’ils roulent derrière lui."},
			{"speaker": "Guide", "text": "Brisons son escorte, sinon le convoi écrase notre serre-relais."},
		],
	},
	"L1-C03-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Scientifique", "text": "Les wagons de Sirocco étaient couverts des mêmes éclats. Le flot ne naît pas dans le désert : il descend de la Banquise céleste."},
			{"speaker": "Guide", "text": "Alors on remonte vers le froid."},
		],
	},
	"L1-C04-01": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Guide", "text": "Le ciel est si calme ici… On oublierait presque les ruines du port."},
			{"speaker": "Scientifique", "text": "Regarde sous la glace : les mêmes éclats y sont pris au piège. Restons prudents."},
		],
	},
	"L1-C04-02": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Scientifique", "text": "J’ai comparé deux spécimens. Celui qui a frôlé les éclats ne tient plus en place ; l’autre cherche juste à fuir."},
			{"speaker": "Guide", "text": "Tu penses que cette énergie les rend agressives ?"},
			{"speaker": "Scientifique", "text": "C’est probable. Plus elle monte, plus elles perdent leurs repères."},
		],
	},
	"L1-C04-03": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Les cristaux vibrent tous au même rythme. Je capte une pulsation régulière au loin, au-delà des Jardins du couchant."},
			{"speaker": "Guide", "text": "Là-bas ? Il n’y a plus rien après les Jardins… à part les vieilles ruines de la Citadelle de l’Éclipse."},
		],
	},
	"L1-C04-04": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Scientifique", "text": "Amirale Floé regroupe ses Glissous devant la fissure. Sa bulle les protège à chaque halte, comme si elle voulait forcer le passage à tout prix."},
			{"speaker": "Guide", "text": "Pas à travers notre serre. On les attend à la sortie de sa bulle."},
		],
	},
	"L1-C04-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Le passage vers les Jardins du couchant est libre. Et la pulsation vient encore de s’intensifier."},
			{"speaker": "Scientifique", "text": "On approche de ce qui les affole."},
		],
	},
	"L1-C05-01": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Guide", "text": "Même les Jardins du couchant sont submergés…"},
			{"speaker": "Scientifique", "text": "Observe-les : elles sont terrifiées autant qu’agressives."},
			{"speaker": "Guide", "text": "On doit tenir la serre pour protéger l’archipel… alors trouvons vite comment éteindre ce qui les pousse ici."},
		],
	},
	"L1-C05-02": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Attends… la pulsation vient de s’interrompre quelques secondes."},
			{"speaker": "Scientifique", "text": "Et les essaims se sont apaisés aussitôt ! C’est bien ce signal qui les fait paniquer."},
			{"speaker": "Guide", "text": "On a notre preuve. Trouvons la source."},
		],
	},
	"L1-C05-03": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Scientifique", "text": "Les bourgeons s’ouvrent tous ensemble sous l’effet du signal… Dame Azalée approche de la fleur de lotus."},
			{"speaker": "Ingénieure", "text": "Derrière elle, les nuages rougeoient. La source n’est plus loin."},
		],
	},
	"L1-C05-04": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Scientifique", "text": "Dame Azalée sème des bourgeons sur tout le chemin ! S’ils éclosent, les Pom vont nous déborder."},
			{"speaker": "Guide", "text": "Coupez les bourgeons avant la floraison. On franchit cette ligne !"},
		],
	},
	"L1-C05-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Signal verrouillé. C’est bien la Citadelle de l’Éclipse… elle s’est rallumée."},
			{"speaker": "Guide", "text": "Tant qu’elle battra là-haut, le Port-Croissant ne sera jamais en paix."},
			{"speaker": "Guide", "text": "Cette fois, c’est nous qui montons jusqu’à ses remparts."},
		],
	},
	"L1-C06-01": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Ingénieure", "text": "La pulsation est presque assourdissante ici. Le cœur de la Citadelle tourne à pleine puissance."},
			{"speaker": "Guide", "text": "Déployez la serre-relais devant les remparts. On s’ouvre un chemin jusqu’au cœur."},
		],
	},
	"L1-C06-02": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Scientifique", "text": "Chaque sursaut de la Citadelle déclenche une vague. Les créatures tournent autour du cœur comme des papillons pris dans un orage."},
			{"speaker": "Ingénieure", "text": "Encore un verrou derrière le sceau de braise, et nous atteindrons la dernière porte."},
		],
	},
	"L1-C06-03": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Le sceau a cédé ! Le cœur de la Citadelle est juste derrière la dernière porte."},
			{"speaker": "Scientifique", "text": "Prudence… une présence immense s’est massée devant l’entrée."},
			{"speaker": "Guide", "text": "Un dernier effort. Pour le Port-Croissant."},
		],
	},
	"L1-C06-04": {
		"context": "map_intro",
		"lines": [
			{"speaker": "Ingénieure", "text": "Il me faut le temps de couper le cœur. Dès que je touche aux commandes, tout ce qui reste va fondre sur nous !"},
			{"speaker": "Scientifique", "text": "Umbro mène l’assaut ! Il protège son escorte, se soigne dès qu’il vacille… et chargera jusqu’au bout."},
			{"speaker": "Guide", "text": "Coupe ce cœur. Nous, on tient la dernière porte !"},
		],
	},
	"L1-C06-05": {
		"context": "map_victory",
		"lines": [
			{"speaker": "Ingénieure", "text": "Ça y est ! Le cœur s’éteint… plus aucun signal."},
			{"speaker": "Scientifique", "text": "Regarde Umbro et les siens… Ils reculent. La fièvre retombe enfin."},
			{"speaker": "Guide", "text": "C’est fini. L’archipel est sauvé. Rentrons chez nous."},
		],
	},
	"L1-C06-06": {
		"context": "city",
		"lines": [
			{"speaker": "Survivante", "text": "Les sirènes se sont tues… Ça faisait si longtemps."},
			{"speaker": "Guide", "text": "Le Port-Croissant est libre. Et tout ce qu’il nous reste à bâtir, on le fera en paix."},
			{"speaker": "Habitant", "text": "Et si on rallumait les guirlandes ce soir ?"},
		],
	},
	"L1-C06-07": {
		"context": "city",
		"lines": [
			{"speaker": "Habitant", "text": "On voulait juste retrouver un toit… et on a ramené cinq îles à la vie !"},
			{"speaker": "Guide", "text": "L’archipel de LUMA brille de nouveau. Et cette fois, ce sont ses habitants qui l’éclairent."},
		],
	},
	"L1-C06-08": {
		"context": "city",
		"lines": [
			{"speaker": "Scientifique", "text": "J’ai relu les derniers relevés du cœur avant sa coupure… La Citadelle ne fabriquait pas ce signal."},
			{"speaker": "Ingénieure", "text": "Elle ne faisait que renvoyer un écho. Quelque chose de bien plus loin au-delà des nuages."},
			{"speaker": "Guide", "text": "Alors… qu’est-ce que les créatures fuyaient vraiment ?"},
			{"speaker": "Scientifique", "text": "Je ne sais pas encore. Mais regarde l’horizon… une lueur répond déjà."},
		],
	},
	"L1-VILLE-01": {
		"context": "city",
		"lines": [
			{"speaker": "Habitant", "text": "Un toit, une fenêtre… On peut enfin poser nos valises !"},
			{"speaker": "Guide", "text": "Bienvenue chez toi."},
		],
	},
	"L1-VILLE-02": {
		"context": "city",
		"lines": [
			{"speaker": "Boulanger", "text": "Le four fonctionne ! Vous sentez cette odeur ?"},
			{"speaker": "Habitant", "text": "Ça sent la maison."},
		],
	},
	"L1-VILLE-03": {
		"context": "city",
		"lines": [
			{"speaker": "Habitant", "text": "Les trois voiles sont hissées sur le quai. Les navettes reprennent la mer !"},
			{"speaker": "Guide", "text": "La route vers Baie d’Écume est rouverte. L’archipel recommence à respirer."},
		],
	},
	"L1-VILLE-04": {
		"context": "city",
		"lines": [
			{"speaker": "Ingénieure", "text": "Les anneaux du Centre technologique brillent à nouveau. On va pouvoir étudier de nouvelles défenses pour nos tours."},
		],
	},
	"L1-VILLE-05": {
		"context": "city",
		"lines": [
			{"speaker": "Ingénieure", "text": "Les machines de l’Usine repartent. On peut désormais forger et améliorer nos modèles de tours."},
		],
	},
	"L1-VILLE-06": {
		"context": "city",
		"lines": [
			{"speaker": "Scientifique", "text": "Enfin un vrai laboratoire pour nos relevés ! Comprendre chaque espèce nous aidera à mieux défendre les serres."},
		],
	},
	"L1-VILLE-07": {
		"context": "city",
		"lines": [
			{"speaker": "Ingénieure", "text": "L’Atelier des modules est prêt. Nos découvertes vont pouvoir équiper directement chaque tour."},
		],
	},
	"L1-VILLE-08": {
		"context": "city",
		"lines": [
			{"speaker": "Habitant", "text": "Toutes les fenêtres sont rallumées… Tu te souviens du silence quand nous sommes revenus ?"},
			{"speaker": "Guide", "text": "Une île entière qui retrouve ses couleurs. Et il nous en reste encore à réveiller."},
		],
	},
}

static func has_scene(id: String) -> bool:
	return SCENES.has(id)

static func context_for(id: String) -> String:
	return SCENES[id].context if SCENES.has(id) else ""

static func lines_for(id: String) -> Array:
	return SCENES[id].lines if SCENES.has(id) else []

static func texts_for(id: String) -> PackedStringArray:
	var result := PackedStringArray()
	for entry in lines_for(id):
		result.append(entry.text)
	return result

static func map_intro_for(level_id: String) -> String:
	return MAP_INTROS.get(level_id, "")

static func map_victory_for(level_id: String) -> String:
	return MAP_VICTORIES.get(level_id, "")

static func building_scene_for(site_id: String) -> String:
	return BUILDING_SCENES.get(site_id, "")
