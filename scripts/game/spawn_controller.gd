extends Node2D

@export var coin_scene: PackedScene
@export var spike_scene: PackedScene
@export var tilemap: TileMapLayer
@export var player_path: NodePath
@export var coin_interval: float = 2.0
@export var spike_interval: float = 3.0
@export var spawn_radius: float = 300.0
@export var min_spawn_radius: float = 60.0
@export var coin_lifetime: float = 6.0
@export var spike_lifetime: float = 8.0
@export var interval_variance: float = 0.5

var _player: Node2D = null
var _coin_timer: Timer
var _spike_timer: Timer

func _ready():
	randomize()
	if tilemap == null:
		push_error("TileMapLayer не назначен!")
		return

	if player_path:
		_player = get_node(player_path)
	if _player == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_player = players[0]

	if _player == null:
		push_warning("Игрок не найден!")

	_coin_timer = _make_timer(coin_interval, _spawn_coin)
	_spike_timer = _make_timer(spike_interval, _spawn_spike)

func _make_timer(interval: float, callback: Callable) -> Timer:
	var t = Timer.new()
	t.wait_time = interval
	t.one_shot = true
	t.timeout.connect(callback)
	add_child(t)
	t.start(_randomized_interval(interval))
	return t

func _randomized_interval(base: float) -> float:
	return base + randf_range(-interval_variance, interval_variance)

func _is_solid_cell(cell: Vector2i) -> bool:
	var tile_data = tilemap.get_cell_tile_data(cell)
	if tile_data == null:
		return false
	return tile_data.get_collision_polygons_count(0) > 0


func _spawn_with_lifetime(scene: PackedScene, lifetime: float) -> void:
	if scene == null:
		return
	var pos = _get_spawn_position()
	if pos == null:
		return
	var instance = scene.instantiate()
	instance.position = pos
	add_child(instance)
	var life_timer = Timer.new()
	life_timer.wait_time = lifetime
	life_timer.one_shot = true
	life_timer.autostart = true
	instance.add_child(life_timer)
	life_timer.timeout.connect(func():
		if is_instance_valid(instance):
			instance.queue_free()
	)

func _spawn_coin() -> void:
	_spawn_with_lifetime(coin_scene, coin_lifetime)
	_coin_timer.start(_randomized_interval(coin_interval))

func _spawn_spike() -> void:
	_spawn_with_lifetime(spike_scene, spike_lifetime)
	_spike_timer.start(_randomized_interval(spike_interval))

func _get_spawn_position() -> Vector2:
	if _player == null:
		return Vector2.ZERO
	var space = get_world_2d().direct_space_state
	for i in range(30):
		var angle = randf() * TAU
		var dist = randf_range(min_spawn_radius, spawn_radius)
		var offset = Vector2(cos(angle), sin(angle)) * dist
		var origin = _player.global_position + offset + Vector2(0, -200)
		var to = origin + Vector2(0, 1000)
		var query = PhysicsRayQueryParameters2D.create(origin, to)
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.collision_mask = 1
		var result = space.intersect_ray(query)
		if result:
			var pos = result.position
			pos.y -= 4
			return pos
	return _player.global_position
