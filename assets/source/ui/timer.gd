class_name TimerUI extends Control

var time = 71

func _init() -> void:
	if not is_in_group("timer"):
		add_to_group("timer")

static func get_first_instance() -> TimerUI:
	return Autoload.tree().get_first_node_in_group("timer")

func _process(delta: float) -> void:
	$Label.position = Vector2(-112.0,-32.0)+Vector2(randf_range(-1.0,1.0),randf_range(-1.0,1.0))*3.0*(1.0-float(time)/71.0)

func tick() -> void:
	time -= 1
	var seconds = str(time % 60)
	var formatted_text = str(time / 60)+":"
	if len(seconds) < 2:
		formatted_text += "0"
	formatted_text += seconds
	$Label.text = formatted_text
	modulate = lerp(Color.WHITE,Color("fc1341"),min(1.0-float(time)/71.0,1.0))
