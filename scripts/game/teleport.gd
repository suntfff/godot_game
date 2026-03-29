extends Area2D

@export var paired_teleport: NodePath
@export var teleport_delay: float = 0.3
@onready var sprite = $AnimatedSprite2D
@onready var collision = $CollisionShape2D
var teleport_used = false
var animation_playing = false

func _ready():
	add_to_group("teleport")
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	sprite.scale = Vector2(2,2)
	z_index = 1

func _on_body_entered(body):
	if teleport_used:
		return
	if not body.is_in_group("player"):
		return
	if not paired_teleport:
		return
	var other = get_node(paired_teleport)
	if not other:
		return
	teleport_used = true
	sprite.play("run")
	collision.call_deferred("set_deferred", "disabled", true)
	await get_tree().create_timer(teleport_delay).timeout
	body.global_position = other.global_position
	other._play_teleport_effect()
	var t = create_tween()
	t.tween_property(sprite, "scale", Vector2(2, 2), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	sprite.play("idle")
	collision.call_deferred("set_deferred", "disabled", false)

func _play_teleport_effect():
	if animation_playing:
		return
	animation_playing = true
	sprite.play("run")
	collision.call_deferred("set_deferred", "disabled", true)
	await get_tree().create_timer(teleport_delay).timeout
	var t = create_tween()
	t.tween_property(sprite, "scale", Vector2(2, 2), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	sprite.play("idle")
	collision.call_deferred("set_deferred", "disabled", false)
	animation_playing = false

func _on_body_exited(body):
	if body.is_in_group("player"):
		teleport_used = false
