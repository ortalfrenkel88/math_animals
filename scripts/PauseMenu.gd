extends CanvasLayer

signal closed

const KidUIStyle = preload("res://scripts/KidUI.gd")

@onready var panel: PanelContainer = $Panel
@onready var resume_button: Button = $Panel/VBox/ResumeButton
@onready var quit_button: Button = $Panel/VBox/QuitButton
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var confirm_panel: PanelContainer = $ConfirmPanel
@onready var confirm_label: Label = $ConfirmPanel/VBox/ConfirmLabel
@onready var confirm_quit_button: Button = $ConfirmPanel/VBox/ConfirmQuitButton
@onready var confirm_cancel_button: Button = $ConfirmPanel/VBox/ConfirmCancelButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	LocaleManager.apply_rtl_to_control($Panel)
	LocaleManager.apply_rtl_to_control(confirm_panel)
	LocaleManager.language_changed.connect(_on_language_changed)
	_style_ui()
	_refresh_labels()
	resume_button.pressed.connect(_on_resume)
	quit_button.pressed.connect(_on_quit_pressed)
	confirm_quit_button.pressed.connect(_on_confirm_quit)
	confirm_cancel_button.pressed.connect(_on_confirm_cancel)
	confirm_panel.visible = false


func _style_ui() -> void:
	KidUIStyle.style_panel(panel)
	KidUIStyle.style_screen_title(title_label, 32)
	KidUIStyle.style_menu_primary(resume_button)
	KidUIStyle.style_menu_secondary(quit_button)
	KidUIStyle.style_panel(confirm_panel, KidUIStyle.CREAM, KidUIStyle.BTN_PINK)
	KidUIStyle.style_body_message(confirm_label, 22)
	KidUIStyle.style_menu_secondary(confirm_quit_button)
	KidUIStyle.style_menu_primary(confirm_cancel_button)
	resume_button.custom_minimum_size = Vector2(0, 88)
	quit_button.custom_minimum_size = Vector2(0, 88)
	confirm_quit_button.custom_minimum_size = Vector2(0, 72)
	confirm_cancel_button.custom_minimum_size = Vector2(0, 72)


func _on_language_changed(_lang: String) -> void:
	LocaleManager.apply_rtl_to_control($Panel)
	LocaleManager.apply_rtl_to_control(confirm_panel)
	_refresh_labels()


func _refresh_labels() -> void:
	title_label.text = tr("lbl_pause")
	resume_button.text = tr("btn_resume")
	quit_button.text = tr("btn_quit_level")
	confirm_label.text = tr("back_confirm")
	confirm_quit_button.text = tr("btn_quit_level")
	confirm_cancel_button.text = tr("btn_resume")


func _on_resume() -> void:
	get_tree().paused = false
	emit_signal("closed")
	queue_free()


func _on_quit_pressed() -> void:
	confirm_panel.visible = true


func _on_confirm_quit() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")


func _on_confirm_cancel() -> void:
	confirm_panel.visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if confirm_panel.visible:
			_on_confirm_cancel()
		else:
			_on_resume()
