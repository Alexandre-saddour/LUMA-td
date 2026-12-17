class_name CityView
extends HudCanvas
## Les menus restent dans le repère du jeu, même en gros plan sur une île.

signal batiment_clique(identifiant: String)

const COLLECTIONS := {"lagon": "Lagon", "canopee": "Canopée", "eclipse": "Éclipse"}
const RACCOURCIS := {"technologie": "Centre", "usine": "Usine", "genetique": "Labo"}
const OR := Color("ffdf77")
const RETOUR := Rect2(32, 25, 187, 72)
const SKINS := Rect2(238, 25, 176, 72)
const BILAN := Rect2(501, 19, 918, 86)
const OBJECTIF := Rect2(437, 938, 1046, 112)
const BARRE := Rect2(265, 923, 1390, 130)
const FICHE := Rect2(984, 952, 152, 72)
const CADRER := Rect2(1151, 952, 149, 72)
const ACTION := Rect2(1317, 952, 241, 72)
const FERMER := Rect2(1577, 958, 60, 60)
const FENETRE := Rect2(461, 143, 998, 794)
const CROIX := Rect2(1358, 177, 64, 64)
const MINI := Rect2(1606, 123, 282, 164)
const ZOOM := {
	"agrandir": Rect2(1814, 407, 74, 74), "ensemble": Rect2(1814, 490, 74, 74),
	"reduire": Rect2(1814, 573, 74, 74),
}
const CARTE := preload("res://ville/archipel/carte.gd")
@onready var carte: CARTE = $Archipel

var selection := ""
var panneau := ""
var _session: GameSession
var _ville: CityState
var _repares := PackedStringArray()
var _temps := 0.0
var _annonce := ""

func _ready() -> void:
	set_process(false)
	visibility_changed.connect(_visibilite)

func _visibilite() -> void:
	if not visible:
		selection = ""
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
	return carte.portrait(site.skins.get(id.get_slice("_", 1), site.construit))

func categorie() -> String:
	return CityState.STRATEGIC.find_key(selection) if selection in CityState.STRATEGIC.values() else ""

func _raccourci(i: int) -> Rect2:
	return Rect2(32, 341 + i * 122, 114, 108)

func _ligne_ile(i: int) -> Rect2:
	return Rect2(512, 427 + 85 * i, 896, 73)

func _action_possible() -> bool:
	return selection != "" and (selection not in _repares or categorie() != "")

func hit(point: Vector2) -> String:
	if panneau != "":
		if CROIX.has_point(point) or not FENETRE.has_point(point):
			return "fermer"
		if panneau == "bilan":
			for i in _ville.islands.size():
				if _ligne_ile(i).has_point(point):
					return "ile_" + _ville.islands[i].id
		elif _action_possible() and _bouton_fiche().has_point(point):
			return "valider"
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
	if point.y < 110 and point.x > 1590:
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
	var site := _ville.sites[selection]
	if not _session.build_in_city(selection):
		return
	panneau = ""
	_synchroniser()
	var gain: int = _ville.happiness.total - avant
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
		"bilan", "fiche": panneau = id
		"fermer": panneau = ""
		"valider": _valider()
		"cadrer": carte.cadrer_lieu(selection)
		"ensemble": carte.ensemble()
		"agrandir", "reduire":
			var point := carte.ZONE.get_center()
			var cible := carte.centre
			if id == "agrandir" and selection != "":
				cible = carte.foyer(selection)
			carte.zoomer(carte.zoom * (1.3 if id == "agrandir" else 1.0 / 1.3), point, cible)
		"deselectionner", "": selection = ""
		"objectif":
			var prochain := _ville.next_repair()
			if prochain == "":
				panneau = "bilan"
			else:
				_choisir(prochain, false)
				carte.cadrer_lieu(prochain)
		_ when id.begins_with("lieu_"):
			_choisir(id.trim_prefix("lieu_"), true)
		_ when id.begins_with("ile_"):
			panneau = ""
			selection = ""
			carte.cadrer_ile(id.trim_prefix("ile_"))
	queue_redraw()

func clavier(touche: int, maj: bool) -> void:
	if panneau != "":
		if touche in [KEY_ESCAPE, KEY_B, KEY_I]:
			activer("fermer")
		elif touche in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and panneau == "fiche":
			activer("valider")
		return
	match touche:
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: activer("agrandir")
		KEY_MINUS, KEY_KP_SUBTRACT: activer("reduire")
		KEY_HOME, KEY_0, KEY_KP_0: activer("ensemble")
		KEY_B: activer("bilan")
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
	_pill(rect, 29, "mint" if actif else "card", hover == id)
	var c := rect.get_center()
	_label(nom, c.x, c.y, 30, skin.plum if actif else skin.white, false, rect.size.x - 26)

func _bandeau() -> void:
	_pill(RETOUR, 35, "dark", hover == "back")
	_line(Vector2(76, 48), Vector2(63, 61))
	_line(Vector2(63, 61), Vector2(76, 74))
	_label("Retour", 144, 61, 31)
	_skins_button(SKINS)
	_gold_balance(Vector2(1606, 22), _session.wallet.balance)
	var b := _ville.happiness
	_pill(BILAN, 42, "dark", hover == "bilan")
	_illustration(b.palier.cle, Vector2(568, 62), 98, 74)
	_label("Bonheur", 630, 50, 29, skin.white, true)
	_label("%d / 100" % b.total, 829, 50, 29, skin.mint)
	_rounded(Rect2(631, 77, 255, 10), 5, Color("210e41"))
	if b.total:
		_rounded(Rect2(631, 77, maxf(8, 2.55 * b.total), 10), 5, skin.mint)
	for x in [917, 1128]:
		_line(Vector2(x, 41), Vector2(x, 83), Color("a979cf"), 2)
	_label("%d / %d lieux" % [_repares.size(), _ville.sites.size()], 1022, 62, 30)
	_label("+%d or / vague" % _ville.income_per_wave, 1245, 62, 29, OR)
	_line(Vector2(1358, 57), Vector2(1370, 68), skin.mint, 4)
	_line(Vector2(1370, 68), Vector2(1382, 57), skin.mint, 4)

func _navigation() -> void:
	for i in RACCOURCIS.size():
		var categorie_id: String = RACCOURCIS.keys()[i]
		var id := CityState.STRATEGIC[categorie_id]
		var r := _raccourci(i)
		var c := r.get_center()
		_pill(r, 30, "selected" if id == selection else "dark", hover == "lieu_" + id)
		_illustration(carte.cle_batiment(id, true), c - Vector2(0, 14), 83, 61)
		_label(RACCOURCIS[categorie_id], c.x, c.y + 31, 24, skin.mint if id in _repares else skin.white)
		if id not in _repares:
			var p := r.position + Vector2(99, 10)
			draw_circle(p, 16, skin.plum, true, -1, true)
			draw_circle(p, 13, OR, true, -1, true)
			_line(p - Vector2(6, 0), p + Vector2(6, 0), skin.plum, 3)
			_line(p - Vector2(0, 6), p + Vector2(0, 6), skin.plum, 3)
	for id in ZOOM:
		var r: Rect2 = ZOOM[id]
		var c := r.get_center()
		var actif: bool = carte.zoom > 1 if id != "agrandir" else carte.zoom < carte.plan.zoomMax
		_pill(r, 34, "dark" if actif else "dim", actif and hover == id)
		var couleur := skin.white if actif else skin.light
		if id == "ensemble":
			for coin in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
				var p: Vector2 = c + coin * 15
				_line(p, p - Vector2(9 * coin.x, 0), couleur, 4)
				_line(p, p - Vector2(0, 9 * coin.y), couleur, 4)
		else:
			_line(c - Vector2(13, 0), c + Vector2(13, 0), couleur)
			if id == "agrandir":
				_line(c - Vector2(0, 13), c + Vector2(0, 13), couleur)
	if carte.zoom > 1:
		_pill(MINI, 25, "dark", hover == "mini")
		carte.apercu(self, MINI.grow(-12))

func _objectif() -> void:
	var prochain := _ville.next_repair()
	var texte := "Tous les lieux sont réparés !"
	var titre := "L’archipel"
	var action := "Bilan"
	var cle: String = _ville.happiness.palier.cle
	if prochain:
		var site := _ville.sites[prochain]
		titre = _ville.happiness.islands[carte.lieux[prochain].ile].name
		texte = "À réparer   ·   " + site.name
		if prochain == "port-1" and "port-4" not in _repares:
			texte = "Répare le phare et la gare pour ouvrir une traversée."
		elif site.has("participeADecouverte"):
			texte = "Prochaine traversée   ·   " + site.name
		action = "Repérer"
		cle = site.construit
	_pill(OBJECTIF, 42, "dark", hover == "objectif")
	_illustration(cle, Vector2(514, 990), 110, 93)
	_label(titre, 589, 971, 33, skin.mint, true)
	_label(texte, 589, 1014, 27, skin.white, true, 673)
	_bouton(Rect2(1280, 958, 180, 71), "objectif", action, true)

func _bouton_action(r: Rect2) -> void:
	if selection in _repares:
		if categorie() != "":
			_bouton(r, "valider", "Ouvrir", true)
		else:
			_glyph("check", r.get_center() - Vector2(78, 0))
			_label("Réparé", r.get_center().x + 15, r.get_center().y, 31, skin.mint)
		return
	var cout := int(_ville.sites[selection].coutOr)
	var manque := cout - _session.wallet.balance
	if manque > 0:
		_pill(r, 29, "dim")
		_label("Réparer   ·   %d or" % cout, r.get_center().x, r.get_center().y - 11, 25, skin.light, false, r.size.x - 18)
		_label("Or insuffisant", r.get_center().x, r.get_center().y + 15, 21, Color("ffbbb6"))
		return
	_pill(r, 29, "mint", hover == "valider")
	var c := r.get_center()
	_label("Réparer", c.x - 41, c.y, 30, skin.plum)
	_coin(c + Vector2(45, 0), 40)
	_label(cout, c.x + 82, c.y, 30, skin.plum)

func _selection() -> void:
	var lieu := _ville.sites[selection]
	_pill(BARRE, 43)
	_illustration(carte.cle_batiment(selection, true), Vector2(352, 985), 126, 111)
	_label(lieu.name, 437, 964, 36, skin.white, true, 518)
	var avantages := "%s   ·   +%d bonheur   ·   +%d or / vague" % [lieu.role, lieu.bonheur, lieu.orParVague]
	_label(avantages, 437, 1013, 26, skin.mint, true, 522)
	_bouton(FICHE, "fiche", "Fiche")
	_bouton(CADRER, "cadrer", "Zoom")
	_bouton_action(ACTION)
	_round_button(FERMER, "deselectionner", "x")

func _repere() -> void:
	var id := hover.trim_prefix("lieu_") if hover.begins_with("lieu_") else selection
	if id not in carte.lieux:
		return
	var p := carte.ecran(carte.foyer(id))
	if not Rect2(120, 110, 1680, 795).has_point(p):
		return
	var lieu := _ville.sites[id]
	var nom: String = lieu.name
	var largeur := skin.font.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 48
	var decalage := clampf(lieu.largeur * carte.scale.x * 0.53, 38, 179)
	var centre := Vector2(clampf(p.x, largeur / 2 + 20, 1900 - largeur / 2), maxf(148, p.y - decalage - 43))
	var actif := id == selection
	var r := Rect2(centre - Vector2(largeur / 2, 25), Vector2(largeur, 50))
	var fond := OR if actif else skin.plum
	_rounded(r.grow(3), 27, skin.plum if actif else skin.mint)
	_rounded(r, 25, fond)
	var fleche := PackedVector2Array([centre + Vector2(-13, 23), centre + Vector2(0, 39), centre + Vector2(13, 23)])
	draw_colored_polygon(fleche, fond)
	_label(nom, centre.x, centre.y, 25, skin.plum if actif else skin.white)

func _bouton_fiche() -> Rect2:
	return Rect2(828, 799, 264, 78)

func _fiche() -> void:
	var s := _ville.sites[selection]
	var fini := selection in _repares
	var ile: Dictionary = _ville.happiness.islands[carte.lieux[selection].ile]
	var nom: String = ile.name
	_label(s.name, 960, 217, 47, skin.white, false, 742)
	_label("%s   ·   %s   ·   %s" % [nom, s.role, "Réparé" if fini else "En ruine"], 960, 277, 29, skin.mint)
	_illustration(s.ruine, Vector2(743, 423), 286, 203)
	_illustration(carte.cle_batiment(selection, true), Vector2(1177, 423), 286, 203)
	_line(Vector2(938, 427), Vector2(982, 427), OR, 7)
	_line(Vector2(965, 410), Vector2(982, 427), OR, 7)
	_line(Vector2(965, 444), Vector2(982, 427), OR, 7)
	var fonction: String = s.fonction
	if selection == CityState.STRATEGIC.genetique:
		fonction = "Les botanistes étudient les plantes de Port-Croissant."
	_paragraph(fonction, Vector2(960, 565), 862, 27)
	_paragraph(s.scene if fini else s.avant, Vector2(960, 644), 856, 25)
	_label(s.detail if fini else s.degat, 960, 705, 23, skin.mint, false, 866)
	_label("+%d bonheur    ·    +%d or par vague    ·    Île   %d / %d" % [s.bonheur, s.orParVague, ile.count, ile.capacity], 960, 751, 26, OR, false, 866)
	_bouton_action(_bouton_fiche())

func _bilan() -> void:
	var b := _ville.happiness
	_label("Bonheur de la ville", 960, 207, 48)
	_illustration(b.palier.cle, Vector2(653, 313), 208, 146)
	_label("%d / 100   ·   %s" % [b.total, b.palier.nom], 1060, 290, 40, OR)
	_label("Lieux   +%d      Îles terminées   +%d" % [b.points, b.bonus], 1060, 345, 30, skin.mint)
	_label("Île", 610, 398, 24, skin.light, true)
	_label("Réparations", 943, 398, 24, skin.light)
	_label("Bonheur", 1138, 398, 24, skin.light)
	_label("Bonus", 1287, 398, 24, skin.light)
	for i in _ville.islands.size():
		var ile := _ville.islands[i]
		var etat: Dictionary = b.islands[ile.id]
		var ligne := _ligne_ile(i)
		var y := ligne.get_center().y
		_pill(ligne, 24, "card", hover == "ile_" + ile.id)
		_illustration(ile.sol, Vector2(566, y), 76, 58)
		_label(ile.name, 619, y, 28, skin.white, true, 237)
		_label("%d / %d" % [etat.count, ile.sites.size()], 943, y, 29)
		_label("+%d" % etat.points, 1138, y, 29, skin.mint)
		_label("+%d" % etat.bonus if etat.bonus else "—", 1287, y, 29, OR if etat.bonus else skin.light)
		_line(Vector2(1363, y - 10), Vector2(1374, y), skin.mint, 4)
		_line(Vector2(1363, y + 10), Vector2(1374, y), skin.mint, 4)
	_label("Une île entièrement réparée rapporte 5 points de bonheur.", 960, 881, 27, skin.light)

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
	_repere()
	if _temps > 0:
		_pill(Rect2(614, 130, 692, 65), 32, "selected")
		_label(_annonce, 960, 163, 30, OR, false, 648)
		if selection in carte.lieux and _temps > 1.65:
			var t := (2.4 - _temps) / 0.75
			var centre := carte.ecran(carte.foyer(selection))
			for j in 12:
				var p := centre + Vector2.from_angle(j * TAU / 12) * Vector2(116, 84) * (0.45 + t)
				_image(skin.images.etoile, p.x, p.y - t * 43, 26 + 10 * (j % 3), 1.0 - t)
	if panneau:
		draw_rect(Rect2(0, 0, 1920, 1080), Color("110727ae"))
		_pill(FENETRE, 55)
		_round_button(CROIX, "fermer", "x")
		if panneau == "bilan":
			_bilan()
		else:
			_fiche()
