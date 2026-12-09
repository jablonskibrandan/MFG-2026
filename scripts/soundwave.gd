extends Node2D

var direction = Vector2.RIGHT
var attack_range = 100.0
var half_angle = 0.6
var damage = 20.0
var knockback_strength = 200.0
var elapsed = 0.0
var lifetime = 0.28
var wave_color = Color("e9c75e")
var hit_targets: Dictionary = {}

func configure(aim: Vector2, volume: int, charge: float) -> void:
	direction = aim
	var full_chord = charge >= 0.95
	var overdrive = full_chord and volume == 11
	attack_range = 65.0 + volume * 9.0 + charge * 85.0
	half_angle = PI if full_chord else lerpf(0.48, 1.3, charge)
	damage = (10.0 + volume * 3.0) * (1.0 + charge * 2.0)
	knockback_strength = 110.0 + volume * 22.0 + charge * 180.0
	if full_chord:
		wave_color = Color("fff0a0")
	if overdrive:
		attack_range += 100.0
		damage *= 1.5
		knockback_strength *= 1.5
		wave_color = Color("ff5544")

func _physics_process(delta: float) -> void:
	elapsed = minf(lifetime, elapsed + delta)
	var radius = attack_range * elapsed / lifetime
	# Group lookup keeps the attack independent of enemy/prop scene implementations.
	for target in get_tree().get_nodes_in_group("damageable") + get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			continue
		var id = target.get_instance_id()
		if hit_targets.has(id):
			continue
		var offset: Vector2 = target.global_position - global_position
		if offset.length() <= radius and (half_angle >= PI or absf(direction.angle_to(offset)) <= half_angle):
			hit_targets[id] = true
			target.call("take_hit", damage, offset.normalized() * knockback_strength)
	queue_redraw()
	if elapsed >= lifetime:
		queue_free()

func _draw() -> void:
	var radius = maxf(1.0, attack_range * elapsed / lifetime)
	var color = wave_color
	color.a = 0.24
	# Full chords show their actual radial range; directional attacks use
	# small circles along the leading edge to indicate the attack cone.
	if half_angle >= PI:
		draw_circle(Vector2.ZERO, radius, color)
	else:
		for index in range(9):
			var angle = lerpf(-half_angle, half_angle, index / 8.0)
			draw_circle(direction.rotated(angle) * radius, maxf(4.0, radius * 0.09), color)
