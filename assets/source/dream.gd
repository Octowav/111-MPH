extends Node2D

func _ready() -> void:
	var palette = preload("res://assets/shaders/textures/palettes/car_palettes.png").get_image()
	var screen_shader = %screen_shader
	var player = Player.get_first_instance()
	var gradient_texture = GradientTexture1D.new()
	var gradient = Gradient.new()
	gradient_texture.gradient = gradient
	gradient.remove_point(0)
	var pixel_x = player.color
	gradient.add_point(0.0,palette.get_pixel(pixel_x,2))
	gradient.add_point(0.333,palette.get_pixel(pixel_x,1))
	gradient.add_point(0.667,palette.get_pixel(pixel_x,0))
	screen_shader.get_material().set_shader_parameter("gradient",gradient_texture)
