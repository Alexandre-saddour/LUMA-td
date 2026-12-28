extends SceneTree
## Après chaque victoire, essayer les réparations sur une copie sans reporter
## leurs revenus ni leurs dépenses sur la suite du parcours réellement joué.
const Joueur := preload("res://tests/support/joueur.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "mesures")
	var resultats := {}
	for profil in Joueur.PROFILS.keys() + preload("res://tests/support/variantes.gd").BASE.keys():
		if not FileAccess.file_exists(dir.path_join(profil + ".jsonl")):
			continue
		var file := FileAccess.open(dir.path_join(profil + ".jsonl"), FileAccess.READ)
		var lieux := PackedStringArray([CityState.LIGHTHOUSE])
		var recherches := PackedStringArray()
		var apparences := PackedStringArray()
		var occasions := []
		while file.get_position() < file.get_length():
			var m: Dictionary = JSON.parse_string(file.get_line())
			if not m.vie:
				continue
			for achat in m.panier:
				match achat[0]:
					"lieu": lieux.append(achat[1])
					"tech": recherches.append(achat[1])
					"skin": apparences.append(achat[1])
			var ville := CityState.new(Luma.campaign())
			ville.restore(lieux, null, null, recherches)
			assert(ville.built.size() == m.lieux and ville.income_per_wave == m.rente)
			var portefeuille := GoldWallet.new(int(m.fin))
			var cout := 0
			var achats := []
			for id in ville.sites:
				if id in ville.built:
					continue
				cout += int(ville.sites[id].coutOr)
				if ville.build(id, portefeuille):
					achats.append(id)
			occasions.append({"lieux":m.lieux,"depart":m.fin,"cout":cout,
				"achats":achats,"total":ville.built.size(),"reste":portefeuille.balance})
			if m.n == Luma.campaign().level_ids.size():
				# Autre copie du solde final, après les achats réellement joués.
				var collection := SkinCollection.new()
				collection.restore(apparences, PackedStringArray())
				var solde := GoldWallet.new(int(m.fin))
				for id in SkinCollection.PRICES:
					if id not in collection.owned:
						collection.purchase(id, solde)
				occasions.back().collection = collection.owned.size()
				occasions.back().soldeSkins = solde.balance
		resultats[profil] = occasions
		file.close()
	var sortie := FileAccess.open(dir.path_join("reparations.json"), FileAccess.WRITE)
	sortie.store_string(JSON.stringify(resultats))
	sortie.close()
	print("Vérification des réparations après chaque victoire · %d parcours" % resultats.size())
	quit()
