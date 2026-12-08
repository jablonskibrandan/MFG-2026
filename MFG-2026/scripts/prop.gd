extends Node2D
## Optional scenery: breakable speakers. May or may not be used in the future.
var health = 65.0
var broken = false
func _ready() -> void:
	add_to_group("damageable")
func take_hit(damage: float, _impulse: Vector2) -> void:
	if broken:
		return
	health -= damage
	if health <= 0.0:
		broken = true
		remove_from_group("damageable")
		queue_redraw()
func _draw() -> void:
	if not broken:
		draw_rect(Rect2(-17, -17, 34, 34), Color("777777"))
	else:
		draw_rect(Rect2(-7, -7, 14, 14), Color("444444"))
