class_name State extends RefCounted

signal state_changed(state_name)
var override : String = "none":
	set(value):
		if override != value:
			override = value
			state_changed.emit(get_name())
			if has_method("_update"):
				call("_update")

func get_name() -> String:
	return override
