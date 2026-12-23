extends "res://atelier_luma/commun/visionneuse.gd"
## Une même caméra pour les six études. Le volet de gauche garde le bon
## modèle pendant un changement de carte, même avec la comparaison ouverte.
const SCENES := [preload("saule.tscn"),
		preload("cascades.tscn"),
		preload("racines.tscn"),
		preload("marais.tscn"),
		preload("spores.tscn"),
		preload("minuit.tscn")]
const MODELES := [preload("modeles/saule.png"),
		preload("modeles/cascades.png"),
		preload("modeles/racines.png"),
		preload("modeles/marais.png"),
		preload("modeles/spores.png"),
		preload("modeles/minuit.png")]
var index := 0
var bouton_pause: Button
var precedent: Button
var suivant: Button
var nom: Label
var numero: Label


func _ready() -> void:
	_installer(SCENES[index], MODELES[index], "Nuit des lucioles")
	masque.z_index = 3
	separateur.z_index = 4
	get_viewport().texture_mipmap_bias = -.68
	_titre()


func _entete() -> void:
	precedent = _bouton("‹", 4, 49, "←   •   Carte précédente", _changer.bind(-1))
	suivant = _bouton("›", 221, 49, "→   •   Carte suivante", _changer.bind(1))
	for fleche in [precedent,suivant]:
		fleche.add_theme_font_size_override("font_size", 32)
	nom = _texte("", Rect2(54, 14, 166, 50), 22, CLAIR)
	nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	numero = _texte("", Rect2(8, 67, 82, 29), 17, MENTHE)
	bouton_pause = _bouton("Pause", 91, 177, "P   •   Figer ou relancer les animations", _basculer)
	bouton_pause.position.y = 68
	bouton_pause.size.y = 29
	bouton_pause.add_theme_font_size_override("font_size", 17)


func _titre() -> void:
	nom.text = plan.titre
	numero.text = "%d / %d" % [index + 1, SCENES.size()]
	get_window().title = "LUMA  •  Nuit des lucioles  •  %s  (%d/6)" % [plan.nom, index + 1]


func _changer(pas: int) -> void:
	var pause: bool = plan.en_pause
	var instant: float = plan.secondes
	# Libérer les grands calques de l'étude précédente, conserver la caméra.
	cadre.remove_child(plan)
	plan.free()
	index = posmod(index + pas, SCENES.size())
	plan = SCENES[index].instantiate()
	plan.en_pause = pause
	cadre.add_child(plan)
	cadre.move_child(plan, 0)
	plan.placer(instant)
	cible.texture = MODELES[index]
	centre *= cible.texture.get_size() / taille_carte
	taille_carte = cible.texture.get_size()
	for cle in interrupteurs:
		plan.couches[cle].visible = interrupteurs[cle].button_pressed
	_activer(choix)
	_titre()


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.disabled = not plan.visible
	if plan.visible:
		indication.text += "          P   •   Pause"


func _basculer() -> void:
	plan.en_pause = not plan.en_pause
	bouton_pause.text = "Reprendre" if plan.en_pause else "Pause"


func _origine() -> void:
	super()
	plan.placer(0.)
	if plan.en_pause:
		_basculer()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_P:
				if plan.visible:
					_basculer()
			KEY_LEFT: _changer(-1)
			KEY_RIGHT: _changer(1)
	super(e)
