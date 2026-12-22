extends "res://tests/portail.gd"
## Exerce les mêmes règles que la campagne sur la variante du laboratoire.

func _tester() -> void:
	var niveau := preload("res://scenes/niveau_29.tscn").instantiate()
	niveau.preferences = false
	niveau.session.sound = false
	niveau.session.skip_story = true
	preload("dessin/parcours.gd").appliquer(niveau.carte)
	root.add_child(niveau)
	var plateau: BoardLayout = niveau.session.game.board
	for i in plateau.slots.size():
		var cible: Vector2 = niveau.carte.to_global(plateau.slots[i])
		_verifier(niveau.carte.slot_at(cible, niveau.session.game) == i, "Sélection • " + plateau.slot_ids[i])
	for i in plateau.routes.size():
		var longueur := roundi(plateau.routes[i].length)
		_verifier(longueur == [8658, 8658, 9388, 9388][i], "Longueur de la voie %d" % (i + 1))
	_carte(niveau)
	_parcours(niveau)
	_reprendre(niveau.session)
	niveau.free()
	print("La Fracture • parcours et reprise • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
