extends RefCounted
## Shared opaque-box E2E test harness for URBAN LEGACY (Tiers 1–4).
## Distinguishes real PASS / FAIL from NOT_YET_WIRED (pending M1–M6 contracts).
## Never counts a missing/unwired contract as a fake PASS.

var pass_count: int = 0
var fail_count: int = 0
var skip_count: int = 0
var skipped_labels: Array[String] = []
var failed_labels: Array[String] = []

func assert_true(cond: bool, label: String, detail: String = "") -> bool:
	if cond:
		pass_count += 1
		print("PASS ", label)
		return true
	fail_count += 1
	var msg := label if detail.is_empty() else "%s (%s)" % [label, detail]
	failed_labels.append(msg)
	printerr("FAIL ", msg)
	return false

func assert_eq(actual, expected, label: String) -> bool:
	var ok := false
	if typeof(actual) == typeof(expected):
		ok = (actual == expected)
	elif (actual is int or actual is float) and (expected is int or expected is float):
		ok = (actual == expected)
	else:
		ok = (str(actual) == str(expected))
	return assert_true(ok, label, "expected=%s actual=%s" % [str(expected), str(actual)])

func assert_near(actual: float, expected: float, tol: float, label: String) -> bool:
	var ok: bool = is_finite(actual) and absf(actual - expected) <= tol
	return assert_true(ok, label, "expected=%f actual=%f tol=%f" % [expected, actual, tol])

func not_yet_wired(label: String, reason: String = "pending M1-M6 integration") -> void:
	skip_count += 1
	skipped_labels.append(label)
	print("SKIP [NOT_YET_WIRED] %s — %s" % [label, reason])

func has_method_safe(obj, method_name: String) -> bool:
	return obj != null and is_instance_valid(obj) and obj.has_method(method_name)

func has_ref_method(obj, method_name: String) -> bool:
	return obj != null and obj.has_method(method_name)

func load_json_dict(res_path: String) -> Dictionary:
	if not FileAccess.file_exists(res_path):
		return {}
	var text := FileAccess.get_file_as_string(res_path)
	if text.strip_edges().is_empty():
		return {}
	var parsed = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}

func load_json_array(res_path: String) -> Array:
	if not FileAccess.file_exists(res_path):
		return []
	var text := FileAccess.get_file_as_string(res_path)
	if text.strip_edges().is_empty():
		return []
	var parsed = JSON.parse_string(text)
	return parsed if parsed is Array else []

func file_contains(res_path: String, needle: String) -> bool:
	if not FileAccess.file_exists(res_path):
		return false
	return FileAccess.get_file_as_string(res_path).contains(needle)

func load_optional_script(res_path: String):
	if not FileAccess.file_exists(res_path):
		return null
	var scr = load(res_path)
	if scr == null:
		return null
	return scr.new()

func wait_frames(tree: SceneTree, count: int = 2) -> void:
	for _i in count:
		await tree.process_frame
		await tree.physics_frame

func finish(suite_name: String, g = null) -> void:
	print("E2E_RESULT suite=%s pass=%d fail=%d skip=%d" % [suite_name, pass_count, fail_count, skip_count])
	if g != null and is_instance_valid(g):
		if g.get("sound") != null and g.sound != null and g.sound.has_method("finish_audio"):
			g.sound.finish_audio()
	var code := 0
	if fail_count > 0:
		code = 1
	elif skip_count > 0:
		code = 2
	if g != null and is_instance_valid(g) and g.get_tree() != null:
		g.get_tree().quit(code)
