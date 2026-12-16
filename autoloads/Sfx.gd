extends Node

# Synthesized sound effects: no audio assets needed.

const RATE := 22050

var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var next_player: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		players.append(p)
	_build()

var muted: bool = false

func toggle_mute() -> bool:
	muted = not muted
	if muted:
		for p in players:
			p.stop()
	return muted

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M or event.physical_keycode == KEY_M:
			toggle_mute()
			get_viewport().set_input_as_handled()

func _build() -> void:
	streams["hit"] = _make(0.10, "hit", 140.0)
	streams["crit"] = _make(0.16, "crit", 880.0)
	streams["cast"] = _make(0.16, "cast", 420.0)
	streams["drain"] = _make(0.28, "drain", 300.0)
	streams["raise"] = _make(0.24, "raise", 90.0)
	streams["hurt"] = _make(0.18, "hurt", 110.0)
	streams["death"] = _make(0.22, "death", 70.0)
	streams["pickup"] = _make(0.10, "pickup", 660.0)
	streams["boss"] = _make(0.45, "boss", 55.0)
	streams["door"] = _make(0.25, "door", 70.0)
	streams["ui"] = _make(0.07, "ui", 520.0)

func _make(duration: float, kind: String, freq: float) -> AudioStreamWAV:
	var n := int(duration * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(n):
		var t := float(i) / RATE
		var env := exp(-t / (duration * 0.38))
		var v := 0.0
		if kind == "hit":
			v = rng.randf_range(-1.0, 1.0) * 0.45 * exp(-t / 0.025) + sin(t * TAU * freq) * 0.4 * env
		elif kind == "crit":
			v = (sin(t * TAU * 880.0) + sin(t * TAU * 1320.0) * 0.6) * 0.35 * env
		elif kind == "cast":
			v = sin(t * TAU * freq * (1.0 + 2.2 * t / duration)) * 0.45 * env
		elif kind == "drain":
			v = sin(t * TAU * freq * (1.0 - 0.65 * t / duration)) * 0.5 * env
		elif kind == "raise":
			var click := 1.0 if int(t * 55.0) % 2 == 0 else 0.0
			v = rng.randf_range(-1.0, 1.0) * 0.35 * click * env + sin(t * TAU * freq) * 0.25 * env
		elif kind == "hurt":
			v = sin(t * TAU * 110.0) * 0.5 * env + rng.randf_range(-1.0, 1.0) * 0.25 * exp(-t / 0.03)
		elif kind == "death":
			v = sin(t * TAU * freq * (1.0 + 0.6 * t / duration)) * 0.5 * env + rng.randf_range(-1.0, 1.0) * 0.2 * exp(-t / 0.04)
		elif kind == "pickup":
			v = sin(t * TAU * (freq + 420.0 * t / duration)) * 0.35 * env
		elif kind == "boss":
			v = sin(t * TAU * 55.0) * 0.55 * env + sin(t * TAU * 82.0) * 0.25 * env
		elif kind == "door":
			v = rng.randf_range(-1.0, 1.0) * 0.35 * exp(-t / 0.05) + sin(t * TAU * freq) * 0.35 * env
		elif kind == "ui":
			v = sin(t * TAU * freq) * 0.25 * exp(-t / 0.015)
		var s := int(clampf(v, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, s)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav

func play(sound: String, pitch: float = 1.0, volume: float = 0.0) -> void:
	if muted:
		return
	if not streams.has(sound):
		return
	if players.is_empty():
		return
	var p := players[next_player]
	next_player = (next_player + 1) % players.size()
	p.stream = streams[sound]
	p.pitch_scale = pitch
	p.volume_db = -8.0 + volume
	p.play()
