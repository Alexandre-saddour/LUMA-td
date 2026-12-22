@tool
extends Node2D
## Une terrasse suit les repères choisis. Le contour libre peut aussi porter
## des sprites comme enfants, pour former un groupe de décor réutilisable.
const Profil := preload("profil.gd")
@export var supports := PackedStringArray()
@export var contour := PackedVector2Array()
@export_range(0, 100) var hauteur := 16.0
@export_range(1, 200) var rayon := 40.0
@export var graine := 0
## Texture de sol facultative, ajustée au rectangle englobant de la terrasse.
@export var sommet: Texture2D
@export var profil: Profil
var sommets := PackedVector2Array()
var manquants := PackedStringArray()
var _style: Profil

func _ready() -> void:
	var chemin := get_node_or_null("../../Chemin")
	if chemin:
		chemin.geometrie_changee.connect(recomposer)
	recomposer()

func recomposer() -> void:
	var chemin := get_node_or_null("../../Chemin")
	visible = not chemin or chemin.relief_dynamique()
	if not visible:
		return
	_style = profil if profil else (chemin.profil if chemin else null)
	manquants.clear()
	sommets = contour.duplicate()
	if not supports.is_empty():
		var nuage := PackedVector2Array()
		for id in supports:
			var support: BuildSlot = get_node("../..").socle_par_id(id)
			if not support:
				manquants.append(id)
				continue
			if not support.fondation_deplacee.is_connected(recomposer):
				support.fondation_deplacee.connect(recomposer)
			var centre := to_local(support.global_position)
			for i in 14:
				var angle := TAU * i / 14
				nuage.append(centre + Vector2(cos(angle), sin(angle) * 0.59) * rayon)
		sommets = Geometry2D.convex_hull(nuage)
		if sommets.size() > 1:
			sommets.resize(sommets.size() - 1)
	queue_redraw()

func _corniche() -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var bord := PackedVector2Array()
	for i in sommets.size():
		var a := sommets[i]
		var b := sommets[(i + 1) % sommets.size()]
		var n := maxi(1, roundi(a.distance_to(b) / 22.0))
		bord.append(a)
		for j in range(1, n):
			var normale := (b - a).normalized().orthogonal()
			bord.append(a.lerp(b, float(j) / n) + normale * rng.randf_range(-4.0, 4.0))
	return bord

func _draw() -> void:
	if not _style or sommets.size() < 3 or Geometry2D.triangulate_polygon(sommets).is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var decalage := Vector2(0, hauteur)
	var pile := _corniche()
	if Geometry2D.triangulate_polygon(pile).is_empty():
		pile = sommets.duplicate()
	if Geometry2D.is_polygon_clockwise(pile):
		pile.reverse()
	var ombre := Transform2D(0.0, decalage * 1.17) * pile
	draw_colored_polygon(ombre, Color(_style.ombre, 0.38))
	ombre.append(ombre[0])
	draw_polyline(ombre, Color(_style.ombre, 0.16), 6.0, true)
	for i in pile.size():
		var a := pile[i]
		var b := pile[(i + 1) % pile.size()]
		if a.x <= b.x:
			continue
		var teinte := _style.roche.lerp(_style.ombre, rng.randf_range(0.06, 0.56))
		var pan := PackedVector2Array([a, b, b + decalage, a + decalage])
		draw_polygon(pan, PackedColorArray([teinte, teinte.lightened(0.12), _style.ombre, teinte.darkened(0.21)]))
		draw_line(a, b, _style.herbe.darkened(0.20), 6, true)
		if _style.facettes < 0.25:
			for k in 3:
				var t := a.lerp(b, rng.randf())
				var bout := t + decalage * rng.randf_range(0.22, 0.75)
				draw_line(t, bout, _style.herbe.darkened(rng.randf_range(0.08,0.28)), 3.2, true)
				draw_circle(bout, 1.6, _style.herbe, true, -1, true)
		elif rng.randf() < 0.47:
			draw_line(a, a + decalage * rng.randf_range(0.25, 0.95), Color(_style.soleil, 0.64), 1.5, true)
	var cadre := Rect2(pile[0], Vector2.ZERO)
	for p in pile:
		cadre = cadre.expand(p)
	var tons := PackedColorArray()
	var uvs := PackedVector2Array()
	for p in pile:
		var uv := (p - cadre.position) / cadre.size
		var couleur := _style.herbe.lerp(_style.soleil, (1.0 - uv.y) * rng.randf_range(0.22, 0.61))
		tons.append(Color.WHITE if sommet else couleur.lerp(_style.roche, 0.25 * uv.y))
		uvs.append(uv)
	draw_polygon(pile, tons, uvs, sommet)
	pile.append(pile[0])
	draw_polyline(pile, Color(_style.soleil, 0.42), 1.8, true)
	# De petits éclats brisent les grands aplats, sans masquer le centre d'un socle.
	for i in int(cadre.size.x / 7.0):
		var p := cadre.position + cadre.size * Vector2(rng.randf(), rng.randf())
		if Geometry2D.is_point_in_polygon(p, pile):
			var reflet := Color(_style.soleil, rng.randf_range(0.24, 0.70))
			draw_line(p, p + Vector2(rng.randf_range(1.0,6.0), -1), reflet, 1.7, true)
