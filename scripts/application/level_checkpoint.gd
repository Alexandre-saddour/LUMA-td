class_name LevelCheckpoint
extends RefCounted
## Copie de la progression à l’entrée sur la carte, indépendante des achats en cours.

var _gold: int
var _buildings: PackedStringArray
var _research: PackedStringArray
var _studies: PackedStringArray
var _modules: PackedStringArray
var _factory: Dictionary[String, Dictionary]
var _owned: PackedStringArray
var _equipped: PackedStringArray
var _pilot_outfits: Dictionary[String, String]

func _init(wallet: GoldWallet, city: CityState, skins: SkinCollection) -> void:
	_gold = wallet.balance
	_buildings = city.built.duplicate()
	_research = city.research.learned.duplicate()
	_studies = city.research.studies.duplicate()
	_modules = city.research.modules.duplicate()
	_factory = city.factory.duplicate(true)
	_owned = skins.owned.duplicate()
	_equipped = skins.equipped.duplicate()
	_pilot_outfits = skins.pilot_outfits.duplicate()

func restore(wallet: GoldWallet, city: CityState, skins: SkinCollection) -> void:
	# Les références restent partagées avec la simulation et les vues.
	wallet.balance = _gold
	city.restore(_buildings, null, _factory, _research)
	# Les rencontres restent mémorisées, seuls les achats sont annulés.
	city.research.studies = _studies.duplicate()
	city.research.modules = _modules.duplicate()
	skins.restore(_owned, _equipped, _pilot_outfits)
