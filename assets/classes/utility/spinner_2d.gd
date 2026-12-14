@tool class_name Spinner2D extends Node2D

@export_custom(PROPERTY_HINT_NONE,"suffix:rad/s") var rotationSpeed : float = 1.0

func _ready() -> void:
	rotation = 0.0

func _process(delta: float) -> void:
	rotation += rotationSpeed*delta
	rotation -= floor(rotation/TAU)*TAU
	for i in get_children():
		if i is StaticBody2D:
			i.constant_angular_velocity = rotationSpeed
