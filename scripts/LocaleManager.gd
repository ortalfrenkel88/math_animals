extends Node

signal language_changed(lang: String)

const STRINGS_CSV := "res://locales/strings.csv"

var current_language: String = "en"
var is_rtl: bool = false


func _ready() -> void:
	_install_translations_from_csv()
	if GameManager and GameManager.save_data.has("settings"):
		set_language(GameManager.save_data.settings.get("language", "en"), false)


func _install_translations_from_csv() -> void:
	var strings_by_lang := _load_strings_csv()
	for lang in strings_by_lang.keys():
		var translation := Translation.new()
		translation.locale = lang
		for key in strings_by_lang[lang].keys():
			translation.add_message(key, strings_by_lang[lang][key])
		TranslationServer.add_translation(translation)


func _load_strings_csv() -> Dictionary:
	var result := {"en": {}, "he": {}}
	if not FileAccess.file_exists(STRINGS_CSV):
		push_error("LocaleManager: missing %s" % STRINGS_CSV)
		return result
	var file := FileAccess.open(STRINGS_CSV, FileAccess.READ)
	if file == null:
		push_error("LocaleManager: could not read %s" % STRINGS_CSV)
		return result
	var first_line := true
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line.is_empty():
			continue
		if first_line:
			first_line = false
			if line.begins_with("\ufeff"):
				line = line.substr(1)
			continue
		var comma1 := line.find(",")
		if comma1 == -1:
			continue
		var comma2 := line.find(",", comma1 + 1)
		if comma2 == -1:
			continue
		var key := line.substr(0, comma1)
		var en_val := line.substr(comma1 + 1, comma2 - comma1 - 1)
		var he_val := line.substr(comma2 + 1)
		result["en"][key] = en_val
		result["he"][key] = he_val
	file.close()
	return result


func set_language(lang: String, persist: bool = true) -> void:
	current_language = lang
	is_rtl = lang == "he"
	TranslationServer.set_locale(lang)
	if AudioManager:
		AudioManager.set_tts_language(lang)
	if persist and GameManager and GameManager.save_data.has("settings"):
		GameManager.save_data.settings.language = lang
		GameManager.save_game()
	emit_signal("language_changed", lang)


func get_tts_locale() -> String:
	return "he-IL" if current_language == "he" else "en-US"


func apply_rtl_to_control(root: Node) -> void:
	var direction := Control.LAYOUT_DIRECTION_LTR
	if is_rtl:
		direction = Control.LAYOUT_DIRECTION_RTL
	if root is Control:
		(root as Control).layout_direction = direction
	elif root is CanvasLayer:
		for child in root.get_children():
			if child is Control:
				(child as Control).layout_direction = direction
