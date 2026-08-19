class_name QuestionGenerator
extends RefCounted

const LevelConfigData = preload("res://scripts/LevelConfig.gd")

const QUESTION_KEYS: Dictionary = {
	"+": "q_addition",
	"-": "q_subtraction",
	"×": "q_multiplication",
	"÷": "q_division",
}

var rng := RandomNumberGenerator.new()
var _session_keys: Array[String] = []


func reset_session() -> void:
	_session_keys.clear()


func generate(level: int) -> Dictionary:
	var config = LevelConfigData.get_level(level)
	for attempt in range(20):
		var question := _build_question(level, config)
		var key := _question_signature(question)
		if key not in _session_keys:
			_session_keys.append(key)
			return question
	return _build_question(level, config)


func _question_signature(q: Dictionary) -> String:
	return "%s_%d_%d_%d" % [q.op, q.a, q.b, q.correct]


func _build_question(level: int, config: Dictionary) -> Dictionary:
	var op: String = config.ops[rng.randi_range(0, config.ops.size() - 1)]
	var a := 0
	var b := 0
	var correct := 0

	match level:
		1:
			a = rng.randi_range(1, 4)
			b = rng.randi_range(1, 4)
			while a + b > 5:
				a = rng.randi_range(1, 4)
				b = rng.randi_range(1, 4)
			correct = a + b
		2:
			a = rng.randi_range(1, 9)
			b = rng.randi_range(1, 9)
			while a + b > 10:
				a = rng.randi_range(1, 9)
				b = rng.randi_range(1, 9)
			correct = a + b
		3:
			a = rng.randi_range(2, 10)
			b = rng.randi_range(1, a - 1)
			correct = a - b
		4, 5:
			op = config.ops[rng.randi_range(0, config.ops.size() - 1)]
			if op == "+":
				a = rng.randi_range(0, config.max)
				b = rng.randi_range(0, config.max)
				while a + b > config.max:
					a = rng.randi_range(0, config.max)
					b = rng.randi_range(0, config.max)
				correct = a + b
			else:
				a = rng.randi_range(0, config.max)
				b = rng.randi_range(0, a)
				correct = a - b
		6, 7:
			var mult_max: int = config.get("mult_max", 10)
			a = rng.randi_range(1, 10)
			b = rng.randi_range(1, mult_max)
			while a * b > config.max:
				a = rng.randi_range(1, 10)
				b = rng.randi_range(1, mult_max)
			correct = a * b
		8, 9:
			var div_max: int = config.get("div_max", 10)
			b = rng.randi_range(1, div_max)
			var c := rng.randi_range(1, 10)
			a = b * c
			while a > config.max:
				b = rng.randi_range(1, div_max)
				c = rng.randi_range(1, 10)
				a = b * c
			correct = c
		10:
			op = config.ops[rng.randi_range(0, config.ops.size() - 1)]
			match op:
				"+":
					a = rng.randi_range(0, 10)
					b = rng.randi_range(0, 10)
					while a + b > 10:
						a = rng.randi_range(0, 10)
						b = rng.randi_range(0, 10)
					correct = a + b
				"-":
					a = rng.randi_range(0, 30)
					b = rng.randi_range(0, a)
					correct = a - b
				"×":
					a = rng.randi_range(1, 10)
					b = rng.randi_range(1, 10)
					while a * b > 100:
						a = rng.randi_range(1, 10)
						b = rng.randi_range(1, 10)
					correct = a * b
				"÷":
					b = rng.randi_range(1, 10)
					var quotient := rng.randi_range(1, 10)
					a = b * quotient
					while a > 100:
						b = rng.randi_range(1, 10)
						quotient = rng.randi_range(1, 10)
						a = b * quotient
					correct = quotient

	var visual_mode := _resolve_visual_mode(level, config, a)
	var choices := _generate_distractors(correct)

	return {
		"a": a,
		"b": b,
		"op": op,
		"correct": correct,
		"choices": choices,
		"question_key": QUESTION_KEYS[op],
		"visual_mode": visual_mode,
		"sprite_animal": config.animal,
	}


func _resolve_visual_mode(level: int, config: Dictionary, a: int) -> String:
	if level <= 3:
		return "full"
	if level <= 5:
		return "partial" if a <= 10 else "none"
	return "none"


func _generate_distractors(correct: int) -> Array:
	var result: Array = []
	var attempts := 0
	while result.size() < 3 and attempts < 50:
		var d := correct + rng.randi_range(-5, 5)
		d = clampi(d, 0, 110)
		if d != correct and d not in result:
			result.append(d)
		attempts += 1
	var fallback := correct + 1
	while result.size() < 3:
		if fallback != correct and fallback not in result:
			result.append(fallback)
		fallback += 1
	result.append(correct)
	result.shuffle()
	return result
