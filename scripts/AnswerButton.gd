class_name AnswerButton
extends Button

const KidUIStyle = preload("res://scripts/KidUI.gd")

@export var value: int = 0
@export var button_color: Color = Color("#FFD166")

signal answer_selected(value: int)


func _ready() -> void:
	custom_minimum_size = Vector2(140, 96)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pressed.connect(_on_pressed)


func setup(val: int, color: Color) -> void:
	value = val
	button_color = color
	disabled = false
	scale = Vector2.ONE
	rotation = 0.0
	KidUIStyle.style_answer_button(self, color, val)


func _on_pressed() -> void:
	disabled = true
	AudioManager.play_sfx("button_tap")
	emit_signal("answer_selected", value)


func flash_correct() -> void:
	KidUIStyle.style_answer_button(self, Color("#2DC653"), value)
	var particles := CPUParticles2D.new()
	particles.amount = 32
	particles.lifetime = 0.7
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 12.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.gravity = Vector2(0, 100)
	particles.initial_velocity_min = 50.0
	particles.initial_velocity_max = 120.0
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color("#FFD700")
	add_child(particles)
	particles.position = size * 0.5
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func flash_wrong() -> void:
	KidUIStyle.style_answer_button(self, Color("#FF4D4D"), value)
	pivot_offset = size * 0.5
	var tween := create_tween()
	for _i in 3:
		tween.tween_property(self, "rotation", 0.08, 0.05)
		tween.tween_property(self, "rotation", -0.08, 0.05)
	tween.tween_property(self, "rotation", 0.0, 0.05)


func reset_position() -> void:
	scale = Vector2.ONE
	rotation = 0.0
