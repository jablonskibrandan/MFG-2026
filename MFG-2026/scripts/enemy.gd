extends CharacterBody2D
## Shared enemy behavior. Enemy scenes supply different stats and colors.
signal defeated
@export var max_health = 35.0
@export var move_speed = 95.0
@export var contact_damage = 10.0
@export var body_radius = 13.0
@export var body_color = Color("d45b68")
var health: float
var knockback = Vector2.ZERO
var target: Node2D
var dead = false

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or dead:
		return
	var direction = global_position.direction_to(target.global_position)
	velocity = direction * move_speed + knockback
	knockback = knockback.move_toward(Vector2.ZERO, 850.0 * delta)
	move_and_slide()
	if global_position.distance_to(target.global_position) < body_radius + 20.0:
		target.call("take_damage", contact_damage)
	queue_redraw()

func take_hit(damage: float, impulse: Vector2) -> void:
	if dead:
		return
	health -= damage
	knockback += impulse
	if health <= 0.0:
		dead = true
		defeated.emit()
		queue_free()

func _draw() -> void:
	# The enemy variants differ by size and color. This is just for debugging.
	draw_rect(Rect2(Vector2(-body_radius, -body_radius), Vector2.ONE * body_radius * 2.0), body_color)
	if health < max_health:
		draw_rect(Rect2(-body_radius, -body_radius - 7, body_radius * 2.0, 4), Color("333333"))
		draw_rect(Rect2(-body_radius, -body_radius - 7, body_radius * 2.0 * clampf(health / max_health, 0.0, 1.0), 4), Color.WHITE)
