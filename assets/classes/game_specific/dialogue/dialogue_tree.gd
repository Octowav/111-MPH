class_name DialogueTree extends Resource

signal advanced_dialogue
signal dialogue_finished

@export var routes : Array[DialogueRoute]
@export var actor_names : Array[String]

@export var current_route : int = 0
var route_progress : int = 0:
	set(value):
		route_progress = value
		advanced_dialogue.emit()

var _linked_bubble : DialogueBubble
var _linked_actors : Array[Node]

func link_bubble(bubble : DialogueBubble):
	_linked_bubble = bubble
	advanced_dialogue.connect(bubble._dialogue_advanced)

func advance_dialogue():
	if route_progress >= routes[current_route].lines.size() - 1:
		dialogue_finished.emit()
	else:
		route_progress += 1
