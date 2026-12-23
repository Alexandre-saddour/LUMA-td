class_name Bestiary
extends RefCounted
## Une fiche par espèce programmée, dans l’ordre de découverte du biome.

class Entry:
	var species: Species
	var counts := PackedInt32Array()
	var total := 0
	var min_hp := 0
	var max_hp := 0

	func _init(kind: Species, wave_count: int) -> void:
		species = kind
		counts.resize(wave_count)

	func add(index: int, count: int, power: float) -> void:
		var hp := species.health_at(power)
		min_hp = mini(min_hp, hp) if total else hp
		max_hp = maxi(max_hp, hp)
		counts[index] += count
		total += count

var level: LevelDefinition
var entries: Array[Entry] = []
var total := 0
var gold := 0

func _init(definition: LevelDefinition) -> void:
	level = definition
	var by_id: Dictionary[String, Entry] = {}
	for i in level.waves.size():
		var wave := level.waves[i]
		gold += wave.reward
		for group in wave.groups:
			gold += group.count * group.species.loot
			var id := group.species.id
			if not by_id.has(id):
				by_id[id] = Entry.new(group.species, level.waves.size())
			by_id[id].add(i, group.count, wave.power)
			total += group.count
	# La première vague peut commencer par la nouvelle rencontre.
	if level.roster:
		for unit in level.roster.units + level.visitors:
			if by_id.has(unit.id):
				entries.append(by_id[unit.id])
	else:
		entries.assign(by_id.values())
