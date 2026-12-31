extends RefCounted
## Read-only travel media resolver. Do not auto-load or replace the existing travel controller.
## Resolve against actual adjacent station departure, not ticket selection or arrival cutscenes.

const MANIFEST_PATH := "res://assets/travel_scenic/travel_manifest.json"
const SECONDS := 15.0
var _by_edge: Dictionary = {}
var _by_key: Dictionary = {}
var _loaded := false

func load_catalog() -> bool:
	if _loaded:
		return true
	if not FileAccess.file_exists(MANIFEST_PATH):
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not parsed is Dictionary or not parsed.get("entries", []) is Array:
		return false
	var by_edge := {}
	var by_key := {}
	for row in parsed["entries"]:
		if not row is Dictionary:
			return false
		var mode := str(row.get("mode", ""))
		var origin := str(row.get("origin_id", ""))
		var destination := str(row.get("destination_id", ""))
		var key := str(row.get("key", ""))
		var path := str(row.get("asset_path", ""))
		if mode not in ["rail", "ship"] or origin.is_empty() or destination.is_empty() or key.is_empty():
			return false
		if not path.begins_with("res://assets/travel_scenic/") or not path.ends_with(".ogv"):
			return false
		if by_key.has(key):
			return false
		by_edge[_edge(mode, origin, destination)] = row
		if bool(row.get("reverse_reuse", false)):
			by_edge[_edge(mode, destination, origin)] = row
		by_key[key] = row
	if by_key.size() != 22:
		return false
	_by_edge = by_edge
	_by_key = by_key
	_loaded = true
	return true

func _edge(mode: String, origin: String, destination: String) -> String:
	return mode + "|" + origin + "|" + destination

func resolve_segment(mode: String, origin: String, destination: String) -> Dictionary:
	if not load_catalog():
		return {}
	var row: Dictionary = _by_edge.get(_edge(mode, origin, destination), {})
	return row.duplicate(true)

func path_for_key(key: String) -> String:
	if not load_catalog():
		return ""
	var row: Dictionary = _by_key.get(key, {})
	return str(row.get("asset_path", ""))

func stream_for_segment(mode: String, origin: String, destination: String) -> VideoStream:
	var path := str(resolve_segment(mode, origin, destination).get("asset_path", ""))
	if path.is_empty() or not ResourceLoader.exists(path, "VideoStream"):
		return null
	return load(path) as VideoStream
