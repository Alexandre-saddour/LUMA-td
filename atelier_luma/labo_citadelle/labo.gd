extends "res://atelier_luma/commun/visionneuse.gd"

const CARTES := [
	{"titre": "La porte", "nom": "La Dernière Porte",
		"scene": preload("porte.tscn"), "image": preload("modeles/porte.png")},
	{"titre": "Le port", "nom": "Le Port des ombres",
		"scene": preload("port.tscn"), "image": preload("modeles/port.png")},
	{"titre": "Les chaînes", "nom": "Le Pont des chaînes",
		"scene": preload("chaines.tscn"), "image": preload("modeles/chaines.png")},
	{"titre": "Les terrasses", "nom": "Les Terrasses",
		"scene": preload("citadelle.tscn"), "image": preload("reference.png")}
]
var index := 0
var titre: Label
var suivant: Button
var precedent: Button
var bouton_pause: Button
var _instant := 0.
var _pause := false


func _ready() -> void:
	_installer(CARTES[0].scene, CARTES[0].image, CARTES[0].nom)
	_titre()
	_activer(Vue.DOUBLE)


func _entete() -> void:
	precedent = _bouton("‹", 2, 44, "←   •   Carte précédente", _changer.bind(-1))
	suivant = _bouton("›", 231, 44, "→   •   Carte suivante", _changer.bind(1))
	for fleche in [precedent, suivant]:
		fleche.add_theme_font_size_override("font_size", 34)
	titre = _texte("", Rect2(48, 12, 181, 50), 22, CLAIR)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texte("CITADELLE", Rect2(8, 67, 110, 30), 16, MENTHE)
	bouton_pause = _bouton("Pause", 119, 156, "P   •   Figer ou relancer les animations", _basculer)
	bouton_pause.position.y = 67
	bouton_pause.size.y = 30
	bouton_pause.add_theme_font_size_override("font_size", 18)


func _titre() -> void:
	titre.text = CARTES[index].titre
	get_window().title = "LUMA  •  Citadelle de l’éclipse  •  " + CARTES[index].nom


func _changer(pas: int) -> void:
	if plan.has_method("placer"):
		_instant = plan.secondes
	cadre.remove_child(plan)
	plan.free()
	index = posmod(index + pas, CARTES.size())
	plan = CARTES[index].scene.instantiate()
	cadre.add_child(plan)
	cadre.move_child(plan, 0)
	if plan.has_method("placer"):
		plan.en_pause = _pause
		plan.placer(_instant)
	cible.texture = CARTES[index].image
	centre *= cible.texture.get_size() / taille_carte
	taille_carte = cible.texture.get_size()
	for nom in interrupteurs:
		plan.couches[nom].visible = interrupteurs[nom].button_pressed
	_titre()
	_activer(choix)


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.visible = plan.has_method("placer")
	bouton_pause.disabled = not plan.visible
	if plan.visible and bouton_pause.visible:
		indication.text += "          P   •   Pause"


func _basculer() -> void:
	if not plan.visible or not plan.has_method("placer"):
		return
	_pause = not _pause
	plan.en_pause = _pause
	bouton_pause.text = "Reprendre" if _pause else "Pause"


func _origine() -> void:
	super()
	_instant = 0.
	_pause = false
	bouton_pause.text = "Pause"
	if plan.has_method("placer"):
		plan.placer(0.)
		plan.en_pause = false


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_P: _basculer()
			KEY_LEFT: _changer(-1)
			KEY_RIGHT: _changer(1)
	super(e)
