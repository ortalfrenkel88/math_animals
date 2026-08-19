extends Node

## Loads PRD fonts and applies them to the project theme with Hebrew fallbacks.

const PATHS := {
	"title": "res://assets/fonts/FredokaOne-Regular.ttf",
	"body": "res://assets/fonts/Nunito-Bold.ttf",
	"hebrew": "res://assets/fonts/SecularOne-Regular.ttf",
	"hebrew_fallback": "res://assets/fonts/VarelaRound-Regular.ttf",
}

var title_font: FontFile
var body_font: FontFile


func _ready() -> void:
	_load_fonts()
	call_deferred("_apply_theme")


func _load_fonts() -> void:
	var varela := _duplicate_font(PATHS.hebrew_fallback)
	var secular := _duplicate_font(PATHS.hebrew)
	secular.fallbacks = [varela]

	body_font = _duplicate_font(PATHS.body)
	body_font.fallbacks = [secular]

	title_font = _duplicate_font(PATHS.title)
	title_font.fallbacks = [secular]


func _duplicate_font(path: String) -> FontFile:
	if not ResourceLoader.exists(path):
		push_warning("GameFonts: missing %s" % path)
		return FontFile.new()
	var loaded = load(path)
	if loaded is FontFile:
		return (loaded as FontFile).duplicate()
	var font := FontFile.new()
	font.load_dynamic_font(path)
	return font


func _apply_theme() -> void:
	var base := load("res://assets/ui/theme.tres") as Theme
	if base == null:
		base = Theme.new()
	base.default_font = body_font
	base.default_font_size = 26
	base.set_font("font", "Button", body_font)
	base.set_font("font", "Label", body_font)
	base.set_font_size("font_size", "Button", 28)
	get_tree().root.theme = base
	Engine.set_meta("_game_fonts_ready", true)


func apply_title_font(control: Control) -> void:
	if title_font:
		control.add_theme_font_override("font", title_font)


func apply_body_font(control: Control) -> void:
	if body_font:
		control.add_theme_font_override("font", body_font)
