extends Node2D
## Chaque effet conserve son point d’apparition, même si sa source disparaît.
const Comete := preload("res://scripts/presentation/map/comete.gd")
const Givre := preload("res://scripts/presentation/map/givre.gd")
const Attaques := preload("res://scripts/presentation/vfx/attack_fx.gd")
const SpecializationFX := preload("res://scripts/presentation/vfx/specialization.gd")
const Abilities := preload("res://scripts/presentation/vfx/abilities.gd")
const Motif := preload("res://scripts/presentation/vfx/motif.gd")
static var _symboles: Array[Motif] = []
static var _chevron := Motif.new()
static var _transfert_fx := Motif.new(true)
static var _bonus_fx := Motif.new()
static var _inversion_fx := Motif.new()
var modules := preload("res://scripts/presentation/vfx/module_fx.gd").new()
@onready var _marquages := Node2D.new()
var attaques: Attaques
var cometes: Comete
var givre: Givre
var partie: Simulation
var skin: GameSkin
var actifs: Array = []
var sortie := Vector2.ZERO
var eclairer_serre := true
var lueur := GradientTexture2D.new()
var _cible: MobState
var _seconde: MobState

# Les trois flèches du lien conservent chacune leur rayon et leur étoile.
static func _static_init() -> void:
	var vert := SpecializationFX.POWER
	_chevron.courbe([Vector2(-9, 8), Vector2.ZERO, Vector2(9, 8)], 5, vert)
	for j in 3:
		var r := 13 - j * 2
		var symbole := Motif.new()
		for cote: int in [-1, 1]:
			var pointe := Vector2(cote * .97, 0) * r
			var d := Vector2(cote * .42, .39) * r
			symbole.courbe([pointe - d, pointe, pointe - Vector2(d.x, -d.y)], 2, vert)
		symbole.polygone(Transform2D.IDENTITY.scaled(Vector2.ONE * (r * .68)) * SpecializationFX._star,
				SpecializationFX._triangles, SpecializationFX.LIGHT)
		_symboles.append(symbole)

func _ready() -> void:
	var degrades := Gradient.new()
	degrades.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	lueur.gradient = degrades
	lueur.fill = GradientTexture2D.FILL_RADIAL
	lueur.fill_from = Vector2(0.5, 0.5)
	lueur.fill_to = Vector2(0.5, 0.0)
	lueur.width = 192
	lueur.height = 192
	givre = Givre.new()
	givre.installer($"../Portee", lueur)
	add_child(givre)
	cometes = Comete.new()
	add_child(cometes)
	attaques = Attaques.new(self, $"../Portee")
	$"../Portee".add_child(_marquages)
	_marquages.draw.connect(_dessiner_sol)

func _dessiner_sol() -> void:
	if partie:
		Abilities.ground(_marquages, partie)
		modules.ground(_marquages, partie)

func reinitialiser(g: Simulation, style: GameSkin) -> void:
	partie = g
	skin = style
	_cible = null
	_seconde = null
	actifs.clear()
	modules.reset()
	givre.reinitialiser(g, style)
	cometes.reinitialiser(g, style, lueur)
	attaques.reinitialiser(g.board.route.y_scale)
	sortie = g.board.route.sample(g.board.route.length).origin
	g.events.built.connect(_construction)
	g.events.upgraded.connect(_amelioration)
	g.events.sold.connect(_etoiles.unbind(1))
	g.events.spawned.connect(_portail)
	g.events.killed.connect(_gain)
	g.events.leaked.connect(_perte)
	g.events.robbed.connect(_vol)
	g.events.fired.connect(_tir)
	g.events.relayed.connect(_relais)
	g.events.module_triggered.connect(_module)
	g.events.imprisoned.connect(_prison)
	g.events.exploded.connect(_choc)
	g.events.detonation.connect(_detonation)
	g.events.inverted.connect(_inversion)
	g.events.boosted.connect(_transfert)
	g.events.scored.connect(_chasse)
	queue_redraw()

func _module(tower: TowerState, id: String, point: Vector2, origin: Vector2, radius: float) -> void:
	modules.trigger(tower, id, point, origin, radius, partie)
	if id == "M055" and tower and tower.definition.id == "givre":
		givre.lancer(tower, partie.time, point, radius)

func _centre(m: MobState) -> Vector2:
	return m.position - Vector2(0, skin.creatures[m.species.id].hit_height + m.jump_height)

func _ajouter(nom: String, point: Vector2, vie: float, valeur = null) -> Dictionary:
	var effet := {"nom": nom, "p": point, "vie": vie, "valeur": valeur, "debut": partie.time}
	actifs.append(effet)
	return effet

func _construction(t: TowerState) -> void:
	# Les tours modulaires produisent leurs éclats au contact de chaque pièce.
	if skin.towers[t.definition.id].code.is_empty():
		_etoiles(t)

func _etoiles(t: TowerState) -> void:
	if t.specialization == TowerRank.FIRE_RING:
		attaques.invalider()
	_ajouter("etoiles", t.position - Vector2(0, 37), 0.58)

func _amelioration(t: TowerState) -> void:
	_etoiles(t)
	if t.specialization:
		_ajouter("specialisation", t.position, 1.05, t.specialization)

func _portail(mob: MobState) -> void:
	if mob.summoned:
		return
	_ajouter("portail", mob.position - Vector2(2, 15), 0.35)

func _gain(mob: MobState) -> void:
	_ajouter("nuage", _centre(mob), 0.38)
	if mob.loot + mob.stolen > 0:
		_ajouter("gain", mob.position - Vector2(10, 62), 0.71, mob.loot + mob.stolen)

func _vol(mob: MobState) -> void:
	if mob.stolen > 0:
		_ajouter("vol", sortie - Vector2(10, 54), 0.84, mob.stolen)

func _perte(mob: MobState) -> void:
	_ajouter("perte", sortie - Vector2(10, 54), 0.84, mob.species.hurt)

func _prison(t: TowerState, cible: MobState) -> void:
	var direction := partie.board.route.ground_delta(t.position, cible.position)
	var style := skin.towers[t.definition.id]
	var source := t.position + style.shot_origin(t.level, direction)
	_ajouter("gel", source, .38, _centre(cible))

func _relais(t: TowerState, origine: MobState, cible: MobState, rail: TowerState.RailShot) -> void:
	_tir(t, cible, origine, rail)

func _tir(t: TowerState, cible: MobState, origine: MobState = null, rail: TowerState.RailShot = null) -> void:
	var id := t.definition.id
	var style := skin.towers[id]
	if style.effect == "frost":
		if t.specialization != TowerRank.BLIZZARD:
			givre.lancer(t, partie.time)
		return
	if style.effect not in ["laser", "pulse"]:
		return
	# Photographier la pose avant les dégâts, les changements de cible et la vente.
	var zone := t.affects_all_in_range
	var duree: float = Attaques.DUREES.get(id, 0.45)
	var visee := partie.board.route.ground_delta(origine.position, cible.position) if origine else t.shot_aim
	var depart := _centre(origine) if origine else t.position + style.shot_origin(t.level, visee)
	# Seul le motif du tir change. La bouche du canon et la portée restent celles de la tour.
	var tir := _ajouter("impulsion" if zone else "rayon", depart, duree, _centre(cible))
	tir.id = id
	tir.ultime = not t.specialization.is_empty() and id not in ["luciole", "sniper"] \
		and t.specialization not in [TowerRank.IMPALE, TowerRank.MAGNET]
	tir.centre = origine.position if origine else t.position
	tir.recul = Vector2.ZERO if origine else style.recoil_vector(style.direction(visee), t.level)
	tir.force = 1.0 + 0.065 * t.level
	tir.phase = fposmod(t.slot * 0.618 + partie.time * 0.723 + cible.id * 0.41, 1.0)
	tir.rayon = t.normal_radius
	tir.specialisation = t.specialization
	tir.rouge = t.teamwork_active(cible, partie.time)
	if t.second_target and not origine:
		tir.seconde = _centre(t.second_target)
	if t.specialization == TowerRank.HEADHUNTER:
		tir.socle = t.slot
	elif t.specialization == TowerRank.IMPALE:
		tir.point_obus = (cible.leader if cible.twin else cible).position
	if id == "railgun":
		if not origine:
			rail = t.rail
		if rail:
			var trace := rail.points.duplicate()
			# Le faisceau passe à hauteur des créatures. Les deux murs
			# horizontaux gardent leur position exacte à l'écran.
			var hauteur := minf(46, cible.position.y - tir.valeur.y)
			var murs := partie.board.bounds
			for i in trace.size():
				if not is_equal_approx(trace[i].y, murs.end.y):
					trace[i].y = maxf(murs.position.y, trace[i].y - hauteur)
			tir.trace = trace
		else:
			var reste := maxf(0.0, t.radius - visee.length())
			tir.fin = tir.valeur + visee.normalized() * reste * Vector2(1, partie.board.route.y_scale)
	if zone:
		tir.cibles = PackedVector2Array([tir.valeur])
		for m in partie.mobs:
			if tir.cibles.size() >= 6:
				break
			if m != cible and m.targetable and partie.board.route.distance(m.position, t.position) <= t.radius:
				tir.cibles.append(_centre(m))

func _choc(projectile: Projectile) -> void:
	cometes.exploser(projectile, partie.time)

## Le combat résout chaque tir juste après « fired », avant le départ du suivant.
## Une élimination différée ne doit pas recolorer un ancien rayon encore visible.
func _rayon_en_cours(choix: String) -> Dictionary:
	for i in range(actifs.size() - 1, -1, -1):
		var fx: Dictionary = actifs[i]
		if fx.debut != partie.time:
			break
		if fx.nom == "rayon":
			return fx if fx.specialisation == choix else {}
	return {}

func _detonation(choix: String, point: Vector2, rayon: float) -> void:
	if choix == TowerRank.IMPALE:
		var tir := _rayon_en_cours(choix)
		if tir and tir.point_obus == point:
			tir.ultime = true
	var fx := _ajouter("detonation", point, .58, choix)
	fx.rayon = rayon

func _transfert(source: TowerState, allie: TowerState) -> void:
	_ajouter("transfert", source.position - Vector2(0, 76), .73, allie.position - Vector2(0, 82))

func _inversion(mob: MobState, montant: int) -> void:
	# Rassembler les dix petits soins par seconde en nombres lisibles.
	for fx in actifs:
		if fx.nom == "inversion" and fx.id == mob.id and partie.time - fx.debut < .38:
			fx.valeur += montant
			return
	var effet := _ajouter("inversion", _centre(mob), .68, montant)
	effet.id = mob.id

func _chasse(tour: TowerState) -> void:
	var tir := _rayon_en_cours(TowerRank.HEADHUNTER)
	if tir and tir.socle == tour.slot:
		tir.rouge = true
	_ajouter("chasse", tour.position - Vector2(0, 118), .82, tour.kills * TowerRank.KILL_PERCENT)

func _bonus(p: Vector2, texte: String, couleur: Color) -> void:
	var origine := p + Vector2(-60, 9)
	draw_string_outline(skin.font, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 120, 27, 8, Color("072142", couleur.a))
	draw_string(skin.font, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 120, 27, couleur)

func _lien(depart: Vector2, fin: Vector2, f: float, alpha: float) -> void:
	var vert := SpecializationFX.POWER
	var arc := PackedVector2Array()
	var pointe := minf(1, f * 2.5)
	for i in 25:
		var x := pointe * i / 24
		arc.append(depart.lerp(fin, x) + Vector2.UP * sin(x * PI) * 55)
	draw_polyline(arc, Color("049b88", alpha * .56), 13, true)
	draw_polyline(arc, Color(vert, alpha), 3.5, true)
	for j in 3:
		var p := arc[24 - j * 6]
		_transfert_fx.halo(p, 31, Color(vert, .73 * alpha))
		_symboles[j].placer(_transfert_fx, Transform2D(0, p), alpha)
	_transfert_fx.dessiner(self)
	if f > .28:
		_bonus(fin - Vector2(0, 36 + 48 * f), "+%d %%" % TowerRank.TRANSFER_PERCENT, Color(vert, alpha))

func actualiser(cible: MobState = null, seconde: MobState = null) -> void:
	_cible = cible
	_seconde = seconde
	modules.update(partie)
	givre.actualiser(partie, actifs)
	cometes.actualiser(partie)
	for i in range(actifs.size() - 1, -1, -1):
		if partie.time - actifs[i].debut >= actifs[i].vie:
			actifs.remove_at(i)
	attaques.actualiser(partie, skin, actifs, cometes, givre)
	_marquages.queue_redraw()
	queue_redraw()

func _image(tex: Texture2D, p: Vector2, w: float, alpha: float = 1.0) -> void:
	var taille := tex.get_size() * w / tex.get_width()
	draw_texture_rect(tex, Rect2(p - taille * 0.5, taille), false, Color(1, 1, 1, alpha))

func _halo(p: Vector2, r: float, teinte: Color) -> void:
	draw_texture_rect(lueur, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2.0), false, teinte)

func _draw() -> void:
	if not partie:
		return
	var t: float = partie.time
	for tour in partie.towers:
		if not tour or tour.boosted_until <= t:
			continue
		var p := tour.position
		var vert := SpecializationFX.POWER
		draw_set_transform(p, 0, Vector2(1, .37))
		draw_arc(Vector2.ZERO, 73, 0, TAU, 48, Color(vert, .8), 4, true)
		draw_set_transform(Vector2.ZERO)
		for cote: int in [-1, 1]:
			for j in 2:
				var phase := fposmod(t * 1.4 + j * .5, 1)
				var sommet := p + Vector2(67 * cote, -11 - 64 * phase)
				_chevron.placer(_bonus_fx, Transform2D(0, sommet), sin(PI * phase))
		_bonus_fx.dessiner(self)
	# Les reflets de la serre fixe sont déjà peints sur sa coupole.
	if eclairer_serre:
		_halo(sortie, 81, Color("ffe898", 0.44 + 0.19 * sin(t * 2)))
		_halo(sortie + Vector2(80, -113), 58, Color("fffa8a", 0.26 + 0.20 * sin(t * 1.65)))
	for fx in actifs:
		var f := clampf((t - fx.debut) / fx.vie, 0.0, 1.0)
		var u := 1.0 - f
		var p: Vector2 = fx.p
		var alpha := minf(1.0, u * 1.6)
		match fx.nom:
			"detonation":
				Abilities.blast(self, fx.valeur, p, fx.rayon, f)
			"transfert":
				_lien(p, fx.valeur, f, alpha)
			"chasse":
				var affiche := p - Vector2(0, 45 * sqrt(f))
				SpecializationFX.emblem(self, TowerRank.HEADHUNTER, affiche - Vector2(62, 0), 19, alpha)
				_bonus(affiche, "+%d %%" % fx.valeur, Color(SpecializationFX.HUNT, alpha))
			"inversion":
				var encre := SpecializationFX.REVERSE
				var centre := p - Vector2(0, 58 + 76 * f)
				_halo(p, 75, Color(encre, u * .78))
				for i in 6:
					var pos := p + Vector2.from_angle(i * PI / 3 + f) * (79 - 44 * sqrt(f))
					_inversion_fx.segment(pos - Vector2(7, 0), pos + Vector2(7, 0), 4, Color(encre, u))
					_inversion_fx.segment(pos - Vector2(0, 7), pos + Vector2(0, 7), 4, Color(encre, u))
				_inversion_fx.dessiner(self)
				SpecializationFX.emblem(self, TowerRank.INVERSION, centre - Vector2(47, 0), 17, alpha)
				_bonus(centre, "−%d" % fx.valeur, Color(encre, alpha))
			"specialisation":
				var encre := SpecializationFX.tint(fx.valeur)
				var signe := p - Vector2(0, 83 + 74 * (1 - pow(u, 4)))
				_halo(signe, 76, Color(encre, 0.68 * alpha))
				draw_circle(signe, 32, Color("072550", 0.9 * alpha), true, -1, true)
				draw_arc(signe, 32, 0, TAU, 48, Color(encre, alpha), 3, true)
				SpecializationFX.emblem(self, fx.valeur, signe, 23, alpha)
				draw_set_transform(p, 0, Vector2(1, 0.42))
				draw_arc(Vector2.ZERO, 51 + 113 * sqrt(f), 0, TAU, 64, Color(encre, u * u), 8 * u, true)
				draw_set_transform(Vector2.ZERO)
			"portail":
				_halo(p, 102, Color("ffd3b5", u * 0.72))
			"gain", "perte", "vol":
				var gain: bool = fx.nom == "gain"
				if not gain:
					_halo(sortie, 280, Color("fe6c69", u * 0.65))
				var texte := ("+" if gain else "−") + str(fx.valeur)
				var origine := p + Vector2(-42, 8 - 47 * f)
				draw_string_outline(skin.font, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 84, 26, 6, Color("301839", alpha))
				var couleur := Color("ffdf72", alpha) if gain else Color("ffb1b1", alpha)
				draw_string(skin.font, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 84, 26, couleur)
				if fx.nom != "perte":
					GoldCoin.draw(self, origine + Vector2(80, -8), 23, alpha)
				else:
					_image(skin.images.coeur, origine + Vector2(80, -8), 23, alpha)
			"nuage":
				_image(skin.images.poussiere, p, 24 + f * 62, alpha)
			"etoiles":
				for i in 10:
					var delta := Vector2.from_angle(i * TAU / 10.0) * Vector2(40 + f * 42, 30 + f * 32)
					_image(skin.images.etoile, p + delta - Vector2(0, 41 * f), 18 * u + 6, alpha)
	Abilities.draw_active(self, partie)
	modules.draw(self, partie)
	if _cible and _cible.hp > 0 and partie.state == "wave":
		_reticule(_cible)
	if _seconde and _seconde.hp > 0 and partie.state == "wave":
		_reticule(_seconde, SpecializationFX.MINT)

func _reticule(mob: MobState, encre := Color("ffe348")) -> void:
	# Les quatre coins laissent visibles le sprite et sa barre de vie.
	var centre := _centre(mob)
	var rayon := skin.creatures[mob.species.id].width * 0.60
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		draw_arc(centre, rayon, angle - 0.39, angle + 0.39, 14, Color("051b42"), 8.0, true)
		draw_arc(centre, rayon, angle - 0.36, angle + 0.36, 14, encre, 4.0, true)

