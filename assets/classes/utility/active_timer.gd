class_name ActiveTimer extends Node

signal timeout
@export_custom(PROPERTY_HINT_NONE,"suffix:s",PROPERTY_USAGE_DEFAULT) var time_left : float = 0.0
@export var cycle_value : float = 0.0
var _active = false
var _cycling = false

func _process(delta: float) -> void:
	if time_left > 0.0:
		_active = true
		time_left -= delta
		_cycling = false
	else:
		if _active:
			emit_signal("timeout")
			_active = false
		if cycle_value > 0.0:
			time_left += cycle_value
			_cycling = true
		elif time_left < 0.0:
			time_left = 0.0
