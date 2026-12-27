extends "res://atelier_luma/commun/visionneuse.gd"

const CARTES := [
	{"nom": "Les Carillons d’automne", "titre": "Les carillons",
		"scene": preload("carillons.tscn"), "image": preload("modeles/carillons.png")},
	{"nom": "Le Torii des marées", "titre": "Le torii",
		"scene": preload("torii.tscn"), "image": preload("modeles/torii.png")},
	{"nom": "La Brume des hortensias", "titre": "Les hortensias",
		"scene": preload("brume.tscn"), "image": preload("modeles/brume.png")},
	{"nom": "La Fenêtre du soir", "titre": "La fenêtre",
		"scene": preload("fenetre.tscn"), "image": preload("modeles/fenetre.png")},
	{"nom": "Les Éventails d’or", "titre": "Les éventails",
		"scene": preload("eventails.tscn"), "image": preload("modeles/eventails.png")},
	{"nom": "La Roue des carpes", "titre": "Les carpes",
		"scene": preload("roue.tscn"), "image": preload("modeles/roue.png")},
	{"nom": "La Vallée des lanternes", "titre": "Les lanternes",
		"scene": preload("lanternes.tscn"), "image": preload("modeles/lanternes.png")},
	{"nom": "Le Vent des bambous", "titre": "Les bambous",
		"scene": preload("bambous.tscn"), "image": preload("modeles/bambous.png")},
	{"nom": "L’étang", "titre": "L’étang",
		"scene": preload("etang.tscn"), "image": preload("modeles/etang.png")}
]
var index := 0
var titre: Label
var suivant: Button
var precedent: Button
var bouton_pause: Button


func _ready() -> void:
	_installer(CARTES[index].scene, CARTES[index].image, CARTES[index].nom)
	masque.z_index = 3
	separateur.z_index = 4
	_titre()
	_activer(Vue.DOUBLE)


func _entete() -> void:
	precedent = _bouton("‹", 2, 44, "←   •   Carte précédente", _changer.bind(-1))
	suivant = _bouton("›", 231, 44, "→   •   Carte suivante", _changer.bind(1))
	for fleche in [precedent, suivant]:
		fleche.add_theme_font_size_override("font_size", 34)
	titre = _texte("", Rect2(48, 12, 181, 50), 22, CLAIR)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texte("COUCHANT", Rect2(8, 67, 110, 30), 16, MENTHE)
	bouton_pause = _bouton("Pause", 119, 156, "P   •   Figer ou relancer les animations", _basculer)
	bouton_pause.position.y = 67
	bouton_pause.size.y = 30
	bouton_pause.add_theme_font_size_override("font_size", 18)


func _titre() -> void:
	titre.text = CARTES[index].titre
	get_window().title = "LUMA  •  Jardins du couchant  •  " + CARTES[index].nom


func _changer(pas: int) -> void:
	var pause: bool = plan.en_pause
	var instant: float = plan.secondes
	cadre.remove_child(plan)
	plan.free()
	index = posmod(index + pas, CARTES.size())
	plan = CARTES[index].scene.instantiate()
	plan.en_pause = pause
	cadre.add_child(plan)
	cadre.move_child(plan, 0)
	plan.placer(instant)
	cible.texture = CARTES[index].image
	centre *= cible.texture.get_size() / taille_carte
	taille_carte = cible.texture.get_size()
	for nom in interrupteurs:
		plan.couches[nom].visible = interrupteurs[nom].button_pressed
	_titre()
	_activer(choix)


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
