extends SceneTree
## Vérifie la tête réellement affichée, y compris si la cible change dès le tir.

const THEME := preload("res://content/styles/orbital.tres")
const TOURS := [preload("res://content/towers/luciole.tres"), preload("res://content/towers/comete.tres")]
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
	for definition in TOURS:
		var tour := TowerState.new(0, Vector2.ZERO, definition, CityState.new())
		var id: String = definition.id
		for style: TowerSkin in [THEME.towers[id], THEME.forest[id], THEME.midnight[id + "_minuit"], THEME.reef[id + "_recif"]]:
			acteur.configure(style, 1, THEME.images.etoile)
			_verifier(style.heads.size() == 8 and style.head_lenses.size() == 8, style.resource_path)
			for rang in 5:
				tour.level = rang
				_poses(acteur, tour, style)
	acteur.queue_free()
	print("Visée • Luciole et Comète • 8 apparences, 5 rangs, 8 directions • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

func _poses(acteur: Node2D, tour: TowerState, style: TowerSkin) -> void:
	var tete: Sprite2D = acteur.tete
	var poses := []
	var points := []
	var pied: Transform2D
	for i in 8:
		var contexte := "%s • rang %d • vue %d" % [style.resource_path, tour.level + 1, i]
		tour.aim = Vector2.from_angle(i * PI / 4.0)
		tour.last_shot = -INF
		acteur.actualiser(tour, 0.0, false)
		if i == 0:
			pied = acteur.base.transform
		_verifier(acteur.base.transform == pied and acteur.base.texture == style.base(tour.level), "Socle • " + contexte)
		_verifier(tete.visible and tete.material == style.material_for(i) and tete.texture == style.heads[i] and tete.texture not in poses, "Tête • " + contexte)
		poses.append(tete.texture)
		var origine := style.shot_origin(tour.level, tour.aim)
		var lentille := tete.get_rect().position + tete.get_rect().size * style.head_lenses[i]
		_verifier(tete.get_rect().has_point(lentille) and origine.is_equal_approx(tete.transform * lentille) and origine not in points, "Lentille • " + contexte)
		points.append(origine)
		tour.shot_aim = tour.aim
		tour.last_shot = 0.0
		tour.aim = -tour.aim
		acteur.actualiser(tour, 0.05, false)
		_verifier(tete.texture == style.heads[i] and acteur.base.transform == pied, "Maintien pendant le tir • " + contexte)
		acteur.actualiser(tour, 0.2, false)
		_verifier(tete.texture == style.heads[(i + 4) % 8], "Nouvelle cible • " + contexte)
