extends Node

var tts_available: bool = false
var tts_voice_id: String = ""

var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _narration_player: AudioStreamPlayer

const NARRATION_TTS: Dictionary = {
	"correct": {"en": "Correct! Great job!", "he": "נכון! כל הכבוד!"},
	"wrong": {"en": "Oops! Try again!", "he": "אופס! נסה שוב!"},
	"level_complete": {"en": "Amazing! Level complete!", "he": "מדהים! סיימת את השלב!"},
	"level_fail": {"en": "Let's try again!", "he": "בוא ננסה שוב!"},
	"grow_up": {"en": "You're so smart!", "he": "כל הכבוד!"},
}


func _ready() -> void:
	var voices := DisplayServer.tts_get_voices()
	tts_available = voices.size() > 0
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	add_child(_music_player)
	_narration_player = AudioStreamPlayer.new()
	add_child(_narration_player)
	set_tts_language(LocaleManager.current_language)


func set_tts_language(lang: String) -> void:
	var locale := "he-IL" if lang == "he" else "en-US"
	tts_voice_id = ""
	for v in DisplayServer.tts_get_voices():
		if String(v.get("language", "")).begins_with(locale.left(2)):
			tts_voice_id = String(v.get("id", ""))
			return


func speak(text: String) -> void:
	if not tts_available:
		return
	if not GameManager.save_data.settings.get("sound_enabled", true):
		return
	DisplayServer.tts_speak(text, tts_voice_id, 90, 1.0, 1.0)


func play_sfx(key: String) -> void:
	if not GameManager.save_data.settings.get("sound_enabled", true):
		return
	var path := "res://assets/audio/sfx/%s.wav" % key
	_play_stream(path, 0.0)


func play_narration(key: String) -> void:
	if not GameManager.save_data.settings.get("sound_enabled", true):
		return
	var lang: String = LocaleManager.current_language
	var path := "res://assets/audio/narration/%s/%s.wav" % [lang, key]
	if ResourceLoader.exists(path):
		_play_on_player(_narration_player, load(path))
	else:
		var text: String = NARRATION_TTS.get(key, {}).get(lang, "")
		if text != "":
			speak(text)


func play_music(track_name: String) -> void:
	if not GameManager.save_data.settings.get("music_enabled", true):
		return
	var path := "res://assets/audio/music/%s.wav" % track_name
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/music/%s.ogg" % track_name
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	_music_player.stream = stream
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_music_player.play()


func stop_music() -> void:
	_music_player.stop()


func play_animal_sound(animal: String, state: String) -> void:
	play_sfx("animal_%s_%s" % [animal, state])


func _play_stream(path: String, _pitch: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = load(path)
	player.finished.connect(player.queue_free)
	player.play()
	_sfx_players.append(player)


func _play_on_player(player: AudioStreamPlayer, stream: AudioStream) -> void:
	player.stream = stream
	player.play()
