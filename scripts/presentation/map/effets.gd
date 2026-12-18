extends Node2D
## Chaque effet conserve son point d’apparition, même si sa source disparaît.
const Comete := preload("res://scripts/presentation/map/comete.gd")
const Givre := preload("res://scripts/presentation/map/givre.gd")
var cometes: Comete
var givre: Givre
var partie: Simulation
var skin: GameSkin
var actifs: Array = []
var entree := Vector2.ZERO
var sortie := Vector2.ZERO
var lueur := GradientTexture2D.new()
var _cible: MobState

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

func reinitialiser(g: Simulation, style: GameSkin) -> void:
	partie = g
	skin = style
	_cible = null
	actifs.clear()
	givre.reinitialiser(g, style)
	cometes.reinitialiser(g, style, lueur)
	entree = g.board.route.sample(0).origin
	sortie = g.board.route.sample(g.board.route.length).origin
	g.events.built.connect(_etoiles)
	g.events.upgraded.connect(_etoiles)
	g.events.sold.connect(_etoiles.unbind(1))
	g.events.spawned.connect(_portail)
	g.events.killed.connect(_gain)
	g.events.leaked.connect(_perte)
	g.events.robbed.connect(_vol)
	g.events.fired.connect(_tir)
	g.events.exploded.connect(_choc)
	queue_redraw()

func _centre(m: MobState) -> Vector2:
	return m.position - Vector2(0, skin.creatures[m.species.id].hit_height + m.jump_height)

func _origine(t: TowerState, aim: Vector2) -> Vector2:
	var style := skin.towers[t.definition.id]
	return t.position + style.shot_origin(t.level, aim)

func _ajouter(nom: String, point: Vector2, vie: float, valeur = null) -> Dictionary:
	var effet := {"nom": nom, "p": point, "vie": vie, "valeur": valeur, "debut": partie.time}
	actifs.append(effet)
	return effet

func _etoiles(t: TowerState) -> void:
	_ajouter("etoiles", t.position - Vector2(0, 37), 0.58)

func _portail(mob: MobState) -> void:
	if mob.summoned:
		return
	_ajouter("portail", entree - Vector2(2, 15), 0.35)

func _gain(mob: MobState) -> void:
	_ajouter("nuage", _centre(mob), 0.38)
	if mob.loot + mob.stolen > 0:
		_ajouter("gain", mob.position - Vector2(10, 62), 0.71, mob.loot + mob.stolen)

func _vol(mob: MobState) -> void:
	if mob.stolen > 0:
		_ajouter("vol", sortie - Vector2(10, 54), 0.84, mob.stolen)

func _perte(mob: MobState) -> void:
	_ajouter("perte", sortie - Vector2(10, 54), 0.84, mob.species.hurt)

func _tir(t: TowerState, cible: MobState) -> void:
	var style := skin.towers[t.definition.id]
	match style.effect:
		"laser":
			var rayon := _ajouter("rayon", _origine(t, t.shot_aim), 0.145, _centre(cible))
			rayon.recul = style.recoil_vector(style.direction(t.shot_aim))
		"frost":
			givre.lancer(t, partie.time)

func _choc(projectile: Projectile) -> void:
	if skin.towers[projectile.source.definition.id].effect == "comet":
		cometes.exploser(projectile, partie.time)
	else:
		_ajouter("choc", projectile.position, 0.32, projectile.radius)

func actualiser(cible: MobState = null) -> void:
	_cible = cible
	givre.actualiser(partie.time)
	cometes.actualiser(partie)
	for i in range(actifs.size() - 1, -1, -1):
		if partie.time - actifs[i].debut >= actifs[i].vie:
			actifs.remove_at(i)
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
	_halo(sortie, 81, Color("ffe898", 0.44 + 0.19 * sin(t * 2)))
	_halo(sortie + Vector2(80, -113), 58, Color("fffa8a", 0.26 + 0.20 * sin(t * 1.65)))
	for boule in partie.projectiles:
		if skin.towers[boule.source.definition.id].effect == "comet":
			continue
		var start: Vector2 = _origine(boule.source, boule.aim)
		var cible := boule.position - Vector2(0, skin.creatures[boule.target.species.id].projectile_height)
		var progression: float = boule.elapsed / boule.duration
		var point := start.lerp(cible, progression) - Vector2(0, sin(progression * PI) * 46)
		var direction := cible - start - Vector2(0, cos(progression * PI) * 145)
		draw_set_transform(point, direction.angle())
		_image(skin.images.projectile, Vector2(-13, 0), 61)
		draw_set_transform(Vector2.ZERO)
	for fx in actifs:
		var f := clampf((t - fx.debut) / fx.vie, 0.0, 1.0)
		var u := 1.0 - f
		var p: Vector2 = fx.p
		var alpha := minf(1.0, u * 1.6)
		match fx.nom:
			"rayon":
				p += fx.recul * maxf(0.0, TowerSkin.FLASH_TIME - (t - fx.debut))
				draw_line(p, fx.valeur, Color("94ff8a", alpha * 0.30), 19, true)
				draw_line(p, fx.valeur, Color("b3ff8e", alpha), 9, true)
				draw_line(p, fx.valeur, Color("f9ffdc", alpha), 4.5, true)
				_image(skin.images.impact, fx.valeur, 54 - f * 22, alpha)
			"choc":
				var rayon: float = maxf(0.2, fx.valeur * (1.0 - u * u))
				var teinte := Color("ffe887")
				draw_set_transform(p, 0, Vector2(1.0, partie.board.route.y_scale))
				draw_circle(Vector2.ZERO, rayon, Color(teinte, 0.24 * alpha))
				draw_arc(Vector2.ZERO, rayon, 0, TAU, 88, Color(teinte, alpha), 5 * u + 1, true)
				draw_set_transform(Vector2.ZERO)
				for i in 9:
					var v := Vector2.from_angle(i * TAU / 9.0) * rayon
					v.y *= partie.board.route.y_scale
					_image(skin.images.etoile, p + v, 18 * u + 6, alpha)
				_halo(p - Vector2(0, 25), 100, Color("ffec92", alpha))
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
	if _cible and _cible.hp > 0 and partie.state == "wave":
		_reticule(_cible)

func _reticule(mob: MobState) -> void:
	# Les quatre coins laissent visibles le sprite et sa barre de vie.
	var centre := _centre(mob)
	var rayon := skin.creatures[mob.species.id].width * 0.60
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		draw_arc(centre, rayon, angle - 0.39, angle + 0.39, 14, Color("051b42"), 8.0, true)
		draw_arc(centre, rayon, angle - 0.36, angle + 0.36, 14, Color("ffe348"), 4.0, true)

