class_name CityActions
extends RefCounted
## Achats autorisés pendant la préparation et aux résultats.
## Une entrée directe doit respecter le même verrou que le menu de la ville.

signal changed(cue: String)
signal purchased
signal refused

const CITY_MENUS: Dictionary[String, String] = {
	"tech": CityState.STRATEGIC.technologie, "factory": CityState.STRATEGIC.usine,
	"lab": CityState.STRATEGIC.genetique, "workshop": CityState.STRATEGIC.atelier,
}

var _flow: SessionFlow
var game: Simulation
var profile: PlayerProfile

var city: CityState:
	get:
		return profile.city
var wallet: GoldWallet:
	get:
		return profile.wallet
var achievements: Achievements:
	get:
		return profile.achievements

func _init(current: Simulation, player: PlayerProfile, flow: SessionFlow) -> void:
	game = current
	profile = player
	_flow = flow

func build_in_city(id: String) -> bool:
	if _flow.current != "city":
		return false
	if not city.build(id, wallet):
		refused.emit()
		return false
	profile.collection.unlock_city_rewards(city.happiness.total)
	achievements.on_city_changed(city)
	# La piste du chantier accompagne déjà la réparation.
	changed.emit("")
	return true

func _using_building(building: String) -> bool:
	return _flow.current == building and CITY_MENUS[building] in city.built

func research(id: String) -> bool:
	if id in Research.TECH and (not city.tech_visible(id) or city.tech_locked(id)):
		return false
	var building := "tech"
	var cue := "study_complete"
	if id in Research.GEN:
		building = "lab"
		cue = "study_start"
	elif id in Research.MODULES:
		building = "workshop"
		cue = "unlock"
	if not _using_building(building):
		return false
	var learned := city.research.learn(id, wallet)
	if learned:
		if id == Research.WORKSHOP_UNLOCK:
			city.modules_revealed = true
		if id == Research.TARGETING:
			profile.apply_defaults(game.towers)
		achievements.on_research_changed(city)
	return _city_purchase(learned, cue)

func validate_study(id: String) -> bool:
	if not _using_building("lab"):
		return false
	var validated := city.research.validate_study(id)
	if validated:
		achievements.on_research_changed(city)
	return _city_purchase(validated, "study_complete")

func equip_module(model: String, slot: int, id: String, local: bool, selected: TowerState) -> bool:
	if not _using_building("workshop") or (local and not selected):
		return false
	if not game.equip_module(model, slot, id, selected if local else null):
		return false
	if local and not selected.custom_modules.is_empty():
		achievements.on_custom_module_equipped(selected)
	changed.emit("select")
	return true

func reset_research() -> void:
	if not _using_building("tech"):
		return
	city.research.restore()
	profile.apply_defaults(game.towers)
	profile.sync_achievements()
	changed.emit("")

func buy_model(id: String) -> bool:
	if not _using_building("factory"):
		return false
	var bought := city.buy_model(id, wallet)
	if bought:
		achievements.on_factory_changed(city)
	return _city_purchase(bought, "purchase")

func upgrade_model(id: String, stat: String) -> bool:
	if not _using_building("factory") or not game.level.tower(id):
		return false
	var upgraded := city.upgrade_model(id, stat, wallet)
	if upgraded:
		achievements.on_factory_changed(city)
	return _city_purchase(upgraded)

func _city_purchase(success: bool, cue := "upgrade") -> bool:
	if not success:
		refused.emit()
		return false
	purchased.emit()
	changed.emit(cue)
	return true
