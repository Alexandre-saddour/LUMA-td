extends "res://tests/support/joueur.gd"
## Témoins supplémentaires, hors des dix profils comparés. Même partie neuve,
## mêmes erreurs et mêmes paiements. Seuls changent les choix indiqués ici.
const BASE := {"sobre":"reference", "sans":"mixte", "prevoyant":"mixte", "econome":"tacticien"}
var variante: String

func _init(id: String) -> void:
	variante = id
	super(BASE[id])

func _investir(s: GameSession, reserve: int) -> void:
	if variante == "sans":
		return
	if variante in ["prevoyant","econome"] and n == 20:
		var lieux := ["port-15","port-16","port-17","port-18"] if profil == "tacticien" else ["ecume-1","ecume-2","ecume-3"]
		s.menu("city")
		for lieu in lieux:
			_payer(s,lieu,0)
		s.back()
	super(s, reserve)

func _payer(s: GameSession, id: String, reserve: int) -> bool:
	# Réserver les dernières recettes aux modèles utilisés et au contre des soins.
	if variante in ["prevoyant","econome"] and n >= (21 if profil == "tacticien" else 24):
		if id not in ["GEN_09","M022","M029","canon speed 3","canon range 3"]:
			return true
		if id == "M022" or (id == "GEN_09" and n == 27):
			reserve = 0
	return super(s, id, reserve)

func _plan(s: GameSession, secteurs_par_voie: Array) -> void:
	super(s, secteurs_par_voie)
	if variante == "sobre":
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
			30: ceiling = 11100
		for i in sequence.size():
			if n == 27:
				sequence[i] = "luciole"
			if n in [28, 30] and i < 12:
				sequence[i] = "luciole" if i < 4 else "canon"
			rangs[i] = s.city.level_cap(s.game.level.tower(sequence[i]))
