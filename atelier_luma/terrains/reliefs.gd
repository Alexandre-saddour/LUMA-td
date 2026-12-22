extends Node2D
## Relief en vue de trois quarts. Les coordonnées sont celles du dessin de Decor.
## Les bords de voie et les assises viennent des données de combat.
const Sol := preload("sol.gdshader")
const DEFINITION := 2
var cadre := Rect2(0, 256, 1920, 576)

var chemin: Path2D
var supports := {}
var erreurs := PackedStringArray()
var _cretes: Array[PackedVector3Array] = []
var _veines: Array[PackedFloat32Array] = []
var _eclats: Array[float] = []


func installer(scene: Node2D) -> void:
	chemin = scene.get_node("Chemin")
	var repere := (scene.get_node("Decor") as Node2D).transform.affine_inverse()
	if not (repere * chemin.transform).is_equal_approx(Transform2D.IDENTITY):
		erreurs.append("Le décor et les voies doivent partager le même repère.")
	var socles := scene.get_node("Socles") as Node2D
	for socle in socles.get_children():
		if supports.has(socle.id):
			erreurs.append("Identifiant de socle en double • " + socle.id)
		supports[socle.id] = repere * socles.transform * socle.position


func composer() -> void:
	erreurs.append("Composition de terrain manquante.")


func nombre_cretes() -> int:
	return _cretes.size()


## Reste attaché à l'identifiant de la tour même si son ordre change.
func ancre(numero: int, dx: float, dy: float, hauteur: float) -> Vector3:
	var id := "Socle_%02d" % numero
	if not supports.has(id):
		erreurs.append("Ancrage introuvable • " + id)
		return Vector3.ZERO
	var p: Vector2 = supports[id] + Vector2(dx, dy)
	return Vector3(p.x, p.y, hauteur)


## Un pli ouvert du terrain, de gauche à droite. Chaque point porte la position
## de la lèvre et la hauteur visible de la face qui descend vers le joueur.
func crete(points: PackedVector3Array, veines: PackedFloat32Array = [], eclat := 1.0) -> void:
	if points.size() < 3 or points[0].z != 0 or points[-1].z != 0:
		erreurs.append("Chaque crête doit rejoindre le sol à ses deux extrémités.")
		return
	for i in points.size():
		var p := points[i]
		if (i > 0 and points[i - 1].x >= p.x) or p.z < 0:
			erreurs.append("Profil de crête invalide en %s." % p)
			return
		if not cadre.has_point(Vector2(p.x, p.y)) or not cadre.has_point(Vector2(p.x, p.y + p.z)):
			erreurs.append("Crête hors du cadre en %s." % p)
			return
	_verifier_appuis(points, _cretes.size())
	_cretes.append(points)
	_veines.append(veines)
	_eclats.append(eclat)


## L'accessoire suit le pied de la dernière crête lorsque la coupe change.
func au_pied(x: float, texture: Texture2D, largeur: float, miroir := false) -> void:
	if _cretes.is_empty():
		erreurs.append("Une crête doit être définie avant son accessoire.")
		return
	var ligne := _cretes.back() as PackedVector3Array
	for i in range(1, ligne.size()):
		var a := ligne[i - 1]
		var b := ligne[i]
		if x < a.x or x > b.x:
			continue
		var p := a.lerp(b, (x - a.x) / (b.x - a.x))
		var echelle := largeur / texture.get_width()
		var motif := Sprite2D.new()
		motif.texture = texture
		motif.scale = Vector2.ONE * echelle
		motif.flip_h = miroir
		motif.position = Vector2(x, p.y + p.z - .19 * texture.get_height() * echelle)
		add_child(motif)
		return
	erreurs.append("Aucune paroi sous l'accessoire en x = %d." % x)


## Vérifie aussi le résultat du rendu. Une nouvelle plante, une ombre ou
## un mauvais raccord ne doit pas recouvrir les marques au milieu d'une voie.
func verifier_ouvertures(image: Image) -> void:
	var projection := Vector2(1., chemin.projection_y)
	var marge: float = chemin.largeur * .13 / absf(chemin.scale.x)
	for voie: Curve2D in chemin.courbes():
		if not voie or voie.point_count < 2:
			continue
		var points := voie.get_baked_points()
		for i in points.size():
			var bout := points[mini(i + 1, points.size() - 1)] - points[maxi(0, i - 1)]
			var cote := (bout / projection).normalized().orthogonal() * marge * projection
			for ecart: float in [-1., 0., 1.]:
				var p := points[i] + ecart * cote
				if not cadre.has_point(p):
					continue
				var pixel := Vector2i((p - cadre.position) * DEFINITION)
				if image.get_pixelv(pixel).a > .04:
					erreurs.append("Le décor recouvre le centre de la voie en %s." % p)
					return


## Intersection dans le plan de l'illustration. La route est découpée dans
## le relief, mais un socle a besoin d'une surface plane sur toute sa base.
func _verifier_appuis(ligne: PackedVector3Array, n: int) -> void:
	var rayon := Vector2(49., 30.) / absf(chemin.scale.x)
	var contour := PackedVector2Array()
	for p in ligne:
		contour.append(Vector2(p.x, p.y) / rayon)
	for j in range(ligne.size() - 2, 0, -1):
		var p := ligne[j]
		contour.append(Vector2(p.x, p.y + p.z) / rayon)
	contour.append(contour[0])
	for id in supports:
		var s: Vector2 = supports[id] / rayon
		var distance := 0. if Geometry2D.is_point_in_polygon(s, contour) else INF
		for i in range(1, contour.size()):
			var c := Geometry2D.get_closest_point_to_segment(s, contour[i - 1], contour[i])
			distance = minf(distance, s.distance_to(c))
		if distance < 1.:
			erreurs.append("La paroi %d empiète sur %s en %s." % [n + 1, id, supports[id]])


## Le tableau de profils est échantillonné à la définition de sortie. Une ligne
## donne l'altitude, le dénivelé et la facette, la suivante les effets locaux.
func _profils() -> Image:
	var largeur := int(cadre.size.x * DEFINITION)
	var table := Image.create_empty(largeur, maxi(2, 2 * _cretes.size()), false, Image.FORMAT_RGBAF)
	for n in _cretes.size():
		var ligne := _cretes[n]
		for i in range(1, ligne.size()):
			var a := ligne[i - 1]
			var b := ligne[i]
			var pente := (b.y - a.y) / (b.x - a.x)
			for j in range(
				roundi((a.x - cadre.position.x) * DEFINITION), roundi((b.x - cadre.position.x) * DEFINITION)
			):
				var x := cadre.position.x + (j + .5) / DEFINITION
				var t := (x - a.x) / (b.x - a.x)
				var p := a.lerp(b, t)
				var fissure := 1000.
				for v in _veines[n]:
					if absf(x - v) < absf(fissure):
						fissure = x - v
				table.set_pixel(j, n * 2, Color(p.y, p.z, t, pente))
				table.set_pixel(j, n * 2 + 1, Color(fissure, _eclats[n], i, n))
	return table


## Distances au carré, avant la projection. Une seule union des voies pour
## conserver une berge continue aux embranchements et aux virages serrés.
func _distances() -> Image:
	var w := int(cadre.size.x)
	var h := int(cadre.size.y)
	var data := PackedFloat32Array()
	data.resize(w * h * 2)
	data.fill(100000.)
	var proj := Vector2(1., chemin.projection_y)
	var portee: float = chemin.largeur * .5 / absf(chemin.scale.x) + 35.
	for c: Curve2D in chemin.courbes():
		if not c or c.point_count < 2:
			erreurs.append("Voie incomplète.")
			continue
		var trace := c.tessellate(7, 4.0)
		for i in range(1, trace.size()):
			var a := trace[i - 1] - cadre.position
			var b := trace[i] - cadre.position
			var zone := Rect2(a, b - a).abs().grow(portee)
			a /= proj
			b /= proj
			for y in range(maxi(0, floori(zone.position.y)), mini(h, ceili(zone.end.y))):
				for x in range(maxi(0, floori(zone.position.x)), mini(w, ceili(zone.end.x))):
					var p := Vector2(x + .5, y + .5) / proj
					var d := p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, a, b))
					var j := (y * w + x) * 2
					data[j] = minf(data[j], d)
	# L'empreinte visuelle d'un socle est une ellipse, différente de la portée de jeu.
	var rayon := 54. / absf(chemin.scale.x)
	for id in supports:
		var s: Vector2 = supports[id] - cadre.position
		var zone := Rect2(s, Vector2.ZERO).grow(2.4 * rayon)
		for y in range(maxi(0, floori(zone.position.y)), mini(h, ceili(zone.end.y))):
			for x in range(maxi(0, floori(zone.position.x)), mini(w, ceili(zone.end.x))):
				var v := (Vector2(x + .5, y + .5) - s) / Vector2(rayon, rayon * .59)
				var j := (y * w + x) * 2 + 1
				data[j] = minf(data[j], v.length_squared())
	return Image.create_from_data(w, h, false, Image.FORMAT_RGF, data.to_byte_array())


## Rabat la lèvre en douceur quand une voie longe le pied d'un socle.
## Les transitions sont plus larges que les colonnes pour éviter les encoches.
func _degagement(d: Image) -> Image:
	var w := d.get_width() / 4
	var h := d.get_height() / 4
	var libre := Image.create_empty(w, h, false, Image.FORMAT_RF)
	libre.fill(Color(1, 0, 0))
	var rayon := 54. / absf(chemin.scale.x)
	var bord: float = chemin.largeur * .5 / absf(chemin.scale.x)
	for id in supports:
		var s: Vector2 = supports[id] - cadre.position
		var espace := 21.
		for dx in [-.82, 0., .82]:
			var px := int(s.x + rayon * dx)
			if px < 0 or px >= d.get_width():
				continue
			var debut := s.y + rayon * .63 * sqrt(1. - dx * dx)
			for j in 21:
				var py := int(debut + j)
				if py >= 0 and py < d.get_height() and d.get_pixel(px, py).r < bord * bord:
					espace = minf(espace, float(j))
					break
		if espace >= 20.:
			continue
		var zone := Rect2(s / 4., Vector2.ZERO).grow(43.)
		for y in range(maxi(0, floori(zone.position.y)), mini(h, ceili(zone.end.y))):
			for x in range(maxi(0, floori(zone.position.x)), mini(w, ceili(zone.end.x))):
				var r := (Vector2(x + .5, y + .5) * 4. - s - Vector2(0, rayon * .75)) / Vector2(164., 49.)
				var hauteur := lerpf(maxf(0., espace - 2.) / 20., 1., smoothstep(.21, 1., r.length()))
				libre.set_pixel(x, y, Color(minf(hauteur, libre.get_pixel(x, y).r), 0, 0))
	return libre


func sol(coupes: PackedVector3Array, palette: Dictionary) -> void:
	if coupes.size() < 2 or coupes.size() > 24:
		erreurs.append("Le shader du sol accepte de 2 à 24 coupes.")
		return
	for i in range(1, coupes.size()):
		if coupes[i].x <= coupes[i - 1].x:
			erreurs.append("Les coupes du biome doivent progresser de gauche à droite.")
			return
	var surface := ColorRect.new()
	surface.position = cadre.position
	surface.size = cadre.size
	var mat := ShaderMaterial.new()
	mat.shader = Sol
	mat.set_shader_parameter("cadre", Vector4(cadre.position.x, cadre.position.y, cadre.size.x, cadre.size.y))
	mat.set_shader_parameter("rayon", chemin.largeur * .5 / absf(chemin.scale.x))
	var d := _distances()
	mat.set_shader_parameter("distances", ImageTexture.create_from_image(d))
	mat.set_shader_parameter("libre", ImageTexture.create_from_image(_degagement(d)))
	mat.set_shader_parameter("profils", ImageTexture.create_from_image(_profils()))
	mat.set_shader_parameter("nombre", _cretes.size())
	mat.set_shader_parameter("coupes", coupes.size())
	coupes.resize(24)
	mat.set_shader_parameter("limite", coupes)
	for cle in palette:
		var c: Color = palette[cle]
		mat.set_shader_parameter(cle, Vector3(c.r, c.g, c.b))
	surface.material = mat
	add_child(surface)
	move_child(surface, 0)
