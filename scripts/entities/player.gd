extends CharacterBody2D
signal respawned

const MAX_SPEED := 200.0
const ACCEL := 1200.0
const FRICTION := 1000.0
const GRAVITY := 800.0
const JUMP_VELOCITY := -325.0
const FALL_LIMIT := 560.0

@onready var ember: AnimatedSprite2D = $Ember
@onready var fire: AnimatedSprite2D = $Fire

var spawn_position: Vector2
var fire_base: Vector2
var dying := false

func _ready() -> void:
	spawn_position = global_position
	fire_base = fire.position
	fire.play("flicker")

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")

	if dir != 0.0:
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

	move_and_slide()

	if global_position.y > FALL_LIMIT:
		respawn()

func die() -> void:
	if dying:
		return
	dying = true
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
	set_physics_process(true)
	respawned.emit()
	
