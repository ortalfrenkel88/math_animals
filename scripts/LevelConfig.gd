class_name LevelConfig
extends RefCounted

const LEVELS: Dictionary = {
	1: {"ops": ["+"], "max": 5, "time_sec": 0, "visual": "full", "animal": "benny"},
	2: {"ops": ["+"], "max": 10, "time_sec": 0, "visual": "full", "animal": "benny"},
	3: {"ops": ["-"], "max": 10, "time_sec": 0, "visual": "full", "animal": "fifi"},
	4: {"ops": ["+", "-"], "max": 20, "time_sec": 0, "visual": "partial", "animal": "coco"},
	5: {"ops": ["+", "-"], "max": 30, "time_sec": 30, "visual": "partial", "animal": "coco"},
	6: {"ops": ["×"], "max": 50, "time_sec": 30, "visual": "none", "animal": "leo", "mult_max": 5},
	7: {"ops": ["×"], "max": 100, "time_sec": 25, "visual": "none", "animal": "ellie", "mult_max": 10},
	8: {"ops": ["÷"], "max": 50, "time_sec": 25, "visual": "none", "animal": "felix", "div_max": 5},
	9: {"ops": ["÷"], "max": 100, "time_sec": 20, "visual": "none", "animal": "ollie", "div_max": 10},
	10: {"ops": ["+", "-", "×", "÷"], "max": 100, "time_sec": 20, "visual": "none", "animal": "una"},
}

const ANIMAL_DISPLAY_KEYS: Dictionary = {
	"benny": "animal_bunny",
	"fifi": "animal_frog",
	"coco": "animal_cat",
	"leo": "animal_lion",
	"ellie": "animal_elephant",
	"felix": "animal_fox",
	"ollie": "animal_owl",
	"una": "animal_unicorn",
}

const MUSIC_BY_LEVEL: Dictionary = {
	1: "track_meadow",
	2: "track_meadow",
	3: "track_meadow",
	4: "track_adventure",
	5: "track_adventure",
	6: "track_adventure",
	7: "track_adventure",
	8: "track_challenge",
	9: "track_challenge",
	10: "track_challenge",
}

static func get_level(level: int) -> Dictionary:
	return LEVELS.get(level, LEVELS[1])

static func get_music_track(level: int) -> String:
	return MUSIC_BY_LEVEL.get(level, "track_meadow")


static func get_level_background(level: int) -> String:
	var path := "res://assets/backgrounds/bg_level_%d.png" % level
	if ResourceLoader.exists(path):
		return path
	return "res://assets/backgrounds/home_bg.png"


static func get_animal_display_key(animal_id: String) -> String:
	return ANIMAL_DISPLAY_KEYS.get(animal_id, "animal_bunny")
