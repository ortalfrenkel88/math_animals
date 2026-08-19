extends TextureButton

@export var animal_name: String = "benny"
@export var is_crossed_out: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(60, 60)
	if is_crossed_out:
		modulate.a = 0.4
		var x_overlay := TextureRect.new()
		x_overlay.texture = load("res://assets/ui/cross_overlay.png")
		x_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		x_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(x_overlay)
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	AudioManager.play_animal_sound(animal_name, "count")
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)
