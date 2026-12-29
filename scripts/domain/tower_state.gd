class_name TowerState
extends RefCounted

const FIRST := "first"
const NEAREST := "nearest"
const LEAST_HP := "least_hp"
const MOST_HP := "most_hp"
const PRIORITIES := [FIRST, NEAREST, LEAST_HP, MOST_HP]
const HARMONY_PERCENT := 8
const HARMONY_LIMIT := 5
const RailShot := preload("res://scripts/domain/attacks/rail_shot.gd")

## Identifiant de construction indépendant du socle et du moteur.
var build_id: int
var slot: int
var position: Vector2
var definition: TowerDefinition
var level := 0:
	set(value):
		level = value
		refresh_radius()
var specialization := ""
## Un ancien niveau 5 payé avant le choix des branches donne droit à un choix gratuit.
var specialization_prepaid := false
## Le tableau de chasse appartient au Sniper depuis sa construction.
var kills := 0
var boosted_until := 0.0
var paid: int
var cooldown := 0.0
## Horloge de la capacité, indépendante de la cadence des tirs et des vagues.
var ability_ready_at := 0.0
var priority := FIRST
## La prison privilégie les stratégiques même sans la recherche Ciblage
## ou à la reprise d'un ancien socle dont l'option était désactivée.
var strategic_priority_fixed: bool:
	get:
		return specialization == TowerRank.ICE_PRISON
var prioritize_strategic := false:
	get:
		return strategic_priority_fixed or prioritize_strategic
var target: MobState
var second_target: MobState
var aim := Vector2.ZERO
var shot_aim := Vector2.ZERO
## Origine du départ en cours, lue par les animations et le projectile.
var shot_module := ""
var rail: RailShot
var last_shot := -INF
var changed_at := -INF
var _city: CityState
## Vide = configuration du modèle. Une paire personnalisée appartient au socle.
var custom_modules := PackedStringArray()
var configured_modules: PackedStringArray:
	get:
		return custom_modules if custom_modules else _city.research.loadout(definition.id)
## Une autre tour peut déjà porter l’exemplaire unique du montage par défaut.
var restricted_modules := PackedStringArray()
var modules: PackedStringArray:
	get:
		return restricted_modules if restricted_modules else configured_modules

## Valeurs dérivées de la collection et des autres socles, recalculées à la reprise.
var mastery_skins := 0
var living_skins := 0
var family_bonus := false
var mastery: float:
	get:
		return 1.0 + .04 * mastery_skins
var range_factor: float:
	get:
		return mastery * (1.0 + .015 * living_skins) * (1.2 if family_bonus else 1.0)
var has_constellation: bool:
	get:
		for id in modules:
			if id in Research.CONSTELLATIONS:
				return true
		return false
# Compteurs de tir privés à cette tour, remis à zéro entre deux vagues.
var counters := {}
## Dernière impulsion par module. Les états durables restent dans les compteurs.
var triggered_at: Dictionary[String, float] = {}
var fitted := PackedStringArray()
var discount := false
var charge_damage: int:
	get:
		return _city.detonator_damage(level) if "M077" in fitted else 0
var discounted_upgrade: bool:
	get:
		return discount and "M102" in modules and (next_rank != null or can_specialize)

var upgrade_cost: int:
	get:
		var price := 0
		if next_rank:
			price = next_rank.cost
		elif can_specialize and not specialization_prepaid:
			price = rank.specialization_cost
		return ceili(price * 0.7) if discounted_upgrade else price

var affects_all_in_range: bool:
	get:
		return specialization == TowerRank.FIRE_RING or not definition.attack.uses_target()

var can_target: bool:
	get:
		# La prison vise une seule victime en plus de l'onde de Givre.
		return specialization == TowerRank.ICE_PRISON or (definition.id != "artillerie" and not affects_all_in_range)

var can_configure_targeting: bool:
	get:
		return can_target and _city.targeting_unlocked

var rank: TowerRank:
	get:
		return definition.ranks[level]

var damage: int:
	get:
		var base := base_damage(level)
		if specialization == TowerRank.HEADHUNTER:
			base = roundi(base * (1.0 + kills * TowerRank.KILL_PERCENT * .01))
		return _boost(base)

func base_damage(at_level: int) -> int:
	return roundi(_city.damage(definition, at_level) * mastery * (1.0 + .02 * living_skins))

func _boost(base: int) -> int:
	return roundi(base * (1.0 + TowerRank.TRANSFER_PERCENT * .01)) if boosted_until > 0 else base

var next_damage: int:
	get:
		return _boost(base_damage(level + 1)) if next_rank else damage

var radius: float:
	get:
		if specialization == TowerRank.SKY_EYE:
			return INF
		if specialization == TowerRank.FIRE_RING:
			var scale: float = counters.get("ring_width", 1.0)
			return normal_radius * scale
		return normal_radius

## Portée dérivée hors sauvegarde. La largeur du cercle reste propre au tir.
var normal_radius: float

func refresh_radius() -> void:
	normal_radius = _city.tower_radius(definition, level) * range_factor

## L'Usine élargit l'explosion quand le tir couvre déjà toute la carte.
var blast_radius: float:
	get:
		if is_inf(rank.radius):
			return rank.blast * mastery * (1.0 + _city.bonus_percent(definition.id, "range") / 100.0)
		return rank.blast * mastery

## Longue course garde un seuil fini même quand la visée est illimitée.
var distance_reference: float:
	get:
		if is_inf(rank.radius):
			return 3000.0
		return normal_radius if specialization == TowerRank.SKY_EYE else radius

var period: float:
	get:
		return _city.firing_period(definition, level) / mastery

func ability_cooldown(choice: String) -> float:
	return TowerRank.AUTO_COOLDOWNS[choice] / mastery

var fire_dps: int:
	get:
		var power := damage
		for ring in counters.get("rings", {}).values():
			# Les cercles de réglage ne couvrent qu'une partie de la zone.
			if not ring.has("point"):
				power += ring.damage
		return roundi(power / counters.get("fire_period", period))

var max_level: int:
	get:
		return _city.level_cap(definition)

var next_rank: TowerRank:
	get:
		if level + 1 >= max_level:
			return null
		return definition.ranks[level + 1]

var specialization_locked: bool:
	get:
		return not rank.specializations.is_empty() and not specialization and not specialization_prepaid \
			and not _city.specializations_unlocked(definition.id)

## Le menu reste consultable après achat.
var specialization_choices: PackedStringArray:
	get:
		return PackedStringArray() if specialization_locked else rank.specializations

var can_specialize: bool:
	get:
		return not specialization and not specialization_choices.is_empty()

func teamwork_active(mob: MobState, now: float) -> bool:
	return specialization == TowerRank.TEAMWORK and mob.is_weakened(now)

func _init(index: int, point: Vector2, spec: TowerDefinition, city: CityState, now := 0.0) -> void:
	slot = index
	build_id = index + 1
	position = point
	definition = spec
	_city = city
	_city.range_changed.connect(refresh_radius)
	refresh_radius()
	paid = rank.cost
	prepare_wave(now)

func prepare_wave(now := 0.0) -> void:
	counters.clear()
	shot_module = ""
	triggered_at.clear()
	sync_modules()
	if "M005" in fitted:
		counters.reserve_at = now + 3.0

func sync_modules() -> void:
	fitted.clear()
	for id in modules:
		if not id.is_empty():
			fitted.append(id)

## Les exemplaires d’un même modèle partagent une étoile de l’archipel.
static func harmony_level(towers: Array[TowerState]) -> int:
	var models := {}
	for tower in towers:
		if tower:
			models[tower.definition.id] = true
	return mini(HARMONY_LIMIT, models.size())

func capture_state() -> Dictionary:
	return {
		"level": level, "paid": paid, "cooldown": cooldown, "priority": priority,
		"prioritize_strategic": prioritize_strategic, "aim": aim, "shot_aim": shot_aim,
		"last_shot": last_shot, "changed_at": changed_at, "custom_modules": custom_modules.duplicate(),
		"counters": counters.duplicate(true), "fitted": fitted.duplicate(), "discount": discount,
		"specialization": specialization, "specialization_prepaid": specialization_prepaid,
		"kills": kills, "boosted_until": boosted_until,
		"ability_ready_at": ability_ready_at,
	}

func restore_state(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	data = data.duplicate()
	data.merge({"specialization": "", "specialization_prepaid": false,
		"kills": 0, "boosted_until": 0.0, "ability_ready_at": 0.0})
	if not StateFields.accepts(data, capture_state()):
		return false
	# Les anciens rangs 4 et 5 conservent les montants payés et le choix du socle.
	if data.level in [3, 4] and definition.id in CityState.PLAYABLE_TOWERS:
		if data.level == 3 and data.specialization:
			return false
		data.specialization_prepaid = data.level == 4 and not data.specialization
		data.level = TowerDefinition.MAX_LEVEL - 1
	if data.level < 0 or data.level >= max_level or data.kills < 0:
		return false
	var choices := definition.ranks[data.level].specializations
	if data.specialization and data.specialization not in choices:
		return false
	if data.specialization_prepaid and (data.specialization or choices.is_empty()):
		return false
	level = data.level
	specialization_prepaid = data.specialization_prepaid
	paid = data.paid
	cooldown = data.cooldown
	priority = data.priority
	prioritize_strategic = data.prioritize_strategic
	aim = data.aim
	shot_aim = data.shot_aim
	last_shot = data.last_shot
	changed_at = data.changed_at
	custom_modules = data.custom_modules.duplicate()
	counters = data.counters.duplicate(true)
	fitted = data.fitted.duplicate()
	discount = data.discount
	specialization = data.specialization
	kills = data.kills
	boosted_until = data.boosted_until
	ability_ready_at = data.ability_ready_at
	return true
