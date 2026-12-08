extends Node2D
const SOUNDWAVE = preload("res://scenes/soundwave.tscn")
@onready var player = $Player
@onready var director = $WaveDirector
@onready var hud = $HUD
@onready var enemies = $Enemies
@onready var attacks = $Attacks
var kills = 0
var match_ended = false
var message_time = 0.0

func _ready() -> void:
	player.attack_requested.connect(_spawn_attack)
	player.died.connect(_on_player_died)
	director.enemy_spawned.connect(_add_enemy)
	director.wave_started.connect(_on_wave_started)
	director.intermission_started.connect(_on_intermission)
	director.all_waves_cleared.connect(_on_victory)
	hud.show_message("GET READY")
	message_time = 1.5

func _process(delta: float) -> void:
	hud.update_display(player, director, kills)
	if not match_ended and message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			hud.show_message("")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_R:
		get_tree().reload_current_scene()

func _spawn_attack(origin: Vector2, direction: Vector2, volume: int, charge: float) -> void:
	var wave = SOUNDWAVE.instantiate()
	wave.position = origin
	wave.configure(direction, volume, charge)
	attacks.add_child(wave)

func _add_enemy(enemy: Node2D) -> void:
	enemy.defeated.connect(_on_enemy_defeated)
	enemies.add_child(enemy)

func _on_enemy_defeated() -> void:
	kills += 1

func _on_wave_started(number: int) -> void:
	hud.show_message("WAVE %d" % number)
	message_time = 1.1

func _on_intermission() -> void:
	hud.show_message("WAVE CLEARED — COOL DOWN")
	message_time = 2.5

#Probably gotta change this in the future. This is just for a prototype
func _on_player_died() -> void:
	_end_match("SHOW CANCELLED — R TO RETRY")

func _on_victory() -> void:
	_end_match("SHOW COMPLETE — R TO REPLAY")

func _end_match(message: String) -> void:
	match_ended = true
	director.active = false
	player.active = false
	for enemy in enemies.get_children():
		enemy.set_physics_process(false)
	for attack in attacks.get_children():
		attack.queue_free()
	hud.show_message(message)

func _draw() -> void:
	# One flat floor and a rectangular boundary. No grid or decoration.
	draw_rect(Rect2(0, 0, 960, 720), Color("151515"))
	draw_rect(Rect2(12, 95, 936, 613), Color("292929"))
	draw_rect(Rect2(12, 95, 936, 613), Color("555555"), false, 2.0)
