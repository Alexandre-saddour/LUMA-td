extends "res://atelier_luma/labo_couchant/jardin.gd"
## Le Vent des bambous. La scène s'ouvre seule et ne charge que ses calques.


func _ready() -> void:
	var p := _ouvrir_jardin("bambous")
	# Le même interrupteur commande le bois derrière la crête et les fleurs devant.
	var decor := _groupe("Details")
	_calque(decor, "cannes")
	_calque(decor, "cerisier")
	_installer_petales(decor, p.petales)
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	for nom in ["pelouse", "sable", "nuages"]:
		_calque(relief, nom)
	_calque(decor, "bouquets").z_index = 1
	for tige in p.lianes:
		_motif(decor, "liane", tige, tige[2]).z_index = 1
	_calque(_groupe("Piste"), "piste")
	_installer_acces(p, .65)
