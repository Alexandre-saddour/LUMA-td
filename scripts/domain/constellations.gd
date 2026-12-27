extends RefCounted
## Les porteurs et les intersections dépendent du plateau, jamais des sprites.
## On ne parcourt les courbes qu’à la modification du montage ou des voies.

const COLLECTION_LIMIT := 12
const FAMILY_LIMIT := 3

var bearers: Dictionary[String, TowerState] = {}
var relatives: Array[TowerState] = []
var partner: TowerState
var _crossings := {}

func refresh(board: BoardLayout, open_portals: int, towers: Array[TowerState], city: CityState) -> void:
	bearers.clear()
	relatives.clear()
	partner = null
	_crossings.clear()
	# Les montages personnalisés priment. Pour un modèle, la première tour
	# construite garde le module, quel que soit l’ordre des socles.
	for tower in towers:
		if not tower:
			continue
		tower.restricted_modules.clear()
		tower.mastery_skins = 0
		tower.living_skins = 0
		tower.family_bonus = false
		for id in tower.configured_modules:
			if id not in Research.CONSTELLATIONS or not city.research.can_fit(tower.definition.id, id):
				continue
			var other: TowerState = bearers.get(id)
			if not other or _precedes(tower, other):
				bearers[id] = tower
	var worn := {}
	var distinct := {}
	for tower in towers:
		if not tower:
			continue
		var pair := tower.configured_modules
		var unique := false
		for i in pair.size():
			var id := pair[i]
			if id not in Research.CONSTELLATIONS:
				continue
			unique = true
			if bearers.get(id) != tower or pair.find(id) != i:
				if not tower.restricted_modules:
					tower.restricted_modules = pair.duplicate()
				tower.restricted_modules[i] = ""
		if unique or _has_constellation(tower.fitted):
			tower.sync_modules()
		if bearers.is_empty():
			continue
		var skin := city.skins.worn_tower_skin(tower.definition.id)
		if skin:
			worn[tower] = skin
			distinct[skin] = true
	if Research.MASTERY in bearers:
		var artist := bearers[Research.MASTERY]
		artist.mastery_skins = city.skins.tower_count(artist.definition.id)
	if Research.LIVING in bearers:
		bearers[Research.LIVING].living_skins = mini(COLLECTION_LIMIT, distinct.size())
	if bearers.get(Research.FAMILY) in worn:
		var source := bearers[Research.FAMILY]
		var family: String = worn[source].get_slice("_", 1)
		for tower in _nearest(board.route, source, worn):
			if worn[tower].get_slice("_", 1) == family:
				tower.family_bonus = true
				relatives.append(tower)
				if relatives.size() == FAMILY_LIMIT:
					break
	if bearers.get(Research.THREAD) in worn:
		_link(board, open_portals, worn)
	# Une tour peut aussi avoir perdu son bonus ou son dernier porteur.
	for tower in towers:
		if tower:
			tower.refresh_radius()

func _has_constellation(ids: PackedStringArray) -> bool:
	for id in ids:
		if id in Research.CONSTELLATIONS:
			return true
	return false

func _precedes(tower: TowerState, other: TowerState) -> bool:
	if tower.custom_modules.is_empty() != other.custom_modules.is_empty():
		return not tower.custom_modules.is_empty()
	return tower.build_id < other.build_id

func _nearest(path: GroundPath, source: TowerState, worn: Dictionary) -> Array:
	var candidates := worn.keys()
	candidates.erase(source)
	candidates.sort_custom(func(a: TowerState, b: TowerState):
		var da := path.distance(source.position, a.position)
		var db := path.distance(source.position, b.position)
		return a.slot < b.slot if da == db else da < db)
	return candidates

func _link(board: BoardLayout, open_portals: int, worn: Dictionary) -> void:
	var source := bearers[Research.THREAD]
	for candidate in _nearest(board.route, source, worn):
		for i in open_portals:
			var path := board.routes[i]
			var cuts := path.crossings(source.position, candidate.position)
			if cuts:
				_crossings[path] = cuts
		if _crossings:
			partner = candidate
			return

## Une cible par tir. Ni les autres victimes d’une zone ni les critiques
## conditionnels n’entrent dans le calcul. Les deux rangs sont lus à l’impact.
func thread_damage() -> float:
	if not partner:
		return 0.0
	var source := bearers[Research.THREAD]
	return maxf(10.0, .75 * (source.damage / source.period + partner.damage / partner.period) * .5)

func cross(combat: Combat, mob: MobState, start: float) -> void:
	if start == mob.distance or not mob.targetable or not _crossings.has(mob.route):
		return
	# L’intervalle semi-ouvert évite les doubles impacts au sommet d’un pas.
	# La même règle vaut au retour, lors d’un recul ou d’une attraction.
	for cut in _crossings[mob.route]:
		if (start < cut) != (mob.distance < cut):
			_strike(combat, mob, mob.route.sample(cut).origin)
			if not mob.targetable:
				break

func cross_jump(combat: Combat, mob: MobState, start: Vector2) -> void:
	if start == mob.position or not mob.targetable:
		return
	var origin := bearers[Research.THREAD].position
	var axis := partner.position - origin
	var before := axis.cross(start - origin)
	var after := axis.cross(mob.position - origin)
	if (before < 0) != (after < 0):
		var hit := start.lerp(mob.position, before / (before - after))
		var along := axis.dot(hit - origin)
		if along > 0 and along < axis.length_squared():
			_strike(combat, mob, hit)

func _strike(combat: Combat, mob: MobState, point: Vector2) -> void:
	var source := bearers[Research.THREAD]
	combat.trigger_module(source, Research.THREAD, point)
	mob.slow_down(.30, combat.time + 2.0)
	if combat.hit(mob, roundi(thread_damage()), false, source) and mob.hp == 0:
		ModuleImpact.on_kill(combat, source, mob)
