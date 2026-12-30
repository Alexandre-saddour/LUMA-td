class_name Achievements
extends RefCounted
## Compteurs, suivi de la partie et conditions de déblocage des succès.
## Aucune dépendance visuelle ou sonore : la présentation écoute le signal `unlocked`.

signal unlocked(id: String)
signal changed

const CAMPAIGN_MAPS := 30
const MAPS_PER_BIOME := 5
const CLOSE_CALL_DISTANCE := 120.0
const CAMPAIGN_BOSSES := ["roi", "mycelios", "sirocco", "floe", "azalee", "umbro"]
const REINFORCEMENTS := ["pepin", "ouvrier", "wagon", "bourgeon"]
const FOUR_PORTAL_MAPS := [20, 25, 28, 29, 30]
const Definitions := preload("definitions/achievement_catalog.gd")
const TIERS := Definitions.TIERS
const CATEGORIES := Definitions.CATEGORIES
const CATALOG := Definitions.CATALOG

const _BOSS_ACHIEVEMENTS: Dictionary[String, String] = {
	"roi": "boss_roi",
	"mycelios": "boss_mycelios",
	"sirocco": "boss_sirocco",
	"floe": "boss_floe",
	"azalee": "boss_azalee",
	"umbro": "boss_umbro",
}

const _KILL_ACHIEVEMENTS := [
	"eliminations_100", "eliminations_1000", "eliminations_5000", "eliminations_15000",
]

const _INT_COUNTERS := [
	"kills", "waves", "thieves", "figues", "buds",
	"frozen", "impales", "headhunter_best", "max_gold",
]

var unlocked_at: Dictionary[String, int] = {}
var account_stats: AccountStats
var counters: Dictionary = {}
var run_stats: Dictionary = {}
var _progress_cache: Dictionary[String, int] = {}

var _campaign: CampaignData
var _clock: Callable

func _init(campaign: CampaignData, clock: Callable) -> void:
	_campaign = campaign
	_clock = clock
	reset()

func reset() -> void:
	unlocked_at.clear()
	_progress_cache.clear()
	counters = _default_counters()
	run_stats = _default_run_stats()

static func _default_counters() -> Dictionary:
	return {
		"kills": 0,
		"waves": 0,
		"thieves": 0,
		"figues": 0,
		"buds": 0,
		"frozen": 0,
		"impales": 0,
		"headhunter_best": 0,
		"max_gold": 0,
		"bosses": PackedStringArray(),
		"specializations": PackedStringArray(),
		"in_debt": false,
	}

static func _default_run_stats() -> Dictionary:
	return {
		"built": 0,
		"sold": 0,
		"models_used": PackedStringArray(),
		"wave_leaks": 0,
	}

func campaign_species() -> PackedStringArray:
	var result := PackedStringArray()
	for id in _campaign.species:
		if id not in REINFORCEMENTS:
			result.append(id)
	return result

# --- API de consultation (prête pour l’interface et le son) ---

func entry(id: String) -> Dictionary:
	return CATALOG.get(id, {})

func is_unlocked(id: String) -> bool:
	return unlocked_at.has(id)

func timestamp(id: String) -> int:
	return unlocked_at.get(id, 0)

func unlocked_ids() -> PackedStringArray:
	return PackedStringArray(unlocked_at.keys())

func unlocked_count() -> int:
	return unlocked_at.size()

func total_count() -> int:
	return CATALOG.size()

func goal(id: String) -> int:
	return int(CATALOG[id].goal) if CATALOG.has(id) else 1

func progress(id: String) -> int:
	if not CATALOG.has(id):
		return 0
	var target := goal(id)
	if is_unlocked(id):
		return target
	return clampi(_raw_progress(id), 0, target)

func progress_ratio(id: String) -> float:
	var target := goal(id)
	return float(progress(id)) / float(target) if target > 0 else 0.0

func by_category(category: String) -> Array[String]:
	var result: Array[String] = []
	for id in CATALOG:
		if CATALOG[id].category == category:
			result.append(id)
	return result

func category_counts(category: String) -> Dictionary:
	var total := 0
	var done := 0
	for id in CATALOG:
		if CATALOG[id].category == category:
			total += 1
			if is_unlocked(id):
				done += 1
	return {"unlocked": done, "total": total}

func _raw_progress(id: String) -> int:
	match id:
		"tous_les_boss":
			return counters.bosses.size()
		"eliminations_100", "eliminations_1000", "eliminations_5000", "eliminations_15000":
			return counters.kills
		"vagues_50", "vagues_200":
			return counters.waves
		"garde_tresor":
			return counters.thieves
		"avant_eclosion":
			return counters.figues
		"taille_printemps":
			return counters.buds
		"toutes_specs":
			return counters.specializations.size()
		"chasseur_tetes":
			return counters.headhunter_best
		"cage_de_glace":
			return counters.frozen
		"puissance_empalement":
			return counters.impales
		"tresorier", "tresor_archipel":
			return counters.max_gold
		_:
			return _progress_cache.get(id, 0)

# --- Persistance du profil et de la partie active ---

func restore_profile(saved_unlocked: Variant, saved_counters: Variant) -> void:
	reset()
	if saved_unlocked is Dictionary:
		for id in saved_unlocked:
			if id is String and CATALOG.has(id):
				var ts: Variant = saved_unlocked[id]
				unlocked_at[id] = ts if ts is int and ts >= 0 else 0
	elif saved_unlocked is PackedStringArray:
		for id in saved_unlocked:
			if CATALOG.has(id):
				unlocked_at[id] = 0
	if saved_counters is Dictionary:
		for key in _INT_COUNTERS:
			var value: Variant = saved_counters.get(key)
			if value is int and value >= 0:
				counters[key] = value
		var saved_bosses: Variant = saved_counters.get("bosses")
		if saved_bosses is PackedStringArray:
			for id in saved_bosses:
				if id in CAMPAIGN_BOSSES and id not in counters.bosses:
					counters.bosses.append(id)
		var saved_specs: Variant = saved_counters.get("specializations")
		if saved_specs is PackedStringArray:
			for id in saved_specs:
				if id in TowerRank.SPECIALIZATION_NAMES and id not in counters.specializations:
					counters.specializations.append(id)
		if saved_counters.get("in_debt") is bool:
			counters.in_debt = saved_counters.in_debt

func begin_run(game: Simulation) -> void:
	run_stats = _default_run_stats()
	for tower in game.towers:
		if tower:
			_record_model(tower.definition.id)

func capture_run() -> Dictionary:
	return {
		"built": run_stats.built,
		"sold": run_stats.sold,
		"models_used": run_stats.models_used.duplicate(),
		"wave_leaks": run_stats.wave_leaks,
	}

func restore_run(data: Variant, game: Simulation) -> void:
	begin_run(game)
	if not data is Dictionary:
		return
	var built: Variant = data.get("built")
	if built is int and built >= 0:
		run_stats.built = built
	var sold: Variant = data.get("sold")
	if sold is int and sold >= 0:
		run_stats.sold = sold
	var leaks: Variant = data.get("wave_leaks")
	if leaks is int and leaks >= 0:
		run_stats.wave_leaks = leaks
	var models: Variant = data.get("models_used")
	if models is PackedStringArray:
		for id in models:
			_record_model(id)

func _record_model(id: String) -> void:
	if not id.is_empty() and id not in run_stats.models_used:
		run_stats.models_used.append(id)

# --- Déblocage interne ---

func _unlock(id: String, silent := false) -> bool:
	if not CATALOG.has(id) or unlocked_at.has(id):
		return false
	unlocked_at[id] = int(_clock.call())
	if not silent:
		unlocked.emit(id)
		changed.emit()
	return true

# --- Synchronisation de profil (relecture, migration d’ancienne sauvegarde, défaite) ---

func sync_profile(city: CityState, collection: SkinCollection, records: Dictionary[String, int],
		wallet: GoldWallet, target_defaults: Dictionary, silent := true, grant := true) -> void:
	_evaluate_records(records, silent, grant)
	_evaluate_city(city, silent, grant)
	_evaluate_research(city, silent, grant)
	_evaluate_factory(city, silent, grant)
	_evaluate_skins(collection, silent, grant)
	_evaluate_gold(wallet, silent, grant)
	if grant and not target_defaults.is_empty():
		_unlock("ligne_de_mire", silent)
	if grant and SkinCollection.pilot_id(collection.current("pilote")) != "pilote":
		_unlock("nouveau_pilote", silent)

# --- Événements de simulation et de session ---

func on_tower_built(game: Simulation, tower: TowerState) -> void:
	if account_stats:
		account_stats.increase("towers")
	run_stats.built += 1
	_record_model(tower.definition.id)
	if game.gold < 0:
		counters.in_debt = true
	if not game.towers.is_empty() and game.towers.count(null) == 0:
		_unlock("plateau_complet")

func on_tower_upgraded(tower: TowerState) -> void:
	var spec := tower.specialization
	if not spec.is_empty() and spec in TowerRank.SPECIALIZATION_NAMES:
		if spec not in counters.specializations:
			counters.specializations.append(spec)
		_unlock("premiere_spec")
		if counters.specializations.size() >= TowerRank.SPECIALIZATION_NAMES.size():
			_unlock("toutes_specs")
		if spec == TowerRank.HEADHUNTER:
			on_sniper_scored(tower)

func on_tower_sold(wallet: GoldWallet) -> void:
	run_stats.sold += 1
	# Annuler un prêt par simple revente ne compte pas comme un remboursement au combat.
	if counters.in_debt and wallet.balance >= 0:
		counters.in_debt = false
	on_gold_changed(wallet)

func on_wave_launched() -> void:
	run_stats.wave_leaks = 0

func on_mob_spawned(city: CityState) -> void:
	_evaluate_bestiary(city, false, true)

func on_mob_killed(game: Simulation, mob: MobState) -> void:
	if account_stats:
		account_stats.increase("kills")
		# L'or dérobé puis récupéré n'est pas un nouveau gain.
		account_stats.increase("gold_earned", mob.loot)
		if mob.species.boss:
			account_stats.increase("boss_kills")
	counters.kills += 1
	for id: String in _KILL_ACHIEVEMENTS:
		if counters.kills >= goal(id):
			_unlock(id)

	var kind := mob.species.id
	if _BOSS_ACHIEVEMENTS.has(kind):
		if kind not in counters.bosses:
			counters.bosses.append(kind)
		_unlock(_BOSS_ACHIEVEMENTS[kind])
		if counters.bosses.size() >= CAMPAIGN_BOSSES.size():
			_unlock("tous_les_boss")

	if kind == "sautille" and mob.phase == "jump":
		_unlock("en_plein_vol")
	elif kind == "figue":
		counters.figues += 1
		if counters.figues >= goal("avant_eclosion"):
			_unlock("avant_eclosion")
	elif kind == "sablot" and is_zero_approx(mob.ready_at):
		_unlock("sans_enfouissement")
	elif kind == "wagon" and mob.leader and mob.leader.hp > 0 and mob.leader.charges == 0:
		_unlock("deraillement")
	elif kind == "bourgeon":
		counters.buds += 1
		if counters.buds >= goal("taille_printemps"):
			_unlock("taille_printemps")

	if mob.returning and mob.stolen > 0:
		counters.thieves += 1
		_unlock("rends_lor")
		if counters.thieves >= goal("garde_tresor"):
			_unlock("garde_tresor")

	if not mob.returning and mob.route and mob.remaining >= 0.0 and mob.remaining <= CLOSE_CALL_DISTANCE:
		_unlock("juste_a_temps")

	_check_debt_repaid(game.wallet)
	on_gold_changed(game.wallet)

func on_mob_leaked() -> void:
	run_stats.wave_leaks += 1

func on_imprisoned() -> void:
	counters.frozen += 1
	if counters.frozen >= goal("cage_de_glace"):
		_unlock("cage_de_glace")

func on_detonation(kind: String) -> void:
	if kind == TowerRank.IMPALE:
		counters.impales += 1
		if counters.impales >= goal("puissance_empalement"):
			_unlock("puissance_empalement")

func on_inverted(mob: MobState, damage: int) -> void:
	if mob.hp > 0 and damage >= mob.hp:
		_unlock("retour_envoyeur")

func on_sniper_scored(sniper: TowerState) -> void:
	if sniper.kills > counters.headhunter_best:
		counters.headhunter_best = sniper.kills
	if sniper.kills >= goal("chasseur_tetes"):
		_unlock("chasseur_tetes")

func on_wave_cleared(game: Simulation) -> void:
	_complete_wave(game)

func on_match_finished(game: Simulation, won: bool, records: Dictionary[String, int]) -> void:
	if not won:
		if account_stats:
			account_stats.increase("losses")
		counters.in_debt = game.wallet.balance < 0
		return
	if game.auto_won:
		return
	_complete_wave(game)
	if not game.full_victory:
		return
	if account_stats:
		account_stats.increase("wins")
		if records.get(game.level.id, 0) == 3:
			account_stats.perfect(game.level.id)
	_unlock("premiere_victoire")
	_evaluate_records(records, false, true, false)
	if game.life == game.level.start_life:
		_unlock("sans_faute")
		if game.board.routes.size() >= 4:
			_unlock("quatre_horizons")
	if game.life == 1:
		_unlock("sur_le_fil")
	if run_stats.sold == 0 and (run_stats.built > 0 or not run_stats.models_used.is_empty()):
		_unlock("sans_vente")
	if run_stats.models_used.size() == 1 and run_stats.models_used[0] == "luciole":
		_unlock("tout_luciole")
	if TowerState.harmony_level(game.towers) >= 5:
		_unlock("orchestre_defense")

func _complete_wave(game: Simulation) -> void:
	var current := game.current_wave
	if not current:
		return
	if game.wave_defended:
		if account_stats:
			account_stats.increase("waves")
			account_stats.increase("gold_earned", current.definition.reward + current.city_income)
		counters.waves += 1
		if counters.waves >= 50:
			_unlock("vagues_50")
		if counters.waves >= 200:
			_unlock("vagues_200")
		if run_stats.wave_leaks == 0:
			var spec := current.definition
			if spec.regen_percent > 0:
				_unlock("brise_floraison")
			if spec.armor > 0 and spec.momentum_armor == 0:
				_unlock("brise_gres")
			if spec.haste_percent > 0 and spec.momentum_armor == 0:
				_unlock("brise_vent")
			if spec.momentum_armor > 0:
				_unlock("brise_deferlante")
	_check_debt_repaid(game.wallet)
	on_gold_changed(game.wallet)

func _check_debt_repaid(wallet: GoldWallet) -> void:
	if counters.in_debt and wallet.balance >= 0:
		counters.in_debt = false
		_unlock("a_credit")

func on_city_changed(city: CityState) -> void:
	_evaluate_city(city, false, true)
	_evaluate_research(city, false, true)

func on_research_changed(city: CityState) -> void:
	_evaluate_research(city, false, true)

func on_factory_changed(city: CityState) -> void:
	_evaluate_factory(city, false, true)

func on_custom_module_equipped(tower: TowerState) -> void:
	if tower and not tower.custom_modules.is_empty():
		_unlock("sur_mesure")

func on_targeting_saved() -> void:
	_unlock("ligne_de_mire")

func on_skin_purchased(collection: SkinCollection) -> void:
	_evaluate_skins(collection, false, true)
	if SkinCollection.pilot_id(collection.current("pilote")) != "pilote":
		_unlock("nouveau_pilote")

func on_pilot_selected(pilot_id: String) -> void:
	if pilot_id != "pilote":
		_unlock("nouveau_pilote")

func on_gold_changed(wallet: GoldWallet) -> void:
	_evaluate_gold(wallet, false, true)

# --- Évaluateurs d’état ---

func _evaluate_records(records: Dictionary[String, int], silent: bool, grant: bool, include_match_flags := true) -> void:
	var won_maps := 0
	var total_stars := 0
	var best_biome_perfect := 0
	var any_win := false
	var any_perfect := false
	for id in records:
		var stars := int(records[id])
		if stars >= 1:
			any_win = true
		if stars >= 3:
			any_perfect = true
	for biome in CAMPAIGN_MAPS / MAPS_PER_BIOME:
		var perfect_in_biome := 0
		for offset in MAPS_PER_BIOME:
			var number := biome * MAPS_PER_BIOME + offset + 1
			var id: String = _campaign.level_ids.get(number, "")
			if id.is_empty():
				continue
			var stars := int(records.get(id, 0))
			if stars >= 1:
				won_maps += 1
				total_stars += mini(stars, 3)
			if stars >= 3:
				perfect_in_biome += 1
				if grant and include_match_flags and number in FOUR_PORTAL_MAPS:
					_unlock("quatre_horizons", silent)
		best_biome_perfect = maxi(best_biome_perfect, perfect_in_biome)
	_progress_cache["campagne_terminee"] = won_maps
	_progress_cache["biome_parfait"] = best_biome_perfect
	_progress_cache["etoiles_30"] = total_stars
	_progress_cache["etoiles_60"] = total_stars
	_progress_cache["etoiles_90"] = total_stars
	if not grant:
		return
	if any_win:
		_unlock("premiere_victoire", silent)
	if include_match_flags and any_perfect:
		_unlock("sans_faute", silent)
	if best_biome_perfect >= MAPS_PER_BIOME:
		_unlock("biome_parfait", silent)
	if won_maps >= CAMPAIGN_MAPS:
		_unlock("campagne_terminee", silent)
	if total_stars >= 30:
		_unlock("etoiles_30", silent)
	if total_stars >= 60:
		_unlock("etoiles_60", silent)
	if total_stars >= 90:
		_unlock("etoiles_90", silent)

func _evaluate_city(city: CityState, silent: bool, grant: bool) -> void:
	var strategic_done := 0
	for id in CityState.STRATEGIC.values():
		if id in city.built:
			strategic_done += 1
	var islands_count := city.islands.size()
	var happiness_total := int(city.happiness.get("total", 0))
	var built_count := city.built.size()
	_progress_cache["coeur_battant"] = strategic_done
	_progress_cache["explorateur_archipel"] = islands_count
	_progress_cache["iles_souriantes"] = happiness_total
	_progress_cache["archipel_emerveille"] = built_count
	if not grant:
		return
	if CityState.LIGHTHOUSE in city.built:
		_unlock("phare_allume", silent)
	if strategic_done >= CityState.STRATEGIC.size():
		_unlock("coeur_battant", silent)
	if islands_count >= 2:
		_unlock("nouveaux_horizons", silent)
	if not _campaign.islands.is_empty() and islands_count >= _campaign.islands.size():
		_unlock("explorateur_archipel", silent)
	if happiness_total >= 50:
		_unlock("iles_souriantes", silent)
	if built_count >= city.sites.size() and happiness_total >= 100:
		_unlock("archipel_emerveille", silent)

func _evaluate_research(city: CityState, silent: bool, grant: bool) -> void:
	var lab := city.research
	var tech_count := lab.learned.size()
	var study_count := lab.studies.size()
	var module_count := lab.modules.size()
	var crafted_modules := 0
	for id in lab.modules:
		if id != Research.HARMONY:
			crafted_modules += 1
	var complete_branch := false
	for domain in Research.DOMAINS:
		var branch := lab.progress(domain)
		if branch.total > 0 and branch.count == branch.total:
			complete_branch = true
			break
	_progress_cache["savant_citadelle"] = tech_count
	_progress_cache["toutes_etudes"] = study_count
	_progress_cache["vingt_modules"] = module_count
	_progress_cache["tous_modules"] = module_count
	_evaluate_bestiary(city, silent, grant)
	if not grant:
		return
	if tech_count >= 1:
		_unlock("premiere_recherche", silent)
	if complete_branch:
		_unlock("branche_complete", silent)
	if tech_count >= Research.TECH.size():
		_unlock("savant_citadelle", silent)
	if study_count >= 1:
		_unlock("premiere_etude", silent)
	if study_count >= Research.GEN.size():
		_unlock("toutes_etudes", silent)
	if crafted_modules >= 1:
		_unlock("premier_module", silent)
	if module_count >= 20:
		_unlock("vingt_modules", silent)
	if module_count >= Research.MODULES.size():
		_unlock("tous_modules", silent)

func _evaluate_bestiary(city: CityState, silent: bool, grant: bool) -> void:
	var species := campaign_species()
	var seen := 0
	for id in species:
		if city.research.discovered(id):
			seen += 1
	_progress_cache["bestiaire_complet"] = seen
	if grant and not species.is_empty() and seen >= species.size():
		_unlock("bestiaire_complet", silent)

func _evaluate_factory(city: CityState, silent: bool, grant: bool) -> void:
	var owned_models := 0
	var total_upgrades := 0
	var best_tower_upgrades := 0
	var max_per_tower := 0
	for limit in CityState.UPGRADE_LIMITS.values():
		max_per_tower += limit
	for model in CityState.PLAYABLE_TOWERS:
		if city.owns_model(model):
			owned_models += 1
		var tower_upgrades := 0
		for stat in CityState.UPGRADE_LIMITS:
			tower_upgrades += city.upgrade_level(model, stat)
		total_upgrades += tower_upgrades
		best_tower_upgrades = maxi(best_tower_upgrades, tower_upgrades)
	_progress_cache["arsenal_complet"] = owned_models
	_progress_cache["tour_elite"] = best_tower_upgrades
	_progress_cache["usine_maximale"] = total_upgrades
	if not grant:
		return
	if owned_models >= 2:
		_unlock("premier_modele", silent)
	if owned_models >= CityState.PLAYABLE_TOWERS.size():
		_unlock("arsenal_complet", silent)
	if best_tower_upgrades >= max_per_tower:
		_unlock("tour_elite", silent)
	if total_upgrades >= CityState.PLAYABLE_TOWERS.size() * max_per_tower:
		_unlock("usine_maximale", silent)

func _evaluate_skins(collection: SkinCollection, silent: bool, grant: bool) -> void:
	var paid_count := 0
	for id in collection.owned:
		if SkinCollection.PRICES.has(id):
			paid_count += 1
	var best_family := 0
	for family in SkinCollection.FAMILIES:
		if family == SkinCollection.DEFAULT_FAMILY:
			continue
		var count := 0
		for tower in CityState.PLAYABLE_TOWERS:
			if (tower + "_" + family) in collection.owned:
				count += 1
		best_family = maxi(best_family, count)
	_progress_cache["garde_robe"] = paid_count
	_progress_cache["famille_complete"] = best_family
	if not grant:
		return
	if paid_count >= 1:
		_unlock("premier_skin", silent)
	if paid_count >= 15:
		_unlock("garde_robe", silent)
	if best_family >= CityState.PLAYABLE_TOWERS.size():
		_unlock("famille_complete", silent)

func _evaluate_gold(wallet: GoldWallet, silent: bool, grant: bool) -> void:
	if not wallet:
		return
	if account_stats:
		account_stats.keep_best("max_gold", wallet.balance)
	if wallet.balance > counters.max_gold:
		counters.max_gold = wallet.balance
	if not grant:
		return
	if counters.max_gold >= 2500:
		_unlock("tresorier", silent)
	if counters.max_gold >= 10000:
		_unlock("tresor_archipel", silent)
