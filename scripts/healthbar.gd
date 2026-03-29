extends CanvasLayer

@onready var player_path = "/root/Main/Game/Player"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
var player

func _ready():
	if player_path != null and str(player_path) != "":
		player = get_node(player_path)
	if player:
		player.health_changed.connect(_on_health_changed)
	else:
		return

func _on_health_changed(new_health):
	var max_frame = anim.sprite_frames.get_frame_count("default") - 1
	var frame = max_frame - clamp(new_health, 0, max_frame)
	if anim.animation != "default":
		anim.play("default")
	anim.frame = frame
