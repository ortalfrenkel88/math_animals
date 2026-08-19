extends Control

const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var title_label: Label = $VBox/TitleLabel
@onready var retry_button: Button = $VBox/RetryButton
@onready var home_button: Button = $VBox/HomeButton


func _ready() -> void:
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_on_language_changed)
	_style_ui()
	_refresh_labels()
	AudioManager.play_sfx("level_fail")
	AudioManager.play_narration("level_fail")
	retry_button.pressed.connect(_on_retry)
	home_button.pressed.connect(_on_home)


func _style_ui() -> void:
	KidUIStyle.style_screen_title(title_label)
	KidUIStyle.style_menu_primary(retry_button)
	KidUIStyle.style_menu_secondary(home_button)


func _on_language_changed(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control(self)
	_refresh_labels()


func _refresh_labels() -> void:
	title_label.text = tr("level_fail")
	retry_button.text = tr("btn_retry")
	home_button.text = tr("btn_home")


func _on_retry() -> void:
	GameManager.start_level(GameManager.current_level)
	get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")


func _on_home() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_home()
