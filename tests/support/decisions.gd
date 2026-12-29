extends SceneTree
## Après une impasse, repartir de la dernière tentative, mêmes achats et
## mêmes moyens. Les autres choix ne se cumulent pas d'une copie à l'autre.
## godot --headless --script res://tests/support/decisions.gd -- dossier profils…
const Joueur := preload("res://tests/support/joueur.gd")
const Variante := preload("res://tests/support/variantes.gd")

class Reprise extends Variante:
	var choix: String
	var panier: Array
	var emplacements := []

	func _investir(s: GameSession, _reserve: int) -> void:
		# Les achats de la tentative perdue ont été remboursés.
		if panier:
			s.menu("city")
			for achat in panier:
				var achete := _payer(s, achat[1], 0)
				assert(achete, achat[1])
			s.back()

		if choix == "usine":
			s.menu("city")
			for stat in ["specialization", "speed", "range", "modules"]:
				for rang in range(1, mini(2, CityState.UPGRADE_LIMITS[stat]) + 1):
					var achete := _payer(s, "sniper %s %d" % [stat, rang], 0)
					assert(achete)
			s.menu("workshop")
			for i in 2:
				var equipe := s.equip_module("sniper", i, MONTAGES.sniper[i])
				assert(equipe)
			s.back()
			s.back()

	func _plan(s: GameSession, secteurs: Array) -> void:
		super(s, secteurs)
		match choix:
			"budget":
				ceiling = roundi(1.35 * ceiling)
			"socle":
				var indice := 3 if n == 21 else 1
				var autre: int = 25 if n == 21 else secteurs[voies[indice]].filter(
					func(j): return j not in placement)[0]
				var ancien: int = placement[indice]
				emplacements = [ancien + 1, autre + 1]
				if autre in placement:
					placement[placement.find(autre)] = ancien
				placement[indice] = autre
			"luciole":
				for i in mini(sequence.size(), s.game.board.routes.size()):
					sequence[i] = "luciole"
					rangs[i] = s.city.level_cap(s.game.level.tower("luciole"))
			"canon":
				for i in sequence.size():
					if sequence[i] == "sniper":
						sequence[i] = "canon"
						rangs[i] = s.city.level_cap(s.game.level.tower("canon"))
			"renfort":
				# Avancer la construction de la troisième tour sur la voie du boss.
				var nb := s.game.board.routes.size()
				var voie: int = s.game.waves.back().boss_index % nb
				var suivant := voies.find(voie, nb + 2)
				assert(suivant >= 0)
				for liste in [placement, sequence, rangs, voies]:
					liste.insert(nb, liste.pop_at(suivant))

	func _defendre(s: GameSession, w: int) -> void:
		super(s, w + 2 if choix == "anticiper" else w)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + args[0]
	for profil in args.slice(1):
		_comparer(profil, dir)
	quit()

func _comparer(profil: String, dir: String) -> void:
	var fichier := FileAccess.open(dir.path_join(profil + ".jsonl"), FileAccess.READ)
	var lieux := PackedStringArray([CityState.LIGHTHOUSE])
	var tech := PackedStringArray()
	var modules := PackedStringArray()
	var equipement: Dictionary[String, PackedStringArray] = {}
	var dernier := {}
	while fichier.get_position() < fichier.get_length():
		dernier = JSON.parse_string(fichier.get_line())
		if not dernier.vie and fichier.get_position() < fichier.get_length():
			continue
		if dernier.vie:
			for achat in dernier.panier:
				match achat[0]:
					"lieu": lieux.append(achat[1])
					"tech": tech.append(achat[1])
					"module": modules.append(achat[1])
		for v in dernier.vagues:
			for t in v.tours.values():
				equipement[t[0]] = PackedStringArray(t[4])
	if dernier.vie:
		return
	assert(dernier.essai > 1 or profil == "reference")
	for id in dernier.usine:
		for stat in dernier.usine[id]:
			dernier.usine[id][stat] = int(dernier.usine[id][stat])
	var scene = load("res://scenes/niveau_%02d.tscn" % int(dernier.n)).instantiate()
	var plateau: BoardLayout = scene.carte.layout()
	var niveau: LevelDefinition = scene.level
	scene.free()
	var secteurs := Joueur.secteurs(plateau)
	var options := ["temoin", "socle", "anticiper", "budget"]
	if niveau.number == 28:
		options.append("luciole")
	if niveau.number == 20:
		options.append("renfort")
	if niveau.number == 30 and profil == "specialiste":
		options.append_array(["canon", "usine"])
	var resultats := {}
	for choix in options:
		var s := Luma.new_session()
		s.profile.wallet = GoldWallet.new(int(dernier.depart))
		s.skip_story = true
		s.city.research.modules = modules.duplicate()
		s.city.restore(lieux, null, dernier.usine, tech)
		s.profile.restore_module_access(not modules.is_empty())
		s.city.research.restore_equipment(equipement)
		assert(s.city.built.size() == dernier.lieux and s.city.income_per_wave == dernier.rente)
		s.start(niveau, plateau)
		var pilote := Reprise.new(profil)
		pilote.choix = choix
		pilote.panier = dernier.panier
		var jeu := s.game
		var bilan := {"degats":0, "tirs":0, "fuites":0}
		jeu.events.damaged.connect(func(_t, _m, _p, d): bilan.degats += d)
		jeu.events.fired.connect(func(_t, _m): bilan.tirs += 1)
		jeu.events.leaked.connect(func(_m): bilan.fuites += 1)
		var gagne := pilote.tentative(s, secteurs, int(dernier.essai) - 1)
		bilan.achats = pilote.purchases
		assert(choix == "usine" or pilote.purchases == dernier.achats)
		if pilote.emplacements:
			bilan.socles = pilote.emplacements
		if choix == "temoin":
			var degats := 0
			for v in dernier.vagues:
				degats += int(v.degats)
			assert(not gagne and jeu.wave == dernier.vagues.size() and jeu.tower_spending == dernier.defense)
			assert(bilan.degats == degats)
		bilan.vie = jeu.life
		bilan.vague = jeu.wave
		bilan.defense = jeu.tower_spending
		bilan.tours = jeu.towers.size() - jeu.towers.count(null)
		resultats[choix] = bilan
		print(profil, " • ", choix, " • V", jeu.wave, " • ", jeu.life, " cœurs • ", bilan.defense, " or")
	var sortie := FileAccess.open(dir.path_join("decisions-" + profil + ".json"), FileAccess.WRITE)
	sortie.store_string(JSON.stringify(resultats))
