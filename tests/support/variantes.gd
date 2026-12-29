extends "res://tests/support/joueur.gd"
## Témoins supplémentaires, hors des dix profils comparés. Même partie neuve,
## mêmes erreurs et mêmes paiements. Seuls changent les choix indiqués ici.
const BASE := {"sobre":"reference", "sans":"mixte", "prevoyant":"mixte", "econome":"tacticien",
	"mixte_cible":"mixte", "tacticien_cible":"tacticien", "avant_finale":"reference"}
# Choix supplémentaires des deux variantes ciblées, avant les achats ordinaires.
const REPRISES := {
	"tacticien": {
		20: ["canon modules 1", "canon modules 2"],
		21: ["port-19", "port-20", "ecume-1"],
		22: ["ecume-2", "ecume-3"],
		26: ["givre modules 1", "M085"],
	},
	"mixte": {20: ["ecume-4", "ecume-5"]},
}
var variante: String
var cible := false

func _init(id: String) -> void:
	cible = id.ends_with("_cible")
	variante = {"mixte_cible":"prevoyant", "tacticien_cible":"econome"}.get(id, id)
	super(BASE.get(id, id))

func _investir(s: GameSession, reserve: int) -> void:
	if variante == "sans":
		return
	if variante in ["prevoyant","econome"] and n == 20:
		var lieux := ["port-15","port-16","port-17","port-18"] if profil == "tacticien" else ["ecume-1","ecume-2","ecume-3"]
		s.menu("city")
		for lieu in lieux:
			_payer(s,lieu,0)
		s.back()
	if cible:
		# Carillon vient d’être rencontré en C22.
		var priorites: Array = ["CHI_05", "GEN_09", "comete modules 1"] if n == 23 else REPRISES[profil].get(n, [])
		if priorites:
			s.menu("city")
			for id in priorites:
				_payer(s, id, 0)
			s.back()
	super(s, reserve)

func _payer(s: GameSession, id: String, reserve: int) -> bool:
	if cible and id in REPRISES[profil].get(n, []):
		return super(s, id, reserve)
	if cible and n >= 23 and id in ["CHI_05", "GEN_09", "comete modules 1"]:
		return super(s, id, 0)
	# Réserver les dernières recettes aux modèles utilisés et au contre des soins.
	if variante in ["prevoyant","econome"] and n >= (21 if profil == "tacticien" else 24):
		if id not in ["GEN_09","M022","M029","canon speed 3","canon range 3"]:
			return true
		if id == "M022" or (id == "GEN_09" and n == 27):
			reserve = 0
	return super(s, id, reserve)

func _plan(s: GameSession, secteurs_par_voie: Array) -> void:
	super(s, secteurs_par_voie)
	if variante in ["sobre", "avant_finale"]:
		if n == 21:
			# La quatrième Luciole couvre la fin de la seconde voie.
			assert(placement[3] == 9)
			var autre := placement.find(25)
			if autre >= 0:
				placement[autre] = 9
			placement[3] = 25
		elif n in [25,28,30]:
			ceiling = RENFORTS[n]
	elif variante in ["prevoyant","econome"]:
		match n:
			26: ceiling = 9060
			27: ceiling = 5400 if profil == "tacticien" else 5730
			28: ceiling = 8900
			29: ceiling = 9000
			30: ceiling = 12060 if cible and essai > 0 else 11100
		for i in sequence.size():
			if n == 27:
				sequence[i] = "luciole"
			if n in [28, 30] and i < 12:
				sequence[i] = "luciole" if i < 4 else "canon"
			rangs[i] = s.city.level_cap(s.game.level.tower(sequence[i]))

func _defendre(s: GameSession, w: int) -> void:
	super(s, w)
	if variante == "avant_finale" and n == 30 and w == s.game.waves.size() - 1:
		# Acquérir les apparences des Constellations et le solde de
		# l'Atelier tant que le boss reste à vaincre.
		s.menu("city")
		for id in SkinCollection.PRICES:
			if s.collection.tower_count() >= int(Research.CONSTELLATIONS.values().max()):
				break
			if id.get_slice("_", 0) in SkinCollection.TOWER_PRICES:
				_payer(s, id, 0)
		s.back()
		_investir(s, 0)
