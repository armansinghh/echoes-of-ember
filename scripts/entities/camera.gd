extends Camera2D

@export var speed := 3.5 # x ease-out strength
@export var overshoot := 3.0 # px past the target; lower = softer x stop
@export var smooth_time_y := 1.0 # y: higher = slower, softer start and stop
@export var ground_offset := 40.0 # camera center sits this far above embers origin
@export var fall_follow := 80.0 # how far ember can fall before camera follows

@onready var target: CharacterBody2D = get_parent()

var cam_pos: Vector2
var ground_y := 0.0
var y_vel := 0.0
var shake_time := 0.0
var shake_total := 0.0
var shake_strength := 0.0

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	snap_to_target()

func snap_to_target() -> void:
	y_vel = 0.0
	ground_y = target.global_position.y
	cam_pos = Vector2(target.global_position.x, ground_y - ground_offset)
	global_position = _snap(cam_pos)

func shake(strength: float, duration: float) -> void:
	if not Settings.screen_shake:
		return
	shake_strength = strength
	shake_total = duration
	shake_time = duration

func _process(delta: float) -> void:
	_update_ground()
	var goal := Vector2(target.global_position.x, ground_y - ground_offset)

	var weight: float = 1.0 - exp(-speed * delta)
	cam_pos.x = _lerp_overshoot(cam_pos.x, goal.x, weight, overshoot)
	cam_pos.y = _smooth_damp(cam_pos.y, goal.y, smooth_time_y, delta)
	global_position = _snap(cam_pos)

	_apply_shake(delta)

func _update_ground() -> void:
	var y: float = target.global_position.y
	if target.is_on_floor():
		ground_y = y
	elif y > ground_y + fall_follow:
		ground_y = y - fall_follow # falling to a lower floor

func _apply_shake(delta: float) -> void:
	if shake_time <= 0.0:
		offset = Vector2.ZERO
		return
	shake_time -= delta
	var k: float = maxf(shake_time, 0.0) / shake_total
	offset = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_strength * k).round()

func _smooth_damp(current: float, goal: float, smooth_time: float, delta: float) -> float:
	var omega: float = 2.0 / maxf(smooth_time, 0.0001)
	var x: float = omega * delta
	var e: float = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var change: float = current - goal
	var temp: float = (y_vel + omega * change) * delta
	y_vel = (y_vel - omega * temp) * e
	var out: float = goal + (change + temp) * e
	if (goal - current > 0.0) == (out > goal) or absf(out - goal) < 0.15:
		out = goal # no overshoot, and end the tail cleanly
		y_vel = 0.0
	return out

func _lerp_overshoot(from: float, to: float, weight: float, over: float) -> float:
	var d: float = to - from
	if absf(d) < 0.001:
		return to
	var s: float = signf(d)
	var l: float = lerpf(from, to + over * s, weight)
	return minf(l, to) if s > 0.0 else maxf(l, to)

func _snap(p: Vector2) -> Vector2:
	var s: float = _screen_scale()
	return (p * s).round() / s

func _screen_scale() -> float:
	var win := get_window()
	var base := Vector2(win.content_scale_size)
	if base.x <= 0.0 or base.y <= 0.0:
		return 1.0
	return maxf(minf(win.size.x / base.x, win.size.y / base.y), 1.0)
