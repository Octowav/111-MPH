extends Control


func _go(color : int) -> void:
	TransferVariables.color = color
	get_tree().change_scene_to_file("res://assets/source/dream.tscn")
