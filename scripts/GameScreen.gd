extends Control

const LevelConfigData = preload("res://scripts/LevelConfig.gd")
const KidUIStyle = preload("res://scripts/KidUI.gd")

const BUTTON_COLORS: Array[Color] = [
	Color("#FFD166"),
	Color("#06D6A0"),
	Color("#118AB2"),
	Color("#EF476F"),
]

@onready var header: PanelContainer = $Header
@onready var background: TextureRect = $Background
@onready var counting_panel: PanelContainer = $VisualCountingArea/CountingPanel
@onready var question_panel: PanelContainer = $QuestionPanel
@onready var stars_label: Label = $Header/Margin/Row/StarsLabel
@onready var level_label: Label = $Header/Margin/Row/LevelLabel
@onready var hearts_row: HBoxContainer = $Header/Margin/Row/HeartsRow
@onready var visual_area: Control = $VisualCountingArea
@onready var left_group: Container = $VisualCountingArea/CountingPanel/Row/LeftSpriteGroup
@onready var operator_label: Label = $VisualCountingArea/CountingPanel/Row/OperatorLabel
@onready var right_group: Container = $VisualCountingArea/CountingPanel/Row/RightSpriteGroup
@onready var right_digit: Label = $VisualCountingArea/CountingPanel/Row/RightDigit
@onready var mascot_area: Control = $MascotArea
@onready var mascot: AnimatedSprite2D = $MascotArea/AnimalMascot
@onready var question_label: Label = $QuestionPanel/QuestionLabel
@onready var answer_row_top: HBoxContainer = $AnswerArea/RowTop
@onready var answer_row_bottom: HBoxContainer = $AnswerArea/RowBottom
@onready var progress_dots: HBoxContainer = $ProgressDots
@onready var timer_arc: TextureProgressBar = $TimerArc
@onready var pause_button: Button = $PauseButton
@onready var hint_label: Label = $HintLabel
@onready var tutorial_overlay: CanvasLayer = $TutorialOverlay

var _current_question: Dictionary = {}
var _answer_buttons: Array[AnswerButton] = []
var _heart_nodes: Array[TextureRect] = []
var _dot_nodes: Array[TextureRect] = []
var _timer_seconds: float = 0.0
var _timer_remaining: float = 0.0
var _timer_active: bool = false
var _input_locked: bool = false
var _tutorial_step: int = 0
var _color_rotation: int = 0
var counting_sprite_scene: PackedScene = preload("res://scenes/components/CountingSprite.tscn")
var answer_button_scene: PackedScene = preload("res://scenes/components/AnswerButton.tscn")
var pause_menu_scene: PackedScene = preload("res://scenes/PauseMenu.tscn")
var _pause_menu: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("always_process")
	LocaleManager.apply_rtl_to_control(self)
	LocaleManager.language_changed.connect(_on_language_changed)
	GameManager.session_updated.connect(_refresh_header)
	_collect_ui_refs()
	_style_game_ui()
	_apply_level_background()
	pause_button.pressed.connect(_open_pause)
	_setup_hearts_and_dots()
	_apply_timer_rtl()
	_refresh_header()
	_show_level_intro()
	if GameManager.should_show_tutorial():
		_start_tutorial()
	else:
		_load_next_question()
	AudioManager.play_music(LevelConfigData.get_music_track(GameManager.current_level))


func _style_game_ui() -> void:
	KidUIStyle.style_panel(header, KidUIStyle.WHITE, KidUIStyle.BTN_BLUE)
	KidUIStyle.style_cream_panel(counting_panel)
	KidUIStyle.style_panel(question_panel, Color("#FFFFFF"), KidUIStyle.BTN_TEAL)
	KidUIStyle.style_game_question(question_label)
	KidUIStyle.style_game_hint(hint_label)
	KidUIStyle.style_header_label(stars_label, 24)
	KidUIStyle.style_header_label(level_label, 30)
	KidUIStyle.style_operator(operator_label)
	KidUIStyle.style_big_digit(right_digit)
	KidUIStyle.style_icon_button(pause_button, KidUIStyle.BTN_BLUE)
	pause_button.text = "⏸"
	var skip_btn: Button = tutorial_overlay.get_node("SkipButton")
	KidUIStyle.style_skip_button(skip_btn)
	skip_btn.text = tr("btn_skip")
	var bubble: Label = tutorial_overlay.get_node("BubblePanel/Bubble")
	KidUIStyle.style_tutorial_bubble(bubble)
	tutorial_overlay.get_node("Dim").color = Color(0.15, 0.1, 0.25, 0.35)
	for btn in _answer_buttons:
		btn.custom_minimum_size = Vector2(140, 96)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _collect_ui_refs() -> void:
	_answer_buttons.clear()
	for row in [answer_row_top, answer_row_bottom]:
		for child in row.get_children():
			child.queue_free()
	for i in 4:
		var btn: AnswerButton = answer_button_scene.instantiate()
		btn.answer_selected.connect(_on_answer_selected)
		if i < 2:
			answer_row_top.add_child(btn)
		else:
			answer_row_bottom.add_child(btn)
		_answer_buttons.append(btn)
	for child in hearts_row.get_children():
		_heart_nodes.append(child as TextureRect)
	for child in progress_dots.get_children():
		_dot_nodes.append(child as TextureRect)


func _setup_hearts_and_dots() -> void:
	pass


func _on_language_changed(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control(self)
	_apply_rtl_layout()
	_apply_timer_rtl()
	if not _current_question.is_empty():
		_update_question_text()


func _apply_level_background() -> void:
	if background:
		background.texture = load(LevelConfigData.get_level_background(GameManager.current_level))


func _apply_timer_rtl() -> void:
	if not timer_arc:
		return
	if LocaleManager.is_rtl:
		timer_arc.fill_mode = TextureProgressBar.FILL_COUNTER_CLOCKWISE
	else:
		timer_arc.fill_mode = TextureProgressBar.FILL_CLOCKWISE


func _apply_rtl_layout() -> void:
	var row := $VisualCountingArea/CountingPanel/Row
	if LocaleManager.is_rtl:
		row.move_child(right_group, 0)
		row.move_child(operator_label, 1)
		row.move_child(left_group, 2)
		if right_digit.visible:
			row.move_child(right_digit, 0)
	else:
		row.move_child(left_group, 0)
		row.move_child(operator_label, 1)
		row.move_child(right_group, 2)
		if right_digit.visible:
			row.move_child(right_digit, 2)
	left_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	operator_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	operator_label.custom_minimum_size = Vector2(48, 0)


func _show_level_intro() -> void:
	var animal: String = LevelConfigData.get_level(GameManager.current_level).animal
	if mascot:
		mascot.animal_name = animal
		var frames_path := "res://assets/animals/mascots/%s_frames.tres" % animal
		if ResourceLoader.exists(frames_path):
			mascot.sprite_frames = load(frames_path)
		mascot.play_state("intro")


func _start_tutorial() -> void:
	tutorial_overlay.visible = true
	_tutorial_step = 1
	_show_tutorial_step()
	get_tree().create_timer(2.0).timeout.connect(func(): tutorial_overlay.get_node("SkipButton").visible = true)


func _show_tutorial_step() -> void:
	var bubble: Label = tutorial_overlay.get_node("BubblePanel/Bubble")
	match _tutorial_step:
		1:
			bubble.text = tr("tutorial_step_1")
		2:
			bubble.text = tr("tutorial_step_2")
			_show_tutorial_sample()
		3:
			bubble.text = tr("tutorial_step_3")
			_render_answers()
		_:
			_finish_tutorial()


func _show_tutorial_sample() -> void:
	visual_area.visible = true
	mascot_area.visible = false
	_current_question = {
		"a": 2, "b": 1, "op": "+", "correct": 3,
		"visual_mode": "full", "sprite_animal": "benny",
		"question_key": "q_addition", "choices": [2, 3, 4, 5],
	}
	_render_visuals()
	_update_question_text()
	_render_answers()


func _on_tutorial_tap() -> void:
	if not tutorial_overlay.visible:
		return
	_tutorial_step += 1
	if _tutorial_step > 3:
		_finish_tutorial()
	else:
		_show_tutorial_step()


func _on_tutorial_skip() -> void:
	_finish_tutorial()


func _finish_tutorial() -> void:
	tutorial_overlay.visible = false
	GameManager.mark_tutorial_complete()
	_load_next_question()


func _load_next_question() -> void:
	if GameManager.is_level_complete():
		get_tree().change_scene_to_file("res://scenes/LevelComplete.tscn")
		return
	hint_label.visible = false
	_current_question = GameManager.question_generator.generate(GameManager.current_level)
	_color_rotation = (_color_rotation + 1) % 4
	_render_question()
	_start_timer_if_needed()
	_narrate_question()


func _render_question() -> void:
	_render_visuals()
	_update_question_text()
	_render_answers()
	_update_progress_dots()
	_refresh_header()


func _render_visuals() -> void:
	for c in left_group.get_children():
		c.queue_free()
	for c in right_group.get_children():
		c.queue_free()
	right_digit.visible = false
	right_group.visible = true

	var mode: String = _current_question.visual_mode
	var level_cfg := LevelConfigData.get_level(GameManager.current_level)
	var animal: String = _current_question.sprite_animal

	if mode == "none":
		visual_area.visible = false
		mascot_area.visible = true
		if mascot:
			mascot.animal_name = level_cfg.animal
			mascot.play_state("idle")
		return

	visual_area.visible = true
	mascot_area.visible = false
	var op: String = _current_question.op
	var a: int = _current_question.a
	var b: int = _current_question.b
	operator_label.text = op

	if mode == "full":
		if op == "+":
			_populate_sprites(left_group, a, animal, false)
			_populate_sprites(right_group, b, animal, false)
		else:
			_populate_sprites(left_group, a, animal, false)
			_populate_sprites(right_group, b, animal, true)
	elif mode == "partial":
		_populate_sprites(left_group, a, animal, false)
		right_group.visible = false
		right_digit.visible = true
		right_digit.text = str(b)

	_apply_rtl_layout()


func _populate_sprites(container: Container, count: int, animal: String, crossed: bool) -> void:
	if count <= 0:
		var zero := Label.new()
		zero.text = "0"
		KidUIStyle.style_big_digit(zero)
		zero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		container.add_child(zero)
		return
	var grid := GridContainer.new()
	grid.columns = mini(count, 5)
	container.add_child(grid)
	for i in count:
		var sprite: TextureButton = counting_sprite_scene.instantiate()
		sprite.animal_name = animal
		sprite.is_crossed_out = crossed
		sprite.texture_normal = load("res://assets/animals/counting/%s_count.png" % animal)
		sprite.custom_minimum_size = Vector2(64, 64)
		grid.add_child(sprite)
		sprite.modulate.a = 0.0
		sprite.scale = Vector2.ZERO
		var delay := i * 0.05
		get_tree().create_timer(delay).timeout.connect(func():
			var tween := sprite.create_tween()
			sprite.modulate.a = 0.4 if crossed else 1.0
			tween.tween_property(sprite, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK)
		)


func _update_question_text() -> void:
	var q := _current_question
	var mode: String = q.visual_mode
	if mode == "full":
		var animal_key: String = LevelConfigData.get_animal_display_key(q.sprite_animal)
		var animal_name := tr(animal_key)
		var eq := "%d %s %d = ?" % [q.a, q.op, q.b]
		if q.op == "+":
			question_label.text = eq + "\n" + (tr("q_count_add") % animal_name)
		else:
			question_label.text = eq + "\n" + (tr("q_count_sub") % animal_name)
	else:
		question_label.text = tr(q.question_key) % [q.a, q.b]


func _render_answers() -> void:
	var choices: Array = _current_question.get("choices", [])
	if choices.size() < 4:
		push_warning("Question missing answer choices: %s" % str(_current_question))
		return
	for i in _answer_buttons.size():
		var btn := _answer_buttons[i]
		btn.visible = true
		btn.disabled = false
		btn.reset_position()
		var color_idx := (i + _color_rotation) % BUTTON_COLORS.size()
		btn.setup(int(choices[i]), BUTTON_COLORS[color_idx])


func _narrate_question() -> void:
	AudioManager.speak(question_label.text)


func _start_timer_if_needed() -> void:
	var cfg := LevelConfigData.get_level(GameManager.current_level)
	_timer_seconds = float(cfg.time_sec)
	if _timer_seconds <= 0 or not GameManager.save_data.settings.get("timer_enabled", true):
		timer_arc.visible = false
		_timer_active = false
		return
	timer_arc.visible = true
	timer_arc.max_value = _timer_seconds
	_timer_remaining = _timer_seconds
	_timer_active = true
	_update_timer_visual()


func _process(delta: float) -> void:
	if not _timer_active or _input_locked or get_tree().paused:
		return
	_timer_remaining -= delta
	timer_arc.value = _timer_remaining
	_update_timer_visual()
	if _timer_remaining <= 0.0:
		_timer_active = false
		_on_timer_timeout()


func _update_timer_visual() -> void:
	var ratio := _timer_remaining / maxf(_timer_seconds, 0.001)
	var color := Color("#2DC653")
	if ratio <= 0.2:
		color = Color("#FF4D4D")
	elif ratio <= 0.5:
		color = Color("#FFD166")
	timer_arc.modulate = color


func _on_timer_timeout() -> void:
	if _input_locked:
		return
	_handle_wrong_answer()


func _on_answer_selected(chosen: int) -> void:
	if _input_locked:
		return
	_lock_input()
	var correct: int = _current_question.correct
	if GameManager.submit_answer(chosen, correct):
		_handle_correct_answer(chosen)
	else:
		_handle_wrong_answer(chosen)


func _handle_correct_answer(chosen: int) -> void:
	for btn in _answer_buttons:
		if btn.value == chosen:
			btn.flash_correct()
	var animal: String = LevelConfigData.get_level(GameManager.current_level).animal
	if mascot and mascot_area.visible:
		mascot.play_state("happy")
	AudioManager.play_sfx("correct")
	AudioManager.play_narration("correct")
	AudioManager.play_animal_sound(animal, "happy")
	await get_tree().create_timer(0.6).timeout
	GameManager.advance_question()
	_unlock_input()
	_load_next_question()


func _handle_wrong_answer(_chosen: int = -1) -> void:
	if _chosen >= 0:
		for btn in _answer_buttons:
			if btn.value == _chosen:
				btn.flash_wrong()
	var animal: String = LevelConfigData.get_level(GameManager.current_level).animal
	if mascot and mascot_area.visible:
		mascot.play_state("sad")
	if GameManager.should_show_hint():
		hint_label.text = tr("hint_text")
		hint_label.visible = true
		if mascot and mascot_area.visible:
			mascot.play_state("hint")
		GameManager.mark_hint_shown()
	AudioManager.play_sfx("wrong")
	AudioManager.play_narration("wrong")
	AudioManager.play_animal_sound(animal, "sad")
	_animate_life_lost()
	await get_tree().create_timer(0.6).timeout
	_unlock_input()
	if GameManager.lives <= 0:
		get_tree().change_scene_to_file("res://scenes/LevelFail.tscn")
	else:
		for btn in _answer_buttons:
			btn.disabled = false
		_start_timer_if_needed()


func _animate_life_lost() -> void:
	AudioManager.play_sfx("life_lost")
	var idx := GameManager.lives
	if idx >= 0 and idx < _heart_nodes.size():
		var heart := _heart_nodes[idx]
		var tween := create_tween()
		tween.tween_property(heart, "scale", Vector2(1.5, 1.5), 0.2)
		tween.tween_property(heart, "scale", Vector2.ZERO, 0.2)
		tween.tween_callback(func():
			heart.texture = load("res://assets/ui/heart_empty.png")
			heart.scale = Vector2.ONE
		)


func _refresh_header() -> void:
	stars_label.text = "⭐ %d" % GameManager.save_data.total_stars
	level_label.text = tr("lbl_level") % GameManager.current_level
	for i in _heart_nodes.size():
		var filled := i < GameManager.lives
		_heart_nodes[i].texture = load(
			"res://assets/ui/heart_full.png" if filled else "res://assets/ui/heart_empty.png"
		)
		_heart_nodes[i].scale = Vector2.ONE


func _update_progress_dots() -> void:
	for i in _dot_nodes.size():
		var tex := load("res://assets/ui/dot_empty.png")
		if i < GameManager.question_index:
			tex = load("res://assets/ui/dot_filled.png")
		_dot_nodes[i].texture = tex


func _lock_input() -> void:
	_input_locked = true
	_timer_active = false


func _unlock_input() -> void:
	_input_locked = false


func _open_pause() -> void:
	if _pause_menu:
		return
	_pause_menu = pause_menu_scene.instantiate()
	add_child(_pause_menu)
	_pause_menu.closed.connect(_on_pause_closed)


func _on_pause_closed() -> void:
	_pause_menu = null
	if _timer_seconds > 0:
		_timer_active = true


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_open_pause()
