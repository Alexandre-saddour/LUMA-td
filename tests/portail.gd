extends SceneTree
## Vérifie le rythme du portail au repos, en pause et à la vitesse maximale.

var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _tester() -> void:
	for numero in range(1, 31):
		var niveau = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		niveau.preferences = false
		niveau.session.sound = false
		root.add_child(niveau)
		_carte(niveau)
		niveau.free()
	print("Portail • 30 cartes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

func _carte(niveau: Node) -> void:
	var session: GameSession = niveau.session
	var porte := niveau.carte.get_node("Acces/Entree/Portail_01") as Sprite2D
	var surface := porte.material as ShaderMaterial
	var titre: String = niveau.level.title + " • "
	_verifier(surface != null, titre + "Animation absente")
	if not surface:
		return
	var enfants := porte.get_child_count()
	session.advance(0.25)
	niveau.actualiser(0.25)
	var phase: float = surface.get_shader_parameter("phase")
	_verifier(phase > 0.0 and surface.get_shader_parameter("repos") == 1.0, titre + "Portail au repos")
	session.menu("pause")
	session.advance(0.5)
	niveau.actualiser(0.5)
	_verifier(surface.get_shader_parameter("phase") == phase, titre + "Animation en pause")
	session.menu("")
	session.speed = GameSession.MAX_SPEED
	session.launch()
	session.advance(0.25)
	niveau.actualiser(0.25)
	_verifier(is_equal_approx(surface.get_shader_parameter("phase"), 2.0 * phase), titre + "Rythme en combat")
	_verifier(surface.get_shader_parameter("repos") < 1.0 and not session.game.mobs.is_empty(), titre + "Atténuation à la sortie des créatures")
	# Il faut défendre la serre pour atteindre la prochaine phase de préparation.
	session.game.build(0, "luciole")
	session.game.build(1, "luciole")
	for i in 200:
		if session.game.state != "wave":
			break
		session.advance(0.25)
	session.advance(1.0)
	niveau.actualiser(1.0)
	_verifier(session.game.state == "ready" and surface.get_shader_parameter("repos") == 1.0, titre + "Retour entre deux vagues")
	niveau.recommencer()
	_verifier(porte.material == surface and porte.get_child_count() == enfants, titre + "Réutilisation du portail")
	_verifier(surface.get_shader_parameter("phase") == 0.0, titre + "Réinitialisation")
