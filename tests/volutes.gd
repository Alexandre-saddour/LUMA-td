extends SceneTree
## Les manipulations restent dans une instance sans profil enregistré.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_18.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var plateau := carte.layout()
	var fond := carte.get_node("Decor/Ile") as Sprite2D
	var fete := carte.get_node("Decor/Veillee")
	var tete := fete.get_node("Renard/Tete") as Node2D
	var queue := fete.get_node("Renard/Queue") as Sprite2D
	var lampe := fete.get_node("Lampions/Lampion1") as Sprite2D
	var aurore := fond.material as ShaderMaterial
	_verifier(fete.visible and fond.get_node("Collines").visible and chemin.illustration_active
			and not carte.get_node("Decor/Details").visible, "Relief et lampions en campagne")
	_verifier(plateau.routes.size() == 3 and plateau.slots.size() == 45
			and plateau.open_portals(1) == 2 and plateau.open_portals(5) == 2 and plateau.open_portals(6) == 3,
			"Deux volutes au départ, le portail central à la sixième vague")
	var depart := lampe.position
	var repos := tete.transform
	jeu.actualiser(0.9)
	_verifier(not lampe.position.is_equal_approx(depart) and not tete.transform.is_equal_approx(repos)
			and not is_zero_approx(queue.rotation), "Le renard et les lanternes s'animent en préparation")
	var angle := queue.rotation
	var pose := tete.transform
	var vol := lampe.transform
	var temps: float = aurore.get_shader_parameter("instant")
	jeu.session.menu("pause")
	jeu.actualiser(1.0)
	_verifier(aurore.get_shader_parameter("instant") == temps and queue.rotation == angle
			and tete.transform == pose and lampe.transform == vol, "Le menu fige tout le décor")
	jeu.session.menu("")
	jeu.actualiser(0.7)
	_verifier(aurore.get_shader_parameter("instant") > temps and lampe.transform != vol, "Reprise du vol")
	jeu.session.launch()
	jeu.session.advance(0.5)
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.session.game.gold)
	_verifier(Snapshot.resume(copie, jeu.level, plateau, Snapshot.capture(jeu.session)),
			"Reprise de la première vague des Volutes")
	var socle := carte.socle_par_id("Socle_33")
	var origine := socle.position
	socle.position.x += 8
	await process_frame
	_verifier(not fete.visible and not fond.material and not fond.get_node("Ouest").visible
			and carte.get_node("Decor/Details").visible and fond.texture.resource_path == fete.GLACE
			and chemin.illustration_active, "Une retouche des socles retire les falaises")
	socle.position = origine
	await process_frame
	_verifier(fete.visible and fond.material == aurore and fond.get_node("Ouest").visible, "Retour de la fête")
	var courbe: Curve2D = chemin.voies[1].courbe.duplicate()
	chemin.voies[1].courbe = courbe
	var poignee := courbe.get_point_in(1)
	courbe.set_point_in(1, poignee + Vector2(17, 0))
	await process_frame
	_verifier(not fete.visible and not chemin.illustration_active and chemin.piste != null,
			"Une poignée de la boucle centrale déplacée rétablit le tracé dynamique")
	courbe.set_point_in(1, poignee)
	await process_frame
	_verifier(fete.visible and chemin.illustration_active and not chemin.piste, "Retour de la piste illustrée")
	jeu.free()
	print("Volutes polaires • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
