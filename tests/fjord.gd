extends SceneTree
## Carte 16. Les changements de scène ci-dessous ne vivent que dans l'instance de test.
const Pont := preload("res://scripts/presentation/map/terrain/pont.gd")
const Controle := preload("res://scripts/presentation/map/terrain/controle.gd")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_16.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var fjord := carte.get_node("Decor/Fjord")
	var glacon := fjord.get_node("Radeau") as Node2D
	var tete := glacon.get_node("Tete") as Node2D
	var chemin := carte.get_node("Chemin")
	var plateau := carte.layout()
	var ciel := ile.material as ShaderMaterial
	_verifier(chemin.illustration_active and fjord.visible and ile.get_node("Collines").visible
			and not carte.get_node("Decor/Details").visible, "Habillage local sans doublons")
	_verifier(plateau.routes.size() == 2 and plateau.routes[1].opens_at == 4 and plateau.slots.size() == 30,
			"Deux voies et trente positions de tir")
	var depart := glacon.position
	jeu.actualiser(4.8)
	_verifier(not glacon.position.is_equal_approx(depart) and tete.get_node("Reveil").visible, "Réveil du phoque")
	var pose := tete.transform
	var mer := glacon.transform
	var instant: float = ciel.get_shader_parameter("instant")
	jeu.session.menu("pause")
	jeu.actualiser(1.0)
	_verifier(tete.transform.is_equal_approx(pose) and glacon.transform.is_equal_approx(mer)
			and ciel.get_shader_parameter("instant") == instant,
			"La pause arrête le phoque et l'aurore")
	jeu.session.menu("")
	jeu.actualiser(3.0)
	_verifier(tete.get_node("Sommeil").visible and not tete.get_node("Reveil").visible, "Retour au repos")
	jeu.session.launch()
	jeu.session.advance(0.5)
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.session.game.gold)
	_verifier(Snapshot.resume(copie, jeu.level, plateau, Snapshot.capture(jeu.session)), "Reprise du Pont de givre")
	var socle := carte.socle_par_id("Socle_29")
	var position := socle.position
	socle.position.x += 8
	await process_frame
	_verifier(not fjord.visible and not ile.material and not ile.get_node("Est").visible
			and carte.get_node("Decor/Details").visible and ile.texture.resource_path == fjord.GLACE,
			"Le déplacement du support rétablit le fond d'origine")
	socle.position = position
	await process_frame
	_verifier(fjord.visible and ile.material == ciel and chemin.illustration_active, "Retour de la banquise")
	var lit: Resource = chemin.cours[0]
	var ruisseau: Curve2D = lit.courbe
	var diametre: float = chemin.largeur / absf(chemin.scale.x)
	var ponts := Pont.trouver(chemin.courbes(), lit, diametre, chemin.projection_y)
	_verifier(ponts.size() == 1 and not ponts[0].anomalie, "Un passage droit sous la voie ouest")
	_verifier(fjord.cascade.is_equal_approx(ruisseau.get_point_position(ruisseau.point_count - 1)),
			"Les embruns suivent la chute")
	var origine := ruisseau.get_point_position(3)
	ruisseau.set_point_position(3, origine + Vector2(8, 0))
	await process_frame
	_verifier(not fjord.visible and not ile.get_node("Collines").visible, "Pas de pont illustré périmé")
	var relief: Resource = chemin.relief_precalcule
	chemin.relief_precalcule = null
	await process_frame
	_verifier(chemin.ponts.size() == 1 and chemin.ponts[0].pose.origin.x > ponts[0].pose.origin.x,
			"Le pont dynamique suit la nouvelle traversée")
	ruisseau.set_point_position(3, origine)
	await process_frame
	_verifier(Controle.verifier(chemin, plateau).is_empty(), "Rives et terrasses dynamiques sans conflit")
	chemin.relief_precalcule = relief
	await process_frame
	_verifier(fjord.visible and chemin.ponts.is_empty() and chemin.lits.is_empty(), "Retour du relief illustré")
	jeu.free()
	print("Pont de givre • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
