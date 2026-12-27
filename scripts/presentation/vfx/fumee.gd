extends RefCounted
## Gabarit de l’obus pendant le vol. Après l’impact, les volutes vieillissent
## sur place et retrouvent leur calcul individuel.
const Lot := preload("batch.gd")
const NOMBRE := 23
const DUREE := .35
const CLAIRE := Color("fff3b2")
const SOMBRE := Color("77657e")
static var retards := PackedFloat64Array()
static var couleurs: Array[PackedColorArray] = []
static var uv_etoiles := PackedVector2Array()
static var uv_brume := PackedVector2Array()
var nuages: Array[PackedVector2Array] = []
var etoiles: Array[PackedVector2Array] = []
var rayons := PackedFloat64Array()
var reflets := PackedColorArray()

static func _static_init() -> void:
	uv_brume = Lot._motifs[Lot.BRUME + 1]
	for i in NOMBRE + 1:
		retards.append(i * DUREE / NOMBRE)
	for i in NOMBRE:
		var u := retards[i] / DUREE
		var c := Color(CLAIRE.lerp(SOMBRE, smoothstep(.03, .42, u)), .76 * (1 - u))
		couleurs.append(PackedColorArray([c, c, c, c]))
		uv_etoiles.append_array(Lot._motifs[Lot.ETOILE + 1])

func _init(variation: float, taille: float, dore: Color) -> void:
	var coins := PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	for i in NOMBRE:
		var u := retards[i] / DUREE
		var s := fposmod(variation + i * .618, 1)
		var r := (1 - u) * taille
		rayons.append(r)
		var delta := Vector2((s - .5) * 18 * u, -26 * u)
		nuages.append(Transform2D(0, Vector2.ONE * (12 + 19 * u) * taille, 0, delta) * coins)
		var pos := delta + Vector2(0, 34 * u * s)
		etoiles.append(Transform2D(s, Vector2(.82, 1) * (8 * r), 0, pos) * coins)
		var c := Color(dore, r)
		reflets.append_array(PackedColorArray([c, c, c, c]))
