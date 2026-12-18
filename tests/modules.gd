extends SceneTree
## Parcours laboratoire → atelier avec les événements de la simulation.

var errors := 0
var profile := "user://modules_%d.cfg" % OS.get_process_id()
var storage := Preferences.new(profile)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func click(key: String) -> void:
	var hud: GameHud = current_scene.hud
	var areas := hud.layout.menu_buttons(current_scene.session.modal)
	check(key in areas, "Commande absente • " + key)
	if not key in areas:
		return
	var point: Vector2 = areas[key].get_center()
	check(hud.hit(point) == key, "Zone inaccessible • " + key)
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = pressed
		root.push_input(event, true)
		current_scene.actualiser(0.0)

func run() -> void:
	var level := preload("res://scenes/niveau_01.tscn").instantiate()
	level._storage = storage
	var s: GameSession = level.session
	s.wallet = GoldWallet.new(200)
	s.sound = false
	root.add_child(level)
	current_scene = level
	level.set_process(false)
	await process_frame
	var research := s.city.research
	var tree: ResearchTree = level.hud.research_tree
	check(not research.discovered("M070"), "Le Pom reste inconnu")
	s.launch()
	var game := s.game
	for i in 20:
		var mob := game.reinforce(Encounters.POM, 0)
		check(research.kills.pom == i and not research.can_learn("GEN_01"), "Seules les éliminations comptent")
		game._combat.hit(mob, mob.max_hp)
	check(research.can_learn("GEN_01") and not s.research("GEN_01"), "Seuil atteint en combat")
	level.recommencer()
	s.menu("city")
	for id in ["genetique", "technologie", "atelier"]:
		check(s.build_in_city(id), "Construction • " + id)
	s.menu("workshop")
	level.actualiser(0)
	check(not s.research("M070") and not s.research("GEN_01"), "Étude obligatoire au laboratoire")
	click("tech_page_tech")
	click("tech_page_lab")
	check("back" not in level.hud.layout.menu_buttons("lab"), "Laboratoire sans croix")
	click("tech_previous")
	check(s.modal == "city", "Retour direct en ville malgré les changements de bâtiment")
	s.menu("lab")
	level.actualiser(0)
	var before := s.wallet.balance
	click("tech_study")
	check(research.owns("GEN_01") and not s.research("GEN_01"), "Étude unique")
	click("tech_link_M070")
	check(s.modal == "workshop" and tree._current == "M070", "Lien vers le module")
	click("tech_study")
	check(not s.research("M070") and s.wallet.balance == before - 2, "Un débit par achat")
	click("tech_filter_2")
	check(tree._current == "M070" and tree._diagram.size() == 2, "Filtre des modules fabriqués")
	click("tech_detail")
	click("tech_zoom")
	click("tech_close")
	click("tech_filter_0")
	click("tech_family_0")
	for pin in tree._diagram:
		if tree._diagram[pin].id == "M001":
			click(pin)
			break
	click("tech_required")
	check(tree._current == "CHI_06" and s.modal == "tech", "Prérequis de Braises persistantes")
	var loaded := GameSession.new()
	storage.read(loaded, "jardin")
	var saved := loaded.city.research
	check(saved.owns("GEN_01") and saved.owns("M070") and saved.kills.pom == 20 and loaded.wallet.balance == before - 2, "Profil relu")
	var checkpoint := LevelCheckpoint.new(s.wallet, s.city, s.collection)
	for id in Research.TECH:
		check(s.research(id), "Étude • " + id)
	for id in Research.GEN:
		var info: Dictionary = Research.GEN[id]
		for i in info.kills:
			research.observe(info.mob_id, true)
	click("tech_page_lab")
	for id in Research.GEN:
		click("tech_select_" + id)
		if id != "GEN_01":
			click("tech_study")
	click("tech_page_workshop")
	check(s.modal == "workshop", "Accès direct à l’atelier depuis le laboratoire")
	click("tech_filter_0")
	var seen := {}
	for i in 10:
		click("tech_family_%d" % i)
		for node in tree._diagram.values():
			if node.id in Research.MODULES:
				seen[node.id] = true
	check(seen.size() == 65, "Les dix familles présentent 65 modules")
	for id in Research.MODULES:
		var family: String = Research.MODULES[id].family
		if family != tree._family:
			click("tech_family_%d" % tree._families.find(family))
		for key in tree._diagram:
			if tree._diagram[key].id == id:
				click(key)
				break
		check(tree._current == id, "Sélection • " + id)
		check(tree._description.size() <= 5, "Taille de la description • " + id)
		if id != "M070":
			click("tech_study")
		check(research.owns(id) and not s.research(id), "Achat unique • " + id)
	check(research.modules.size() == 65, "Atelier complet")
	checkpoint.restore(s.wallet, s.city, s.collection)
	check(research.modules == saved.modules and research.studies == saved.studies and research.kills.size() == 10, "Retour au point de départ")
	level.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("Génétique et modules • %d erreur(s)" % errors)
	quit(int(errors > 0))
