class_name CityView
extends HudCanvas
## Les menus restent dans le repère du jeu, même en gros plan sur une île.

signal batiment_clique(identifiant: String)
signal feedback(cue: String)

const COLLECTIONS := {"lagon": "Lagon", "canopee": "Canopée", "eclipse": "Éclipse"}
const RACCOURCIS := {"technologie": "Centre", "usine": "Usine", "genetique": "Labo", "atelier": "Atelier"}
const PAS_RACCOURCI := 120
const HAUTEUR_RACCOURCIS := PAS_RACCOURCI * (len(RACCOURCIS) + 1) + 12
const VOLET := Rect2(36, 540 - HAUTEUR_RACCOURCIS * 0.5, 120, HAUTEUR_RACCOURCIS)
const RETOUR := Rect2(36, 24, 173, 66)
const BILAN := Rect2(652, 20, 418, 84)
const LIEUX := Rect2(1096, 24, 244, 66)
const ILES := Rect2(36, 972, 345, 72)
const OBJECTIF := Rect2(444, 930, 1032, 114)
const REPERER := Rect2(1252, 948, 206, 78)
const BARRE := Rect2(265, 924, 1390, 120)
const FICHE := Rect2(984, 948, 152, 72)
const CADRER := Rect2(1151, 948, 149, 72)
const ACTION := Rect2(1317, 948, 241, 72)
const FERMER := Rect2(1577, 954, 60, 60)
const COMPARER := Rect2(1430, 428, 180, 58)
const RETOUR_FICHE := Rect2(1616, 428, 180, 58)
const MINI := Rect2(1606, 123, 282, 164)
const CENTRER := Rect2(36, 972, 210, 72)
const LISTE_ILE := Rect2(1342, 116, 542, 76)
const PAGE_PREV := Rect2(1342, 972, 136, 72)
const PAGE_NEXT := Rect2(1748, 972, 136, 72)
const SITES_PAR_PAGE := 8
const CARTE := preload("res://ville/archipel/carte.gd")
@onready var carte: CARTE = $Archipel

var selection := ""
var transitioning_out := false
var dialogue_visible := false
var _map_layer: CanvasLayer
var _in_transition := false
var _hud_move := 1.0
var _hud_alpha := 1.0
var _pending_reset := false
var _exiting_panel := ""
var _exiting_selection := ""
var _last_panel := ""
var _last_panel_selection := ""
var _drawer_ui_alpha := 1.0
var _drawer_hud_alpha := 1.0
var panel_offset := 0.0:
	set(value):
		panel_offset = value
		queue_redraw()
var panneau := "":
	set(value):
		if value == panneau:
			return
		var precedent := panneau
		if not precedent.is_empty():
			_last_panel = precedent
			_last_panel_selection = selection
		panneau = value
		if not panneau.is_empty():
			_exiting_panel = ""
		if not is_node_ready() or not _ville:
			return
		if precedent.is_empty():
			_centre_avant_panneau = carte.centre
			_zoom_avant_panneau = carte.zoom
			carte.zone_interface(_panel_zone())
		elif panneau.is_empty():
			carte.zone_interface(_full_zone())
			carte.placer(_centre_avant_panneau, _zoom_avant_panneau)
		if panneau == "fiche" and precedent != "details" and selection in carte.lieux:
			carte.cadrer_lieu(selection)
		elif panneau == "lieux" and precedent in ["fiche", "details"]:
			carte.placer(_centre_avant_panneau, _zoom_avant_panneau)
var _centre_avant_panneau := Vector2.ZERO
var _zoom_avant_panneau := 1.0
var _liste_ile := "port"
var _liste_page := 0
var _recadrage := 0
var _retour_lieux := false
var _marque := ""
var _session: GameSession
var _ville: CityState
var _repares := PackedStringArray()
var _raccourcis: Array = []
var _affiche_skins := false
var _volet := VOLET
var skins_button := Rect2()
var _total_lieux := 0
var _temps := 0.0
var _annonce := ""
var _bonus := ""

func _full_zone() -> Rect2:
	var margin := screen_margin()
	return Rect2(carte.ZONE.position - margin, carte.ZONE.size + margin * 2.0)

func _panel_zone() -> Rect2:
	var margin := screen_margin()
	return Rect2(Vector2(24, 120) - margin, Vector2(HUD_PANEL.position.x - 48, 830) + margin * 2.0)

func panel_area() -> Rect2:
	var margin := screen_margin()
	return Rect2(HUD_PANEL.position + Vector2(margin.x, -margin.y), HUD_PANEL.size + Vector2(0, margin.y * 2.0))

func navigation() -> Array:
	return [panneau, selection, _liste_ile, _liste_page, _marque, _recadrage]

func mini_area() -> Rect2:
	return Rect2(MINI.position + Vector2(screen_margin().x, -screen_margin().y), MINI.size)

func resize_display() -> void:
	if _map_layer:
		_map_layer.offset = screen_margin()
	carte.zone_interface(_full_zone() if panneau.is_empty() else _panel_zone())
	carte.queue_redraw()
	queue_redraw()

func _ready() -> void:
	_map_layer = CanvasLayer.new()
	_map_layer.layer = 2
	_map_layer.offset = screen_margin()
	_map_layer.visible = visible
	add_child(_map_layer)
	carte.reparent(_map_layer, false)
	carte.visible = visible
	set_process(false)
	visibility_changed.connect(_visibilite)
	carte.zoom_modifie.connect(queue_redraw)

func _visibilite() -> void:
	if _map_layer:
		_map_layer.visible = visible
	carte.visible = visible
	if not visible:
		if _session and _session.modal.is_empty() and not _session.story_active:
			_pending_reset = true
			_reset_if_hidden.call_deferred()
		else:
			_reset_state()
	elif _pending_reset and not _in_transition:
		_reset_state()

func recouvrir(masquer: bool) -> void:
	# Une visite continue sous un écran opaque. Ne pas déclencher _reset_state.
	if carte.recouverte == masquer:
		return
	carte.recouverte = masquer
	_map_layer.visible = visible and not masquer
	queue_redraw()

func _reset_if_hidden() -> void:
	if not visible and _pending_reset and not _in_transition:
		_reset_state()

func _reset_state() -> void:
	if carte.chantier:
		carte.terminer_reparation()
	_pending_reset = false
	_exiting_panel = ""
	_exiting_selection = ""
	_last_panel = ""
	_last_panel_selection = ""
	_drawer_ui_alpha = 1.0
	_drawer_hud_alpha = 1.0
	side_cloud_layers = [1.0, 1.0, 1.0, 1.0]
	selection = ""
	_marque = ""
	panneau = ""
	_retour_lieux = false
	_temps = 0
	set_process(false)
	carte.ensemble()
	carte.pinceau.suspendre()

func start_drawer_exit() -> void:
	if panneau.is_empty() and not _last_panel.is_empty():
		_exiting_panel = _last_panel
		_exiting_selection = _last_panel_selection
		queue_redraw()

func set_drawer_state(offset: float, clouds: Array[float], ui_alpha := 1.0, hud_alpha := 1.0) -> void:
	panel_offset = offset
	side_cloud_layers = clouds
	_drawer_ui_alpha = ui_alpha
	_drawer_hud_alpha = hud_alpha
	queue_redraw()

func clear_drawer_state() -> void:
	_exiting_panel = ""
	_exiting_selection = ""
	panel_offset = 0.0
	side_cloud_layers = [1.0, 1.0, 1.0, 1.0]
	_drawer_ui_alpha = 1.0
	_drawer_hud_alpha = 1.0
	queue_redraw()

func set_transition(move: float, alpha: float, exiting: bool) -> void:
	_in_transition = true
	_pending_reset = false
	transitioning_out = exiting
	_hud_move = move
	_hud_alpha = alpha
	if not visible:
		show()
	if _map_layer:
		_map_layer.visible = true
	carte.visible = true
	queue_redraw()

func clear_transition(keep_visible: bool) -> void:
	_in_transition = false
	transitioning_out = false
	_hud_move = 1.0
	_hud_alpha = 1.0
	carte.draw_sky = true
	carte.draw_planet = true
	carte.modulate.a = 1.0
	if not keep_visible:
		hide()
		_reset_state()
	else:
		if _map_layer:
			_map_layer.visible = true
		carte.visible = true
		carte.queue_redraw()
		queue_redraw()

func bind(session: GameSession, theme_data: GameSkin) -> void:
	_session = session
	_ville = session.city
	skin = theme_data
	_synchroniser()
	resize_display()

func _raccourcis_visibles() -> Array:
	var services := _ville.visible_services()
	if CityState.STRATEGIC.technologie not in _ville.built and CityState.STRATEGIC.usine not in _ville.built:
		services.erase("usine")
	return services

func _synchroniser() -> void:
	_repares = _ville.built.duplicate()
	_raccourcis = _raccourcis_visibles()
	_affiche_skins = _session != null and _session.shows_skin_shortcut
	var hauteur := PAS_RACCOURCI * (_raccourcis.size() + int(_affiche_skins)) + 12
	_volet = Rect2(VOLET.position, Vector2(VOLET.size.x, hauteur))
	skins_button = _raccourci(_raccourcis.size()) if _affiche_skins else Rect2()
	_total_lieux = _ville.sites.keys().filter(_ville.site_visible).size()
	carte.configurer(_ville, _session.collection)
	if _marque not in carte.lieux or _marque in _repares:
		_marque = ""
	if selection not in carte.lieux:
		selection = ""
		if panneau in ["fiche", "details"]:
			panneau = ""
	_liste_ile = _ile_liste().id
	_liste_page = clampi(_liste_page, 0, _pages_lieux() - 1)
	queue_redraw()

func actualiser() -> void:
	if _ville != _session.city or _repares != _ville.built or _raccourcis != _raccourcis_visibles() or _affiche_skins != _session.shows_skin_shortcut:
		_ville = _session.city
		_synchroniser()
	queue_redraw()

func visage() -> Texture2D:
	return carte.portrait(carte.palier.cle)

func texture_apparence(id: String) -> Texture2D:
	var lieu := CityState.BUILDING_SKINS[id.get_slice("_", 0)]
	var site := carte.sites[lieu]
	return carte.portrait(site.get("skins", {}).get(id.get_slice("_", 1), site.construit))

func categorie() -> String:
	return CityState.STRATEGIC.find_key(selection) if selection in CityState.STRATEGIC.values() else ""

func _service() -> bool:
	return selection == CityState.SKIN_SHOP or not categorie().is_empty()

func reperer_boutique() -> void:
	if _pending_reset:
		_reset_state()
	_choisir(CityState.SKIN_SHOP, false)
	_retour_lieux = false
	panneau = "fiche"

func _raccourci(i: int) -> Rect2:
	return Rect2(_volet.position + Vector2(6, 10 + i * PAS_RACCOURCI), Vector2(108, 108))

func open_button_shape(panel: String) -> HudLayout.ButtonShape:
	if panel == "fiche":
		return HudLayout.ButtonShape.new(_bouton_fiche(), HudLayout.CARD_RADIUS, Vector2.RIGHT)
	return HudLayout.ButtonShape.new(ACTION, HudLayout.CARD_RADIUS, Vector2.DOWN)

## La fiche se referme dès la validation. Retrouver la commande telle
## qu’elle était affichée au moment du clic.
func building_shape(id: String, point: Vector2, from_panel: String) -> HudLayout.ButtonShape:
	if from_panel == "fiche" or not point.is_finite():
		return open_button_shape(from_panel)
	var margin := screen_margin()
	var index := _raccourcis.find(CityState.STRATEGIC.find_key(id))
	if index >= 0 and _raccourci(index).has_point(point + Vector2(margin.x, 0)):
		return HudLayout.ButtonShape.new(_raccourci(index), HudLayout.NAV_RADIUS, Vector2.LEFT)
	if ACTION.has_point(point - Vector2(0, margin.y)):
		return open_button_shape(from_panel)
	return null # Clic direct sur le bâtiment.

func _croix() -> Rect2:
	return HudLayout.PANEL_CLOSE

func _ligne_ile(i: int) -> Rect2:
	var y := 598.0 if panneau == "bilan" else 126.0
	return Rect2(1342, y + 80 * i, 542, 72)

func _ligne_lieu(i: int) -> Rect2:
	return Rect2(1342, 210 + 91 * i, 542, 80)

func _ile_liste() -> Dictionary:
	for ile in carte.iles:
		if ile.id == _liste_ile:
			return ile
	return carte.iles[0]

func _pages_lieux() -> int:
	return ceili(float(_ile_liste().sites.size()) / SITES_PAR_PAGE)

func _action_possible() -> bool:
	return selection != "" and not _ville.repair_locked(selection) and (selection not in _repares or _service())

func hit(point: Vector2) -> String:
	if dialogue_visible:
		return ""
	var margin := screen_margin()
	var right := point - Vector2(margin.x, 0)
	var top_left := point + margin
	var top_center := point + Vector2(0, margin.y)
	var dock := point - Vector2(0, margin.y)
	var bottom_left := point - Vector2(-margin.x, margin.y)
	if panneau != "":
		if _croix().has_point(right):
			return "fiche" if panneau == "details" else "fermer"
		if panneau in ["fiche", "details"]:
			if CENTRER.has_point(bottom_left):
				return "centrer_fiche"
			if COMPARER.has_point(right) and panneau == "fiche":
				return "details"
			if RETOUR_FICHE.has_point(right) and panneau == "details":
				return "fiche"
			if _bouton_fiche().has_point(right):
				if panneau == "details":
					return "fiche"
				if not _ville.repair_locked(selection):
					return "valider" if _action_possible() else "cadrer"
		elif panneau in ["bilan", "iles"]:
			for i in _ville.islands.size():
				if _ligne_ile(i).has_point(right):
					return "ile_" + _ville.islands[i].id
			if panneau == "iles" and HudLayout.PANEL_PRIMARY.has_point(right):
				return "ensemble"
		elif panneau == "lieux":
			if LISTE_ILE.has_point(right):
				return "choix_ile"
			var sites: Array = _ile_liste().sites
			for i in range(_liste_page * SITES_PAR_PAGE, mini(sites.size(), (_liste_page + 1) * SITES_PAR_PAGE)):
				if _ligne_lieu(i % SITES_PAR_PAGE).has_point(right):
					return "liste_" + sites[i].id
			if PAGE_PREV.has_point(right) and _liste_page > 0:
				return "page_prev"
			if PAGE_NEXT.has_point(right) and _liste_page + 1 < _pages_lieux():
				return "page_next"
		return ""
	if RETOUR.has_point(top_left):
		return "back"
	if BILAN.has_point(top_center):
		return "bilan"
	if LIEUX.has_point(top_center):
		return "lieux"
	if ILES.has_point(bottom_left) and _ville.islands.size() > 1 and selection.is_empty():
		return "iles"
	if carte.zoom > 1 and mini_area().has_point(point):
		return "mini"
	var left_rail := point + Vector2(margin.x, 0)
	for i in _raccourcis.size():
		if _raccourci(i).has_point(left_rail):
			return "lieu_" + CityState.STRATEGIC[_raccourcis[i]]
	if skins_button.has_area() and skins_button.has_point(left_rail):
		return "skins"
	if selection.is_empty():
		if OBJECTIF.has_point(dock):
			return "objectif"
	elif BARRE.has_point(dock):
		if FERMER.has_point(dock):
			return "deselectionner"
		if FICHE.has_point(dock):
			return "fiche"
		if CADRER.has_point(dock):
			return "cadrer"
		if ACTION.has_point(dock) and _action_possible():
			return "valider"
		return ""
	if top_center.y < 119:
		return ""
	return carte.cible(point)

func navigable(p: Vector2) -> bool:
	var margin := screen_margin()
	if panneau != "":
		return p.x < HUD_PANEL.position.x + margin.x and p.y > 119 - margin.y and hit(p).is_empty()
	if selection != "" and BARRE.has_point(p - Vector2(0, margin.y)):
		return false
	var id := hit(p)
	return id.is_empty() or id.begins_with("lieu_") or id.begins_with("ile_")

func _choisir(id: String, ouvrir: bool) -> void:
	if id not in carte.lieux:
		return
	if carte.chantier:
		carte.terminer_reparation()
	_marque = ""
	carte.ambiance.saluer(id)
	selection = id
	panneau = ""
	_temps = 0
	if ouvrir and id in _repares and _service():
		batiment_clique.emit(id)
	elif not Rect2(160, 165, 1620, 713).has_point(carte.ecran(carte.foyer(id))):
		carte.placer(carte.foyer(id), carte.zoom)
	queue_redraw()

func _navette_du_lieu() -> String:
	var services := CARTE.NAVETTES.SERVICES
	return services[selection].nom if selection in services else ""

func _valider() -> void:
	if not _action_possible():
		return
	if selection in _repares:
		panneau = ""
		batiment_clique.emit(selection)
		return
	var nombre := _ville.islands.size()
	var avant: int = _ville.happiness.total
	var revenu_avant := _ville.happiness_income
	var site := _ville.sites[selection]
	if not _session.build_in_city(selection):
		return
	panneau = ""
	_synchroniser()
	var gain: int = _ville.happiness.total - avant
	var navette := _navette_du_lieu()
	_bonus = navette + " débloquée" if navette else ""
	var bonus_or := _ville.happiness_income - revenu_avant
	if bonus_or > 0:
		if _bonus.is_empty():
			_bonus = "Bonus de bonheur"
		_bonus += "   ·   +%d or par vague" % bonus_or
	_annonce = "%s   ·   +%d bonheur" % [site.name, gain]
	if _ville.islands.size() > nombre:
		carte.ensemble()
		var nouvelle := _ville.islands.back() as Dictionary
		_annonce = "Nouvelle île   ·   " + nouvelle.name
	elif _ville.happiness.total == 100:
		_annonce = "Harmonie et skins Émerveillement débloqués !"
	carte.animer_reparation(selection)
	_recadrage += 1
	_temps = 2.4
	set_process(true)

func activer(id: String) -> void:
	if _session.modal != "city" or not _session.can_visit_city:
		return
	# Le fond du panneau absorbe les clics sans modifier le lieu sélectionné.
	if id.is_empty() and not panneau.is_empty():
		return
	if carte.chantier:
		carte.terminer_reparation()
	var avant := carte.transform
	var ancien_panneau := panneau
	var ancienne_selection := selection
	var ancienne_page := _liste_page
	match id:
		"bilan", "lieux", "iles":
			_retour_lieux = false
			panneau = id
		"fiche", "details": panneau = id
		"fermer":
			panneau = "lieux" if _retour_lieux else ""
			_retour_lieux = false
		"choix_ile":
			_retour_lieux = true
			panneau = "iles"
		"page_prev": _liste_page = maxi(0, _liste_page - 1)
		"page_next": _liste_page = mini(_pages_lieux() - 1, _liste_page + 1)
		"centrer_fiche":
			carte.cadrer_lieu(selection)
		_ when id.begins_with("liste_"):
			selection = id.trim_prefix("liste_")
			_marque = ""
			_retour_lieux = true
			panneau = "fiche"
		"valider": _valider()
		"cadrer":
			panneau = ""
			carte.cadrer_lieu(selection)
		"ensemble":
			panneau = ""
			_retour_lieux = false
			_marque = ""
			carte.ensemble()
		"agrandir", "reduire":
			var point := carte.zone_visible.get_center()
			var cible := carte.centre
			if id == "agrandir" and selection != "" and panneau.is_empty():
				cible = carte.foyer(selection)
			carte.zoomer(carte.zoom * (1.3 if id == "agrandir" else 1.0 / 1.3), point, cible)
		"deselectionner", "":
			selection = ""
			_marque = ""
		"objectif":
			var prochain := _ville.next_repair()
			if prochain == "":
				panneau = "bilan"
			elif selection == prochain or _marque == prochain:
				_choisir(prochain, false)
				panneau = "fiche"
			else:
				# Garder le bouton Fiche sous le pointeur pour éviter un achat au double-clic.
				selection = ""
				_marque = prochain
				_temps = 0
				carte.cadrer_lieu(prochain)
		_ when id.begins_with("lieu_"):
			var lieu := id.trim_prefix("lieu_")
			if (lieu == selection or lieu == _marque) and lieu not in _repares:
				_choisir(lieu, false)
				panneau = "fiche"
			else:
				_choisir(lieu, true)
		_ when id.begins_with("ile_"):
			_liste_ile = id.trim_prefix("ile_")
			_liste_page = 0
			if panneau == "iles" and _retour_lieux:
				panneau = "lieux"
				_retour_lieux = false
			else:
				panneau = ""
				selection = ""
				_marque = ""
				carte.cadrer_ile(_liste_ile)
	if carte.transform != avant and id not in ["agrandir", "reduire"]:
		_recadrage += 1
	# Un service ou un chantier qui s'ouvre prend en charge son propre son.
	if _session.modal == "city" and id != "valider":
		if id == "fermer" or (id in ["deselectionner", ""] and ancienne_selection):
			feedback.emit("back")
		elif panneau and panneau != ancien_panneau:
			feedback.emit("city_report" if panneau == "bilan" else "city_panel")
		elif _liste_page != ancienne_page:
			feedback.emit("page")
		elif id.begins_with("lieu_"):
			feedback.emit("city_select")
		elif id in ["agrandir", "reduire"] and carte.transform != avant:
			feedback.emit("city_zoom")
		elif id in ["cadrer", "centrer_fiche", "ensemble", "objectif"] or id.begins_with("ile_"):
			feedback.emit("city_travel")
	queue_redraw()

func clavier(touche: int, maj: bool) -> void:
	if panneau != "":
		if touche in [KEY_PLUS, KEY_KP_ADD, KEY_EQUAL, KEY_MINUS, KEY_KP_SUBTRACT]:
			activer("agrandir" if touche in [KEY_PLUS, KEY_KP_ADD, KEY_EQUAL] else "reduire")
			return
		if panneau == "details":
			if touche in [KEY_ESCAPE, KEY_D, KEY_I, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				activer("fiche")
		elif panneau == "lieux" and touche in [KEY_LEFT, KEY_PAGEUP, KEY_RIGHT, KEY_PAGEDOWN]:
			activer("page_prev" if touche in [KEY_LEFT, KEY_PAGEUP] else "page_next")
		elif touche == KEY_D and panneau == "fiche":
			activer("details")
		elif touche in [KEY_ESCAPE, KEY_B, KEY_I]:
			activer("fermer")
		elif touche in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and panneau == "fiche" and not _ville.repair_locked(selection):
			activer("valider" if _action_possible() else "cadrer")
		return
	match touche:
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: activer("agrandir")
		KEY_MINUS, KEY_KP_SUBTRACT: activer("reduire")
		KEY_HOME, KEY_0, KEY_KP_0: activer("ensemble")
		KEY_B: activer("bilan")
		KEY_L: activer("lieux")
		KEY_R: activer("objectif")
		KEY_I when selection != "": activer("fiche")
		KEY_Z when selection != "": activer("cadrer")
		KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_TAB:
			var ordre := carte.lieux.keys()
			var pas := -1 if touche in [KEY_LEFT, KEY_UP] or (maj and touche == KEY_TAB) else 1
			var debut := 0 if pas > 0 else ordre.size() - 1
			var index := posmod(ordre.find(selection) + pas, ordre.size()) if selection != "" else debut
			_choisir(ordre[index], false)
			feedback.emit("city_select")
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if selection.is_empty():
				activer("objectif")
			else:
				activer("valider" if _action_possible() else "fiche")
		_:
			var index := touche - (KEY_KP_1 if touche >= KEY_KP_1 else KEY_1)
			if index >= 0 and index < _ville.islands.size():
				activer("ile_" + _ville.islands[index].id)

func _process(delta: float) -> void:
	if carte.chantier and _session.modal != "city" and _session.modal != "rebuild":
		carte.terminer_reparation()
	_temps = maxf(0, _temps - delta)
	set_process(_temps > 0)
	queue_redraw()

func _illustration(cle: String, p: Vector2, largeur: float, hauteur: float) -> void:
	var tex := carte.portrait(cle)
	draw_image(tex, p.x, p.y, minf(largeur, hauteur * tex.get_width() / tex.get_height()))

func _bouton(rect: Rect2, id: String, nom: String, actif := false) -> void:
	_hud_card(rect, id, false, actif)
	var c := rect.get_center()
	draw_label(nom, c.x, c.y, 29, NAVY if actif else PAPER, false, rect.size.x - 26)

func _jauge_bonheur(rect: Rect2) -> void:
	draw_meter(rect, _ville.happiness.total / 100.0)
	for seuil in CityState.HAPPINESS_THRESHOLDS:
		if seuil < 100:
			var x := roundf(rect.position.x + rect.size.x * seuil / 100.0)
			draw_rect(Rect2(x - 1, rect.position.y, 3, rect.size.y), _alpha(EDGE))

func _bandeau(top_shift := 0.0, bottom_shift := 0.0) -> void:
	_hud_fades(false, -1.0, top_shift, bottom_shift)
	var margin := screen_margin()
	move_draw(-margin + Vector2(0, top_shift))
	_hud_nav(RETOUR, "back", "retour", "Retour")
	move_draw(Vector2(0, -margin.y + top_shift))
	var b := _ville.happiness
	_illustration(carte.palier.cle, Vector2(700, 61), 84, 76)
	draw_text_at("Bonheur", 756, 55, 25, HUD_INK, 139)
	draw_text_at("%d / 100" % b.total, 1040, 55, 25, HUD_SKY, 121, HORIZONTAL_ALIGNMENT_RIGHT)
	_jauge_bonheur(Rect2(756, 70, 284, 9))
	draw_rect(Rect2(1082, 36, 1, 42), _alpha(HUD_LINE))
	_symbol("flot", 1105, 40, 35)
	draw_label("%d / %d lieux" % [_repares.size(), _total_lieux], 1152, 59, 25, HUD_INK, true, 144)
	_symbol("chevron", 1305, 43, 26)
	_highlight(BILAN, "bilan", 20)
	_highlight(LIEUX, "lieux", 20)
	move_draw(Vector2(margin.x, -margin.y + top_shift))
	_symbol("fleche", 1380, 40, 34)
	draw_text_at("+%d" % _ville.income_per_wave, 1422, 68, 31, YELLOW, 69)
	draw_text_at("or / vague", 1499, 65, 23, PALE, 116)
	draw_rect(Rect2(1625, 43, 1, 36), _alpha(HUD_LINE))
	move_draw(Vector2(1615 + margin.x, -margin.y + top_shift))
	_hud_balance(_session.wallet.balance, false)
	move_draw(Vector2.ZERO)

func _navigation(left_shift := 0.0, right_shift := 0.0, bottom_shift := 0.0) -> void:
	var margin := screen_margin()
	move_draw(Vector2(-margin.x + left_shift, 0))
	_hud_glass(_volet, 32)
	for i in _raccourcis.size():
		var categorie_id: String = _raccourcis[i]
		var id := CityState.STRATEGIC[categorie_id]
		var bouton := _raccourci(i)
		var c := bouton.get_center()
		if selection == id or hover == "lieu_" + id:
			draw_rounded(bouton, HudLayout.NAV_RADIUS, Color("265586"))
		_illustration(carte.cle_batiment(id), c - Vector2(0, 17), 68, 64)
		draw_label(RACCOURCIS[categorie_id], c.x, c.y + 35, 22, HUD_INK, false, 100)
	if skins_button.has_area():
		draw_rect(Rect2(_volet.position.x + 18, skins_button.position.y - 6, _volet.size.x - 36, 1), _alpha(HUD_LINE))
		var c_skins := skins_button.get_center()
		if selection == CityState.SKIN_SHOP or hover == "skins":
			draw_rounded(skins_button, HudLayout.NAV_RADIUS, Color("265586"))
		_illustration(carte.cle_batiment(CityState.SKIN_SHOP), c_skins - Vector2(0, 17), 68, 64)
		if _session.can_open_skin_shop:
			draw_label("Skins", c_skins.x, c_skins.y + 35, 22, HUD_INK, false, 100)
		else:
			draw_label("À réparer", c_skins.x, c_skins.y + 35, 20, HUD_GOLD, false, 100)
	move_draw(Vector2(margin.x + right_shift, -margin.y))
	if carte.zoom > 1:
		_hud_glass(MINI, 22)
		carte.apercu(self, MINI.grow(-12), _draw_alpha)
		_highlight(MINI, "mini", 18)
	move_draw(Vector2(-margin.x, margin.y + bottom_shift))
	if not dialogue_visible and _ville.islands.size() > 1 and selection.is_empty():
		_hud_glass(ILES, 24)
		_symbol("flot", 54, 991, 34)
		draw_label("Archipel", 102, 1008, 26, HUD_INK, true, 213)
		_symbol("chevron", 332, 992, 32)
		_highlight(ILES, "iles", 24)
	move_draw(Vector2.ZERO)

func _objectif() -> void:
	var prochain := _ville.next_repair()
	var texte := "Tous les lieux ont retrouvé la vie !"
	var titre := "Archipel de Luma"
	var action := "Bilan"
	var cle: String = carte.palier.cle
	if prochain:
		var site := carte.sites[prochain]
		titre = _ville.happiness.islands[carte.lieux[prochain].ile].name
		texte = "Prochaine réparation • " + site.name
		action = "Repérer"
		if _marque == prochain:
			titre = site.name
			texte = "À réparer   •   +%d bonheur   •   +%d or / vague" % [site.bonheur, site.orParVague]
			action = "Fiche"
		var requis := _ville.repair_requirement(prochain)
		if requis in Research.TECH:
			texte = "%s • Étudie « %s » au Centre." % [site.name, Research.TECH[requis].name]
		cle = carte.cle_batiment(prochain, true)
	_hud_glass(OBJECTIF, 30)
	_illustration(cle, Vector2(504, 987), 84, 84)
	draw_text_at(titre, 565, 976, 28, HUD_INK, 660)
	draw_text_at(texte, 565, 1017, 24, HUD_MUTED, 659)
	_hud_card(REPERER, "objectif", false, true, false, 20)
	_symbol("repere", 1274, 969, 39)
	draw_text_at(action, 1320, 998, 27, NAVY, 122)

func _bouton_action(r: Rect2) -> void:
	if selection in _repares:
		if _service():
			_bouton(r, "valider", "Ouvrir", true)
		else:
			draw_glyph("check", r.get_center() - Vector2(78, 0))
			draw_label("Réparé", r.get_center().x + 15, r.get_center().y, 31, CYAN)
		return
	var requis := _ville.repair_requirement(selection)
	if requis:
		draw_pill(r, 16, "dim")
		var c := r.get_center()
		var lieu := requis in _ville.sites
		var nom: String = _ville.sites[requis].name if lieu else Research.TECH[requis].name
		draw_label("À réparer d’abord" if lieu else "Recherche requise", c.x, c.y - 13, 21, PALE)
		draw_label(nom, c.x, c.y + 13, 22, YELLOW, false, r.size.x - 12)
		return
	var cout := _session.wallet.price(int(_ville.sites[selection].coutOr))
	if not _session.wallet.can_afford(cout):
		draw_pill(r, 16, "dim")
		draw_label("Réparer   ·   %d or" % cout, r.get_center().x, r.get_center().y - 11, 25, PALE, false, r.size.x - 18)
		draw_label("Or insuffisant", r.get_center().x, r.get_center().y + 15, 21, Color("ffbbb6"))
		return
	_hud_card(r, "valider", false, true)
	var c := r.get_center()
	var caption := "Réparer  ·  %s or" % format_money(cout)
	draw_label(caption, c.x, c.y, 27, NAVY, false, r.size.x - 22)

func _selection() -> void:
	var lieu := carte.sites[selection]
	_hud_glass(BARRE, 30)
	_illustration(carte.cle_batiment(selection, true), Vector2(352, 985), 126, 111)
	draw_label(lieu.name, 437, 964, 36, PAPER, true, 518)
	var avantages := "%s   ·   +%d bonheur   ·   +%d or / vague" % [lieu.role, lieu.bonheur, lieu.orParVague]
	draw_label(avantages, 437, 1013, 26, CYAN, true, 522)
	_bouton(FICHE, "fiche", "Fiche")
	_bouton(CADRER, "cadrer", "Zoom")
	_bouton_action(ACTION)
	_round_button(FERMER, "deselectionner", "x")

func _repere() -> void:
	if carte.chantier:
		return
	var cible := _marque if selection.is_empty() else selection
	var id := hover.trim_prefix("lieu_") if hover.begins_with("lieu_") else cible
	if id not in carte.lieux:
		return
	var p := carte.ecran(carte.foyer(id))
	var margin := screen_margin()
	var zone := Rect2(Vector2(113, 120) - margin, Vector2(1689, 788) + margin * 2.0)
	if not zone.has_point(p):
		return
	var lieu := carte.sites[id]
	var rayon := clampf(carte.lieux[id].taille.x * carte.scale.x * 0.42, 42, 152)
	var couleur := YELLOW if id == cible else CYAN
	local_draw_transform(p, 0, Vector2(1, 0.86))
	draw_arc(Vector2.ZERO, rayon, 0, TAU, 80, NAVY, 7, true)
	draw_arc(Vector2.ZERO, rayon, 0, TAU, 80, couleur, 4, true)
	local_draw_transform(Vector2.ZERO)
	_symbol("astro", p.x - 20, p.y - rayon * 0.86 - 20, 40)
	if id != cible:
		var largeur := HUD_FONT.get_string_size(lieu.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 38
		# En gros plan, le toit peut dépasser le cercle de sélection.
		var emplacement: Dictionary = carte.lieux[id]
		var haut := carte.ecran(emplacement.pied - Vector2(0, emplacement.taille.y * lieu.pivotRelatif[1])).y
		var y := minf(p.y - rayon * 0.86 - 41, haut - 22)
		var c := Vector2(clampf(p.x, largeur * 0.5 + 15 - margin.x, 1905 + margin.x - largeur * 0.5), maxf(147 - margin.y, y))
		draw_frame(Rect2(c - Vector2(largeur * 0.5, 22), Vector2(largeur, 44)), 14, NAVY, CYAN)
		draw_label(lieu.name, c.x, c.y, 23)

func _bouton_fiche() -> Rect2:
	return HudLayout.PANEL_PRIMARY

func _entete_panneau(titre: String, solde := false, panel_mode := "") -> void:
	_hud_side_panel()
	draw_label(titre, 1342, 57, 34, HUD_INK, true, 280 if solde else 456)
	if solde:
		_hud_wallet(Rect2(1630, 29, 172, 56), _session.wallet.balance)
	var mode := panneau if panel_mode.is_empty() else panel_mode
	_hud_close(_croix(), "fiche" if mode == "details" else "fermer")

func _fiche(panel_mode := "") -> void:
	var mode := panneau if panel_mode.is_empty() else panel_mode
	var s := carte.sites[selection]
	var fini := selection in _repares
	var avant := mode == "details"
	var ile: Dictionary = _ville.happiness.islands[carte.lieux[selection].ile]
	_entete_panneau(ile.name, true, mode)
	_hud_orbit(Vector2(1613, 267), 368, 165)
	_illustration(s.ruine if avant else carte.cle_batiment(selection, true), Vector2(1613, 261), 326, 273)
	draw_rounded(Rect2(1424, 420, 378, 74), 26, Color("091c40"))
	_hud_card(COMPARER, "details", avant, false, false, 20)
	_hud_card(RETOUR_FICHE, "fiche", not avant, false, false, 20)
	draw_label("Avant", COMPARER.get_center().x, COMPARER.get_center().y, 23, HUD_SKY if avant else HUD_MUTED)
	draw_label("Après", RETOUR_FICHE.get_center().x, RETOUR_FICHE.get_center().y, 23, HUD_SKY if not avant else HUD_MUTED)
	var statut := "Réparé" if fini else "À réparer"
	draw_label((statut + " · " + str(s.role)).to_upper(), 1342, 533, 20, HUD_MINT if fini else HUD_GOLD, true, 542)
	draw_label(s.name, 1342, 580, 43, HUD_INK, true, 542)
	var y := _hud_wrap(s.avant if avant else s.fonction, Vector2(1342, 612), 542, 24)
	var navette := _navette_du_lieu()
	if not avant and navette:
		var texte := navette + " débloquée" if fini else "Débloque la " + navette.to_lower()
		y = _hud_wrap(texte, Vector2(1342, y), 542, 23, HUD_MINT)
	y = maxf(732, y + 20)
	draw_line(Vector2(1342, y), Vector2(1884, y), _alpha(HUD_LINE), 1, true)
	_symbol("astro", 1346, y + 18, 30)
	draw_label("+%d bonheur" % s.bonheur, 1387, y + 33, 24, HUD_SKY, true, 200)
	draw_coin(Vector2(1624, y + 33), 32)
	draw_label("+%d or / vague" % s.orParVague, 1648, y + 33, 24, HUD_GOLD, true, 236)
	draw_line(Vector2(1342, y + 67), Vector2(1884, y + 67), _alpha(HUD_LINE), 1, true)
	_hud_wrap(s.degat if avant else s.scene, Vector2(1342, y + 90), 542, 22, HUD_MUTED, 3)
	if avant:
		_bouton(_bouton_fiche(), "fiche", "Voir après", true)
		return
	if fini and not _service():
		_bouton(_bouton_fiche(), "cadrer", "Voir sur la carte", true)
	else:
		_bouton_action(_bouton_fiche())

func _paliers(y: float) -> void:
	_hud_section("Bonus de bonheur", 1342, y, 542)
	for i in CityState.HAPPINESS_THRESHOLDS.size():
		var seuil: int = CityState.HAPPINESS_THRESHOLDS[i]
		var atteint: bool = _ville.happiness.total >= seuil
		var r := Rect2(1342 + i * 139, y + 22, 125, 86)
		draw_rounded(r, 20, Color("104959") if atteint else HUD_CARD)
		var c := r.get_center()
		if atteint:
			draw_glyph("check", Vector2(c.x - 26, c.y - 17), 0.6)
		draw_label(seuil, c.x + (10 if atteint else 0), c.y - 17, 26, HUD_MINT if atteint else HUD_INK)
		draw_label("+%d or" % CityState.GOLD_PER_THRESHOLD, c.x, c.y + 19, 20, HUD_MUTED)
	draw_coin(Vector2(1358, y + 128), 29)
	draw_label("+%d or par vague réussie" % _ville.happiness_income, 1385, y + 128, 23, HUD_GOLD, true, 495)
	var acquis := _ville.research.owns(Research.HARMONY)
	draw_label("Harmonie et skins Émerveillement acquis" if acquis else "À 100 · Harmonie et skins Émerveillement", 1342, y + 156, 23, HUD_MINT if acquis else HUD_GOLD, true, 542)

func _ile_row(ile: Dictionary, ligne: Rect2) -> void:
	var etat: Dictionary = _ville.happiness.islands[ile.id]
	var action := "ile_" + str(ile.id)
	_hud_card(ligne, action, ile.id == _liste_ile and panneau == "iles", false, false, 20)
	var c := ligne.get_center()
	_illustration(ile.sol, Vector2(1390, c.y), 72, 58)
	draw_label(ile.name, 1440, c.y - 15, 25, HUD_INK, true, 274)
	draw_label("%d / %d lieux réparés" % [etat.count, ile.sites.size()], 1440, c.y + 17, 21, HUD_MUTED, true, 274)
	draw_label("+%d pts" % (etat.points + etat.bonus), 1790, c.y, 22, HUD_MINT, false, 104)
	_symbol("chevronDroit", 1848, c.y - 12, 24)

func _bilan() -> void:
	var b := _ville.happiness
	_entete_panneau("Bonheur de la ville")
	_illustration(carte.palier.cle, Vector2(1426, 166), 160, 150)
	draw_label(carte.palier.nom, 1520, 124, 26, HUD_INK, true, 360)
	draw_label("%d / 100" % b.total, 1520, 181, 47, HUD_SKY, true, 360)
	_jauge_bonheur(Rect2(1520, 218, 364, 10))
	_paliers(260)
	_hud_section("Répartition des points", 1342, 454, 542)
	_symbol("flot", 1342, 476, 29)
	draw_label("Lieux réparés", 1384, 493, 24, HUD_INK, true)
	draw_label("+%d pts" % b.points, 1820, 493, 25, HUD_MINT)
	_symbol("bonus", 1342, 516, 29)
	draw_label("Îles terminées", 1384, 533, 24, HUD_INK, true)
	draw_label("+%d pts" % b.bonus, 1820, 533, 25, HUD_MINT)
	_hud_section("Îles découvertes", 1342, 584, 542)
	for i in _ville.islands.size():
		_ile_row(carte.iles[i], _ligne_ile(i))
	_hud_wrap("Chaque île entièrement réparée rapporte 5 points de bonheur.", Vector2(1342, 1000), 542, 20, HUD_MUTED, 2)

func _iles() -> void:
	_entete_panneau("Archipel")
	for i in _ville.islands.size():
		_ile_row(carte.iles[i], _ligne_ile(i))
	_bouton(HudLayout.PANEL_PRIMARY, "ensemble", "Vue d’ensemble", true)

func _lieux() -> void:
	_entete_panneau("Lieux de la ville", true)
	var ile := _ile_liste()
	var etat: Dictionary = _ville.happiness.islands[ile.id]
	_hud_card(LISTE_ILE, "choix_ile")
	_illustration(ile.sol, Vector2(1388, 154), 70, 60)
	draw_label(ile.name, 1442, 154, 26, HUD_SKY, true, 264)
	draw_label("%d / %d" % [etat.count, ile.sites.size()], 1770, 154, 23, HUD_MUTED)
	_symbol("chevron", 1844, 140, 28)
	var sites: Array = ile.sites
	for i in range(_liste_page * SITES_PAR_PAGE, mini(sites.size(), (_liste_page + 1) * SITES_PAR_PAGE)):
		var site: Dictionary = sites[i]
		var r := _ligne_lieu(i % SITES_PAR_PAGE)
		var c := r.get_center()
		_hud_card(r, "liste_" + site.id)
		_illustration(carte.cle_batiment(site.id, true), Vector2(1386, c.y), 63, 66)
		draw_label(site.name, 1433, c.y, 25, HUD_INK, true, 325)
		if site.id in _repares:
			draw_glyph("check", Vector2(1840, c.y), 0.75)
		else:
			draw_coin(Vector2(1784, c.y), 26)
			draw_label(format_money(_session.wallet.price(site.coutOr)), 1810, c.y, 21, HUD_GOLD, true, 65)
	_hud_card(PAGE_PREV, "page_prev", false, false, _liste_page == 0)
	_hud_card(PAGE_NEXT, "page_next", false, false, _liste_page + 1 >= _pages_lieux())
	draw_label("‹", PAGE_PREV.get_center().x, PAGE_PREV.get_center().y, 34, HUD_MUTED)
	draw_label("›", PAGE_NEXT.get_center().x, PAGE_NEXT.get_center().y, 34, HUD_MUTED)
	draw_label("%d / %d" % [_liste_page + 1, _pages_lieux()], 1613, 1009, 25, HUD_INK)

func _draw() -> void:
	if not _session or not visible or carte.recouverte:
		return
	if _session.modal == "rebuild":
		return
	if _in_transition and _hud_alpha <= 0.004:
		return
	_draw_alpha = _hud_alpha if _in_transition else 1.0
	var inv := 1.0 - _hud_move if _in_transition else 0.0
	var top_shift := -130.0 * inv
	var left_shift := -204.0 * inv
	var right_shift := 180.0 * inv
	var bottom_shift := 225.0 * inv
	var side_shift := 560.0 * inv
	move_draw(Vector2.ZERO)
	var margin := screen_margin()
	if panneau and (_session.modal == "city" or _in_transition):
		_hud_fades(false, -1.0, top_shift, bottom_shift)
		move_draw(-margin + Vector2(0, top_shift))
		_symbol("flot", 36, 36, 34)
		draw_label("Ma ville", 86, 54, 31, HUD_INK, true)
		draw_label("%d / %d lieux" % [_repares.size(), _total_lieux], 86, 96, 24, HUD_MUTED, true)
		_side_cloud_anchor_x = margin.x + side_shift
		_side_cloud_alpha = _hud_alpha if _in_transition else 1.0
		if panneau in ["fiche", "details"]:
			move_draw(Vector2(-margin.x, margin.y + bottom_shift))
			_hud_glass(CENTRER, 24)
			_symbol("cadrer", 54, 991, 32)
			draw_label("Centrer", 98, 1008, 25, HUD_INK, true)
			move_draw(Vector2.ZERO)
			if not _in_transition:
				_repere()
			_draw_alpha = (_hud_alpha if _in_transition else 1.0) * _drawer_ui_alpha
			move_draw(Vector2(margin.x + panel_offset + side_shift, 0))
			_fiche()
		else:
			_draw_alpha = (_hud_alpha if _in_transition else 1.0) * _drawer_ui_alpha
			move_draw(Vector2(margin.x + panel_offset + side_shift, 0))
			match panneau:
				"bilan": _bilan()
				"iles": _iles()
				"lieux": _lieux()
		_draw_alpha = 1.0
		move_draw(Vector2.ZERO)
		return
	if not _in_transition and not _exiting_panel.is_empty():
		_draw_alpha = _drawer_hud_alpha
	_bandeau(top_shift, bottom_shift)
	_navigation(left_shift, right_shift, bottom_shift)
	if not dialogue_visible:
		move_draw(Vector2(0, margin.y + bottom_shift))
		if selection.is_empty():
			_objectif()
		else:
			_selection()
	if not _in_transition and not _exiting_panel.is_empty():
		_side_cloud_anchor_x = margin.x
		_side_cloud_alpha = 1.0
		_draw_alpha = _drawer_ui_alpha
		move_draw(Vector2(margin.x + panel_offset, 0))
		if _exiting_panel in ["fiche", "details"]:
			var prev_sel := selection
			if selection.is_empty() and _exiting_selection in carte.sites:
				selection = _exiting_selection
			if selection in carte.sites:
				_fiche(_exiting_panel)
			selection = prev_sel
		else:
			match _exiting_panel:
				"bilan": _bilan()
				"iles": _iles()
				"lieux": _lieux()
	_draw_alpha = 1.0
	move_draw(Vector2.ZERO)
	if _session.modal != "city" or _in_transition or not _exiting_panel.is_empty():
		return
	if not dialogue_visible:
		_repere()
	if _temps > 0:
		# Laisser l'axe du chantier et la bannière de succès dégagés.
		move_draw(-margin)
		draw_frame(Rect2(36, 119, 566, 55 if _bonus.is_empty() else 95), 18, NAVY, Color("3185ad"))
		draw_label(_annonce, 319, 147, 26, PAPER, false, 534)
		if _bonus:
			draw_label(_bonus, 319, 185, 26, YELLOW, false, 534)
		move_draw(Vector2.ZERO)
