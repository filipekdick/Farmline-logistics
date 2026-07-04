extends Node
## Placeholder SFX generated procedurally (no audio assets needed):
## short sine tones with an exponential decay envelope, built once at
## startup as AudioStreamWAV and triggered by EventBus signals.

const MIX_RATE := 22050

var _players: Dictionary = {}  # name (String) -> AudioStreamPlayer


func _ready() -> void:
	_add_sound("click", _make_tone(1100.0, 0.06, 60.0, 0.4))
	_add_sound("chime", _make_tone(880.0, 0.3, 12.0, 0.35))
	_add_sound("money", _make_tone(1400.0, 0.15, 25.0, 0.35))
	_add_sound("reject", _make_tone(200.0, 0.18, 18.0, 0.4))
	EventBus.roads_changed.connect(func() -> void: _play("click"))
	EventBus.building_placed.connect(func(_b: BuildingData) -> void: _play("click"))
	EventBus.field_created.connect(func(_f: FieldData) -> void: _play("click"))
	EventBus.job_completed.connect(func(_j: TransportJob) -> void: _play("chime"))
	EventBus.item_sold.connect(func(_i: StringName, _a: int) -> void: _play("money"))
	EventBus.build_rejected.connect(func(_r: String) -> void: _play("reject"))


func _play(name: String) -> void:
	var player: AudioStreamPlayer = _players.get(name)
	if player != null:
		player.play()


func _add_sound(name: String, stream: AudioStreamWAV) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	_players[name] = player


func _make_tone(frequency: float, duration: float, decay: float,
		volume: float) -> AudioStreamWAV:
	var sample_count := int(duration * MIX_RATE)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for i in sample_count:
		var t := float(i) / MIX_RATE
		var envelope := exp(-decay * t)
		var sample := sin(TAU * frequency * t) * envelope * volume
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.data = bytes
	return wav
