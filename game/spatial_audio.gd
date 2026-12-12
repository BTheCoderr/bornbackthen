extends Node3D
class_name SpatialAudio

var rng := RandomNumberGenerator.new()
var ambience: Dictionary = {}
var footsteps: Dictionary = {}
var last_step: Dictionary = {}

func add_ambience(key: String, stream: AudioStream, location: Vector3, distance: float = 20.0, gain: float = -12.0) -> void:
	if stream == null or ambience.has(key):
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.unit_size = maxf(distance / 4.0, 1.0)
	player.max_distance = distance
	player.volume_db = gain
	add_child(player)
	player.global_position = location
	ambience[key] = player
	player.finished.connect(func(): player.play())
	player.play()

func set_footsteps(surface: String, clips: Array[AudioStream]) -> void:
	footsteps[surface] = clips.filter(func(clip): return clip != null)

func step(surface: String, location: Vector3) -> void:
	var clips: Array = footsteps.get(surface, [])
	if clips.is_empty():
		return
	var index := rng.randi_range(0, clips.size() - 1)
	if clips.size() > 1 and index == last_step.get(surface, -1):
		index = (index + 1) % clips.size()
	last_step[surface] = index
	play_effect(clips[index], location, -8.0, 12.0)

func play_effect(stream: AudioStream, location: Vector3, gain: float = -8.0, distance: float = 20.0) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = gain
	player.pitch_scale = rng.randf_range(0.94, 1.06)
	player.max_distance = distance
	add_child(player)
	player.global_position = location
	player.finished.connect(player.queue_free)
	player.play()
