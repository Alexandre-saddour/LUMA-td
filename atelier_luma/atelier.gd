extends Node2D
## Atelier local indépendant du jeu. L'image d'essai ne quitte jamais la mémoire.

const Apercu := preload("res://atelier_luma/apercu.gd")
const Famille := Apercu.Famille
const MODES := ["Tour complète", "Tête sur base", "Créature", "Décor"]
const DOSSIER := "res://atelier_luma/Guide/Exemples/"
const EXEMPLES := [
	{"nom": "Givre", "fichier": "givre_01.png", "mode": Famille.TOUR},
	{"nom": "Luciole", "fichier": "luciole_01.png", "mode": Famille.TOUR},
	{"nom": "Comète", "fichier": "comete_01.png", "mode": Famille.TOUR},
	{"nom": "Base de Luciole", "fichier": "base_luciole.png", "mode": Famille.TOUR},
	{"nom": "Tête de Luciole", "fichier": "luciole_tete_so.png", "mode": Famille.TETE},
	{"nom": "Tête de Comète", "fichier": "comete_tete_so.png", "mode": Famille.TETE},
	{"nom": "Pom", "fichier": "pom_droite.png", "mode": Famille.CREATURE},
	{"nom": "Filou", "fichier": "filou_droite.png", "mode": Famille.CREATURE},
	{"nom": "Méduse", "fichier": "meduse_droite.png", "mode": Famille.CREATURE},
	{"nom": "Carapace", "fichier": "carapace_droite.png", "mode": Famille.CREATURE},
	{"nom": "Bourgeons", "fichier": "bourgeons.png", "mode": Famille.DECOR},
	{"nom": "Corail haut", "fichier": "corail_haut.png", "mode": Famille.DECOR},
	{"nom": "Cristal mauve", "fichier": "cristal_mauve.png", "mode": Famille.DECOR},
	{"nom": "Pousse", "fichier": "pousse.png", "mode": Famille.DECOR},
	{"nom": "Serre", "fichier": "serre.png", "mode": Famille.DECOR},
]
const CREME := Color("fff6dd")
const MENTHE := Color("92ffe0")
const ENCRE := Color("241542")
const LILAS := Color("e4d7fd")

@export var niveau: LevelDefinition
@onready var jardin: MapView = $Jardin
@onready var socle: BuildSlot = $Jardin/Socles/Socle_03
@onready var outils: CanvasLayer = $Outils
@onready var apercu: Apercu = $Apercu
var exemples := MenuButton.new()
var source: Texture2D
var nom := ""
var mode := Famille.TOUR
var comparaison := false
var selection := ButtonGroup.new()
var choix: Array[Button] = []
var taille := HSlider.new()
var decalage := HSlider.new()
var info := Label.new()
var mesure := Label.new()
var hauteur := Label.new()
var legende := Label.new()
var ouvrir := FileDialog.new()
var valeurs := ColorRect.new()
var _plafond := -1
var _economie := false
var _repos := 0
var _fichier := ""
var _modification := 0
var _prochain_controle := 0

func _ready() -> void:
	# Seul l’Atelier lancé dans sa propre fenêtre pilote la boucle du moteur.
	if get_viewport() == get_tree().root and DisplayServer.get_name() != "headless":
		_plafond = Engine.max_fps
		_economie = OS.low_processor_usage_mode
		get_window().focus_entered.connect(_reveiller)
		get_window().size_changed.connect(_reveiller)
	else:
		set_process(false)
	# La carte d’essai conserve les tours du jardin, sauf au point de comparaison.
	var plateau := jardin.layout()
	plateau.starters.erase(socle.get_index())
	var partie := Simulation.new(niveau, plateau, Luma.campaign())
	jardin.bind(partie)
	jardin.actualiser(partie, -1, -1, "", 0.0)
	jardin.portee.hide()
	apercu.configurer(jardin.skin, plateau.slots[socle.get_index()])
	_construire()
	_mode(Famille.TOUR)
	get_window().focus_exited.connect(_fin_comparaison)

func _exit_tree() -> void:
	if _plafond >= 0:
		Engine.max_fps = _plafond
		OS.low_processor_usage_mode = _economie
		_plafond = -1

func _reveiller() -> void:
	if _plafond < 0:
		return
	if not _repos:
		Engine.max_fps = _plafond
		OS.low_processor_usage_mode = _economie
	_repos = Time.get_ticks_msec() + 750

func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_msec()
	if _repos and maintenant >= _repos:
		_repos = 0
		# Au premier plan, garder la lecture rapide des entrées. Sans changement
		# le mode économique supprime déjà les dessins de la scène statique.
		OS.low_processor_usage_mode = true
		if not get_window().has_focus():
			Engine.max_fps = mini(15, _plafond) if _plafond else 15
	if _fichier and maintenant >= _prochain_controle:
		_prochain_controle = maintenant + 500
		var date := FileAccess.get_modified_time(_fichier)
		if date and date != _modification:
			_modification = date
			charger(_fichier)

func _boite(fond: Color, bord: Color, rayon := 25) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(2)
	style.set_corner_radius_all(rayon)
	return style

func _placer(c: Control, rect: Rect2) -> void:
	outils.add_child(c)
	c.position = rect.position
	c.size = rect.size
	c.add_theme_font_override("font", jardin.skin.font)

func _fond(rect: Rect2) -> void:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", _boite(Color("28174af7"), Color("9469bc"), 34))
	_placer(p, rect)

func _texte(l: Label, texte: String, rect: Rect2, taille_px := 26, ton := CREME) -> void:
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.add_theme_font_size_override("font_size", taille_px)
	l.add_theme_color_override("font_color", ton)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.text = texte
	_placer(l, rect)

func _habiller(b: Button, nom_bouton: String, rect: Rect2, accent := false) -> void:
	b.text = nom_bouton
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 25)
	for etat in ["normal", "hover", "pressed", "hover_pressed"]:
		var actif: bool = accent or etat.contains("pressed")
		var fond := MENTHE if actif else Color("533283")
		if etat.contains("hover"):
			fond = fond.lightened(0.17)
		b.add_theme_stylebox_override(etat, _boite(fond, Color("cafff1") if actif else Color("9469bc")))
		b.add_theme_color_override("font_" + ("" if etat == "normal" else etat + "_") + "color", ENCRE if actif else CREME)
	_placer(b, rect)

func _bouton(nom_bouton: String, rect: Rect2, rappel: Callable, accent := false) -> Button:
	var b := Button.new()
	_habiller(b, nom_bouton, rect, accent)
	b.pressed.connect(rappel)
	return b

func _menu_exemples() -> void:
	_habiller(exemples, "Exemples  ▾", Rect2(1152, 29, 213, 58))
	var menu := exemples.get_popup()
	var precedent := -1
	for i in EXEMPLES.size():
		var exemple: Dictionary = EXEMPLES[i]
		if exemple.mode != precedent:
			menu.add_separator(MODES[exemple.mode], EXEMPLES.size() + exemple.mode)
			precedent = exemple.mode
		menu.add_item(exemple.nom, i)
	menu.id_pressed.connect(_exemple)

func _exemple(index: int) -> void:
	var exemple: Dictionary = EXEMPLES[index]
	if charger(ProjectSettings.globalize_path(DOSSIER + exemple.fichier)):
		_mode(exemple.mode)

func _curseur(s: HSlider, rect: Rect2, mini: int, maxi: int) -> void:
	s.min_value = mini
	s.max_value = maxi
	s.step = 1
	s.focus_mode = Control.FOCUS_NONE
	s.value_changed.connect(func(_x): _rafraichir())
	_placer(s, rect)

func _construire() -> void:
	# La désaturation concerne uniquement la carte, sous les commandes.
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D capture : hint_screen_texture, filter_linear;
void fragment() {
	vec3 c = textureLod(capture, SCREEN_UV, 0.0).rgb;
	float v = dot(c, vec3(0.2126, 0.7152, 0.0722));
	COLOR = vec4(vec3(v), 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	valeurs.material = mat
	valeurs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	valeurs.hide()
	_placer(valeurs, Rect2(0, 0, 1920, 1080))
	_fond(Rect2(36, 16, 1848, 84))
	_texte(Label.new(), "LUMA   /   Atelier visuel", Rect2(69, 21, 390, 74), 31, MENTHE)
	_texte(info, "", Rect2(449, 21, 690, 74), 25)
	_menu_exemples()
	_bouton("Retirer", Rect2(1384, 29, 156, 58), _retirer)
	_bouton("Ouvrir une image", Rect2(1558, 29, 302, 58), ouvrir.popup_centered_ratio.bind(0.78), true)
	_fond(Rect2(36, 874, 1848, 185))
	for i in MODES.size():
		var b := _bouton(MODES[i], Rect2(63 + 239 * i, 895, 224, 60), _mode.bind(i))
		b.toggle_mode = true
		b.button_group = selection
		choix.append(b)
	_texte(legende, "", Rect2(69, 974, 935, 58), 24, LILAS)
	_texte(mesure, "", Rect2(1039, 889, 297, 48), 25, MENTHE)
	_texte(hauteur, "", Rect2(1039, 964, 297, 48), 25, MENTHE)
	_curseur(taille, Rect2(1040, 937, 398, 26), 30, 240)
	_curseur(decalage, Rect2(1040, 1010, 398, 26), -70, 70)
	var gris := _bouton("Niveaux de gris", Rect2(1480, 895, 375, 60), _niveaux_de_gris)
	gris.toggle_mode = true
	_bouton("Recentrer", Rect2(1480, 974, 375, 60), func(): _mode(mode))
	ouvrir.title = "Choisis un sprite PNG ou WebP"
	ouvrir.access = FileDialog.ACCESS_FILESYSTEM
	ouvrir.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	ouvrir.filters = PackedStringArray(["*.png,*.webp ; Images PNG et WebP"])
	ouvrir.current_dir = ProjectSettings.globalize_path(DOSSIER)
	ouvrir.file_selected.connect(charger)
	add_child(ouvrir)

func _niveaux_de_gris() -> void:
	_reveiller()
	valeurs.visible = not valeurs.visible

func charger(path: String) -> bool:
	_reveiller()
	if path.get_extension().to_lower() not in ["png", "webp"]:
		info.text = "Format non pris en charge. Choisis un PNG ou un WebP."
		return false
	var image := Image.new()
	if image.load(path) != OK or image.is_empty():
		info.text = "Image illisible. La sélection précédente est conservée."
		return false
	source = ImageTexture.create_from_image(image)
	_fichier = path
	_modification = FileAccess.get_modified_time(path)
	nom = path.get_file()
	if not image.detect_alpha():
		nom += "   •   Fond opaque"
	_rafraichir()
	return true

func _retirer() -> void:
	_fichier = ""
	source = null
	nom = ""
	_mode(mode)

func _mode(i: Famille) -> void:
	mode = i
	choix[i].button_pressed = true
	taille.set_value_no_signal(apercu.reperes[i].dimension)
	decalage.set_value_no_signal(0)
	socle.actualiser(mode in [Famille.TOUR, Famille.TETE], 0, "")
	_rafraichir()

func _fin_comparaison() -> void:
	comparaison = false
	_rafraichir()

func _input(e: InputEvent) -> void:
	_reveiller()
	if not e is InputEventKey or e.echo:
		return
	if e.keycode == KEY_SPACE and not e.pressed:
		_fin_comparaison()
		return
	if not e.pressed or ouvrir.visible or exemples.get_popup().visible:
		return
	if e.keycode == KEY_SPACE:
		comparaison = true
		_rafraichir()
	elif e.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
		_mode((e.keycode - KEY_1) as Famille)

func _rafraichir() -> void:
	_reveiller()
	var repere := apercu.reperes[mode]
	var exemple := source == null or comparaison
	var actif := repere.texture if exemple else source
	var cible: float = repere.dimension if comparaison else taille.value
	var dy := 0.0 if comparaison else decalage.value
	var s := apercu.afficher(mode, actif, cible, dy)
	var titre := "Exemple   •   " + repere.nom if exemple else nom
	info.text = "%s     /     %d × %d px dans le jeu" % [titre, roundi(s.x), roundi(s.y)]
	mesure.text = ("Hauteur" if mode == Famille.TETE else "Largeur") + "   %d px" % cible
	hauteur.text = "Décalage vertical   %+d px" % dy
	legende.text = "Maintiens Espace pour revoir %s à sa taille d’origine." % repere.nom
