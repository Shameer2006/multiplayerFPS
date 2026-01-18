extends CharacterBody3D
@onready var muzzleflash: GPUParticles3D = $Camera3D/gun/muzzleflash

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera: Camera3D = $Camera3D

const SPEED = 7.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.003

var rotation_x = 0.0
var is_shooting = false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) # Capture mouse at start
	# Connect to animation finished signal
	animation_player.animation_finished.connect(_on_animation_finished)

func _unhandled_input(event):
	# ---- MOUSE LOOK ----
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		rotation_x -= event.relative.y * MOUSE_SENSITIVITY
		rotation_x = clamp(rotation_x, -1.5, 1.5)
		camera.rotation.x = rotation_x
	
	# ---- ESC TOGGLE MOUSE ----
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# ---- SHOOT INPUT (LEFT CLICK) ----
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			shoot()

func shoot():
	if is_shooting:
		return
	is_shooting = true
	animation_player.play("shoot")

func _on_animation_finished(anim_name: String):
	if anim_name == "shoot":
		muzzleflash.restart()
		muzzleflash.emitting = true
		is_shooting = false
		_update_movement_animation()

func _physics_process(delta: float) -> void:
	# ---- GRAVITY ----
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# ---- JUMP ----
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# ---- MOVEMENT INPUT ----
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
	# Update animations
	_update_movement_animation()

func _update_movement_animation():
	if is_shooting:
		return  # Don't change animation while shooting
	
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var is_moving = input_dir != Vector2.ZERO
	
	if is_moving:
		if animation_player.current_animation != "move":
			animation_player.play("move")
	else:
		if animation_player.current_animation != "ideal":
			animation_player.play("ideal")
