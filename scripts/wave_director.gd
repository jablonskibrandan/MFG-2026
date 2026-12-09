extends Node
## Spawns a finite wave, then waits until every enemy is defeated.
signal wave_started(number: int)
signal intermission_started
signal all_waves_cleared
signal enemy_spawned(enemy: Node2D)
const GRUNT = preload("res://scenes/grunt.tscn")
const HEAVY = preload("res://scenes/heavy.tscn")
const WAVE_COUNTS = [8, 12, 17, 23, 30]
var wave_number = 0
var remaining_to_spawn = 0
var living_enemies = 0
var spawn_timer = 0.0
var break_remaining = 1.5
var active = true

func _process(delta: float) -> void:
	if not active:
		return
	if remaining_to_spawn == 0 and living_enemies == 0:
		break_remaining -= delta
		if break_remaining <= 0.0:
			_start_next_wave()
		return
	if remaining_to_spawn > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			_spawn_enemy()
			spawn_timer = maxf(0.25, 0.78 - wave_number * 0.08)

func _start_next_wave() -> void:
	if wave_number >= WAVE_COUNTS.size():
		active = false
		all_waves_cleared.emit()
		return
	wave_number += 1
	remaining_to_spawn = WAVE_COUNTS[wave_number - 1]
	spawn_timer = 0.0
	wave_started.emit(wave_number)

func _spawn_enemy() -> void:
	var scene = HEAVY if wave_number >= 2 and randf() < 0.15 + wave_number * 0.045 else GRUNT
	var enemy = scene.instantiate()
	var edge = randi_range(0, 3)
	match edge:
		0: enemy.position = Vector2(randf_range(35, 925), 105)
		1: enemy.position = Vector2(randf_range(35, 925), 695)
		2: enemy.position = Vector2(25, randf_range(120, 680))
		3: enemy.position = Vector2(935, randf_range(120, 680))
	remaining_to_spawn -= 1
	living_enemies += 1
	enemy.defeated.connect(_on_enemy_defeated)
	enemy_spawned.emit(enemy)

func _on_enemy_defeated() -> void:
	living_enemies -= 1
	if living_enemies == 0 and remaining_to_spawn == 0:
		break_remaining = 2.5
		intermission_started.emit()
