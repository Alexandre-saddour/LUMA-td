extends RefCounted
## Gabarit des 56 flammes et de leurs braises. Les deux plans conservent
## la même géométrie, chacun avec son atténuation en cas de superposition.
const Lot := preload("../batch.gd")
const NOMBRE := 56
const MARGE := Vector2(80, 180) # Comme dans couronne.gdshaderinc.
const COINS := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]

var _centre := Vector2.INF
var _taille := Vector2.ZERO
var _phase := -1.0
var _flamme := -1.0
var _braise := -1.0
var _points := PackedVector2Array()
var _uv := PackedVector2Array()
var _flammes := PackedColorArray()
var _braises := PackedColorArray()

func dessiner(feu: Lot, grains: Lot, centre: Vector2, taille: Vector2, phase: float) -> void:
	if centre != _centre or taille != _taille:
		_centre = centre
		_taille = taille
		_points.clear()
		_uv.clear()
		# Inclure le débordement des flammes et la montée des braises dans
		# le rectangle visible par le moteur, avant déplacement par le shader.
		for i in NOMBRE:
			for coin: Vector2 in COINS:
				var delta := coin * (taille + MARGE)
				_points.append(centre + delta)
				_uv.append(delta)
	if phase != _phase or feu.intensite != _flamme or grains.intensite != _braise:
		_phase = phase
		_flamme = feu.intensite
		_braise = grains.intensite
		_flammes.clear()
		_braises.clear()
		# Le socle fixe la phase au millième. Conserver le seuil de couleur
		# du calcul en double précision, y compris au voisinage de 0,63.
		var graine := roundi(phase * 1000)
		for i in NOMBRE:
			var dore := fposmod(phase + .618 * i, 1.0) < .63
			var index := i + NOMBRE if dore else i
			var code := Color8(index, graine >> 8, graine & 255)
			for j in 4:
				_flammes.append(Color(code, .92 * _flamme))
				_braises.append(Color(code, .92 * _braise))
	feu.ajouter(_points, _uv, _flammes)
	grains.ajouter(_points, _uv, _braises)
