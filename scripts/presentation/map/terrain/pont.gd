@tool
extends RefCounted
## Mesure et dessin d'un ouvrage dans le plan du sol, projeté comme la voie.
const Cours := preload("cours.gd")
const PAS := 4.0
const MAILLE := 64.0
var cours: Cours
var voie: int
var abscisse: float
var pose: Transform2D
var demi_longueur: float
var demi_largeur: float
var anomalie := ""

static func _tangente(courbe: Curve2D, s: float, sol: Vector2) -> Vector2:
	return ((courbe.sample_baked(s + 3.0) - courbe.sample_baked(s - 3.0)) / sol).normalized()

## Une portion de piste ne peut s'éloigner de son début de plus de PAS.
## Élargir les cases candidates de cette distance couvre aussi leurs frontières.
static func _indexer(berges: PackedVector2Array) -> Dictionary[Vector2i, Array]:
	var grille: Dictionary[Vector2i, Array] = {}
	for i in range(berges.size() - 1):
		var zone := Rect2(berges[i], berges[i + 1] - berges[i]).abs().grow(PAS + 0.01)
		var debut := Vector2i((zone.position / MAILLE).floor())
		var fin := Vector2i((zone.end / MAILLE).floor())
		for x in range(debut.x, fin.x + 1):
			for y in range(debut.y, fin.y + 1):
				var cle := Vector2i(x, y)
				if not grille.has(cle):
					grille[cle] = []
				grille[cle].append(i)
	return grille

## Conserver l'abscisse de chaque passage, même sur une piste qui se recoupe.
static func trouver(traces: Array[Curve2D], lit: Cours, largeur: float, projection: float) -> Array:
	var ponts := []
	if not lit or not lit.courbe or lit.courbe.point_count < 2:
		return ponts
	var berges := lit.courbe.tessellate_even_length(9, 6.0)
	var sol := Vector2(1.0, projection)
	var grille := _indexer(berges)
	for numero in traces.size():
		var trace := traces[numero]
		if not trace or trace.point_count < 2:
			continue
		var taille := trace.get_baked_length()
		var s := 0.0
		var debut := trace.sample_baked(0)
		var precedent := -INF
		while s < taille:
			var fin := trace.sample_baked(s + PAS)
			var cle := Vector2i((debut / MAILLE).floor())
			for i in grille.get(cle, []):
				var point: Variant = Geometry2D.segment_intersects_segment(debut, fin, berges[i], berges[i+1])
				if point == null:
					continue
				var distance := s + debut.distance_to(point)
				if distance - precedent < 1.0:
					continue
				precedent = distance
				var axe := _tangente(trace, distance, sol)
				var courant := _tangente(lit.courbe, lit.courbe.get_closest_offset(point), sol)
				var sinus := absf(axe.cross(courant))
				var pont := new()
				pont.voie = numero
				pont.cours = lit
				pont.abscisse = distance
				pont.pose = Transform2D(axe * sol, axe.rotated(PI / 2) * sol, point)
				pont.demi_largeur = largeur * 0.55
				# Couvrir les deux diagonales, même en cas de traversée en biais.
				pont.demi_longueur = (lit.largeur * 0.5 + pont.demi_largeur * absf(axe.dot(courant))) / maxf(sinus, 0.35) + lit.appui
				var portee := pont.demi_longueur * (axe * sol).length()
				if sinus < 0.50:
					pont.anomalie = "traversée trop oblique"
				elif distance < portee or distance + portee > taille:
					pont.anomalie = "pont sur une extrémité de voie"
				else:
					for sens in [-1, 1]:
						var rive := trace.sample_baked(distance + sens * portee)
						if absf((pont.pose.affine_inverse() * rive).y) > pont.demi_largeur * 0.45:
							pont.anomalie = "pont dans un virage serré"
				ponts.append(pont)
			s += PAS
			debut = fin
	return ponts

func dessiner(toile: Node2D) -> void:
	var l := demi_longueur
	var h := demi_largeur
	var zone := Rect2(-l, -h, l * 2, h * 2)
	toile.draw_set_transform_matrix(pose)
	if cours.tablier:
		toile.draw_texture_rect(cours.tablier, zone, false)
		toile.draw_set_transform(Vector2.ZERO)
		return
	var sombre := Color("812f32")
	var moyen := Color("df834d")
	var clair := Color("ffd692")
	var rampe := Color("c23b20")
	if cours.ouvrage == Cours.Ouvrage.BASALTE:
		sombre = Color("261633")
		moyen = Color("91526a")
		clair = Color("ffac73")
		rampe = Color("4a3558")
	elif cours.ouvrage == Cours.Ouvrage.GLACE:
		sombre = Color("263775")
		moyen = Color("659cda")
		clair = Color("cdffff")
		rampe = Color("434f92")
	var relief := pose.affine_inverse().basis_xform(Vector2(0, -4.5))
	toile.draw_rect(zone.grow(3), Color(sombre.darkened(0.5), 0.32))
	toile.draw_rect(zone.grow(1), sombre)
	var n := maxi(4, roundi(l / 5.0))
	var pas := l * 2 / n
	for i in n:
		var x := -l + pas*i
		var ton := moyen.lerp(clair, 0.46 * sin((i + 0.5) * PI / n) + (i % 2)*0.10)
		toile.draw_rect(Rect2(x, -h + 1, pas - 0.85, h * 2 - 2), ton)
		toile.draw_line(Vector2(x+0.9,-h+2), Vector2(x+0.9,h-2), Color(clair, 0.8), 1.1, true)
		toile.draw_line(Vector2(x+pas*0.52,-h*0.50), Vector2(x+pas*0.52,h*0.22), Color(sombre,0.12), 0.8, true)
	for y in [-h, h]:
		var a := Vector2(-l, y)
		var b := Vector2(l, y)
		toile.draw_line(a, b, sombre, 4.5, true)
		toile.draw_line(a + relief, b + relief, rampe, 4.2, true)
		toile.draw_line(a + relief * 1.3, b + relief * 1.3, clair, 1.4, true)
		for pied in [a, a.lerp(b, 0.5), b]:
			var sommet: Vector2 = pied + relief * 2.0
			toile.draw_line(pied, sommet, sombre, 6, true)
			toile.draw_line(pied, sommet, rampe, 4.3, true)
			toile.draw_circle(sommet, 3.4, sombre, true, -1, true)
			toile.draw_circle(sommet + relief * 0.22, 3, clair, true, -1, true)
			toile.draw_circle(sommet + relief * 0.40, 1.4, Color.WHITE, true, -1, true)
	toile.draw_set_transform(Vector2.ZERO)
