extends SceneTree
## Contrôler les silhouettes et les horloges, même sans affichage.

const Formes := preload("res://scripts/presentation/vfx/formes.gd")
const Brise := preload("res://scripts/presentation/map/brise.gd")
const ATLAS := preload("res://assets/particules.png")
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _planche() -> void:
	_verifier(ATLAS.get_size() == Vector2.ONE * Formes.COTE, "Taille de la planche")
	var atlas := Image.new()
	if atlas.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/particules.png")) != OK:
		_verifier(false, "Lecture de la planche")
		return
	for i in Formes.regions.size():
		if i >= Formes.RAYONS.size() and i < Formes.BULLE:
			continue
		var cadre: Rect2 = Formes.regions[i]
		var morceau := Rect2i(cadre.position * Formes.COTE, cadre.size * Formes.COTE)
		var pixels := atlas.get_region(morceau).get_used_rect()
		_verifier(pixels.has_area(), "Motif %d vide" % i)
		if i < Formes.LUEUR:
			_verifier(Rect2i(Vector2i.ZERO, morceau.size).grow(-1).encloses(pixels), "Frange coupée sur le motif %d" % i)

func _tester() -> void:
	_planche()
	var vue := SubViewport.new()
	vue.size = Vector2i(1920, 1080)
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var niveau = load("res://scenes/niveau_29.tscn").instantiate()
	niveau.preferences = false
	niveau.session.sound = false
	niveau.session.profile.prologue = "complete"
	niveau.session.skip_story = true
	vue.add_child(niveau)
	niveau.set_process(false)
	var graphique := DisplayServer.get_name() != "headless"
	var carte: MapView = niveau.carte
	var portail = carte._portails[0]
	portail.reinitialiser(true)
	for i in 480:
		portail.actualiser(GameSession.STEP, false, true)
	_verifier(is_zero_approx(sin(portail._phase)) and is_zero_approx(portail._repos), "Cycle de huit secondes et extinction")
	var phase: float = portail._phase
	portail.actualiser(0, true, true)
	_verifier(portail._phase == phase and is_zero_approx(portail._repos), "Portail figé")
	var decor := carte.get_node("Decor")
	decor.get_node("Brise").free()
	for ambiance in 6:
		var b := Brise.new()
		b.ambiance = ambiance
		decor.add_child(b)
		niveau.session.advance(GameSession.STEP)
		b._process(GameSession.STEP)
		_verifier(b.temps == niveau.session.game.time and b.origines.size() == b.quantite, "Horloge de Brise %d" % ambiance)
		if graphique:
			await process_frame
			RenderingServer.force_draw(false)
			var motifs := 1 if ambiance in [1, 3] else 2
			_verifier(b._plan._indices.size() == 6 * b.quantite * motifs, "Particules de Brise %d" % ambiance)
			_verifier(portail._plan._indices.size() == 6 * (2 + 2 * (2 + 11 + 17)), "Les 30 étincelles et leurs halos")
		b.free()
	niveau.free()
	print("Particules • 6 ambiances • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
