extends CharacterBody2D
signal respawned

@export var step_left: AudioStream
@export var step_right: AudioStream
@export var jump_sound: AudioStream
@export var death_sound: AudioStream

const MAX_SPEED := 200.0
const ACCEL := 1200.0
const FRICTION := 1000.0
const GRAVITY := 800.0
const JUMP_VELOCITY := -325.0
const FALL_LIMIT := 560.0
const STEP_FRAMES := [0, 2]

@onready var ember: AnimatedSprite2D = $Ember
@onready var fire: AnimatedSprite2D = $Fire

var spawn_position: Vector2
var fire_base: Vector2
var dying := false
var walking := false
var step_index := 0

func _ready() -> void:
	spawn_position = global_position
	fire_base = fire.position
	fire.play("flicker")
	ember.frame_changed.connect(_on_ember_frame)

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")

	var moving := dir != 0.0
	if moving and not walking and is_on_floor():
		_step()
	walking = moving

	if moving:
		velocity.x = move_toward(velocity.x, dir * MAX_SPEED, ACCEL * delta)
		ember.flip_h = dir < 0.0
		fire.position.x = -fire_base.x if dir < 0.0 else fire_base.x
		if ember.animation != "walk" or not ember.is_playing():
			ember.play("walk")
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		ember.stop()
		ember.frame = 0

	velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		SoundManager.play_sfx(jump_sound, 0.05, -20.0)

	move_and_slide()

	if global_position.y > FALL_LIMIT:
		respawn()

func _step() -> void:
	SoundManager.play_sfx(step_left if step_index == 0 else step_right, 0.08, -16.0)
	step_index = 1 - step_index

func _on_ember_frame() -> void:
	if dying or not ember.is_playing() or not is_on_floor():
		return
	if ember.frame in STEP_FRAMES:
		_step()

func die() -> void:
	if dying:
		return
	dying = true
	SoundManager.play_sfx(death_sound, 0.0, 0.0)
	set_physics_process(false)
	ember.modulate = Color(1.0, 0.45, 0.45)
	$Camera2D.shake(8.0, 0.4)
	await get_tree().create_timer(0.35).timeout
	respawn()

func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	ember.modulate = Color.WHITE
	reset_physics_interpolation()
	$Camera2D.snap_to_target()
	dying = false
	walking = false
	set_physics_process(true)
	respawned.emit()
