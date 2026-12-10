extends Area2D

@export var patrol_distance := 96.0
@export var speed := 40.0
@export var bob_height := 6.0
@export var bob_speed := 3.0

@onready var sprite: AnimatedSprite2D = $Sprite

var origin: Vector2
var offset_x := 0.0
var dir := 1.0
var t := 0.0

func _ready() -> void:
	origin = global_position
	body_entered.connect(_on_body_entered)
	sprite.play()

func _physics_process(delta: float) -> void:
	t += delta
	offset_x += dir * speed * delta
	if absf(offset_x) >= patrol_distance:
		offset_x = clampf(offset_x, -patrol_distance, patrol_distance)
		dir = -dir
	global_position = origin + Vector2(offset_x, sin(t * bob_speed) * bob_height)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die.call_deferred()
