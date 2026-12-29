extends HudCanvas
## La grille reste entière à l'écran. Le sommaire propose les mêmes choix par nom.
const Essai := preload("res://atelier_luma/essai_module.gd")
const Etat := Essai.Etat
const Specialisation := preload("res://scripts/presentation/vfx/specialization.gd")
const LOGO := preload("res://assets/embleme.webp")
const FOND := Color("091c3a")
const TRAIT := Color("395c84")
const BRUME := Color("accae7")
const MENTHE := Color("71f5d0")
const SURVOL := Color("20446d")
@onready var labo := get_parent()
var zones: Dictionary[String, Rect2] = {}
var essai: Essai
var accent: Color

func action(point: Vector2) -> String:
	for cle in zones:
		if zones[cle].has_point(point):
			return cle.trim_prefix("nom_")
	return ""

func _draw() -> void:
	essai = labo.essai
	if not essai:
		return
	accent = Etat.color(essai.id)
	zones.clear()
	_catalogue()
	if labo.sommaire:
		_liste()
	else:
		_entete()
		if essai.id == "M073":
			_frein()
		_suivi()
		_lecture()
		if hover in Research.MODULES:
			var zone := zones[hover]
			var nom: String = Research.MODULES[hover].name
			var y := zone.get_center().y
			var x := zone.end.x + 10
			draw_frame(Rect2(x, y - 25, 356, 50), 15, FOND, TRAIT)
			draw_label(hover, x + 47, y, 19, MENTHE)
			draw_label(nom, x + 91, y, 21, PAPER, true, 250)

func _catalogue() -> void:
	var marge := screen_margin()
	var colonne := Rect2(-marge, Vector2(504 + marge.x, 1080 + 2 * marge.y))
	draw_hud_gradient(colonne, Color("132f56"), Color("081a38"))
	draw_rect(Rect2(503, -marge.y, 1, colonne.size.y), TRAIT)
	draw_image(LOGO, 62, 54, 68)
	draw_text_at("LUMA", 112, 42, 19, MENTHE)
	draw_text_at("Labo des modules", 110, 79, 34, PAPER, 350)
	draw_line(Vector2(28, 103), Vector2(476, 103), TRAIT, 1.5)
	var y := 130
	for famille in labo.familles:
		var selection: bool = essai.id in labo.familles[famille]
		draw_label(famille, 30, y, 21, MENTHE if selection else BRUME, true, 412)
		var x := 49
		for id in labo.familles[famille]:
			var boite := Rect2(x - 24, y + 18, 48, 48)
			zones[id] = boite
			if id == essai.id:
				draw_frame(boite, 14, Color("24486f"), accent, 3)
			elif id == hover:
				draw_frame(boite, 14, SURVOL, MENTHE)
			else:
				draw_rounded(boite, 14, Color("0a2043"))
			draw_image(ResearchCanvas.ART[id], x, y + 42, 41)
			x += 51
		y += 87
	zones.liste = Rect2(26, 992, 451, 61)
	draw_frame(zones.liste, 17, SURVOL if hover == "liste" else FOND, TRAIT)
	for i in 3:
		draw_circle(Vector2(55, 1014 + i * 9), 2.4, MENTHE, true, -1, true)
		draw_rounded(Rect2(63, 1012 + i * 9, 20, 4), 2, MENTHE)
	draw_label("Retour à l’essai" if labo.sommaire else "Liste des %d modules" % labo.modules.size(), 104, 1022, 23, PAPER, true)
	_touche("L", 444, 1022)

func _liste() -> void:
	var marge := screen_margin()
	draw_rect(Rect2(504, -marge.y, 1416 + marge.x, 1080 + 2 * marge.y), FOND)
	var choix := PackedStringArray()
	var selection := essai.partenaire if labo.association else essai.id
	for id in labo.modules:
		if not labo.association or Essai.compatible(essai.id, essai.modele, id):
			choix.append(id)
	if labo.association:
		draw_text_at("Associer un module", 552, 73, 40)
		draw_label("%s  +  %s" % [essai.tour.definition.display_name, Research.MODULES[essai.id].name], 991, 59, 22, BRUME, true, 778)
	else:
		draw_text_at("Choisir un module", 552, 73, 40)
		draw_label("Clique sur un nom pour lancer l’essai", 957, 59, 22, BRUME, true)
	zones.fermer = Rect2(1812, 28, 63, 58)
	draw_close_button(zones.fermer, "fermer")
	var lignes := ceili(choix.size() / 3.0)
	for i in choix.size():
		var id := choix[i]
		var x: int = 541 + 452 * (i / lignes)
		var y: int = 112 + 50 * (i % lignes)
		var boite := Rect2(x, y, 435, 48)
		var cle := ("associer_" if labo.association else "nom_") + id
		zones[cle] = boite
		if id == selection or cle.trim_prefix("nom_") == hover:
			draw_frame(boite, 14, SURVOL, accent if id == selection else MENTHE)
		elif i % 2 == 0:
			draw_rounded(boite, 14, Color("102848"))
		draw_image(ResearchCanvas.ART[id], x + 29, y + 24, 40)
		draw_label(id, x + 90, y + 24, 18, BRUME)
		draw_label(Research.MODULES[id].name, x + 135, y + 24, 22, accent if id == selection else PAPER, true, 290)

func _partenaire() -> void:
	var id := essai.partenaire
	var actif := id in essai.tour.fitted
	var teinte := Etat.color(id) if actif else TRAIT
	var boite := Rect2(1230, 42, 343, 63)
	zones.partenaires = boite
	draw_frame(boite, 18, SURVOL if hover in ["partenaires", "combinaison"] else FOND, teinte)
	if not id:
		draw_label("+  Associer un module", 1251, 74, 22, MENTHE, true, 252)
		_touche("C", 1538, 74)
		return
	zones.partenaires.size.x -= 76
	zones.combinaison = Rect2(1497, 42, 76, 63)
	draw_image(ResearchCanvas.ART[id], 1265, 74, 47, 1.0 if actif else .5)
	draw_label(Research.MODULES[id].name, 1299, 74, 21, PAPER if actif else BRUME, true, 196)
	draw_rounded(Rect2(1510, 60, 49, 28), 14, teinte)
	draw_circle(Vector2(1545 if actif else 1524, 74), 10, NAVY if actif else PAPER, true, -1, true)

func _entete() -> void:
	var info: Dictionary = Research.MODULES[essai.id]
	var marge := screen_margin()
	draw_hud_gradient(Rect2(504, -marge.y, 1416 + marge.x, 343 + marge.y), Color("03122ede"), Color("03122e00"))
	draw_frame(Rect2(553, 32, 90, 90), 26, FOND, Color(accent, .66))
	draw_image(ResearchCanvas.ART[essai.id], 598, 77, 80)
	draw_text_at(essai.id + "    /    " + info.family, 669, 57, 22, accent)
	draw_text_at(info.name, 666, 109, 47, PAPER, 546)
	_partenaire()
	zones.avant = Rect2(1597, 42, 63, 63)
	zones.apres = Rect2(1808, 42, 63, 63)
	draw_arrow(zones.avant, "avant", -1)
	draw_arrow(zones.apres, "apres", 1)
	draw_label("%02d  /  %d" % [labo.index + 1, labo.modules.size()], 1734, 74, 26, PAPER)
	_hud_wrap(info.detail, Vector2(555, 137), 1313, 25, PAPER)
	for i in info.towers.size():
		var modele: String = info.towers[i]
		var cle := "tour_" + modele
		var boite := Rect2(553 + i * 72, 218, 64, 62)
		zones[cle] = boite
		var actif := modele == essai.modele
		draw_frame(boite, 18, SURVOL if actif or hover == cle else FOND, MENTHE if actif else TRAIT, 2 if actif else 1)
		var icone: Texture2D = labo.carte.skin.towers[modele].icon
		draw_image(icone, boite.position.x + 32, 249, minf(56.0, 54.0 * icone.get_width() / icone.get_height()))
	var nom := essai.tour.definition.display_name
	if hover.begins_with("tour_") and zones.has(hover):
		nom = essai.jeu.level.tower(hover.trim_prefix("tour_")).display_name
	var x: int = 567 + 72 * info.towers.size()
	draw_label(nom, x, 235, 24, MENTHE, true, 1470 - x)
	draw_label("Niveau %d" % (essai.tour.level + 1), x, 263, 20, BRUME, true)
	if essai.id in ["M076", "M081"] and essai.modele == "comete":
		_brasier()
	zones.avec = Rect2(1511, 218, 154, 62)
	zones.sans = Rect2(1665, 218, 154, 62)
	zones.comparaison = Rect2(1819, 218, 52, 62)
	var survol := hover in ["avec", "sans", "comparaison"]
	draw_frame(Rect2(1511, 218, 360, 62), 18, SURVOL if survol else FOND, TRAIT)
	var avec := essai.equipe
	draw_rounded(Rect2(1517 if avec else 1665, 224, 148, 50), 14, MENTHE if avec else HUD_GOLD)
	draw_label("Avec", 1591, 249, 23, NAVY if avec else BRUME)
	draw_label("Sans", 1739, 249, 23, BRUME if avec else NAVY)
	_touche("M", 1840, 249)

func _brasier() -> void:
	var actif := essai.tour.specialization == TowerRank.BLAZE
	var feu := Specialisation.tint(TowerRank.BLAZE)
	zones.classique = Rect2(1045, 218, 171, 62)
	zones.brasier = Rect2(1216, 218, 196, 62)
	draw_frame(Rect2(1045, 218, 367, 62), 18, SURVOL if hover in ["classique", "brasier"] else FOND, TRAIT)
	draw_rounded((zones.brasier if actif else zones.classique).grow(-6), 14, Color("683444") if actif else SURVOL)
	draw_label("Classique", 1130, 249, 22, BRUME if actif else PAPER)
	Specialisation.emblem(self, TowerRank.BLAZE, Vector2(1256, 249), 17, 1.0 if actif else .65)
	draw_label(TowerRank.SPECIALIZATION_NAMES[TowerRank.BLAZE], 1332, 249, 23, feu if actif else BRUME)

func _frein() -> void:
	var actif := Etat.braking(essai.tour, essai.jeu) > 0
	if not actif and essai.cible.marks.get("relay", 0.0) <= essai.jeu.time:
		return
	var p: Vector2 = labo.carte.transform * essai.cible.position - Vector2(0, 171)
	var teinte := Etat.SKY if actif else HUD_GOLD
	var titre := "Marqué"
	if actif:
		titre = "Frein −%d %%" % roundi(Etat.Rules.BRAKE_STRENGTH * 100)
	var largeur := 168 if actif else 122
	draw_frame(Rect2(p.x - largeur * .5, p.y - 21, largeur, 42), 21, FOND, teinte)
	draw_label(titre, p.x, p.y, 23, teinte)

func _suivi() -> void:
	var marge := screen_margin()
	draw_hud_gradient(Rect2(504, 678, 1416 + marge.x, 182), Color("05132d00"), Color("05132df5"))
	draw_rect(Rect2(504, 860, 1416 + marge.x, 220 + marge.y), Color("05132df5"))
	var jauge := essai.jauge()
	var actif := jauge > 0 or essai.equipe and Etat.pulse(essai.porteuse(), essai.id, essai.jeu.time) > 0
	var encre := accent if actif else BRUME
	draw_frame(Rect2(552, 743, 1319, 98), 24, Color("0a2043ec"), TRAIT)
	draw_circle(Vector2(606, 792), 33, FOND, true, -1, true)
	draw_arc(Vector2(606, 792), 32, 0, TAU, 48, TRAIT, 4, true)
	if jauge:
		draw_arc(Vector2(606, 792), 32, -PI / 2, TAU * jauge - PI / 2, 48, accent, 5, true)
	draw_image(ResearchCanvas.ART[essai.id], 606, 792, 49, 1.0 if actif else .55)
	draw_label("ÉTAT DU MODULE", 663, 774, 17, BRUME, true)
	draw_label(essai.statut(), 662, 808, 27, encre, true, 197)
	draw_rect(Rect2(877, 766, 2, 52), TRAIT)
	draw_label("SITUATION", 907, 774, 17, BRUME, true)
	draw_label(essai.observation(), 906, 808, 24, PAPER, true, 440)
	draw_rect(Rect2(1368, 766, 2, 52), TRAIT)
	if essai.id == "M073":
		draw_label("VITESSE DU POM", 1398, 774, 17, BRUME, true)
		draw_label("%d u/s" % roundi(essai.cible.speed_now), 1397, 808, 26, HUD_GOLD, true, 100)
		if essai.cible.slow > 0:
			draw_label("−%d %%" % roundi(essai.cible.slow * 100), 1541, 808, 23, HUD_SKY)
	else:
		var achat := essai.id == "M102"
		var libelle := "COÛT DU NIVEAU %d" % essai.niveau_prix if essai.niveau_prix else "SPÉCIALISATION"
		draw_label(libelle if achat else "DÉGÂTS CUMULÉS", 1398, 774, 17, BRUME, true)
		var montant := ("%d or" % essai.prix if essai.prix else "—") if achat else str(essai.degats)
		draw_label(montant, 1397, 808, 28, HUD_GOLD, true, 94)
		var ecart: int = labo.ecarts[essai.image]
		if essai.equipe and ecart:
			var mieux := ecart < 0 if achat else ecart > 0
			draw_label("(%+d)" % ecart, 1541, 808, 22, MENTHE if mieux else Etat.PINK, false, 96)
	zones.instant = Rect2(1610, 761, 240, 62)
	draw_frame(zones.instant, 17, SURVOL if hover == "instant" else FOND, accent)
	var titre := "Voir l’effet" if essai.equipe and essai.id != "M004" else "Instant clé"
	if labo.pause and labo.instants.size() > 1 and essai.image in labo.instants:
		titre = "Instant suivant"
	draw_label(titre, 1708, 792, 23, PAPER)
	_touche("E", 1818, 792)

func _touche(titre: String, x: int, y: int) -> void:
	draw_rounded(Rect2(x - 17, y - 17, 34, 34), 10, Color("22456a"))
	draw_label(titre, x, y, 20, HUD_SKY)

func _lecture() -> void:
	var piste: Rect2 = labo.PISTE
	zones.piste = piste.grow(10)
	var x := piste.position.x
	var y := piste.get_center().y
	var largeur := piste.size.x / essai.duree
	var curseur := x + essai.image * largeur
	draw_rounded(Rect2(x, y - 6, piste.size.x, 12), 6, TRAIT)
	var teinte := accent if essai.equipe else BRUME
	for plage in labo.plages:
		draw_rounded(Rect2(x + plage.x * largeur, y - 6, (plage.y - plage.x) * largeur, 12), 6, Color(teinte, .72))
	if essai.id == "M073" and essai.equipe and labo.impacts.size() == 2:
		var marque := Rect2(x + labo.impacts[0] * largeur, y - 6, (labo.impacts[1] - labo.impacts[0]) * largeur, 12)
		draw_rounded(marque, 6, HUD_GOLD)
	for image in labo.impacts:
		var pose: bool = essai.id == "M073" and essai.equipe and image == labo.impacts[0]
		draw_circle(Vector2(x + image * largeur, y), 7.5, HUD_GOLD if pose else teinte, true, -1, true)
	draw_circle(Vector2(curseur, y), 15, FOND, true, -1, true)
	draw_circle(Vector2(curseur, y), 11 if hover != "piste" else 13, PAPER, true, -1, true)
	var temps := "%.2f / %.2f s" % [essai.jeu.time, essai.duree * Essai.PAS]
	draw_label(temps.replace(".", ","), 1794, y, 23, PAPER, false, 171)
	y = 962
	for i in 4:
		var cle: String = ["rejouer", "retour", "pause", "pas"][i]
		var boite := Rect2(552 + i * 86, y - 35, 75, 70)
		zones[cle] = boite
		var p := boite.get_center()
		if cle == "pause":
			draw_rounded(boite, 20, PAPER if hover == cle else MENTHE)
			if not labo.pause:
				for dx in [-10, 3]:
					draw_rounded(Rect2(p.x + dx, y - 13, 7, 26), 3, NAVY)
			else:
				_triangle(p, 1, NAVY)
		else:
			draw_frame(boite, 20, SURVOL if hover == cle else FOND, TRAIT)
			if cle == "rejouer":
				_symbol("relancer", p.x - 17, y - 17, 34)
			else:
				var sens := -1 if cle == "retour" else 1
				_triangle(p - Vector2(sens * 4, 0), sens, PALE)
				draw_rounded(Rect2(p.x + sens * 13 - 2, y - 12, 4, 24), 2, PALE)
	draw_frame(Rect2(921, y - 35, 458, 70), 20, FOND, TRAIT)
	for i in labo.VITESSES.size():
		var zone := Rect2(928 + i * 111, y - 28, 111, 56)
		var cle := "vitesse_%d" % i
		zones[cle] = zone
		if labo.vitesse == i or hover == cle:
			draw_rounded(zone, 15, Color("19547a") if labo.vitesse == i else SURVOL)
		draw_label(["×0,25", "×0,5", "×1", "×2"][i], zone.get_center().x, y, 23, HUD_SKY if labo.vitesse == i else BRUME)
	zones.tout = Rect2(1420, y - 35, 451, 70)
	draw_frame(zones.tout, 20, SURVOL if hover == "tout" or labo.defilement else FOND, MENTHE if labo.defilement else TRAIT)
	var libelle := "Arrêter le défilement" if labo.defilement else "Tout voir en continu"
	draw_label(libelle, 1617, y, 24, MENTHE if labo.defilement else PAPER)
	_touche("A", 1830, y)
	draw_label("Espace   Lecture / Pause         ←  →   Image par image         ↑  ↓   Module         R   Rejouer         1 – 9   Tour", 1212, 1038, 20, BRUME, false, 1300)

func _triangle(p: Vector2, sens: int, couleur: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-9 * sens, -13), p + Vector2(12 * sens, 0), p + Vector2(-9 * sens, 13)]), couleur)
