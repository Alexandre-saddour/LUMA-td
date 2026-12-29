extends SceneTree
## Vérifie la tête réellement affichée, y compris si la cible change dès le tir.

const THEME := preload("res://content/styles/orbital.tres")
const NIVEAU := preload("res://content/levels/jardin.tres")
const FIXES := ["givre", "iem", "inhibitrice"]
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _jouer() -> void:
	var acteur := THEME.tower_scene.instantiate()
	root.add_child(acteur)
	for definition in NIVEAU.towers:
		var tour := TowerState.new(0, Vector2.ZERO, definition, CityState.new(Luma.campaign()))
		var id: String = definition.id
		for famille in ["D", "A", "E", "I", "C", "J", "H"]:
			var style := THEME.tower_variant(id + "_" + famille)
			_verifier(style.is_valid() and style.resource_name == SkinCollection.FAMILIES[famille], "Apparence • " + style.resource_path)
			_verifier(style.effect == THEME.towers[id].effect, "Attaque du modèle • " + id)
			_verifier((style == THEME.towers[id]) == (famille == "D"), "Les petits pilotes par défaut")
			var rig := style.combat_rig()
			var fixe := id in FIXES
			_verifier(rig.poses.size() == (3 if fixe else 8) and rig.poses.size() == style.origins.size(), style.code)
			for i in rig.poses.size():
				_verifier(rig.piece(i, "socle") != null and rig.piece(i, "mobile") != null, "Pièces • " + style.code)
				_verifier(bool(rig.mirrors[i]) == (i in [3, 4, 5]), "Miroir • " + style.code)
				for image: AtlasTexture in rig.poses[i]:
					_verifier(image.get_size() == TowerSkin.CELL and image.atlas == rig.piece(0, "socle").atlas,
						"Cellule de la planche • " + style.code)
			acteur.configure(style, 1, THEME.images.etoile)
			_verifier(acteur._rig == rig, "Planche partagée • " + style.code)
			if fixe:
				tour.last_shot = 0.0
				tour.aim = Vector2.LEFT
				acteur.actualiser(tour, .05, false)
				_verifier(not style.tracks_target() and acteur.tete.texture == rig.piece(0, "mobile")
					and acteur.base.texture == rig.piece(0, "socle"), "Corps fixe • " + id)
				_verifier(acteur.emission.visible == (id != "givre"), "Impulsion et exception de Givre • " + id)
				_verifier(style.recoil_vector(4) == Vector2.ZERO and style.shot_origin(0, Vector2.LEFT)
					== style.shot_origin(0, Vector2.RIGHT), "Aucun recul ni suivi • " + id)
				continue
			_verifier(style.tracks_target(), style.resource_path)
			for rang in tour.max_level:
				tour.level = rang
				_poses(acteur, tour, style)
	acteur.queue_free()
	print("Visée • 70 apparences, 455 poses, 3 rangs • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

func _poses(acteur: Node2D, tour: TowerState, style: TowerSkin) -> void:
	var tete: Sprite2D = acteur.tete
	var rig: TowerSkin.Rig = acteur._rig
	var points := []
	for i in 8:
		var contexte := "%s • rang %d • vue %d" % [style.resource_path, tour.level + 1, i]
		tour.aim = Vector2.from_angle(i * PI / 4.0)
		tour.last_shot = -INF
		acteur.actualiser(tour, 0.0, false)
		var pied: Transform2D = acteur.base.transform
		var ancre := TowerSkin.FOOT - TowerSkin.CELL * .5
		_verifier((pied * ancre).length() < .001 and acteur.base.texture == rig.piece(i, "socle"), "Socle • " + contexte)
		for j in rig.poses[i].size():
			var sprite := acteur.get_child(j) as Sprite2D
			_verifier(sprite.texture == rig.poses[i][j] and sprite.visible == (sprite != acteur.emission)
				and sprite.transform == pied, "Ordre et calage • " + contexte)
		_verifier(tete.visible and tete.material == null and tete.texture == rig.piece(i, "mobile")
			and (tete.transform.determinant() < 0) == bool(rig.mirrors[i]), "Tête • " + contexte)
		var origine := style.shot_origin(tour.level, tour.aim)
		# La lentille appartient à la pièce source, avant réflexion de la cellule.
		var source := [0, 1, 2, 1, 0, 7, 6, 7]
		var lentille := style.origins[source[i]] - TowerSkin.CELL * .5
		_verifier(tete.get_rect().has_point(lentille) and origine.distance_to(tete.transform * lentille) < .001
			and origine not in points, "Lentille • " + contexte)
		points.append(origine)
		tour.shot_aim = tour.aim
		tour.last_shot = 0.0
		tour.aim = -tour.aim
		acteur.actualiser(tour, 0.05, false)
		_verifier(acteur._vue == i and tete.texture == rig.piece(i, "mobile") and acteur.base.transform == pied,
			"Maintien pendant le tir • " + contexte)
		var recul := style.recoil_vector(i, tour.level) * (TowerSkin.FLASH_TIME - .05)
		_verifier((origine + recul).distance_to(tete.transform * lentille) < .001, "Recul du canon • " + contexte)
		_verifier(acteur.emission.visible and acteur.emission.texture == rig.piece(i, "emission")
				and acteur.emission.transform == tete.transform, "Éclat solidaire du canon • " + contexte)
		acteur.actualiser(tour, 0.2, false)
		_verifier(not acteur.emission.visible and acteur._vue == (i + 4) % 8
			and tete.texture == rig.piece((i + 4) % 8, "mobile"), "Nouvelle cible • " + contexte)
