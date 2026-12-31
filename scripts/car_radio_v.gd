extends RefCounted
## In-Car Radio & Music Player (OFF, DESHI FM, BIDESHI FM, HINDI FM, MY PHONE MUSIC).
## Zero-code drop-in support for user's authorized audio files under:
##   res://assets/audio/radio/deshi/
##   res://assets/audio/radio/bideshi/
##   res://assets/audio/radio/hindi/
## Plus custom user songs picked via device_media_v.gd.
## Uses original non-copyrighted fallback hum/chime if no user audio files are present yet.

const CHANNELS := ["OFF", "DESHI FM", "BIDESHI FM", "HINDI FM", "MY PHONE MUSIC"]
const CHANNEL_DIRS := {
	"DESHI FM": "res://assets/audio/radio/deshi/",
	"BIDESHI FM": "res://assets/audio/radio/bideshi/",
	"HINDI FM": "res://assets/audio/radio/hindi/",
}
const DEFAULT_TRACKS := {
	"DESHI FM": ["Dhaka Breeze (Drop-in Slot)", "Mirpur Midnight (Drop-in Slot)", "Padma Groove (Drop-in Slot)"],
	"BIDESHI FM": ["City Lights Pop (Drop-in Slot)", "Night Drive EDM (Drop-in Slot)", "Skyline Lo-Fi (Drop-in Slot)"],
	"HINDI FM": ["Monsoon Beat (Drop-in Slot)", "Highway Rhythm (Drop-in Slot)", "Desi Vibe FM (Drop-in Slot)"],
}

var enabled := true
var channel_idx := 1 # Starts on DESHI FM when entering car
var track_idx := 0
var is_playing := false
var was_in_vehicle := false
var player: AudioStreamPlayer = null
var device_media = null
var world = null
var _dir_cache: Dictionary = {}
var _synth_cache: Dictionary = {}

func clear_cache() -> void:
	_dir_cache.clear()
	_synth_cache.clear()

func bind(w, dm = null) -> void:
	world = w
	device_media = dm
	if player == null and w is Node:
		player = AudioStreamPlayer.new()
		player.name = "CarRadioPlayer"
		player.volume_db = -8.0
		w.add_child(player)

func _build_channel_stream(ch: String, idx: int) -> AudioStreamWAV:
	var key := "%s_%d" % [ch, idx % 3]
	if _synth_cache.has(key):
		return _synth_cache[key]
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	var rate := 11025
	w.mix_rate = rate
	var seconds := 4.0
	var n := int(seconds * rate)
	var arr := PackedByteArray()
	arr.resize(n * 2)
	var shift := float((idx % 3) * 2)
	var transpose := pow(2.0, shift / 12.0)
	# Distinct musical scales & grooves per station
	var melody: Array = [261.63, 293.66, 329.63, 392.00, 440.00, 392.00, 329.63, 293.66]
	var bass: Array = [130.81, 130.81, 110.00, 110.00, 87.31, 87.31, 98.00, 98.00]
	var tempo := 4.0
	if ch == "BIDESHI FM":
		melody = [329.63, 392.00, 493.88, 523.25, 493.88, 392.00, 440.00, 329.63]
		bass = [82.41, 82.41, 98.00, 98.00, 110.00, 110.00, 98.00, 82.41]
		tempo = 8.0
	elif ch == "HINDI FM":
		melody = [293.66, 329.63, 369.99, 440.00, 493.88, 440.00, 369.99, 329.63]
		bass = [146.83, 146.83, 110.00, 110.00, 123.47, 123.47, 110.00, 146.83]
		tempo = 6.0
	for i in n:
		var t := float(i) / float(rate)
		var beat := fmod(t * tempo, 1.0)
		var step := int(t * 2.0) % melody.size()
		var mf := float(melody[step]) * transpose
		var bf := float(bass[step]) * transpose
		var note_env := sin(PI * clampf(fmod(t * 2.0, 1.0), 0.0, 1.0)) * exp(-1.6 * fmod(t * 2.0, 1.0))
		var kick := sin(TAU * (120.0 - 80.0 * beat) * t) * exp(-16.0 * beat) * 0.42
		var lead := (sin(TAU * mf * t) * 0.42 + sin(TAU * mf * 2.0 * t) * 0.14) * note_env
		var pad := (sin(TAU * bf * t) * 0.30 + sin(TAU * bf * 1.5 * t) * 0.16) * 0.55
		var groove := 0.0
		if ch == "DESHI FM":
			# Warm tabla-like accent + bansuri vibrato
			var vib := 1.0 + 0.012 * sin(TAU * 5.5 * t)
			lead = (sin(TAU * mf * vib * t) * 0.46 + sin(TAU * mf * 2.0 * t) * 0.10) * note_env
			groove = sin(TAU * 220.0 * t) * exp(-22.0 * fmod(t * 4.0, 1.0)) * 0.25
		elif ch == "BIDESHI FM":
			# Punchy synth-pop / EDM arp shimmer
			var arp := sin(TAU * mf * (1.5 if fmod(t * 8.0, 1.0) < 0.5 else 2.0) * t) * 0.16
			groove = arp * exp(-6.0 * beat)
		else:
			# Melodic monsoon Bollywood rhythm
			groove = sin(TAU * 185.0 * t) * exp(-18.0 * fmod(t * 3.0, 1.0)) * 0.24
		var s := clampf((lead + pad + kick + groove) * 0.72, -1.0, 1.0)
		arr.encode_s16(i * 2, int(s * 28000.0))
	w.data = arr
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	_synth_cache[key] = w
	return w

func current_channel() -> String:
	return CHANNELS[clampi(channel_idx, 0, CHANNELS.size() - 1)]

func toggle_power() -> bool:
	enabled = not enabled
	if not enabled:
		stop()
		if world != null and world.has_method("toast"): world.toast("📻 Radio OFF")
	else:
		if channel_idx == 0: channel_idx = 1
		play_current()
	return enabled

func next_channel() -> String:
	channel_idx = (channel_idx + 1) % CHANNELS.size()
	track_idx = 0
	if channel_idx == 0:
		stop()
		if world != null and world.has_method("toast"): world.toast("📻 Radio OFF")
	else:
		enabled = true
		play_current()
	return current_channel()

func next_track() -> String:
	var tracks := _tracks_for_channel(current_channel())
	if tracks.is_empty(): return ""
	track_idx = (track_idx + 1) % tracks.size()
	play_current()
	return str(tracks[track_idx])

func prev_track() -> String:
	var tracks := _tracks_for_channel(current_channel())
	if tracks.is_empty(): return ""
	track_idx = posmod(track_idx - 1, tracks.size())
	play_current()
	return str(tracks[track_idx])

func _tracks_for_channel(ch: String) -> Array:
	if ch == "MY PHONE MUSIC" and device_media != null:
		var custom: Array = device_media.custom_songs()
		if not custom.is_empty(): return custom
		return ["Phone Chill Mix (Pick songs in Phone)"]
	if CHANNEL_DIRS.has(ch):
		if _dir_cache.has(ch):
			var cached: Array = _dir_cache[ch]
			if not cached.is_empty(): return cached
		else:
			var folder := str(CHANNEL_DIRS[ch])
			var found: Array = []
			if DirAccess.dir_exists_absolute(folder):
				for f in DirAccess.get_files_at(folder):
					var lf := f.to_lower()
					if lf.ends_with(".ogg") or lf.ends_with(".mp3") or lf.ends_with(".wav"):
						found.append(folder + f)
			_dir_cache[ch] = found
			if not found.is_empty(): return found
	return DEFAULT_TRACKS.get(ch, ["Radio Silence"])

func current_track_name() -> String:
	var ch := current_channel()
	if ch == "OFF": return "Off"
	var list := _tracks_for_channel(ch)
	if list.is_empty(): return "No track"
	return str(list[track_idx % list.size()]).get_file().replace(" (Drop-in Slot)", "")

func play_current() -> void:
	var ch := current_channel()
	if not enabled or ch == "OFF":
		stop(); return
	var list := _tracks_for_channel(ch)
	if list.is_empty(): return
	var path_or_name := str(list[track_idx % list.size()])
	is_playing = true
	if player != null and is_instance_valid(player):
		var loaded_stream: AudioStream = null
		if path_or_name.ends_with(".ogg") or path_or_name.ends_with(".mp3") or path_or_name.ends_with(".wav"):
			if ResourceLoader.exists(path_or_name):
				var st = load(path_or_name)
				if st is AudioStream:
					loaded_stream = st
		if loaded_stream == null:
			loaded_stream = _build_channel_stream(ch, track_idx)
		player.stream = loaded_stream
		if DisplayServer.get_name() != "headless":
			player.play()
	if world != null and world.has_method("toast"):
		world.toast("📻 %s • %s" % [ch, current_track_name()])

func stop() -> void:
	is_playing = false
	if player != null and is_instance_valid(player):
		if player.is_playing():
			player.stop()

func cleanup() -> void:
	stop()
	if player != null and is_instance_valid(player):
		player.stream = null
	_synth_cache.clear()
	_dir_cache.clear()

func tick_vehicle(in_vehicle: bool) -> void:
	if in_vehicle and not was_in_vehicle:
		was_in_vehicle = true
		if enabled and channel_idx > 0: play_current()
	elif not in_vehicle and was_in_vehicle:
		was_in_vehicle = false
		stop()

