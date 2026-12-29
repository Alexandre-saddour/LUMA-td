extends SceneTree
## Comparer les badges, les braises et le Cercle de feu au dessin direct.
const Effets := preload("res://scripts/presentation/map/effets.gd")
const Motif := preload("res://scripts/presentation/vfx/motif.gd")
const Soin := preload("res://scripts/presentation/vfx/soin.gd")
const Feu := preload("res://scripts/presentation/vfx/rank_five/fire.gd")
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const JARDIN := preload("res://content/levels/jardin.tres")

var erreurs := 0
var vue := SubViewport.new()
var effets := Effets.new()
var session := Luma.new_session()

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _image() -> PackedByteArray:
	await process_frame
	RenderingServer.force_draw(false)
	return vue.get_texture().get_image().get_data()

func _comparer(avant: PackedByteArray, apres: PackedByteArray, nom: String) -> void:
	var ecart := 0
	var intensite := 0
	for i in avant.size():
		ecart += absi(avant[i] - apres[i])
		intensite += avant[i]
	_verifier(intensite > 0 and ecart < intensite * .01, "Fidélité du dessin • " + nom)

func _badges(tour: TowerState) -> void:
	var fx := effets.modules
	var entree := {"start": 0.0, "fill": 1.0, "id": "M005", "index": 0}
	var dessiner := func():
		fx._badge(effets, tour, entree)
		fx._terminer_lot(effets)
	effets.draw.connect(dessiner)
	tour.position = Vector2(0, -38)
	for zoom: float in [.5, 1.25, 2.5]:
		effets.scale = Vector2.ONE * zoom
		for i in 2:
			entree.index = i
			entree.id = "M008" if i else "M005"
			fx._time = 3.17 + i
			# La jauge encore en cours force le tracé direct. Le dernier
			# milliardième de tour ne déplace aucun sommet à cette échelle.
			entree.fill = 1.0 - 1e-9
			effets.queue_redraw()
			var attendu := await _image()
			if zoom == .5 and i == 0:
				_verifier(fx._fond._indices.is_empty(), "La jauge incomplète garde le dessin direct")
			entree.fill = 1.0
			effets.queue_redraw()
			_comparer(attendu, await _image(), "%s à ×%s" % [entree.id, zoom])
			_verifier(fx._fond._indices.size() == 24 and fx._reflet._indices.size() == 12,
					"Fond et reflet regroupés")
	effets.draw.disconnect(dessiner)
	effets.scale = Vector2.ONE
	effets.queue_redraw()

func _lots(tour: TowerState) -> void:
	var fx := effets.modules
	var regrouper := [false]
	var dessiner := func():
		var entree := {"start": 0.0, "fill": 1.0, "id": "M005", "index": 0}
		for i in 5:
			tour.position = Vector2([-175, -60, -60, 55, 170][i], -38)
			entree.index = int(i == 2)
			entree.id = "M081" if i == 2 else "M005"
			entree.fill = .5 if i == 3 else 1.0
			fx._badge(effets, tour, entree)
			if regrouper[0]:
				_verifier(fx._centres.size() == [1, 2, 1, 0, 1][i], "Séparation des badges • %d" % i)
			else:
				fx._terminer_lot(effets)
		fx._terminer_lot(effets)
		_verifier(fx._centres.is_empty() and fx._icones.is_empty(), "Fin du lot avant la visée")
	effets.draw.connect(dessiner)
	effets.queue_redraw()
	var separes := await _image()
	regrouper[0] = true
	effets.queue_redraw()
	_verifier(separes == await _image(), "Superposition des deux modules et de la jauge partielle")
	effets.draw.disconnect(dessiner)
	effets.queue_redraw()

func _braises() -> void:
	var lot := effets.cometes._braises
	var groupe := [false]
	var dessiner := func():
		for i in 6:
			var p := Vector2(-85 + 34 * i, 0)
			var r := .15 + .29 * i
			var queue := Vector2(17, -8) if i % 2 else Vector2.ONE
			if groupe[0]:
				lot.ajouter(p, queue, r, .73, i % 3 == 2)
				continue
			effets._halo(p, 14 * r, Color("ff540b", .73 * .85))
			var rayon := 4.3 * r
			if queue.length_squared() > rayon * rayon:
				var cote := queue.orthogonal().normalized() * rayon
				effets.draw_colored_polygon(PackedVector2Array([p - queue, p + cote, p - cote]), Color("ff6921", .73))
			effets.draw_circle(p, rayon, Color("ff9c15", .73), true, -1, true)
			if i % 3 == 2:
				var pose := Transform2D(0, Vector2.ONE * (12.5 * r), 0, p)
				effets.draw_colored_polygon(pose * PackedVector2Array(Effets.Comete.Braises.PICS), Color("fffce0", .73))
			else:
				effets.draw_circle(p, 3.2 * r, Color("fffac8", .73), true, -1, true)
		lot.dessiner(effets)
	effets.draw.connect(dessiner)
	for zoom: float in [.5, 1.25, 2.5]:
		effets.scale = Vector2.ONE * zoom
		groupe[0] = false
		effets.queue_redraw()
		var direct := await _image()
		groupe[0] = true
		effets.queue_redraw()
		_comparer(direct, await _image(), "Braises à ×%s" % zoom)
		_verifier(lot._points.is_empty() and lot._couleurs.is_empty(), "Aucun reste du sillage")
	effets.draw.disconnect(dessiner)
	effets.scale = Vector2.ONE
	effets.queue_redraw()

func _temoin(plan: Plans, tour: TowerState, temps: float) -> void:
	var phase := fposmod(tour.slot * .618, 1)
	var t := temps + phase * 8
	var taille := plan.terrain * tour.radius
	plan.feu.quad(tour.position, taille / .91, Color(fposmod(t / 8, 1), phase, 0, .88), 0, 1)
	for i in 56:
		var s := fposmod(phase + .618 * i, 1)
		var a := TAU * (i / 56.0 + phase) + .17 * t
		var point := tour.position + taille * Vector2.from_angle(a) * (.93 + .07 * s)
		var h := (40 + 46 * s) * (.94 + .12 * sin(a * 5 - t * 3))
		Feu._flamme(plan, point, h, t, s, .92)

func _cercles() -> void:
	var plan := effets.attaques.plan
	var jeu := session.game
	# Les deux côtés du seuil de teinte 0,63 sont représentés aux socles 0 et 4.
	for slot in [0, 4]:
		var tour := TowerState.new(slot, Vector2.ZERO, JARDIN.tower("comete"), session.city)
		tour.specialization = TowerRank.FIRE_RING
		tour.level = 2
		jeu.towers[slot] = tour
		for instant: float in [0., 1.37, 716.68, 0.]:
			jeu.time = instant
			tour.counters.ring_width = 1.2 if instant == 1.37 else 1.0
			plan.vider()
			Feu.cercles(plan, jeu)
			_verifier(plan.feu._points.size() == 57 * 4 and plan.grains._points.size() == 56 * 4,
					"Un anneau, 56 flammes et 56 braises")
			var i: int = 35 - slot
			var code := plan.grains._couleurs[4 * i].r8
			_verifier(code == (i + 56 if slot == 0 else i), "Teinte au seuil de 0,63 • socle %d" % slot)
			if DisplayServer.get_name() != "headless":
				var rendu := await _image()
				plan.vider()
				_temoin(plan, tour, instant)
				_comparer(await _image(), rendu, "Cercle du socle %d à %s s" % [slot, instant])
		jeu.towers[slot] = null
		plan.vider()
		Feu.cercles(plan, jeu)
		_verifier(plan.feu._points.is_empty() and plan.grains._points.is_empty(), "Extinction à la vente")
	effets.attaques.reinitialiser(.8)
	_verifier(plan.couronnes.is_empty(), "Libération des gabarits au changement de carte")

func _tester() -> void:
	vue.size = Vector2i(640, 480)
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var sol := Node2D.new()
	sol.name = "Portee"
	vue.add_child(sol)
	vue.add_child(effets)
	sol.position = Vector2(320, 256)
	effets.position = sol.position
	var route := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(1600, 0)]), .64)
	var plateau := BoardLayout.new(route)
	for i in 5:
		plateau.add_slot(Vector2(200 * i, 0))
	session.start(JARDIN, plateau)
	effets.attaques.reinitialiser(route.y_scale)
	if DisplayServer.get_name() != "headless":
		var tour := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), session.city)
		await _motifs()
		await _badges(tour)
		await _lots(tour)
		await _braises()
	await _cercles()
	vue.free()
	print("Badges, braises et cercles • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _motifs() -> void:
	var forme := Motif.new()
	var lot := Motif.new(true)
	var contour := PackedVector2Array([Vector2(-45, -35), Vector2(32, -40), Vector2(47, 21),
			Vector2(-42, 17), Vector2(-45, -35)])
	forme.courbe(contour, 3.5, Color.SKY_BLUE)
	var arc := Motif.new()
	arc.preparer_arc(0, TAU, 14, 2.5)
	var direct := [true]
	var etat := [1.0, 3]
	var dessiner := func():
		var a: float = etat[0]
		var n: int = etat[1]
		var couleur := Color(Color.SKY_BLUE, a)
		if direct[0]:
			effets.draw_polyline(contour, couleur, 3.5, true)
		else:
			forme.dessiner_fixe(effets, a)
		for i in n:
			var p := Vector2(-36 + 35 * i, -4)
			var r := 6.5 + 2 * i
			var axe := Vector2(9, 0)
			if direct[0]:
				effets._halo(p, 26, couleur)
				effets.draw_set_transform(p, .25)
				effets.draw_texture_rect(Soin.CROIX, Rect2(-8, -8, 16, 16), false)
				effets.draw_set_transform(Vector2.ZERO)
				effets.draw_arc(p, r, 0, TAU, 14, couleur, 2.5, true)
				effets.draw_line(p - axe, p + axe, couleur, 5, true)
				effets.draw_circle(p + axe, 2.5, couleur, true, -1, true)
			else:
				lot.halo(p, 26, couleur)
				lot.image(Soin.REGION, p, 8, Color.WHITE, .25)
				arc.arc(lot, p, r, couleur)
				lot.segment(p - axe, p + axe, 5, couleur)
				lot.disque(p + axe, 2.5, couleur)
		if not direct[0]:
			lot.dessiner(effets)
	effets.draw.connect(dessiner)
	# Réduire puis rétablir le nombre d’éléments et l’opacité du même gabarit.
	for valeurs in [[1.0, 3], [.27, 1], [.58, 2], [1.0, 3]]:
		etat.assign(valeurs)
		for zoom: float in [.6, 1., 2.5]:
			effets.scale = Vector2.ONE * zoom
			direct[0] = true
			effets.queue_redraw()
			var attendu := await _image()
			direct[0] = false
			effets.queue_redraw()
			_comparer(attendu, await _image(), "Gel, soins et bulles à ×%s" % zoom)
	effets.draw.disconnect(dessiner)
	effets.scale = Vector2.ONE
	effets.queue_redraw()
