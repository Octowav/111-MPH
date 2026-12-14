extends Node2D


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent() is Player:
		_flashbang()

func _flashbang() -> void:
	$AnimationPlayer.play("flashbang")
	Player.get_first_instance().state.override = "paused"

func _change_scene() -> void:
	get_tree().change_scene_to_file("res://assets/source/commute.tscn")
