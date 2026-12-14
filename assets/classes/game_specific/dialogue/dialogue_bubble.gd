@tool class_name DialogueBubble extends NinePatchRect

var text_box : RichTextLabel
var metadata_additions : Control
@export_multiline var text : String:
	set(value):
		text = value
		await await_ready()
		text_box.text = "\n"+value
@export var dialogue : DialogueTree:
	set(value):
		dialogue = value
		if not Engine.is_editor_hint():
			value.link_bubble(self)

func _enter_tree() -> void:
	text_box = RichTextLabel.new()
	text_box.position = Vector2(8.0,-16.0)
	text_box.size = Vector2(size.x - 16.0,size.y + 8.0)
	text_box.bbcode_enabled = true
	add_child(text_box)
	metadata_additions = Control.new()
	add_child(metadata_additions)

func await_ready() -> void:
	if not is_node_ready():
		await ready

func _dialogue_advanced() -> void:
	var line : DialogueLine = dialogue.routes[dialogue.current_route].lines[dialogue.route_progress]
	text_box.position = Vector2(8.0,-16.0)
	text_box.size = Vector2(size.x - 16.0,size.y + 8.0)
	text_box.text = line.text
	text_box.visible_characters = 0
	for i in metadata_additions.get_children(): i.queue_free()
	
	for i in line.metadata:
		i.apply(self,text_box,dialogue)

func add_metadata_node(node : Node) -> Node:
	metadata_additions.add_child(node)
	return node
