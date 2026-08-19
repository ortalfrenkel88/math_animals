extends Control

const LevelConfigData = preload("res://scripts/LevelConfig.gd")
const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var title_label: Label = $VBox/TitleLabel
@onready var stars_label: Label = $VBox/StarsRow/StarsLabel
@onready var next_button: Button = $VBox/NextButton
@onready var retry_button: Button = $VBox/RetryButton
@onready var home_button: Button = $VBox/HomeButton
@onready var grow_up_label: Label = $VBox/GrowUpLabel
@onready var mascot: AnimatedSprite2D = $Mascot

var _stars: int = 0


func _ready() -> void:
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_on_language_changed)
	_style_ui()
	_stars = GameManager.complete_level()
	_refresh_labels()
	_play_feedback()
	next_button.pressed.connect(_on_next)
	retry_button.pressed.connect(_on_retry)
	home_button.pressed.connect(_on_home)


func _style_ui() -> void:
	KidUIStyle.style_screen_title(title_label)
	KidUIStyle.style_stars_display(stars_label)
	KidUIStyle.style_body_message(grow_up_label)
	KidUIStyle.style_menu_primary(next_button)
	KidUIStyle.style_menu_secondary(retry_button)
	KidUIStyle.style_menu_secondary(home_button)


func _on_language_changed(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control(self)
	_refresh_labels()


func _refresh_labels() -> void:
	title_label.text = tr("level_complete") if _stars > 0 else tr("level_fail")
	stars_label.text = "⭐".repeat(_stars) if _stars > 0 else "—"
	next_button.visible = _stars >= 1 and GameManager.current_level < 10
	next_button.text = tr("btn_next")
	retry_button.visible = _stars == 0
	retry_button.text = tr("btn_retry")
	home_button.text = tr("btn_home")
	grow_up_label.visible = GameManager.current_level == 5 and _stars > 0
	if grow_up_label.visible:
		grow_up_label.text = tr("grow_up_msg")


func _play_feedback() -> void:
	if _stars > 0:
		AudioManager.play_sfx("level_complete")
		AudioManager.play_narration("level_complete")
	else:
		AudioManager.play_sfx("level_fail")
		AudioManager.play_narration("level_fail")
	var animal: String = LevelConfigData.get_level(GameManager.current_level).animal
	if mascot:
		var frames_path := "res://assets/animals/mascots/%s_frames.tres" % animal
		if ResourceLoader.exists(frames_path):
			mascot.sprite_frames = load(frames_path)
		mascot.animal_name = animal
	if GameManager.current_level == 5 and _stars > 0:
		AudioManager.play_narration("grow_up")
		if mascot:
			mascot.play_state("grow_up")
	elif _stars > 0 and mascot:
		mascot.play_state("celebrate")
	elif mascot:
		mascot.play_state("sad")


func _on_next() -> void:
	GameManager.start_level(GameManager.current_level + 1)
	get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")


func _on_retry() -> void:
	GameManager.start_level(GameManager.current_level)
	get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")


func _on_home() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_home()
