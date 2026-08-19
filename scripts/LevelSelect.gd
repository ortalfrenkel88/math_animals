extends Control

const LevelConfigData = preload("res://scripts/LevelConfig.gd")
const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var scroll_container: ScrollContainer = $ScrollContainer
@onready var path_container: Control = $ScrollContainer/PathContainer
@onready var back_button: Button = $BackButton
@onready var mascot_marker: TextureRect = $ScrollContainer/PathContainer/MascotMarker


func _ready() -> void:
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_on_language_changed)
	_style_ui()
	back_button.pressed.connect(_go_home)
	_build_level_nodes()
	_place_mascot_marker()
	_apply_rtl()
	_scroll_to_current_level()
	AudioManager.play_music("track_meadow")


func _style_ui() -> void:
	KidUIStyle.style_icon_button(back_button)


func _on_language_changed(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control(self)
	_apply_rtl()
	_build_level_nodes()


func _apply_rtl() -> void:
	var mirrored := LocaleManager.is_rtl
	path_container.scale.x = -1.0 if mirrored else 1.0
	if mascot_marker:
		mascot_marker.scale.x = -1.0 if mirrored else 1.0


func _build_level_nodes() -> void:
	for i in range(1, 11):
		var node: Button = path_container.get_node("Level%d" % i)
		KidUIStyle.style_level_node(node)
		var data := GameManager.get_level_data(i)
		var stars: int = int(data.stars)
		var unlocked: bool = bool(data.unlocked)
		node.text = tr("lbl_level") % i
		if stars > 0:
			node.text += "\n" + "⭐".repeat(stars)
		node.disabled = false
		if not unlocked:
			node.text = "🔒"
		if node.pressed.get_connections().is_empty():
			node.pressed.connect(_on_level_pressed.bind(i))


func _place_mascot_marker() -> void:
	var highest_unlocked := 1
	for i in range(1, 11):
		if GameManager.is_level_unlocked(i):
			highest_unlocked = i
	var animal: String = LevelConfigData.get_level(highest_unlocked).animal
	var tex_path := "res://assets/animals/counting/%s_count.png" % animal
	if not ResourceLoader.exists(tex_path):
		tex_path = "res://assets/animals/mascots/%s_spritesheet.png" % animal
	mascot_marker.texture = load(tex_path)
	mascot_marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mascot_marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var node: Control = path_container.get_node("Level%d" % highest_unlocked)
	var center := node.position + node.size * 0.5
	mascot_marker.position = center - Vector2(36, 92)
	mascot_marker.size = Vector2(72, 72)
	mascot_marker.visible = true


func _scroll_to_current_level() -> void:
	await get_tree().process_frame
	var highest_unlocked := 1
	for i in range(1, 11):
		if GameManager.is_level_unlocked(i):
			highest_unlocked = i
	var node: Control = path_container.get_node("Level%d" % highest_unlocked)
	scroll_container.ensure_control_visible(node)


func _on_level_pressed(level: int) -> void:
	AudioManager.play_sfx("button_tap")
	var unlocked := GameManager.is_level_unlocked(level)
	if not unlocked:
		var node: Button = path_container.get_node("Level%d" % level)
		var tween := create_tween()
		tween.tween_property(node, "position:x", node.position.x + 8, 0.05)
		tween.tween_property(node, "position:x", node.position.x - 8, 0.05)
		tween.tween_property(node, "position:x", node.position.x, 0.05)
		return
	GameManager.start_level(level)
	get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")


func _go_home() -> void:
	get_tree().change_scene_to_file("res://scenes/HomeScreen.tscn")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_home()
