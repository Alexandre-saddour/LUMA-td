extends HudCanvas
## Les coordonnées de dessin délimitent aussi les cibles de la souris et du doigt.
const PISTE := Rect2(488, 884, 1200, 40)
const MENTHE := Color("78f5d0")
const BRUME := Color("a3beda")
const CARTE := Color("11294e")
const LISERE := Color("4671a0")
const CAPSULE := Color("091b3a")
const LOGO := preload("res://assets/embleme.webp")
const SIGNATURES := {
	"givre": "Aurore boréale", "comete": "Supernova",
	"canon": "Rupture", "railgun": "Double hélice",
	"artillerie": "Frappe orbitale",
	"iem": "Orage magnétique", "inhibitrice": "Lotus céleste",
}
@onready var labo := get_parent()
var zones: Dictionary[String, Rect2] = {}

func action(p: Vector2) -> String:
	for cle in zones:
		if zones[cle].has_point(p):
			return cle
	return ""

func _draw() -> void:
	if not labo.tour:
		return
	zones.clear()
	_selecteur()
	_entete()
	_reglages()
	_lecture()

func _selecteur() -> void:
	var marge := screen_margin()
	var colonne := Rect2(-marge, Vector2(400 + marge.x, 1080 + 2 * marge.y))
	draw_hud_gradient(colonne, Color("132f56"), Color("081a38"))
	draw_rect(Rect2(399, -marge.y, 1, colonne.size.y), Color("3c6087"))
	draw_image(LOGO, 62, 63, 70)
	draw_text_at("LUMA", 116, 50, 20, MENTHE)
	draw_text_at("Labo des attaques", 115, 86, 31, PAPER, 267)
	draw_line(Vector2(24, 125), Vector2(375, 125), Color("345579"), 2)
	for i in range(labo.modeles.size()):
		var modele: TowerDefinition = labo.modeles[i]
		var y := 144 + 102 * i
		var cle := "tour_%d" % i
		var boite := Rect2(20, y, 360, 82)
		zones[cle] = boite
		var actif: bool = i == labo.index
		if actif:
			draw_frame(boite, 19, Color("174d73"), MENTHE)
		elif hover == cle:
			draw_rounded(boite, 19, Color("21446e"))
		var style: TowerSkin = labo.carte.skin.towers[modele.id]
		var icon := style.icon
		var largeur := minf(74, 69.0 * icon.get_width() / icon.get_height())
		draw_image(icon, 75, y + 41, largeur)
		draw_text_at(modele.display_name, 130, y + 36, 26, MENTHE if actif else PAPER, 185)
		draw_text_at(modele.tag, 130, y + 63, 20, BRUME, 178)
		draw_rounded(Rect2(329, y + 24, 33, 34), 9, MENTHE if actif else Color("203e62"))
		draw_label((i + 1) % 10, 345, y + 41, 20, NAVY if actif else HUD_MUTED)

func _entete() -> void:
	if labo.jardin:
		draw_hud_gradient(Rect2(400, 0, 1520 + screen_margin().x, 228), Color("03102bf2"), Color("03102b00"))
	var modele: TowerDefinition = labo.tour.definition
	var titre := 36 if modele.id in ["canon", "artillerie", "iem"] and labo.tour.specialization else 49
	draw_text_at(modele.display_name, 462, 59 + titre * .34, titre, PAPER, 440)
	var ultime: bool = labo.specialise
	var resume := modele.summary
	var choix: String = labo.tour.specialization
	var nom: String = TowerRank.SPECIALIZATION_NAMES.get(choix, SIGNATURES.get(modele.id, ""))
	if ultime and nom and not (choix and modele.id == "inhibitrice"):
		if choix == TowerRank.BLIZZARD:
			nom = "Vent glacial"
		elif choix == TowerRank.ICE_PRISON:
			nom = "Bloc de glace"
		var debut := 480 + minf(440, HUD_FONT.get_string_size(modele.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, titre).x)
		var w := minf(880 - debut, HUD_FONT.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 62)
		draw_frame(Rect2(debut, 37, w, 44), 18, Color("352744"), Color("d5904b"), 1.5)
		var centre := Vector2(debut + 24, 59)
		var points := PackedVector2Array()
		for i in 8:
			points.append(centre + Vector2.from_angle(PI * 0.25 * i) * (4 if i % 2 else 11))
		draw_colored_polygon(points, HUD_GOLD)
		draw_label(nom, debut + 41, 59, 21, HUD_GOLD, true, w - 53)
	if choix:
		var teinte := SpecializationFX.tint(choix)
		var bilan := "%d dégâts" % labo.degats
		if choix == TowerRank.DOUBLE_SHOT:
			if labo.tour.second_target:
				bilan = "2 × " + bilan
			resume = "Tire sur deux cibles à la fois, à pleine puissance."
		elif choix == TowerRank.TEAMWORK:
			resume = "+%d %% de dégâts sur cible ralentie, contrôlée ou affaiblie." % TowerRank.TEAMWORK_PERCENT
		elif choix == TowerRank.BLIZZARD:
			resume = "La tempête ralentit de %d %% tous les ennemis à portée." % roundi(labo.tour.rank.slow * 100)
			if labo.jeu.mobs.size() > 1:
				bilan = "%d × " % labo.jeu.mobs.size() + bilan
		elif choix == TowerRank.BLAZE:
			resume = "L’impact embrase le sol pendant 2 s. %d %% du tir toutes les 0,5 s." % TowerRank.BLAZE_PERCENT
			if not labo.degats:
				bilan = "En vol"
		elif choix == TowerRank.FIRE_RING:
			resume = "Chaque ennemi à portée subit %d dégâts par seconde en continu." % labo.tour.fire_dps
			if labo.jeu.mobs.size() > 1:
				bilan = "%d × " % labo.jeu.mobs.size() + bilan
		elif choix == TowerRank.SKY_EYE:
			resume = "Portée infinie. La cible se trouve à %d px au sol." % roundi(labo.tour.shot_aim.length())
		elif choix == TowerRank.HEADHUNTER:
			var morts := "1 élimination" if labo.tour.kills == 1 else "%d éliminations" % labo.tour.kills
			resume = "%s  ·  +%d %% par élimination  ·  Prochain tir à %d dégâts" % [morts, TowerRank.KILL_PERCENT, labo.tour.damage]
		elif choix == TowerRank.TRANSFER:
			resume = "Un soin bloqué renforce les tours à portée pendant %d s." % TowerRank.TRANSFER_DURATION
			var allie: TowerState = labo.jeu.towers[1]
			bilan = "Sniper  ·  %d" % allie.damage
			if allie.boosted_until > 0:
				bilan = "%d dég. (+%d %%)" % [allie.damage, TowerRank.TRANSFER_PERCENT]
		elif choix == TowerRank.INVERSION:
			resume = "Les soins et la régénération bloqués infligent des dégâts purs."
			bilan = "%d PV inversés" % labo.inverses
		elif choix in TowerRank.AUTO_COOLDOWNS:
			var recharge: float = TowerRank.AUTO_COOLDOWNS[choix]
			var attente := _ability_wait(labo.tour, labo.jeu.time)
			if choix == TowerRank.ICE_PRISON:
				bilan = _freeze_label(attente)
				resume = "Onde −%d %%  ·  Gel de %s toutes les %d s" % [
						roundi(labo.tour.rank.slow * 100), HudCanvas.seconds_label(TowerRank.FREEZE_DURATION), recharge]
				if labo.mode == 1:
					resume += "  ·  Priorité à Lampion"
			else:
				bilan = ("Prête dans %.1f s" % attente).replace(".", ",") if attente else "Prête"
				if choix == TowerRank.MAGNET:
					resume = "Auto · %d s   Attire les ennemis pendant %d s, puis explose." % [recharge, TowerRank.MAGNET_HOLD]
				else:
					resume = "Auto · %d s   Les %d frappes remontent la voie vers le portail." % [recharge, TowerRank.CARPET_COUNT]
		elif choix == TowerRank.SHORT_CIRCUIT:
			resume = "Passif · Couper un bouclier étourdit son porteur pendant 1 s."
			bilan = "Étourdi" if labo.jeu.mobs[0].is_stunned(labo.jeu.time) else "Libre"
		elif choix == TowerRank.CRUSHER:
			resume = "Passif · Ignore les protections. Soins et régénération −75 % pendant 4 s."
			bilan = "Soin %d / 100" % labo.soin_recu if labo.degats else "En vol"
		elif choix == TowerRank.IMPALE:
			var n: int = labo.jeu.mobs[0].marks.get("shells", 0)
			resume = "Passif · Les trois obus explosent au 3ᵉ impact sur la même cible."
			bilan = "%d / 3 obus" % n if n else "%d dégâts" % labo.degats
		elif choix == TowerRank.ROADBLOCK:
			resume = "Passif · La cible s’arrête pendant %s et bloque les ennemis derrière elle." % HudCanvas.seconds_label(TowerRank.BLOCK_DURATION)
			bilan = "À l’arrêt" if labo.jeu.mobs[0].is_blocking(labo.jeu.time) else "En mouvement"
		elif choix in [TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT]:
			if choix == TowerRank.WALL_BOUNCE:
				resume = "Passif · Le tir dépasse sa portée et rebondit une fois sur le mur."
			else:
				resume = "Passif · Le tir suit la voie jusqu’à la limite de portée."
			bilan = "%d / %d touchés" % [labo.touches, labo.jeu.mobs.size()] if labo.mode == 1 else bilan
		draw_frame(Rect2(895, 37, 227, 44), 18, CAPSULE, teinte, 1.5)
		SpecializationFX.emblem(self, choix, Vector2(923, 59), 15)
		draw_label(bilan, 1026, 59, 22, teinte, false, 171)
	draw_text_at(resume, 464, 117, 23, HUD_MUTED, 680)
	draw_text_at("Apparence", 1172, 50, 20, BRUME)
	draw_text_at("Rang", 1581, 50, 20, BRUME)
	zones.comparer = Rect2(1678, 21, 186, 36)
	draw_frame(zones.comparer, 13, HUD_CARD if hover == "comparer" else CAPSULE, LISERE, 1)
	draw_text_at("Sans spécialité" if ultime else "Spécialiser", 1693, 46, 18, PAPER)
	draw_rounded(Rect2(1823, 26, 31, 26), 8, Color("24527c"))
	draw_label("M", 1838, 39, 17, HUD_SKY)
	draw_frame(Rect2(1170, 65, 380, 61), 18, CAPSULE, Color("345881"), 1)
	for cote in [-1, 1]:
		var boite := Rect2(1176 if cote < 0 else 1496, 70, 49, 51)
		var cle := "famille_%d" % cote
		zones[cle] = boite
		if hover == cle:
			draw_rounded(boite, 14, HUD_CARD)
		var pointe := boite.get_center() + Vector2(cote * 4, 0)
		draw_hud_line(pointe, pointe + Vector2(-cote * 9, -10), HUD_SKY, 3.5)
		draw_hud_line(pointe, pointe + Vector2(-cote * 9, 10), HUD_SKY, 3.5)
	draw_label(SkinCollection.FAMILIES[labo.famille_id()], 1360, 95, 23, PAPER, false, 262)
	_segments("rang", Rect2(1578, 65, 286, 61), ["1", "2", "3", "Spé"], 3 if ultime else labo.rang)

func _segments(prefixe: String, boite: Rect2, choix: Array, index: int) -> void:
	draw_frame(boite, 18, CAPSULE, Color("345881"), 1)
	var largeur := (boite.size.x - 10.0) / choix.size()
	for i in choix.size():
		var zone := Rect2(boite.position + Vector2(5 + i * largeur, 5), Vector2(largeur, boite.size.y - 10))
		var cle := "%s_%d" % [prefixe, i]
		zones[cle] = zone.grow(2)
		var c := zone.get_center()
		if prefixe == "rang" and i == choix.size() - 1 and i == index:
			draw_rounded(zone, 14, HUD_GOLD)
			draw_label(choix[i], c.x, c.y, 23, NAVY)
			continue
		if i == index or hover == cle:
			draw_rounded(zone, 14, Color("1d537d") if i == index else HUD_CARD)
		draw_label(choix[i], c.x, c.y, 23, HUD_SKY if i == index else HUD_MUTED, false, largeur - 12)

func _reglages() -> void:
	if labo.tour.specialization:
		_specialisations()
	else:
		draw_rounded(Rect2(462, 772, 594, 54), 19, Color("061937bf"))
		draw_label("Clique dans l’arène pour déplacer la cible et tirer", 759, 799, 22, HUD_MUTED, false, 558)
	_segments("cible", Rect2(1237, 767, 420, 62), labo.MODES, labo.mode)
	var boite := Rect2(1678, 767, 186, 62)
	zones.fond = boite
	draw_frame(boite, 18, HUD_CARD if hover == "fond" else CAPSULE, LISERE, 1)
	_symbol("changer", 1700, 784, 28)
	draw_label("Jardin" if not labo.jardin else "Nuit", 1794, 798, 23, PAPER)

func _specialisations() -> void:
	var options: PackedStringArray = labo.tour.rank.specializations
	var grand: bool = labo.tour.definition.id in ["givre", "canon", "railgun"]
	var large: bool = labo.tour.definition.id in ["iem", "artillerie"]
	for i in options.size():
		var cle := "specialisation_%d" % i
		var zone := Rect2(462, 767, 198, 62) if i == 0 else Rect2(672, 767, 266, 62)
		if grand:
			zone = Rect2(462 + i * 352, 767, 340, 62)
		elif large:
			zone = Rect2(462 + i * 278, 767, 266, 62)
		zones[cle] = zone
		var actif: bool = i == labo.specialisation
		var teinte := SpecializationFX.tint(options[i])
		draw_frame(zone, 18, HUD_CARD if actif or hover == cle else CAPSULE, teinte if actif else LISERE, 3 if actif else 1)
		SpecializationFX.emblem(self, options[i], Vector2(zone.position.x + 31, 798), 17)
		draw_label(TowerRank.SPECIALIZATION_NAMES[options[i]], zone.get_center().x + 23, 798, 23,
				teinte if actif else PAPER, false, zone.size.x - 71)
	if grand or (large and labo.tour.specialization in TowerRank.AUTO_COOLDOWNS):
		draw_rounded(Rect2(1171, 780, 36, 36), 10, HUD_CARD)
		draw_label("S", 1189, 798, 20, HUD_SKY)
	elif large:
		zones.ralentir = Rect2(1019, 767, 192, 62)
		draw_frame(zones.ralentir, 18, HUD_CARD if hover == "ralentir" else CAPSULE, LISERE, 1)
		draw_label("Bouclier", 1079, 798, 21, HUD_SKY if labo.bouclier else BRUME)
		draw_rounded(Rect2(1133, 780, 64, 36), 18, HUD_SKY if labo.bouclier else LISERE)
		draw_circle(Vector2(1178 if labo.bouclier else 1152, 798), 13, NAVY if labo.bouclier else PAPER, true, -1, true)
	elif labo.tour.specialization in [TowerRank.TEAMWORK, TowerRank.TRANSFER, TowerRank.INVERSION]:
		var equipe: bool = labo.tour.specialization == TowerRank.TEAMWORK
		var actif: bool = labo.ralentie if equipe else labo.soins
		zones.ralentir = Rect2(955, 767, 256, 62)
		draw_frame(zones.ralentir, 18, HUD_CARD if hover == "ralentir" else CAPSULE, LISERE, 1)
		draw_label("Cible ralentie" if equipe else "Soins ennemis", 1046, 798, 21, HUD_SKY if actif else BRUME)
		draw_rounded(Rect2(1133, 780, 64, 36), 18, HUD_SKY if actif else LISERE)
		draw_circle(Vector2(1178 if actif else 1152, 798), 13, NAVY if actif else PAPER, true, -1, true)
	elif labo.tour.specialization == TowerRank.HEADHUNTER:
		zones.ralentir = Rect2(955, 767, 256, 62)
		draw_frame(zones.ralentir, 18, HUD_CARD if hover == "ralentir" else CAPSULE, LISERE, 1)
		draw_label("Repartir à zéro", 1082, 798, 21, HUD_SKY)
	elif labo.tour.second_target or labo.tour.specialization != TowerRank.DOUBLE_SHOT:
		draw_rounded(Rect2(959, 780, 36, 36), 10, HUD_CARD)
		draw_label("S", 977, 798, 20, HUD_SKY)
		draw_label("Changer de spécialisation", 1110, 798, 20, HUD_MUTED, false, 214)
	else:
		draw_label("Essaie le mode Groupe", 1082, 798, 21, HUD_MUTED, false, 256)

func _lecture() -> void:
	var boite := Rect2(453, 854, 1418, 197)
	_hud_glass(boite, 30)
	zones.temps = PISTE.grow(7)
	var ratio: float = labo.progression()
	var y := PISTE.get_center().y
	draw_meter(Rect2(PISTE.position.x, y - 4, PISTE.size.x, 8), ratio, MENTHE, Color("37587f"))
	var x := PISTE.position.x + ratio * PISTE.size.x
	draw_circle(Vector2(x, y), 16 if hover == "temps" else 13, Color(MENTHE, 0.21), true, -1, true)
	draw_circle(Vector2(x, y), 8, MENTHE, true, -1, true)
	draw_label(("%.2f s" % (ratio * labo.duree)).replace(".", ","), 1773, y, 23, MENTHE)
	var tir := Rect2(487, 942, 264, 78)
	zones.tir = tir
	draw_rounded(Rect2(tir.position + Vector2(0, 5), tir.size), 22, Color("2a9fa5"))
	draw_rounded(tir, 22, MENTHE.lightened(0.20) if hover == "tir" else MENTHE)
	var continu: bool = labo.tour.specialization == TowerRank.FIRE_RING
	_symbol("repere", 503 if continu else 512, 962, 39)
	draw_text_at("Rejouer" if continu else "Tirer", 548 if continu else 566, 992, 26 if continu else 32, NAVY)
	draw_rounded(Rect2(654, 962, 79, 38), 10, Color("0d486633"))
	draw_label("Espace", 694, 981, 19, NAVY)
	var auto := Rect2(774, 942, 225, 78)
	if continu:
		draw_label("Feu continu", auto.get_center().x, 981, 26, SpecializationFX.tint(TowerRank.FIRE_RING))
	else:
		zones.auto = auto
		_hud_card(auto, "auto", labo.automatique, false, false, 20)
		draw_label("Tir auto", 849, 981, 26)
		draw_rounded(Rect2(911, 963, 66, 36), 18, MENTHE if labo.automatique else Color("39557c"))
		draw_circle(Vector2(959 if labo.automatique else 929, 981), 13, NAVY if labo.automatique else PAPER, true, -1, true)
	var lecture := Rect2(1022, 942, 172, 78)
	zones.pause = lecture
	_hud_card(lecture, "pause", false, false, false, 20)
	if labo.pause:
		draw_colored_polygon(PackedVector2Array([Vector2(1045, 967), Vector2(1068, 981), Vector2(1045, 995)]), PAPER)
	else:
		_symbol("pause", 1042, 965, 32)
	draw_label("Lecture" if labo.pause else "Pause", 1128, 981, 25, PAPER, false, 103)
	var pas := Rect2(1209, 942, 78, 78)
	zones.pas = pas
	_hud_card(pas, "pas", false, false, false, 20)
	draw_colored_polygon(PackedVector2Array([Vector2(1235, 968), Vector2(1253, 981), Vector2(1235, 994)]), PAPER)
	draw_hud_line(Vector2(1259, 969), Vector2(1259, 993), PAPER, 4)
	draw_text_at("Vitesse", 1330, 989, 23, HUD_MUTED)
	_segments("vitesse", Rect2(1430, 949, 407, 65), ["×0,25", "×0,5", "×1", "×2"], labo.vitesse)
