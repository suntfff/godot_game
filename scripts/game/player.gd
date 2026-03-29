extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@onready var animation = get_node("AnimatedSprite2D")
@onready var ray_wall = get_node("RayCast2D_wall")
@onready var ray_top = get_node("RayCast2D_top")

var is_grabbing = false
var grab_played = false
var last_direction = 1

@export var max_health: int = 5

var health: int
var coins: int = 0
var start_position: Vector2

signal health_changed(new_health)
signal coin_collected(total_coins)
signal died(final_coins)

func die():
	emit_signal("died", coins)
	visible = false
	set_process(false)

func add_coin():
	coins += 1
	get_node("/root/Main/Audio/Sounds/CoinSound").play()
	emit_signal("coin_collected", coins)

func take_damage(amount: int = 1):
	health -= amount
	health = clamp(health, 0, max_health)
	get_node("/root/Main/Audio/Sounds/HitSound").play()
	emit_signal("health_changed", health)
	if health <= 0:
		die()

func _ready():
	start_position = global_position
	add_to_group("player")
	health = max_health
	emit_signal("health_changed", health)

func _physics_process(delta: float) -> void:
	if not is_on_floor() and not is_grabbing:
		velocity += get_gravity() * delta
	if not is_grabbing:
		if not is_on_floor() and velocity.y > 0 and ray_wall.is_colliding() and not ray_top.is_colliding():
			is_grabbing = true
	else:
		if not ray_wall.is_colliding() or is_on_floor():
			is_grabbing = false
			grab_played = false
	if is_grabbing:
		velocity = Vector2.ZERO
		if not grab_played:
			animation.play("grab")
			grab_played = true
		if Input.is_action_just_pressed("ui_up"):
			velocity.y = JUMP_VELOCITY
			is_grabbing = false
			grab_played = false
		elif Input.is_action_just_pressed("ui_down"):
			velocity.y = SPEED
			is_grabbing = false
			grab_played = false
			move_and_slide()
			return
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		last_direction = direction
	elif animation.flip_h:
		last_direction = -1
	else:
		last_direction = 1
	ray_wall.target_position.x = abs(ray_wall.target_position.x) * last_direction
	ray_top.position.x = abs(ray_top.position.x) * last_direction
	if direction != 0:
		velocity.x = direction * SPEED
		animation.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
	update_animation(direction)

func update_animation(direction: float) -> void:
	if is_grabbing:
		return
	if not is_on_floor():
		animation.play("jump")
	elif direction != 0:
		animation.play("run")
	else:
		animation.play("idle")
