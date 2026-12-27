extends "res://atelier_luma/labo_couchant/jardin.gd"
## La Vallée des lanternes. La scène autonome ne charge aucun modèle.
var _lanternes: Array[Node2D] = []
var _bouches := PackedVector2Array()
var _inclinaisons := PackedFloat32Array()


func _ready() -> void:
	var p := _ouvrir_jardin("lanternes")
	var decor := _groupe("Details")
	_calque(decor, "cerisiers")
	_installer_petales(decor, p.petales)
	for feu in p.lanternes:
		var lanterne := _motif(decor, "lanterne", feu, feu[3])
		_lanternes.append(lanterne)
		_bouches.append(lanterne.position)
		_inclinaisons.append(deg_to_rad(feu[2]))
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	for nom in ["pelouse", "talus", "nuages"]:
		_calque(relief, nom)
	_calque(decor, "bouquets").z_index = 1
	var piste := _groupe("Piste")
	_calque(piste, "piste")
	_calque(piste, "pont")
	_installer_acces(p, .66)


func placer(instant: float) -> void:
	super(instant)
	# Pivot à l'ouverture du papier. Le halo et le cœur suivent le même
	# mouvement. À zéro, chaque feu retrouve exactement son ancrage.
	for i in _lanternes.size():
		var feu := _lanternes[i]
		var phase := i * 2.37
		var t := instant * (.62 + .067 * (i % 5))
		var vent := sin(t + phase) - sin(phase)
		var ascension := sin(t * .81 + phase) - sin(phase)
		feu.position = _bouches[i] + Vector2(vent * 5., -ascension * 9.) * feu.scale.x
		feu.rotation = _inclinaisons[i] + .072 * vent
