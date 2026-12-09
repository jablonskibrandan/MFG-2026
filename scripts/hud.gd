extends CanvasLayer
\
@onready var status: Label = $Panel/Status
@onready var meters: Label = $Panel/Meters
@onready var message: Label = $Message
@onready var health_bar: ProgressBar = $Panel/Health
@onready var heat_bar: ProgressBar = $Panel/Heat
@onready var charge_bar: ProgressBar = $Panel/Charge

func update_display(player, director, kills: int) -> void:
	status.text = "WAVE %d / 5     KILLS %d     ENEMIES %d     HP %d" % [director.wave_number, kills, director.living_enemies + director.remaining_to_spawn, int(player.health)]
	meters.text = "VOL %02d / 11   %s   DASH %s" % [player.volume, "AMP OVERHEATED" if player.overheat_remaining > 0 else "HEAT %d%%" % int(player.heat), "READY" if player.dash_cooldown <= 0 else "WAIT"]
	health_bar.value = player.health
	heat_bar.value = player.heat
	charge_bar.value = player.charge * 100.0
func show_message(value: String) -> void:
	message.text = value
