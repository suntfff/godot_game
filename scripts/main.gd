extends Node2D

@onready var menu = $UI/Menu
@onready var game = $Game
@onready var player = $Game/Player
@onready var start_btn: Button = $UI/Menu/StartButton
@onready var exit_btn: Button = $UI/Menu/EndButton
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var ui = $UI/HealthBar
@onready var music = $Audio/Music
@onready var volume_slider: HSlider = $UI/VolumeSlider

func _ready():
	volume_slider.value_changed.connect(_on_volume_changed)
	start_btn.pressed.connect(_start_game)
	exit_btn.pressed.connect(_exit_game)
	player.died.connect(_on_player_died)
	_show_menu()

func _on_volume_changed(value):
	AudioServer.set_bus_volume_db(0, value)

func _show_menu():
	ui.visible = false
	menu.visible = true
	game.visible = false
	game_over_label.visible = false

func _start_game():
	ui.visible = true
	menu.visible = false
	game.visible = true
	player.global_position = player.start_position
	player.health = player.max_health
	player.coins = 0
	player.visible = true
	player.set_process(true)
	player.emit_signal("health_changed", player.health)
	player.visible = true
	player.set_process(true)
	menu.visible = false
	game.visible = true
	player.health = player.max_health
	player.coins = 0
	$"Audio/Sounds/ClickSound".play()
	player.emit_signal("health_changed", player.health)


func _exit_game():
	$"Audio/Sounds/ClickSound".play()
	get_tree().quit()

func _on_player_died(final_coins):
	await _show_result(final_coins)
	_show_menu()

func _show_result(coins):
	$"Audio/Sounds/GameOverSound".play()
	game_over_label.text = "Total: %d coins" % coins	
	game_over_label.visible = true
	await get_tree().create_timer(2.0).timeout
