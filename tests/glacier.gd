extends SceneTree
## Les manipulations de courbes et de socles restent dans l'instance temporaire.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_17.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var plateau := carte.layout()
	var fond := carte.get_node("Decor/Ile") as Sprite2D
	var glacier := carte.get_node("Decor/Polaire")
	var astre := glacier.get_node("Observatoire/Satellite") as Sprite2D
	var queue := glacier.get_node("Narval/Queue") as Sprite2D
	var petit := glacier.get_node("Petit") as Node2D
	var aurore := fond.material as ShaderMaterial
	_verifier(glacier.visible and fond.get_node("Collines").visible and chemin.illustration_active
			and not carte.get_node("Decor/Details").visible, "Habillage unique sur le plateau")
	_verifier(plateau.routes.size() == 2 and plateau.routes[1].opens_at == 1
			and plateau.slots.size() == 30, "Deux portails dès la première vague et trente socles")
	var depart := petit.position
	var satellite := astre.position
	jeu.actualiser(0.9)
	_verifier(not petit.position.is_equal_approx(depart) and not astre.position.is_equal_approx(satellite)
			and not is_zero_approx(queue.rotation), "Nage et orbite actives avant le départ")
	var angle := queue.rotation
	var pose := petit.transform
	satellite = astre.position
	var ciel: float = aurore.get_shader_parameter("instant")
	jeu.session.menu("pause")
	jeu.actualiser(1.0)
	_verifier(aurore.get_shader_parameter("instant") == ciel and queue.rotation == angle
			and petit.transform == pose and astre.position == satellite, "Le menu fige tout le décor")
	jeu.session.menu("")
	jeu.actualiser(0.7)
	_verifier(aurore.get_shader_parameter("instant") > ciel and queue.rotation != angle, "Reprise du décor")
	jeu.session.launch()
	jeu.session.advance(0.5)
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.session.game.gold)
	_verifier(Snapshot.resume(copie, jeu.level, plateau, Snapshot.capture(jeu.session)), "Reprise du Glacier orbital")
	var socle := carte.socle_par_id("Socle_23")
	var origine := socle.position
	socle.position.x += 8
	await process_frame
	_verifier(not glacier.visible and not fond.material and not fond.get_node("Est").visible
			and carte.get_node("Decor/Details").visible and fond.texture.resource_path == glacier.GLACE
			and chemin.illustration_active, "Le déplacement du socle masque les vasques et les motifs")
	socle.position = origine
	await process_frame
	_verifier(glacier.visible and fond.material == aurore and fond.get_node("Est").visible, "Retour de la banquise")
	var courbe: Curve2D = chemin.curve.duplicate()
	chemin.curve = courbe
	var poignee := courbe.get_point_in(1)
	courbe.set_point_in(1, poignee + Vector2(12, 0))
	await process_frame
	_verifier(not glacier.visible and not chemin.illustration_active and chemin.piste != null,
			"Une poignée déplacée rétablit le tracé dynamique")
	courbe.set_point_in(1, poignee)
	await process_frame
	_verifier(glacier.visible and chemin.illustration_active and not chemin.piste, "Retour du tracé illustré")
	jeu.free()
	print("Glacier orbital • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
