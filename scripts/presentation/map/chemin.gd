@tool
extends Path2D
## Les mêmes courbes pilotent la simulation, le relief et le marquage.
signal geometrie_changee

const Voie := preload("voie.gd")
const Cours := preload("terrain/cours.gd")
const Pont := preload("terrain/pont.gd")
const Profil := preload("terrain/profil.gd")
const Surface := preload("terrain/surface.gd")
const Precalcul := preload("terrain/relief_precalcule.gd")
const Empreinte := preload("terrain/empreinte.gd")
const CADRE_ILLUSTRATION := Rect2(80, 128, 1760, 720)

@export var identifiant := "Portail_01"
@export var cadre_jouable := BoardLayout.TERRAIN
## Les deux habillages partagent les mêmes repères et la même simulation.
@export var relief_actif := true:
	set(value):
		relief_actif = value
		_invalider()
## Avec un précalcul, seule la piste reste dynamique si le tracé change.
@export var relief_precalcule: Precalcul:
	set(value):
		relief_precalcule = value
		if is_node_ready():
			_observer_socles()
		_invalider()
@export var illustration: Texture2D:
	set(value):
		illustration = value
		_invalider()
@export var cadre_illustration := CADRE_ILLUSTRATION:
	set(value):
		cadre_illustration = value
		_invalider()
@export_storage var signature_illustration := 0
var illustration_active := false
var piste_encaissee := false
@export var profil: Profil:
	set(value):
		profil = value
		_invalider()
@export var graine := 0:
	set(value):
		graine = value
		_invalider()
@export_range(0, 1, 0.05) var profondeur := 1.0:
	set(value):
		profondeur = value
		_invalider()
@export_range(0.1, 1.0, 0.01) var projection_y := 0.8:
	set(value):
		projection_y = value
		_invalider()
## Unités du plateau de combat. Le dessin applique l'inverse de l'échelle de Chemin.
@export_range(44, 140, 2) var largeur := 88:
	set(value):
		largeur = value
		_invalider()
@export var voies: Array[Voie] = []:
	set(value):
		for voie in voies:
			if voie and voie.changed.is_connected(_invalider):
				voie.changed.disconnect(_invalider)
		voies = value
		for voie in voies:
			if voie and not voie.changed.is_connected(_invalider):
				voie.changed.connect(_invalider)
		_invalider()

@export var cours: Array[Cours] = []:
	set(value):
		for lit in cours:
			if lit and lit.changed.is_connected(_invalider):
				lit.changed.disconnect(_invalider)
		cours = value
		for lit in cours:
			if lit and not lit.changed.is_connected(_invalider):
				lit.changed.connect(_invalider)
		_invalider()

## Les cartes sans profil utilisent les couleurs du thème et ces retouches locales.
@export var teintes: Dictionary[String, Color] = {}:
	set(value):
		teintes = value
		queue_redraw()
@export_range(0, 10, 0.5) var epaisseur_contour := 2.0:
	set(value):
		epaisseur_contour = value
		queue_redraw()
@export_range(0, 8, 0.5) var epaisseur_lisere := 3.0:
	set(value):
		epaisseur_lisere = value
		queue_redraw()

var ponts: Array[Pont] = []
var lits: Array[Surface] = []
var skin: GameSkin
var piste: Surface
var _sale := true
var _observee: Curve2D
var _details_masques: CanvasItem

func relief_dynamique() -> bool:
	return relief_actif and relief_precalcule == null

func _observer_socle(socle: Node) -> void:
	if socle is BuildSlot and not socle.fondation_deplacee.is_connected(_invalider):
		socle.fondation_deplacee.connect(_invalider)

func _observer_socles() -> void:
	if not relief_precalcule:
		return
	var socles := get_node("../Socles")
	if socles.child_entered_tree.is_connected(_observer_socle):
		return
	for socle in socles.get_children():
		_observer_socle(socle)
	socles.child_entered_tree.connect(_observer_socle)
	socles.child_order_changed.connect(_invalider)

func _ready() -> void:
	_observer_socles()
	set_notify_local_transform(true)
	recomposer()

func _process(_delta: float) -> void:
	if _observee != curve:
		recomposer()

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		_invalider()

func _invalider() -> void:
	_sale = true
	if is_node_ready():
		_actualiser.call_deferred()

func _actualiser() -> void:
	if _sale and is_inside_tree():
		recomposer()

func courbes() -> Array[Curve2D]:
	var resultat: Array[Curve2D] = [curve]
	for voie in voies:
		if voie and voie.courbe:
			resultat.append(voie.courbe)
	return resultat

func _configurer_relief() -> void:
	piste_encaissee = false
	var collines := get_node_or_null("../Decor/Ile/Collines")
	if not collines:
		return
	var afficher := relief_actif and curve != null and curve.point_count >= 2
	if relief_precalcule:
		afficher = afficher and relief_precalcule.valable(self)
	else:
		afficher = afficher and profil != null
	collines.visible = afficher
	if afficher:
		# La piste et le terrain restent deux textures. En cas de coupe, les deux
		# se dessinent sous les accessoires, dans le même repère que le fond.
		piste_encaissee = illustration_active and relief_precalcule != null and relief_precalcule.piste_encaissee
		collines.configurer(profil, graine, relief_precalcule,
				illustration if piste_encaissee else null, cadre_illustration)
	# Les cailloux du fond plat se retrouveraient sur les parois des terrasses.
	if afficher and relief_precalcule and relief_precalcule.remplace_details:
		var details := get_node_or_null("../Decor/Details") as CanvasItem
		if details and details.visible:
			_details_masques = details
			details.hide()
	elif is_instance_valid(_details_masques):
		_details_masques.show()
		_details_masques = null

func recomposer() -> void:
	_sale = false
	if _observee != curve:
		if _observee and _observee.changed.is_connected(_invalider):
			_observee.changed.disconnect(_invalider)
		_observee = curve
		if curve:
			curve.changed.connect(_invalider)
	queue_redraw()
	ponts.clear()
	illustration_active = false
	for lit in lits:
		lit.free()
	lits.clear()
	if piste:
		piste.free()
		piste = null
	geometrie_changee.emit()
	var traces := courbes()
	var diametre := largeur / absf(scale.x)
	if curve and curve.point_count >= 2 and not relief_dynamique() and illustration:
		illustration_active = signature_illustration == Empreinte.signature(traces, diametre, projection_y)
	if has_node("Ponts"):
		$Ponts.visible = illustration_active
	_configurer_relief()
	if not curve or curve.point_count < 2:
		return
	var debut := get_node_or_null("../Acces/Entree") as Node2D
	var fin := get_node_or_null("../Acces/Sortie") as Node2D
	if debut and fin:
		debut.position = transform * curve.get_point_position(0)
		fin.position = transform * curve.get_point_position(curve.point_count - 1)
	if illustration_active or not profil:
		return
	if relief_dynamique():
		for lit in cours:
			if not lit or not lit.courbe or lit.courbe.point_count < 2:
				continue
			var surface := Surface.new()
			surface.name = "Lit%d" % lits.size()
			add_child(surface, false, Node.INTERNAL_MODE_BACK)
			surface.peindre([lit.courbe], lit.largeur, projection_y, profil, graine, 1.0, lit)
			lits.append(surface)
			ponts.append_array(Pont.trouver(traces, lit, diametre, projection_y))
	piste = Surface.new()
	piste.name = "Piste"
	add_child(piste, false, Node.INTERNAL_MODE_BACK)
	piste.peindre(traces, diametre, projection_y, profil, graine, profondeur if relief_dynamique() else 0.0)

func animer(temps: float) -> void:
	for lit in lits:
		lit.animer(temps)

func plateau() -> BoardLayout:
	var board := BoardLayout.new(PathSampler.from_curve(curve, projection_y, transform), identifiant)
	board.bounds = transform * cadre_jouable
	for voie in voies:
		if voie:
			board.add_route(PathSampler.from_curve(voie.courbe, projection_y, transform), voie.ouverture, voie.identifiant)
			if voie.exclusive and board.exclusive_portal == -1:
				board.exclusive_portal = board.routes.size() - 1
	return board

func _draw() -> void:
	if not skin or not curve or curve.point_count < 2:
		return
	if illustration_active:
		if not piste_encaissee:
			draw_texture_rect(illustration, cadre_illustration, false)
		return
	for trace in courbes():
		if trace.point_count < 2:
			continue
		if profil:
			_marquer(trace)
		else:
			_dessiner_voie(trace)
	for pont in ponts:
		pont.dessiner(self)

func _marquer(trace: Curve2D) -> void:
	var longueur := trace.get_baked_length()
	var taille := largeur / absf(scale.x)
	var pas := maxf(taille * 0.58, 15.0)
	var total := maxi(1, roundi(longueur / pas))
	var unite := clampf(taille / 32.0, 0.76, 1.38)
	var marque := PackedVector2Array([Vector2(-2.8, -5), Vector2(3.2, 0), Vector2(-2.8, 5)])
	for i in range(1, total):
		var s := longueur * i / total
		var point := trace.sample_baked(s)
		var direction := trace.sample_baked(s + 2.0) - trace.sample_baked(s - 2.0)
		draw_set_transform(point, direction.angle(), Vector2.ONE * unite)
		if i % 6 == 3:
			draw_polyline(marque, profil.fleches, 3.6, true)
		else:
			draw_line(Vector2(-3, 0), Vector2(3, 0), Color(profil.lumiere.lightened(0.85), 0.72), 2.1, true)
	draw_set_transform(Vector2.ZERO)

func _dessiner_voie(piste: Curve2D) -> void:
	var projection := Vector2(1.0, projection_y)
	var route := PackedVector2Array()
	for p in piste.get_baked_points():
		route.append(p / projection)
	if route.size() < 2:
		return
	var bord := largeur - 4.0 + 2.0 * epaisseur_lisere
	var contour := bord + 2.0 * epaisseur_contour
	var depart: Color = teintes.get("depart", skin.path_ends)
	var milieu: Color = teintes.get("milieu", skin.path_middle)
	var marques: Color = teintes.get("marques", skin.path_dashes)
	var grain: Color = teintes.get("grain", skin.path_grain_dark)
	draw_set_transform(Vector2(0, 5), 0.0, projection)
	draw_polyline(route, teintes.get("ombre", skin.path_shadow), contour + 4, true)
	draw_set_transform(Vector2.ZERO, 0.0, projection)
	draw_polyline(route, teintes.get("contour", skin.path_outline), contour, true)
	draw_polyline(route, teintes.get("lisere", skin.path_border), bord, true)
	var tons := PackedColorArray()
	for i in route.size():
		var t := float(i) / (route.size() - 1)
		tons.append(depart.lerp(milieu, sin(t * PI)))
	draw_polyline_colors(route, tons, largeur - 4, true)
	draw_polyline(route, skin.path_highlight, largeur - 25.0, true)
	draw_set_transform(Vector2.ZERO)
	var longueur := piste.get_baked_length()
	var s := 6.0
	while s < longueur:
		draw_line(piste.sample_baked(s), piste.sample_baked(s + 12), marques, 4.5, true)
		draw_line(piste.sample_baked(s + 44), piste.sample_baked(s + 67), marques, 4.5, true)
		s += 118.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3974
	for i in 840:
		s = rng.randf() * longueur
		var point := piste.sample_baked(s)
		var droite := (piste.sample_baked(s + 1.0) - piste.sample_baked(s - 1.0)).normalized().orthogonal()
		var ecart := rng.randf_range(0.33, 0.46) * largeur * (-1 if i % 2 else 1)
		var centre := point + droite * projection * ecart
		var teinte := skin.path_grain_light if rng.randf() > 0.5 else grain
		draw_line(centre, centre + Vector2(rng.randf_range(2, 8), 0), teinte, rng.randf_range(1.5, 3.2), true)
