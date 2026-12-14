class_name CharacterState extends State

var flipped : bool = false
var vertical : String = "ground":
	set(value):
		if vertical != value:
			vertical = value
			state_changed.emit(get_name())
			if has_method("_update"):
				call("_update")
var horizontal : String = "idle":
	set(value):
		if horizontal != value:
			horizontal = value
			state_changed.emit(get_name())
			if has_method("_update"):
				call("_update")
var active : String = "none":
	set(value):
		if active != value:
			active = value
			state_changed.emit(get_name())
			if has_method("_update"):
				call("_update")

func get_name() -> String:
	if override != "none":
		return override
	else:
		return vertical + "_" + horizontal

func flip_dir() -> int:
	return -int(flipped) * 2 + 1

func flip_from_num(num : float) -> void:
	flipped = bool(-sign(num) + 1)

func _update():
	if override != "none":
		active = "none"
