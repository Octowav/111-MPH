@tool class_name BounceFlower extends Area2D

const leaf_texture = preload("res://assets/textures/objects/bounce_flower/leaf.png")

var _phase = 0.0
var _phase_offsets = []

@export var bounce_velocity : Vector2:
	set(value):
		bounce_velocity = value
		await await_ready()
		$base/arrow.rotation = bounce_velocity.angle()
		_update_guide()
@export var guide_frames : int = 60:
	set(value):
		guide_frames = value
		await await_ready()
		_update_guide()
@export_group("Visuals")
@export var line_points : PackedVector2Array:
	set(value):
		line_points = value
		await await_ready()
		$stem_outline.points = value
		$stem.points = value
		$grass.position = value[-1]
		for i in $leaves.get_children():
			i.queue_free()
		var leaf_index = 0
		for i in range(line_points.size()):
			#var even = line_points.size() % 2 == 0
			#var index_even = i % 2 == 0
			var leaf_even = leaf_index % 2 == 0
			if i != line_points.size() - 1:
				var leaf = Sprite2D.new()
				leaf.texture = leaf_texture
				leaf.position = line_points[i]
				leaf.flip_h = (leaf_even and not visuals_flipped) or (visuals_flipped and not leaf_even)
				leaf.offset.x = 8 * (int(leaf.flip_h) * 2 - 1)
				leaf.offset.y = -1
				$leaves.add_child(leaf)
				leaf_index += 1
		_phase_offsets.clear()
		for i in range(value.size()-1):
			_phase_offsets.append(randf_range(0.0,2.0*TAU))
@export_range(-TAU,TAU,0.001,"suffix:rad") var grass_angle : float:
	set(value):
		grass_angle = value
		await await_ready()
		$grass.rotation = grass_angle
@export var visuals_flipped : bool:
	set(value):
		visuals_flipped = value
		await await_ready()
		$grass.flip_h = value
		var index = 0
		for i : Sprite2D in $leaves.get_children():
			if index % 2 == 0:
				i.flip_h = value
			else:
				i.flip_h = not value
			i.offset.x = 8 * (int(i.flip_h) * 2 - 1)
			index += 1

func _ready() -> void:
	if not Engine.is_editor_hint():
		$guide.free()

func _process(delta: float) -> void:
	_phase += delta
	if _phase > TAU:
		_phase -= TAU
	var points = []
	for i in range(line_points.size()):
		if i < _phase_offsets.size():
			var phase = _phase
			if _phase_offsets[i] > TAU:
				phase *= -1
			var pos = line_points[i] + Vector2.from_angle(phase+_phase_offsets[i])
			points.append(pos)
			if $leaves.get_child_count() > i:
				var leaf = $leaves.get_child(i)
				leaf.position = pos
				leaf.rotation = sin(phase+_phase_offsets[i])*0.1
		else:
			points.append(line_points[i])
	$stem.points = points
	$stem_outline.points = points

func _on_area_entered(area: Area2D) -> void:
	var area_parent = area.get_parent()
	if area_parent is Player:
		area_parent.global_position = lerp(area_parent.global_position,global_position,0.75)
		area_parent.velocity = bounce_velocity
		area_parent.anim.play("launch")
		area_parent.state.override = "bounced"
		$anim.play("bounce")
		area_parent.sound.stop(area_parent.resources.get_resource("flower_bounce_sound"))
		area_parent.sound.play(area_parent.resources.get_resource("flower_bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)
		area_parent.sound.stop(area_parent.resources.get_resource("spin_sound"))
		area_parent.sound.play(area_parent.resources.get_resource("spin_sound"),&"sfx",1.0,2.0)

func await_ready() -> void:
	if not is_node_ready():
		await ready

func _update_guide() -> void:
	if is_instance_valid($guide):
		var points = []
		var position_value = Vector2.ZERO
		var velocity_value = bounce_velocity
		for i in range(guide_frames):
			points.append(position_value)
			position_value += velocity_value/60.0
			velocity_value.y += 700/60.0
		$guide.points = points
