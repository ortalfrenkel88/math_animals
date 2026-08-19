extends Node

signal session_updated
signal level_completed(stars: int)
signal level_failed
signal save_error_toast

const QuestionGeneratorScript = preload("res://scripts/QuestionGenerator.gd")

var current_level: int = 1
var score: int = 0
var question_index: int = 0
var lives: int = 3
var save_data: Dictionary = {}

var question_generator = QuestionGeneratorScript.new()
var _wrong_attempts_on_question: int = 0
var _slot_results: Array[bool] = []
var _hint_shown: bool = false

const SAVE_PATH := "user://save_data.json"
const QUESTIONS_PER_LEVEL := 10


func _ready() -> void:
	load_game()


func get_default_save() -> Dictionary:
	var levels := {}
	for i in range(1, 11):
		levels[str(i)] = {"unlocked": i == 1, "stars": 0, "best_score": 0}
	return {
		"version": 2,
		"first_launch": true,
		"player_name": "",
		"levels": levels,
		"total_stars": 0,
		"settings": {
			"sound_enabled": true,
			"music_enabled": true,
			"timer_enabled": true,
			"language": "en",
		},
	}


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_data = get_default_save()
		save_game()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		save_data = get_default_save()
		save_game()
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		save_data = get_default_save()
		save_game()
		emit_signal("save_error_toast")
		return
	save_data = _migrate_save(parsed)
	if save_data.settings.language != TranslationServer.get_locale():
		LocaleManager.set_language(save_data.settings.language, false)


func _migrate_save(data: Dictionary) -> Dictionary:
	var migrated := get_default_save()
	for key in migrated.keys():
		if data.has(key):
			migrated[key] = data[key]
	if not migrated.has("settings"):
		migrated.settings = get_default_save()["settings"]
	for i in range(1, 11):
		var key := str(i)
		if not migrated.levels.has(key):
			migrated.levels[key] = {"unlocked": i == 1, "stars": 0, "best_score": 0}
	migrated.version = 2
	return migrated


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		emit_signal("save_error_toast")
		return
	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()


func start_level(level: int) -> void:
	current_level = level
	reset_session()


func reset_session() -> void:
	score = 0
	question_index = 0
	lives = 3
	_wrong_attempts_on_question = 0
	_hint_shown = false
	_slot_results.clear()
	for _i in QUESTIONS_PER_LEVEL:
		_slot_results.append(false)
	question_generator.reset_session()
	emit_signal("session_updated")


func submit_answer(chosen: int, correct: int) -> bool:
	if chosen == correct:
		if not _slot_results[question_index]:
			_slot_results[question_index] = true
			score += 1
		_wrong_attempts_on_question = 0
		_hint_shown = false
		emit_signal("session_updated")
		return true

	lives -= 1
	_wrong_attempts_on_question += 1
	emit_signal("session_updated")
	if lives <= 0:
		fail_level()
	return false


func should_show_hint() -> bool:
	return _wrong_attempts_on_question >= 2 and not _hint_shown


func mark_hint_shown() -> void:
	_hint_shown = true


func advance_question() -> bool:
	question_index += 1
	_wrong_attempts_on_question = 0
	_hint_shown = false
	emit_signal("session_updated")
	return question_index >= QUESTIONS_PER_LEVEL


func is_level_complete() -> bool:
	return question_index >= QUESTIONS_PER_LEVEL


func calculate_stars() -> int:
	if score >= 9:
		return 3
	if score >= 7:
		return 2
	if score >= 4:
		return 1
	return 0


func complete_level() -> int:
	var stars := calculate_stars()
	var key := str(current_level)
	var level_data: Dictionary = save_data.levels[key]
	level_data.best_score = maxi(level_data.best_score, score)
	if stars > level_data.stars:
		level_data.stars = stars
	save_data.levels[key] = level_data
	if stars >= 1 and current_level < 10:
		var next_key := str(current_level + 1)
		save_data.levels[next_key].unlocked = true
	_recalculate_total_stars()
	save_game()
	emit_signal("level_completed", stars)
	return stars


func fail_level() -> void:
	emit_signal("level_failed")


func _recalculate_total_stars() -> void:
	var total := 0
	for i in range(1, 11):
		total += int(save_data.levels[str(i)].stars)
	save_data.total_stars = total


func get_level_data(level: int) -> Dictionary:
	return save_data.levels[str(level)]


func is_level_unlocked(level: int) -> bool:
	return bool(get_level_data(level).unlocked)


func mark_tutorial_complete() -> void:
	save_data.first_launch = false
	save_game()


func should_show_tutorial() -> bool:
	return current_level == 1 and bool(save_data.first_launch)
