@tool
class_name MapView
extends Node2D
## L’adaptateur de carte fournit une géométrie locale puis affiche une simulation.

signal animate(time: float, dt: float, target: Vector2)
## Les décors qui suivent un combat se resynchronisent aussi lors d'une reprise.
signal partie_liee(game: Simulation)

const Portail := preload("res://scripts/presentation/map/portail.gd")
const WRENCH := preload("res://assets/recherche/atelier/wrench.svg")
# Tailles minimales dans l'illustration de l'île, avant cadrage et zoom.
# Une Luciole de 120 unités garde 60 px de large et un Pom de 68 unités, 34 px.
const ECHELLE_ACTEURS := 0.50
const ECHELLE_SOCLES := 0.335

@export var zoom_enabled := false
## Un paysage à bords francs occupe tout le cadre 16:9 au zoom de départ.
@export var cadrage_integral := false
## Certaines serres sont dessinées pour la perspective de leur seule carte.
@export var serre_fixe := false
## Indice de la voie dont les créatures passent sous les tabliers illustrés.
@export var voie_inferieure := -1
## Échelle de référence des tours et des créatures avant le minimum de lisibilité.
@export var echelle_tours := 1.0
@export var slot_texture: Texture2D:
	set(value):
		slot_texture = value
		if is_node_ready():
			_apply_skin()

@export var skin: GameSkin:
	set(value):
		if skin and skin.changed.is_connected(_apply_skin):
			skin.changed.disconnect(_apply_skin)
		skin = value
		if skin:
			skin.changed.connect(_apply_skin)
		if is_node_ready():
			_apply_skin()

@onready var acteurs: Node2D = $Acteurs
@onready var effets = $Effets
@onready var portee = $Portee
@onready var _serre := get_node_or_null("Acces/Sortie/Serre_01") as Sprite2D

var cible := Vector2.ZERO
var _tours: Array[Node2D] = []
var _poses: Dictionary[int, TowerState] = {}
var _ruines: Array[Node2D] = []
var _creatures: Dictionary[int, Node2D] = {}
var _actifs: Dictionary[int, bool] = {}
var _soins := []
var _etat_fixe := []
var _etat_socles := []

class Ruine extends Node2D:
	var _sprite: Sprite2D
	var _temps := 0.0
	var _focus := false
	var _abordable := false
	var _hauteur := -108.0

	func configure(style: TowerSkin, texture: Texture2D, orientation: int, echelle: float) -> void:
		scale = Vector2.ONE * echelle
		if not _sprite:
			_sprite = Sprite2D.new()
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			add_child(_sprite)
		var cadre := style.base_rect(0)
		var image := texture if texture else style.broken
		_sprite.texture = image
		_sprite.visible = image != null
		if image:
			var s := cadre.size / image.get_size()
			if orientation in [3, 4, 5]:
				s.x *= -1.0
			_sprite.scale = s
			_sprite.position = cadre.get_center()
		_hauteur = cadre.position.y * 0.84
		queue_redraw()

	func actualiser(temps: float, masque: bool, focus: bool, abordable: bool) -> void:
		modulate.a = 0.69 if masque else 1.0
		_temps = temps
		_focus = focus
		_abordable = abordable
		queue_redraw()

	func _draw() -> void:
		var bob := sin(_temps * 3.0) * 3.2
		var centre := Vector2(0.0, _hauteur + bob)
		var r := 19.5 if _focus else 17.5
		if _abordable or _focus:
			var halo := 0.34 if _focus else 0.22 + 0.08 * sin(_temps * 3.0)
			draw_circle(centre, r + 5.5, Color("ffe27a", halo), true, -1, true)
		draw_circle(centre, r + 2.5, Color("061f48"), true, -1, true)
		var fond := Color("fff0a8") if _focus else (Color("ffd95c") if _abordable else Color("a5b2d4"))
		draw_circle(centre, r, fond, true, -1, true)
		var taille := Vector2.ONE * (20.0 if _focus else 18.0)
		draw_texture_rect(WRENCH, Rect2(centre - taille * 0.5, taille), false)
var _socles: Array[Node] = []
var _classic: Dictionary[String, TowerSkin]
var _portails: Array[Portail] = []
var _combat: GameSkin
var taille_tours := 1.0
var _taille_socles := 1.0

func _ready() -> void:
	# Chemin convertit les pixels du décor en unités de simulation.
	taille_tours = maxf(echelle_tours, ECHELLE_ACTEURS * $Chemin.scale.x)
	_taille_socles = maxf(1.0, ECHELLE_SOCLES * $Chemin.scale.x)
	_apply_skin()
	if Engine.is_editor_hint():
		$Socles.child_entered_tree.connect(_configure_slot)

func _apply_skin() -> void:
	$Chemin.skin = skin
	$Chemin.queue_redraw()
	for marker in $Socles.get_children():
		_configure_slot(marker)

func _configure_slot(marker: Node) -> void:
	if marker is BuildSlot:
		marker.texture = slot_texture
		marker.taille_socle = _taille_socles
		marker.taille_tour = taille_tours
		marker.skin = skin

func _preparer_combat() -> void:
	if taille_tours == 1.0:
		_combat = skin
		return
	# Acteurs et effets partagent les mêmes mesures. Le HUD, les portraits
	# et les autres cartes conservent les ressources d'origine.
	if not _combat:
		_combat = skin.duplicate() as GameSkin
		_combat.creatures = skin.creatures.duplicate()
		for id in skin.creatures:
			_combat.creatures[id] = skin.creatures[id].scaled(taille_tours)
		_combat.towers = skin.towers.duplicate()
	for id in skin.towers:
		_combat.towers[id] = skin.towers[id].scaled(taille_tours)

func equip(collection: SkinCollection, game: Simulation) -> void:
	invalider()
	# Seul le dictionnaire des apparences varie. Le thème sur disque reste partagé.
	if _classic.is_empty():
		_classic = skin.towers
		var local := skin.duplicate() as GameSkin
		local.towers = _classic.duplicate()
		skin = local
	for id in _classic:
		var current := collection.current(id)
		var variant := skin.tower_variant(current) if not SkinCollection.is_classic(current) else null
		skin.towers[id] = variant if variant else _classic[id]
	_preparer_combat()
	if _serre and not serre_fixe and skin.outfits.has("serre"):
		_serre.texture = skin.outfits.get(collection.current("serre"), skin.outfits.serre)
	for i in _socles.size():
		_socles[i].queue_redraw()
		if _tours[i]:
			_configurer_tour(game.towers[i])

func _configurer_tour(t: TowerState) -> void:
	# La tour entière grandit autour de son pied, étoiles et aura comprises.
	# Les effets, dessinés dans le repère de la carte, utilisent la copie mise à l'échelle.
	_tours[t.slot].configure(skin.towers[t.definition.id], _socles[t.slot].orientation, skin.images.etoile, taille_tours)

func slot_error() -> String:
	for marker in $Socles.get_children():
		if not marker is BuildSlot:
			return "%s doit être une instance de socle.tscn." % marker.name
	return ""

func socle_par_id(id: String) -> BuildSlot:
	for repere in $Socles.get_children():
		if repere is BuildSlot and repere.id == id:
			return repere
	return null

func layout() -> BoardLayout:
	var board: BoardLayout = $Chemin.plateau()
	for marker in $Socles.get_children():
		board.add_slot($Socles.transform * marker.position, marker.tour, marker.id, marker.cassee)
	return board

func bind(game: Simulation, collection: SkinCollection = null) -> void:
	invalider()
	for enfant in acteurs.get_children():
		acteurs.remove_child(enfant)
		enfant.queue_free()
	_socles = $Socles.get_children()
	_poses.clear()
	_tours.clear()
	_tours.resize(_socles.size())
	_ruines.clear()
	_ruines.resize(_socles.size())
	_creatures.clear()
	if collection:
		equip(collection, game)
	else:
		_preparer_combat()
	effets.eclairer_serre = not serre_fixe
	effets.reinitialiser(game, _combat)
	if _portails.is_empty():
		_installer_portails(game.board)
	for i in _portails.size():
		_portails[i].reinitialiser(i < game.open_portals)
	portee.skin = skin
	game.events.built.connect(_preparer_pose)
	game.events.sold.connect(_retirer_tour)
	game.events.upgraded.connect(invalider.unbind(1))
	partie_liee.emit(game)

func _installer_portails(board: BoardLayout) -> void:
	var porte := get_node_or_null("Acces/Entree/Portail_01") as Sprite2D
	if not porte or porte.texture != preload("res://assets/portail.webp") or porte.material:
		return
	var modele := porte.get_parent() as Node2D
	var entrees: Array[Node2D] = [modele]
	# Dupliquer avant d’ajouter les animations, chaque entrée a son propre shader.
	for i in range(1, board.routes.size()):
		var entree := modele.duplicate() as Node2D
		var pose := board.routes[i].sample(0)
		entree.name = "Entree%d" % (i + 1)
		entree.position = pose.origin
		entree.scale = modele.scale.abs() * Vector2(-1 if pose.x.x < 0 else 1, 1)
		$Acces.add_child(entree)
		entrees.append(entree)
	for i in entrees.size():
		var portail := Portail.new(effets.lueur, skin.images.etoile, board.routes[i].opens_at)
		entrees[i].get_node("Portail_01").add_child(portail)
		_portails.append(portail)

# L'événement distingue une construction (ou réparation) des tours présentes
# au chargement, à la reprise et dans les aperçus de l'atlas.
func _preparer_pose(t: TowerState) -> void:
	invalider()
	_poses[t.slot] = t

func _retirer_tour(t: TowerState, _prix: int) -> void:
	invalider()
	_poses.erase(t.slot)
	if _tours[t.slot]:
		_tours[t.slot].queue_free()
		_tours[t.slot] = null

func greenhouse_at(point: Vector2) -> bool:
	if not _serre or not _serre.is_visible_in_tree():
		return false
	return _serre.is_pixel_opaque(_serre.to_local(point))

func slot_at(point: Vector2, game: Simulation) -> int:
	var local := to_local(point)
	var best := 1.0
	var slot := -1
	for i in game.board.slots.size():
		var occupied := game.towers[i] != null or game.is_broken(i)
		var delta := local - game.board.slots[i]
		var taille := taille_tours if occupied else _taille_socles
		var radii := Vector2(77, 95 if occupied else 58) * taille
		radii = radii.max(Vector2.ONE * (42.0 / scale.x))
		if occupied:
			delta.y += 44 * taille
		var distance := (delta / radii).length_squared()
		if distance < best:
			best = distance
			slot = i
	return slot

func invalider() -> void:
	_etat_fixe.clear()
	_etat_socles.clear()

func actualiser(game: Simulation, choix: int, survol: int, achat: String, delta: float, fige := false) -> void:
	var tour := game.towers[choix] if choix >= 0 else null
	if fige:
		# Même à temps arrêté, un achat, un survol ou un changement de cible
		# peut modifier le plateau. Les commandes de construction invalident aussi cet état.
		var etat := [game, game.time, game.state, game.wave, game.gold, game.wallet.admin,
			choix, survol, achat, transform, cible, tour]
		if tour:
			etat.append_array([tour.target, tour.second_target, tour.priority, tour.prioritize_strategic, tour.modules])
		if _etat_fixe == etat:
			return
		_etat_fixe = etat
	elif not _etat_fixe.is_empty():
		invalider()
	portee.actualiser(game, choix, survol, achat)
	# Pose, réparation, vente et changement de carte passent par invalider().
	var etat_socles := [choix, survol, achat]
	var socles_modifies := _etat_socles != etat_socles
	if socles_modifies:
		_etat_socles = etat_socles
	var harmonie := TowerState.harmony_level(game.towers)
	for i in _socles.size():
		var t := game.towers[i]
		var ruine := game.broken_tower(i) if not t else null
		if socles_modifies:
			var occupe := t != null or ruine != null
			var lumineux := survol == i or (achat != "" and not occupe)
			var importance := 2 if choix == i else int(lumineux)
			_socles[i].actualiser(occupe, importance, achat if i == portee.index and not occupe else "")
		if t:
			if _ruines[i]:
				_ruines[i].queue_free()
				_ruines[i] = null
			_afficher_tour(t, game, harmonie, delta)
		elif ruine:
			_afficher_ruine(i, ruine, game, choix == i or survol == i)
		elif _ruines[i]:
			_ruines[i].queue_free()
			_ruines[i] = null
	_afficher_creatures(game)
	var ouverts := game.open_portals
	for i in _portails.size():
		_portails[i].actualiser(delta, game.state == "ready", i < ouverts)
	effets.actualiser(tour.target if tour else null, tour.second_target if tour else null)
	$Chemin.animer(game.time)
	animate.emit(game.time, delta, cible)

func _afficher_tour(t: TowerState, game: Simulation, harmonie: int, delta: float) -> void:
	var i := t.slot
	if not _tours[i]:
		_tours[i] = skin.tower_scene.instantiate()
		acteurs.add_child(_tours[i])
		_configurer_tour(t)
		if _poses.get(i) == t:
			_tours[i].construire(t.definition.id)
		_poses.erase(i)
	var derriere := false
	for m in game.mobs:
		var ecart := (t.position - m.position) / taille_tours
		if ecart.y > 0 and ecart.y < 115 and absf(ecart.x) < 72:
			derriere = true
			break
	var montage := t.fitted if game.state == "wave" else t.modules
	_tours[i].actualiser(t, game.time, derriere, harmonie if Research.HARMONY in montage else 0, delta)

func _afficher_ruine(i: int, definition: TowerDefinition, game: Simulation, focus: bool) -> void:
	if not _ruines[i]:
		var node := Ruine.new()
		node.position = _socles[i].position
		var base_style: TowerSkin = _classic.get(definition.id, skin.towers.get(definition.id))
		var image := skin.broken_texture(definition.id)
		node.configure(base_style if base_style else skin.towers.get(definition.id), image, _socles[i].orientation, taille_tours)
		acteurs.add_child(node)
		_ruines[i] = node
	var derriere := false
	for m in game.mobs:
		var ecart: Vector2 = (_socles[i].position - m.position) / taille_tours
		if ecart.y > 0 and ecart.y < 115 and absf(ecart.x) < 72:
			derriere = true
			break
	_ruines[i].actualiser(game.time, derriere, focus, game.can_repair(i))

func _afficher_creatures(game: Simulation) -> void:
	_actifs.clear()
	_soins.clear()
	for m in game.mobs:
		if m.hp <= 0:
			continue
		_actifs[m.id] = true
		if not _creatures.has(m.id):
			var instance := skin.creature_scene.instantiate()
			if m.route.portal == voie_inferieure:
				instance.z_index = -1
			acteurs.add_child(instance)
			instance.configure(_combat.creatures[m.species.id], _combat, effets.lueur, game.board.route.y_scale)
			_creatures[m.id] = instance
		_creatures[m.id].actualiser(m, game.time, m.route.length, _soins)
	if _creatures.size() == _actifs.size():
		return
	for id in _creatures.keys():
		if not _actifs.has(id):
			_creatures[id].queue_free()
			_creatures.erase(id)
