class_name AnimatedVFX extends AnimatedSprite2D

func _ready() -> void:
	await animation_finished
	if self != get_tree().current_scene:
		queue_free()
