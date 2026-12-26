@tool
class_name CreatureSkin
extends Resource

@export var right: Texture2D
@export var left: Texture2D
@export var hit: Texture2D
@export var charge: Texture2D
@export var width := 68.0
@export var bar_width := 68.0
@export var flying := false
@export var hit_height := 31.0
@export var projectile_height := 29.0
## Position du centre de rotation dans le canevas WebP, avant la mise à l’échelle.
@export var pivot := Vector2.ZERO
@export var variants: Dictionary[String, Texture2D]
## Les poses et renforts consultables dans la fiche de la créature.
@export var portraits: Dictionary[String, Texture2D]

const FLIGHT_HEIGHT := 22.0

func scaled(factor: float) -> CreatureSkin:
	var style := duplicate() as CreatureSkin
	style.width *= factor
	style.bar_width *= factor
	# La hauteur de vol au-dessus de la piste reste celle de la trajectoire.
	var altitude := FLIGHT_HEIGHT if flying else 0.0
	style.hit_height = altitude + (hit_height - altitude) * factor
	style.projectile_height = altitude + (projectile_height - altitude) * factor
	return style

func frame(mob: MobState, now: float, reacting := false) -> Texture2D:
	var pose := ""
	match mob.species.id:
		"pogo":
			if mob.jump_height > 0: pose = "pogo_bond"
			elif mob.injured and mob.phase.is_empty(): pose = "pogo_apres"
		"bouchon":
			if mob.field_active(now): pose = "bouchon_aggro"
		"duvet":
			if mob.charges == 2: pose = "duvet_grand"
			elif mob.charges == 1: pose = "duvet_moyen_stable" if mob.injured else "duvet_moyen"
			elif mob.injured: pose = "duvet_petit_stable"
		"sautille":
			if mob.shortcut != Vector2.ZERO and mob.distance >= mob.shortcut.x - 106:
				pose = "sautille_elan"
		"vifollet":
			if mob.hp < mob.max_hp: pose = "vifollet_flamme"
		"moussu":
			if mob.phase == "flowers" or now - mob.healed_at < 0.4: pose = "moussu_fleurs"
		"lampion":
			if not mob.field_active(now): pose = "lampion_eteint"
		"figue":
			if mob.phase == "opening": pose = "figue_eclosion"
		"chapardeur":
			if mob.stolen > 0: pose = "chapardeur_butin"
		"sablot":
			if mob.phase == "buried": pose = "sablot_enfoui"
		"perline":
			if mob.charges == 0: pose = "perline_epuisee"
		"ruchou":
			if mob.ready_at - now < 0.55: pose = "ruchou_envol"
		"carillon":
			if mob.charges == 0: pose = "carillon_epuise"
		"duolys":
			if mob.twin: pose = "duolys_lilas"
		"frisson":
			if now < mob.ready_at: pose = "frisson_recharge"
		"aimantin":
			if not mob.field_active(now): pose = "aimantin_inactif"
		"mycelios":
			if mob.charging: pose = "mycelios_charge"
		"floe":
			if mob.phase == "signal": pose = "floe_signal"
		"bourgeon":
			if mob.phase == "opening": pose = "bourgeon_ouverture"
			if mob.phase == "bloom": pose = "bourgeon_fleur"
		"umbro":
			if mob.charging: pose = "umbro_charge"
			elif mob.phase == "heal": pose = "umbro_soin"
			elif not mob.field_active(now): pose = "umbro_iem"
	if reacting and hit:
		return variants.get(pose + "_surprise", hit) if pose else hit
	return variants.get(pose, charge if charge and mob.charging else right)
