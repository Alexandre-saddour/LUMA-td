class_name TowerDefinition
extends Resource
## Identifiant stable pour les socles et les apparences. Les rangs sont ordonnés.

const MAX_LEVEL := 3

@export var id: String
@export var display_name: String
@export var tag: String
@export var summary: String
@export var attack: TowerAttack
@export var ranks: Array[TowerRank]

func validation_error() -> String:
	if id.strip_edges().is_empty() or display_name.is_empty():
		return "Identifiant ou nom de tour invalide."
	if not attack or ranks.is_empty():
		return "%s doit avoir une attaque et au moins un rang." % id
	for i in ranks.size():
		if not ranks[i] or not ranks[i].is_valid() or not attack.supports(ranks[i]):
			return "%s, rang %d incompatible avec l’attaque ou incomplet." % [id, i + 1]
		for choice in ranks[i].specializations:
			if i + 1 != MAX_LEVEL or i != ranks.size() - 1 or not _supports_choice(choice, ranks[i]):
				return "%s, spécialisation incompatible avec le rang ou l’attaque." % id
	return ""

func _supports_choice(choice: String, rank: TowerRank) -> bool:
	match choice:
		TowerRank.DOUBLE_SHOT, TowerRank.TEAMWORK:
			return id == "luciole" and attack is DirectAttack
		TowerRank.BLIZZARD, TowerRank.ICE_PRISON:
			return id == "givre" and attack is PulseAttack and rank.slow > 0
		TowerRank.BLAZE, TowerRank.FIRE_RING:
			return id == "comete" and attack is SplashAttack
		TowerRank.SKY_EYE, TowerRank.HEADHUNTER:
			return id == "sniper" and attack is DirectAttack
		TowerRank.TRANSFER, TowerRank.INVERSION:
			return id == "inhibitrice" and attack is PulseAttack
		TowerRank.MAGNET, TowerRank.SHORT_CIRCUIT:
			return id == "iem" and attack is PulseAttack
		TowerRank.CRUSHER, TowerRank.CARPET:
			return id == "artillerie" and attack is SplashAttack
		TowerRank.IMPALE, TowerRank.ROADBLOCK:
			return id == "canon" and attack is DirectAttack
		TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT:
			return id == "railgun" and attack is DirectAttack
	return false
