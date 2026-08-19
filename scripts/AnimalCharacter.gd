extends AnimatedSprite2D

@export var animal_name: String = "benny"

var _current_state: String = "idle"


func _ready() -> void:
	_play_safe("idle")


func play_state(state: String) -> void:
	_current_state = state
	_play_safe(state)


func _play_safe(state: String) -> void:
	if sprite_frames == null:
		return
	if sprite_frames.has_animation(state):
		play(state)
	elif sprite_frames.has_animation("idle"):
		play("idle")


func _on_animation_finished() -> void:
	if animation not in ["idle", "celebrate"]:
		_play_safe("idle")
