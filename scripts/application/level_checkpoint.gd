class_name LevelCheckpoint
extends RefCounted
## Copie de la progression à l’entrée sur la carte, indépendante des achats en cours.

var _gold: int
var _buildings: PackedStringArray
var _research: PackedStringArray
var _active_study: String
var _studies: PackedStringArray
var _modules: PackedStringArray
var _modules_revealed: bool
var _equipment: Dictionary[String, PackedStringArray]
var _factory: Dictionary[String, Dictionary]
var _owned: PackedStringArray
var _equipped: PackedStringArray
var _pilot_outfits: Dictionary[String, String]

func _init(wallet: GoldWallet, city: CityState, skins: SkinCollection) -> void:
	_gold = wallet.balance
	capture_unlocks(city, skins)
	_equipment = city.research.equipment.duplicate(true)
	_equipped = skins.equipped.duplicate()
	_pilot_outfits = skins.pilot_outfits.duplicate()

## Les déblocages Admin sont acquis même si la tentative se termine par une défaite.
func capture_unlocks(city: CityState, skins: SkinCollection) -> void:
	_buildings = city.built.duplicate()
	_research = city.research.learned.duplicate()
	_active_study = city.research.active_study
	_studies = city.research.studies.duplicate()
	_modules = city.research.modules.duplicate()
	_modules_revealed = city.modules_revealed
	_factory = city.factory.duplicate(true)
	_owned = skins.owned.duplicate()

func restore(wallet: GoldWallet, city: CityState, skins: SkinCollection) -> void:
	# Les références restent partagées avec la simulation et les vues.
	wallet.balance = _gold
	city.modules_revealed = _modules_revealed
	city.restore(_buildings, null, _factory, _research)
	skins.restore(_owned, _equipped, _pilot_outfits, city.happiness.total)
	# Garder les rencontres et les éliminations de l’étude déjà payée à l’entrée.
	# Un lancement remboursé avec les achats de la carte ne compte plus.
	city.research.restore_collection(city.research.kills, _studies, _modules, _active_study)
	city.research.restore_equipment(_equipment, city.module_slots)

func capture_state() -> Dictionary:
	return {
		"_gold": _gold, "_buildings": _buildings.duplicate(),
		"_research": _research.duplicate(), "_active_study": _active_study,
		"_studies": _studies.duplicate(), "_modules": _modules.duplicate(),
		"_modules_revealed": _modules_revealed,
		"_equipment": _equipment.duplicate(true), "_factory": _factory.duplicate(true),
		"_owned": _owned.duplicate(), "_equipped": _equipped.duplicate(), "_pilot_outfits": _pilot_outfits.duplicate(true),
	}

func restore_state(data: Variant) -> bool:
	var expected := capture_state()
	expected.erase("_modules_revealed")
	if not StateFields.accepts(data, expected):
		return false
	if data.has("_modules_revealed") and not data._modules_revealed is bool:
		return false
	_gold = data._gold
	_buildings = data._buildings.duplicate()
	_research = data._research.duplicate()
	_active_study = data._active_study
	_studies = data._studies.duplicate()
	_modules = data._modules.duplicate()
	_modules_revealed = data._modules_revealed if data.has("_modules_revealed") else (
		Research.WORKSHOP_UNLOCK in _research or CityState.STRATEGIC.atelier in _buildings or CityState.STRATEGIC.genetique in _buildings)
	_equipment = data._equipment.duplicate(true)
	_factory = data._factory.duplicate(true)
	_owned = data._owned.duplicate()
	_equipped = data._equipped.duplicate()
	_pilot_outfits = data._pilot_outfits.duplicate(true)
	return true
