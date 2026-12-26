extends Node2D
## La carte partage le repère du HUD. Sa transformation n’affecte jamais le terrain de combat.

signal zoom_modifie
signal debut_chantier(son: AudioStreamWAV, temps: float)
signal fin_chantier

const DONNEES := preload("res://ville/archipel/archipel.tres")
const PREPARATIONS := preload("res://ville/archipel/preparations.gd")
const DESSIN := preload("res://ville/archipel/illustrations.gd")
const NAVETTES := preload("res://ville/archipel/navettes.gd")
const POINTILLES := preload("res://ville/archipel/pointilles.gd")
const PAYSAGE := preload("res://ville/archipel/vie/paysage.gd")
const ACTIVITES := preload("res://ville/archipel/vie/activites.gd")
const AMBIANCE := preload("res://ville/archipel/vie/ambiance.gd")
const NETTETE := preload("res://ville/archipel/nettete.gdshader")
const PROMENEURS := preload("res://ville/archipel/vie/habitants.gdshader")
const RECONSTRUCTION := preload("res://ville/archipel/reconstruction.gd")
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
var recouverte := false
var _ruines: Node2D
var _vue_ruines := Rect2()
var _port_vide := false
var _filtre := ShaderMaterial.new()
var _filtre_habitants := ShaderMaterial.new()
var _ville: CityState
var _collection: SkinCollection
var _commandes := []
var _navettes: NAVETTES
var ambiance := AMBIANCE.new()
var _routes := POINTILLES.new()
var _pointilles := PackedVector2Array()
var _derniere_vue := Rect2()
var _densite := 0.0
var _masques := {}
var _depart_roue := Transform2D.IDENTITY
var _arrivee_roue := Transform2D.IDENTITY
var _temps_roue := DUREE_ROUE
var _duree_roue := DUREE_ROUE
var _recadrer := false
var chantier: RECONSTRUCTION
var _chargement: RECONSTRUCTION
var _apres_batiment := 0
var _retour_zoom := 0.0
var _retour_centre := Vector2.ZERO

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
	_filtre.shader = NETTETE
	_filtre_habitants.shader = PROMENEURS
	material = _filtre
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ruines = Node2D.new()
	_ruines.material = _filtre
	_ruines.hide()
	_ruines.draw.connect(_dessiner_ruines)
	add_child(_ruines)
	_navettes = NAVETTES.new()
	_navettes.pinceau = pinceau
	add_child(_navettes)
	get_viewport().size_changed.connect(queue_redraw)
	visibility_changed.connect(_activer_ambiance)
	set_process(false)

func _activer_ambiance() -> void:
	_derniere_vue = Rect2()
	if is_visible_in_tree() and _ville:
		ambiance.activer()
		set_process(true)
	elif not recouverte:
		ambiance.mecanismes.suspendre()

func _exit_tree() -> void:
	ambiance.mecanismes.fermer()
	_fermer_chantier()
	if _chargement:
		_chargement.terminer_chargement(false)
		_chargement = null
	pinceau.fermer()

func animer_reparation(id: String, prologue := false) -> void:
	if id not in lieux or id not in _ville.built:
		return
	if chantier:
		terminer_reparation()
	ambiance.arrivee(id)
	chantier = RECONSTRUCTION.new(sites[id], cle_batiment(id), prologue)
	queue_redraw()
	set_process(true)

func _fermer_chantier() -> void:
	if chantier:
		chantier.fermer()
		chantier = null
		fin_chantier.emit()

func terminer_reparation() -> void:
	_fermer_chantier()
	_apres_batiment = 0
	_retour_zoom = 0.0
	queue_redraw()
	zoom_modifie.emit()

# Le trajet d'ouverture ou de fermeture de la fiche porte aussi l'approche.
# Une nouvelle commande de caméra annule le retour automatique.
func rapprocher() -> void:
	var depart := centre
	var facteur := zoom
	var id := chantier.id
	var hauteur: float = lieux[id].taille.y
	# Cadrer la hauteur du dessin, y compris les pales et les antennes,
	# tout en laissant les habitants au-dessus du bandeau de sélection.
	var proportion := 0.35 if id in ["port-2", "port-5", "port-18", "port-20", "ecume-3", "ecume-4", "petales-3", "veille-4"] else 0.43
	var point: Vector2 = lieux[id].pied - Vector2(0, hauteur * proportion)
	placer(point, 555.0 / (hauteur * _ajustement()))
	_retour_centre = depart
	_retour_zoom = facteur

func _installer_chantier() -> void:
	for i in _commandes.size():
		var d: Dictionary = _commandes[i]
		if d.id == chantier.id and d.cle == chantier.cle:
			var planete := planet_texture() if chantier.id == "veille-1" else null
			chantier.installer(self, d.cadre, planete)
			_apres_batiment = i + 1
			chantier.premier_plan.draw.connect(_dessiner_devant)
			return

func _avancer_chantier(delta: float) -> void:
	# Une seule préparation à la fois, même si deux réparations se suivent.
	if _chargement and WorkerThreadPool.is_task_completed(_chargement.tache):
		_chargement.terminer_chargement(_chargement == chantier)
		if _chargement == chantier and not chantier.pieces.is_empty():
			_installer_chantier()
		_chargement = null
	if not chantier:
		return
	if not chantier.pret and not _chargement:
		_chargement = chantier
		_chargement.charger()
	# Le chargement peut retenir l'horloge à zéro pendant plusieurs images.
	var avant := chantier.temps
	chantier.avancer(delta)
	if avant <= 0.0 and chantier.temps > 0.0 and chantier.temps < RECONSTRUCTION.FIN:
		if chantier.premier_plan and chantier.premier_plan.is_visible_in_tree():
			debut_chantier.emit(chantier.son, chantier.temps)
	if chantier.temps >= RECONSTRUCTION.RETOUR and _retour_zoom > 0.0:
		_depart_roue = transform
		placer(_retour_centre, _retour_zoom)
		_arrivee_roue = transform
		transform = _depart_roue
		_duree_roue = 0.43
		_temps_roue = 0.0
	if chantier.temps >= RECONSTRUCTION.FIN:
		terminer_reparation()
	queue_redraw()

func _animation_en_cours() -> bool:
	return ((_ville != null and is_visible_in_tree()) or chantier != null or _chargement != null
			or pinceau.en_cours() or _temps_roue < _duree_roue)

func _process(delta: float) -> void:
	if chantier or _chargement:
		_avancer_chantier(delta)
	if _temps_roue < _duree_roue:
		_temps_roue = minf(_temps_roue + delta, _duree_roue)
		var progression := smoothstep(0.0, _duree_roue, _temps_roue)
		if _duree_roue == DUREE_ROUE:
			progression = 1.0 - pow(1.0 - _temps_roue / _duree_roue, 3.0)
		transform = _depart_roue.interpolate_with(_arrivee_roue, progression)
		zoom_modifie.emit()
		_recadrer = true
	var vie := _ville != null and is_visible_in_tree() and not chantier and ambiance.avancer(delta, _navettes.flotte)
	if (pinceau.en_cours() and pinceau.avancer(delta)) or _recadrer or vie:
		queue_redraw()
		_recadrer = false
	set_process(_animation_en_cours())

func configurer(ville: CityState, collection: SkinCollection) -> void:
	if chantier:
		terminer_reparation()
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
		var visible_ile: Dictionary = ile.duplicate()
		visible_ile.sites = ile.sites.filter(func(site): return ville.site_visible(site.id))
		iles.append(visible_ile)
		var k := float(ile.scale)
		for s in visible_ile.sites:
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
		var categorie: String = CityState.BUILDING_SKINS.find_key(id)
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
	_retour_zoom = 0.0
	_duree_roue = DUREE_ROUE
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
	_retour_zoom = 0.0
	if _temps_roue > 0.0 and _temps_roue < _duree_roue:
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
			if s.id in faits:
				elements.back().batiment = true
		var vie: float = float(_ville.happiness.islands[ile.id].count) / ile.sites.size()
		if vie < 1:
			_commandes.append(_element(ile.abandon, fond, -2, "", Rect2(), 1, true))
		if vie > 0:
			_commandes.append(_element(ile.sol, fond, -2, "", Rect2(), vie, true))
		if ile.id == "port":
			for m in plan.mobilier:
				var cle: String = m.key + ("-construit" if m.id in faits else "-ruine")
				elements.append(_element(cle, Rect2(m.x, m.y, m.w, m.h), m.z - ile.y, m.id))
				elements.back().avant = m.key + "-ruine"
		for d in ile.accessoires:
			var cle: String = d.construit if d.id in faits else d.ruine
			if cle.is_empty():
				continue
			var pied := coin + k * Vector2(d.x, d.y)
			var w := float(d.width) * k
			var ombre := Rect2(pied + Vector2(k, -w * 0.015), Vector2(0.45, 0.072) * w)
			var pivot := Vector2(d.pivotRelatif[0], d.pivotRelatif[1])
			elements.append(_element(cle, Rect2(pied - w * pivot, Vector2(w, w)), d.z, d.id, ombre))
			elements.back().avant = d.ruine
		var habitants := {}
		for p in ile.personnes:
			if p.id in faits:
				var pied := coin + k * Vector2(p.x, p.y)
				var w := float(p.width) * k
				var ombre := Rect2(pied + Vector2(k * 2, 0), Vector2(0.45, 0.101) * w)
				var rect := Rect2(pied - w * Vector2(0.46, 1.11), Vector2(1, 1.2) * w)
				elements.append(_element("decor/pilote-" + str(int(p.variant)), rect, p.z, p.id, ombre))
				habitants[p.id] = habitants.get(p.id, 0) + 1
				elements.back().habitant = habitants[p.id]
		elements.sort_custom(func(a, b): return a.z < b.z)
		_commandes.append_array(elements)
	_derniere_vue = Rect2()
	_preparer_routes()
	ambiance.configurer(_commandes, faits, is_visible_in_tree())
	# Éviter la compilation et la liaison du tableau de textures dans le port désert.
	material = _filtre if faits.is_empty() else _filtre_habitants
	_port_vide = faits.is_empty() and iles.size() == 1
	_ruines.hide()
	set_process(_animation_en_cours())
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
		var options := PREPARATIONS.clic(cle)
		var donnees := PREPARATIONS.lire(cle, options)
		if donnees.is_empty():
			_masques[cle] = PREPARATIONS.masque(pinceau.rasteriseur(cle, options[1]))
		else:
			_masques[cle] = PREPARATIONS.bitmap(donnees[0])
	var masque: BitMap = _masques[cle]
	var taille := masque.get_size()
	var pos := Vector2i(uv * Vector2(taille))
	return masque.get_bitv(pos.clamp(Vector2i.ZERO, taille - Vector2i.ONE))

func cible(ecran_point: Vector2) -> String:
	var point := monde(ecran_point)
	for n in range(_commandes.size() - 1, -1, -1):
		var d: Dictionary = _commandes[n]
		var r: Rect2 = d.cadre
		if d.has("batiment") and r.grow(.2 * r.size.x).has_point(point) and ambiance.mecanismes.disponible(d.cle):
			if ambiance.mecanismes.opaque(d, point, ambiance.temps):
				return "lieu_" + d.id
			continue
		if not r.has_point(point):
			continue
		var uv := (point - r.position) / r.size
		if d.has("pilote") and (d.pilote.regard < 0) != (d.pilote.variante == 2):
			uv.x = 1.0 - uv.x
		if (d.id != "" or d.sol) and _opaque(d.cle, uv):
			if d.sol:
				return "ile_" + d.cle.get_slice("/", 0)
			return "lieu_" + d.id
	return ""

func _preparer_routes() -> void:
	_pointilles.clear()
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
				_pointilles.append(pos)
				dernier = pos
	_routes.configurer(_pointilles.size())

func _draw() -> void:
	if not _ville:
		return
	var size := get_viewport_rect().size
	var margin := HudLayout.margins(size)
	var vue := Rect2(monde(-margin), size / scale)
	var densite := get_screen_transform().get_scale().x
	var cible := _ajustement() * zoom
	var finale := Rect2(centre - (zone_visible.get_center() + margin) / cible, size / cible)
	# Les gestes des habitants ne changent pas les tuiles à charger.
	var resolution := minf(10.0, densite * cible / scale.x)
	var mouvement := _derniere_vue != finale or not is_equal_approx(resolution, _densite)
	if mouvement:
		pinceau.prevoir(_commandes, finale, resolution)
		_derniere_vue = finale
		_densite = resolution
	set_process(_animation_en_cours())
	pinceau.debut(vue, minf(10.0, densite))
	if draw_sky:
		PAYSAGE.ciel(self, pinceau, vue, ambiance.temps)
	_routes.dessiner(self, _pointilles, vue)
	if mouvement or pinceau.en_cours() or _temps_roue < _duree_roue:
		_navettes.rafraichir()
	# Dans le port désert, seuls la planète et le ciel bougent. Le premier
	# achat rétablit le tri complet avant l'installation du chantier.
	if _port_vide and not mouvement and not pinceau.en_cours() and _temps_roue >= _duree_roue:
		_dessiner_elements(self, vue, 0, 2) # planète puis terrain
		if not _ruines.visible or _vue_ruines != vue:
			_vue_ruines = vue
			_ruines.show()
			_ruines.queue_redraw()
		return
	if _ruines.visible:
		_ruines.hide()
	var scinde := chantier != null and chantier.temps > 0 and _apres_batiment > 0
	_dessiner_elements(self, vue, 0, _apres_batiment if scinde else _commandes.size())

func _dessiner_ruines() -> void:
	_dessiner_elements(_ruines, _vue_ruines, 2, _commandes.size())

func _dessiner_devant() -> void:
	if not chantier or _apres_batiment == 0:
		return
	var taille := get_viewport_rect().size
	var vue := Rect2(monde(-HudLayout.margins(taille)), taille / scale)
	_dessiner_elements(chantier.premier_plan, vue, _apres_batiment, _commandes.size())

func _dessiner_elements(canvas: CanvasItem, vue: Rect2, debut: int, fin: int) -> void:
	for i in range(debut, fin):
		if i == 0 and not draw_planet:
			continue
		var d: Dictionary = _commandes[i]
		if d.has("largeur_mobile"):
			continue
		var r: Rect2 = d.cadre
		# La promenade passe derrière le phare et sa balustrade.
		if d.id == CityState.LIGHTHOUSE and d.has("batiment") and "phare" in _navettes.escales:
			NAVETTES.PONTONS.dessiner(canvas, "phare")
		var marge := 5.0
		if d.has("batiment"):
			marge = r.size.x * (.72 if d.id == "port-1" else .23)
		if not vue.intersects(r.grow(marge)):
			continue
		var anime: bool = chantier != null and d.id == chantier.id
		var presence := 1.0
		if anime and d.cle != chantier.cle:
			var pilote := d.has("habitant")
			var apparition: float = 0.95 + 0.065 * d.habitant if pilote else 0.76
			presence = smoothstep(apparition, apparition + 0.22, chantier.temps)
			if not pilote and presence < 1 and not d.avant.is_empty():
				pinceau.sprite(canvas, d.avant, r, 1.0 - presence)
			if presence <= 0.0:
				continue
			var saut := sin(PI * smoothstep(apparition, apparition + 0.32, chantier.temps))
			r.position.y -= saut * r.size.y * (0.32 if pilote else 0.12)
			if pilote:
				r.position.x -= (1.0 - presence) * r.size.x * 0.54
		var ombre: Rect2 = d.ombre
		if ombre.size.x > 0:
			canvas.draw_set_transform(ombre.position, 0, ombre.size)
			canvas.draw_circle(Vector2.ZERO, 1.0, Color(OMBRE, OMBRE.a * presence))
			canvas.draw_set_transform(Vector2.ZERO)
		if d.sol:
			pinceau.terrain(canvas, d.cle, r, d.opacity)
			PAYSAGE.ile(canvas, d.cle, ambiance.temps, d.opacity)
		elif anime and d.cle == chantier.cle:
			var k := smoothstep(0.04, 0.21, chantier.temps)
			if k < 1:
				pinceau.sprite(canvas, chantier.ruine, r, 1.0 - k)
			if chantier.temps > 0 and chantier.pieces.is_empty():
				pinceau.sprite(canvas, d.cle, r, k)
		elif not anime and d.has("pilote"):
			ambiance.habitants.dessiner(canvas, d)
		elif not anime and d.has("batiment"):
			if not ambiance.mecanismes.dessiner(canvas, d, ambiance.temps):
				pinceau.sprite(canvas, d.cle, r)
			ACTIVITES.dessiner(canvas, d, ambiance.temps)
		else:
			pinceau.sprite(canvas, d.cle, r, presence)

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
