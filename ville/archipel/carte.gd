extends Node2D
## La carte partage le repère du HUD. Sa transformation n’affecte jamais le terrain de combat.

signal zoom_modifie

const DONNEES := preload("res://ville/archipel/archipel.tres")
const DESSIN := preload("res://ville/archipel/illustrations.gd")
const NAVETTES := preload("res://ville/archipel/navettes.gd")
const NETTETE := preload("res://ville/archipel/nettete.gdshader")
const DUREE_ROUE := 0.145
const ECRAN := Rect2(0, 0, 1920, 1080)
const ZONE := Rect2(0, 104, 1920, 846)
const MONDE := Rect2(0, 0, 2000, 1125)
const PORT := Rect2(335, 170, 1330, 755)
const OMBRE := Color(0.114, 0.122, 0.377, 0.24)

var plan: Dictionary = DONNEES.plan
var iles: Array[Dictionary] = []
var sites: Dictionary[String, Dictionary] = {}
var palier: Dictionary
var pinceau := DESSIN.new()
var lieux := {}
var centre := Vector2.ZERO
var zoom := 1.0
var cadre := PORT
var zone_visible := ZONE
var draw_sky := true
var draw_planet := true
var _ville: CityState
var _collection: SkinCollection
var _commandes := []
var _navettes: NAVETTES
var _masques := {}
var _depart_roue := Transform2D.IDENTITY
var _arrivee_roue := Transform2D.IDENTITY
var _temps_roue := DUREE_ROUE
var _recadrer := false

static func expression_bonheur(total: int) -> Dictionary:
	for expression in DONNEES.plan.bonheur.paliers:
		if expression.min <= total and total <= expression.max:
			return expression
	return {}

func _ready() -> void:
	for ile in plan.iles:
		for site in ile.sites:
			sites[site.id] = site
	pinceau.init(DONNEES.svg, plan.assets)
	var filtre := ShaderMaterial.new()
	filtre.shader = NETTETE
	material = filtre
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_navettes = NAVETTES.new()
	_navettes.pinceau = pinceau
	add_child(_navettes)
	get_viewport().size_changed.connect(queue_redraw)
	set_process(false)

func _exit_tree() -> void:
	pinceau.fermer()

func _process(delta: float) -> void:
	if _temps_roue < DUREE_ROUE:
		_temps_roue = minf(_temps_roue + delta, DUREE_ROUE)
		var progression := 1.0 - pow(1.0 - _temps_roue / DUREE_ROUE, 3.0)
		transform = _depart_roue.interpolate_with(_arrivee_roue, progression)
		zoom_modifie.emit()
		_recadrer = true
	if pinceau.avancer(delta) or _recadrer:
		queue_redraw()
		_recadrer = false
	set_process(pinceau.en_cours() or _temps_roue < DUREE_ROUE)

func configurer(ville: CityState, collection: SkinCollection) -> void:
	var precedent := cadre
	_ville = ville
	_collection = collection
	cadre = PORT if ville.islands.size() == 1 else MONDE
	lieux.clear()
	palier = expression_bonheur(ville.happiness.total)
	iles.clear()
	for ile in plan.iles:
		if ile.id not in ville.happiness.islands:
			continue
		iles.append(ile)
		var k := float(ile.scale)
		for s in ile.sites:
			var pied := Vector2(ile.x, ile.y) + k * Vector2(s.x, s.y)
			var taille := k * Vector2(s.drawWidth, s.drawHeight)
			lieux[s.id] = {"pied": pied, "taille": taille, "ile": ile.id}
	_composer()
	if precedent != cadre or centre == Vector2.ZERO:
		ensemble()
	queue_redraw()

func cle_batiment(id: String, apercu := false) -> String:
	var site: Dictionary = sites[id]
	if not apercu and id not in _ville.built:
		return site.ruine
	if site.has("skins"):
		var categorie: String = CityState.STRATEGIC.find_key(id)
		var choix := _collection.current(categorie)
		return site.skins.get(choix.get_slice("_", 1), site.construit)
	return site.construit

# Seuls les portraits sont recadrés. La carte et ses masques conservent les marges du pack.
func portrait(cle: String) -> Texture2D:
	return pinceau.base(cle + "#portrait")

func sky_texture() -> Texture2D:
	return pinceau.base("decor/ciel")

func planet_texture() -> Texture2D:
	return pinceau.base(palier.cle) if not palier.is_empty() else null

func planet_screen_rect(origin_xform: Transform2D) -> Rect2:
	if _commandes.is_empty():
		return Rect2()
	var r: Rect2 = _commandes[0].cadre
	return Rect2(origin_xform * r.position, origin_xform.basis_xform(r.size).abs())

func zone_interface(zone: Rect2) -> void:
	if zone_visible == zone:
		return
	zone_visible = zone
	placer(centre, zoom)

func ensemble() -> void:
	placer(cadre.get_center(), 1.0)

func cadrer_ile(id: String) -> void:
	for ile in iles:
		if ile.id == id:
			var dimensions := Vector2(ile.width, ile.height) * float(ile.scale)
			var vue := Rect2(Vector2(ile.x, ile.y), dimensions)
			# Au pied du Cap, garder le quai au-dessus des commandes du bas.
			for quai in _navettes.escales:
				if _navettes.escales[quai] == id:
					vue = vue.merge(NAVETTES.PONTONS.cadre(quai).grow(24))
			_cadrer(vue.get_center(), vue.size)
			return

func foyer(id: String) -> Vector2:
	var s: Dictionary = sites[id]
	var hauteur := float(s.largeur) * (1.04 if id == "port-1" else 0.39)
	return lieux[id].pied - Vector2(0, hauteur * lieux[id].taille.y / s.drawHeight)

func cadrer_lieu(id: String) -> void:
	if id in lieux:
		_cadrer(foyer(id), Vector2(265, 225).max(lieux[id].taille * 1.62))

func _cadrer(cible: Vector2, dimensions: Vector2) -> void:
	var ratio := zone_visible.size / dimensions
	placer(cible, minf(ratio.x, ratio.y) / _ajustement())

func _ajustement() -> float:
	var ratio := zone_visible.size / cadre.size
	return minf(ratio.x, ratio.y)

func placer(cible: Vector2, facteur: float) -> void:
	_temps_roue = DUREE_ROUE
	zoom = clampf(facteur, 1.0, plan.zoomMax)
	scale = Vector2.ONE * (_ajustement() * zoom)
	# Laisser une marge de ciel autour des îles de bordure pour dégager les commandes.
	var marge := Vector2(220, 100) * clampf(zoom - 1.0, 0.0, 1.0)
	var bords := ((zone_visible.size / _ajustement() - zone_visible.size / scale) * 0.5 + marge).min(cadre.size * 0.48)
	centre = cible.clamp(cadre.get_center() - bords, cadre.get_center() + bords)
	position = zone_visible.get_center() - centre * scale
	# Laisser la transition positionner la caméra avant le premier dessin.
	_recadrer = true
	set_process(true)

func zoomer(facteur: float, point: Vector2, ancre: Vector2) -> void:
	var futur := clampf(facteur, 1.0, plan.zoomMax)
	placer(ancre - (point - zone_visible.get_center()) / (_ajustement() * futur), futur)

func molette(facteur: float, point: Vector2) -> void:
	# Cumuler les crans sur la cible, puis repartir du cadrage réellement affiché.
	if is_equal_approx(zoom, clampf(facteur, 1.0, plan.zoomMax)):
		return
	_depart_roue = transform
	zoomer(facteur, point, monde(point))
	_arrivee_roue = transform
	transform = _depart_roue
	_temps_roue = 0.0

func interrompre_roue() -> void:
	# Un glissement reprend exactement la position de la carte sous la souris.
	if _temps_roue > 0.0 and _temps_roue < DUREE_ROUE:
		placer(monde(zone_visible.get_center()), scale.x / _ajustement())

func monde(p: Vector2) -> Vector2:
	return (p - position) / scale

func ecran(p: Vector2) -> Vector2:
	return position + p * scale

# Liste de dessin partagée par le rendu et la sélection. Les positions des
# accessoires sont relatives à l’île, comme celles de leurs bâtiments.
func _element(cle: String, cadre: Rect2, z: float, id: String = "", ombre := Rect2(), opacity := 1.0, sol := false) -> Dictionary:
	return {"cle": cle, "cadre": cadre, "z": z, "id": id, "ombre": ombre, "opacity": opacity, "sol": sol}

func _composer() -> void:
	_commandes.clear()
	var faits := _ville.built
	var expression: String = palier.cle
	var espace := Rect2(445, 215, 247, 181) if iles.size() == 1 else Rect2(667, 17, 282, 207)
	_commandes.append(_element(expression, espace, 0))
	for ile in iles:
		var k := float(ile.scale)
		var coin := Vector2(ile.x, ile.y)
		var fond := Rect2(coin, Vector2(ile.width, ile.height) * k)
		var elements := []
		for s in ile.sites:
			var p: Dictionary = lieux[s.id]
			var taille: Vector2 = p.taille
			var pied: Vector2 = p.pied
			var pivot := Vector2(s.pivotRelatif[0], s.pivotRelatif[1])
			var ombre := Rect2(pied + Vector2(3 * k, -0.018 * taille.y),
					Vector2(s.largeur * 0.516 * k, maxf(3 * k, taille.x * 0.053)))
			elements.append(_element(cle_batiment(s.id), Rect2(pied - taille * pivot, taille), s.z, s.id, ombre))
		var vie: float = float(_ville.happiness.islands[ile.id].count) / ile.sites.size()
		if vie < 1:
			_commandes.append(_element(ile.abandon, fond, -2, "", Rect2(), 1, true))
		if vie > 0:
			_commandes.append(_element(ile.sol, fond, -2, "", Rect2(), vie, true))
		if ile.id == "port":
			for m in plan.mobilier:
				var cle: String = m.key + ("-construit" if m.id in faits else "-ruine")
				elements.append(_element(cle, Rect2(m.x, m.y, m.w, m.h), m.z - ile.y, m.id))
		for d in ile.accessoires:
			var cle: String = d.construit if d.id in faits else d.ruine
			if cle.is_empty():
				continue
			var pied := coin + k * Vector2(d.x, d.y)
			var w := float(d.width) * k
			var ombre := Rect2(pied + Vector2(k, -w * 0.015), Vector2(0.45, 0.072) * w)
			var pivot := Vector2(d.pivotRelatif[0], d.pivotRelatif[1])
			elements.append(_element(cle, Rect2(pied - w * pivot, Vector2(w, w)), d.z, d.id, ombre))
		for p in ile.personnes:
			if p.id in faits:
				var pied := coin + k * Vector2(p.x, p.y)
				var w := float(p.width) * k
				var ombre := Rect2(pied + Vector2(k * 2, 0), Vector2(0.45, 0.101) * w)
				var rect := Rect2(pied - w * Vector2(0.46, 1.11), Vector2(1, 1.2) * w)
				elements.append(_element("decor/pilote-" + str(int(p.variant)), rect, p.z, p.id, ombre))
		elements.sort_custom(func(a, b): return a.z < b.z)
		_commandes.append_array(elements)
	_navettes.configurer(plan.navettes, _ville)
	for navette in _navettes.flotte:
		_commandes.append(navette.dessin)

func _opaque(cle: String, uv: Vector2) -> bool:
	# La verrière teintée par navettes.gdshader complète le masque du SVG.
	if cle.begins_with("decor/navette-") and uv.y < 0.39:
		var vitre := (uv * Vector2(240, 110) - Vector2(118, 46)) / Vector2(51, 36)
		if vitre.length_squared() <= 1.0:
			return true
	if not _masques.has(cle):
		var img: Image = pinceau.rasteriseur(cle, 384 if cle.ends_with("/sol") or cle.ends_with("/sol-abandon") else 160)
		var mask := BitMap.new()
		mask.create_from_image_alpha(img, 0.14)
		_masques[cle] = mask
	var masque: BitMap = _masques[cle]
	var taille := masque.get_size()
	var pos := Vector2i(uv * Vector2(taille))
	return masque.get_bitv(pos.clamp(Vector2i.ZERO, taille - Vector2i.ONE))

func cible(ecran_point: Vector2) -> String:
	var point := monde(ecran_point)
	for n in range(_commandes.size() - 1, -1, -1):
		var d: Dictionary = _commandes[n]
		var r: Rect2 = d.cadre
		if not r.has_point(point):
			continue
		if (d.id != "" or d.sol) and _opaque(d.cle, (point - r.position) / r.size):
			if d.sol:
				return "ile_" + d.cle.get_slice("/", 0)
			return "lieu_" + d.id
	return ""

func _routes() -> void:
	for i in iles:
		if not i.has("route"):
			continue
		var p: Array = i.route
		var a := Vector2(p[0], p[1])
		var b := Vector2(p[2], p[3])
		var c := Vector2(p[4], p[5])
		var d := Vector2(p[6], p[7])
		var dernier := a
		for index in range(1, 301):
			var pos := a.bezier_interpolate(b, c, d, index / 300.0)
			if pos.distance_squared_to(dernier) >= 305:
				draw_circle(pos, 2.4, Color(1, 1, 1, 0.91), true, -1, true)
				dernier = pos

func _draw() -> void:
	if not _ville:
		return
	var size := get_viewport_rect().size
	var margin := HudLayout.margins(size)
	var vue := Rect2(monde(-margin), size / scale)
	var densite := get_screen_transform().get_scale().x
	var cible := _ajustement() * zoom
	var finale := Rect2(centre - (zone_visible.get_center() + margin) / cible, size / cible)
	pinceau.prevoir(_commandes, finale, minf(10.0, densite * cible / scale.x))
	set_process(pinceau.en_cours() or _temps_roue < DUREE_ROUE)
	pinceau.debut(vue, minf(10.0, densite))
	if draw_sky:
		pinceau.ciel(self, vue)
	_routes()
	_navettes.rafraichir()
	for i in _commandes.size():
		if i == 0 and not draw_planet:
			continue
		var d: Dictionary = _commandes[i]
		if d.has("largeur_mobile"):
			continue
		var r: Rect2 = d.cadre
		# La promenade passe derrière le phare et sa balustrade.
		if d.cle == "port/01-phare-construit" and "phare" in _navettes.escales:
			NAVETTES.PONTONS.dessiner(self, "phare")
		if not vue.intersects(r.grow(5)):
			continue
		var ombre: Rect2 = d.ombre
		if ombre.size.x > 0:
			draw_set_transform(ombre.position, 0, ombre.size)
			draw_circle(Vector2.ZERO, 1.0, OMBRE)
			draw_set_transform(Vector2.ZERO)
		if d.sol:
			pinceau.terrain(self, d.cle, r, d.opacity)
		else:
			pinceau.sprite(self, d.cle, r)

func _rapport(zone: Rect2) -> float:
	var rapport := zone.size / cadre.size
	return minf(rapport.x, rapport.y)

func depuis_apercu(point: Vector2, zone: Rect2) -> Vector2:
	return cadre.get_center() + (point - zone.get_center()) / _rapport(zone)

func apercu(canvas: CanvasItem, zone: Rect2, alpha := 1.0) -> void:
	var k := _rapport(zone)
	var depart := zone.get_center() - cadre.get_center() * k
	for d in _commandes:
		var cle: String = d.cle
		if not d.sol and not cle.begins_with("decor/planete-"):
			if cle.begins_with("decor/") or cle.begins_with("details/"):
				continue
		var r: Rect2 = d.cadre
		canvas.draw_texture_rect(pinceau.base(cle), Rect2(depart + r.position * k, r.size * k), false, Color(1, 1, 1, d.opacity * alpha))
	var vue := Rect2(monde(zone_visible.position), zone_visible.size / scale).intersection(cadre)
	var rect := Rect2(depart + vue.position * k, vue.size * k)
	canvas.draw_rect(rect, Color(Color("ffdf4922"), 0.133 * alpha))
	canvas.draw_rect(rect, Color(Color("260e4e"), alpha), false, 5)
	canvas.draw_rect(rect, Color(Color("ffe145"), alpha), false, 3)
