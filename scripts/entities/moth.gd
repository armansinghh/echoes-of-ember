extends Area2D

@export var player: CharacterBody2D
@export var trigger_range := 160.0
@export var emerge_offset := Vector2(0, 48)
@export var chase_speed := 130.0
@export var give_up_distance := 360.0

enum State { HIDDEN, EMERGING, CHASING, GONE }

@onready var sprite: AnimatedSprite2D = $Sprite

var state := State.HIDDEN
var origin: Vector2
var tween: Tween

func _ready() -> void:
	origin = global_position
	body_entered.connect(_on_body_entered)
	player.respawned.connect(reset)
	sprite.play()
	reset()

func reset() -> void:
	if tween:
		tween.kill()
	state = State.HIDDEN
	global_position = origin
	modulate.a = 1.0
	z_index = 0
	hide()

func _physics_process(delta: float) -> void:
	if state == State.HIDDEN and absf(player.global_position.x - origin.x) < trigger_range:
		state = State.EMERGING
		show()
		tween = create_tween()
		tween.tween_property(self, "global_position", origin + emerge_offset, 0.8)
		tween.tween_callback(func():
			z_index = 5
			state = State.CHASING
		)
	elif state == State.CHASING:
		var to_player := player.global_position - global_position
		if to_player.length() > give_up_distance:
			state = State.GONE
			tween = create_tween()
			tween.tween_property(self, "modulate:a", 0.0, 1.0)
			tween.tween_callback(hide)
		else:
			global_position += to_player.normalized() * chase_speed * delta
			sprite.flip_h = to_player.x < 0.0

func _on_body_entered(body: Node2D) -> void:
	if state == State.CHASING and body == player:
		player.die.call_deferred()
