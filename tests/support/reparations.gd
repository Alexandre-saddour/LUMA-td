extends SceneTree
## Vérifier si la ville est finançable dès la victoire en C25. Reconstituer
## uniquement les achats validés et le solde de cette carte, sans rejouer la suite.
const Joueur := preload("res://tests/support/joueur.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "passe2")
	var resultats := {}
	for profil in Joueur.PROFILS:
		var file := FileAccess.open(dir.path_join(profil + ".jsonl"), FileAccess.READ)
		var lieux := PackedStringArray([CityState.LIGHTHOUSE])
		var recherches := PackedStringArray()
		while file.get_position() < file.get_length():
			var m: Dictionary = JSON.parse_string(file.get_line())
			if not m.vie:
				continue
			for achat in m.panier:
				match achat[0]:
					"lieu": lieux.append(achat[1])
					"tech": recherches.append(achat[1])
			if m.n == 25:
				var ville := CityState.new(Luma.campaign())
				ville.restore(lieux,null,null,recherches)
				assert(ville.built.size() == m.lieux and ville.income_per_wave == m.rente)
				var or_disponible := GoldWallet.new(int(m.fin))
				var cout := 0
				var achats := []
				for id in ville.sites:
					if id in ville.built:
						continue
					cout += int(ville.sites[id].coutOr)
					if ville.build(id, or_disponible):
						achats.append(id)
				resultats[profil] = {"lieux":m.lieux,"depart":m.fin,"cout":cout,
					"achats":achats,"total":ville.built.size(),"reste":or_disponible.balance}
				print(profil, " · ", resultats[profil])
				break
		file.close()
	var sortie := FileAccess.open(dir.path_join("reparations.json"), FileAccess.WRITE)
	sortie.store_string(JSON.stringify(resultats))
	sortie.close()
	quit()
