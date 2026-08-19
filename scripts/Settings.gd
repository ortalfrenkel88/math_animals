extends Control

const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var panel: PanelContainer = $Panel
@onready var sound_check: CheckButton = $Panel/VBox/SoundCheck
@onready var music_check: CheckButton = $Panel/VBox/MusicCheck
@onready var timer_check: CheckButton = $Panel/VBox/TimerCheck
@onready var lang_button: Button = $Panel/VBox/LangButton
@onready var back_button: Button = $BackButton


func _ready() -> void:
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_refresh_labels)
	_style_ui()
	var s: Dictionary = GameManager.save_data.settings
	sound_check.button_pressed = bool(s.get("sound_enabled", true))
	music_check.button_pressed = bool(s.get("music_enabled", true))
	timer_check.button_pressed = bool(s.get("timer_enabled", true))
	sound_check.toggled.connect(_on_sound)
	music_check.toggled.connect(_on_music)
	timer_check.toggled.connect(_on_timer)
	lang_button.pressed.connect(_on_lang)
	back_button.pressed.connect(_go_home)
	_refresh_labels(LocaleManager.current_language)


func _style_ui() -> void:
	KidUIStyle.style_panel(panel)
	KidUIStyle.style_check_option(sound_check)
	KidUIStyle.style_check_option(music_check)
	KidUIStyle.style_check_option(timer_check)
	KidUIStyle.style_secondary_button(lang_button)
	lang_button.custom_minimum_size = Vector2(0, 88)
	KidUIStyle.style_icon_button(back_button)


func _refresh_labels(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control(self)
	sound_check.text = tr("settings_sound")
	music_check.text = tr("settings_music")
	timer_check.text = tr("settings_timer")
	lang_button.text = tr("lang_he") if LocaleManager.current_language == "en" else tr("lang_en")


func _on_sound(on: bool) -> void:
	GameManager.save_data.settings.sound_enabled = on
	GameManager.save_game()
	if on:
		AudioManager.play_sfx("button_tap")


func _on_music(on: bool) -> void:
	GameManager.save_data.settings.music_enabled = on
	GameManager.save_game()
	if on:
		AudioManager.play_music("track_meadow")
	else:
		AudioManager.stop_music()


func _on_timer(on: bool) -> void:
	GameManager.save_data.settings.timer_enabled = on
	GameManager.save_game()


func _on_lang() -> void:
	var next := "he" if LocaleManager.current_language == "en" else "en"
	LocaleManager.set_language(next)
	AudioManager.play_sfx("button_tap")


func _go_home() -> void:
	get_tree().change_scene_to_file("res://scenes/HomeScreen.tscn")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_home()
