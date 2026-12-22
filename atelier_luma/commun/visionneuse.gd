extends Control
## Visionneuse de travail. Le repère, le zoom et le cadrage des deux vues
## sont communs. La scène de la carte fonctionne aussi sans la visionneuse.
const POLICE := preload("res://assets/Nunito.ttf")
const HAUTEUR := 104.
const BARRE := 1880.
const FOND := Color("070d20")
const NAVY := Color("0d1832")
const MENTHE := Color("83f1dc")
const CLAIR := Color("e4edff")
const GRIS := Color("a1b6d6")

enum Vue { CARTE, DOUBLE, MODELE }
var choix := Vue.CARTE
var echelle := 1.
var taille_carte: Vector2
var centre: Vector2
var partage := .5
var maintenir := false
var deplacer := false
var glisser := false
var plein := false
var cadre := Control.new()
var masque := Control.new()
var cible := Sprite2D.new()
var plan: Node2D
var separateur := Control.new()
var outils := Control.new()
var modes: Array[Button] = []
var interrupteurs := {}
var taux: Button
var indication: Label
var dessin := Rect2()


func _installer(carte: PackedScene, modele: Texture2D, titre: String) -> void:
	taille_carte = modele.get_size()
	centre = taille_carte * .5
	plan = carte.instantiate()
	get_window().title = "LUMA   •   " + titre
	get_viewport().texture_mipmap_bias = -.32
	for zone: Control in [cadre, masque, separateur, outils]:
		zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.clip_contents = true
	masque.clip_contents = true
	add_child(cadre)
	cadre.add_child(plan)
	cadre.add_child(masque)
	cible.centered = false
	cible.texture = modele
	cible.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	masque.add_child(cible)
	cadre.add_child(separateur)
	separateur.draw.connect(_dessiner_comparaison)
	add_child(outils)
	_commandes()
	resized.connect(_adapter)
	_adapter()
	_activer(Vue.CARTE)
	get_window().focus_exited.connect(_relacher)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FOND)
	if not plein:
		draw_rect(Rect2(0, size.y - HAUTEUR, size.x, HAUTEUR), NAVY)
		draw_line(Vector2(0, size.y - HAUTEUR), Vector2(size.x, size.y - HAUTEUR), Color("2a405d"), 1.5)


func _texte(texte: String, zone: Rect2, taille: int, couleur: Color) -> Label:
	var label := Label.new()
	label.position = zone.position
	label.size = zone.size
	label.text = texte
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", POLICE)
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	outils.add_child(label)
	return label


func _style(teinte: Color) -> StyleBoxFlat:
	var boite := StyleBoxFlat.new()
	boite.bg_color = teinte
	boite.set_corner_radius_all(13)
	return boite


func _bouton(texte: String, x: float, largeur: float, aide: String, faire: Callable, actif := false) -> Button:
	var btn := Button.new()
	btn.text = texte
	btn.tooltip_text = aide
	btn.position = Vector2(x, 14)
	btn.size = Vector2(largeur, 50)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", POLICE)
	btn.add_theme_font_size_override("font_size", 22)
	for etat in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var fond := Color("172947")
		var lettres := CLAIR
		match etat:
			"hover": fond = Color("294565")
			"pressed", "hover_pressed":
				fond = MENTHE if actif else Color("235561")
				lettres = FOND if actif else MENTHE
			"disabled":
				fond = Color("12233f")
				lettres = Color("657792")
		btn.add_theme_stylebox_override(etat, _style(fond))
		btn.add_theme_color_override("font_color" if etat == "normal" else "font_" + etat + "_color", lettres)
	btn.pressed.connect(faire)
	outils.add_child(btn)
	return btn


func _entete() -> void:
	pass


func _commandes() -> void:
	_entete()
	modes.append(_bouton("Reconstruction", 286, 201, "1   •   Afficher la scène Godot", _activer.bind(Vue.CARTE), true))
	modes.append(_bouton("Comparer", 495, 149, "2   •   Déplacer le séparateur sur l’image", _activer.bind(Vue.DOUBLE), true))
	modes.append(_bouton("Référence", 652, 150, "3   •   Afficher le modèle fourni", _activer.bind(Vue.MODELE), true))
	for bouton in modes:
		bouton.toggle_mode = true
	var x := 844.
	for couche in [["Terrasses","Relief",100.],["Piste","Piste",96.],["Socles","Socles",105.],["Details","Décor",105.],["Acces","Accès",103.]]:
		var btn := _bouton(couche[1],x,couche[2],"Afficher ou masquer dans la reconstruction",_inverser.bind(couche[0]))
		btn.toggle_mode = true
		btn.set_pressed_no_signal(true)
		interrupteurs[couche[0]] = btn
		x += couche[2] + 8
	_bouton("−", 1432, 53, "Dézoomer", _zoomer_centre.bind(.8))
	taux = _bouton("100 %", 1493, 108, "Revenir à la vue d’ensemble", _recentrer)
	_bouton("+", 1609, 53, "Zoomer", _zoomer_centre.bind(1.25))
	_bouton("Réinitialiser", 1702, 169, "R   •   Rétablir la vue et tous les calques", _origine)
	indication = _texte("",Rect2(286, 69, 1585, 27), 18, GRIS)


func _adapter() -> void:
	outils.visible = not plein
	outils.position = Vector2((size.x - BARRE) * .5, size.y - HAUTEUR)
	cadre.size = Vector2(size.x, size.y - (0. if plein else HAUTEUR))
	separateur.size = cadre.size
	_placer()
	queue_redraw()


func _ajustement() -> float:
	return minf(cadre.size.x / taille_carte.x, cadre.size.y / taille_carte.y)


func _placer() -> void:
	var k := echelle * _ajustement()
	if k <= 0.:
		return
	var rayon := (cadre.size / (2 * k)).min(taille_carte * .5)
	centre = centre.clamp(rayon, taille_carte - rayon)
	dessin = Rect2(cadre.size * .5 - centre * k, taille_carte * k)
	plan.position = dessin.position
	plan.scale = Vector2.ONE * k
	cible.position = plan.position
	cible.scale = plan.scale
	masque.size = Vector2(_coupe(),cadre.size.y)
	taux.text = "%d %%" % roundi(echelle * 100)
	separateur.queue_redraw()


func _coupe() -> float:
	if maintenir or choix == Vue.MODELE:
		return cadre.size.x
	var champ := dessin.intersection(Rect2(Vector2.ZERO, cadre.size))
	return roundf(champ.position.x + champ.size.x * partage)


func _activer(mode: Vue) -> void:
	choix = mode
	masque.visible = maintenir or mode != Vue.CARTE
	separateur.visible = not maintenir and mode == Vue.DOUBLE
	plan.visible = not maintenir and mode != Vue.MODELE
	for i in modes.size():
		modes[i].set_pressed_no_signal(i == (Vue.MODELE if maintenir else mode))
	for bouton: Button in interrupteurs.values():
		bouton.disabled = not plan.visible
	indication.text = "Espace maintenu   •   Référence          Molette   •   Zoom          Glisser   •   Déplacer          T   •   Terrain seul          Tab   •   Masquer la barre"
	if mode == Vue.DOUBLE and not maintenir:
		indication.text = "Glisser la ligne pour comparer          Molette   •   Zoom          Glisser l’image   •   Déplacer          Espace   •   Référence          Tab   •   Masquer la barre"
	if not plan.visible:
		indication.text = "Image fournie   ·   %d × %d px          Molette   •   Zoom          Glisser   •   Déplacer          1   •   Reconstruction          2   •   Comparer" % [taille_carte.x, taille_carte.y]
	_placer()


func _inverser(nom: String) -> void:
	plan.couches[nom].visible = not plan.couches[nom].visible
	interrupteurs[nom].set_pressed_no_signal(plan.couches[nom].visible)


func _recentrer() -> void:
	echelle = 1.
	centre = taille_carte * .5
	_placer()


func _origine() -> void:
	maintenir = false
	_sauvegarde.clear()
	for nom in interrupteurs:
		if not plan.couches[nom].visible:
			_inverser(nom)
	partage = .5
	_activer(Vue.CARTE)
	_recentrer()


var _sauvegarde := {}


func _terrain() -> void:
	if choix == Vue.MODELE:
		_activer(Vue.CARTE)
	if _sauvegarde.is_empty():
		for nom in interrupteurs:
			_sauvegarde[nom] = plan.couches[nom].visible
			if plan.couches[nom].visible != (nom == "Terrasses"):
				_inverser(nom)
	else:
		for nom in _sauvegarde:
			if plan.couches[nom].visible != _sauvegarde[nom]:
				_inverser(nom)
		_sauvegarde.clear()


func _zoomer_centre(facteur: float) -> void:
	_zoomer(facteur, cadre.size * .5)


func _zoomer(facteur: float, point: Vector2) -> void:
	var precedent := echelle
	echelle = clampf(echelle * facteur, 1., 5.)
	centre += (point - cadre.size * .5) / _ajustement() * (1. / precedent - 1. / echelle)
	_placer()


func _relacher() -> void:
	glisser = false
	deplacer = false
	if maintenir:
		maintenir = false
		_activer(choix)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo:
		if e.keycode == KEY_SPACE:
			maintenir = e.pressed
			_activer(choix)
			get_viewport().set_input_as_handled()
		elif e.pressed:
			match e.keycode:
				KEY_1: _activer(Vue.CARTE)
				KEY_2: _activer(Vue.DOUBLE)
				KEY_3: _activer(Vue.MODELE)
				KEY_T: _terrain()
				KEY_R: _origine()
				KEY_0: _recentrer()
				KEY_TAB:
					plein = not plein
					_adapter()
					get_viewport().set_input_as_handled()
				KEY_ESCAPE:
					if plein:
						plein = false
						_adapter()
					else:
						get_tree().quit()
		return
	if not e is InputEventMouse and not e is InputEventGesture:
		return
	var point: Vector2 = e.position
	if e is InputEventMouseButton and not e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			glisser = false
			deplacer = false
		return
	if not Rect2(Vector2.ZERO, cadre.size).has_point(point) and not glisser and not deplacer:
		return
	var sur_ligne := separateur.visible and absf(point.x - _coupe()) <= 26
	if e is InputEventMagnifyGesture:
		_zoomer(e.factor, point)
	elif e is InputEventPanGesture:
		centre += e.delta * 11. / (_ajustement() * echelle)
		_placer()
	elif e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				var k := 1.16 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1. / 1.16
				_zoomer(pow(k, e.factor if e.factor > 0 else 1.), point)
			MOUSE_BUTTON_LEFT:
				if sur_ligne:
					glisser = true
				elif e.double_click:
					if echelle > 1.:
						_recentrer()
					else:
						_zoomer(2.5, point)
				else:
					deplacer = true
	elif e is InputEventMouseMotion:
		mouse_default_cursor_shape = CURSOR_ARROW
		if sur_ligne or glisser:
			mouse_default_cursor_shape = CURSOR_HSIZE
		elif echelle > 1.:
			mouse_default_cursor_shape = CURSOR_DRAG
		if glisser:
			var champ := dessin.intersection(Rect2(Vector2.ZERO, cadre.size))
			partage = clampf((point.x - champ.position.x) / champ.size.x, .04, .96)
			_placer()
		elif deplacer:
			centre -= e.relative / (_ajustement() * echelle)
			_placer()


func _legende() -> String:
	return "Reconstruction"


func _dessiner_comparaison() -> void:
	var x := _coupe()
	var champ := dessin.intersection(Rect2(Vector2.ZERO, cadre.size))
	var a := Vector2(x, champ.position.y)
	var b := Vector2(x, champ.end.y)
	separateur.draw_line(a, b, Color("040b2099"), 6)
	separateur.draw_line(a, b, MENTHE, 2)
	var pivot := Vector2(x, cadre.size.y * .76)
	separateur.draw_circle(pivot, 26., NAVY, true, -1.0, true)
	separateur.draw_circle(pivot, 24., MENTHE, false, 2., true)
	for dir in [-1,1]:
		var cote := Vector2(6 * dir, 0)
		var pointe := pivot + cote * 2
		separateur.draw_line(pointe, pivot + cote + Vector2.UP * 6, CLAIR, 3., true)
		separateur.draw_line(pointe, pivot + cote + Vector2.DOWN * 6, CLAIR, 3., true)
		var texte := "Référence" if dir < 0 else _legende()
		var w := POLICE.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 30
		var place := x - champ.position.x if dir < 0 else champ.end.x - x
		if place > w + 35:
			var p := a + Vector2(-w - 14 if dir < 0 else 14., 18.)
			separateur.draw_style_box(_style(Color("0b1834f0")), Rect2(p,Vector2(w,42)))
			separateur.draw_string(POLICE,p + Vector2(15,28),texte,HORIZONTAL_ALIGNMENT_LEFT,-1,21,CLAIR if dir < 0 else MENTHE)
