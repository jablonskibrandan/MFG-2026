class_name RhythmComponent
extends Node


@export var audio_player: AudioStreamPlayer
@export var song_audio: AudioStream
@export var tracks: Array[BeatTrack]
## Fires when the player presses a button. Gives accuracy score
signal on_hit(accuracy: AccuracyData.ACCURACY)
