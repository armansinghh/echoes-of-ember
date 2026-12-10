extends Area2D

signal splashed(pos: Vector2)

@export var fall_speed := 100.0
@export var start_delay := 0.3
@export var splash_offset_y := -8.0 

@onready var sprite: AnimatedSprite2D = $Sprite

var falling := false
var landed := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.play("start")
	await get_tree().create_timer(start_delay, false).timeout
	if not landed:
		falling = true
		sprite.play("fall")

func _physics_process(delta: float) -> void:
	if falling:
		position.y += fall_speed * delta
		if position.y > 1500.0:
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	if landed:
		return
	if body.has_method("die"):
		body.die.call_deferred()
	elif body is TileMapLayer or body is StaticBody2D:
		_splash()

func _splash() -> void:
	landed = true
	falling = false
	set_deferred("monitoring", false)
	sprite.position.y = splash_offset_y
	sprite.play("splash")
	await sprite.animation_finished
	splashed.emit(sprite.global_position)
	queue_free()
