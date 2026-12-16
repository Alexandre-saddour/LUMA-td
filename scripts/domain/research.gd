class_name Research
extends RefCounted
## Le Centre technologique partage ses prérequis avec le catalogue et l’usine.

const COST := 1
const DOMAINS := {"ARM": "Armement", "CHI": "Chimie", "ENE": "Énergétique"}
# Les prérequis précèdent les recherches qui en dépendent.
const TECH := {
	"ARM_01": {"name": "Mécanique d’armement",
		"desc": "Débloque les recherches en balistique et en optique de précision.", "req": [], "icon": 0},
	"ARM_02": {"name": "Balistique lourde",
		"desc": "Permet aux tours de lancer des projectiles lourds et puissants.", "req": ["ARM_01"], "icon": 1},
	"ARM_03": {"name": "Calcul balistique",
		"desc": "Permet de calculer et de contrôler la trajectoire des projectiles.", "req": ["ARM_01"], "icon": 2},
	"ARM_04": {"name": "Optique de précision",
		"desc": "Permet aux tours de cibler avec précision les ennemis éloignés.", "req": ["ARM_01"], "icon": 3},
	"CHI_01": {"name": "Explosifs",
		"desc": "Permet d’infliger des dégâts de zone autour du point d’impact.", "req": [], "icon": 4},
	"CHI_02": {"name": "Dispersion des fluides",
		"desc": "Permet de répandre des substances sur les ennemis ou sur le terrain.", "req": [], "icon": 5},
	"CHI_03": {"name": "Corrosion",
		"desc": "Permet de créer des zones corrosives persistantes.", "req": [], "icon": 6},
	"CHI_04": {"name": "Cryogénie",
		"desc": "Permet de geler les ennemis pour freiner leur progression.", "req": [], "icon": 7},
	"CHI_05": {"name": "Inhibiteurs cellulaires",
		"desc": "Permet de perturber la régénération biologique des ennemis.", "req": [], "icon": 8},
	"ENE_01": {"name": "Stockage haute puissance",
		"desc": "Permet de stocker et de restituer l’énergie des dispositifs avancés.", "req": [], "icon": 9},
	"ENE_02": {"name": "Champs électromagnétiques",
		"desc": "Permet d’accélérer les projectiles et de perturber les boucliers ennemis.", "req": ["ENE_01"], "icon": 10},
}
const TOWERS := {
	"luciole": {"name": "Luciole",
		"desc": "Élimine les ennemis faibles grâce à une succession rapide de tirs.",
		"req": [], "cat": "Monocible", "icon": 0},
	"canon": {"name": "Canon lourd",
		"desc": "Inflige de lourds dégâts aux ennemis résistants et blindés, à faible cadence.",
		"req": ["ARM_02"], "cat": "Monocible", "icon": 1},
	"sniper": {"name": "Sniper",
		"desc": "Cible à grande distance les ennemis prioritaires, notamment les unités de soutien.",
		"req": ["ARM_03", "ARM_04"], "cat": "Monocible", "icon": 2},
	"comete": {"name": "Comète",
		"desc": "Élimine les groupes d’ennemis concentrés autour du point d’impact.",
		"req": ["ARM_03", "CHI_01"], "cat": "Dégâts de zone", "icon": 3},
	"railgun": {"name": "Railgun",
		"desc": "Touche plusieurs ennemis alignés sur une même ligne droite.",
		"req": ["ARM_02", "ENE_02"], "cat": "Dégâts de zone", "icon": 4},
	"artillerie": {"name": "Artillerie",
		"desc": "Bombarde au hasard les chemins actifs de toute la carte pour toucher les vagues dispersées.",
		"req": ["ARM_02", "ARM_03", "CHI_01"], "cat": "Dégâts de zone", "icon": 5},
	"acide": {"name": "Lance-acide",
		"desc": "Crée une zone corrosive qui touche les ennemis présents et ceux qui la traversent ensuite.",
		"req": ["CHI_02", "CHI_03"], "cat": "Dégâts de zone", "icon": 6},
	"givre": {"name": "Givre",
		"desc": "Gèle les ennemis pour les exposer plus longtemps aux défenses.",
		"req": ["CHI_02", "CHI_04"], "cat": "Contrôle", "icon": 7},
	"iem": {"name": "Tour IEM",
		"desc": "Neutralise les boucliers énergétiques des ennemis.",
		"req": ["ENE_02"], "cat": "Affaiblissement", "icon": 8},
	"inhibitrice": {"name": "Tour inhibitrice",
		"desc": "Perturbe ou empêche la régénération biologique des ennemis.",
		"req": ["CHI_02", "CHI_05"], "cat": "Affaiblissement", "icon": 9},
}

var learned := PackedStringArray()

func restore(saved: Variant = null) -> void:
	# Une sauvegarde ou un point de départ contient déjà le solde après achat.
	learned = PackedStringArray()
	if saved is PackedStringArray:
		for id in TECH:
			if id in saved and can_learn(id):
				learned.append(id)

func can_learn(id: String) -> bool:
	return id in TECH and id not in learned and missing(TECH[id].req).is_empty()

func learn(id: String, wallet: GoldWallet) -> bool:
	if not can_learn(id) or not wallet.spend(COST):
		return false
	learned.append(id)
	return true

func missing(requirements: Array) -> Array[String]:
	var result: Array[String] = []
	for id in requirements:
		if id not in learned:
			result.append(id)
	return result

func missing_for(tower: String) -> Array[String]:
	return missing(TOWERS[tower].req)

func progress(domain: String) -> String:
	var count := 0
	var total := 0
	for id in TECH:
		if id.begins_with(domain):
			total += 1
			count += int(id in learned)
	return "%d / %d" % [count, total]

func associated(id: String) -> Array[String]:
	var result: Array[String] = []
	for tower in TOWERS:
		if id in TOWERS[tower].req or (id == "ARM_01" and tower == "luciole"):
			result.append(tower)
	return result

func completed() -> Array[String]:
	var result: Array[String] = []
	for tower in TOWERS:
		if missing_for(tower).is_empty():
			result.append(tower)
	return result
