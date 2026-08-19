class_name KidUI
extends RefCounted

const PURPLE := Color("#5B2C83")
const WHITE := Color("#FFFFFF")
const SHADOW := Color("#2D1B4E")
const CREAM := Color("#FFF8E7")
const SKY := Color("#87CEEB")

const BTN_YELLOW := Color("#FFD166")
const BTN_TEAL := Color("#06D6A0")
const BTN_BLUE := Color("#118AB2")
const BTN_PINK := Color("#EF476F")

const ANSWER_COLORS: Array[Color] = [BTN_YELLOW, BTN_TEAL, BTN_BLUE, BTN_PINK]


static func _game_fonts() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("/root/GameFonts")


static func _apply_title_font(control: Control) -> void:
	var fonts := _game_fonts()
	if fonts:
		fonts.apply_title_font(control)


static func _apply_body_font(control: Control) -> void:
	var fonts := _game_fonts()
	if fonts:
		fonts.apply_body_font(control)


static func style_title(label: Label, size: int = 56) -> void:
	_apply_title_font(label)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", WHITE)
	label.add_theme_color_override("font_outline_color", SHADOW)
	label.add_theme_constant_override("outline_size", 10)
	label.add_theme_color_override("font_shadow_color", Color(SHADOW, 0.45))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 4)


static func style_subtitle(label: Label) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", CREAM)
	label.add_theme_color_override("font_outline_color", SHADOW)
	label.add_theme_constant_override("outline_size", 4)


static func style_game_question(label: Label) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", PURPLE)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 8)


static func style_game_hint(label: Label) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", BTN_PINK)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 6)


static func style_header_label(label: Label, size: int = 26) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", PURPLE)
	label.add_theme_color_override("font_outline_color", Color("#E8F4FD"))
	label.add_theme_constant_override("outline_size", 3)


static func style_operator(label: Label) -> void:
	_apply_title_font(label)
	label.add_theme_font_size_override("font_size", 72)
	label.add_theme_color_override("font_color", BTN_PINK)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 8)


static func style_big_digit(label: Label) -> void:
	_apply_title_font(label)
	label.add_theme_font_size_override("font_size", 72)
	label.add_theme_color_override("font_color", BTN_BLUE)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 6)


static func style_tutorial_bubble(label: Label) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_color_override("font_color", PURPLE)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 4)


static func style_panel(panel: PanelContainer, bg: Color = WHITE, border: Color = BTN_BLUE) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(3)
	box.set_corner_radius_all(24)
	box.shadow_color = Color(SHADOW, 0.18)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", box)


static func style_cream_panel(panel: PanelContainer) -> void:
	style_panel(panel, CREAM, BTN_PINK)


static func style_screen_title(label: Label, size: int = 36) -> void:
	_apply_title_font(label)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", PURPLE)
	label.add_theme_color_override("font_outline_color", WHITE)
	label.add_theme_constant_override("outline_size", 6)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


static func style_body_message(label: Label, size: int = 24) -> void:
	_apply_body_font(label)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", PURPLE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


static func style_stars_display(label: Label) -> void:
	_apply_title_font(label)
	label.add_theme_font_size_override("font_size", 48)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


static func style_menu_primary(btn: Button) -> void:
	style_play_button(btn)
	btn.custom_minimum_size = Vector2(0, 88)


static func style_menu_secondary(btn: Button) -> void:
	style_secondary_button(btn)
	btn.custom_minimum_size = Vector2(0, 88)


static func style_check_option(check: CheckButton) -> void:
	_apply_body_font(check)
	check.add_theme_font_size_override("font_size", 26)
	check.add_theme_color_override("font_color", PURPLE)


static func style_level_node(btn: Button) -> void:
	_apply_button(btn, WHITE, PURPLE, 22)
	btn.custom_minimum_size = Vector2(120, 100)


static func style_answer_button(btn: Button, bg: Color, number: int) -> void:
	btn.text = str(number)
	btn.custom_minimum_size = Vector2(140, 96)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_apply_button(btn, bg, PURPLE, 44)
	btn.add_theme_color_override("font_disabled_color", Color(PURPLE, 0.55))


static func style_play_button(btn: Button) -> void:
	_apply_button(btn, BTN_YELLOW, PURPLE, 40)


static func style_secondary_button(btn: Button) -> void:
	_apply_button(btn, BTN_TEAL, WHITE, 28)


static func style_lang_button(btn: Button) -> void:
	_apply_button(btn, BTN_PINK, WHITE, 28)
	btn.custom_minimum_size = Vector2(88, 88)


static func style_icon_button(btn: Button, bg: Color = BTN_BLUE) -> void:
	_apply_button(btn, bg, WHITE, 28)
	btn.custom_minimum_size = Vector2(72, 72)


static func style_skip_button(btn: Button) -> void:
	_apply_button(btn, BTN_PINK, WHITE, 24)
	btn.custom_minimum_size = Vector2(100, 52)


static func _apply_button(btn: Button, bg: Color, text_color: Color, font_size: int) -> void:
	_apply_body_font(btn)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_disabled_color", Color(text_color, 0.55))
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = Color(PURPLE, 0.35)
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(22)
	normal.shadow_color = Color(SHADOW, 0.35)
	normal.shadow_size = 6
	normal.shadow_offset = Vector2(0, 4)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate()
	hover.bg_color = bg.lightened(0.1)
	var pressed := normal.duplicate()
	pressed.bg_color = bg.darkened(0.06)
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", normal)
