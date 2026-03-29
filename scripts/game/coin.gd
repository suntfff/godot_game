extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	anim.play("run")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("add_coin"):
		body.add_coin()
		queue_free()
