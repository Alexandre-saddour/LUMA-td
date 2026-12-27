extends RefCounted
## Le feu au sol est relu depuis la simulation, même après vente ou chargement.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const OR := Color("ffdf58")
const FEU := Color("ff6521")

static func brasier(plan: Plans, zone: Dictionary, temps: float) -> void:
	var age: float = temps - zone.start
	var f := clampf(age / (.5 * TowerRank.BLAZE_TICKS), 0.0, 1.0)
	if f >= 1.0:
		return
	var alpha := (1.0 - smoothstep(.83, 1.0, f)) * smoothstep(0, .13, f)
	var p: Vector2 = zone.point
	var r: float = zone.radius
	var phase := fposmod(p.x * .086 + p.y * .079, 1)
	plan.feu.quad(p, plan.terrain * r / .88, Color(f, phase, 0, alpha))
	for i in 27:
		var s := fposmod(phase + .618 * i, 1)
		var a := i * 2.4 + phase
		var point := p + plan.terrain * Vector2.from_angle(a) * r * (.88 if i % 2 else .26 + .56 * s)
		_flamme(plan, point, (28 + 29 * s) * r / 140.0, f, s, alpha)

## Le contour suit la portée réelle, y compris à vide et après une reprise.
static func cercles(plan: Plans, jeu: Simulation) -> void:
	var cycles_envoyes := false
	for tour in jeu.towers:
		if not tour or tour.specialization != TowerRank.FIRE_RING:
			continue
		var rayon := tour.radius
		var cumul := 0.0
		for autre in jeu.towers:
			if autre and autre != tour and autre.specialization == TowerRank.FIRE_RING:
				var d := jeu.board.route.distance(tour.position, autre.position)
				cumul += 1.0 - smoothstep(.1, .84, d / (rayon + autre.radius))
		plan.exposition(maxf(.36, 1.0 / sqrt(1 + cumul)))
		var phase := fposmod(tour.slot * .618, 1)
		var t := jeu.time + phase * 8
		var taille := plan.terrain * rayon
		plan.feu.quad(tour.position, taille / .91, Color(fposmod(t / 8, 1), phase, 0, .88), 0, 1)
		if not cycles_envoyes:
			# Réduire les phases en double précision avant le passage au GPU.
			var cycles := Vector4(fposmod(jeu.time * .17, TAU), fposmod(jeu.time * 3, TAU),
					fposmod(jeu.time, 1), fposmod(jeu.time * 2.46, 1))
			plan.feu.material.set_shader_parameter("cycles", cycles)
			plan.grains.material.set_shader_parameter("cycles", cycles)
			cycles_envoyes = true
		var couronne: Plans.Couronne = plan.couronnes.get(tour.slot)
		if not couronne:
			couronne = Plans.Couronne.new()
			plan.couronnes[tour.slot] = couronne
		couronne.dessiner(plan.feu, plan.grains, tour.position, taille, phase)
		# Les expositions supplémentaires ont chacune leur couronne de flammes.
		var rings: Dictionary = tour.counters.get("rings", {})
		var j := 0
		for key in rings:
			var ring: Dictionary = rings[key]
			var centre: Vector2 = ring.get("point", tour.position)
			var etendue: float = ring.get("radius", rayon * (.76 - .18 * j))
			for i in 32:
				var s := fposmod(phase + .618 * i + .37 * j, 1)
				var a := TAU * (i / 32.0 + phase) - (.38 + .15 * j) * t
				var point := centre + plan.terrain * etendue * Vector2.from_angle(a) * (.95 + .05 * s)
				_flamme(plan, point, 35 + 35 * s, t, s, .84)
			j += 1
		# Des braises montent de chaque ennemi réellement exposé.
		var contacts: Dictionary = tour.counters.get("contacts", {})
		for mob in jeu.mobs:
			if not contacts.has(mob.id) or contacts[mob.id].get("last", -INF) != jeu.time:
				continue
			var pied := mob.position + Vector2.DOWN * (3 - mob.jump_height)
			for i in 3:
				var s := fposmod(phase + mob.id * .381 + i * .618, 1)
				_flamme(plan, pied + Vector2(22 * (i - 1), 0), 27 + s * 18, t, s, .95)

static func _flamme(plan: Plans, point: Vector2, h: float, f: float, s: float, alpha: float) -> void:
	var u := fposmod(s + 2.46 * f, 1.0)
	var hauteur := h * (.81 + .19 * sin(s * TAU + f * 27))
	var taille := Vector2(hauteur * .51, hauteur * .57)
	var pos := point - Vector2(0, taille.y * .68)
	plan.feu.quad(pos, taille, Color(fposmod(f, 1), s, 0, alpha), .22 * sin(f * 9 + s * TAU), 2)
	var etincelle := point + Vector2(19 * sin(s * 14 + u * 4), -h * (.67 + u))
	var encre := Color(OR if s < .63 else FEU, sin(u * PI) * alpha)
	plan.grains.quad(etincelle, Vector2(5 + 6 * s, 3), encre, -PI * .5 + .4 * cos(4 * u), Lot.PRISME)
