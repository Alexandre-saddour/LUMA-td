extends "res://tests/support/arsenal.gd"
## Sur la dernière vague de la clairière, tester toutes les paires de socles.
## Rang 3 spécialisé, Usine complète, deux modules par modèle et aucun dégât antérieur.
## godot --headless --script res://tests/support/duos.gd -- passe2 [indice pas]
const MODELES := ["luciole", "comete"]
# Virages utilisés sur la carte 6 par les dix profils et les témoins.
const VIRAGES := [1, 3, 5, 7, 11, 15, 17]
const MONTAGES_LUCIOLE := [["M013", "M004"], ["M013", "M020"], ["M004", "M020"]]
var ville := CityState.new(Luma.campaign())

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "passe2")
	var debut := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var scene := preload("res://scenes/niveau_06.tscn").instantiate()
	niveau = scene.level
	plateau = scene.carte.layout()
	scene.free()
	ville.unlock_all()
	for modele in CityState.PLAYABLE_TOWERS:
		ville.research.equipment[modele] = PackedStringArray(Joueur.MONTAGES[modele])
	for i in range(debut, plateau.slots.size(), pas):
		if i + 1 in VIRAGES:
			_lucioles(dir, i)
		_givre(dir, i)
		var essais := []
		for j in range(i + 1, plateau.slots.size()):
			for a in MODELES:
				for b in MODELES:
					essais.append(_finale(i, j, a, b))
		var f := FileAccess.open(dir.path_join("duos-%02d.json" % (i+1)), FileAccess.WRITE)
		f.store_string(JSON.stringify(essais))
		f.close()
		print("Socle %d · %d tests" % [i+1, essais.size()])
		if i == 6:
			# Les socles 7 et 11 donnent le meilleur duo mixte du premier banc.
			# Compléter la matrice des neuf modèles sur ces deux virages.
			var autres := []
			for a in CityState.PLAYABLE_TOWERS:
				for b in CityState.PLAYABLE_TOWERS:
					if a not in MODELES or b not in MODELES:
						autres.append(_finale(6, 10, a, b))
			var fichier := FileAccess.open(dir.path_join("autres.json"), FileAccess.WRITE)
			fichier.store_string(JSON.stringify(autres))
			fichier.close()
			_tapis(dir)
		# Contrôler aussi les salves renforcées, à équipement constant sur les deux tours.
		ville.research.equipment.luciole = PackedStringArray(["M006", "M013"])
		var salves := []
		for j in range(i + 1, plateau.slots.size()):
			salves.append(_finale(i, j, "luciole", "luciole"))
		ville.research.equipment.luciole = PackedStringArray(Joueur.MONTAGES.luciole)
		f = FileAccess.open(dir.path_join("salves-%02d.json" % (i+1)), FileAccess.WRITE)
		f.store_string(JSON.stringify(salves))
		f.close()
	if debut == 0:
		# Isoler le dernier déplacement qui supprimait trois duos gagnants.
		var ancien := []
		var indice := plateau.slot_ids.find("Socle_14")
		assert(indice == 13)
		plateau.slots[indice] = Vector2(1904.656319, 827.0509978)
		for j in [2,4,11]:
			ancien.append(_finale(j-1, indice, "luciole", "comete"))
		var f := FileAccess.open(dir.path_join("ancien14.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(ancien))
		f.close()
	quit(int(erreurs > 0))

func _lucioles(dir: String, i: int) -> void:
	var essais := []
	for paire in MONTAGES_LUCIOLE:
		ville.research.equipment.luciole = PackedStringArray(paire)
		for socle in VIRAGES:
			if socle > i + 1:
				var perte: int = _finale(i, socle - 1, "luciole", "luciole").back()
				essais.append([i + 1, socle, paire[0], paire[1], perte])
	ville.research.equipment.luciole = PackedStringArray(Joueur.MONTAGES.luciole)
	var f := FileAccess.open(dir.path_join("lucioles-%02d.json" % (i + 1)), FileAccess.WRITE)
	f.store_string(JSON.stringify(essais))
	f.close()

## Le classement utilise Bombe écrasante. Tester aussi les 19 paires
## où un ou deux des socles reçoivent la branche Tapis de bombes.
func _tapis(dir: String) -> void:
	var essais := []
	for id in CityState.PLAYABLE_TOWERS:
		essais.append(_finale(6, 10, TowerRank.CARPET, id))
		essais.append(_finale(6, 10, id, TowerRank.CARPET))
	essais.append(_finale(6, 10, TowerRank.CARPET, TowerRank.CARPET))
	var f := FileAccess.open(dir.path_join("tapis.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(essais))
	f.close()
	print("Tapis de bombes · %d tests" % essais.size())

## Givre est le meilleur partenaire de Tapis sur les socles 7 et 11.
## Mesurer les deux ordres sur toutes les autres paires de socles.
func _givre(dir: String, i: int) -> void:
	var essais := []
	for j in range(i + 1, plateau.slots.size()):
		if i == 6 and j == 10:
			continue
		essais.append(_finale(i, j, TowerRank.CARPET, "givre"))
		essais.append(_finale(i, j, "givre", TowerRank.CARPET))
	var f := FileAccess.open(dir.path_join("givre-%02d.json" % (i+1)), FileAccess.WRITE)
	f.store_string(JSON.stringify(essais))
	f.close()

func _defenseur(jeu: Simulation, socle: int, choix: String) -> void:
	var modele := "artillerie" if choix == TowerRank.CARPET else choix
	_poser(jeu, socle, modele, 3, true, TowerRank.CARPET if choix == TowerRank.CARPET else "")
	assert(jeu.towers[socle].fitted == ville.research.equipment[modele])
	if modele == "artillerie":
		assert(jeu.towers[socle].specialization == (TowerRank.CARPET if choix == TowerRank.CARPET else TowerRank.CRUSHER))

func _finale(i: int, j: int, a: String, b: String) -> Array:
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
	jeu.wave = niveau.waves.size() - 1
	jeu.life = 10000
	_defenseur(jeu, i, a)
	_defenseur(jeu, j, b)
	jeu.launch()
	for tick in 28800:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	assert(jeu.state == "won")
	return [i+1, j+1, a, b, 10000 - jeu.life]
