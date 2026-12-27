class_name ExtendedSky
extends Node2D
## Le ciel reste derrière la carte. Les astéroïdes passent au premier plan.

const SKY := preload("res://assets/ciel.webp")
const STARS := preload("res://assets/etoiles.webp")
const ROCK := preload("res://assets/asteroide.webp")
const EXTENSION := preload("res://scripts/presentation/map/extended_sky.gdshader")
const ARRIVAL_ISLAND := preload("res://scripts/presentation/map/arrival_island.gdshader")
# Le masque et le complément de ciel sont alignés sur l'illustration Nacre.
const NACRE := "res://assets/atlas/nacre/ile.png"
const JARDIN := "res://assets/atlas/nacre/jardin/ciel.png"
const NACRE_MASK := preload("res://assets/atlas/nacre/ile_masque.png")
const NACRE_SKY_FILL := preload("res://assets/atlas/nacre/ciel_complement.png")

var _background := Sprite2D.new()
var _terrain: Sprite2D
var _planet: Sprite2D
var _planet_scale: Vector2
var _planet_offset: Vector2
var _planet_center: Vector2
var _planet_home: Transform2D
var _planet_world: Transform2D
var _breeze: Node2D
var _breeze_position: Vector2
var _area := Rect2(Vector2.ZERO, HudLayout.REFERENCE_SIZE)
var _last_field := Rect2()
var _depth := 0.0
var _arrival := false
var _arrival_settle := 0.0
var _framing := Transform2D.IDENTITY
var _fixed_field := Rect2()
var _terrain_material: Material
var transition_locked := false

func has_background() -> bool:
	return _background.visible

func set_nuees_transition(active: bool) -> void:
	transition_locked = active
	if _background.material:
		_background.material.set_shader_parameter("hide_interior", active)
		if not active:
			_background.material.set_shader_parameter("top_feather", 0.0)
			_background.material.set_shader_parameter("side_feather", 0.0)
	if not active:
		transform = Transform2D.IDENTITY
		modulate.a = 1.0
		_last_field = Rect2()
		refresh(_depth, _arrival, _arrival_settle)

func set_nuees_motion(offset_y: float, alpha: float, feather: float) -> void:
	transform = Transform2D(0.0, Vector2(0.0, offset_y))
	modulate.a = alpha
	if _background.material:
		_background.material.set_shader_parameter("top_feather", feather)
		_background.material.set_shader_parameter("side_feather", 0.0)

func set_city_transform(xform: Transform2D, alpha: float, feather: float) -> void:
	transform = xform
	modulate.a = alpha
	if _background.material:
		_background.material.set_shader_parameter("top_feather", feather)
		_background.material.set_shader_parameter("side_feather", feather)

func _init(view: MapView) -> void:
	_terrain = view.get_node_or_null("Decor/Ile") as Sprite2D
	_planet = view.get_node_or_null("Decor/Planete") as Sprite2D
	_breeze = view.get_node_or_null("Decor/Brise") as Node2D
	if _planet:
		# La planète tient dans le coin de ciel sous le compteur d’or.
		# Le décalage laisse sa position à l’animation et préserve l’aperçu de l’atlas.
		_planet.scale *= 0.72
		_planet.offset += Vector2(48, 41) / _planet.scale
		_planet_scale = _planet.scale
		_planet_offset = _planet.offset
		_planet_center = _planet.get_rect().get_center()
		_planet_home = _planet.transform
		_planet_world = _planet.global_transform
	if _breeze:
		_breeze_position = _breeze.position
	_background.texture = SKY
	_background.centered = false
	_background.z_index = -100
	add_child(_background)
	if _terrain and _terrain.texture:
		# Au dézoom, les deux bords du ciel deviennent visibles. Leurs images
		# partagent une texture et le filtrage ne doit pas déborder d’une moitié sur l’autre.
		for side in ["CielOuest", "CielEst"]:
			var strip := _terrain.get_node_or_null(side) as Sprite2D
			if strip and strip.texture and strip.hframes == 2 and strip.region_filter_clip_enabled:
				strip.region_rect = Rect2(Vector2.ZERO, strip.texture.get_size())
				strip.region_enabled = true
				strip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_fixed_field = _terrain.global_transform * _terrain.get_rect()
		_terrain_material = _terrain.material
		var shader_material := ShaderMaterial.new()
		shader_material.shader = EXTENSION
		shader_material.set_shader_parameter("stars", STARS)
		shader_material.set_shader_parameter("island_mask", NACRE_MASK)
		_background.material = shader_material
		_terrain.texture_changed.connect(_set_sky)
		_set_sky()

func _set_sky() -> void:
	# Le ciel dessiné se prolonge sur écran large. L'illustration d'origine
	# utilise ce même échantillonneur pour le fond caché derrière l'île.
	var panorama := _terrain.texture != null and _terrain.texture.resource_path == JARDIN
	var fill := load("res://assets/atlas/nacre/jardin/nuages.png") if panorama else NACRE_SKY_FILL
	_background.material.set_shader_parameter("terrain", _terrain.texture)
	_background.material.set_shader_parameter("panorama", panorama)
	_background.material.set_shader_parameter("sky_fill", fill)
	_last_field = Rect2()

func resize(area: Rect2, framing := Transform2D.IDENTITY) -> void:
	_area = area
	_framing = framing
	_background.position = area.position
	_background.scale = area.size / SKY.get_size()
	_last_field = Rect2()
	if _background.material:
		_background.material.set_shader_parameter("extent", area.size)
		var ratio := SKY.get_size() / area.size
		_background.material.set_shader_parameter("sky_region", Vector2.ONE * minf(ratio.x, ratio.y) / ratio)
	refresh(_depth, _arrival, _arrival_settle)

func refresh(depth := 0.0, arriving := false, settled := 0.0) -> void:
	if not _background.material or transition_locked:
		return
	var fixed := arriving and _terrain.texture.resource_path in [NACRE, JARDIN]
	if fixed != _arrival:
		_arrival = fixed
		# Dans le Jardin, le ciel est déjà complet derrière l'île transparente.
		var decouper := _terrain.texture.resource_path == NACRE
		_background.material.set_shader_parameter("fixed_arrival", _arrival and decouper)
		if _arrival:
			var material := ShaderMaterial.new()
			material.shader = ARRIVAL_ISLAND
			if decouper:
				material.set_shader_parameter("island_mask", NACRE_MASK)
			_terrain.material = material
		else:
			_terrain.material = _terrain_material
			if _planet:
				_planet.transform = _planet_home
				_planet.offset = _planet_offset
		_last_field = Rect2()
		queue_redraw()
	if _arrival:
		_arrival_settle = settled
		_terrain.material.set_shader_parameter("settled", settled)
	var field := _terrain.global_transform * _terrain.get_rect()
	if field.is_equal_approx(_last_field) and depth == _depth:
		return
	_last_field = field
	if _arrival:
		_depth = depth
		_background.material.set_shader_parameter("depth", 0.0)
		if _planet:
			_planet.global_transform = _framing * _planet_world
	elif depth > 0.0 or _depth > 0.0:
		_depth = depth
		_background.material.set_shader_parameter("depth", depth)
		_parallax()
		queue_redraw()
	_background.visible = _arrival or not field.encloses(_area)
	if not _background.visible:
		return
	var sky_field := _framing * _fixed_field if _arrival else field
	var relative := (sky_field.position - _area.position) / _area.size
	var size_ratio := sky_field.size / _area.size
	_background.material.set_shader_parameter("field", Vector4(relative.x, relative.y, size_ratio.x, size_ratio.y))

func _parallax() -> void:
	# La planète lointaine conserve davantage sa taille et son altitude.
	# Utiliser l’offset du sprite laisse sa position à l’animation de l’astre.
	if _planet:
		var ratio := 1.0 + (1.0 - TerrainCamera.PANEL_SCALE) * 0.70 * _depth
		var drift := Vector2(-24, -12) * _depth
		_planet.scale = _planet_scale * ratio
		_planet.offset = _planet_offset + _planet_center * (1.0 / ratio - 1.0) + drift / _planet.scale
	if _breeze:
		_breeze.position = _breeze_position + Vector2(-38, -7) * _depth

func _draw() -> void:
	if _arrival or _depth <= 0.0:
		return
	var bottom := Vector2(_area.position.x, _area.end.y)
	var right := _area.size.x - HudLayout.SIDE_PANEL.size.x
	_rock(bottom + Vector2(147, -99), 37, 318, -0.65)
	_rock(bottom + Vector2(32, -40), 128, 610, 0.24)
	_rock(bottom + Vector2(right - 248, -119), 24, 246, 1.35)
	_rock(bottom + Vector2(right - 178, -78), 61, 425, 0.72)

func _rock(target: Vector2, width: float, distance: float, angle: float) -> void:
	var travel := distance * (1.0 - _depth)
	var size := ROCK.get_size() * (width / ROCK.get_width())
	var alpha := smoothstep(0.06, 0.85, _depth)
	draw_set_transform(target + Vector2(travel, travel * 0.32), angle + travel * 0.001)
	draw_texture_rect(ROCK, Rect2(-size * 0.5, size), false, Color(0.80, 0.85, 1.0, alpha))
