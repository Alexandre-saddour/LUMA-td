extends SceneTree
## Les petits portraits et les icônes de l'usine sont calculés hors jeu.
## L'agrandissement et la comparaison utilisent toujours le dessin complet.
const Generator := preload("res://atelier_luma/vignettes.gd")
const LEVEL := preload("res://scenes/niveau_01.tscn")
const PLANET := "res://assets/recherche/hud/planet-icone.svg"

var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(valid: bool, message: String) -> void:
	if not valid:
		errors += 1
		push_error(message)

func _same(a: Texture2D, b: Texture2D) -> bool:
	if not a or not b or a.get_size() != b.get_size():
		return false
	var image := a.get_image()
	var reference := b.get_image()
	return image.get_format() == reference.get_format() and image.has_mipmaps() == reference.has_mipmaps() \
		and image.get_data() == reference.get_data()

func _sources(theme: GameSkin) -> void:
	var images := ShopArt.THUMBNAILS
	_check(images == ResearchCanvas.THUMBNAILS, "Même ressource pour les deux écrans")
	_check(images.pilots.size() == 30 and images.locked.size() == 63, "Catalogue complet")
	for id in ShopArt.PORTRAITS:
		var texture: Texture2D = load(ShopArt.PORTRAITS[id])
		var level := 1 if texture.get_width() == 1254 else 2
		_check(_same(images.pilots.get(id), Generator.miniature(texture, level)), "Filtres du portrait • " + id)
	for family in SkinCollection.FAMILIES:
		for id in CityState.PLAYABLE_TOWERS:
			var style := theme.tower_variant(id + "_" + family)
			_check(_same(images.locked.get(style.code), Generator.verrouillee(style.icon)), "Tour verrouillée • " + style.code)
	_check(_same(images.planet, Generator.miniature(load(PLANET), 2)), "Filtres de la planète")

func _run() -> void:
	var level := LEVEL.instantiate()
	level.preferences = false
	var session: GameSession = level.session
	session.profile.prologue = "complete"
	session.profile.wallet = GoldWallet.new(4000)
	session.city.unlock_all()
	session.skip_story = true
	session.sound = false
	root.add_child(level)
	level.set_process(false)
	var shop: SkinShop = level.hud.shop
	var cache = shop.art.pilots
	_check(shop._moving_art.pilots == cache, "Vitrine et comparaison partagées")
	_check(not ResourceLoader.has_cached(PLANET), "Pas d'icône grand format au démarrage")
	for path in ShopArt.PORTRAITS.values():
		_check(not ResourceLoader.has_cached(path), "Aucun portrait HD avant la visite • " + path)
	_sources(level.carte.skin)
	session.menu("city")
	session.menu("skins")
	level.actualiser(0.0)
	var deadline := Time.get_ticks_msec() + 5000
	while not cache.ready.has("pilote") and Time.get_ticks_msec() < deadline:
		await process_frame
		level.actualiser(1.0 / 60)
	_check(cache.ready.has("pilote"), "Anticipation du pilote équipé")
	shop.activate("tab_1")
	for i in SkinCollection.PILOTS.size():
		shop.activate("pilot_%d" % i)
		for id: String in shop.gallery.layout.offers:
			if id == "pilote":
				continue
			shop.activate("pick_" + id)
			shop.activate("compare")
			_check(shop.gallery.layer == "compare" and cache.ready.has("pilote") and cache.ready.has(id)
				and cache.ready[id].resource_path == ShopArt.PORTRAITS[id] and cache.ready.size() <= 3,
				"Deux dessins HD dès la comparaison • " + id)
			shop.activate("close")
	var last := shop.gallery.preview
	shop.activate("tab_0")
	_check(last != "pilote" and last in cache._wanted and "pilote" in cache._wanted,
		"Anticipation de la tenue mémorisée et du pilote équipé")
	shop.activate("close")
	level.actualiser(0.0)
	if level._transition:
		level._transition.finish()
	await process_frame
	await process_frame
	_check(not shop.visible and cache.ready.is_empty(), "Les portraits sont libérés à la fermeture")
	level.free()
	print("Vignettes • 30 pilotes, 63 tours et une planète • %d erreur(s)" % errors)
	quit(int(errors > 0))
