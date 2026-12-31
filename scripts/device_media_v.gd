extends RefCounted
## Android/Desktop Safe Device Media Permission & Custom Picker.
## Lets players grant permission to choose their own phone wallpaper image,
## custom incoming call ringtone, and custom song files for the in-game phone & car radio.

const SAVE_KEY := "device_media_v1"

var services = null
var world = null
var permission_granted := false
var last_status := "Permission not requested yet"

func bind(w, svc) -> void:
	world = w; services = svc

func _data() -> Dictionary:
	if services == null: return {"wallpaper":"", "ringtone":"", "songs":[]}
	var raw = services.read_flag(SAVE_KEY, {})
	if typeof(raw) != TYPE_DICTIONARY or raw.is_empty():
		return {"wallpaper":"", "ringtone":"", "songs":[]}
	return raw

func _save_data(d: Dictionary) -> void:
	if services != null: services.set_flag(SAVE_KEY, d)

func request_media_permission() -> bool:
	var os_name := OS.get_name()
	if os_name == "Android":
		var ok1 := OS.request_permission("android.permission.READ_MEDIA_IMAGES")
		var ok2 := OS.request_permission("android.permission.READ_MEDIA_AUDIO")
		permission_granted = ok1 or ok2
		last_status = "Android media permission requested" if permission_granted else "Grant Storage/Media permission in Settings"
	else:
		permission_granted = true
		last_status = "Ready to select local image/audio files"
	if world != null and world.has_method("toast"):
		world.toast("📁 " + last_status)
	return permission_granted

func set_wallpaper_path(path: String) -> bool:
	if path.is_empty(): return false
	var d := _data()
	d["wallpaper"] = path
	_save_data(d)
	if world != null and world.has_method("toast"): world.toast("🖼 Custom phone wallpaper saved!")
	return true

func set_ringtone_path(path: String) -> bool:
	if path.is_empty(): return false
	var d := _data()
	d["ringtone"] = path
	_save_data(d)
	if world != null and world.has_method("toast"): world.toast("🔔 Custom phone ringtone saved!")
	return true

func add_custom_song(path: String) -> bool:
	if path.is_empty(): return false
	var d := _data()
	var songs: Array = d.get("songs", [])
	if not songs.has(path): songs.append(path)
	d["songs"] = songs
	_save_data(d)
	if world != null and world.has_method("toast"): world.toast("🎵 Added song to My Phone Music!")
	return true

func wallpaper_path() -> String:
	return str(_data().get("wallpaper", ""))

func ringtone_path() -> String:
	return str(_data().get("ringtone", ""))

func custom_songs() -> Array:
	return (_data().get("songs", []) as Array).duplicate()
