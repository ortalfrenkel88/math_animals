extends CanvasLayer

const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var _panel: PanelContainer = $Panel
@onready var _label: Label = $Panel/Label


func _ready() -> void:
	layer = 100
	visible = false
	KidUIStyle.style_panel(_panel, KidUIStyle.SHADOW, KidUIStyle.BTN_PINK)
	KidUIStyle.style_game_hint(_label)
	_label.add_theme_color_override("font_color", KidUIStyle.WHITE)
	if GameManager:
		GameManager.save_error_toast.connect(_on_save_error)


func _on_save_error() -> void:
	_label.text = tr("save_error")
	visible = true
	var tween := create_tween()
	tween.tween_interval(2.0)
	tween.tween_callback(func(): visible = false)
