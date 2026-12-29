extends SceneTree
## Les lots gardent l'ordre des calques et les badges suivent les constructions.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Modules := preload("res://scripts/presentation/vfx/module_fx.gd")
const Obus := preload("res://scripts/presentation/vfx/projectile_fx.gd")
const Comete := preload("res://scripts/presentation/map/comete.gd")
const JARDIN := preload("res://content/levels/jardin.tres")
var erreurs := 0

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	_geometrie()
	_arcs()
	_trajectoire()
	_fumee()
	_badges()
	quit(int(erreurs > 0))

func _geometrie() -> void:
	var parent := Node2D.new()
	var lot := Plans.Lot.new(parent, Plans.PARTICULE)
	lot.intensite = .5
	for motif in range(Plans.TIR_ROUGE, Plans.Lot.FIL + 1):
		lot.quad(Vector2.ZERO, Vector2(3, 5), Color.WHITE, 0, motif)
		var x := 2 * motif
		var uv := PackedVector2Array([Vector2(x, 0), Vector2(x + 1, 0), Vector2(x + 1, 1), Vector2(x, 1)])
		_verifier(lot._uv.slice(-4) == uv, "Coordonnées du motif %d" % motif)
		_verifier(lot._couleurs[-1].a == .5, "Intensité du motif %d" % motif)
	var chemin := PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(2, 0)])
	lot.ruban(chemin, 4, Color.WHITE, .25)
	_verifier(lot._points[-7] == lot._points[-4] and lot._points[-6] == lot._points[-1],
			"Jonction entre deux tronçons")
	_verifier(lot._couleurs[-7].a == .375 and lot._couleurs[-2].a == .25, "Dégradé du ruban")
	var separes := Plans.Lot.new(parent, Plans.PARTICULE)
	separes.intensite = lot.intensite
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(2, 3), Vector2(4, 3), Vector2(4, -1)])
	for ligne: PackedVector2Array in [courbe, chemin, courbe.slice(0, 1), courbe]:
		lot.vider()
		separes.vider()
		lot.ruban(ligne, 7, Color.SKY_BLUE, .23, 3, Color.WHITE)
		separes.ruban(ligne, 7, Color.SKY_BLUE, .23)
		separes.ruban(ligne, 3, Color.WHITE, .23)
		_verifier(lot._points == separes._points and lot._uv == separes._uv and lot._couleurs == separes._couleurs,
				"Deux épaisseurs, mêmes sommets et même ordre des couleurs")
	lot.vider()
	lot.quad(Vector2.ZERO, Vector2.ONE, Color.TRANSPARENT)
	_verifier(lot._points.is_empty() and lot._uv.is_empty() and lot._couleurs.is_empty(), "Extinction du dernier effet")
	parent.free()

func _trajectoire() -> void:
	var ville := CityState.new(Luma.campaign())
	var tour := TowerState.new(0, Vector2.ZERO, JARDIN.tower("comete"), ville)
	tour.level = 2
	tour.specialization = tour.rank.specializations[0]
	tour.last_shot = 0
	tour.aim = Vector2(360, -80)
	var cible := MobState.new(1, preload("res://content/species/pom.tres"), 10, 0, Vector2(360, -50))
	var tir := Projectile.new(tour, cible, 1.0)
	var vol := Comete.Vol.new(tir, preload("res://content/styles/orbital.tres"), .64)
	tir.advance(.25)
	vol.suivre(tir)
	var debut := vol.vitesses.duplicate()
	cible.position += Vector2(-210, 170)
	tir.advance(.75)
	vol.suivre(tir)
	vol.suivre(tir)
	_verifier(not debut.is_empty() and debut == vol.vitesses.slice(0, debut.size()),
			"Le virage ne déplace pas les braises déjà émises")
	_verifier(vol.vitesses.size() == vol.points.size() - 1 and vol.grains.size() == vol.vitesses.size(),
			"Une vitesse et une taille par tronçon, sans doublon à temps égal")
	for i in range(1, vol.points.size()):
		var axe := vol.points[i - 1].direction_to(vol.points[i])
		var cote := axe.orthogonal() * (-1.0 if i % 2 else 1.0)
		var grain := fposmod(i * .618 + vol.variation, 1.0)
		var v := cote * (20.0 + 44.0 * grain) - axe * (9.0 + 17.0 * sin(i * 1.73))
		_verifier(vol.vitesses[i - 1] == v and vol.grains[i - 1] == .53 + .55 * grain,
				"Départ de la braise %d" % i)

func _badges() -> void:
	var route := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(1600, 0)]), .8)
	var plateau := BoardLayout.new(route)
	plateau.add_slot(Vector2(200, 0))
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(2000)
	s.start(JARDIN, plateau)
	var jeu := s.game
	var fx := Modules.new()
	_verifier(jeu.build(0, "luciole"), "Construction")
	var t := jeu.towers[0]
	t.custom_modules = PackedStringArray(["", "M005"])
	s.launch()
	jeu.time = 4
	fx.update(jeu)
	_verifier(fx._lit.size() == 1 and fx._lit.has(1), "Premier emplacement vide, second allumé")
	t.counters.reserve_at = 10
	fx.update(jeu)
	jeu.time += .18
	fx.update(jeu)
	_verifier(fx._lit.has(1) and fx._lit[1].fill == 0, "Extinction progressive")
	jeu.time += .02
	fx.update(jeu)
	_verifier(fx._lit.is_empty(), "Fin de l'extinction")
	jeu.time = 11
	fx.update(jeu)
	_verifier(fx._lit.has(1), "Nouvelle réserve")
	_verifier(jeu._shop.sell(0, true) and jeu.build(0, "luciole"), "Remplacement sur le même socle")
	fx.update(jeu)
	_verifier(jeu.towers[0].build_id != t.build_id and fx._lit.is_empty(), "Aucun badge hérité")

func _arcs() -> void:
	var parent := Node2D.new()
	var lot := Plans.Lot.new(parent, Plans.PARTICULE)
	var temoin := Plans.Lot.new(parent, Plans.PARTICULE)
	var centres := PackedVector2Array()
	var axes := PackedVector2Array()
	var normales := PackedVector2Array()
	for i in 12:
		var a := Vector2(30 * i, i % 2 * 13)
		var b := Vector2(30 * (i + 1), (i + 1) % 2 * 13)
		var axe := Vector2.from_angle(a.angle_to_point(b))
		centres.append((a + b) * .5)
		axes.append(axe * (a.distance_to(b) * .5))
		normales.append(-axe.orthogonal())
	for epaisseur: float in [10, 4.1]:
		for alpha: float in [1.0, .53, 0]:
			temoin.vider()
			lot.vider()
			temoin.intensite = alpha
			lot.intensite = alpha
			lot.filaments(centres, axes, normales, epaisseur, Color.CYAN)
			for i in 12:
				temoin.segment(Vector2(30 * i, i % 2 * 13), Vector2(30 * (i + 1), (i + 1) % 2 * 13),
						epaisseur, Color.CYAN, Plans.Lot.FIL)
			_verifier(temoin._points == lot._points and temoin._couleurs == lot._couleurs and temoin._uv == lot._uv,
					"Les deux épaisseurs de l’éclair conservent leurs sommets et leur intensité")
	parent.free()

func _fumee() -> void:
	var parent := Node2D.new()
	var lot := Plans.new(parent, parent)
	var temoin := Plans.new(parent, parent)
	var tour := TowerState.new(1, Vector2.ZERO, JARDIN.tower("artillerie"), CityState.new(Luma.campaign()))
	tour.level = 2
	tour.specialization = tour.rank.specializations[0]
	tour.last_shot = 0
	tour.aim = Vector2(420, -90)
	var cible := MobState.new(1, preload("res://content/species/pom.tres"), 10, 0, Vector2(420, -50))
	var tir := Projectile.new(tour, cible, 1.0)
	var vol := Comete.Vol.new(tir, preload("res://content/styles/orbital.tres"), .64)
	for dt: float in [0, .01, .25, .16, .58]:
		cible.position += Vector2(-14, 33)
		tir.advance(dt)
		vol.suivre(tir)
		lot.vider()
		temoin.vider()
		Obus._sillage(lot, vol, 0)
		Obus._dissipation(temoin, vol, 0)
		for plans in [[lot.fond, temoin.fond], [lot.grains, temoin.grains]]:
			var a: Plans.Lot = plans[0]
			var b: Plans.Lot = plans[1]
			_verifier(a._uv == b._uv and a._couleurs == b._couleurs and a._points.size() == b._points.size(),
					"Couleurs et ordre de la fumée à %s s" % vol.age)
			for i in mini(a._points.size(), b._points.size()):
				_verifier(a._points[i].distance_to(b._points[i]) < .001, "Sillage après virage")
	lot.vider()
	Obus._sillage(lot, vol, Obus.SILLAGE)
	_verifier(lot.fond._points.is_empty() and lot.grains._points.is_empty(), "Fin de la fumée après impact")
	parent.free()
