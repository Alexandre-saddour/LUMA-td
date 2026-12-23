class_name CampaignProgress
extends RefCounted
## Destinations disponibles et progression du prologue, y compris à la reprise.

const SEQUENCES := ["intro", "rebuild"]
var next_level := 0
var defeat_levels: Array[int] = []
var pending_level := 0

## Le registre de la scène peut être incomplet ou propre à un niveau indépendant.
func configure_destinations(current: int, numbers: Array[int]) -> void:
	var others := numbers.duplicate()
	others.erase(current)
	others.sort()
	var index := others.bsearch(current)
	next_level = others[index] if index < others.size() else 0
	var first := clampi(index - 1, 0, maxi(0, others.size() - 2))
	defeat_levels = others.slice(first, first + 2)

func start(profile: PlayerProfile, game: Simulation) -> void:
	profile.record_visit(game.level.id)
	if game.level.number != 1:
		profile.prologue = "complete"
	elif game.state == "won" and profile.prologue == "defend":
		profile.prologue = "rebuild"

func victory(profile: PlayerProfile, game: Simulation) -> void:
	profile.record_stars(game.level.id, game.level.stars(game.life), game.wave == game.waves.size())
	if profile.prologue == "defend" and game.level.number == 1:
		profile.prologue = "rebuild"

## Une séquence ignorée applique immédiatement ses conséquences.
func sequence(profile: PlayerProfile, skip_story: bool) -> String:
	if profile.prologue not in SEQUENCES:
		return ""
	if profile.prologue == "rebuild" and CityState.LIGHTHOUSE in profile.city.built:
		profile.prologue = "complete"
		return ""
	if not skip_story:
		return profile.prologue
	if profile.prologue == "intro":
		profile.prologue = "defend"
	else:
		complete_lighthouse(profile)
	return ""

func complete_lighthouse(profile: PlayerProfile) -> bool:
	var city := profile.city
	if CityState.LIGHTHOUSE not in city.built and not city.build(CityState.LIGHTHOUSE, profile.wallet, true):
		return false
	profile.collection.unlock_city_rewards(city.happiness.total)
	profile.prologue = "complete"
	profile.achievements.on_city_changed(city)
	return true
