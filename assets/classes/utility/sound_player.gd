class_name SoundPlayer extends Node

var _active_sounds : Array[AudioStreamPlayer] = []

func play(stream : AudioStream,bus : StringName = &"Master", pitch_scale : float = 1.0, volume_db : float = 0.0):
	var sound = AudioStreamPlayer.new()
	sound.stream = stream
	sound.bus = bus
	sound.pitch_scale = pitch_scale
	sound.volume_db = volume_db
	sound.autoplay = true
	add_child(sound)
	_active_sounds.append(sound)
	sound.finished.connect(_sound_finished.bind(sound))

func stop(stream: AudioStream):
	for i : AudioStreamPlayer in _active_sounds:
		if i.stream == stream:
			_active_sounds.erase(i)
			i.queue_free()

func _sound_finished(sound: AudioStreamPlayer):
	_active_sounds.erase(sound)
	sound.queue_free()
