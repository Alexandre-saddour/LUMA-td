class_name CityView
extends HudCanvas
## Les menus restent dans le repère du jeu, même en gros plan sur une île.

signal batiment_clique(identifiant: String)

const COLLECTIONS := {"lagon": "Lagon", "canopee": "Canopée", "eclipse": "Éclipse"}
const RACCOURCIS := {"technologie": "Centre", "usine": "Usine", "genetique": "Labo", "atelier": "Atelier"}
const PAS_RACCOURCI := 132
const HAUTEUR_RACCOURCIS := PAS_RACCOURCI * len(RACCOURCIS) + 12
const VOLET := Rect2(28, 540 - HAUTEUR_RACCOURCIS * 0.5, 139, HAUTEUR_RACCOURCIS)
const RETOUR := Rect2(1711, 17, 175, 62)
const SKINS := Rect2(1555, 17, 143, 62)
const BILAN := Rect2(590, 4, 730, 105)
const HAUTEUR_PALIERS := 96
const OBJECTIF := Rect2(419, 924, 1082, 129)
const REPERER := Rect2(1252, 948, 223, 80)
const BARRE := Rect2(265, 923, 1390, 130)
const FICHE := Rect2(984, 952, 152, 72)
const CADRER := Rect2(1151, 952, 149, 72)
const ACTION := Rect2(1317, 952, 241, 72)
const FERMER := Rect2(1577, 958, 60, 60)
const LIEU := Rect2(507, 329, 906, 422)
const COMPARER := Rect2(548, 664, 241, 55)
const DETAILS := Rect2(420, 183, 1080, 714)
const RETOUR_FICHE := Rect2(749, 794, 422, 68)
const MINI := Rect2(1606, 123, 282, 164)
const ZOOM := {
	"agrandir": Rect2(1811, 411, 75, 74), "ensemble": Rect2(1811, 493, 75, 74),
	"reduire": Rect2(1811, 575, 75, 74),
}
const CARTE := preload("res://ville/archipel/carte.gd")
@onready var carte: CARTE = $Archipel

var selection := ""
var panneau := ""
var _marque := ""
var _session: GameSession
var _ville: CityState
var _repares := PackedStringArray()
var _temps := 0.0
var _annonce := ""
var _bonus_or := 0

func _ready() -> void:
	set_process(false)
	visibility_changed.connect(_visibilite)

func _visibilite() -> void:
	if not visible:
		selection = ""
		_marque = ""
		panneau = ""
		_temps = 0
		set_process(false)
		carte.ensemble()

func bind(session: GameSession, theme_data: GameSkin) -> void:
	_session = session
	_ville = session.city
	skin = theme_data
	_synchroniser()

func _synchroniser() -> void:
	_repares = _ville.built.duplicate()
	carte.configurer(_ville, _session.collection)
	if _marque not in carte.lieux or _marque in _repares:
		_marque = ""
	if selection not in carte.lieux:
		selection = ""
		panneau = ""
	queue_redraw()

func actualiser() -> void:
	if _repares != _ville.built:
		_synchroniser()
	queue_redraw()

func visage() -> Texture2D:
	return carte.portrait(_ville.happiness.palier.cle)

func texture_apparence(id: String) -> Texture2D:
	var lieu := CityState.STRATEGIC[id.get_slice("_", 0)]
	var site := _ville.sites[lieu]
	return carte.portrait(site.get("skins", {}).get(id.get_slice("_", 1), site.construit))

func categorie() -> String:
	return CityState.STRATEGIC.find_key(selection) if selection in CityState.STRATEGIC.values() else ""

func _raccourci(i: int) -> Rect2:
	return Rect2(VOLET.position + Vector2(6, 10 + i * PAS_RACCOURCI), Vector2(127, 124))

func _fenetre() -> Rect2:
	if panneau == "fiche":
		return LIEU
	if panneau == "details":
		return DETAILS
	var hauteur := 453 + HAUTEUR_PALIERS + _ville.islands.size() * 92
	return Rect2(460, roundf((1080 - hauteur) * 0.5), 1000, hauteur)

func _croix() -> Rect2:
	var fenetre := _fenetre()
	return Rect2(fenetre.end.x - 83, fenetre.position.y + 24, 56, 56)

func _ligne_ile(i: int) -> Rect2:
	return Rect2(493, _fenetre().position.y + 366 + HAUTEUR_PALIERS + 92 * i, 934, 82)

func _action_possible() -> bool:
	return selection != "" and not _ville.repair_locked(selection) and (selection not in _repares or categorie() != "")

func hit(point: Vector2) -> String:
	if panneau != "":
		if _croix().has_point(point) or not _fenetre().has_point(point):
			return "fiche" if panneau == "details" else "fermer"
		if panneau == "details":
			return "fiche" if RETOUR_FICHE.has_point(point) else ""
		if panneau == "bilan":
			for i in _ville.islands.size():
				if _ligne_ile(i).has_point(point):
					return "ile_" + _ville.islands[i].id
		elif COMPARER.has_point(point):
			return "details"
		elif _bouton_fiche().has_point(point) and not _ville.repair_locked(selection):
			return "valider" if _action_possible() else "cadrer"
		return ""
	if RETOUR.has_point(point):
		return "back"
	if SKINS.has_point(point):
		return "skins"
	if BILAN.has_point(point):
		return "bilan"
	if carte.zoom > 1 and MINI.has_point(point):
		return "mini"
	for id in ZOOM:
		if ZOOM[id].has_point(point):
			return id
	for i in RACCOURCIS.size():
		if _raccourci(i).has_point(point):
			return "lieu_" + CityState.STRATEGIC[RACCOURCIS.keys()[i]]
	if selection.is_empty():
		if OBJECTIF.has_point(point):
			return "objectif"
	elif BARRE.has_point(point):
		if FERMER.has_point(point):
			return "deselectionner"
		if FICHE.has_point(point):
			return "fiche"
		if CADRER.has_point(point):
			return "cadrer"
		if ACTION.has_point(point) and _action_possible():
			return "valider"
		return ""
	if point.y < 119:
		return ""
	return carte.cible(point)

func navigable(p: Vector2) -> bool:
	if panneau != "" or (selection != "" and BARRE.has_point(p)):
		return false
	var id := hit(p)
	return id.is_empty() or id.begins_with("lieu_") or id.begins_with("ile_")

func _choisir(id: String, ouvrir: bool) -> void:
	if id not in carte.lieux:
		return
	_marque = ""
	selection = id
	panneau = ""
	_temps = 0
	if ouvrir and id in _repares and categorie() != "":
		batiment_clique.emit(id)
	elif not Rect2(160, 165, 1620, 713).has_point(carte.ecran(carte.foyer(id))):
		carte.placer(carte.foyer(id), carte.zoom)
	queue_redraw()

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
	_bonus_or = _ville.happiness_income - revenu_avant
	_annonce = "%s   ·   +%d bonheur" % [site.name, gain]
	if _ville.islands.size() > nombre:
		carte.ensemble()
		var nouvelle := _ville.islands.back() as Dictionary
		_annonce = "Nouvelle île   ·   " + nouvelle.name
	elif _ville.happiness.total == 100:
		_annonce = "L’archipel est restauré !"
	_temps = 2.4
	set_process(true)

func activer(id: String) -> void:
	if _session.modal != "city" or not _session.can_visit_city:
		return
	# Le fond du panneau absorbe les clics sans modifier le lieu sélectionné.
	if id.is_empty() and not panneau.is_empty():
		return
	match id:
		"bilan", "fiche", "details": panneau = id
		"fermer": panneau = ""
		"valider": _valider()
		"cadrer":
			panneau = ""
			carte.cadrer_lieu(selection)
		"ensemble":
			_marque = ""
			carte.ensemble()
		"agrandir", "reduire":
			var point := carte.ZONE.get_center()
			var cible := carte.centre
			if id == "agrandir" and selection != "":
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
			panneau = ""
			selection = ""
			_marque = ""
			carte.cadrer_ile(id.trim_prefix("ile_"))
	queue_redraw()

func clavier(touche: int, maj: bool) -> void:
	if panneau != "":
		if panneau == "details":
			if touche in [KEY_ESCAPE, KEY_D, KEY_I, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				activer("fiche")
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
		KEY_R: activer("objectif")
		KEY_I when selection != "": activer("fiche")
		KEY_Z when selection != "": activer("cadrer")
		KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_TAB:
			var ordre := carte.lieux.keys()
			var pas := -1 if touche in [KEY_LEFT, KEY_UP] or (maj and touche == KEY_TAB) else 1
			var debut := 0 if pas > 0 else ordre.size() - 1
			var index := posmod(ordre.find(selection) + pas, ordre.size()) if selection != "" else debut
			_choisir(ordre[index], false)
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
	_temps = maxf(0, _temps - delta)
	set_process(_temps > 0)
	queue_redraw()

func _illustration(cle: String, p: Vector2, largeur: float, hauteur: float) -> void:
	var tex := carte.portrait(cle)
	_image(tex, p.x, p.y, minf(largeur, hauteur * tex.get_width() / tex.get_height()))

func _bouton(rect: Rect2, id: String, nom: String, actif := false) -> void:
	_pill(rect, 16, "primary" if actif else "card", hover == id)
	var c := rect.get_center()
	_label(nom, c.x, c.y, 29, NAVY if actif else PAPER, false, rect.size.x - 26)

func _jauge_bonheur(rect: Rect2) -> void:
	_meter(rect, _ville.happiness.total / 100.0)
	for seuil in CityState.HAPPINESS_THRESHOLDS:
		if seuil < 100:
			var x := roundf(rect.position.x + rect.size.x * seuil / 100.0)
			draw_rect(Rect2(x - 1, rect.position.y, 3, rect.size.y), EDGE)

func _bandeau() -> void:
	_top(_session.wallet.balance)
	_symbol("fleche", 312, 31, 34)
	_text_at("+%d" % _ville.income_per_wave, 355, 58, 31, YELLOW, 48)
	_text_at("or / vague", 408, 56, 23, PALE, 116)
	var b := _ville.happiness
	_illustration(b.palier.cle, Vector2(675, 58), 120, 84)
	_text_at("Bonheur", 757, 54, 30, PAPER, 139)
	_text_at("%d / 100" % b.total, 1010, 54, 28, CYAN, 121, HORIZONTAL_ALIGNMENT_RIGHT)
	_jauge_bonheur(Rect2(757, 72, 254, 10))
	draw_rect(Rect2(1042, 30, 2, 54), Color("305a8c"))
	_symbol("flot", 1068, 34, 41)
	_text_at("%d / %d" % [_repares.size(), _ville.sites.size()], 1181, 54, 28, PAPER, 118, HORIZONTAL_ALIGNMENT_CENTER)
	_text_at("lieux", 1181, 81, 22, PALE, 108, HORIZONTAL_ALIGNMENT_CENTER)
	_symbol("chevron", 1257, 39, 36)
	_highlight(BILAN, "bilan", 24)
	_skins_button(SKINS)
	_pill(RETOUR, 16, "card", hover == "back")
	_symbol("retour", 1728, 30, 36)
	_text_at("Retour", 1776, 58, 27, PAPER, 100)

func _navigation() -> void:
	_surface(VOLET, 25)
	for i in RACCOURCIS.size():
		var categorie_id: String = RACCOURCIS.keys()[i]
		var id := CityState.STRATEGIC[categorie_id]
		var bouton := _raccourci(i)
		var y := bouton.position.y - 4
		if i:
			draw_rect(Rect2(47, y, 100, 2), EDGE)
		if selection == id:
			_rounded(bouton, 18, Color("125586"))
		_illustration(carte.cle_batiment(id, true), Vector2(97, y + 48), 90, 86)
		_text_at(RACCOURCIS[categorie_id], 97, y + 115, 24, PAPER, 121, HORIZONTAL_ALIGNMENT_CENTER)
		_highlight(bouton, "lieu_" + id, 18)
	_zoom_strip(Rect2(1807, 406, 83, 249), ZOOM, carte.zoom, carte.plan.zoomMax)
	if carte.zoom > 1:
		_surface(MINI, 18)
		carte.apercu(self, MINI.grow(-12))
		_highlight(MINI, "mini", 18)

func _objectif() -> void:
	var prochain := _ville.next_repair()
	var texte := "Tous les lieux ont retrouvé la vie !"
	var titre := "Archipel de Luma"
	var action := "Bilan"
	var cle: String = _ville.happiness.palier.cle
	if prochain:
		var site := _ville.sites[prochain]
		titre = _ville.happiness.islands[carte.lieux[prochain].ile].name
		texte = "Prochaine réparation • " + site.name
		if _ville.islands.size() == 1:
			var cible := "le phare et la gare"
			if "port-1" in _repares:
				cible = "la gare"
			elif "port-4" in _repares:
				cible = "le phare"
			texte = "Répare %s pour ouvrir une traversée." % cible
		elif site.has("participeADecouverte"):
			texte = "Prochaine traversée • " + site.name + " à réparer."
		action = "Repérer"
		if _marque == prochain:
			titre = site.name
			texte = "À réparer   •   +%d bonheur   •   +%d or / vague" % [site.bonheur, site.orParVague]
			action = "Fiche"
		if _ville.repair_locked(prochain):
			texte = "Usine • Étudie la mécanique d’armement au Centre."
		cle = carte.cle_batiment(prochain, true)
	_surface(OBJECTIF, 24)
	_symbol("portRond", 439, 939, 99)
	_illustration(cle, Vector2(490, 985), 96, 95)
	_text_at(titre, 565, 975, 32, CYAN, 656)
	_text_at(texte, 565, 1017, 26, PAPER, 659)
	_pill(REPERER, 18, "primary", hover == "objectif")
	_symbol("repere", 1274, 969, 39)
	_text_at(action, 1326, 999, 30, NAVY, 134)

func _bouton_action(r: Rect2) -> void:
	if selection in _repares:
		if categorie() != "":
			_bouton(r, "valider", "Ouvrir", true)
		else:
			_glyph("check", r.get_center() - Vector2(78, 0))
			_label("Réparé", r.get_center().x + 15, r.get_center().y, 31, CYAN)
		return
	if _ville.repair_locked(selection):
		_pill(r, 16, "dim")
		var c := r.get_center()
		_label("Recherche requise", c.x, c.y - 13, 21, PALE)
		_label(Research.TECH[Research.FACTORY_UNLOCK].name, c.x, c.y + 13, 22, YELLOW, false, r.size.x - 12)
		return
	var cout := int(_ville.sites[selection].coutOr)
	var manque := cout - _session.wallet.balance
	if manque > 0:
		_pill(r, 16, "dim")
		_label("Réparer   ·   %d or" % cout, r.get_center().x, r.get_center().y - 11, 25, PALE, false, r.size.x - 18)
		_label("Or insuffisant", r.get_center().x, r.get_center().y + 15, 21, Color("ffbbb6"))
		return
	_pill(r, 16, "primary", hover == "valider")
	var c := r.get_center()
	_label("Réparer", c.x - 41, c.y, 30, NAVY)
	_coin(c + Vector2(45, 0), 40)
	_label(cout, c.x + 82, c.y, 30, NAVY)

func _selection() -> void:
	var lieu := _ville.sites[selection]
	_surface(BARRE, 24)
	_illustration(carte.cle_batiment(selection, true), Vector2(352, 985), 126, 111)
	_label(lieu.name, 437, 964, 36, PAPER, true, 518)
	var avantages := "%s   ·   +%d bonheur   ·   +%d or / vague" % [lieu.role, lieu.bonheur, lieu.orParVague]
	_label(avantages, 437, 1013, 26, CYAN, true, 522)
	_bouton(FICHE, "fiche", "Fiche")
	_bouton(CADRER, "cadrer", "Zoom")
	_bouton_action(ACTION)
	_round_button(FERMER, "deselectionner", "x")

func _repere() -> void:
	var cible := _marque if selection.is_empty() else selection
	var id := hover.trim_prefix("lieu_") if hover.begins_with("lieu_") else cible
	if id not in carte.lieux:
		return
	var p := carte.ecran(carte.foyer(id))
	if not Rect2(113, 120, 1689, 788).has_point(p):
		return
	var lieu := _ville.sites[id]
	var rayon := clampf(carte.lieux[id].taille.x * carte.scale.x * 0.42, 42, 152)
	var couleur := YELLOW if id == cible else CYAN
	draw_set_transform(p, 0, Vector2(1, 0.86))
	draw_arc(Vector2.ZERO, rayon, 0, TAU, 80, NAVY, 7, true)
	draw_arc(Vector2.ZERO, rayon, 0, TAU, 80, couleur, 4, true)
	draw_set_transform(Vector2.ZERO)
	_symbol("astro", p.x - 20, p.y - rayon * 0.86 - 20, 40)
	if id != cible:
		var largeur := HUD_FONT.get_string_size(lieu.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 38
		# En gros plan, le toit peut dépasser le cercle de sélection.
		var emplacement: Dictionary = carte.lieux[id]
		var haut := carte.ecran(emplacement.pied - Vector2(0, emplacement.taille.y * lieu.pivotRelatif[1])).y
		var y := minf(p.y - rayon * 0.86 - 41, haut - 22)
		var c := Vector2(clampf(p.x, largeur * 0.5 + 15, 1905 - largeur * 0.5), maxf(147, y))
		_frame(Rect2(c - Vector2(largeur * 0.5, 22), Vector2(largeur, 44)), 14, NAVY, CYAN)
		_label(lieu.name, c.x, c.y, 23)

func _bouton_fiche() -> Rect2:
	return Rect2(820, 649, 543, 70)

func _fiche() -> void:
	var s := _ville.sites[selection]
	var fini := selection in _repares
	_surface(LIEU)
	_close_button(_croix(), "fermer")
	_symbol("portRond", 542, 395, 253)
	_illustration(carte.cle_batiment(selection, true), Vector2(668, 506), 229, 232)
	_bouton(COMPARER, "details", "Avant / après")
	_text_at("Réparé" if fini else "À réparer", 820, 398, 23, CYAN, 490)
	_text_at(s.name, 820, 450, 38, PAPER, 515)
	var fonction: String = s.fonction
	var ligne := ""
	var y := 500
	for mot in fonction.split(" "):
		var suite: String = mot if ligne.is_empty() else ligne + " " + mot
		if HUD_FONT.get_string_size(suite, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x > 538:
			_text_at(ligne, 820, y, 23, PALE)
			y += 32
			ligne = mot
		else:
			ligne = suite
	_text_at(ligne, 820, y, 23, PALE, 538)
	_symbol("astro", 817, 590, 31)
	_text_at("+%d bonheur" % s.bonheur, 858, 614, 23, CYAN, 210)
	_symbol("or", 1082, 591, 30)
	_text_at("+%d or / vague" % s.orParVague, 1122, 614, 23, YELLOW, 241)
	var action := "valider" if _action_possible() else "cadrer"
	var libelle := "Ouvrir" if categorie() else "Voir sur la carte"
	if not fini:
		libelle = "Réparer  •  %d or" % s.coutOr
		if _ville.repair_locked(selection) or _session.wallet.balance < s.coutOr:
			_bouton_action(_bouton_fiche())
			return
	_bouton(_bouton_fiche(), action, libelle, true)

func _details() -> void:
	var s := _ville.sites[selection]
	var ile: Dictionary = _ville.happiness.islands[carte.lieux[selection].ile]
	_surface(DETAILS)
	_close_button(_croix(), "fiche")
	_label(s.name, 960, 244, 41, PAPER, false, 858)
	_label("%s   •   %d / %d lieux réparés" % [ile.name, ile.count, ile.capacity], 960, 297, 26, PALE)
	draw_rect(Rect2(959, 346, 2, 396), EDGE)
	for apres in [false, true]:
		var x := 1215 if apres else 705
		_label("Après" if apres else "Avant", x, 360, 28, CYAN)
		_illustration(carte.cle_batiment(selection, true) if apres else s.ruine, Vector2(x, 482), 299, 181)
		_paragraph(s.scene if apres else s.avant, Vector2(x, 635), 457, 24)
		_paragraph(s.detail if apres else s.degat, Vector2(x, 728), 457, 21)
	_bouton(RETOUR_FICHE, "fiche", "Retour à la fiche")

func _paliers(y: float) -> void:
	_coin(Vector2(541, y + 48), 51)
	_text_at("Bonus de bonheur", 586, y + 41, 27, PAPER)
	_text_at("+%d or / vague réussie" % _ville.happiness_income, 586, y + 74, 24, YELLOW)
	for i in CityState.HAPPINESS_THRESHOLDS.size():
		var seuil: int = CityState.HAPPINESS_THRESHOLDS[i]
		var atteint: bool = _ville.happiness.total >= seuil
		var x := 915 + 141 * i
		var centre := Vector2(x - 28, y + 32)
		if atteint:
			draw_circle(centre, 14, CYAN, true, -1, true)
			_symbol("oui", centre.x - 12, centre.y - 12, 24)
		else:
			draw_circle(centre, 12, EDGE, false, 3, true)
		_label(seuil, x + 17, y + 32, 27, PAPER if atteint else PALE)
		_label("+%d or" % CityState.GOLD_PER_THRESHOLD, x, y + 65, 23, YELLOW if atteint else PALE)

func _bilan() -> void:
	var b := _ville.happiness
	var fenetre := _fenetre()
	var y := fenetre.position.y
	_surface(fenetre)
	_symbol("enTete", 460, y, 1000, 224)
	_close_button(_croix(), "fermer")
	_illustration(b.palier.cle, Vector2(611, y + 117), 223, 164)
	_text_at("Bonheur de la ville", 758, y + 68, 42, PAPER, 585)
	_text_at("%d / 100" % b.total, 758, y + 134, 47, CYAN, 236)
	_text_at(b.palier.nom, 1299, y + 130, 31, PAPER, 300, HORIZONTAL_ALIGNMENT_RIGHT)
	_jauge_bonheur(Rect2(760, y + 161, 543, 17))
	_paliers(y + 224)
	var row := y + 224 + HAUTEUR_PALIERS
	draw_rect(Rect2(460, row, 1000, 80), Color("0e3461"))
	_symbol("flot", 539, row + 20, 37)
	_text_at("Lieux réparés", 590, row + 50, 27, PAPER, 190)
	_text_at("+%d pts" % b.points, 892, row + 50, 27, CYAN, 110, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(956, row + 20, 2, 40), Color("305a8c"))
	_symbol("bonus", 1015, row + 20, 37)
	_text_at("Îles terminées", 1067, row + 50, 27, PAPER, 197)
	_text_at("+%d pts" % b.bonus, 1381, row + 50, 27, YELLOW, 110, HORIZONTAL_ALIGNMENT_RIGHT)
	_text_at("Île", 521, row + 124, 22, PALE)
	_label("Réparations", 965, row + 116, 22, PALE)
	_label("Bonheur", 1161, row + 116, 22, PALE)
	_label("Bonus", 1308, row + 116, 22, PALE)
	for i in _ville.islands.size():
		var ile := _ville.islands[i]
		var etat: Dictionary = b.islands[ile.id]
		var ligne := _ligne_ile(i)
		var r := ligne.position.y
		_pill(ligne, 16, "card", hover == "ile_" + ile.id)
		_illustration(ile.sol, Vector2(558, r + 41), 93, 62)
		_text_at(ile.name, 626, r + 51, 27, PAPER, 238)
		_text_at("%d / %d" % [etat.count, etat.capacity], 965, r + 40, 26, PAPER, 147, HORIZONTAL_ALIGNMENT_CENTER)
		_meter(Rect2(898, r + 55, 134, 7), float(etat.count) / etat.capacity)
		_label("+%d" % etat.points, 1161, r + 42, 27, CYAN)
		_label("+%d" % etat.bonus if etat.bonus else "—", 1308, r + 42, 27, YELLOW if etat.bonus else PALE)
		_symbol("chevronDroit", 1366, r + 23, 37)
	_symbol("astro", 596, fenetre.end.y - 65, 34)
	_text_at("Chaque île entièrement réparée rapporte 5 points de bonheur.", 646, fenetre.end.y - 40, 24, Color("f9e895"), 760)

func _draw() -> void:
	if not _session or not visible:
		return
	_bandeau()
	_navigation()
	if selection.is_empty():
		_objectif()
	else:
		_selection()
	if _session.modal != "city":
		return
	if panneau:
		draw_rect(Rect2(0, 0, 1920, 1080), SHADE)
		if panneau == "bilan":
			_bilan()
		elif panneau == "details":
			_details()
		else:
			_fiche()
		return
	_repere()
	if _temps > 0:
		_frame(Rect2(614, 135, 692, 95 if _bonus_or > 0 else 55), 18, NAVY, Color("3185ad"))
		_label(_annonce, 960, 163, 26, PAPER, false, 648)
		if _bonus_or > 0:
			_label("Bonus de bonheur   ·   +%d or par vague" % _bonus_or, 960, 201, 26, YELLOW)
		if selection in carte.lieux and _temps > 1.65:
			var t := (2.4 - _temps) / 0.75
			var centre := carte.ecran(carte.foyer(selection))
			for j in 12:
				var p := centre + Vector2.from_angle(j * TAU / 12) * Vector2(116, 84) * (0.45 + t)
				_image(SYMBOLS.astro, p.x, p.y - t * 43, 26 + 10 * (j % 3), 1.0 - t)
