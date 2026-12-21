class_name TowerState
extends RefCounted

const FIRST := "first"
const NEAREST := "nearest"
const LEAST_HP := "least_hp"
const MOST_HP := "most_hp"
const PRIORITIES := [FIRST, NEAREST, LEAST_HP, MOST_HP]
const RailShot := preload("res://scripts/domain/attacks/rail_shot.gd")

var slot: int
var position: Vector2
var definition: TowerDefinition
var level := 0
var specialization := ""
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
var rail: RailShot
var last_shot := -INF
var changed_at := -INF
var _city: CityState
## Vide = configuration du modèle. Une paire personnalisée appartient au socle.
var custom_modules := PackedStringArray()
var modules: PackedStringArray:
	get:
		return custom_modules if custom_modules else _city.research.loadout(definition.id)
# Compteurs de tir privés à cette tour, remis à zéro entre deux vagues.
var counters := {}
var fitted := PackedStringArray()
var discount := false
var charge_damage := 0
var upgrade_cost: int:
	get:
		if not next_rank:
			return 0
		if discount and level == 0 and "M102" in modules:
			return ceili(next_rank.cost * 0.7)
		return next_rank.cost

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
		var base := _city.damage(definition, level)
		if specialization == TowerRank.HEADHUNTER:
			base = roundi(base * (1.0 + kills * TowerRank.KILL_PERCENT * .01))
		return _boost(base)

func _boost(base: int) -> int:
	return roundi(base * (1.0 + TowerRank.TRANSFER_PERCENT * .01)) if boosted_until > 0 else base

var next_damage: int:
	get:
		return _boost(_city.damage(definition, level + 1)) if next_rank else damage

var radius: float:
	get:
		return INF if specialization == TowerRank.SKY_EYE else normal_radius

var normal_radius: float:
	get:
		return _city.tower_radius(definition, level, custom_modules)

var period: float:
	get:
		return _city.firing_period(definition, level)

var fire_dps: int:
	get:
		return roundi(damage / counters.get("fire_period", period))

var max_level: int:
	get:
		return _city.level_cap(definition)

var next_rank: TowerRank:
	get:
		if level + 1 >= max_level:
			return null
		return definition.ranks[level + 1]

## Le rang courant reste consultable après achat. Une ancienne sauvegarde
## peut aussi avoir payé le rang 5 avant l'introduction des spécialisations.
var specialization_choices: PackedStringArray:
	get:
		if rank.specializations:
			return rank.specializations
		return next_rank.specializations if next_rank else PackedStringArray()

func teamwork_active(mob: MobState, now: float) -> bool:
	return specialization == TowerRank.TEAMWORK and mob.is_weakened(now)

func _init(index: int, point: Vector2, spec: TowerDefinition, city: CityState) -> void:
	slot = index
	position = point
	definition = spec
	_city = city
	paid = rank.cost
	prepare_wave()

func prepare_wave() -> void:
	counters.clear()
	fitted.clear()
	for id in modules:
		if not id.is_empty():
			fitted.append(id)
	# Le Détonateur prend Luciole au même rang comme référence, même sur un canon.
	if "M077" in fitted:
		var luciole: TowerDefinition = load("res://content/towers/luciole.tres")
		charge_damage = roundi(_city.damage(luciole, level) * .60)

## Les exemplaires d’un même modèle partagent une étoile de l’archipel.
static func harmony_level(towers: Array[TowerState]) -> int:
	var models := {}
	for tower in towers:
		if tower:
			models[tower.definition.id] = true
	return mini(5, models.size())
