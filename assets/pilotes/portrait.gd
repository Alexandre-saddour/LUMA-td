@tool
extends TextureRect
## Portrait indépendant. Les deux listes sont disponibles dans l'inspecteur.
const PERSONNAGES := ["zelie", "tao", "alba", "nils", "mei"]
const TENUES := ["classique", "lunaire", "amanite"]
const PORTRAITS := [
	[preload("zelie/classique.webp"), preload("zelie/lunaire.webp"), preload("zelie/amanite.webp")],
	[preload("tao/classique.webp"), preload("tao/lunaire.webp"), preload("tao/amanite.webp")],
	[preload("alba/classique.webp"), preload("alba/lunaire.webp"), preload("alba/amanite.webp")],
	[preload("nils/classique.webp"), preload("nils/lunaire.webp"), preload("nils/amanite.webp")],
	[preload("mei/classique.webp"), preload("mei/lunaire.webp"), preload("mei/amanite.webp")]
]

@export_enum("Zélie", "Tao", "Alba", "Nils", "Mei") var personnage := 0:
	set(valeur):
		personnage = clampi(valeur, 0, PERSONNAGES.size() - 1)
		_actualiser()

@export_enum("Classique", "Lunaire", "Amanite") var tenue := 0:
	set(valeur):
		tenue = clampi(valeur, 0, TENUES.size() - 1)
		_actualiser()


func _ready() -> void:
	_actualiser()


func _actualiser() -> void:
	texture = PORTRAITS[personnage][tenue]


## Sélection par identifiants. En cas de faute de frappe, conserve le portrait affiché.
func choisir(pilote_id: String, tenue_id: String) -> bool:
	var a := PERSONNAGES.find(pilote_id)
	var b := TENUES.find(tenue_id)
	if a == -1 or b == -1:
		return false
	personnage = a
	tenue = b
	return true
