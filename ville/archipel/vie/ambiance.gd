extends RefCounted

const HABITANTS := preload("res://ville/archipel/vie/habitants.gd")
const MECANISMES := preload("res://ville/archipel/vie/mecanismes.gd")
const PERIODE := 1.0 / 30.0
const DISTANCE_SALUT := {"gare": 221., "phare": 275.}

var habitants := HABITANTS.new()
var mecanismes := MECANISMES.new()
var temps := 0.
var _horloge := 0.
var _prochaine_image := PERIODE
var _batiments: Array[Dictionary] = []
var _pilotes: Array[Dictionary] = []
var _departs: Dictionary = {}
var _planete: Dictionary
var _orbite: Rect2


func configurer(commandes: Array, faits: PackedStringArray, actif: bool) -> void:
	for id in _departs.keys():
		if id not in faits:
			_departs.erase(id)
	_batiments.clear()
	_pilotes.clear()
	_planete = commandes[0]
	_orbite = _planete.cadre
	for d in commandes:
		if d.has("habitant"):
			var h := HABITANTS.Promeneur.new(d)
			if d.id == "port-5" and "port-4" not in faits:
				h.trajet = Vector2.ZERO
				h.duree = 0.
			if d.id in _departs:
				h.depart = _departs[d.id]
			d.pilote = h
			_pilotes.append(d)
			h.avancer(d, temps)
		elif d.get("batiment", false):
			_batiments.append(d)
	_placement_planete()
	if actif:
		activer()


func activer() -> void:
	mecanismes.configurer(_batiments)


func arrivee(id: String) -> void:
	_departs[id] = temps
	for d in _pilotes:
		if d.id == id:
			d.pilote.depart = temps
			d.pilote.avancer(d, temps)


func saluer(id: String) -> void:
	for d in _pilotes:
		if d.id == id:
			d.pilote.reponse = temps + .27 * (d.habitant - 1)


func _accueil(flotte: Array) -> void:
	for n in flotte:
		if n.destination.is_empty():
			continue
		if n.temps > 1.5 and n.duree - n.temps > 1.8:
			continue
		var point: Vector2 = n.dessin.cadre.get_center()
		# La passerelle de la gare et la promenade du phare sont plus longues.
		var quai: String = n.escale if n.temps <= 1.5 else n.destination
		var rayon: float = DISTANCE_SALUT.get(quai, 145.)
		for d in _pilotes:
			var h: HABITANTS.Promeneur = d.pilote
			if temps - h.reponse < 4. or point.distance_squared_to(d.ombre.position) > rayon * rayon:
				continue
			h.reponse = temps + h.phase * .084


func avancer(delta: float, flotte: Array) -> bool:
	if not mecanismes.pret():
		mecanismes.avancer(temps)
	# Conserver la fraction de trame en plus sur les écrans à fréquence variable.
	_horloge += delta
	if _horloge + .00001 < _prochaine_image:
		return false
	temps = _horloge
	_prochaine_image = PERIODE * (floor((temps + .00001) / PERIODE) + 1.)
	_accueil(flotte)
	for d in _pilotes:
		d.pilote.avancer(d, temps)
	_placement_planete()
	return true


func _placement_planete() -> void:
	var r := _orbite
	r.position += Vector2(3.2 * sin(temps * .66), 7.2 * sin(temps * 1.04))
	_planete.cadre = r
