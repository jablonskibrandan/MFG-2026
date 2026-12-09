class_name BeatTrack
extends Node

@export var rhythm_component: RhythmComponent
var audio_player = rhythm_component.audio_player
## Keybind name
@export var action: String
## Contains arrays of numbers. The array can only have 1 or 2 numbers. First number is the start of
## the beat. The second number is the end of the beat. If there is a second number the key will be
## holdable
@export var data: Array[Array]
var next_beat: int = 0


func on_player_release():
	if data[next_beat].size() < 2:
		return
	var playback_pos =  audio_player.get_playback_position()
	var beat_end_second = data[next_beat][1]
	for key in AccuracyData.accuracy_precision:
		if beat_end_second - playback_pos <= AccuracyData.accuracy_precision[key]:
			rhythm_component.on_hit.emit(key)
			break

func on_player_hit():
	var playback_pos =  audio_player.get_playback_position()
	var beat_start_second = data[next_beat][0]
	var success = false
	for key in AccuracyData.accuracy_precision:
		if beat_start_second - playback_pos <= AccuracyData.accuracy_precision[key]:
			rhythm_component.on_hit.emit(key)
			break
	if not success:
		rhythm_component.on_hit.emit(AccuracyData.ACCURACY.MISS)

func _process(_delta):
	if data[next_beat].size() == 1:
		if audio_player.get_playback_position() > data[next_beat][0]:
			next_beat += 1
	else:
		if audio_player.get_playback_position() > data[next_beat][1]:
			next_beat += 1

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(action):
		on_player_hit()
	elif event.is_action_released(action):
		on_player_release()
