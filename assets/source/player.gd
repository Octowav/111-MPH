@tool class_name Player extends CharacterBody2D

const ACCEL = 600
const DRIVE_SPEED = 625
const REVERSE_SPEED = 150
const FRICTION = 0.8
const AIR_FRICTION = 0.975
const JUMP_SPEED = 165

@onready var timers : Dictionary[String,ActiveTimer] = {
	coyote_time = $timers/coyote_time,
	jump_buffer = $timers/jump_buffer
}

@onready var shake = $shake
@onready var sprite = $shake/sprite
@onready var anim = $anim_player
@onready var camera = $camera
@onready var climb_cast = $climb_cast
@onready var sound = $sound
@onready var resources = $resources

@export_enum(
	"Red",
	"Orange",
	"Yellow",
	"Green",
	"Teal",
	"Cyan",
	"Blue",
	"Indigo",
	"Violet",
	"Purple",
	"Pink",
	"Black",
	"Gray",
	"White"
) var color : int:
	set(value):
		color = value
		await await_ready()
		sprite.material.set_shader_parameter("selected_palettes",[color])

var previous_velocity = velocity
var state := CharacterState.new()
var hit_in_row = 0

static func get_first_instance() -> Player:
	return Autoload.tree().get_first_node_in_group("player")

func _init() -> void:
	if not is_in_group("player"):
		add_to_group("player")

func _enter_tree() -> void:
	color = TransferVariables.color

func _process(delta: float) -> void:
	shake.scale.x = state.flip_dir()
	shake.position = Vector2(randf_range(-0.1,0.1),randf_range(0.0,0.75))

func _physics_process(delta: float) -> void:
	if in_editor(): return
	var dir = Input.get_axis("left","right")
	if dir != 0.0:
		if sign(dir) == state.flip_dir():
			state.horizontal = "drive"
		else:
			state.horizontal = "reverse"
	else:
		state.horizontal = "idle"
	
	if is_on_floor():
		if anim.current_animation != "launch" and timers.coyote_time.time_left <= 0.0:
			anim.play("land")
			sound.stop(resources.get_resource("land_sound"))
			sound.play(resources.get_resource("land_sound"),&"sfx",randf_range(0.8,1.0),1.0)
		timers.coyote_time.time_left = 0.1
		state.vertical = "ground"
	else:
		velocity += get_gravity() * delta * (0.5 + 0.5*int(state.override != "none" or state.vertical != "jump"))
		if state.override != "launched":
			velocity.y = min(velocity.y,500.0)
		if state.vertical != "jump" or velocity.y > 0.0 or not Input.is_action_pressed("jump"):
			state.vertical = "air"
	
	if Input.is_action_just_pressed("jump"):
		timers.jump_buffer.time_left = 0.1
	elif not Input.is_action_pressed("jump"):
		timers.jump_buffer.time_left = 0.0
	
	if has_method(state.get_name()):
		call(state.get_name(),delta,dir)
	if state.active != "none" and has_method(state.active):
		call(state.active,delta,dir)
	
	previous_velocity = velocity
	
	operate_camera(delta,dir)
	move_and_slide()
	
	if has_method(state.get_name()+"_post_move"):
		call(state.get_name()+"_post_move",delta,dir)




func ground_idle(delta,dir) -> void:
	velocity.x *= pow(FRICTION,delta*60.0)
	
	allow_jump()

func ground_drive(delta,dir) -> void:
	if sign(velocity.x) != sign(dir):
		velocity.x *= pow(FRICTION,delta*60.0)
	velocity.x = add_capped(velocity.x,ACCEL*dir*delta,DRIVE_SPEED)
	
	allow_jump()
	allow_wall_drive()

func ground_reverse(delta,dir) -> void:
	if sign(velocity.x) != sign(dir):
		velocity.x *= pow(FRICTION,delta*60.0)
	velocity.x = add_capped(velocity.x,ACCEL*dir*delta,REVERSE_SPEED)
	
	allow_jump()

func air_idle(delta,dir) -> void:
	velocity.x *= pow(AIR_FRICTION,delta*60.0)
	
	allow_jump()
	allow_fast_fall()

func jump_idle(delta,dir) -> void:
	air_idle(delta,dir)

func air_drive(delta,dir) -> void:
	if sign(velocity.x) != sign(dir):
		velocity.x *= pow(AIR_FRICTION,delta*60.0)
	velocity.x = add_capped(velocity.x,ACCEL*dir*delta*0.5,DRIVE_SPEED*0.5)
	
	allow_jump()
	allow_wall_drive()
	allow_fast_fall()

func jump_drive(delta,dir) -> void:
	air_drive(delta,dir)

func air_reverse(delta,dir) -> void:
	if sign(velocity.x) != sign(dir):
		velocity.x *= pow(AIR_FRICTION,delta*60.0)
	velocity.x = add_capped(velocity.x,ACCEL*dir*delta*0.25,REVERSE_SPEED*0.5)
	
	allow_jump()
	allow_fast_fall()

func jump_reverse(delta,dir) -> void:
	air_reverse(delta,dir)

func wall_drive(delta,dir) -> void:
	if dir != state.flip_dir():
		if sign(velocity.x) != sign(dir):
			velocity.x *= pow(AIR_FRICTION,delta*60.0)
		velocity.x = add_capped(velocity.x,ACCEL*dir*delta*0.25,REVERSE_SPEED*0.5)
	if dir == 0.0 and velocity.y < 0.0:
		velocity.y *= pow(FRICTION,delta*60.0)
	if is_on_wall():
		timers.coyote_time.time_left = 0.1
	elif timers.coyote_time.time_left <= 0.0:
		state.override = "none"
		anim.play('wall_release_air')
		if velocity.y < 0.0: velocity.y *= 0.5
		return
	if is_on_floor() and velocity.y >= 0.0:
		state.override = "none"
		anim.play('wall_release_ground')
		return
	if timers.jump_buffer.time_left > 0.0:
		timers.jump_buffer.time_left = 0.0
		timers.coyote_time.time_left = 0.0
		state.flipped = not state.flipped
		state.vertical = "jump"
		state.override = "none"
		anim.play("wall_jump")
		velocity.x = max(-velocity.y,DRIVE_SPEED*0.75)*state.flip_dir()
		velocity.y = -JUMP_SPEED
		sound.stop(resources.get_resource("wall_jump_sound"))
		sound.play(resources.get_resource("wall_jump_sound"),&"sfx",randf_range(0.9,1.1),1.0)

func wall_drive_post_move(delta,dir) -> void:
	climb_cast.target_position.x = 32*state.flip_dir()
	climb_cast.force_raycast_update()
	if not is_on_wall() and climb_cast.is_colliding() and velocity.y < 0.0:
		if climb_cast.get_collision_normal().y < -0.5:
			position.y = climb_cast.get_collision_point().y - 8.0
			position.x += 2*state.flip_dir()
			velocity.x = min(-velocity.y,DRIVE_SPEED*0.75)*state.flip_dir()
			velocity.y = 0.0
			timers.coyote_time.time_left = 0.1
			state.override = "none"
			anim.play("wall_release_ground")
			move_and_slide()

func launched(delta,dir) -> void:
	if is_on_wall() and previous_velocity.x != 0.0:
		var vel = velocity.x
		if abs(velocity.x) <= 100.0:
			velocity.x = abs(previous_velocity.x)*sign(get_wall_normal().x)
		else:
			velocity.x = abs(velocity.x)*sign(get_wall_normal().x)
		if velocity.y > 0.0:
			velocity.y *= 0.5
		if velocity.x != vel:
			sound.play(resources.get_resource("bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)
	if is_on_floor() and velocity.y >= 0.0:
		sound.play(resources.get_resource("bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)
		if previous_velocity.y > 100.0:
			velocity.x *= 1.1
			velocity.y = previous_velocity.y * -0.4
		else:
			state.override = "none"
			anim.play("land")
			hit_in_row = 0
			sound.stop(resources.get_resource("spin_sound"))

func bounced(delta,dir) -> void:
	if hit_in_row > 0:
		hit_in_row = 0
	if is_on_wall():
		state.flip_from_num(-get_wall_normal().x)
		state.override = "wall_drive"
		anim.play("wall_drive")
		velocity.y = min(velocity.y,DRIVE_SPEED*-0.75)
		sound.play(resources.get_resource("bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)
		timers.coyote_time.time_left = 0.2
		sound.stop(resources.get_resource("spin_sound"))
	if is_on_floor() and velocity.y >= 0.0:
		sound.play(resources.get_resource("bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)
		state.override = "none"
		anim.play("land")
		sound.stop(resources.get_resource("spin_sound"))

func paused(delta,dir) -> void:
	velocity = Vector2.ZERO

func fast_fall(delta,dir) -> void:
	if Input.is_action_just_released("down") and anim.current_animation == "drop":
		anim.play("jump")
		state.active = "none"
		return
	if is_on_floor():
		if anim.current_animation != "land":
			anim.play("land")
		state.active = "none"
		return
	velocity.y = 800.0



func allow_jump(allow_in_air : bool = false):
	if timers.jump_buffer.time_left > 0.0 and (timers.coyote_time.time_left > 0.0 or allow_in_air):
		timers.jump_buffer.time_left = 0.0
		timers.coyote_time.time_left = 0.0
		state.vertical = "jump"
		anim.play("jump")
		velocity.y = -JUMP_SPEED
		sound.stop(resources.get_resource("jump_sound"))
		sound.play(resources.get_resource("jump_sound"),&"sfx",randf_range(0.9,1.1),1.0)

func allow_wall_drive():
	if is_on_wall() and sign(previous_velocity.x) == -sign(get_wall_normal().x) and abs(previous_velocity.x) > REVERSE_SPEED*0.5 and state.active != "fast_fall":
		velocity.y = -max(abs(previous_velocity.x),200.0)
		state.override = "wall_drive"
		anim.play("wall_drive")
		if timers.coyote_time.time_left <= 0.0:
			sound.stop(resources.get_resource("bounce_sound"))
			sound.play(resources.get_resource("bounce_sound"),&"sfx",randf_range(0.9,1.1),1.0)

func allow_fast_fall():
	if Input.is_action_pressed("down") and state.vertical != "jump" and state.override == "none":
		anim.play("drop")
		state.active = "fast_fall"


func add_capped(base,value,cap) -> Variant:
	if not MathFunctions.is_zero(value):
		var val_sign = sign(value)
		var _base = base * val_sign
		var _value = value * val_sign
		return max(_base,min(_base + _value,cap))*val_sign
	return base


func operate_camera(delta,dir) -> void:
	camera.offset.x = lerp(camera.offset.x,state.flip_dir()*48.0+32.0*dir,min(delta*3.0,1.0))

func await_ready() -> void:
	if not is_node_ready():
		await ready

func in_editor() -> bool:
	return Engine.is_editor_hint()


func _hurtbox_touched(area: Area2D) -> void:
	if area is Hazard:
		launch(area.launch_dir)

func launch(ldir : int) -> void:
	var explosion = preload("res://assets/source/vfx/explosion.tscn").instantiate()
	explosion.position = position
	get_parent().add_child(explosion)
	var dir = Input.get_axis("left","right")
	if ldir != 0:
		velocity.x = DRIVE_SPEED*0.25*ldir
	elif is_on_wall():
		velocity.x = DRIVE_SPEED*0.25*sign(get_wall_normal().x)
	elif velocity.x != 0.0:
		velocity.x = DRIVE_SPEED*0.25*sign(velocity.x)
	else:
		velocity.x = DRIVE_SPEED*0.25*state.flip_dir()
	velocity.x += 50.0*dir
	var vdir = Input.get_axis("up","down")
	velocity.y = -300.0 - 20.0*hit_in_row + 25.0*vdir
	state.override = "launched"
	anim.play("launch")
	hit_in_row += 1
	sound.stop(resources.get_resource("break_sound"))
	sound.play(resources.get_resource("break_sound"),&"sfx",randf_range(0.9,1.1),5.0)
	sound.stop(resources.get_resource("explosion_sound"))
	sound.play(resources.get_resource("explosion_sound"),&"sfx",1.0,2.0)
	sound.stop(resources.get_resource("spin_sound"))
	sound.play(resources.get_resource("spin_sound"),&"sfx",1.0,2.0)
