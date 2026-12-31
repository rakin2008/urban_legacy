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

func clear_cache() -> void:
	_dir_cache.clear()

func bind(w, dm = null) -> void:
	world = w
	device_media = dm
	if player == null and w is Node:
		player = AudioStreamPlayer.new()
		player.name = "CarRadioPlayer"
		player.volume_db = -10.0
		w.add_child(player)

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
		return ["No phone songs picked yet"]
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
	return str(list[track_idx % list.size()]).get_file()

func play_current() -> void:
	var ch := current_channel()
	if not enabled or ch == "OFF":
		stop(); return
	var list := _tracks_for_channel(ch)
	if list.is_empty(): return
	var path_or_name := str(list[track_idx % list.size()])
	is_playing = true
	if player != null and (path_or_name.ends_with(".ogg") or path_or_name.ends_with(".mp3") or path_or_name.ends_with(".wav")):
		if ResourceLoader.exists(path_or_name):
			var st = load(path_or_name)
			if st is AudioStream:
				player.stream = st
				player.play()
	if world != null and world.has_method("toast"):
		world.toast("📻 %s • %s" % [ch, current_track_name()])

func stop() -> void:
	is_playing = false
	if player != null and player.is_playing():
		player.stop()

func tick_vehicle(in_vehicle: bool) -> void:
	if in_vehicle and not was_in_vehicle:
		was_in_vehicle = true
		if enabled and channel_idx > 0: play_current()
	elif not in_vehicle and was_in_vehicle:
		was_in_vehicle = false
		stop()
