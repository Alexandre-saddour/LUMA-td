extends Sprite2D
## Au repos, le tableau conserve les reflets d'origine. Le combat fait
## onduler les six surfaces d'eau sans décaler les arêtes des cratères.

var _partie: Simulation
var _temps := 0.0

func lier(partie: Simulation) -> void:
	_partie = partie
	_temps = 0.0
	material.set_shader_parameter("temps", 0.0)

func actualiser(_t: float, delta: float, _cible: Vector2) -> void:
	if not _partie or delta <= 0.0:
		return
	if _partie.state == "wave":
		_temps += delta
	elif _temps > 0.0:
		_temps = 0.0
	else:
		return
	material.set_shader_parameter("temps", _temps)
