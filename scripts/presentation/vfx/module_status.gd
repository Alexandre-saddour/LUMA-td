extends RefCounted
## Même lecture des compteurs pour le socle et le bandeau de la tour sélectionnée.
## Temps de simulation uniquement. Un éclair de tir ne prolonge jamais un bonus continu.
const FLASH := .42
const Rules := preload("res://scripts/domain/module_effects.gd")
const GOLD := Color("ffce59")
const SKY := Color("53e5ff")
const MINT := Color("63ffd2")
const PINK := Color("ff82bc")
const LILAC := Color("cda1ff")
const FIRE := Color("ff8953")
const ACID := Color("bef651")
const SLOWS := ["M085", "M093"]
const MARKS := {
	"M001": ["burn", 2.0], "M022": ["wound", 3.0], "M073": ["relay", Rules.RELAY_WINDOW],
	"M033": ["burst", 2.0], "M077": ["charge", 2.0], "M079": ["beacon", 2.5],
	"M090": ["window", 1.5]
}

static func color(id: String) -> Color:
	match id:
		Research.LIVING: return SKY
		Research.FAMILY: return MINT
		Research.MASTERY: return GOLD
		Research.THREAD: return LILAC
		"M001", "M024", "M033", "M055", "M077", "M083": return FIRE
		"M005", "M008", "M009", "M013", "M030", "M081", "M102", "M103": return GOLD
		"M011", "M016", "M017", "M020", "M022", "M068", "M079", "M090": return PINK
		"M007", "M015", "M035", "M080", "M089", "M100", "M101": return MINT
		"M076": return ACID
		"M002", "M078", "M082", "M087", "M091", "M092", "M094": return LILAC
		_: return SKY

static func pulse(tower: TowerState, id: String, now: float) -> float:
	return clampf(1.0 - (now - tower.triggered_at.get(id, -INF)) / FLASH, 0, 1)

## Une tour peut encore avoir des cibles marquées quand une autre freine déjà.
static func braking(tower: TowerState, game: Simulation) -> float:
	var end := game.time
	for mob in game.mobs:
		if mob.hp > 0 and mob.marks.has("brakes"):
			end = maxf(end, mob.marks.brakes.get(tower.build_id, 0.0))
	return end - game.time

## Plusieurs cibles ou flaques peuvent dépendre de la même tour. La dernière
## expiration pilote le voyant. Consommer une marque l'éteint immédiatement.
static func remaining(tower: TowerState, id: String, game: Simulation) -> float:
	var end := game.time
	if id == "M076":
		for pool in game.acid_zones:
			if pool.owner == tower.build_id:
				end = maxf(end, pool.until)
	elif id in SLOWS:
		var key := "%s_%d" % [id, tower.build_id]
		for mob in game.mobs:
			if mob.hp > 0 and mob.marks.has("module_slows"):
				end = maxf(end, mob.marks.module_slows.get(key, 0.0))
	else:
		var key: String = MARKS[id][0]
		var owner := key + "_owner"
		for mob in game.mobs:
			if mob.hp > 0 and mob.marks.get(owner, 0) == tower.build_id:
				end = maxf(end, mob.marks.get(key, 0.0))
	return end - game.time

## 0 = éteint. La couronne indique une durée restante ou une réserve cumulée.
static func fill(tower: TowerState, id: String, game: Simulation) -> float:
	if id == "M102":
		return 1.0 if tower.discounted_upgrade else 0.0
	if id == Research.HARMONY:
		return float(TowerState.harmony_level(game.towers)) / TowerState.HARMONY_LIMIT
	match id:
		Research.LIVING: return float(tower.living_skins) / Simulation.Constellations.COLLECTION_LIMIT
		Research.FAMILY: return float(game.constellations.relatives.size()) / Simulation.Constellations.FAMILY_LIMIT
		Research.MASTERY: return float(tower.mastery_skins > 0)
		Research.THREAD: return float(game.constellations.partner != null)
	if game.state != "wave":
		return 0.0
	var c := tower.counters
	var t := game.time
	if id == "M073":
		var left := braking(tower, game)
		if left > 0:
			return minf(1.0, left / Rules.BRAKE_DURATION)
	if id in SLOWS:
		if tower.specialization == TowerRank.BLIZZARD and id == "M085":
			return float(c.get(id, false))
		var span: float = tower.definition.attack.duration + (1.2 if id == "M093" else 0.0)
		return minf(1.0, remaining(tower, id, game) / span)
	if id in MARKS or id == "M076":
		var duration: float = Rules.ACID_DURATION if id == "M076" else MARKS[id][1]
		return minf(1.0, remaining(tower, id, game) / duration)
	match id:
		"M003": return c.get("streak", 0) / float(Rules.STREAK_LIMIT)
		"M005": return 1.0 if c.has("backup") or t >= c.get("reserve_at", INF) else 0.0
		"M006": return .5 if c.has("burst") or c.has("combined") else pulse(tower, id, t)
		"M007": return clampf((t - c.get("since", t)) / 5.5, 0.0, 1.0)
		"M008", "M100", "M101": return 1.0 if c.get(id, false) else 0.0
		"M009":
			var count: int = c.get("rounds", 0) % 4
			return count / 4.0 if count else pulse(tower, id, t)
		"M011":
			var end: float = c.get("grace", 0.0)
			return (end - t) / (end - c.grace_start) if end > t else 0.0
		"M030":
			var width := maxf(c.get("width", 1.0), c.get("ring_width", 1.0))
			return clampf((width - 1.0) / (Rules.WIDTH_STEP * Rules.WIDTH_LIMIT), 0, 1)
		"M055": return float(c.get("mines", []).size()) / Rules.MINE_LIMIT
		"M081": return float(c.get("missed", false))
		"M094": return c.get("charges", 0) / 4.0
		_: return pulse(tower, id, t)

static func label(tower: TowerState, id: String, game: Simulation, value: float) -> String:
	if id == "M004":
		return "Passif"
	if id == "M102":
		return "−30 %" if value else ""
	if id == Research.HARMONY:
		return "+%d %%" % roundi(value * TowerState.HARMONY_LIMIT * TowerState.HARMONY_PERCENT)
	match id:
		Research.LIVING: return "%d / %d" % [tower.living_skins, Simulation.Constellations.COLLECTION_LIMIT]
		Research.FAMILY: return "%d / %d" % [game.constellations.relatives.size(), Simulation.Constellations.FAMILY_LIMIT]
		Research.MASTERY: return "+%d %%" % roundi((tower.mastery - 1.0) * 100)
		Research.THREAD: return "%d dégâts" % roundi(game.constellations.thread_damage()) if value else "Sans lien"
	if game.state != "wave":
		return ""
	var c := tower.counters
	if not value:
		if id == "M005":
			if pulse(tower, id, game.time):
				return "Déclenché"
			return _seconds(c.reserve_at - game.time)
		if id == "M055" and c.has("mine_since"):
			return _seconds(c.mine_since + Rules.MINE_DELAY - game.time)
		if id in ["M008", "M100", "M101"]:
			return "En attente"
		return ""
	if id == "M073":
		var left := braking(tower, game)
		return "Frein " + _seconds(left) if left > 0 else "Marque " + _seconds(remaining(tower, id, game))
	if id in MARKS or id == "M076" or id in SLOWS:
		if tower.specialization == TowerRank.BLIZZARD and id == "M085":
			return "Actif"
		return _seconds(remaining(tower, id, game))
	match id:
		"M003": return "%d / %d" % [c.streak, Rules.STREAK_LIMIT]
		"M005", "M081": return "Prêt"
		"M006": return "1 / 2" if c.has("burst") or c.has("combined") else "2 / 2"
		"M007": return "+%d %%" % roundi(22 * value)
		"M009": return "%d / 4" % (c.rounds % 4 if c.rounds % 4 else 4)
		"M011": return _seconds(c.grace - game.time)
		"M013": return "Lourd" if c.rounds % 2 else "Rapide"
		"M030": return "+%d %%" % roundi(100 * Rules.WIDTH_STEP * Rules.WIDTH_LIMIT * value)
		"M055": return "%d / %d" % [c.mines.size(), Rules.MINE_LIMIT]
		"M094": return "%d / 4" % c.charges
		"M008", "M100", "M101": return "Actif"
		_: return "Déclenché"

static func _seconds(duration: float) -> String:
	return ("%.1f s" % (ceilf(duration * 10) / 10.0)).replace(".", ",")
