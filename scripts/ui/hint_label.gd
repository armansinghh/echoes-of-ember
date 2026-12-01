extends Label

@export var player: CharacterBody2D
@export var appear_x := 0.0
@export var disappear_x := 350.0
@export var fade_time := 0.8

var active := false
var tween: Tween

func _ready() -> void:
	modulate.a = 0.0

func _process(_delta: float) -> void:
	var x := player.global_position.x
	var should_show := x >= appear_x and x < disappear_x
	if should_show != active:
		active = should_show
		_fade_to(1.0 if active else 0.0)

func _fade_to(alpha: float) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate:a", alpha, fade_time)
