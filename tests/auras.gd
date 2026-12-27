extends SceneTree
## Vérifie les rangs, l'animation d'harmonie et les accents derrière la tour.
const FX := preload("res://scripts/presentation/vfx/specialization.gd")
const Soin := preload("res://scripts/presentation/vfx/soin.gd")
const TOUR := preload("res://scenes/tour.tscn")
const CARTE := preload("res://scenes/jardin.tscn")
const JARDIN := preload("res://content/levels/jardin.tres")
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _rangs() -> void:
	var carte: MapView = CARTE.instantiate()
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	var t := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), ville)
	var acteur = TOUR.instantiate()
	carte.add_child(acteur)
	for variante in ["luciole_A", "luciole_D"]:
		acteur.configure(carte.skin.tower_variant(variante), 0, carte.skin.images.etoile)
		for niveau in [4, 0, 1, 2, 3, 4]:
			t.level = niveau
			acteur.actualiser(t, .5, false, 3)
			_verifier(acteur.rang.visible == (niveau > 0), "Visibilité du rang %d" % niveau)
			if niveau > 0:
				_verifier(acteur.rang.get_child_count() >= niveau + 1, "Nombre d'étoiles")
				for i in acteur.rang.get_child_count():
					var etoile: Sprite2D = acteur.rang.get_child(i)
					_verifier(etoile.visible == (i <= niveau), "Étoile de rang %d" % i)
					_verifier(etoile.position.x == (i - niveau * .5) * 20, "Centrage du rang %d" % niveau)
			var harmonie: Node2D = acteur._harmonie.get_child(0)
			var avant := harmonie.position
			acteur.actualiser(t, 1., true, 3)
			_verifier(avant != harmonie.position, "L'harmonie doit avancer à rang constant")
			avant = harmonie.position
			acteur.actualiser(t, 1., true, 3)
			_verifier(avant == harmonie.position, "Harmonie figée en pause")
		# La visée et le premier tir peuvent changer entre deux pas de jeu.
		t.aim = Vector2.RIGHT
		t.last_shot = -INF
		acteur.actualiser(t, 1., false, 3)
		var droite: int = acteur._vue
		t.aim = Vector2.LEFT
		acteur.actualiser(t, 1., true, 3)
		_verifier(acteur._vue != droite and acteur.modulate.a < 1., "Nouvelle visée et masque à temps égal")
		t.shot_aim = Vector2.RIGHT
		t.last_shot = 1.
		acteur.actualiser(t, 1., false, 0)
		_verifier(acteur._vue == droite and acteur._eclat > 0 and not acteur._harmonie.visible
			and acteur.modulate.a == 1., "Premier tir et retrait d’Harmonie à temps égal")
	if DisplayServer.get_name() != "headless":
		t.specialization = TowerRank.BLAZE
		var dessins := [0]
		acteur.draw.connect(func(): dessins[0] += 1)
		for masque in [false, false, true, true, false]:
			var avant: int = dessins[0]
			var change: bool = avant == 0 or masque != (acteur.modulate.a < 1.)
			acteur.actualiser(t, 1., masque)
			await process_frame
			_verifier(dessins[0] == avant + int(change), "Redessiner l’aura uniquement au changement du masque")
	carte.free()

func _dessins(vue: SubViewport) -> void:
	var tour = TOUR.instantiate()
	vue.add_child(tour)
	for enfant in tour.get_children():
		enfant.hide()
	tour.position = Vector2(128, 80)
	var temoin := Node2D.new()
	vue.add_child(temoin)
	temoin.position = tour.position
	temoin.draw.connect(func(): FX.aura(temoin, tour._specialisation, tour._temps, tour._eclat))
	for choix in TowerRank.SPECIALIZATION_NAMES:
		tour._specialisation = choix
		for instant: float in [.313, 1.197, 73.]:
			tour._temps = instant
			tour._eclat = TowerSkin.FLASH_TIME if instant > 1 and choix != TowerRank.FIRE_RING else 0
			tour.modulate.a = .69 if instant == 73 else 1.
			temoin.modulate = tour.modulate
			tour.hide()
			temoin.show()
			temoin.queue_redraw()
			await process_frame
			RenderingServer.force_draw(false)
			var attendu := vue.get_texture().get_image().get_data()
			temoin.hide()
			tour.show()
			tour.queue_redraw()
			await process_frame
			RenderingServer.force_draw(false)
			var rendu := vue.get_texture().get_image().get_data()
			if choix not in FX.Auras.SIGNES or tour.modulate.a < 1:
				_verifier(attendu == rendu, "Superpositions du dessin direct • " + choix)
				continue
			_verifier(tour._aura != null and tour._aura.choix == choix, "Motif préparé • " + choix)
			# Le filtrage des traits anticrénelés peut varier légèrement au bord.
			var ecart := 0
			var intensite := 0
			for i in attendu.size():
				ecart += absi(attendu[i] - rendu[i])
				intensite += attendu[i]
			_verifier(intensite > 0 and ecart < intensite * .03, "Fidélité de l'aura • " + choix)

func _reflets(vue: SubViewport) -> void:
	var reflet := Node2D.new()
	vue.add_child(reflet)
	reflet.draw.connect(func():
		# La disparition du soin ne doit pas produire de polygone invalide.
		for age in [0., .47, .475, .479]:
			var flash := 1.0 - smoothstep(.12, .48, age)
			Soin._reflet(reflet, Vector2(32 + age * 360, 80), 6.5 * flash, flash))
	await process_frame
	RenderingServer.force_draw(false)
	if DisplayServer.get_name() != "headless":
		var image := vue.get_texture().get_image()
		_verifier(image.get_pixel(32, 80).a > .9 and image.get_pixel(203, 80).a < .01, "Éclat puis extinction du soin")
	reflet.free()

func _tester() -> void:
	await _rangs()
	var vue := SubViewport.new()
	vue.size = Vector2i(256, 160)
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	await _reflets(vue)
	if DisplayServer.get_name() != "headless":
		await _dessins(vue)
		print("Auras • 18 motifs à trois instants")
	vue.free()
	print("Rangs et harmonie • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
