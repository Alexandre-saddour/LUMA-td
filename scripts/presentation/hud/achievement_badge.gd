class_name AchievementBadge
extends RefCounted
## Dessin vectoriel partagé des médailles, paliers et icônes de catégories de succès.

const AA := preload("../vfx/succes/contour.gd")
const TIER_STYLES := {
	"bronze": {
		"label": "BRONZE",
		"accent": Color("f2a86b"),
		"rim": Color("ffd0a3"),
		"fill": Color("4a2815"),
		"core": Color("2a150b"),
		"glow": Color("f2a86b38"),
	},
	"argent": {
		"label": "ARGENT",
		"accent": Color("b9dcff"),
		"rim": Color("eaf5ff"),
		"fill": Color("214066"),
		"core": Color("11243d"),
		"glow": Color("b9dcff36"),
	},
	"or": {
		"label": "OR",
		"accent": Color("ffe066"),
		"rim": Color("fff5ba"),
		"fill": Color("543b0e"),
		"core": Color("2e1f06"),
		"glow": Color("ffe06644"),
	},
}

const LOCKED_STYLE := {
	"accent": Color("597aa6"),
	"rim": Color("7999c4"),
	"fill": Color("11284b"),
	"core": Color("0a1933"),
	"glow": Color("38578120"),
}

static func style_for(tier: String, unlocked := true) -> Dictionary:
	if not unlocked:
		return LOCKED_STYLE
	return TIER_STYLES.get(tier, TIER_STYLES.bronze)

static func tier_label(tier: String) -> String:
	return TIER_STYLES.get(tier, TIER_STYLES.bronze).label

static func tier_accent(tier: String) -> Color:
	return TIER_STYLES.get(tier, TIER_STYLES.bronze).accent

static func draw_medallion(canvas: HudCanvas, center: Vector2, radius: float,
		category: String, tier: String, unlocked: bool, secret_locked := false,
		alpha := 1.0, shimmer := 0.0) -> void:
	var s := style_for(tier, unlocked)
	var accent: Color = s.accent
	var rim: Color = s.rim
	var fill: Color = s.fill
	var core: Color = s.core
	if unlocked:
		# Halo doux derrière la médaille débloquée.
		var glow := Color(accent.r, accent.g, accent.b, (0.18 + 0.12 * shimmer) * alpha)
		canvas.draw_circle(center, radius * (1.24 + 0.08 * shimmer), glow, true, -1, true)
		canvas.draw_circle(center, radius * 1.10, Color(accent.r, accent.g, accent.b, 0.14 * alpha), true, -1, true)
	# Corps octogonal / circulaire facetté
	canvas.draw_circle(center, radius, Color(fill.r, fill.g, fill.b, fill.a * alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.78, Color(core.r, core.g, core.b, core.a * alpha), true, -1, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 48, Color(rim.r, rim.g, rim.b, (0.95 if unlocked else 0.45) * alpha), maxf(2.0, radius * 0.095), true)
	canvas.draw_arc(center, radius * 0.80, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, (0.55 if unlocked else 0.25) * alpha), maxf(1.2, radius * 0.045), true)
	# Reflet supérieur subtil
	if unlocked:
		canvas.draw_arc(center, radius * 0.90, -PI * 0.82, -PI * 0.18, 20, Color(1.0, 1.0, 1.0, 0.42 * alpha), maxf(1.5, radius * 0.05), true)
	# Icône centrale
	var icon_color := Color(rim.r, rim.g, rim.b, (1.0 if unlocked else 0.48) * alpha)
	if secret_locked:
		canvas.draw_label("?", center.x, center.y + 1.0, roundi(radius * 1.05), icon_color)
	else:
		draw_category_icon(canvas, center, radius * 0.56, category, icon_color, Color(accent.r, accent.g, accent.b, (0.95 if unlocked else 0.45) * alpha))

static func draw_category_icon(canvas: HudCanvas, center: Vector2, r: float, category: String, primary: Color, accent: Color, scale := Vector2.ONE) -> void:
	match category:
		"campagne":
			# Étoile à 5 branches
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI * 0.5 + i * PI / 5.0
				var dist := r * (1.0 if i % 2 == 0 else 0.44)
				pts.append(center + Vector2.from_angle(a) * dist)
			AA.solid(canvas, pts, primary, scale)
		"combat":
			# Bouclier tactique + éclat
			var shield := PackedVector2Array([
				center + Vector2(0, -r),
				center + Vector2(r * 0.82, -r * 0.62),
				center + Vector2(r * 0.72, r * 0.22),
				center + Vector2(0, r * 1.02),
				center + Vector2(-r * 0.72, r * 0.22),
				center + Vector2(-r * 0.82, -r * 0.62),
			])
			AA.solid(canvas, shield, Color(accent.r, accent.g, accent.b, accent.a * 0.35), scale)
			shield.append(shield[0])
			canvas.draw_polyline(shield, primary, maxf(2.0, r * 0.15), true)
			AA.solid(canvas, NueesScenery.gleam_points(center, r * 0.54), primary, scale)
		"arsenal":
			# Tourelle / prisme de visée
			canvas.draw_arc(center, r * 0.68, 0.0, TAU, 32, primary, maxf(2.0, r * 0.15), true)
			var w := maxf(2.0, r * 0.15)
			for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				canvas.draw_hud_line(center + dir * (r * 0.48), center + dir * (r * 1.02), primary, w)
			canvas.draw_circle(center, r * 0.24, accent, true, -1, true)
		"archipel":
			# Phare et rayons lumineux
			var tower := PackedVector2Array([
				center + Vector2(-r * 0.28, -r * 0.42),
				center + Vector2(r * 0.28, -r * 0.42),
				center + Vector2(r * 0.46, r * 0.88),
				center + Vector2(-r * 0.46, r * 0.88),
			])
			AA.solid(canvas, tower, primary, scale)
			canvas.draw_circle(center + Vector2(0, -r * 0.54), r * 0.28, accent, true, -1, true)
			var w := maxf(1.8, r * 0.12)
			canvas.draw_hud_line(center + Vector2(-r * 0.92, -r * 0.62), center + Vector2(-r * 0.44, -r * 0.54), accent, w)
			canvas.draw_hud_line(center + Vector2(r * 0.44, -r * 0.54), center + Vector2(r * 0.92, -r * 0.62), accent, w)
			canvas.draw_hud_line(center + Vector2(-r * 0.72, r * 0.88), center + Vector2(r * 0.72, r * 0.88), primary, w)
		"science":
			# Anneaux orbitaux / atome
			var w := maxf(1.6, r * 0.11)
			canvas.draw_arc(center, r * 0.84, 0.0, TAU, 32, Color(primary.r, primary.g, primary.b, primary.a * 0.55), w, true)
			var pts1 := PackedVector2Array()
			var pts2 := PackedVector2Array()
			for i in 29:
				var a := i * TAU / 28.0
				var p := Vector2(cos(a) * r * 0.95, sin(a) * r * 0.38)
				pts1.append(center + p.rotated(0.55))
				pts2.append(center + p.rotated(-0.55))
			canvas.draw_polyline(pts1, primary, w, true)
			canvas.draw_polyline(pts2, primary, w, true)
			canvas.draw_circle(center, r * 0.26, accent, true, -1, true)
		"collection":
			# Gemme facettée
			var gem := PackedVector2Array([
				center + Vector2(-r * 0.55, -r * 0.72),
				center + Vector2(r * 0.55, -r * 0.72),
				center + Vector2(r * 0.96, -r * 0.12),
				center + Vector2(0, r * 0.96),
				center + Vector2(-r * 0.96, -r * 0.12),
			])
			AA.solid(canvas, gem, Color(accent.r, accent.g, accent.b, accent.a * 0.35), scale)
			gem.append(gem[0])
			canvas.draw_polyline(gem, primary, maxf(1.8, r * 0.13), true)
			canvas.draw_line(center + Vector2(-r * 0.92, -r * 0.12), center + Vector2(r * 0.92, -r * 0.12), primary, maxf(1.4, r * 0.09), true)
			canvas.draw_line(center + Vector2(-r * 0.36, -r * 0.12), center + Vector2(0, r * 0.92), primary, maxf(1.2, r * 0.08), true)
			canvas.draw_line(center + Vector2(r * 0.36, -r * 0.12), center + Vector2(0, r * 0.92), primary, maxf(1.2, r * 0.08), true)
		_:
			draw_trophy_glyph(canvas, center, r / 18.0, primary, scale)

static func draw_trophy_glyph(canvas: HudCanvas, center: Vector2, scale_factor := 1.0, ink := HudCanvas.HUD_GOLD, scale := Vector2.ONE) -> void:
	var r := 18.0 * scale_factor
	# Coupe du trophée
	var cup := PackedVector2Array([
		center + Vector2(-r * 0.68, -r * 0.85),
		center + Vector2(r * 0.68, -r * 0.85),
		center + Vector2(r * 0.52, r * 0.05),
		center + Vector2(r * 0.18, r * 0.34),
		center + Vector2(-r * 0.18, r * 0.34),
		center + Vector2(-r * 0.52, r * 0.05),
	])
	AA.solid(canvas, cup, ink, scale)
	# Anses latérales
	var w := maxf(2.0, 2.8 * scale_factor)
	canvas.draw_arc(center + Vector2(-r * 0.64, -r * 0.42), r * 0.34, PI * 0.42, PI * 1.58, 12, ink, w, true)
	canvas.draw_arc(center + Vector2(r * 0.64, -r * 0.42), r * 0.34, -PI * 0.58, PI * 0.58, 12, ink, w, true)
	# Pied et socle
	canvas.draw_hud_line(center + Vector2(0, r * 0.34), center + Vector2(0, r * 0.78), ink, w * 1.3)
	canvas.draw_hud_line(center + Vector2(-r * 0.52, r * 0.84), center + Vector2(r * 0.52, r * 0.84), ink, w * 1.4)
