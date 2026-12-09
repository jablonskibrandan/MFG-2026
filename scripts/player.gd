extends CharacterBody2D

signal died
signal attack_requested(origin: Vector2, direction: Vector2, volume: int, charge: float)
const MOVE_SPEED = 250.0
const CHARGE_TIME = 0.85
const DASH_SPEED = 780.0
var health = 100.0
var volume = 5
var heat = 0.0
var charge = 0.0
var charging = false
var overheat_remaining = 0.0
var dash_remaining = 0.0
var dash_cooldown = 0.0
var dash_direction = Vector2.RIGHT
var attack_cooldown = 0.0
var hurt_cooldown = 0.0
var active = true

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	if not active:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_remaining = maxf(0.0, dash_remaining - delta)
	overheat_remaining = maxf(0.0, overheat_remaining - delta)
	# Turning down the volume increases cooling; charging pauses passive cooling.
	if not charging:
		var cooling = 45.0 if overheat_remaining > 0.0 else lerpf(25.0, 6.0, (volume - 1) / 10.0)
		heat = maxf(0.0, heat - cooling * delta)
	if charging:
		charge = minf(1.0, charge + delta / CHARGE_TIME)
	var move_direction = Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	).normalized()
	velocity = move_direction * MOVE_SPEED * (0.48 if charging else 1.0)
	if dash_remaining > 0.0:
		velocity = dash_direction * DASH_SPEED
	move_and_slide()
	position = position.clamp(Vector2(30, 112), Vector2(930, 690))
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_Q: volume = maxi(1, volume - 1)
			KEY_E: volume = mini(11, volume + 1)
			KEY_SPACE:
				if dash_cooldown <= 0.0:
					dash_direction = velocity.normalized() if velocity.length() > 1.0 else global_position.direction_to(get_global_mouse_position())
					dash_remaining = 0.16
					dash_cooldown = 1.1
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			volume = mini(11, volume + 1)
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			volume = maxi(1, volume - 1)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and overheat_remaining <= 0.0 and attack_cooldown <= 0.0:
				charging = true
				charge = 0.0
			elif not event.pressed and charging:
				_release_chord()

func _release_chord() -> void:
	charging = false
	var direction = global_position.direction_to(get_global_mouse_position())
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	attack_requested.emit(global_position, direction, volume, charge)
	# Level 11 has a distinct heat surcharge, especially on fully charged chords.
	heat += 3.0 + volume * 0.9 + charge * volume * 1.5
	if volume == 11 and charge >= 0.95:
		heat += 24.0
	if heat >= 100.0:
		heat = 100.0
		overheat_remaining = 2.5
	charge = 0.0
	attack_cooldown = 0.20

func take_damage(amount: float) -> void:
	if not active or hurt_cooldown > 0.0 or dash_remaining > 0.0:
		return
	health = maxf(0.0, health - amount)
	hurt_cooldown = 0.65
	if health <= 0.0:
		active = false
		died.emit()

func _draw() -> void:
	if charging:
		draw_circle(Vector2.ZERO, 20.0 + 14.0 * charge, Color(1.0, 0.85, 0.25, 0.35))
	if overheat_remaining > 0.0:
		draw_circle(Vector2.ZERO, 25.0, Color(1.0, 0.2, 0.2, 0.45))
	var body_color = Color("459bff") if hurt_cooldown <= 0.0 else Color.WHITE
	draw_circle(Vector2.ZERO, 16.0, body_color)
	var aim = global_position.direction_to(get_global_mouse_position())
	# A small square indicates attack direction.
	draw_rect(Rect2(aim * 23.0 - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)
