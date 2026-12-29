extends "res://tests/support/arsenal.gd"
## Essais isolés de la version en jeu et de quatre témoins au rang 3 spécialisé.
## godot --headless --script res://tests/support/artillerie.gd -- passe2 [indice pas]
# Dégâts, rayon de l'explosion, délai de tir, portée (null pour toute la carte).
# Même version de Rang serré pour isoler l'effet des changements de la tour.
const VARIANTES := [
	[180, 132, 2.00, null],
	[180, 132, 2.40, null],
	[180, 132, 2.40, 3000],
	[142, 114, 2.85, 3000],
]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := "res://build/eval/" + (args[0] if args else "passe2")
	var debut := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))
	for i in range(debut, CAS.size(), pas):
		_preparer(i)
		# duplicate() seul partagerait les tableaux de tours et de rangs entre cartes.
		niveau = niveau.duplicate()
		niveau.towers = niveau.towers.duplicate()
		var mesures := {"n": niveau.number, "v": numero, "vide": _mesure(""), "essais": []}
		var modele := niveau.tower("artillerie")
		var j := niveau.towers.find(modele)
		niveau.towers[j] = modele.duplicate()
		niveau.towers[j].ranks = modele.ranks.duplicate()
		var original := modele.ranks[-1]
		var rang := original.duplicate() as TowerRank
		niveau.towers[j].ranks[-1] = rang
		var actuel := [rang.damage, rang.blast, rang.period, null if is_inf(rang.radius) else rang.radius]
		for option in [actuel] + VARIANTES:
			rang.damage = option[0]
			rang.blast = option[1]
			rang.period = option[2]
			rang.radius = INF if option[3] == null else option[3]
			var ligne := {"option": option}
			ligne.crusher = _mesure("artillerie", true, true, Joueur.MONTAGES.artillerie, TowerRank.CRUSHER)
			ligne.carpet = _mesure("artillerie", true, true, Joueur.MONTAGES.artillerie, TowerRank.CARPET)
			mesures.essais.append(ligne)
		assert(modele.ranks[-1] == original and original.period == actuel[2])
		var fichier := FileAccess.open(dossier.path_join("artillerie-%02d.json" % niveau.number), FileAccess.WRITE)
		fichier.store_string(JSON.stringify(mesures))
		fichier.close()
		print("Carte %d · vague %d · %d erreur(s)" % [niveau.number, numero, erreurs])
	quit(int(erreurs > 0))
