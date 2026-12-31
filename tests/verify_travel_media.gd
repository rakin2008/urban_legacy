extends SceneTree
func _initialize():
	var resolver = load("res://scripts/travel_scenic_pack.gd").new()
	var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://assets/travel_scenic/travel_manifest.json"))
	var ok: bool = resolver.load_catalog()
	if not ok:
		push_error("Catalog load failed")
		quit(1)
		return
	for row in manifest.entries:
		var forward: Dictionary = resolver.resolve_segment(row.mode, row.origin_id, row.destination_id)
		var reverse: Dictionary = resolver.resolve_segment(row.mode, row.destination_id, row.origin_id)
		if forward.get("key") != row.key or reverse.get("key") != row.key or resolver.path_for_key(row.key) != row.asset_path:
			push_error("Edge mapping mismatch: " + row.key)
			quit(1)
			return
		var stream: VideoStream = resolver.stream_for_segment(row.mode, row.origin_id, row.destination_id)
		if stream == null:
			push_error("Missing/imported video: " + row.asset_path)
			quit(1)
			return
		print("PASS ", row.key)
	if not resolver.resolve_segment("rail", "dhaka_central", "saint_martin_island").is_empty():
		push_error("Invalid cross-mode edge mapped")
		quit(1)
		return
	print("ALL 22 VIDEO RESOURCES + 44 EDGE DIRECTIONS PASS")
	quit(0)
