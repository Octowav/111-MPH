class_name MathFunctions extends RefCounted

static func is_zero(value) -> bool:
	if value is int or value is float:
		return value == 0.0
	elif value is Vector2 or value is Vector2i:
		return value == Vector2.ZERO
	elif value is Vector3 or value is Vector3i:
		return value == Vector3.ZERO
	elif value is Vector4 or value is Vector4i:
		return value == Vector4.ZERO
	return false
