extends SceneTree
## Vérifie les rangs, l'animation d'harmonie et les accents derrière la tour.
const FX := preload("res://scripts/presentation/vfx/specialization.gd")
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
	carte.free()

func _dessins() -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i(256, 160)
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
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
	vue.free()

func _tester() -> void:
	_rangs()
	if DisplayServer.get_name() != "headless":
		await _dessins()
		print("Auras • 18 motifs à trois instants")
	print("Rangs et harmonie • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
