@tool
extends RefCounted
## Champ de distance approché, exprimé en demi-largeurs de piste.
## Les courbes sont tracées ensemble à chaque passe pour obtenir leur union,
## y compris dans les boucles et à la confluence de plusieurs portails.
const PASSES := 24
const INTERIEUR := 0.4
const EXTERIEUR := 2.6

## Une illustration de la piste ne reste valable que pour les Bézier et la
## largeur projetée dont elle est issue, y compris après rechargement du jeu.
static func signature(courbes: Array[Curve2D], largeur: float, projection: float) -> int:
	return ("%.4f|%.4f|%s" % [largeur, projection, _trace(courbes, projection)]).hash()

static func _trace(courbes: Array[Curve2D], projection: float) -> String:
	var trace := ""
	for courbe in courbes:
		if not courbe or courbe.point_count < 2:
			continue
		var precedent := courbe.get_point_position(0)
		trace += "M%.4f %.4f" % [precedent.x, precedent.y / projection]
		for i in range(1, courbe.point_count):
			var p := courbe.get_point_position(i)
			var a := precedent + courbe.get_point_out(i - 1)
			var b := p + courbe.get_point_in(i)
			trace += "C%.4f %.4f %.4f %.4f %.4f %.4f" % [a.x, a.y / projection, b.x, b.y / projection, p.x, p.y / projection]
			precedent = p
	return trace

static func calculer(courbes: Array[Curve2D], largeur: float, projection: float, cadre: Rect2) -> Image:
	var trace := _trace(courbes, projection)
	if trace.is_empty():
		return null
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%d %d %d %d">' % [
		cadre.size.x, cadre.size.y, cadre.position.x, cadre.position.y, cadre.size.x, cadre.size.y]
	svg += '<g transform="scale(1 %.6f)" stroke-linecap="round" stroke-linejoin="round" fill="none">' % projection
	for i in PASSES:
		var diametre := largeur * lerpf(EXTERIEUR, INTERIEUR, (i + 0.5) / PASSES)
		var valeur := roundi(255.0 * (i + 1) / PASSES)
		svg += '<path d="%s" stroke="#%02x0000" stroke-width="%.4f"/>' % [trace, valeur, diametre]
	var image := Image.new()
	if image.load_svg_from_string(svg + "</g></svg>") != OK:
		push_error("Échec du calcul de l’empreinte du terrain")
		return null
	image.convert(Image.FORMAT_R8)
	image.generate_mipmaps()
	return image

static func cadre_pour(courbes: Array[Curve2D], largeur: float) -> Rect2:
	var cadre := Rect2()
	for c in courbes:
		if c == null or c.point_count < 2:
			continue
		if not cadre.has_area():
			cadre = Rect2(c.get_point_position(0), Vector2.ONE)
		for p in c.get_baked_points():
			cadre = cadre.expand(p)
	cadre = cadre.grow(ceilf(largeur * EXTERIEUR * 0.5) + 2.0)
	return Rect2(cadre.position.floor(), cadre.size.ceil() + Vector2.ONE)
