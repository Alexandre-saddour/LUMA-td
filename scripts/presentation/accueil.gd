extends Control

const JARDIN := "res://scenes/niveau_01.tscn"
const VIGNETTES := preload("res://assets/atlas/nacre/cartes_bis.webp")
const COURONNE := preload("res://assets/atlas/nacre/couronne/vignettes.webp")
const DESERT := preload("res://assets/atlas/desert/solaire.webp")
const CHARGEMENT := preload("res://scenes/chargement.tscn")
const POLICE := preload("res://assets/hud/nacre/Nunito-Black.woff2")
const FORMAT := Vector2(3840, 2160)
const MODES := {"auto": "Automatique", "fluidite": "Fluidité", "eco": "Économie d’énergie"}

@onready var illustration: Node2D = $Illustration
@onready var menu: Control = $Menu
@onready var continuer: Button = $Menu/Continuer
@onready var nouvelle: Button = $Menu/NouvellePartie
@onready var parametres: Button = $Menu/Parametres
@onready var dialogue: PanelContainer = $Voile/Dialogue
@onready var contenu: VBoxContainer = $Voile/Dialogue/Contenu
@onready var options: VBoxContainer = contenu.get_node("Options")
@onready var cartes_bis: GridContainer = contenu.get_node("CartesBis")
@onready var retour: Button = contenu.get_node("Actions/Retour")
@onready var effacer: Button = contenu.get_node("Actions/Effacer")
@onready var echarpe: Sprite2D = $Illustration/Astronaute/astro_echarpe
@onready var hauteur_echarpe := echarpe.position.y
var stockage: Preferences
var session: GameSession
var plein_ecran: CheckButton
var origine: Button
var apercu: Node2D
var bouton_sacre: Button
var temps := 0.0


func _ready() -> void:
	var lancement := stockage == null
	if lancement:
		stockage = Preferences.new()
	session = Luma.new_session()
	stockage.read(session, session.campaign.level_ids[1])
	if lancement and session.fullscreen and get_viewport() == get_tree().root:
		GameWindow.set_fullscreen(get_window(), true)
	continuer.disabled = not stockage.has_progress()
	var principal := nouvelle if continuer.disabled else continuer
	for bouton in menu.get_children():
		_styliser(bouton, bouton == principal)
	principal.grab_focus()
	continuer.pressed.connect(_jouer.bind(false))
	nouvelle.pressed.connect(_nouvelle_partie)
	$Menu/CarteBis.pressed.connect(_choisir_carte)
	parametres.pressed.connect(_parametres)
	$Menu/Quitter.pressed.connect(get_tree().quit)
	_preparer_dialogue()
	menu.draw.connect(_dessiner_titre)
	resized.connect(_adapter)
	_adapter()


func _adapter() -> void:
	# Les personnages gardent leurs proportions. Le ciel et les nuages
	# prolongent le décor jusqu'aux bords sur les écrans plus larges ou hauts.
	var facteur := minf(size.x / FORMAT.x, size.y / FORMAT.y)
	illustration.scale = Vector2.ONE * facteur
	illustration.position = (size - FORMAT * facteur) / 2
	var surface := size / facteur
	var marge := (surface - FORMAT) / 2
	$Illustration/Ciel.position = -marge
	$Illustration/Ciel.scale = surface / FORMAT
	$Illustration/Nuages.scale.x = surface.x / FORMAT.x
	$Illustration/Nuages.position = Vector2(-marge.x, marge.y)
	menu.scale = Vector2.ONE * facteur * 2
	menu.position = illustration.position + Vector2(660, 1000) * facteur - menu.size * facteur
	dialogue.scale = menu.scale
	_centrer_dialogue()
	if apercu:
		apercu.scale = menu.scale
		apercu.position = illustration.position


func _process(delta: float) -> void:
	if apercu:
		var sacre := apercu.get_node("Couronne/Sacre")
		sacre.son(session.sound_volume, session.mute_in_background and not get_window().has_focus())
		sacre.actualiser(0.0, delta, Vector2.ZERO)
		return
	# Sur macOS, le mode de la fenêtre change après le signal de redimensionnement.
	if plein_ecran and plein_ecran.is_visible_in_tree():
		plein_ecran.set_pressed_no_signal(GameWindow.is_fullscreen(get_window()))
	temps += delta
	$Illustration/Luma.position.y = 14 * sin(temps * 1.2)
	$Illustration/Astronaute.position.y = 19 * sin(temps * 1.5)
	echarpe.position.y = hauteur_echarpe + 7 * sin(temps * 3)
	$Illustration/Etincelle/etoile_halo.modulate.a = 0.8 + 0.2 * sin(temps * 3)
	$Illustration/Rochers.position.y = 11 * sin(temps * 0.9)
	for etoile in $Illustration/Etoiles.get_children():
		etoile.modulate.a = 0.78 + 0.22 * sin(temps * 2 + etoile.get_index())


func _dessiner_titre() -> void:
	var position_titre := Vector2(0, 215)
	var ombre := Color("102477")
	menu.draw_string_outline(POLICE, position_titre + Vector2(0, 12), "LUMA",
		HORIZONTAL_ALIGNMENT_CENTER, menu.size.x, 190, 12, ombre)
	menu.draw_string_outline(POLICE, position_titre, "LUMA",
		HORIZONTAL_ALIGNMENT_CENTER, menu.size.x, 190, 7, Color("77ecff"))
	menu.draw_string(POLICE, position_titre, "LUMA",
		HORIZONTAL_ALIGNMENT_CENTER, menu.size.x, 190, Color.WHITE)
	menu.draw_string(POLICE, Vector2(0, 282), "Les jardins orbitaux",
		HORIZONTAL_ALIGNMENT_CENTER, menu.size.x, 42, Color("b9eaff"))


func _styliser(bouton: Button, principal := false) -> void:
	var fond := Color("69f5e2") if principal else Color("183b96")
	var encre := Color("082568") if principal else Color.WHITE
	bouton.add_theme_font_override("font", POLICE)
	bouton.add_theme_font_size_override("font_size", 36)
	for etat in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		bouton.add_theme_color_override(etat, encre)
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.set_corner_radius_all(40)
	style.border_color = Color("23b8cf") if principal else Color("102578")
	style.border_width_bottom = 7
	style.shadow_color = Color("07175880")
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 6)
	bouton.add_theme_stylebox_override("normal", style)
	var inactif := style.duplicate()
	inactif.bg_color = Color("233c82")
	bouton.add_theme_stylebox_override("disabled", inactif)
	bouton.add_theme_color_override("font_disabled_color", Color("96a9dc"))
	var survol := style.duplicate()
	survol.bg_color = fond.lightened(0.13)
	bouton.add_theme_stylebox_override("hover", survol)
	var appui := style.duplicate()
	appui.bg_color = fond.darkened(0.08)
	appui.border_width_bottom = 2
	bouton.add_theme_stylebox_override("pressed", appui)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_corner_radius_all(45)
	focus.set_expand_margin_all(7)
	focus.set_border_width_all(3)
	focus.border_color = Color("fff3b1")
	bouton.add_theme_stylebox_override("focus", focus)
	bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _preparer_dialogue() -> void:
	var cadre := StyleBoxFlat.new()
	cadre.bg_color = Color("0d2663")
	cadre.set_corner_radius_all(42)
	cadre.set_content_margin_all(44)
	cadre.border_color = Color("77ecff")
	cadre.set_border_width_all(3)
	dialogue.add_theme_stylebox_override("panel", cadre)
	dialogue.theme = Theme.new()
	dialogue.theme.default_font = POLICE
	dialogue.theme.default_font_size = 30
	dialogue.theme.set_icon("checked", "CheckButton", HudCanvas.SYMBOLS.caseCochee)
	dialogue.theme.set_icon("unchecked", "CheckButton", HudCanvas.SYMBOLS.caseVide)
	dialogue.resized.connect(_centrer_dialogue)
	_styliser(retour, true)
	_styliser(effacer)
	retour.pressed.connect(_fermer)
	effacer.pressed.connect(_jouer.bind(true))


func _centrer_dialogue() -> void:
	dialogue.position = (size - dialogue.size * dialogue.scale) / 2


func _ajouter_carte(numero: int, titre: String, planche: Texture2D, index: int, lecture := false) -> void:
	var taille := VIGNETTES.get_size() / 2
	var vignette := AtlasTexture.new()
	vignette.atlas = planche
	vignette.region = Rect2(Vector2(index % 2, floori(index / 2.0)) * taille, taille)
	var choix := Button.new()
	choix.name = "ApercuSacre" if lecture else "Carte_%02d_bis" % numero
	_styliser(choix, lecture)
	choix.add_theme_font_size_override("font_size", 25)
	choix.add_theme_constant_override("h_separation", 9)
	choix.add_theme_constant_override("icon_max_width", 368)
	choix.custom_minimum_size = Vector2(400, 289)
	choix.icon = vignette
	choix.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choix.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	choix.text = "%d bis · %s" % [numero, titre]
	if lecture:
		bouton_sacre = choix
		choix.pressed.connect(_voir_sacre)
	else:
		choix.pressed.connect(_jouer.bind(false, "res://scenes/niveau_%02d_bis.tscn" % numero))
	cartes_bis.add_child(choix)


func _choisir_carte() -> void:
	if not cartes_bis.get_child_count():
		_ajouter_carte(1, "La pluie des Perséides", VIGNETTES, 0)
		_ajouter_carte(2, "La Spirale de Nacre", VIGNETTES, 1)
		_ajouter_carte(3, "Les Orbites jumelles", VIGNETTES, 2)
		_ajouter_carte(4, "Le Détroit de l’infini", VIGNETTES, 3)
		_ajouter_carte(5, "La Couronne de l’infini", COURONNE, 0)
		_ajouter_carte(5, "Voir la transformation", COURONNE, 1, true)
		_ajouter_carte(11, "Les Salines du Soleil", DESERT, 0)
		_ajouter_carte(12, "La Passe des vents", DESERT, 1)
	_ouvrir($Menu/CarteBis, "Cartes bis", "Sauvegardes séparées  ·  I pour masquer l’interface")
	cartes_bis.show()
	cartes_bis.get_child(0).grab_focus()


func _voir_sacre() -> void:
	$Voile.hide()
	illustration.hide()
	apercu = Node2D.new()
	add_child(apercu)
	apercu.add_child(load("res://scenes/couronne.tscn").instantiate())
	var sacre := apercu.get_node("Couronne/Sacre")
	for i in 2:
		var bouton := Button.new()
		_styliser(bouton, i == 1)
		bouton.text = "Retour" if i == 0 else "Revoir"
		bouton.size = Vector2(232, 72)
		bouton.position = Vector2(708 + i * 272, 984)
		bouton.z_index = 10
		apercu.add_child(bouton)
		if i == 0:
			bouton.pressed.connect(_fermer_apercu)
		else:
			bouton.pressed.connect(sacre.jouer)
			bouton.grab_focus()
	_adapter()
	sacre.son(session.sound_volume, session.mute_in_background and not get_window().has_focus())
	sacre.jouer()


func _fermer_apercu() -> void:
	apercu.queue_free()
	apercu = null
	illustration.show()
	$Voile.show()
	bouton_sacre.grab_focus()


func _ouvrir(bouton: Button, titre: String, message := "", confirmation := false) -> void:
	origine = bouton
	menu.hide()
	$Voile.show()
	contenu.get_node("Titre").text = titre
	contenu.get_node("Message").text = message
	contenu.get_node("Message").visible = not message.is_empty()
	options.visible = bouton == parametres and message.is_empty()
	cartes_bis.hide()
	effacer.visible = confirmation
	retour.text = "Annuler" if confirmation else "Retour"
	dialogue.set_deferred("size", Vector2(780, 0))
	retour.grab_focus()


func _fermer() -> void:
	$Voile.hide()
	menu.show()
	origine.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if apercu and event.is_action_pressed("ui_cancel"):
		_fermer_apercu()
		get_viewport().set_input_as_handled()
	elif $Voile.visible and event.is_action_pressed("ui_cancel"):
		_fermer()
		get_viewport().set_input_as_handled()


func _nouvelle_partie() -> void:
	if stockage.has_progress():
		_ouvrir(nouvelle, "Nouvelle Partie", "Ta progression, ta ville, tes skins et tes records seront effacés. Cette action est irréversible.", true)
	else:
		_jouer(false)


func _jouer(reinitialiser: bool, destination := JARDIN) -> void:
	$Voile.hide()
	menu.hide()
	illustration.hide()
	set_process(false)
	var ecran := CHARGEMENT.instantiate()
	add_child(ecran)
	var reprise := stockage.active_run() if destination == JARDIN and not reinitialiser else {}
	var niveau: Node = await ecran.charger(destination, reprise)
	var message := "Impossible d’ouvrir cette carte."
	if niveau:
		niveau._storage = stockage
		if reinitialiser and stockage.reset_progress() != OK:
			message = "Impossible de réinitialiser la sauvegarde."
		elif get_tree().change_scene_to_node(niveau) == OK:
			return
		niveau.free()
	ecran.queue_free()
	illustration.show()
	set_process(true)
	var bouton := nouvelle if reinitialiser else continuer
	_ouvrir($Menu/CarteBis if destination != JARDIN else bouton, "Erreur", message)


func _parametres() -> void:
	if not plein_ecran:
		_volume("Sons", session.sound_volume, session.set_sound_volume)
		_volume("Musique", session.music_volume, session.set_music_volume)
		_option("Jeu en arrière-plan", session.run_in_background, session.toggle_run_in_background)
		_option("Muet en arrière-plan", session.mute_in_background, session.toggle_mute_in_background)
		_option("Skip story", session.skip_story, session.toggle_skip_story)
		plein_ecran = CheckButton.new()
		plein_ecran.text = "Plein écran"
		options.add_child(plein_ecran)
		plein_ecran.toggled.connect(_changer_plein_ecran)
		var cadence := Button.new()
		options.add_child(cadence)
		cadence.text = "Affichage  ·  " + MODES[session.mode_affichage]
		cadence.pressed.connect(func():
			session.cycle_display_mode()
			cadence.text = "Affichage  ·  " + MODES[session.mode_affichage])
		session.preferences_changed.connect(_enregistrer)
	plein_ecran.set_pressed_no_signal(GameWindow.is_fullscreen(get_window()))
	_ouvrir(parametres, "Paramètres")


func _changer_plein_ecran(actif: bool) -> void:
	session.fullscreen = actif
	GameWindow.set_fullscreen(get_window(), actif)
	_enregistrer()


func _volume(libelle: String, valeur: float, modifier: Callable) -> void:
	var ligne := HBoxContainer.new()
	options.add_child(ligne)
	var titre := Label.new()
	titre.text = libelle
	titre.custom_minimum_size.x = 170
	ligne.add_child(titre)
	var curseur := HSlider.new()
	curseur.max_value = 1.0
	curseur.step = 0.01
	curseur.value = valeur
	curseur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	curseur.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var barre := StyleBoxFlat.new()
	barre.bg_color = Color("071948")
	barre.set_corner_radius_all(7)
	barre.set_content_margin_all(7)
	curseur.add_theme_stylebox_override("slider", barre)
	var remplissage := barre.duplicate()
	remplissage.bg_color = Color("69f5e2")
	curseur.add_theme_stylebox_override("grabber_area", remplissage)
	curseur.add_theme_stylebox_override("grabber_area_highlight", remplissage)
	ligne.add_child(curseur)
	var pourcentage := Label.new()
	pourcentage.custom_minimum_size.x = 120
	pourcentage.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pourcentage.text = "%d %%" % roundi(valeur * 100)
	ligne.add_child(pourcentage)
	curseur.value_changed.connect(func(volume: float):
		pourcentage.text = "%d %%" % roundi(volume * 100)
		modifier.call(volume, false))
	curseur.drag_ended.connect(func(changement: bool):
		if changement:
			_enregistrer())
	curseur.gui_input.connect(func(event: InputEvent):
		if event is InputEventKey or event is InputEventJoypadButton:
			_enregistrer.call_deferred())
	curseur.scrollable = false


func _option(libelle: String, actif: bool, modifier: Callable) -> void:
	var bouton := CheckButton.new()
	bouton.text = libelle
	bouton.button_pressed = actif
	bouton.pressed.connect(modifier)
	options.add_child(bouton)


func _enregistrer() -> void:
	if stockage.save_settings(session) != OK:
		_ouvrir(parametres, "Erreur", "Impossible d’enregistrer les paramètres.")
