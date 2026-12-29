class_name MobState
extends RefCounted
## État d’une seule traversée. Les deux fleurs de Duolys ont des positions
## distinctes, mais seule la première porte les PV, les cœurs et le butin.

## Zéro indique une capacité bloquée, une valeur positive un soin perdu.
signal inhibited(mob: MobState, healing: int, now: float)
## Gain effectif après réduction et plafonnement aux PV manquants.
signal healed(amount: int, reduced: bool, now: float)

const FIELD_RADIUS := 163.0
const JUMP_DURATION := 0.94
const HOP_DURATION := 0.6
const HOP_SPEED_FACTOR := 6.75
const WOUND_HEAL_FACTOR := .25
const DEBUFF_MARKS := ["burn", "wound", "beacon", "charge", "burst", "window", "pulled", "block", "relay"]

var id: int
var species: Species
var leader: MobState
var twin := false
var spacing := 0.0
var link_position := Vector2.ZERO
var summoned := false
var hp: int:
	get:
		return leader.hp if twin else hp
	set(value):
		if twin:
			leader.hp = value
		else:
			hp = value
var max_hp: int
var route: GroundPath
var remaining: float:
	get:
		return (route.length if route else 0.0) - distance
var distance := 0.0
var position: Vector2
var angle := 0.0
var spawned_at: float
var last_hit := -INF
## Le vent suit la position. Il n'allonge pas les ralentissements temporaires.
var wind_slow := 0.0
var timed_slow := 0.0
var slow := 0.0:
	get:
		return maxf(timed_slow, wind_slow)
	set(value):
		timed_slow = value
var phase := ""
var phase_end := 0.0
var ready_at := 0.0
var charges := 0
var returning := false
var stolen := 0
var boosted := false
var shield: MobState
var disabled_until := 0.0
var inhibited_until := 0.0
var armor := 0
var momentum_armor := 0
var haste := 1.0
var regen := 0
var next_regen := 0.0
var healed_at := -INF
var marks := {}
var speed_now := 0.0
var injured := false
var previous_distance := 0.0

## Le blindage lié à l’élan disparaît sous 150 % de la vitesse de base.
## Un freinage suffit, quelle que soit sa source.
func impact_armor() -> int:
	if momentum_armor <= 0:
		return armor
	var ratio := speed_now / float(species.speed)
	return armor + roundi(momentum_armor * clampf((ratio - 1.5) / 1.5, 0.0, 1.0))

func is_slowed(now: float) -> bool:
	# Givre peut avoir tiré pendant ce même pas, après le déplacement.
	if twin:
		return leader.is_slowed(now)
	if wind_slow > 0 or (slow > 0 and _slows.is_empty()):
		return true
	if species.slow_factor <= 0:
		return false
	for until in _slows.values():
		if now < until:
			return true
	return false

## Spectre complet et Travail d'équipe reconnaissent les mêmes effets,
## une fois par famille, même quand les deux corps de Duolys sont touchés.
func weakness_count(now: float) -> int:
	var total := int(is_slowed(now)) + int(is_frozen(now)) + int(is_stunned(now))
	total += int(now < disabled_until) + int(now < inhibited_until)
	for key in DEBUFF_MARKS:
		if now < marks.get(key, 0.0) or (twin and now < leader.marks.get(key, 0.0)):
			total += 1
	return total

func is_weakened(now: float) -> bool:
	return weakness_count(now) > 0

func thaw() -> void:
	if twin:
		leader.thaw()
	marks.erase("module_slows")
	marks.erase("brakes")
	_slows.clear()
	slow = 0

var glide := 0.0
var jump_height := 0.0
var shortcut := Vector2.ZERO
var _buried_hp := 0
var _heading := 0.0
var _slows: Dictionary[float, float] = {}

var charging: bool:
	get:
		if species.id == "umbro":
			return phase == "charge"
		return species.charge_factor > 1.0 and hp > 0 and hp * 2 <= max_hp
var targetable: bool:
	get:
		if leader and (leader.hp <= 0 or (spacing > 0 and distance == 0)):
			return false
		return hp > 0 and phase not in ["buried", "ghost", "bloom"]
var loot: int:
	get:
		return 0 if summoned or returning else species.loot

func _init(serial: int, spec: Species, power: float, now: float, start: Vector2) -> void:
	id = serial
	species = spec
	spawned_at = now
	position = start
	max_hp = species.health_at(power)
	hp = max_hp
	match species.id:
		"perline": charges = 5
		"moussu", "carillon", "noctin", "sirocco": charges = 2
		"ruchou": ready_at = now + 2.8
		"bourgeon": ready_at = now + 2.5
		"floe", "azalee": charges = 3

func slow_down(strength: float, until: float) -> void:
	if twin:
		leader.slow_down(strength, until)
	elif strength > 0.0:
		_slows[strength] = maxf(until, _slows.get(strength, 0.0))

## Le bloc ne change pas la phase ni la possibilité de viser sa cible.
## Les deux fleurs de Duolys ont un déplacement commun.
func is_frozen(now: float) -> bool:
	if twin:
		return leader.is_frozen(now)
	return not marks.is_empty() and now < marks.get("ice_until", 0.0)

func is_stunned(now: float) -> bool:
	return now < marks.get("stun", 0.0)

func is_disabled(now: float) -> bool:
	return is_frozen(now) or is_stunned(now)

func is_blocking(now: float) -> bool:
	return now < marks.get("block", 0.0)

func freeze(now: float) -> void:
	if twin:
		leader.freeze(now)
	elif species.slow_factor > 0 and not is_frozen(now):
		marks.ice_start = now
		marks.ice_until = now + TowerRank.FREEZE_DURATION * species.slow_factor
		speed_now = 0.0
		glide = 0.0

func heal(amount: int, now: float) -> void:
	if hp <= 0 or hp >= max_hp or amount <= 0:
		return
	var recoverable := mini(amount, max_hp - hp)
	if now < marks.get("wound", 0.0):
		amount = ceili(amount * WOUND_HEAL_FACTOR)
	amount = mini(amount, recoverable)
	if now < inhibited_until:
		inhibited.emit(self, amount, now)
		return
	_restore_hp(hp + amount, amount < recoverable, now)

func _restore_hp(value: int, reduced: bool, now: float) -> void:
	var gain := value - hp
	hp = value
	if gain > 0:
		healed_at = now
		healed.emit(gain, reduced, now)

func disable_field(now: float, duration: float) -> void:
	disabled_until = maxf(disabled_until, now + duration)
	if species.id == "perline":
		charges = 0
	if phase == "ghost":
		phase = ""
		ready_at = now + 4.0

func field_active(now: float) -> bool:
	if hp <= 0 or now < disabled_until or is_disabled(now):
		return false
	match species.id:
		"boreole", "aimantin": return true
		"bouchon": return now < phase_end
		"umbro": return phase == ""
		"floe": return phase == "signal"
		"lampion": return now >= inhibited_until and fmod(now - spawned_at, 4.0) >= 1.0
	return false

func wounded(now: float, first_wound: bool) -> void:
	if first_wound:
		match species.id:
			"pogo":
				phase = "hop"
				phase_end = now + HOP_DURATION
			"bouchon":
				phase_end = now + 2.0
	if is_disabled(now):
		return
	match species.id:
		"frisson":
			if now >= maxf(ready_at, disabled_until):
				if now < inhibited_until:
					inhibited.emit(self, 0, now)
				else:
					phase = "ghost"
					phase_end = now + 1.12
		"sablot":
			if hp * 10 <= max_hp * 3 and now >= ready_at:
				_buried_hp = hp
				phase = "buried"
				phase_end = now + 2.0
		"umbro":
			if hp * 4 <= max_hp:
				phase = "charge"
			elif phase == "" and hp * 3 <= max_hp * 2:
				phase = "heal"
				ready_at = now + 0.75

func shares_lane(other: MobState) -> bool:
	return route == other.route

## Les deux fleurs de Duolys comptent pour une seule cible de Tir double.
func shares_health(other: MobState) -> bool:
	return (leader if twin else self) == (other.leader if other.twin else other)

func place(path: GroundPath, at: float) -> void:
	route = path
	distance = clampf(at, 0.0, route.length)
	var pose := route.sample(distance)
	position = pose.origin
	angle = pose.get_rotation() + (PI if returning else 0.0)

func _jump(now: float) -> void:
	var from := route.sample(shortcut.x).origin
	var to := route.sample(shortcut.y).origin
	var u := clampf(1.0 - (phase_end - now) / JUMP_DURATION, 0, 1)
	distance = lerpf(shortcut.x, shortcut.y, u)
	position = from.lerp(to, u)
	angle = from.angle_to_point(to)
	jump_height = 4.0 * u * (1.0 - u) * 112.0
	if u >= 1.0:
		place(route, shortcut.y)
		shortcut = Vector2.ZERO
		phase = ""

func _speed(dt: float) -> float:
	var speed := species.speed
	if charging:
		speed *= species.charge_factor
	elif species.id == "vifollet":
		speed += (1.0 - float(hp) / max_hp) * 76.0
	elif species.id == "glissou":
		if slow > 0 or absf(angle_difference(_heading, angle)) > 0.17:
			glide = 0.0
		if glide == 0:
			_heading = angle
		if slow == 0:
			glide = minf(1.0, glide + dt * 0.92)
		speed += glide * 70.0
	if boosted:
		speed = minf(185.0, speed * 1.28)
	return speed * haste * (1.0 - slow)

func advance(path: GroundPath, dt: float, now: float) -> void:
	route = path
	previous_distance = distance
	if regen > 0 and now >= next_regen:
		if targetable:
			heal(regen, now)
		next_regen += .1
		if hp <= 0:
			return
	# Une aura peut se rallumer entre deux impulsions de la tour.
	if species.id == "lampion" and now < inhibited_until and now >= disabled_until and not is_disabled(now):
		var phase_time := fmod(now - spawned_at, 4.0)
		if phase_time >= 1.0 and phase_time - dt < 1.0:
			inhibited.emit(self, 0, now)
	if leader and spacing > 0 and not is_disabled(now) and not is_blocking(now):
		slow = leader.timed_slow
		wind_slow = leader.wind_slow
		place(route, leader.distance - spacing)
		link_position = leader.position
		return
	# Les effets faibles encore actifs reprennent à l’expiration du plus fort.
	var strongest := 0.0
	for strength in _slows.keys():
		if _slows[strength] <= now:
			_slows.erase(strength)
		else:
			strongest = maxf(strongest, strength * species.slow_factor)
	slow = strongest
	if is_disabled(now):
		speed_now = 0.0
		# Reprendre le saut ou l'action au même endroit après le contrôle.
		if phase_end > now - dt:
			phase_end += dt
		if ready_at > now - dt:
			ready_at += dt
		return
	if phase == "buried":
		var progress := clampf(1.0 - (phase_end - now) / 2.0, 0, 1)
		var recovery := max_hp if now >= marks.get("wound", 0.0) else ceili(lerpf(_buried_hp, max_hp, WOUND_HEAL_FACTOR))
		_restore_hp(floori(lerpf(_buried_hp, recovery, progress)), recovery < max_hp, now)
		if now >= phase_end:
			phase = ""
			ready_at = now + 7.0
		return
	if phase == "ghost" and now >= phase_end:
		phase = ""
		ready_at = now + 4.0
	if is_blocking(now):
		speed_now = 0.0
		if phase in ["jump", "hop"]:
			phase_end += dt
		return
	if phase == "jump":
		# La progression du saut dépend de son horloge, pas de _speed().
		phase_end += dt * wind_slow
		_jump(now)
		return
	if phase == "signal" or species.id == "bourgeon":
		return
	speed_now = _speed(dt)
	# Pogo suit la courbe de sa voie, même en l'air. Un ralentissement
	# réduit donc la longueur du bond sans déplacer le point de départ.
	if phase == "hop":
		var u := clampf(1.0 - (phase_end - now) / HOP_DURATION, 0.0, 1.0)
		jump_height = 4.0 * u * (1.0 - u) * 64.0
		var airborne := clampf((phase_end - now + dt) / dt, 0.0, 1.0) if dt > 0 else 0.0
		speed_now *= lerpf(1.0, HOP_SPEED_FACTOR, airborne)
		if now >= phase_end:
			phase = ""
	var next := distance + speed_now * dt * (-1.0 if returning else 1.0)
	if shortcut != Vector2.ZERO and next >= shortcut.x:
		phase = "jump"
		phase_end = now + JUMP_DURATION
		_jump(now)
	else:
		place(route, next)

func rescale_route(ratio: float, now: float) -> void:
	previous_distance *= ratio
	shortcut *= ratio
	place(route, distance * ratio)
	if phase == "jump":
		_jump(now)

## Le vent suit les tours du plateau. Seul le ralentissement temporaire persiste.
func capture_state() -> Dictionary:
	return {
		"hp": hp, "max_hp": max_hp, "distance": distance, "position": position, "angle": angle,
		"spawned_at": spawned_at, "last_hit": last_hit, "slow": timed_slow, "phase": phase,
		"phase_end": phase_end, "ready_at": ready_at, "charges": charges, "returning": returning,
		"stolen": stolen, "boosted": boosted, "disabled_until": disabled_until,
		"inhibited_until": inhibited_until, "armor": armor, "momentum_armor": momentum_armor,
		"haste": haste, "regen": regen, "next_regen": next_regen, "healed_at": healed_at,
		"marks": marks.duplicate(true), "speed_now": speed_now, "injured": injured,
		"previous_distance": previous_distance,
		"glide": glide, "jump_height": jump_height, "shortcut": shortcut, "_buried_hp": _buried_hp,
		"_heading": _heading, "_slows": _slows.duplicate(true), "spacing": spacing,
		"link_position": link_position, "summoned": summoned,
	}

func restore_state(data: Variant) -> bool:
	if not StateFields.accepts(data, capture_state()):
		return false
	hp = data.hp
	max_hp = data.max_hp
	distance = data.distance
	position = data.position
	angle = data.angle
	spawned_at = data.spawned_at
	last_hit = data.last_hit
	slow = data.slow
	phase = data.phase
	phase_end = data.phase_end
	ready_at = data.ready_at
	charges = data.charges
	returning = data.returning
	stolen = data.stolen
	boosted = data.boosted
	disabled_until = data.disabled_until
	inhibited_until = data.inhibited_until
	armor = data.armor
	momentum_armor = data.momentum_armor
	haste = data.haste
	regen = data.regen
	next_regen = data.next_regen
	healed_at = data.healed_at
	marks = data.marks.duplicate(true)
	speed_now = data.speed_now
	injured = data.injured
	previous_distance = data.previous_distance
	glide = data.glide
	jump_height = data.jump_height
	shortcut = data.shortcut
	_buried_hp = data._buried_hp
	_heading = data._heading
	_slows = data._slows.duplicate(true)
	spacing = data.spacing
	link_position = data.link_position
	summoned = data.summoned
	return true
