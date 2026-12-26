extends SceneTree
## Contrôle graphique des étoiles en fin de détonation à grande distance de l'origine.

const FX := preload("res://scripts/presentation/vfx/specialization.gd")
const CAPACITES := preload("res://scripts/presentation/vfx/abilities.gd")
const CENTRES := [Vector2(5518.069, 2371.502), Vector2(5666.076, 2409.944), Vector2(647.9286, 1817.158)]
const RAYONS := [0.32183908046, 0.72413793103]

class Echantillon extends Node2D:
	var centre: Vector2
	var rayon: float
	var choix: String

	func _halo(p: Vector2, r: float, couleur: Color) -> void:
		draw_circle(p, r, couleur)

	func _draw() -> void:
		if choix:
			CAPACITES.blast(self, choix, centre, 200 if choix == TowerRank.MAGNET else 155.76, 1 - rayon / 14)
		else:
			draw_set_transform(Vector2(128, 128), PI / 2, Vector2.ONE * 120)
			FX._spark(self, centre, rayon, Color.WHITE)
			FX._spark(self, centre + Vector2.ONE, 0, Color.WHITE)

func _initialize() -> void:
	_tester.call_deferred()

func _tester() -> void:
	if DisplayServer.get_name() == "headless":
		print("Étincelles • exécuter avec un affichage pour contrôler les pixels")
		quit()
		return
	var vue := SubViewport.new()
	vue.size = Vector2i(256, 256)
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var e := Echantillon.new()
	vue.add_child(e)
	var erreurs := 0
	for p: Vector2 in CENTRES:
		for r: float in RAYONS:
			e.centre = p
			e.rayon = r
			for choix: String in [TowerRank.CARPET, TowerRank.MAGNET, ""]:
				e.choix = choix
				if choix:
					e.transform = Transform2D(0, Vector2.ONE * 2, 0, Vector2(128, 128) - p * 2)
				else:
					e.transform = Transform2D(0, -p.rotated(PI / 2) * 120)
				e.queue_redraw()
				await process_frame
				RenderingServer.force_draw(false)
				var image := vue.get_texture().get_image()
				var limite := image.get_used_rect()
				var ok := limite.has_area()
				if not choix:
					# Les quatre pointes et les creux doivent survivre au zoom.
					var d := roundi(r * 80)
					for axe in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
						ok = ok and image.get_pixelv(Vector2i(128, 128) + axe * d).a > .99
					ok = ok and image.get_pixel(128 + d, 128 + d).a == 0
				if not ok:
					erreurs += 1
					push_error("Étoile absente ou déformée %s %s r=%f" % [choix, p, r])
	print("Étincelles • 18 dessins • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
