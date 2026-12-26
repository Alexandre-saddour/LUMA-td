extends RefCounted
## Chaque indice termine un calque du plan de reconstruction. Le reste du
## dessin est conservé dans son ordre de peinture (ex. toit devant la roue).
const DECOUPE := preload("res://ville/archipel/pieces_reconstruction.gd")
const COTE := 512
const FINS := {
	"port-2": [2, 3, 4, 5, 6, 7, 8, 9, 10],
	"port-3": [0],
	"port-6": [0],
	"port-7": [8],
	"port-8": [7],
	"port-9": [5],
	"port-10": [9],
	"port-11": [3, 4, 7],
	"port-12": [0],
	"port-16": [8],
	"port-20": [8],
	"ecume-6": [4, 5],
	"alizes-1": [5, 6],
	"alizes-5": [0, 1],
	"alizes-6": [0],
	"petales-2": [7],
	"petales-4": [5, 6, 7],
	"petales-6": [8],
	"veille-1": [4, 5],
	"veille-6": [3, 5, 6, 7]
}


class Mecanisme:
	var id: String
	var cle: String
	var couches: Array[DECOUPE.Piece]
	var masques: Array[BitMap] = []
	var debut := 0.

	func _init(d: Dictionary) -> void:
		id = d.id
		cle = d.cle

	func groupes() -> Array:
		if id == "port-8" and not cle.ends_with("-construit"):
			return [8]
		if id == "port-6":
			if cle.ends_with("-lagon"):
				return [4, 5]
			if cle.ends_with("-canopee"):
				return [3, 4]
		return FINS[id]

	func preparer() -> void:
		couches = DECOUPE.preparer(id, cle, groupes(), COTE)
		for p in couches:
			masques.append(p.masque if p.masque else DECOUPE.PREPARATIONS.masque(p.image))


static func anime(id: String, cle: String) -> bool:
	return id in FINS and (id != "port-10" or cle.ends_with("-construit")) \
			and (id != "port-6" or not cle.ends_with("-eclipse"))


var _actifs: Dictionary[String, Mecanisme] = {}
var _file: Array[Mecanisme] = []
var _courant: Mecanisme
var _tache := -1
var _conserver := false


func configurer(batiments: Array[Dictionary]) -> void:
	_file.clear()
	_conserver = false
	var precedents := _actifs
	_actifs = {}
	for d in batiments:
		if not anime(d.id, d.cle):
			continue
		if d.cle in precedents:
			_actifs[d.cle] = precedents[d.cle]
		elif _courant and d.cle == _courant.cle:
			_conserver = true
		else:
			_file.append(Mecanisme.new(d))


func pret() -> bool:
	return _file.is_empty() and _tache < 0


# Une seule conversion en vol. Le fil principal ne récupère que des images
# terminées et ne crée jamais plus d'un ensemble de textures par trame.
func avancer(temps: float) -> void:
	if _tache >= 0:
		if not WorkerThreadPool.is_task_completed(_tache):
			return
		WorkerThreadPool.wait_for_task_completion(_tache)
		_tache = -1
		if _conserver:
			for p in _courant.couches:
				p.texture = ImageTexture.create_from_image(p.image)
				p.image = null
			_courant.debut = temps
			_actifs[_courant.cle] = _courant
		_courant = null
	if not _file.is_empty():
		_conserver = true
		_courant = _file.pop_front()
		_tache = WorkerThreadPool.add_task(_courant.preparer, false, "Vie de " + _courant.id)


func suspendre() -> void:
	# Conserver la référence au travail en cours jusqu'à sa fin. Le fil
	# principal libérera ses images sans les envoyer à la carte graphique.
	_actifs.clear()
	_file.clear()
	_conserver = false


func fermer() -> void:
	if _tache >= 0:
		WorkerThreadPool.wait_for_task_completion(_tache)
		_tache = -1
		_courant = null
	suspendre()


func disponible(cle: String) -> bool:
	return cle in _actifs and not _actifs[cle].couches.is_empty()


# Les ailes, la nacelle et les autres silhouettes déplacées restent cliquables.
func opaque(d: Dictionary, point: Vector2, temps: float) -> bool:
	var m: Mecanisme = _actifs[d.cle]
	var local: Vector2 = (point - d.cadre.position) * (200. / d.cadre.size.x)
	for j in m.couches.size():
		var p := m.couches[j]
		var repos := _pose(m.id, p.indice, p.cadre, temps - m.debut, m.cle).affine_inverse() * local
		if not p.cadre.has_point(repos):
			continue
		var uv: Vector2 = (repos - p.cadre.position) / p.cadre.size
		var taille := m.masques[j].get_size()
		if m.masques[j].get_bitv(Vector2i(uv * Vector2(taille)).min(taille - Vector2i.ONE)):
			return true
	return false


func dessiner(c: CanvasItem, d: Dictionary, temps: float) -> bool:
	var m: Mecanisme = _actifs.get(d.cle)
	if not m or m.couches.is_empty():
		return false
	var t := temps - m.debut
	var k: float = d.cadre.size.x / 200.
	var base := Transform2D(0., Vector2.ONE * k, 0., d.cadre.position)
	for p in m.couches:
		var pose := _pose(m.id, p.indice, p.cadre, t, m.cle)
		c.draw_set_transform_matrix(base * pose)
		c.draw_texture_rect(p.texture, p.cadre, false)
	c.draw_set_transform(Vector2.ZERO)
	return true


# Pivots dans le repère 200 x 200 des illustrations.
func _pose(id: String, i: int, r: Rect2, t: float, cle := "") -> Transform2D:
	var pivot := r.get_center()
	var decal := Vector2.ZERO
	var angle := 0.
	var taille := Vector2.ONE
	match id:
		"alizes-1":
			if i != 6:
				return Transform2D.IDENTITY
			pivot = Vector2(100, 81.2)
			angle = t * .87 + .28 * sin(.89 * t)
		"ecume-6":
			if i != 5:
				return Transform2D.IDENTITY
			pivot = Vector2(130, 129.2)
			angle = -t * .62
		"port-10":
			if i != 10:
				return Transform2D.IDENTITY
			angle = t * .98 + .15 * sin(t * 3.)
		"port-11":
			if i != 4 and i != 8:
				return Transform2D.IDENTITY
			pivot = Vector2(146, 36)
			var cycle := fposmod(t, 9.)
			var levee := smoothstep(.85, 3.8, cycle) - smoothstep(5., 7.9, cycle)
			angle = (.068 + .045 * levee) * sin(2.22 * t)
			if i == 4:
				taille.y -= levee * .31
			else:
				decal = Vector2(0, -23 * levee).rotated(angle)
		"alizes-6":
			if i == 0:
				return Transform2D.IDENTITY
			pivot = Vector2(100, 174)
			angle = .068 * sin(.94 * t)
			decal = Vector2(5 * sin(.84 * t), -12. + 10. * cos(1.34 * t))
		"alizes-5":
			if i != 1:
				return Transform2D.IDENTITY
			pivot = Vector2(126, 51)
			angle = .19 * sin(3.21 * t) + .06 * sin(7. * t)
			taille.x = .94 + .085 * sin(t * 4.5)
		"port-3", "port-12":
			if i != 0:
				return Transform2D.IDENTITY
			pivot = Vector2(r.position.x + 3, r.end.y)
			taille.x = .91 + .105 * sin(4.21 * t + id.hash() % 5) + .043 * sin(7.5 * t)
			taille.y = 1. + .037 * sin(5.3 * t)
		"port-6":
			var fanion := 5 if cle.ends_with("-lagon") else (4 if cle.ends_with("-canopee") else 0)
			if i != fanion:
				return Transform2D.IDENTITY
			pivot = Vector2(r.position.x + 3, r.end.y)
			taille.x = .91 + .105 * sin(4.21 * t + id.hash() % 5) + .043 * sin(7.5 * t)
			taille.y = 1. + .037 * sin(5.3 * t)
		"port-8":
			if i <= 7 or r.size.x > 115:
				return Transform2D.IDENTITY
			angle = .09 * sin(2.75 * t)
			decal.y = -5. + 7. * cos(2.74 * t)
		"port-2":
			if i < 3 or i > 10:
				return Transform2D.IDENTITY
			var u := clampf((fposmod(t, 12.3) - .19 * (i - 3) - 2.) / .51, 0., 1.)
			decal.y = -7. * sin(PI * u)
			angle = .13 * sin(TAU * u)
		"port-7", "port-9":
			if i != (9 if id == "port-7" else 6):
				return Transform2D.IDENTITY
			var u := clampf(fposmod(t, 10.8) / 2.8, 0., 1.)
			angle = .21 * sin(TAU * u)
			decal = Vector2(6. * sin(TAU * u), -10. * sin(PI * u) ** 2)
		"port-16":
			if i != 9:
				return Transform2D.IDENTITY
			pivot.y = r.position.y
			angle = .23 * sin(2.86 * t)
		"port-20":
			if i != 9:
				return Transform2D.IDENTITY
			angle = .13 * sin(3.6 * t)
			decal.y = -8. * absf(sin(3.6 * t))
		"petales-2":
			if i != 8:
				return Transform2D.IDENTITY
			angle = .26 * sin(2.76 * t)
		"petales-4":
			if i not in [6, 7]:
				return Transform2D.IDENTITY
			var phase := t * (1.9 if i == 6 else 2.4) + i
			decal = Vector2(20 * sin(phase), 11 * sin(phase * 2.) + 13 * cos(phase * .65))
			angle = .23 * cos(phase * 2.)
		"petales-6":
			if i != 9:
				return Transform2D.IDENTITY
			var vol := sin(clampf(fposmod(t, 9.7) / 6.7, 0., 1.) * PI) ** 2
			decal = Vector2(42 * sin(t * 1.83), -24. + 12 * cos(t * 3.68)) * vol
			angle = .3 * cos(t * 2.) * vol
			taille.x = 1. - (.10 + .58 * vol) * sin(t * 9.3) ** 2
		"veille-1":
			if i != 5:
				return Transform2D.IDENTITY
			pivot = Vector2(97, 81)
			var u := fposmod(t, 13.)
			angle = .18 * smoothstep(.35, 2.7, u) - .46 * smoothstep(4., 7.5, u) + .28 * smoothstep(10., 12.8, u)
		"veille-6":
			if i == 5:
				taille.x = 1. + .78 * sin(t * 1.32)
			elif i == 6:
				taille.y = 1. + .55 * sin(t * 1.32)
			elif i == 7:
				angle = .37 * sin(t * 1.32)
			else:
				return Transform2D.IDENTITY
	var intensite := smoothstep(0., .6, t)
	var pose := Transform2D(angle * intensite, Vector2.ONE.lerp(taille, intensite), 0., pivot + decal * intensite)
	return pose.translated_local(-pivot)
