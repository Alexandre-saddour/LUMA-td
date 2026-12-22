extends "../reliefs.gd"
## Palette et silhouette du sol de la Citadelle de l’éclipse.
const FEUILLES := preload("feuilles_de_braise.svg")
const PIERRE := {
	"plaine": Color("241f57"),
	"versant": Color("605699"),
	"creux": Color("171544"),
	"sommet": Color("c16ea4"),
	"arete": Color("ff7f9d"),
	"braise": Color("ff2422")
}


func composer() -> void:
	sculpter()
	sol(_contour(), PIERRE)


func sculpter() -> void:
	pass


func _contour() -> PackedVector3Array:
	return PackedVector3Array(
		[
			Vector3(14, 467, 467),
			Vector3(38, 404, 471),
			Vector3(80, 371, 496),
			Vector3(127, 341, 551),
			Vector3(208, 319, 607),
			Vector3(322, 304, 688),
			Vector3(451, 294, 742),
			Vector3(644, 289, 799),
			Vector3(843, 305, 814),
			Vector3(964, 316, 800),
			Vector3(1105, 300, 818),
			Vector3(1311, 291, 784),
			Vector3(1516, 299, 739),
			Vector3(1612, 301, 691),
			Vector3(1724, 320, 616),
			Vector3(1814, 346, 538),
			Vector3(1860, 393, 482),
			Vector3(1888, 463, 463)
		]
	)
