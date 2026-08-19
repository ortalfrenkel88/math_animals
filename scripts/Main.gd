extends Control

const KidUIStyle = preload("res://scripts/KidUI.gd")

const ANIMALS := ["benny", "fifi", "coco", "leo", "una"]

@onready var logo: Label = $Content/Logo
@onready var tagline: Label = $Content/Tagline
@onready var animals_row: HBoxContainer = $Content/AnimalsRow


func _ready() -> void:
	KidUIStyle.style_title(logo, 52)
	KidUIStyle.style_subtitle(tagline)
	tagline.text = "🐰 🐸 🐱 🦁 🦄"
	_populate_animals()
	AudioManager.play_music("track_meadow")
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/HomeScreen.tscn")


func _populate_animals() -> void:
	for name in ANIMALS:
		var tex_path := "res://assets/animals/counting/%s_count.png" % name
		if not ResourceLoader.exists(tex_path):
			tex_path = "res://assets/animals/mascots/%s_spritesheet.png" % name
		var rect := TextureRect.new()
		rect.texture = load(tex_path)
		rect.custom_minimum_size = Vector2(72, 72)
		rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		animals_row.add_child(rect)
		var tween := rect.create_tween().set_loops()
		tween.tween_property(rect, "scale", Vector2(1.15, 1.15), 0.5).set_trans(Tween.TRANS_SINE)
		tween.tween_property(rect, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)
