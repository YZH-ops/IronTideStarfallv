extends Node
## 轻量音效管理器：音频文件位于 res://assets/audio/。

const SOUND_NAMES := ["click", "select", "move", "slash", "shot", "magic", "hit", "build", "capture", "turn", "victory", "defeat", "spawn"]
const VOICE_NAMES := [
	"construction_started", "construction_complete", "unit_ready", "extractor_online",
	"radar_complete", "fire_mission", "move_out", "engaging", "acknowledged",
	"field_promotion", "promotion_ace", "unit_lost", "structure_lost", "victory", "defeat",
	# 各兵种的独立干员声线（男/女混编）
	"scout_move", "scout_attack",
	"engineer_move", "engineer_attack", "engineer_support", "engineer_build",
	"mgunner_move", "mgunner_attack",
	"grenadier_move", "grenadier_attack",
	"sniper_move", "sniper_attack",
	"tank_move", "tank_attack",
	"hound_move", "hound_attack",
	"medic_move", "medic_attack", "medic_support",
	"scout_select", "engineer_select", "mgunner_select", "grenadier_select",
	"sniper_select", "tank_select", "hound_select", "medic_select"
]
const POOL_SIZE := 8

var enabled := true
var streams: Dictionary = {}
var voice_streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var voice_player: AudioStreamPlayer
var next_player := 0
var _last_voice := ""
var _last_voice_msec := 0

func _ready() -> void:
	for n in SOUND_NAMES:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			var s = load(path)
			if s != null:
				streams[n] = s
	for n in VOICE_NAMES:
		for ext in ["wav", "mp3", "ogg"]:
			var vpath := "res://assets/audio/voice_%s.%s" % [n, ext]
			if ResourceLoader.exists(vpath):
				var vs = load(vpath)
				if vs != null:
					voice_streams[n] = vs
					break
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		players.append(p)
	voice_player = AudioStreamPlayer.new()
	voice_player.bus = "Master"
	add_child(voice_player)

func play(sound_name: String, volume_db: float = -6.0, pitch: float = 1.0) -> void:
	if not enabled or not streams.has(sound_name) or players.is_empty():
		return
	var p := players[next_player]
	next_player = (next_player + 1) % players.size()
	p.stream = streams[sound_name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()

func play_voice(voice_name: String, volume_db: float = -6.0) -> void:
	if not enabled or voice_player == null or not voice_streams.has(voice_name):
		return
	# 同一句语音在很短时间内重复触发时不再叠加打断。
	var now := Time.get_ticks_msec()
	if voice_name == _last_voice and now - _last_voice_msec < 900:
		return
	_last_voice = voice_name
	_last_voice_msec = now
	voice_player.stream = voice_streams[voice_name]
	voice_player.volume_db = volume_db
	voice_player.pitch_scale = 1.0
	voice_player.play()

func voice_available(voice_name: String) -> bool:
	return voice_streams.has(voice_name)
