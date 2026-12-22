@tool
class_name MapView
extends Node2D
## L’adaptateur de carte fournit une géométrie locale puis affiche une simulation.

signal animate(time: float, dt: float, target: Vector2)

const Portail := preload("res://scripts/presentation/map/portail.gd")

@export var zoom_enabled := false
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
var _creatures: Dictionary[int, Node2D] = {}
var _socles: Array[Node] = []
var _classic: Dictionary[String, TowerSkin]
var _portails: Array[Portail] = []

func _ready() -> void:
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
		marker.skin = skin

func equip(collection: SkinCollection, game: Simulation) -> void:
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
	if _serre and skin.outfits.has("serre"):
		_serre.texture = skin.outfits.get(collection.current("serre"), skin.outfits.serre)
	for i in _socles.size():
		_socles[i].queue_redraw()
		if _tours[i]:
			var id := game.towers[i].definition.id
			_tours[i].configure(skin.towers[id], _socles[i].orientation, skin.images.etoile)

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
		board.add_slot($Socles.transform * marker.position, marker.tour, marker.id)
	return board

func bind(game: Simulation, collection: SkinCollection = null) -> void:
	for enfant in acteurs.get_children():
		acteurs.remove_child(enfant)
		enfant.queue_free()
	_socles = $Socles.get_children()
	_tours.clear()
	_tours.resize(_socles.size())
	_creatures.clear()
	if collection:
		equip(collection, game)
	effets.reinitialiser(game, skin)
	if _portails.is_empty():
		_installer_portails(game.board)
	for i in _portails.size():
		_portails[i].reinitialiser(i < game.open_portals)
	portee.skin = skin
	game.events.sold.connect(_retirer_tour)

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

func _retirer_tour(t: TowerState, _prix: int) -> void:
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
		var occupied := game.towers[i] != null
		var delta := local - game.board.slots[i]
		var radii := Vector2(77, 95 if occupied else 58).max(Vector2.ONE * (42.0 / scale.x))
		if occupied:
			delta.y += 44
		var distance := (delta / radii).length_squared()
		if distance < best:
			best = distance
			slot = i
	return slot

func actualiser(game: Simulation, choix: int, survol: int, achat: String, delta: float) -> void:
	portee.actualiser(game, choix, survol, achat)
	var harmonie := TowerState.harmony_level(game.towers)
	for i in _socles.size():
		var t := game.towers[i]
		var lumineux := survol == i or (achat != "" and not t)
		var importance := 2 if choix == i else int(lumineux)
		_socles[i].actualiser(t != null, importance, achat if i == portee.index else "")
		if t:
			_afficher_tour(t, game, harmonie)
	_afficher_creatures(game)
	var ouverts := game.open_portals
	for i in _portails.size():
		_portails[i].actualiser(delta, game.state == "ready", i < ouverts)
	var tour := game.towers[choix] if choix >= 0 else null
	effets.actualiser(tour.target if tour else null, tour.second_target if tour else null)
	$Chemin.animer(game.time)
	animate.emit(game.time, delta, cible)

func _afficher_tour(t: TowerState, game: Simulation, harmonie: int) -> void:
	var i := t.slot
	if not _tours[i]:
		_tours[i] = skin.tower_scene.instantiate()
		acteurs.add_child(_tours[i])
		_tours[i].configure(skin.towers[t.definition.id], _socles[i].orientation, skin.images.etoile)
	var derriere := false
	for m in game.mobs:
		var ecart := t.position - m.position
		if ecart.y > 0 and ecart.y < 115 and absf(ecart.x) < 72:
			derriere = true
			break
	var montage := t.fitted if game.state == "wave" else t.modules
	_tours[i].actualiser(t, game.time, derriere, harmonie if Research.HARMONY in montage else 0)

func _afficher_creatures(game: Simulation) -> void:
	var actifs := {}
	for m in game.mobs:
		if m.hp <= 0:
			continue
		actifs[m.id] = true
		if not _creatures.has(m.id):
			var instance := skin.creature_scene.instantiate()
			acteurs.add_child(instance)
			instance.configure(skin.creatures[m.species.id], skin.images.ombre, skin.images.flocon, game.board.route.y_scale)
			_creatures[m.id] = instance
		_creatures[m.id].actualiser(m, game.time, m.route.length)
	for id in _creatures.keys():
		if not actifs.has(id):
			_creatures[id].queue_free()
			_creatures.erase(id)
