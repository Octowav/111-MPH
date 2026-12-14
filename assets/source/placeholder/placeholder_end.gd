extends Control

func _ready() -> void:
	$Label2.text = "you got to work "+str(TransferVariables.finish_time / 60)+" minutes and "+str(TransferVariables.finish_time % 60)+" seconds early"
