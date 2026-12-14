extends Area2D

func _on_area_entered(area: Area2D) -> void:
	if area.get_parent() is Player:
		TransferVariables.finish_time = TimerUI.get_first_instance().time
		get_tree().change_scene_to_file("res://assets/source/placeholder/placeholder_end.tscn")
