extends "res://atelier_luma/commun/visionneuse.gd"
## Les 21 scènes sont autonomes. Seul le comparateur lit les PNG du skill.
const DOSSIER := "res://atelier_luma/labo_etudes/"
const REFERENCES := "res://.agents/skills/luma-map-art/references/images/"
const SERIES := ["glace", "citadelle", "couchant"]

@export var etude_initiale := "derive"
var cartes: Array[Dictionary] = []
var index := 0
var bouton_pause: Button
var precedent: Button
var suivant: Button
var selection: MenuButton
var numero: Label


func _ready() -> void:
	for profil in SERIES:
		var chemin := DOSSIER + str(profil) + "/"
		var serie: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(chemin + "dessin/plan.json"))
		for cle in serie.ordre:
			var fiche: Dictionary = serie[cle]
			if cle == etude_initiale:
				index = cartes.size()
			cartes.append({
				"cle": cle, "biome": serie.biome, "profil": profil, "nom": fiche.nom,
				"scene": chemin + cle + ".tscn",
				"source": REFERENCES + profil + "/" + fiche.get("modele", cle) + ".png"
			})
	_installer(load(cartes[index].scene), _modele(index), "Études de cartes")
	masque.z_index = 3
	separateur.z_index = 4
	get_viewport().texture_mipmap_bias = -.68
	_titre()
	_activer(Vue.DOUBLE)


func _modele(i: int) -> ImageTexture:
	# Le dossier .agents est volontairement hors import de la campagne.
	var source := Image.load_from_file(cartes[i].source)
	source.generate_mipmaps()
	return ImageTexture.create_from_image(source)


func _entete() -> void:
	precedent = _bouton("‹", 4, 46, "←   •   Carte précédente", _changer.bind(-1))
	suivant = _bouton("›", 228, 46, "→   •   Carte suivante", _changer.bind(1))
	for fleche in [precedent, suivant]:
		fleche.add_theme_font_size_override("font_size", 32)
	selection = MenuButton.new()
	selection.position = Vector2(54, 14)
	selection.size = Vector2(170, 50)
	selection.focus_mode = Control.FOCUS_NONE
	selection.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	selection.tooltip_text = "Choisir une étude"
	selection.add_theme_font_override("font", POLICE)
	selection.add_theme_font_size_override("font_size", 19)
	selection.add_theme_color_override("font_color", CLAIR)
	selection.add_theme_stylebox_override("hover", _style(Color("294565")))
	outils.add_child(selection)
	var liste := selection.get_popup()
	liste.add_theme_font_override("font", POLICE)
	liste.add_theme_font_size_override("font_size", 19)
	for i in cartes.size():
		if i == 0 or cartes[i].profil != cartes[i - 1].profil:
			liste.add_separator(cartes[i].biome)
		liste.add_radio_check_item("%02d   %s" % [i + 1, cartes[i].nom], i)
	liste.id_pressed.connect(_ouvrir)
	numero = _texte("", Rect2(8, 67, 82, 29), 17, MENTHE)
	bouton_pause = _bouton("Pause", 91, 183, "P   •   Figer ou relancer les animations", _basculer)
	bouton_pause.position.y = 68
	bouton_pause.size.y = 29
	bouton_pause.add_theme_font_size_override("font_size", 17)


func _titre() -> void:
	selection.text = plan.carte.titre + "  ▾"
	numero.text = "%02d / %d" % [index + 1, cartes.size()]
	get_window().title = "LUMA  •  %s  •  %s  (%d/%d)" % [
		cartes[index].biome, cartes[index].nom, index + 1, cartes.size()]
	var liste := selection.get_popup()
	for i in liste.item_count:
		if not liste.is_item_separator(i):
			liste.set_item_checked(i, liste.get_item_id(i) == index)


func _changer(pas: int) -> void:
	_ouvrir(posmod(index + pas, cartes.size()))


func _ouvrir(i: int) -> void:
	if i == index:
		return
	var pause: bool = plan.en_pause
	var instant: float = plan.secondes
	var modele := _modele(i)
	# Ne garder en mémoire que les grands calques de l’étude visible.
	cadre.remove_child(plan)
	plan.free()
	index = i
	plan = load(cartes[i].scene).instantiate()
	plan.en_pause = pause
	cadre.add_child(plan)
	cadre.move_child(plan, 0)
	plan.placer(instant)
	cible.texture = modele
	centre *= modele.get_size() / taille_carte
	taille_carte = modele.get_size()
	for cle in interrupteurs:
		plan.couches[cle].visible = interrupteurs[cle].button_pressed
	_activer(choix)
	_titre()


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.disabled = not plan.visible
	if plan.visible:
		indication.text = "←  →   Étude     •     " + indication.text + "          P   •   Pause"


func _basculer() -> void:
	plan.en_pause = not plan.en_pause
	bouton_pause.text = "Reprendre" if plan.en_pause else "Pause"


func _origine() -> void:
	super()
	plan.placer(0.)
	if plan.en_pause:
		_basculer()
	_activer(Vue.DOUBLE)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and not selection.get_popup().visible:
		match e.keycode:
			KEY_P:
				if plan.visible:
					_basculer()
			KEY_LEFT: _changer(-1)
			KEY_RIGHT: _changer(1)
	super(e)
