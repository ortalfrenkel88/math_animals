extends Control

const KidUIStyle = preload("res://scripts/KidUI.gd")

const ANIMALS: Array[Dictionary] = [
	{"name": "benny", "pos": Vector2(90, 420), "scale": 1.1},
	{"name": "fifi", "pos": Vector2(610, 380), "scale": 1.0},
	{"name": "coco", "pos": Vector2(120, 780), "scale": 0.95},
	{"name": "leo", "pos": Vector2(600, 820), "scale": 1.05},
	{"name": "ellie", "pos": Vector2(60, 600), "scale": 0.9},
	{"name": "una", "pos": Vector2(640, 600), "scale": 1.15},
]

@onready var play_button: Button = $Content/PlayButton
@onready var settings_button: Button = $Content/SettingsButton
@onready var lang_button: Button = $LangButton
@onready var title_label: Label = $Content/TitleLabel
@onready var subtitle_label: Label = $Content/SubtitleLabel
@onready var animals_layer: Control = $AnimalsLayer


func _ready() -> void:
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_refresh_ui)
	play_button.pressed.connect(_on_play)
	settings_button.pressed.connect(_on_settings)
	lang_button.pressed.connect(_on_lang_toggle)
	_style_ui()
	_spawn_animals()
	_refresh_ui(LocaleManager.current_language)
	AudioManager.play_music("track_meadow")


func _style_ui() -> void:
	KidUIStyle.style_title(title_label, 58)
	KidUIStyle.style_subtitle(subtitle_label)
	KidUIStyle.style_play_button(play_button)
	KidUIStyle.style_secondary_button(settings_button)
	KidUIStyle.style_lang_button(lang_button)
	play_button.custom_minimum_size = Vector2(300, 96)
	settings_button.custom_minimum_size = Vector2(300, 80)


func _spawn_animals() -> void:
	for i in ANIMALS.size():
		var info: Dictionary = ANIMALS[i]
		var name: String = info.name
		var tex_path := "res://assets/animals/counting/%s_count.png" % name
		if not ResourceLoader.exists(tex_path):
			tex_path = "res://assets/animals/mascots/%s_spritesheet.png" % name
		var rect := TextureRect.new()
		rect.texture = load(tex_path)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.custom_minimum_size = Vector2(100, 100)
		rect.size = Vector2(100, 100)
		var target_scale := Vector2.ONE * float(info.scale)
		rect.scale = target_scale
		rect.pivot_offset = rect.size * 0.5
		rect.position = info.pos - rect.size * 0.5 * target_scale
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		animals_layer.add_child(rect)
		_animate_animal(rect, i * 0.15, target_scale)


func _animate_animal(node: Control, delay: float, target_scale: Vector2) -> void:
	var base_y := node.position.y
	node.modulate.a = 0.0
	node.scale = Vector2.ZERO
	await get_tree().create_timer(delay).timeout
	var pop := node.create_tween()
	pop.set_parallel(true)
	pop.tween_property(node, "modulate:a", 1.0, 0.25)
	pop.tween_property(node, "scale", target_scale, 0.35).set_trans(Tween.TRANS_BACK)
	var bob := node.create_tween().set_loops()
	bob.tween_property(node, "position:y", base_y - 14, 0.9).set_trans(Tween.TRANS_SINE)
	bob.tween_property(node, "position:y", base_y + 14, 0.9).set_trans(Tween.TRANS_SINE)
	var wiggle := node.create_tween().set_loops()
	wiggle.tween_property(node, "rotation", 0.06, 1.2).set_trans(Tween.TRANS_SINE)
	wiggle.tween_property(node, "rotation", -0.06, 1.2).set_trans(Tween.TRANS_SINE)


func _refresh_ui(_lang: String) -> void:
	title_label.text = tr("app_name")
	subtitle_label.text = "🌈 " + tr("home_subtitle") + " 🌈"
	play_button.text = "▶  " + tr("btn_play")
	settings_button.text = tr("btn_settings")
	lang_button.text = "🇮🇱" if LocaleManager.current_language == "en" else "🇬🇧"


func _on_play() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")


func _on_settings() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().change_scene_to_file("res://scenes/Settings.tscn")


func _on_lang_toggle() -> void:
	var next := "he" if LocaleManager.current_language == "en" else "en"
	LocaleManager.set_language(next)
	AudioManager.play_sfx("button_tap")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
