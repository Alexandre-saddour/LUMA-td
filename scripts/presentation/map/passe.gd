extends "res://scripts/presentation/map/perseides.gd"
## Les trois rotors tournent autour des moyeux du dessin, indépendamment des mâts.

func lier(partie: Simulation) -> void:
	super.lier(partie)
	$Pales.show()
	$Rotors.hide()
	$Rotors/Rotor_01.rotation = 0.0
	$Rotors/Rotor_02.rotation = 0.0
	$Rotors/Rotor_03.rotation = 0.0


func actualiser(t: float, delta: float, cible: Vector2) -> void:
	super.actualiser(t, delta, cible)
	if not _partie or _partie.state != "wave" or delta <= 0.0:
		return
	# À la première vague, remplacer les pales au repos par les trois pièces.
	# Entre deux vagues elles s'immobilisent sur place, sans retour brusque.
	if $Pales.visible:
		$Pales.hide()
		$Rotors.show()
	$Rotors/Rotor_01.rotation += delta * 0.54
	$Rotors/Rotor_02.rotation += delta * 0.47
	$Rotors/Rotor_03.rotation += delta * 0.39
